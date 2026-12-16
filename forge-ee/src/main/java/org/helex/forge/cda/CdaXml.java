package org.helex.forge.cda;

import jakarta.xml.bind.JAXBContext;
import jakarta.xml.bind.JAXBElement;
import jakarta.xml.bind.JAXBException;
import jakarta.xml.bind.Marshaller;
import jakarta.xml.bind.Unmarshaller;
import jakarta.xml.bind.ValidationEvent;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.io.UncheckedIOException;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
import javax.xml.XMLConstants;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.parsers.ParserConfigurationException;
import javax.xml.stream.XMLInputFactory;
import javax.xml.stream.XMLStreamException;
import javax.xml.stream.XMLStreamReader;
import javax.xml.transform.OutputKeys;
import javax.xml.transform.Transformer;
import javax.xml.transform.TransformerException;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.dom.DOMSource;
import javax.xml.transform.stream.StreamResult;
import javax.xml.transform.stream.StreamSource;
import javax.xml.validation.Schema;
import javax.xml.validation.SchemaFactory;
import javax.xml.validation.Validator;
import org.glassfish.jaxb.runtime.marshaller.NamespacePrefixMapper;
import org.helex.forge.cda.v3.ObjectFactory;
import org.helex.forge.cda.v3.POCDMT000040ClinicalDocument;
import org.w3c.dom.Attr;
import org.w3c.dom.Document;
import org.w3c.dom.Element;
import org.w3c.dom.Node;
import org.xml.sax.ErrorHandler;
import org.xml.sax.SAXException;
import org.xml.sax.SAXParseException;

/**
 * Reads, writes and schema-validates national CDA documents with the generated classes.
 *
 * <p>Reading is strict: any content the schema-bound classes cannot hold (an unknown element in
 * a closed content model, an unparseable value) fails the read instead of being dropped, so a
 * document that reads is a document that writes back whole. Writing uses the namespace prefixes
 * of the national documents ({@code urn:hl7-org:v3} as the default namespace, {@code ext} for the
 * national extension) and declares the national {@code xsi:schemaLocation}.
 *
 * <p>The JAXB context over the two generated packages is built once, on first use (it costs about
 * a second); everything here is thread-safe.
 */
public final class CdaXml {

    /** The HL7 v3 namespace of CDA R2. */
    public static final String V3_NAMESPACE = "urn:hl7-org:v3";

    /** The namespace of the national extension elements ({@code ext:encounter}, ...). */
    public static final String EXT_NAMESPACE = "urn:hl7-EE-DL-Ext:v1";

    /** The {@code xsi:schemaLocation} every national document declares. */
    public static final String SCHEMA_LOCATION = V3_NAMESPACE
            + " http://pub.e-tervis.ee/standards2/Schema/V3/HL7-ORG-V3-2005-NORMATIVE-EE-DL-Ext-V1/infrastructure/cda/CDA_EE01.xsd "
            + EXT_NAMESPACE
            + " http://pub.e-tervis.ee/standards2/Schema/V3/HL7-ORG-V3-2006-NORMATIVE-EE-DL-Ext-V1/processable/multicacheschemas/POCD_MT000040_EE01_Extension.xsd";

    /** Classpath root of the vendored schema set the classes are generated from. */
    static final String SCHEMA_ROOT = "/org/helex/forge/cda/schema/";

    private static final String CDA_SCHEMA = "HL7-ORG-V3-2005-NORMATIVE-EE-DL-Ext-V1/infrastructure/cda/CDA_EE01.xsd";
    private static final String EXT_SCHEMA =
            "HL7-ORG-V3-2006-NORMATIVE-EE-DL-Ext-V1/processable/multicacheschemas/POCD_MT000040_EE01_Extension.xsd";

    private static final ObjectFactory V3 = new ObjectFactory();

    private CdaXml() {}

    /** Reads a {@code ClinicalDocument}; fails on anything the generated classes cannot hold. */
    public static POCDMT000040ClinicalDocument read(InputStream in) {
        List<String> problems = new ArrayList<>();
        try {
            Unmarshaller u = Holder.CONTEXT.createUnmarshaller();
            u.setEventHandler(event -> {
                if (event.getSeverity() != ValidationEvent.WARNING) {
                    problems.add(describe(event));
                }
                return true;
            });
            XMLStreamReader reader = Holder.INPUT.createXMLStreamReader(in);
            try {
                JAXBElement<POCDMT000040ClinicalDocument> root =
                        u.unmarshal(reader, POCDMT000040ClinicalDocument.class);
                if (!problems.isEmpty()) {
                    throw new CdaXmlException("the document does not bind to the CDA classes: " + problems);
                }
                return root.getValue();
            } finally {
                reader.close();
            }
        } catch (JAXBException | XMLStreamException ex) {
            throw new CdaXmlException("cannot read the CDA document" + (problems.isEmpty() ? "" : ": " + problems), ex);
        }
    }

    public static POCDMT000040ClinicalDocument read(byte[] xml) {
        return read(new ByteArrayInputStream(xml));
    }

    /** Writes the document as UTF-8, formatted, with the national prefixes and schema location. */
    public static void write(POCDMT000040ClinicalDocument document, OutputStream out) {
        try {
            Marshaller m = Holder.CONTEXT.createMarshaller();
            m.setProperty(Marshaller.JAXB_ENCODING, StandardCharsets.UTF_8.name());
            m.setProperty(Marshaller.JAXB_FORMATTED_OUTPUT, Boolean.TRUE);
            m.setProperty(Marshaller.JAXB_SCHEMA_LOCATION, SCHEMA_LOCATION);
            m.setProperty("org.glassfish.jaxb.namespacePrefixMapper", NationalPrefixes.INSTANCE);
            m.marshal(V3.createClinicalDocument(document), out);
        } catch (JAXBException ex) {
            throw new CdaXmlException("cannot write the CDA document", ex);
        }
    }

    public static byte[] toBytes(POCDMT000040ClinicalDocument document) {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        write(document, out);
        return out.toByteArray();
    }

    /**
     * Outbound: writes the document and runs {@code normalizers} over it, in order — the step
     * between building a document and validating, sealing and sending it (see {@link
     * CdaNormalizer}). With no normalizers the result is {@link #toBytes} and no changes.
     */
    public static NormalizedCda normalize(
            POCDMT000040ClinicalDocument document, List<? extends CdaNormalizer> normalizers) {
        return normalize(toBytes(document), normalizers);
    }

    /**
     * Inbound (or any serialized document): runs {@code normalizers} over {@code xml}, in order —
     * the step between receiving a document and {@link #read reading} it, for content the strict
     * reader would reject or the receiving side should not see. With no normalizers the bytes come
     * back unchanged.
     */
    public static NormalizedCda normalize(byte[] xml, List<? extends CdaNormalizer> normalizers) {
        if (normalizers.isEmpty()) {
            return new NormalizedCda(xml, List.of());
        }
        Document dom = parse(xml);
        List<NormalizedCda.Change> changes = new ArrayList<>();
        for (CdaNormalizer normalizer : normalizers) {
            normalizer.normalize(
                    dom,
                    (node, description) ->
                            changes.add(new NormalizedCda.Change(normalizer.name(), path(node), description)));
        }
        return new NormalizedCda(serialize(dom), changes);
    }

    /** {@code /ClinicalDocument/component[1]/…}: local names, {@code ext:} for the extension, 1-based. */
    static String path(Node node) {
        if (node instanceof Attr attr) {
            return path(attr.getOwnerElement()) + "/@" + attr.getLocalName();
        }
        StringBuilder out = new StringBuilder();
        for (Node n = node; n instanceof Element el; n = n.getParentNode()) {
            String name = (EXT_NAMESPACE.equals(el.getNamespaceURI()) ? "ext:" : "") + el.getLocalName();
            if (el.getParentNode() instanceof Element) {
                int index = 1;
                for (Node s = el.getPreviousSibling(); s != null; s = s.getPreviousSibling()) {
                    if (s instanceof Element sib
                            && el.getLocalName().equals(sib.getLocalName())
                            && Objects.equals(el.getNamespaceURI(), sib.getNamespaceURI())) {
                        index++;
                    }
                }
                name += "[" + index + "]";
            }
            out.insert(0, "/" + name);
        }
        return out.toString();
    }

    private static Document parse(byte[] xml) {
        try {
            DocumentBuilderFactory f = DocumentBuilderFactory.newInstance();
            f.setNamespaceAware(true);
            f.setFeature(XMLConstants.FEATURE_SECURE_PROCESSING, true);
            f.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
            return f.newDocumentBuilder().parse(new ByteArrayInputStream(xml));
        } catch (ParserConfigurationException | SAXException | IOException ex) {
            throw new CdaXmlException("cannot parse the document for normalization", ex);
        }
    }

    private static byte[] serialize(Document dom) {
        try {
            TransformerFactory f = TransformerFactory.newInstance();
            f.setFeature(XMLConstants.FEATURE_SECURE_PROCESSING, true);
            Transformer t = f.newTransformer();
            t.setOutputProperty(OutputKeys.ENCODING, StandardCharsets.UTF_8.name());
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            t.transform(new DOMSource(dom), new StreamResult(out));
            return out.toByteArray();
        } catch (TransformerException ex) {
            throw new CdaXmlException("cannot serialize the normalized document", ex);
        }
    }

    /**
     * The national CDA schema set (CDA R2 with the national extension points, plus the extension
     * schema), loaded from the jar — the first of the national system's three validation stages.
     */
    public static Schema schema() {
        return Holder.SCHEMA;
    }

    /** Schema-validates a serialized document; every error and fatal error, in document order. */
    public static List<String> validate(byte[] xml) {
        List<String> errors = new ArrayList<>();
        Validator v = schema().newValidator();
        v.setErrorHandler(new ErrorHandler() {
            @Override
            public void warning(SAXParseException ex) {}

            @Override
            public void error(SAXParseException ex) {
                errors.add(describe(ex));
            }

            @Override
            public void fatalError(SAXParseException ex) {
                errors.add(describe(ex));
            }
        });
        try {
            v.validate(new StreamSource(new ByteArrayInputStream(xml)));
        } catch (SAXException ex) {
            if (errors.isEmpty()) {
                errors.add(ex.getMessage());
            }
        } catch (IOException ex) {
            throw new UncheckedIOException(ex);
        }
        return errors;
    }

    private static String describe(ValidationEvent event) {
        var loc = event.getLocator();
        return (loc == null ? "" : "line " + loc.getLineNumber() + ": ") + event.getMessage();
    }

    private static String describe(SAXParseException ex) {
        return "line " + ex.getLineNumber() + ": " + ex.getMessage();
    }

    /** Lazy holder: the context and the schema are built on first use, once. */
    private static final class Holder {
        static final JAXBContext CONTEXT = createContext();
        static final XMLInputFactory INPUT = createInputFactory();
        static final Schema SCHEMA = loadSchema();

        private static JAXBContext createContext() {
            try {
                return JAXBContext.newInstance(
                        org.helex.forge.cda.v3.ObjectFactory.class, org.helex.forge.cda.ext.ObjectFactory.class);
            } catch (JAXBException ex) {
                throw new IllegalStateException("cannot build the CDA JAXB context", ex);
            }
        }

        private static XMLInputFactory createInputFactory() {
            XMLInputFactory f = XMLInputFactory.newFactory();
            // A clinical document never needs a DTD; refusing one closes XXE and entity expansion.
            f.setProperty(XMLInputFactory.SUPPORT_DTD, false);
            f.setProperty(XMLInputFactory.IS_SUPPORTING_EXTERNAL_ENTITIES, false);
            return f;
        }

        private static Schema loadSchema() {
            try {
                SchemaFactory f = SchemaFactory.newInstance(XMLConstants.W3C_XML_SCHEMA_NS_URI);
                // Includes resolve relative to the schema's own URL; nothing is fetched from the network. "nested" is
                // the URL protocol of a resource inside a Spring Boot executable jar (Boot 3.2+): without it a
                // consumer packaged that way cannot load the schema set at all (ExceptionInInitializerError).
                f.setProperty(XMLConstants.ACCESS_EXTERNAL_SCHEMA, "file,jar,nested");
                f.setProperty(XMLConstants.ACCESS_EXTERNAL_DTD, "");
                return f.newSchema(new StreamSource[] {source(CDA_SCHEMA), source(EXT_SCHEMA)});
            } catch (SAXException ex) {
                throw new IllegalStateException("cannot load the vendored CDA schema set", ex);
            }
        }

        private static StreamSource source(String path) {
            URL url = CdaXml.class.getResource(SCHEMA_ROOT + path);
            if (url == null) {
                throw new IllegalStateException("missing vendored schema " + path);
            }
            return new StreamSource(url.toExternalForm());
        }
    }

    /** The prefixes the national documents use; anything else keeps the runtime's choice. */
    private static final class NationalPrefixes extends NamespacePrefixMapper {
        static final NationalPrefixes INSTANCE = new NationalPrefixes();

        @Override
        public String getPreferredPrefix(String namespaceUri, String suggestion, boolean requirePrefix) {
            return switch (namespaceUri) {
                case V3_NAMESPACE -> requirePrefix ? "v3" : "";
                case EXT_NAMESPACE -> "ext";
                case XMLConstants.W3C_XML_SCHEMA_INSTANCE_NS_URI -> "xsi";
                default -> suggestion;
            };
        }

        @Override
        public String[] getPreDeclaredNamespaceUris() {
            return new String[] {EXT_NAMESPACE, XMLConstants.W3C_XML_SCHEMA_INSTANCE_NS_URI};
        }
    }
}
