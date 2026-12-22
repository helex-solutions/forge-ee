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
 * document's version always hold, so it can only add what the stylesheet itself draws for an older document. {@code NAME}
 * and {@code ADEQUACY} records mark nothing either: each puts one fixed instruction of ours after its site. All three
 * are refused outside the pathology table, and an {@code ALWAYS} record also where its condition guards more than cells.
 */
final class StrictInstrumenter {
    static final String MARKER = "data-forge-strict";
    static final String NONCE_PARAM = "forge-strict-nonce";
    static final String XSL = "http://www.w3.org/1999/XSL/Transform";
    static final String REFERRAL_TYPE =
            "(urn:code/@code ='63.5') or (urn:code/@code ='63.6') or (urn:code/@code ='63.7')";
    /**
     * The conditions an {@code ALWAYS} or {@code NAME} record may name: that the document is of an older version, or the
     * one {@code saatekiri.xsl} 9.0 has in its place, which compares the wrong code and never holds.
     */
    static final java.util.regex.Pattern VERSION = java.util.regex.Pattern.compile(
            "number\\(\\$documentVersion\\) < [1-9]|" + java.util.regex.Pattern.quote(REFERRAL_TYPE));

    /** Whether the row of a pathology examination does not name it by an alternative code. */
    private static final String UNNAMED = "[not(urn:code/urn:translation[normalize-space(@displayName)])]";

    /**
     * The adequacy of a specimen. {@code epikriis.xsl} 9.0 also asks for the published code list. Its column is there in
     * any case, but here a value of another list would leave the reader without the column and without a sign of it.
     */
    private static final String ADEQUATE =
            "ext:specimen/ext:subjectOf1/ext:specimenObservationEvent" + "[ext:code/@code='SPECVALUE']/ext:value";

    /** The name of a coded value. */
    private static final String NAME = "@displayName";

    private static final String PATHOLOGY = "PatoloogiaUuringud";
    private static final java.util.Set<String> CHOOSES =
            java.util.Set.of("if", "choose", "when", "otherwise", "for-each");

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
        Map<StrictCatalogue.Record, Element> named = new java.util.LinkedHashMap<>();
        for (StrictCatalogue.Record record : records) {
            Element site = byPath.get(record.path());
            if (site == null || !record.tag().equals(site.getLocalName())) {
                throw new IllegalStateException("catalogue record " + record.id() + " names no such site");
            }
            if (record.action().addsToThePage() && !inPathology(site))
                throw new IllegalStateException("catalogue record " + record.id() + " is not in the pathology table");
            String value = "{$" + NONCE_PARAM + "}:" + record.id();
            if (record.action() == StrictCatalogue.Action.ALWAYS) {
                if (!XSL.equals(site.getNamespaceURI())
                        || !VERSION.matcher(site.getAttribute("test")).matches()
                        || !writesOnlyCells(site)) {
                    throw new IllegalStateException("catalogue record " + record.id() + " names another condition");
                }
                site.setAttribute("test", "true()");
                nameUnnamed(site);
            } else if (record.action() == StrictCatalogue.Action.NAME) {
                named.put(record, site);
            } else if (record.action() == StrictCatalogue.Action.ADEQUACY) {
                addAdequacy(site, record);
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
                if (record.attributeResult()) addAttributeResults(site, record);
            }
        }
        // Last: the heading it copies has its own markers by now.
        named.forEach((record, site) -> addName(site, record));
        if (entryModule) declareNonce(doc, root);
        return doc;
    }

    /** Whether the site stands in the template that draws the pathology table. */
    private static boolean inPathology(Element site) {
        Node n = site;
        while (n instanceof Element e && !(XSL.equals(e.getNamespaceURI()) && "template".equals(e.getLocalName())))
            n = n.getParentNode();
        return n instanceof Element template && PATHOLOGY.equals(template.getAttribute("name"));
    }

    /** Whether all that this instruction can write is headings and cells: no other element and no text beside them. */
    private static boolean writesOnlyCells(Element instruction) {
        for (Node n = instruction.getFirstChild(); n != null; n = n.getNextSibling()) {
            if (n instanceof org.w3c.dom.Text text && !text.getData().isBlank()) return false;
            if (!(n instanceof Element e)) continue;
            boolean fits = XSL.equals(e.getNamespaceURI())
                    // A variable writes nothing.
                    ? "variable".equals(e.getLocalName()) || CHOOSES.contains(e.getLocalName()) && writesOnlyCells(e)
                    : "th".equals(e.getLocalName()) || "td".equals(e.getLocalName());
            if (!fits) return false;
        }
        return true;
    }

    /**
     * After the condition round the heading or cell with an examination's name, the same for a table in which a result
     * would stand without one: the heading as the stylesheet writes it, and a cell with the name in every row that does
     * not say it, with or without a result.
     */
    private static void addName(Element site, StrictCatalogue.Record record) {
        Element drawn = onlyChild(site);
        String test = site.getAttribute("test");
        if (!XSL.equals(site.getNamespaceURI()) || !VERSION.matcher(test).matches() || drawn == null) {
            throw new IllegalStateException("catalogue record " + record.id() + " names another condition");
        }
        boolean heading = "th".equals(drawn.getLocalName());
        if (!heading && !"td".equals(drawn.getLocalName())) {
            throw new IllegalStateException("catalogue record " + record.id() + " names no heading or cell");
        }
        Element added = condition(
                site,
                "not(" + test + ") and " + (heading ? "" : "ancestor::urn:section[1]/")
                        + "urn:entry/urn:observation[urn:value]" + UNNAMED);
        if (heading) added.appendChild(drawn.cloneNode(true));
        else added.appendChild(cell(site, "self::urn:observation" + UNNAMED + "/urn:code"));
        site.getParentNode().insertBefore(added, site.getNextSibling());
    }

    /** After the heading or cell of a specimen, one with its adequacy, for a table in which a specimen has it. */
    private static void addAdequacy(Element site, StrictCatalogue.Record record) {
        boolean heading = "th".equals(site.getLocalName());
        if (site.getNamespaceURI() != null || !heading && !"td".equals(site.getLocalName())) {
            throw new IllegalStateException("catalogue record " + record.id() + " names no heading or cell");
        }
        Element added =
                condition(site, (heading ? "" : "ancestor::urn:section[1]/") + "urn:entry/urn:observation/" + ADEQUATE);
        if (heading) {
            Element th = site.getOwnerDocument().createElementNS(null, "th");
            th.setTextContent("Proovimaterjali adekvaatsus");
            added.appendChild(th);
        } else added.appendChild(cell(site, ADEQUATE));
        site.getParentNode().insertBefore(added, site.getNextSibling());
    }

    private static Element condition(Element site, String test) {
        Element added = site.getOwnerDocument().createElementNS(XSL, "xsl:if");
        added.setAttribute("test", test);
        return added;
    }

    /** A cell over all rows of its examination, with the {@code displayName} of what {@code select} finds. */
    private static Element cell(Element site, String select) {
        Document doc = site.getOwnerDocument();
        Element td = doc.createElementNS(null, "td");
        td.setAttribute("rowspan", "{$rows}");
        Element each = doc.createElementNS(XSL, "xsl:for-each");
        each.setAttribute("select", select);
        Element value = doc.createElementNS(XSL, "xsl:value-of");
        value.setAttribute("select", NAME);
        each.appendChild(value);
        each.appendChild(unnamed(doc, "."));
        td.appendChild(each);
        return td;
    }

    /**
     * After each name in the cells of a result, the unprocessable words for a value that has none (HTML policy rule 20):
     * an empty cell would say that no result was given.
     */
    private static void nameUnnamed(Element site) {
        for (Node n = site.getFirstChild(); n != null; n = n.getNextSibling()) {
            if (!(n instanceof Element e)) continue;
            String select = e.getAttribute("select");
            if (XSL.equals(e.getNamespaceURI())
                    && "value-of".equals(e.getLocalName())
                    && site.getNamespaceURI() == null
                    && (select.equals(NAME) || select.endsWith("/" + NAME))) {
                String value = select.equals(NAME) ? "." : select.substring(0, select.length() - NAME.length() - 1);
                site.insertBefore(unnamed(site.getOwnerDocument(), value), e.getNextSibling());
            } else nameUnnamed(e);
        }
    }

    /** The place of the words when the element at this path has no name to show; nothing when there is no element. */
    private static Element unnamed(Document doc, String path) {
        Element when = doc.createElementNS(XSL, "xsl:if");
        when.setAttribute("test", path + "/self::*[not(normalize-space(" + NAME + "))]");
        Element place = doc.createElementNS(null, "span");
        place.setAttributeNS(null, MARKER, "{$" + NONCE_PARAM + "}:" + StrictParts.PLACE);
        when.appendChild(place);
        return when;
    }

    /**
     * After each result this cell writes, that result where it has no text: its value and unit, or the unprocessable
     * words when it says something else, such as a code (HTML policy rule 21). As the page does, of the first value only.
     */
    private static void addAttributeResults(Element site, StrictCatalogue.Record record) {
        List<Element> written = new java.util.ArrayList<>();
        for (Node n = site.getFirstChild(); n != null; n = n.getNextSibling()) {
            if (n instanceof Element e
                    && XSL.equals(e.getNamespaceURI())
                    && "value-of".equals(e.getLocalName())
                    && e.getAttribute("select").endsWith("/urn:value")) written.add(e);
            else if (n instanceof Element
                    || n instanceof org.w3c.dom.Text text && !text.getData().isBlank()) written.add(null);
        }
        if (written.isEmpty() || written.contains(null))
            throw new IllegalStateException("catalogue record " + record.id() + " names no cell of results alone");
        for (Element result : written) {
            Element first = instruction(site, "for-each", "select", "(" + result.getAttribute("select") + ")[1]");
            Element bare = instruction(site, "if", "test", "not(normalize-space(.))");
            first.appendChild(bare);
            Element choose = instruction(site, "choose", null, null);
            bare.appendChild(choose);
            Element number = instruction(site, "when", "test", "normalize-space(@value)");
            choose.appendChild(number);
            // The cell may write two results. A space keeps this one apart from the other.
            if (written.size() > 1) number.appendChild(space(site));
            number.appendChild(instruction(site, "value-of", "select", "@value"));
            Element unit = instruction(site, "if", "test", "normalize-space(@unit) and normalize-space(@unit) != '1'");
            unit.appendChild(space(site));
            unit.appendChild(instruction(site, "value-of", "select", "@unit"));
            number.appendChild(unit);
            if (written.size() > 1) number.appendChild(space(site));
            Element other = instruction(
                    site,
                    "when",
                    "test",
                    "descendant-or-self::*/@*[local-name() = 'value' or local-name() = 'code' or local-name() = 'displayName']"
                            + "[normalize-space(.)]");
            Element place = site.getOwnerDocument().createElementNS(null, "span");
            place.setAttributeNS(null, MARKER, "{$" + NONCE_PARAM + "}:" + StrictParts.PLACE);
            other.appendChild(place);
            choose.appendChild(other);
            site.insertBefore(first, result.getNextSibling());
        }
    }

    private static Element instruction(Element site, String name, String attribute, String expression) {
        Element e = site.getOwnerDocument().createElementNS(XSL, "xsl:" + name);
        if (attribute != null) e.setAttribute(attribute, expression);
        return e;
    }

    private static Element space(Element site) {
        Element text = instruction(site, "text", null, null);
        text.setTextContent(" ");
        return text;
    }

    private static Element onlyChild(Element site) {
        Element only = null;
        for (Node n = site.getFirstChild(); n != null; n = n.getNextSibling()) {
            if (!(n instanceof Element e)) continue;
            if (only != null) return null;
            only = e;
        }
        return only;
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
