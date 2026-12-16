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
import org.helex.forge.cda.message.CS;
import org.helex.forge.cda.message.ED;
import org.helex.forge.cda.message.II;
import org.helex.forge.cda.message.MCCIIN000002UV01;
import org.helex.forge.cda.message.MCCIMT000200UV01Acknowledgement;
import org.helex.forge.cda.message.MCCIMT000200UV01AcknowledgementDetail;
import org.helex.forge.cda.message.RCMRIN000005UV01;
import org.helex.forge.cda.message.RCMRIN000006UV01;
import org.helex.forge.cda.message.RCMRIN000006UV01MCAIMT700201UV01Subject2;

/**
 * The HL7 V3 messages a national document travels in (generated into {@code
 * org.helex.forge.cda.message} from the 2006 NORMATIVE schemas, see forge-ee/README.md):
 *
 * <ul>
 *   <li>{@code RCMR_IN000006UV01} — status change <em>with</em> content: submit or replace a
 *       document; the CDA document rides base64-encoded in {@code clinicalDocument/text};
 *   <li>{@code RCMR_IN000005UV01} — status change without content, e.g. {@code nullified};
 *   <li>{@code MCCI_IN000002UV01} — the acknowledgement ({@code AA} / {@code AE} / {@code AR} with
 *       {@code acknowledgementDetail}s).
 * </ul>
 *
 * Reading is strict, as {@link CdaXml#read}: content the classes cannot hold fails the read.
 */
public final class CdaMessages {

    /** Template of a status change with content, version 6 ({@code templateId/@extension}). */
    public static final String STATUS_CHANGE_WITH_CONTENT_V6 = "1.3.6.1.4.1.28284.6.1.1.26.6";

    /** Template of a status change without content, version 7. */
    public static final String STATUS_CHANGE_V7 = "1.3.6.1.4.1.28284.6.1.1.25.7";

    /** Template of the acknowledgement the national system answers with. */
    public static final String ACKNOWLEDGEMENT = "1.3.6.1.4.1.28284.6.1.1.49.1.1";

    private static final String SCHEMA_BASE =
            "http://pub.e-tervis.ee/standards2/Schema/V3/HL7-ORG-V3-2006-NORMATIVE/processable/multicacheschemas/";

    private static final Map<Class<?>, String> INTERACTIONS = Map.of(
            RCMRIN000006UV01.class, "RCMR_IN000006UV01",
            RCMRIN000005UV01.class, "RCMR_IN000005UV01",
            MCCIIN000002UV01.class, "MCCI_IN000002UV01");

    /** The MIME part the national messages wrap a document in; no blank line, as the samples. */
    private static final String MIME_HEADER =
            "MIME-Version: 1.0\ncontent-type: text/xml\ncontent-transfer-encoding: base64\n";

    private CdaMessages() {}

    /**
     * Reads a message: a {@link RCMRIN000006UV01}, {@link RCMRIN000005UV01} or {@link
     * MCCIIN000002UV01}.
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
                    throw new CdaXmlException("the message does not bind to the message classes: " + problems);
                }
                return root instanceof JAXBElement<?> e ? e.getValue() : root;
            } finally {
                reader.close();
            }
        } catch (JAXBException | XMLStreamException ex) {
            throw new CdaXmlException("cannot read the message" + (problems.isEmpty() ? "" : ": " + problems), ex);
        }
    }

    /** Writes a message as UTF-8, formatted, with its national {@code xsi:schemaLocation}. */
    public static byte[] toBytes(Object message) {
        String interaction = INTERACTIONS.get(message.getClass());
        if (interaction == null) {
            throw new IllegalArgumentException("not a national document message: " + message.getClass());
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
            throw new CdaXmlException("cannot write the message", ex);
        }
    }

    /**
     * A serialized CDA document as the {@code clinicalDocument/text} of a status change: a MIME
     * part ({@code text/xml}, base64, lines of 76) in a {@code text/plain} {@code ED}, the form of
     * the national samples. The bytes are carried as they are — encode exactly what was sealed.
     */
    public static ED embed(byte[] document) {
        StringBuilder body = new StringBuilder("\n").append(MIME_HEADER);
        String encoded = Base64.getMimeEncoder(76, new byte[] {'\n'}).encodeToString(document);
        body.append(encoded).append('\n');
        ED text = new ED();
        text.setMediaType("text/plain");
        text.getContent().add(body.toString());
        return text;
    }

    /** The document bytes of an {@link #embed embedded} MIME part. */
    public static byte[] extract(ED text) {
        StringBuilder all = new StringBuilder();
        for (Serializable part : text.getContent()) {
            if (part instanceof String s) {
                all.append(s);
            }
        }
        String body = all.toString().replace("\r\n", "\n").strip();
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

    /** The document a status change with content carries. */
    public static byte[] documentOf(RCMRIN000006UV01 message) {
        return message.getControlActProcess().getSubject().stream()
                .map(RCMRIN000006UV01MCAIMT700201UV01Subject2::getClinicalDocument)
                .filter(d -> d != null && d.getText() != null)
                .findFirst()
                .map(d -> extract(d.getText()))
                .orElseThrow(() -> new CdaXmlException("the message carries no document"));
    }

    /** An acknowledgement as an outcome. */
    public record Acknowledgement(String typeCode, String targetMessageId, List<Detail> details) {

        public Acknowledgement {
            details = List.copyOf(details);
        }

        /** {@code AA} (and its commit variant {@code CA}): accepted. */
        public boolean accepted() {
            return "AA".equals(typeCode) || "CA".equals(typeCode);
        }

        /** One {@code acknowledgementDetail}: {@code E} / {@code W} / {@code I}, code, text, locations. */
        public record Detail(String typeCode, String code, String text, List<String> location) {}
    }

    public static Acknowledgement acknowledgement(MCCIIN000002UV01 message) {
        MCCIMT000200UV01Acknowledgement ack = message.getAcknowledgement().stream()
                .findFirst()
                .orElseThrow(() -> new CdaXmlException("the acknowledgement message carries no acknowledgement"));
        List<Acknowledgement.Detail> details = new ArrayList<>();
        for (MCCIMT000200UV01AcknowledgementDetail d : ack.getAcknowledgementDetail()) {
            details.add(new Acknowledgement.Detail(
                    code(d.getTypeCode()),
                    d.getCode() == null ? null : d.getCode().getCode(),
                    d.getText() == null ? null : text(d.getText()),
                    d.getLocation().stream().map(CdaMessages::text).toList()));
        }
        String target = Optional.ofNullable(ack.getTargetMessage())
                .map(t -> t.getId())
                .map(II::getExtension)
                .orElse(null);
        return new Acknowledgement(code(ack.getTypeCode()), target, details);
    }

    private static String code(CS cs) {
        return cs == null ? null : cs.getCode();
    }

    private static String text(ED ed) {
        StringBuilder out = new StringBuilder();
        for (Serializable part : ed.getContent()) {
            if (part instanceof String s) {
                out.append(s);
            }
        }
        return out.toString().strip();
    }

    private static final class Holder {
        static final JAXBContext CONTEXT = createContext();
        static final XMLInputFactory INPUT = createInputFactory();

        private static JAXBContext createContext() {
            try {
                return JAXBContext.newInstance(org.helex.forge.cda.message.ObjectFactory.class);
            } catch (JAXBException ex) {
                throw new IllegalStateException("cannot build the HL7 message JAXB context", ex);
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
                case XMLConstants.W3C_XML_SCHEMA_INSTANCE_NS_URI -> "xsi";
                default -> suggestion;
            };
        }

        @Override
        public String[] getPreDeclaredNamespaceUris() {
            return new String[] {XMLConstants.W3C_XML_SCHEMA_INSTANCE_NS_URI};
        }
    }
}
