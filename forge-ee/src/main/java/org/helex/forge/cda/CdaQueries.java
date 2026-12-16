package org.helex.forge.cda;

import jakarta.xml.bind.JAXBContext;
import jakarta.xml.bind.JAXBElement;
import jakarta.xml.bind.JAXBException;
import jakarta.xml.bind.Marshaller;
import jakarta.xml.bind.Unmarshaller;
import jakarta.xml.bind.ValidationEvent;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.Serializable;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Base64;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import javax.xml.XMLConstants;
import javax.xml.stream.XMLInputFactory;
import javax.xml.stream.XMLStreamException;
import javax.xml.stream.XMLStreamReader;
import org.glassfish.jaxb.runtime.marshaller.NamespacePrefixMapper;
import org.helex.forge.cda.query.ED;
import org.helex.forge.cda.query.RCMRIN000029UV01;
import org.helex.forge.cda.query.RCMRIN000030UV01;
import org.helex.forge.cda.query.RCMRIN000031UV01;
import org.helex.forge.cda.query.RCMRIN000032UV01;
import org.helex.forge.cda.query.RCMRIN000032UV01QUQIMT120001UV01Subject2;
import org.helex.forge.cda.query.RCMRMT000002UVClinicalDocument;

/**
 * The HL7 V3 <b>document queries</b> of the national health information system ({@code digilugu/hl7}), generated into
 * {@code org.helex.forge.cda.query} (and the national extension into {@code .query.ext}) from the 2007-09 schema set
 * with its national extension (see forge-ee/README.md):
 *
 * <ul>
 *   <li>{@code RCMR_IN000029UV01} — a person's document list ({@link #LIST_TEMPLATE}), the declarations of intent
 *       ({@link #DECLARATIONS_TEMPLATE}); answered by {@code RCMR_IN000030UV01};
 *   <li>{@code RCMR_IN000031UV01} — one document ({@link #READ_TEMPLATE}) or the immunisation passport
 *       ({@link #IMMUNISATION_PASSPORT_TEMPLATE}); answered by {@code RCMR_IN000032UV01}, whose
 *       {@code clinicalDocument/text} carries the CDA as a base64 MIME part ({@link #documentOf}).
 * </ul>
 *
 * Reading is strict, as {@link CdaMessages#read}: content the classes cannot hold fails the read.
 */
public final class CdaQueries {

    /** Document list query template ({@code templateId/@extension}). */
    public static final String LIST_TEMPLATE = "1.3.6.1.4.1.28284.6.1.1.42.4";

    /** Document query (one document by id) template. */
    public static final String READ_TEMPLATE = "1.3.6.1.4.1.28284.6.1.1.46.3";

    /** Immunisation passport query template (<i>Immuniseerimispassi päring</i>). */
    public static final String IMMUNISATION_PASSPORT_TEMPLATE = "1.3.6.1.4.1.28284.6.1.1.282.1";

    /** Declarations of intent query template ({@code DV_TAHT_P}). */
    public static final String DECLARATIONS_TEMPLATE = "1.3.6.1.4.1.28284.6.1.1.268.1";

    /** The immunisation services of TIS, the passport query's receiver ({@code IMM}). */
    public static final String IMMUNISATION_RECEIVER_ROOT = "1.3.6.1.4.1.28284.6.2.2.18.5";

    /** The service event code list of a query ({@code clinical_document}, {@code imm_summary}, …). */
    public static final String SERVICE_EVENT_LIST = "1.3.6.1.4.1.28284.6.2.2.32.10";

    private static final String SCHEMA_BASE =
            "http://pub.e-tervis.ee/standards2/Schema/V3/HL7-ORG-V3-2007-09/processable/multicacheschemas/";

    /** The national extension namespace. */
    public static final String EXT_NAMESPACE = "urn:hl7-EE-DL-Ext:v1";

    private static final Map<Class<?>, String> INTERACTIONS = Map.of(
            RCMRIN000029UV01.class, "RCMR_IN000029UV01",
            RCMRIN000030UV01.class, "RCMR_IN000030UV01",
            RCMRIN000031UV01.class, "RCMR_IN000031UV01",
            RCMRIN000032UV01.class, "RCMR_IN000032UV01");

    private CdaQueries() {}

    /**
     * Reads a query or an answer: a {@link RCMRIN000029UV01}, {@link RCMRIN000030UV01}, {@link RCMRIN000031UV01} or
     * {@link RCMRIN000032UV01}.
     */
    public static Object read(byte[] xml) {
        List<String> problems = new ArrayList<>();
        try {
            Unmarshaller u = Holder.CONTEXT.createUnmarshaller();
            u.setEventHandler(event -> {
                if (event.getSeverity() != ValidationEvent.WARNING) {
                    problems.add(event.getMessage());
                }
                return true;
            });
            XMLStreamReader reader = Holder.INPUT.createXMLStreamReader(new ByteArrayInputStream(xml));
            try {
                Object root = u.unmarshal(reader);
                if (!problems.isEmpty()) {
                    throw new CdaXmlException("the query message does not bind to the query classes: " + problems);
                }
                return root instanceof JAXBElement<?> e ? e.getValue() : root;
            } finally {
                reader.close();
            }
        } catch (JAXBException | XMLStreamException ex) {
            throw new CdaXmlException(
                    "cannot read the query message" + (problems.isEmpty() ? "" : ": " + problems), ex);
        }
    }

    /** Reads a message of an expected type. */
    public static <T> T read(byte[] xml, Class<T> type) {
        Object message = read(xml);
        if (!type.isInstance(message)) {
            throw new CdaXmlException("expected " + type.getSimpleName() + ", read "
                    + message.getClass().getSimpleName());
        }
        return type.cast(message);
    }

    /** Writes a query or an answer as UTF-8, formatted, with its national {@code xsi:schemaLocation}. */
    public static byte[] toBytes(Object message) {
        String interaction = INTERACTIONS.get(message.getClass());
        if (interaction == null) {
            throw new IllegalArgumentException("not a national document query message: " + message.getClass());
        }
        try {
            Marshaller m = Holder.CONTEXT.createMarshaller();
            m.setProperty(Marshaller.JAXB_ENCODING, StandardCharsets.UTF_8.name());
            m.setProperty(Marshaller.JAXB_FORMATTED_OUTPUT, Boolean.TRUE);
            m.setProperty(
                    Marshaller.JAXB_SCHEMA_LOCATION, CdaXml.V3_NAMESPACE + " " + SCHEMA_BASE + interaction + ".xsd");
            m.setProperty("org.glassfish.jaxb.namespacePrefixMapper", Prefixes.INSTANCE);
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            m.marshal(message, out);
            return out.toByteArray();
        } catch (JAXBException ex) {
            throw new CdaXmlException("cannot write the query message", ex);
        }
    }

    /**
     * The CDA document a document answer carries — the base64 MIME part in {@code clinicalDocument/text} of its first
     * subject; empty when the answer carries none (nothing found: {@code queryAck/queryResponseCode} {@code NF}).
     */
    public static Optional<byte[]> documentOf(RCMRIN000032UV01 answer) {
        if (answer.getControlActProcess() == null) {
            return Optional.empty();
        }
        return answer.getControlActProcess().getSubject().stream()
                .map(RCMRIN000032UV01QUQIMT120001UV01Subject2::getClinicalDocument)
                .filter(d ->
                        d != null && d.getText() != null && !textOf(d.getText()).isBlank())
                .findFirst()
                .map(RCMRMT000002UVClinicalDocument::getText)
                .map(CdaQueries::extract);
    }

    /** The {@code queryAck/queryResponseCode} of an answer: {@code OK}, {@code NF} (nothing found), {@code AE}, … */
    public static Optional<String> queryResponseCode(RCMRIN000032UV01 answer) {
        return Optional.ofNullable(answer.getControlActProcess())
                .map(c -> c.getQueryAck())
                .map(a -> a.getQueryResponseCode())
                .map(c -> c.getCode());
    }

    /** The bytes of a base64 MIME part held in an {@code ED}, as the national answers carry a document. */
    static byte[] extract(ED text) {
        String body = textOf(text).replace("\r\n", "\n").strip();
        int start = 0;
        boolean base64 = false;
        for (String line : body.split("\n", -1)) {
            if (line.isBlank() || line.contains(":")) {
                if (line.toLowerCase().replace(" ", "").equals("content-transfer-encoding:base64")) {
                    base64 = true;
                }
                start += line.length() + 1;
            } else {
                break;
            }
        }
        if (!base64 || start >= body.length()) {
            throw new CdaXmlException("the text is not a base64 MIME part");
        }
        try {
            return Base64.getMimeDecoder().decode(body.substring(start));
        } catch (IllegalArgumentException ex) {
            throw new CdaXmlException("the text is not a base64 MIME part", ex);
        }
    }

    private static String textOf(ED ed) {
        StringBuilder all = new StringBuilder();
        for (Serializable part : ed.getContent()) {
            if (part instanceof String s) {
                all.append(s);
            }
        }
        return all.toString();
    }

    private static final class Holder {
        static final JAXBContext CONTEXT = createContext();
        static final XMLInputFactory INPUT = createInputFactory();

        private static JAXBContext createContext() {
            try {
                return JAXBContext.newInstance(
                        org.helex.forge.cda.query.ObjectFactory.class,
                        org.helex.forge.cda.query.ext.ObjectFactory.class);
            } catch (JAXBException ex) {
                throw new IllegalStateException("cannot build the HL7 query JAXB context", ex);
            }
        }

        private static XMLInputFactory createInputFactory() {
            XMLInputFactory f = XMLInputFactory.newFactory();
            f.setProperty(XMLInputFactory.SUPPORT_DTD, false);
            f.setProperty(XMLInputFactory.IS_SUPPORTING_EXTERNAL_ENTITIES, false);
            return f;
        }
    }

    private static final class Prefixes extends NamespacePrefixMapper {
        static final Prefixes INSTANCE = new Prefixes();

        @Override
        public String getPreferredPrefix(String namespaceUri, String suggestion, boolean requirePrefix) {
            return switch (namespaceUri) {
                case CdaXml.V3_NAMESPACE -> requirePrefix ? "v3" : "";
                case EXT_NAMESPACE -> "ext";
                case XMLConstants.W3C_XML_SCHEMA_INSTANCE_NS_URI -> "xsi";
                default -> suggestion;
            };
        }

        @Override
        public String[] getPreDeclaredNamespaceUris() {
            return new String[] {XMLConstants.W3C_XML_SCHEMA_INSTANCE_NS_URI, EXT_NAMESPACE};
        }
    }
}
