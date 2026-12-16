package org.helex.forge.cda;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import javax.xml.XMLConstants;
import javax.xml.namespace.NamespaceContext;
import javax.xml.xpath.XPathConstants;
import javax.xml.xpath.XPathExpression;
import javax.xml.xpath.XPathExpressionException;
import javax.xml.xpath.XPathFactory;
import org.w3c.dom.Attr;
import org.w3c.dom.Document;
import org.w3c.dom.Node;
import org.w3c.dom.NodeList;

/** Ready-made {@link CdaNormalizer}s. */
public final class CdaNormalizers {

    /** The prefixes the XPath expressions here may use. */
    private static final Map<String, String> PREFIXES = Map.of(
            "v3", CdaXml.V3_NAMESPACE,
            "ext", CdaXml.EXT_NAMESPACE,
            "xsi", XMLConstants.W3C_XML_SCHEMA_INSTANCE_NS_URI);

    private CdaNormalizers() {}

    /**
     * Removes every node the XPath 1.0 {@code expression} selects — elements with their content,
     * or attributes. The prefixes {@code v3} ({@code urn:hl7-org:v3}), {@code ext} (the national
     * extension) and {@code xsi} are bound; e.g. {@code //v3:procedure/ext:specimen}.
     *
     * @throws IllegalArgumentException when the expression does not compile — at configuration
     *     time, not on the first document
     */
    public static CdaNormalizer remove(String name, String expression, String reason) {
        XPathExpression compiled = compile(name, expression);
        return new CdaNormalizer() {
            @Override
            public String name() {
                return name;
            }

            @Override
            public void normalize(Document document, Changes changes) {
                for (Node node : select(compiled, document, name)) {
                    changes.record(node, reason);
                    if (node instanceof Attr attr) {
                        attr.getOwnerElement().removeAttributeNode(attr);
                    } else if (node.getParentNode() != null) {
                        // The indentation before the element goes with it, so no blank line stays.
                        Node before = node.getPreviousSibling();
                        if (before != null
                                && before.getNodeType() == Node.TEXT_NODE
                                && before.getNodeValue().isBlank()) {
                            node.getParentNode().removeChild(before);
                        }
                        node.getParentNode().removeChild(node);
                    }
                }
            }
        };
    }

    private static XPathExpression compile(String name, String expression) {
        try {
            var xpath = XPathFactory.newInstance().newXPath();
            xpath.setNamespaceContext(new NamespaceContext() {
                @Override
                public String getNamespaceURI(String prefix) {
                    return PREFIXES.getOrDefault(prefix, XMLConstants.NULL_NS_URI);
                }

                @Override
                public String getPrefix(String namespaceUri) {
                    return null;
                }

                @Override
                public Iterator<String> getPrefixes(String namespaceUri) {
                    return List.<String>of().iterator();
                }
            });
            return xpath.compile(expression);
        } catch (XPathExpressionException ex) {
            throw new IllegalArgumentException("normalizer " + name + ": invalid XPath " + expression, ex);
        }
    }

    /** All matches first, then the caller mutates: removing while iterating a live list skips nodes. */
    private static List<Node> select(XPathExpression expression, Document document, String name) {
        try {
            NodeList nodes = (NodeList) expression.evaluate(document, XPathConstants.NODESET);
            List<Node> out = new ArrayList<>(nodes.getLength());
            for (int i = 0; i < nodes.getLength(); i++) {
                out.add(nodes.item(i));
            }
            return out;
        } catch (XPathExpressionException ex) {
            throw new CdaXmlException("normalizer " + name + " failed", ex);
        }
    }
}
