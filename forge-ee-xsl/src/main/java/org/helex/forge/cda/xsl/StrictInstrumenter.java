package org.helex.forge.cda.xsl;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.xml.XMLConstants;
import javax.xml.parsers.DocumentBuilder;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.parsers.ParserConfigurationException;
import org.w3c.dom.Document;
import org.w3c.dom.Element;
import org.w3c.dom.Node;
import org.xml.sax.SAXException;

/**
 * Marks the reviewed structural sites of a pinned stylesheet module so reconstruction can tell trusted stylesheet
 * output from everything else. Runs on the module's bytes after their digest is checked and the {@code msxsl}
 * dialect is mapped, before Saxon compiles them; the vendored files themselves never change.
 *
 * <p>A literal result element named by a record gets {@code data-forge-strict="{$forge-strict-nonce}:RECORD"}; an
 * {@code xsl:element} gets the same attribute through a first-child {@code xsl:attribute}. The nonce is a per-render
 * secret passed as a stylesheet parameter, so a document cannot forge a marker by copying the attribute into its
 * narrative, and the compiled stylesheet stays reusable. A {@code DROP} site also loses its content: the stylesheet
 * never writes what reconstruction would remove, so a document cannot use a dropped container (the raw source copy in
 * a comment, for one) to carry markup out of it. An {@code ALWAYS} record marks nothing: it makes one condition on the
 * document's version always hold, so it can only add what the stylesheet itself draws for an older document.
 */
final class StrictInstrumenter {
    static final String MARKER = "data-forge-strict";
    static final String NONCE_PARAM = "forge-strict-nonce";
    static final String XSL = "http://www.w3.org/1999/XSL/Transform";
    /** The one condition an {@code ALWAYS} record may name: that the document is of an older version. */
    static final java.util.regex.Pattern VERSION =
            java.util.regex.Pattern.compile("number\\(\\$documentVersion\\) < [1-9]");

    private StrictInstrumenter() {}

    /**
     * The instrumented module.
     *
     * @param entryModule whether this is the entry stylesheet, which declares the nonce parameter
     * @param emptyDrops whether {@code DROP} sites lose their content (always in production; off only for the audit
     *     comparison against the published render)
     * @throws IllegalStateException when a record does not name an element of this module, or its style, exactly
     */
    static Document instrument(
            byte[] module, List<StrictCatalogue.Record> records, boolean entryModule, boolean emptyDrops)
            throws IOException, SAXException {
        Document doc = parse(module);
        Element root = doc.getDocumentElement();
        if (!XSL.equals(root.getNamespaceURI())
                || !("stylesheet".equals(root.getLocalName()) || "transform".equals(root.getLocalName()))) {
            throw new IllegalStateException("not a stylesheet module");
        }
        if (records.isEmpty() && !entryModule) return doc;
        Map<String, Element> byPath = new HashMap<>();
        index(root, "/" + clark(root) + "[1]", byPath);
        for (StrictCatalogue.Record record : records) {
            Element site = byPath.get(record.path());
            if (site == null || !record.tag().equals(site.getLocalName())) {
                throw new IllegalStateException("catalogue record " + record.id() + " names no such site");
            }
            String value = "{$" + NONCE_PARAM + "}:" + record.id();
            if (record.action() == StrictCatalogue.Action.ALWAYS) {
                if (!XSL.equals(site.getNamespaceURI())
                        || !VERSION.matcher(site.getAttribute("test")).matches()) {
                    throw new IllegalStateException("catalogue record " + record.id() + " names another condition");
                }
                site.setAttribute("test", "true()");
            } else if (XSL.equals(site.getNamespaceURI())) {
                if (!"element".equals(site.getLocalName())) {
                    throw new IllegalStateException("catalogue record " + record.id() + " names an instruction");
                }
                if (record.action() == StrictCatalogue.Action.DROP && emptyDrops) clear(site);
                Element attribute = doc.createElementNS(XSL, "xsl:attribute");
                attribute.setAttribute("name", MARKER);
                Element valueOf = doc.createElementNS(XSL, "xsl:value-of");
                valueOf.setAttribute("select", "concat($" + NONCE_PARAM + ", ':" + record.id() + "')");
                attribute.appendChild(valueOf);
                site.insertBefore(attribute, site.getFirstChild());
            } else {
                if (site.hasAttributeNS(null, MARKER)) {
                    throw new IllegalStateException("catalogue record " + record.id() + " is already marked");
                }
                if (record.style() != null && !record.style().equals(site.getAttribute("style"))) {
                    throw new IllegalStateException("catalogue record " + record.id() + " names another style");
                }
                if (record.action() == StrictCatalogue.Action.DROP && emptyDrops) clear(site);
                site.setAttributeNS(null, MARKER, value);
            }
        }
        if (entryModule) declareNonce(doc, root);
        return doc;
    }

    /** {@code <xsl:param name="forge-strict-nonce"/>} after the module's last top-level import. */
    private static void declareNonce(Document doc, Element root) {
        Element lastImport = null;
        for (Node n = root.getFirstChild(); n != null; n = n.getNextSibling()) {
            if (n instanceof Element e && XSL.equals(e.getNamespaceURI()) && "import".equals(e.getLocalName())) {
                lastImport = e;
            }
        }
        Node before = lastImport == null ? root.getFirstChild() : lastImport.getNextSibling();
        Element param = doc.createElementNS(XSL, "xsl:param");
        param.setAttribute("name", NONCE_PARAM);
        param.setAttribute("select", "''");
        root.insertBefore(param, before);
    }

    private static void clear(Element site) {
        while (site.getFirstChild() != null) site.removeChild(site.getFirstChild());
    }

    /** Element paths as the structural inventory writes them: a Clark name and a 1-based same-name sibling index. */
    private static void index(Element element, String path, Map<String, Element> byPath) {
        byPath.put(path, element);
        Map<String, Integer> counts = new HashMap<>();
        List<Element> children = new ArrayList<>();
        for (Node n = element.getFirstChild(); n != null; n = n.getNextSibling()) {
            if (n instanceof Element e) children.add(e);
        }
        for (Element child : children) {
            String name = clark(child);
            int n = counts.merge(name, 1, Integer::sum);
            index(child, path + "/" + name + "[" + n + "]", byPath);
        }
    }

    private static String clark(Element e) {
        String ns = e.getNamespaceURI();
        return ns == null || ns.isEmpty() ? e.getLocalName() : "{" + ns + "}" + e.getLocalName();
    }

    private static Document parse(byte[] bytes) throws IOException, SAXException {
        try {
            DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
            factory.setNamespaceAware(true);
            factory.setFeature(XMLConstants.FEATURE_SECURE_PROCESSING, true);
            factory.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
            factory.setFeature("http://xml.org/sax/features/external-general-entities", false);
            factory.setFeature("http://xml.org/sax/features/external-parameter-entities", false);
            factory.setFeature("http://apache.org/xml/features/nonvalidating/load-external-dtd", false);
            factory.setXIncludeAware(false);
            factory.setExpandEntityReferences(false);
            DocumentBuilder builder = factory.newDocumentBuilder();
            builder.setEntityResolver((publicId, systemId) -> {
                throw new SAXException("RESOURCE_DENIED");
            });
            builder.setErrorHandler(new org.xml.sax.helpers.DefaultHandler() {
                @Override
                public void error(org.xml.sax.SAXParseException ex) throws SAXException {
                    throw ex;
                }

                @Override
                public void fatalError(org.xml.sax.SAXParseException ex) throws SAXException {
                    throw ex;
                }
            });
            return builder.parse(new ByteArrayInputStream(bytes));
        } catch (ParserConfigurationException ex) {
            throw new SAXException("RESOURCE_DENIED");
        }
    }
}
