package org.helex.forge.xroad.soap;

import java.io.StringReader;
import java.io.StringWriter;
import javax.xml.XMLConstants;
import javax.xml.parsers.DocumentBuilder;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.transform.OutputKeys;
import javax.xml.transform.Transformer;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.dom.DOMSource;
import javax.xml.transform.stream.StreamResult;
import org.helex.forge.xroad.XRoadClientId;
import org.helex.forge.xroad.XRoadException;
import org.helex.forge.xroad.XRoadServiceId;
import org.w3c.dom.Document;
import org.w3c.dom.Element;
import org.w3c.dom.Node;
import org.w3c.dom.NodeList;
import org.xml.sax.InputSource;

/**
 * Builds X-Road v4 SOAP request envelopes (SOAP 1.1 + the {@code xrd}/{@code id} header
 * elements) and extracts the response body element. The service body itself is bound by the
 * Jackson XML mapper; this class only wraps/unwraps the envelope and surfaces SOAP faults.
 */
public final class SoapEnvelope {

    public static final String SOAP_NS = "http://schemas.xmlsoap.org/soap/envelope/";
    public static final String XROAD_NS = "http://x-road.eu/xsd/xroad.xsd";
    public static final String ID_NS = "http://x-road.eu/xsd/identifiers";

    private SoapEnvelope() {}

    /** Assemble the full request envelope. {@code bodyXml} is the already-serialised service record. */
    public static String buildRequest(
            XRoadClientId client, XRoadServiceId service, String userId, String messageId, String bodyXml) {
        StringBuilder sb = new StringBuilder(512);
        sb.append("<soapenv:Envelope")
                .append(" xmlns:soapenv=\"")
                .append(SOAP_NS)
                .append('"')
                .append(" xmlns:xrd=\"")
                .append(XROAD_NS)
                .append('"')
                .append(" xmlns:id=\"")
                .append(ID_NS)
                .append("\">");
        sb.append("<soapenv:Header>");
        sb.append("<xrd:client id:objectType=\"SUBSYSTEM\">");
        idParts(sb, client.xRoadInstance(), client.memberClass(), client.memberCode(), client.subsystemCode());
        sb.append("</xrd:client>");
        sb.append("<xrd:service id:objectType=\"SERVICE\">");
        idParts(sb, service.xRoadInstance(), service.memberClass(), service.memberCode(), service.subsystemCode());
        sb.append("<id:serviceCode>").append(escape(service.serviceCode())).append("</id:serviceCode>");
        if (service.serviceVersion() != null && !service.serviceVersion().isBlank()) {
            sb.append("<id:serviceVersion>")
                    .append(escape(service.serviceVersion()))
                    .append("</id:serviceVersion>");
        }
        sb.append("</xrd:service>");
        sb.append("<xrd:id>").append(escape(messageId)).append("</xrd:id>");
        sb.append("<xrd:userId>").append(escape(userId)).append("</xrd:userId>");
        sb.append("<xrd:protocolVersion>4.0</xrd:protocolVersion>");
        sb.append("</soapenv:Header>");
        sb.append("<soapenv:Body>").append(bodyXml).append("</soapenv:Body>");
        sb.append("</soapenv:Envelope>");
        return sb.toString();
    }

    private static void idParts(
            StringBuilder sb, String instance, String memberClass, String memberCode, String subsystem) {
        sb.append("<id:xRoadInstance>").append(escape(instance)).append("</id:xRoadInstance>");
        sb.append("<id:memberClass>").append(escape(memberClass)).append("</id:memberClass>");
        sb.append("<id:memberCode>").append(escape(memberCode)).append("</id:memberCode>");
        if (subsystem != null && !subsystem.isBlank()) {
            sb.append("<id:subsystemCode>").append(escape(subsystem)).append("</id:subsystemCode>");
        }
    }

    /**
     * Returns the first element child of {@code <soapenv:Body>} serialised as XML — the service
     * response element ready for Jackson binding. Throws {@link XRoadException} on a SOAP fault or
     * a malformed/empty body.
     */
    public static String extractBodyChild(String envelopeXml) {
        Document doc = parse(envelopeXml);
        NodeList faults = doc.getElementsByTagNameNS(SOAP_NS, "Fault");
        if (faults.getLength() > 0) {
            Element fault = (Element) faults.item(0);
            throw new XRoadException(
                    "SOAP fault: " + childText(fault, "faultstring"), childText(fault, "faultcode"), null);
        }
        NodeList bodies = doc.getElementsByTagNameNS(SOAP_NS, "Body");
        if (bodies.getLength() == 0) {
            throw new XRoadException("X-Road response has no SOAP Body");
        }
        Node child = firstElement(bodies.item(0));
        if (child == null) {
            throw new XRoadException("X-Road response Body is empty");
        }
        return serialize(child);
    }

    private static Document parse(String xml) {
        try {
            DocumentBuilder db = newSecureFactory().newDocumentBuilder();
            return db.parse(new InputSource(new StringReader(xml)));
        } catch (Exception e) {
            throw new XRoadException("Failed to parse X-Road response XML", e);
        }
    }

    private static DocumentBuilderFactory newSecureFactory() throws Exception {
        DocumentBuilderFactory f = DocumentBuilderFactory.newInstance();
        f.setNamespaceAware(true);
        f.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
        f.setFeature(XMLConstants.FEATURE_SECURE_PROCESSING, true);
        f.setExpandEntityReferences(false);
        return f;
    }

    private static Node firstElement(Node parent) {
        for (Node n = parent.getFirstChild(); n != null; n = n.getNextSibling()) {
            if (n.getNodeType() == Node.ELEMENT_NODE) return n;
        }
        return null;
    }

    private static String childText(Element parent, String localName) {
        NodeList ns = parent.getElementsByTagName(localName);
        if (ns.getLength() > 0) return ns.item(0).getTextContent();
        // SOAP 1.1 fault children are namespace-less, but be lenient:
        for (Node n = parent.getFirstChild(); n != null; n = n.getNextSibling()) {
            if (n.getNodeType() == Node.ELEMENT_NODE && localName.equals(n.getLocalName())) {
                return n.getTextContent();
            }
        }
        return "";
    }

    private static String serialize(Node node) {
        try {
            TransformerFactory tf = TransformerFactory.newInstance();
            tf.setAttribute(XMLConstants.ACCESS_EXTERNAL_DTD, "");
            tf.setAttribute(XMLConstants.ACCESS_EXTERNAL_STYLESHEET, "");
            Transformer t = tf.newTransformer();
            t.setOutputProperty(OutputKeys.OMIT_XML_DECLARATION, "yes");
            StringWriter sw = new StringWriter();
            t.transform(new DOMSource(node), new StreamResult(sw));
            return sw.toString();
        } catch (Exception e) {
            throw new XRoadException("Failed to serialise X-Road response body", e);
        }
    }

    private static String escape(String s) {
        if (s == null) return "";
        StringBuilder out = new StringBuilder(s.length());
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '&' -> out.append("&amp;");
                case '<' -> out.append("&lt;");
                case '>' -> out.append("&gt;");
                case '"' -> out.append("&quot;");
                case '\'' -> out.append("&apos;");
                default -> out.append(c);
            }
        }
        return out.toString();
    }
}
