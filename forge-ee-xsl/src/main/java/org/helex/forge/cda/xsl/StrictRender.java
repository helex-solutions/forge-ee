package org.helex.forge.cda.xsl;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.security.SecureRandom;
import java.util.HexFormat;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Properties;
import java.util.Set;
import javax.xml.transform.ErrorListener;
import javax.xml.transform.OutputKeys;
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
import org.xml.sax.InputSource;
import org.xml.sax.SAXException;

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

    /**
     * The entry's output for one document, serialized as HTML and bounded while written. A part whose markup cannot be
     * written as HTML without touching the rest has given way to the place of the unprocessable words.
     *
     * @param marked the elements of the document that give way before it is drawn, or null for none
     */
    static byte[] transform(
            StrictCatalogue.Entry entry, byte[] cda, Marked marked, String nonce, int maxIntermediateBytes) {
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
        StrictResultTree tree = null;
        try {
            TransformerImpl transformer = (TransformerImpl) templates.newTransformer();
            transformer.setErrorListener(SILENT);
            transformer.getUnderlyingXsltTransformer().setMessageHandler(message -> {});
            transformer.getUnderlyingXsltTransformer().setErrorReporter(error -> {});
            transformer.setURIResolver(resolver(entry, failure));
            transformer.setParameter(StrictInstrumenter.NONCE_PARAM, nonce);
            // C5: the document is read again here, by the same hardened parser as at selection, never a default one.
            org.xml.sax.XMLReader reader = StrictXml.reader(null);
            if (marked != null) reader = new StrictMarkedDocument(reader, marked, entry::selectsId);
            tree = new StrictResultTree(
                    nonce,
                    entry,
                    marked == null ? null : marked.mark(),
                    marked == null ? null : marked.signs(),
                    marked == null ? List.of() : marked.sentences(),
                    maxIntermediateBytes);
            transformer.transform(
                    new SAXSource(reader, new InputSource(new ByteArrayInputStream(cda))), new SAXResult(tree));
            tree.settleLostMarks();
            tree.replaceProblems();
            TransformerHandler serializer = serializer();
            Properties output = new Properties();
            output.setProperty(OutputKeys.METHOD, "html");
            output.setProperty(OutputKeys.VERSION, "5.0");
            output.setProperty(OutputKeys.ENCODING, "UTF-8");
            output.setProperty(OutputKeys.INDENT, "no");
            serializer.getTransformer().setOutputProperties(output);
            serializer.setResult(new StreamResult(out));
            tree.writeTo(serializer);
        } catch (CdaXmlException ex) {
            throw ex;
        } catch (TransformerException
                | RuntimeException
                | AssertionError
                | StackOverflowError
                | javax.xml.parsers.ParserConfigurationException
                | SAXException ex) {
            // Saxon wraps a handler's failure in an AssertionError; deep recursion in a stylesheet can overflow the
            // stack. Both end the render with a fixed category, nothing more.
            if (refusedByModule(ex)) failure.refused = true;
            throw new CdaXmlException(
                    failure.category("RENDER_FAILED", out.exceeded || tree != null && tree.exceeded()));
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
        boolean listsTheRest = entry.modules().stream().anyMatch(m -> m.startsWith("strict/controls-main"));
        return new StrictResourceResolver(
                entry.resources(),
                path -> CdaStylesheets.class.getResourceAsStream(CdaStylesheets.XSL_ROOT + path),
                (path, bytes, systemId) -> {
                    var records = entry.recordsFor(path);
                    boolean entryModule = path.equals(entry.name());
                    // The published ones without a record too: any of them may write a word of its own (rule 32). The
                    // general page lists what it leaves out, so there the first of several can stay.
                    if (records.isEmpty() && path.startsWith("strict/")) return null;
                    if (records.isEmpty() && listsTheRest && !entryModule) {
                        var changed = StrictInstrumenter.generalReference(bytes);
                        return changed == null ? null : new DOMSource(changed, systemId);
                    }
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
        volatile boolean refused;

        String category(String otherwise, boolean exceeded) {
            if (exceeded) return "LIMIT_EXCEEDED";
            if (refused) return "UNSAFE_FIDELITY";
            if (denied) return "RESOURCE_DENIED";
            return otherwise;
        }
    }

    /**
     * What gives way in a document before it is drawn, and the character that marks it.
     *
     * @param elements elements of the narrative, each with whether it is a table or a list
     * @param denied statements that the document denies or cancels, each with whether its date and source give way too
     * @param unanswered the questions whose answer is not known, by their place
     * @param verdicts the verdict that each statement with one gets as an attribute
     * @param instead what stands in place of a value of the laboratory: the word for a stopped result, in the language of
     *     the document, as {@code strict/units.xsl} looks for it; a reference that is one number, as a text; or nothing
     * @param results the texts of the laboratory in a parameter without a value: whether each is the result, or a result
     *     that cannot be read stands before it
     * @param named the words that follow a name, by the place of the element that gives it
     * @param codes the codes that the stylesheet names, which stay in such a statement
     * @param lost where a text of a section loses a mark or a line when a page takes only its words
     * @param signs the characters that stand for these places
     * @param texts the texts of sections above which a sentence stands, each with its number
     * @param sentences these sentences, by the number of the text
     */
    record Marked(
            StrictMarkedDocument.Mark mark,
            Map<Integer, Boolean> elements,
            Map<Integer, Boolean> denied,
            Set<Integer> unanswered,
            Map<Integer, String> verdicts,
            Map<Integer, String> instead,
            Map<Integer, Boolean> results,
            Map<Integer, String> named,
            Set<String> codes,
            StrictLostMarks.Places lost,
            StrictLostMarks.Signs signs,
            Map<Integer, Integer> texts,
            List<String> sentences) {}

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
