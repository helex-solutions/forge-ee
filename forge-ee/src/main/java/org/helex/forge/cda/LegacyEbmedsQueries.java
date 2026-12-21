package org.helex.forge.cda;

import java.io.ByteArrayInputStream;
import java.io.InputStream;
import java.io.Reader;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;
import javax.xml.XMLConstants;
import javax.xml.parsers.FactoryConfigurationError;
import javax.xml.parsers.SAXParserFactory;
import javax.xml.transform.Source;
import javax.xml.transform.sax.SAXSource;
import javax.xml.transform.stream.StreamSource;
import javax.xml.validation.Schema;
import javax.xml.validation.SchemaFactory;
import javax.xml.validation.SchemaFactoryConfigurationError;
import org.w3c.dom.ls.LSInput;
import org.w3c.dom.ls.LSResourceResolver;
import org.xml.sax.Attributes;
import org.xml.sax.InputSource;
import org.xml.sax.SAXException;
import org.xml.sax.XMLReader;
import org.xml.sax.helpers.DefaultHandler;

/** Opt-in archival reader using the 2007-09 query schemas that forge-ee 1.3.0 and older shipped as current,
 * unchanged. {@link CdaQueries} never falls back to this reader.
 * This API preserves the input bytes and does not establish signature validity or live-service acceptance.
 */
public final class LegacyEbmedsQueries {
    private static final String RESOURCE = "/org/helex/forge/cda/legacy-ebmeds-schema/";
    private static final URI ROOT = URI.create("https://legacy.invalid/");
    private static final String BASE = "HL7-ORG-V3-2007-09/processable/multicacheschemas/";
    private static final String EXT = "HL7-ORG-V3-2007-09-EE-DL-Ext-V1/processable/multicacheschemas/";
    private static final String NS = "urn:hl7-org:v3";

    private LegacyEbmedsQueries() {}

    /** Immutable validated message. */
    public static final class Message {
        private final byte[] xml;
        private final String root;

        private Message(byte[] xml, String root) {
            this.xml = xml.clone();
            this.root = root;
        }

        public String rootLocalName() {
            return root;
        }
    }

    /** Validate and read a legacy 29 or 30 message using only the pinned local schemas. */
    public static Message read(byte[] xml) {
        byte[] copy = Objects.requireNonNull(xml, "xml").clone();
        // Set up outside the try block below: a failure here is the installation's, not the message's.
        XMLReader reader = reader();
        XMLReader validated = reader();
        try {
            var handler = new DefaultHandler() {
                String root;

                @Override
                public void startElement(String uri, String local, String qname, Attributes attrs) throws SAXException {
                    if (root == null) {
                        if (!NS.equals(uri)
                                || !(local.equals("RCMR_IN000029UV01") || local.equals("RCMR_IN000030UV01")))
                            throw new SAXException("unsupported query root");
                        root = local;
                    }
                }
            };
            reader.setContentHandler(handler);
            reader.parse(new InputSource(new ByteArrayInputStream(copy)));
            if (handler.root == null) throw new SAXException("missing root");
            var validator = handler.root.equals("RCMR_IN000029UV01")
                    ? Holder.REQUEST.newValidator()
                    : Holder.RESPONSE.newValidator();
            validator.setProperty(XMLConstants.ACCESS_EXTERNAL_DTD, "");
            validator.setProperty(XMLConstants.ACCESS_EXTERNAL_SCHEMA, "");
            validator.setResourceResolver(Holder.RESOLVER);
            validator.validate(new SAXSource(validated, new InputSource(new ByteArrayInputStream(copy))));
            return new Message(copy, handler.root);
        } catch (ExceptionInInitializerError | NoClassDefFoundError ex) {
            // Holder failed to load, on this call or an earlier one: the installation is at fault, not the message.
            throw new CdaXmlException("cannot load the legacy EBMeDS schemas", ex);
        } catch (Exception ex) {
            throw new CdaXmlException("cannot read legacy EBMeDS query: " + ex.getMessage(), ex);
        }
    }

    /** Return the exact original bytes, without normalization; signature validity is not guaranteed. */
    public static byte[] toBytes(Message message) {
        return Objects.requireNonNull(message, "message").xml.clone();
    }

    private static XMLReader reader() {
        try {
            SAXParserFactory f = SAXParserFactory.newInstance();
            f.setNamespaceAware(true);
            f.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
            f.setFeature("http://xml.org/sax/features/external-general-entities", false);
            f.setFeature("http://xml.org/sax/features/external-parameter-entities", false);
            XMLReader reader = f.newSAXParser().getXMLReader();
            reader.setErrorHandler(new org.xml.sax.helpers.DefaultHandler() {
                @Override
                public void error(org.xml.sax.SAXParseException ex) throws SAXException {
                    throw ex;
                }

                @Override
                public void fatalError(org.xml.sax.SAXParseException ex) throws SAXException {
                    throw ex;
                }
            });
            return reader;
        } catch (Exception | LinkageError | FactoryConfigurationError ex) {
            throw new CdaXmlException("cannot set up the XML parser for legacy EBMeDS queries", ex);
        }
    }

    static String resolvePath(String base, String systemId, Set<String> allowed) {
        try {
            URI id = URI.create(systemId);
            if (id.isAbsolute()
                    || id.getRawAuthority() != null
                    || id.getQuery() != null
                    || id.getFragment() != null
                    || id.getPath().startsWith("/")) throw new IllegalArgumentException();
            URI origin = URI.create(base);
            if (!"https".equals(origin.getScheme()) || !"legacy.invalid".equals(origin.getHost()))
                throw new IllegalArgumentException();
            URI result = origin.resolve(id).normalize();
            String path = result.getPath().substring(1);
            if (path.startsWith("../") || !allowed.contains(path)) throw new IllegalArgumentException();
            return path;
        } catch (Exception ex) {
            throw new CdaXmlException("legacy schema resource denied: " + systemId);
        }
    }

    static LSResourceResolver schemaResolver() {
        return Holder.RESOLVER;
    }

    private static final class Holder {
        static final Set<String> FILES = files();
        static final LSResourceResolver RESOLVER = (type, namespace, publicId, systemId, baseURI) -> {
            String path = resolvePath(baseURI, systemId, FILES);
            InputStream in = LegacyEbmedsQueries.class.getResourceAsStream(RESOURCE + path);
            if (in == null) throw new CdaXmlException("missing legacy schema: " + path);
            return new SchemaInput(publicId, ROOT.resolve(path).toString(), in);
        };
        static final Schema REQUEST = schema("RCMR_IN000029UV01");
        static final Schema RESPONSE = schema("RCMR_IN000030UV01");

        private static Set<String> files() {
            try (InputStream in = LegacyEbmedsQueries.class.getResourceAsStream(RESOURCE + "files.txt")) {
                return new String(Objects.requireNonNull(in).readAllBytes(), StandardCharsets.UTF_8)
                        .lines()
                        .collect(Collectors.toUnmodifiableSet());
            } catch (Exception ex) {
                throw new IllegalStateException("missing legacy schema manifest", ex);
            }
        }

        private static Schema schema(String name) {
            try {
                SchemaFactory f = SchemaFactory.newInstance(XMLConstants.W3C_XML_SCHEMA_NS_URI);
                f.setProperty(XMLConstants.ACCESS_EXTERNAL_DTD, "");
                f.setProperty(XMLConstants.ACCESS_EXTERNAL_SCHEMA, "");
                f.setResourceResolver(RESOLVER);
                return f.newSchema(new Source[] {source(BASE + name + ".xsd"), source(EXT + name + "_Extension.xsd")});
            } catch (Exception | SchemaFactoryConfigurationError ex) {
                // The JVM wraps an exception of a static initializer, but passes an Error on as it is. Later calls get
                // only this message, not the cause, so it names the fault.
                throw new IllegalStateException("cannot compile legacy schemas: " + ex, ex);
            }
        }

        private static StreamSource source(String path) {
            StreamSource s = new StreamSource(
                    Objects.requireNonNull(LegacyEbmedsQueries.class.getResourceAsStream(RESOURCE + path)));
            s.setSystemId(ROOT.resolve(path).toString());
            return s;
        }
    }

    private static final class SchemaInput implements LSInput {
        private String publicId, systemId;
        private InputStream stream;

        SchemaInput(String p, String s, InputStream i) {
            publicId = p;
            systemId = s;
            stream = i;
        }

        public Reader getCharacterStream() {
            return null;
        }

        public void setCharacterStream(Reader r) {}

        public InputStream getByteStream() {
            return stream;
        }

        public void setByteStream(InputStream i) {
            stream = i;
        }

        public String getStringData() {
            return null;
        }

        public void setStringData(String s) {}

        public String getSystemId() {
            return systemId;
        }

        public void setSystemId(String s) {
            systemId = s;
        }

        public String getPublicId() {
            return publicId;
        }

        public void setPublicId(String p) {
            publicId = p;
        }

        public String getBaseURI() {
            return null;
        }

        public void setBaseURI(String b) {}

        public String getEncoding() {
            return null;
        }

        public void setEncoding(String e) {}

        public boolean getCertifiedText() {
            return false;
        }

        public void setCertifiedText(boolean b) {}
    }
}
