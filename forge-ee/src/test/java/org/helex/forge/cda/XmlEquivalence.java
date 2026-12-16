package org.helex.forge.cda;

import java.io.ByteArrayInputStream;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.TreeMap;
import javax.xml.XMLConstants;
import javax.xml.parsers.DocumentBuilderFactory;
import org.w3c.dom.Attr;
import org.w3c.dom.Document;
import org.w3c.dom.Element;
import org.w3c.dom.NamedNodeMap;
import org.w3c.dom.Node;

/**
 * Compares two XML documents as information, not as bytes: what a schema-bound reader can be
 * expected to give back. Equal means
 *
 * <ul>
 *   <li>the same elements in the same order, compared by namespace URI + local name (the prefix is
 *       irrelevant);
 *   <li>the same attributes, by namespace URI + local name, with whitespace-collapsed values;
 *       namespace declarations are not attributes; {@code xsi:type} is compared as the QName it
 *       resolves to, so {@code ext:CD} under two different prefixes is the same value;
 *   <li>the same text, with whitespace collapsed; whitespace-only text is formatting, not content;
 *   <li>an {@code xsi:type} the original has and the copy lacks is redundant: it named the type
 *       the schema already declares there ({@code <translation xsi:type="CD">}). A JAXB writer
 *       leaves {@code xsi:type} out exactly when the bound class is the declared one, and the
 *       strict reader has bound the original's {@code xsi:type} or failed — so the copy lacks it
 *       only when it carried no information;
 *   <li>{@code xsi:nil="false"} equals no {@code xsi:nil} at all — XML Schema defines it so — and a
 *       JAXB writer never writes it (the national messages put it on {@code clinicalDocument});
 *   <li>comments and processing instructions ignored — they are not part of the document's data
 *       (the national samples carry the {@code xml-stylesheet} PI and explanatory comments).
 * </ul>
 */
final class XmlEquivalence {

    private static final String XSI = XMLConstants.W3C_XML_SCHEMA_INSTANCE_NS_URI;
    private static final String XSI_TYPE = "{" + XSI + "}type";
    private static final String XSI_NIL = "{" + XSI + "}nil";

    private XmlEquivalence() {}

    /** The first difference as {@code path: reason}, or empty when the documents are equivalent. */
    static Optional<String> firstDifference(byte[] expected, byte[] actual) {
        Element e = parse(expected).getDocumentElement();
        Element a = parse(actual).getDocumentElement();
        return compare(e, a, "/" + e.getLocalName());
    }

    private static Optional<String> compare(Element e, Element a, String path) {
        if (!same(e.getNamespaceURI(), a.getNamespaceURI()) || !e.getLocalName().equals(a.getLocalName())) {
            return Optional.of(path + ": element " + name(e) + " became " + name(a));
        }
        Map<String, String> ea = attributes(e);
        Map<String, String> aa = attributes(a);
        if (!aa.containsKey(XSI_TYPE)) {
            ea.remove(XSI_TYPE);
        }
        ea.remove(XSI_NIL, "false");
        aa.remove(XSI_NIL, "false");
        if (!ea.equals(aa)) {
            return Optional.of(path + ": attributes " + ea + " became " + aa);
        }
        List<Node> ec = children(e);
        List<Node> ac = children(a);
        int elementIndex = 0;
        for (int i = 0; i < Math.max(ec.size(), ac.size()); i++) {
            Node en = i < ec.size() ? ec.get(i) : null;
            Node an = i < ac.size() ? ac.get(i) : null;
            if (en == null || an == null) {
                return Optional.of(path + ": child " + describe(en) + " became " + describe(an));
            }
            if (en.getNodeType() != an.getNodeType()) {
                return Optional.of(path + ": " + describe(en) + " became " + describe(an));
            }
            if (en instanceof Element ee) {
                elementIndex++;
                Optional<String> d =
                        compare(ee, (Element) an, path + "/" + ee.getLocalName() + "[" + elementIndex + "]");
                if (d.isPresent()) {
                    return d;
                }
            } else if (!collapse(en.getNodeValue()).equals(collapse(an.getNodeValue()))) {
                return Optional.of(path + ": text " + describe(en) + " became " + describe(an));
            }
        }
        return Optional.empty();
    }

    private static Map<String, String> attributes(Element el) {
        Map<String, String> out = new TreeMap<>();
        NamedNodeMap attrs = el.getAttributes();
        for (int i = 0; i < attrs.getLength(); i++) {
            Attr at = (Attr) attrs.item(i);
            if (XMLConstants.XMLNS_ATTRIBUTE_NS_URI.equals(at.getNamespaceURI())) {
                continue;
            }
            String value = collapse(at.getValue());
            if (XSI.equals(at.getNamespaceURI()) && "type".equals(at.getLocalName())) {
                value = resolveQName(el, value);
            }
            out.put("{" + nullToEmpty(at.getNamespaceURI()) + "}" + at.getLocalName(), value);
        }
        return out;
    }

    private static String resolveQName(Element el, String qname) {
        int colon = qname.indexOf(':');
        String prefix = colon < 0 ? null : qname.substring(0, colon);
        String local = colon < 0 ? qname : qname.substring(colon + 1);
        return "{" + nullToEmpty(el.lookupNamespaceURI(prefix)) + "}" + local;
    }

    /** Element children and non-blank text, in document order; comments and PIs dropped. */
    private static List<Node> children(Element el) {
        List<Node> out = new ArrayList<>();
        for (Node n = el.getFirstChild(); n != null; n = n.getNextSibling()) {
            switch (n.getNodeType()) {
                case Node.ELEMENT_NODE -> out.add(n);
                case Node.TEXT_NODE, Node.CDATA_SECTION_NODE -> {
                    if (!collapse(n.getNodeValue()).isEmpty()) {
                        out.add(n);
                    }
                }
                default -> {}
            }
        }
        return mergeAdjacentText(out);
    }

    /** A comment between two runs of text splits one text into two nodes; rejoin them. */
    private static List<Node> mergeAdjacentText(List<Node> nodes) {
        List<Node> out = new ArrayList<>();
        for (Node n : nodes) {
            Node last = out.isEmpty() ? null : out.getLast();
            if (last != null && last.getNodeType() != Node.ELEMENT_NODE && n.getNodeType() != Node.ELEMENT_NODE) {
                Node merged = last.cloneNode(false);
                merged.setNodeValue(last.getNodeValue() + " " + n.getNodeValue());
                out.set(out.size() - 1, merged);
            } else {
                out.add(n);
            }
        }
        return out;
    }

    private static String collapse(String s) {
        return s == null ? "" : s.strip().replaceAll("\\s+", " ");
    }

    private static String describe(Node n) {
        if (n == null) {
            return "(nothing)";
        }
        if (n instanceof Element el) {
            return "<" + name(el) + ">";
        }
        String v = collapse(n.getNodeValue());
        return "\"" + (v.length() > 80 ? v.substring(0, 80) + "…" : v) + "\"";
    }

    private static String name(Element el) {
        return "{" + nullToEmpty(el.getNamespaceURI()) + "}" + el.getLocalName();
    }

    private static boolean same(String a, String b) {
        return nullToEmpty(a).equals(nullToEmpty(b));
    }

    private static String nullToEmpty(String s) {
        return s == null ? "" : s;
    }

    private static Document parse(byte[] xml) {
        try {
            DocumentBuilderFactory f = DocumentBuilderFactory.newInstance();
            f.setNamespaceAware(true);
            f.setFeature(XMLConstants.FEATURE_SECURE_PROCESSING, true);
            f.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
            return f.newDocumentBuilder().parse(new ByteArrayInputStream(xml));
        } catch (Exception ex) {
            throw new IllegalStateException("unparseable XML", ex);
        }
    }
}
