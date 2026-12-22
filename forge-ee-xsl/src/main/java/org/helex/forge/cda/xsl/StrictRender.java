package org.helex.forge.cda.xsl;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.security.SecureRandom;
import java.util.HexFormat;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Properties;
import javax.xml.transform.ErrorListener;
import javax.xml.transform.OutputKeys;
import javax.xml.transform.Result;
import javax.xml.transform.Templates;
import javax.xml.transform.TransformerException;
import javax.xml.transform.dom.DOMSource;
import javax.xml.transform.sax.SAXResult;
import javax.xml.transform.sax.SAXSource;
import javax.xml.transform.sax.TransformerHandler;
import javax.xml.transform.stream.StreamResult;
import javax.xml.transform.stream.StreamSource;
import net.sf.saxon.TransformerFactoryImpl;
import net.sf.saxon.jaxp.TransformerImpl;
import org.helex.forge.cda.CdaXmlException;
import org.xml.sax.Attributes;
import org.xml.sax.ContentHandler;
import org.xml.sax.InputSource;
import org.xml.sax.Locator;
import org.xml.sax.SAXException;
import org.xml.sax.ext.LexicalHandler;

/**
 * The transformation half of {@link CdaStylesheets#renderStrict}: compiles a catalogue entry from its pinned and
 * instrumented resources, runs it with a fresh nonce, and serializes the result as HTML into a bounded buffer. Saxon
 * reports nothing anywhere (its messages and warnings could carry document content); a failure is one of the fixed
 * categories and nothing else.
 */
final class StrictRender {
    /** Compiled entries, the last {@value #CACHED} used; compiling is serialized so no entry compiles twice at once. */
    static final int CACHED = 4;

    private static final Map<StrictCatalogue.Entry, Templates> COMPILED = new LinkedHashMap<>(8, 0.75f, true) {
        @Override
        protected boolean removeEldestEntry(Map.Entry<StrictCatalogue.Entry, Templates> eldest) {
            return size() > CACHED;
        }
    };

    private static final SecureRandom RANDOM = new SecureRandom();

    private StrictRender() {}

    /** A fresh 128-bit marker secret. */
    static String nonce() {
        byte[] bytes = new byte[16];
        RANDOM.nextBytes(bytes);
        return HexFormat.of().formatHex(bytes);
    }

    /** {@code version+policy}: the module version and the SHA-256 of the pinned policy documents, set at build time. */
    static String rendererVersion() {
        return BuildInfo.VALUE;
    }

    private static final class BuildInfo {
        static final String VALUE = load();

        private static String load() {
            Properties properties = new Properties();
            try (InputStream in =
                    StrictRender.class.getResourceAsStream(CdaStylesheets.XSL_ROOT + "strict/build.properties")) {
                if (in == null) throw new IllegalStateException("strict build metadata missing");
                properties.load(in);
            } catch (IOException ex) {
                throw new IllegalStateException("strict build metadata unreadable", ex);
            }
            String version = properties.getProperty("version", "");
            String policy = properties.getProperty("policy", "");
            if (version.isBlank() || !policy.matches("[0-9a-f]{64}")) {
                throw new IllegalStateException("strict build metadata incomplete");
            }
            return version + "+" + policy;
        }
    }

    /** The entry's output for one document, serialized as HTML and bounded while written. */
    static byte[] transform(StrictCatalogue.Entry entry, byte[] cda, String nonce, int maxIntermediateBytes) {
        String rendererVersion;
        try {
            rendererVersion = rendererVersion();
        } catch (RuntimeException | ExceptionInInitializerError ex) {
            throw new CdaXmlException("RENDER_FAILED");
        }
        if (rendererVersion.isEmpty()) throw new CdaXmlException("RENDER_FAILED");
        Failure failure = new Failure();
        Templates templates = compiled(entry, failure);
        LimitedBytes out = new LimitedBytes(maxIntermediateBytes);
        try {
            TransformerImpl transformer = (TransformerImpl) templates.newTransformer();
            transformer.setErrorListener(SILENT);
            transformer.getUnderlyingXsltTransformer().setMessageHandler(message -> {});
            transformer.getUnderlyingXsltTransformer().setErrorReporter(error -> {});
            transformer.setURIResolver(resolver(entry, failure));
            transformer.setParameter(StrictInstrumenter.NONCE_PARAM, nonce);
            TransformerHandler serializer = serializer();
            Properties output = new Properties();
            output.setProperty(OutputKeys.METHOD, "html");
            output.setProperty(OutputKeys.VERSION, "5.0");
            output.setProperty(OutputKeys.ENCODING, "UTF-8");
            output.setProperty(OutputKeys.INDENT, "no");
            serializer.getTransformer().setOutputProperties(output);
            serializer.setResult(new StreamResult(out));
            // C5: the document is read again here, by the same hardened parser as at selection, never a default one.
            transformer.transform(
                    new SAXSource(StrictXml.reader(null), new InputSource(new ByteArrayInputStream(cda))),
                    new SAXResult(new NoRawOutput(serializer, failure, nonce)));
        } catch (TransformerException
                | RuntimeException
                | AssertionError
                | StackOverflowError
                | javax.xml.parsers.ParserConfigurationException
                | SAXException ex) {
            // Saxon wraps a handler's refusal of unescaped output in an AssertionError; deep recursion in a
            // stylesheet can overflow the stack. Both end the render with a fixed category, nothing more.
            if (refusedByModule(ex)) failure.refused = true;
            throw new CdaXmlException(failure.category("RENDER_FAILED", out.exceeded));
        }
        if (out.exceeded) throw new CdaXmlException("LIMIT_EXCEEDED");
        return out.content.toByteArray();
    }

    private static Templates compiled(StrictCatalogue.Entry entry, Failure failure) {
        synchronized (COMPILED) {
            Templates templates = COMPILED.get(entry);
            if (templates != null) return templates;
            try {
                TransformerFactoryImpl factory = StrictSaxonFactory.create(resolver(entry, failure));
                silence(factory);
                String file = entry.name().substring(entry.name().lastIndexOf('/') + 1);
                templates = factory.newTemplates(
                        entry.modules().isEmpty()
                                ? factory.getURIResolver().resolve(file, "forge-strict:/" + entry.name())
                                : wrapper(entry));
            } catch (TransformerException | RuntimeException | StackOverflowError ex) {
                throw new CdaXmlException(failure.category("RENDER_FAILED", false));
            }
            COMPILED.put(entry, templates);
            return templates;
        }
    }

    /**
     * The stylesheet compiled for an entry with modules: it imports the entry and includes each module, so a module's
     * templates take precedence over the vendored ones. Generated from the catalogue alone, so the catalogue's digest
     * covers it; every href goes through the strict resolver like any other.
     */
    static StreamSource wrapper(StrictCatalogue.Entry entry) {
        String name = entry.name();
        int depth = (int) name.chars().filter(c -> c == '/').count();
        String up = "../".repeat(depth);
        StringBuilder xsl = new StringBuilder(
                "<xsl:stylesheet version=\"3.0\" xmlns:xsl=\"http://www.w3.org/1999/XSL/Transform\">");
        xsl.append("<xsl:import href=\"")
                .append(name.substring(name.lastIndexOf('/') + 1))
                .append("\"/>");
        for (String module : entry.modules())
            xsl.append("<xsl:include href=\"").append(up).append(module).append("\"/>");
        xsl.append("</xsl:stylesheet>");
        // Catalogue paths are [A-Za-z0-9._/-] only, so they need no escaping in an attribute.
        String base = "forge-strict:/" + name.substring(0, name.lastIndexOf('/') + 1) + "forge-strict-modules.xsl";
        return new StreamSource(new java.io.StringReader(xsl.toString()), base);
    }

    /** The entry's pinned resources, its catalogued modules instrumented, every denial recorded. */
    private static StrictResourceResolver resolver(StrictCatalogue.Entry entry, Failure failure) {
        return new StrictResourceResolver(
                entry.resources(),
                path -> CdaStylesheets.class.getResourceAsStream(CdaStylesheets.XSL_ROOT + path),
                (path, bytes, systemId) -> {
                    var records = entry.recordsFor(path);
                    boolean entryModule = path.equals(entry.name());
                    if (records.isEmpty() && !entryModule) return null;
                    return new DOMSource(StrictInstrumenter.instrument(bytes, records, entryModule, true), systemId);
                },
                () -> failure.denied = true);
    }

    /** An identity serializer; its resolver resolves nothing. */
    private static TransformerHandler serializer() throws TransformerException {
        synchronized (StrictRender.class) {
            if (serializerFactory == null) {
                TransformerFactoryImpl factory =
                        StrictSaxonFactory.create(new StrictResourceResolver(Map.of(), path -> null));
                silence(factory);
                serializerFactory = factory;
            }
            return serializerFactory.newTransformerHandler();
        }
    }

    private static TransformerFactoryImpl serializerFactory;

    private static void silence(TransformerFactoryImpl factory) {
        factory.setErrorListener(SILENT);
        var config = factory.getConfiguration();
        config.setErrorReporterFactory(configuration -> error -> {});
        config.setLogger(new net.sf.saxon.lib.Logger() {
            @Override
            public void println(String message, int severity) {}
        });
    }

    /** Ignores warnings; fails on errors without reporting them. */
    private static final ErrorListener SILENT = new ErrorListener() {
        @Override
        public void warning(TransformerException exception) {}

        @Override
        public void error(TransformerException exception) throws TransformerException {
            throw quiet();
        }

        @Override
        public void fatalError(TransformerException exception) throws TransformerException {
            throw quiet();
        }
    };

    private static TransformerException quiet() {
        return new TransformerException("RENDER_FAILED");
    }

    /** The error code a forge module raises when the published view would show the document wrongly. */
    static final String REFUSAL_NAMESPACE = "urn:forge-strict";

    static final String REFUSAL_CODE = "UNSAFE_FIDELITY";

    /** Whether a forge module refused the document: {@code error(QName('urn:forge-strict', 'UNSAFE_FIDELITY'))}. */
    private static boolean refusedByModule(Throwable ex) {
        for (Throwable t = ex; t != null; t = t.getCause()) {
            if (t instanceof net.sf.saxon.trans.XPathException xe) {
                var code = xe.getErrorCodeQName();
                if (code != null
                        && REFUSAL_NAMESPACE.equals(code.getURI())
                        && REFUSAL_CODE.equals(code.getLocalPart())) {
                    return true;
                }
            }
            if (t.getCause() == t) break;
        }
        return false;
    }

    /** Why a render failed, when the cause is one of ours rather than Saxon's. */
    private static final class Failure {
        volatile boolean denied;
        volatile boolean rawOutput;
        volatile boolean shellElement;
        volatile boolean refused;

        String category(String otherwise, boolean exceeded) {
            if (exceeded) return "LIMIT_EXCEEDED";
            if (rawOutput || shellElement || refused) return "UNSAFE_FIDELITY";
            if (denied) return "RESOURCE_DENIED";
            return otherwise;
        }
    }

    /**
     * Passes the result tree to the serializer, refusing output written with {@code disable-output-escaping}: such
     * text becomes markup only when serialized, so neither the catalogue nor the markers could vouch for it. Other
     * processing instructions are dropped; reconstruction drops them anyway.
     *
     * <p>The one exception is the doctype {@code <!DOCTYPE html>} of the stylesheet itself, which the instrumenter turns
     * into an instruction with the nonce: once and before the root element it is dropped, since reconstruction writes
     * its own; anywhere else it is refused like any raw output.
     *
     * <p>It also refuses an element named {@code html}, {@code head} or {@code body}, in any namespace or letter case,
     * anywhere but the document shell: the root {@code html} and one {@code head} and one {@code body} directly in it
     * (HTML policy rule 1). An HTML parser ends the body at such an element's end tag and moves the white space after
     * it out of the body, so the text on either side would join ({@code 1} and {@code 0} read as {@code 10}).
     */
    private static final class NoRawOutput implements ContentHandler, LexicalHandler {
        private final TransformerHandler next;
        private final Failure failure;
        private final String nonce;
        private boolean doctype;
        private boolean started;
        private int depth;
        private boolean shellHtml;
        private boolean shellHead;
        private boolean shellBody;

        NoRawOutput(TransformerHandler next, Failure failure, String nonce) {
            this.next = next;
            this.failure = failure;
            this.nonce = nonce;
        }

        @Override
        public void processingInstruction(String target, String data) throws SAXException {
            boolean ours = StrictInstrumenter.DOCTYPE.equals(target) && nonce.equals(data);
            boolean misplaced = ours && (doctype || started);
            doctype |= ours;
            if (misplaced || Result.PI_DISABLE_OUTPUT_ESCAPING.equals(target)) {
                failure.rawOutput = true;
                throw new SAXException("UNSAFE_FIDELITY");
            }
        }

        @Override
        public void setDocumentLocator(Locator locator) {}

        @Override
        public void startDocument() throws SAXException {
            next.startDocument();
        }

        @Override
        public void endDocument() throws SAXException {
            next.endDocument();
        }

        @Override
        public void startPrefixMapping(String prefix, String uri) throws SAXException {
            next.startPrefixMapping(prefix, uri);
        }

        @Override
        public void endPrefixMapping(String prefix) throws SAXException {
            next.endPrefixMapping(prefix);
        }

        @Override
        public void startElement(String uri, String localName, String qName, Attributes atts) throws SAXException {
            String name = localName == null || localName.isEmpty() ? qName : localName;
            int colon = name.indexOf(':');
            name = StrictHtmlReconstructor.asciiLower(colon < 0 ? name : name.substring(colon + 1));
            if (name.equals("html") || name.equals("head") || name.equals("body")) {
                boolean shell;
                if (name.equals("html")) {
                    shell = depth == 0 && !shellHtml;
                    shellHtml = true;
                } else if (name.equals("head")) {
                    shell = depth == 1 && shellHtml && !shellHead && !shellBody;
                    shellHead = true;
                } else {
                    shell = depth == 1 && shellHtml && !shellBody;
                    shellBody = true;
                }
                if (!shell) {
                    failure.shellElement = true;
                    throw new SAXException("UNSAFE_FIDELITY");
                }
            }
            started = true;
            depth++;
            next.startElement(uri, localName, qName, atts);
        }

        @Override
        public void endElement(String uri, String localName, String qName) throws SAXException {
            depth--;
            next.endElement(uri, localName, qName);
        }

        @Override
        public void characters(char[] ch, int start, int length) throws SAXException {
            next.characters(ch, start, length);
        }

        @Override
        public void ignorableWhitespace(char[] ch, int start, int length) throws SAXException {
            next.ignorableWhitespace(ch, start, length);
        }

        @Override
        public void skippedEntity(String name) {}

        @Override
        public void startDTD(String name, String publicId, String systemId) {}

        @Override
        public void endDTD() {}

        @Override
        public void startEntity(String name) {}

        @Override
        public void endEntity(String name) {}

        @Override
        public void startCDATA() {}

        @Override
        public void endCDATA() {}

        @Override
        public void comment(char[] ch, int start, int length) {}
    }

    private static final class LimitedBytes extends OutputStream {
        private final ByteArrayOutputStream content = new ByteArrayOutputStream();
        private final int limit;
        private boolean exceeded;

        LimitedBytes(int limit) {
            this.limit = limit;
        }

        @Override
        public void write(int b) throws IOException {
            if (content.size() >= limit) {
                exceeded = true;
                throw new IOException("limit");
            }
            content.write(b);
        }

        @Override
        public void write(byte[] b, int off, int len) throws IOException {
            if (len > limit - content.size()) {
                exceeded = true;
                throw new IOException("limit");
            }
            content.write(b, off, len);
        }
    }
}
