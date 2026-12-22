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

    /** Stands between two values while they are compared; a document that holds it can only be refused more often. */
    private static final String BETWEEN = "\uE000";

    /** Two attributes of one element that a page writes side by side. */
    private static final String[][] PAIRS = {{"@value", "@unit"}, {"@code", "@displayName"}};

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
            } else if (record.action() == StrictCatalogue.Action.NAME) {
                named.put(record, site);
            } else if (record.action() == StrictCatalogue.Action.ADEQUACY) {
                addAdequacy(site, record);
            } else if (record.action().guardsALoop()) {
                guard(site, record);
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
        // Last: the heading it copies has its own markers by now.
        named.forEach((record, site) -> addName(site, record));
        guardPairs(root);
        if (entryModule) declareNonce(doc, root);
        return doc;
    }

    /** Before a loop that writes its values without anything between them, the check that nothing is misread (rule 22). */
    private static void guard(Element loop, StrictCatalogue.Record record) {
        if (!XSL.equals(loop.getNamespaceURI()) || !"for-each".equals(loop.getLocalName())) {
            throw new IllegalStateException("catalogue record " + record.id() + " names no loop");
        }
        String values = "(" + loop.getAttribute("select") + ")";
        if (record.action() == StrictCatalogue.Action.APART && loopBefore(loop) instanceof Element before)
            values = "(" + before.getAttribute("select") + ", " + loop.getAttribute("select") + ")";
        refuseWhen(
                loop,
                record.action() == StrictCatalogue.Action.SINGLE
                        ? "count(" + values
                                + "[@value or @code or @displayName or .//@value or normalize-space(.)]) > 1"
                        : "matches(string-join(for $n in " + values + " return concat('" + BETWEEN
                                + "', normalize-space($n)), ''), '[0-9][-.,/]?" + BETWEEN + "+[-.,/]?[0-9]')",
                "values would run together");
    }

    /** The loop that stands directly before this one, so that its last text touches the first one of this, or null. */
    private static Element loopBefore(Element loop) {
        Node n = loop.getPreviousSibling();
        while (n instanceof org.w3c.dom.Comment
                || n instanceof org.w3c.dom.Text t && t.getData().isBlank()) n = n.getPreviousSibling();
        return n instanceof Element e && XSL.equals(e.getNamespaceURI()) && "for-each".equals(e.getLocalName())
                ? e
                : null;
    }

    /**
     * Where a stylesheet writes {@code P/@value} and then {@code P/@unit}, each is taken from the first element that has
     * it. With several elements at P a number could get the unit of another, and a code the name of another: such a
     * document is refused (rule 22). This needs no record, since it can only refuse.
     */
    private static void guardPairs(Element root) {
        var written = new java.util.LinkedHashMap<Element, String>();
        collectValues(root, written);
        written.forEach((second, select) -> {
            for (String[] pair : PAIRS) {
                if (!select.endsWith("/" + pair[1])) continue;
                String path = select.substring(0, select.length() - pair[1].length() - 1);
                boolean both = written.entrySet().stream()
                        .anyMatch(first -> first.getValue().equals(path + "/" + pair[0])
                                && context(first.getKey()) == context(second));
                if (both) {
                    refuseWhen(
                            second,
                            "count((" + path + ")[" + pair[0] + "][1] | (" + path + ")[" + pair[1] + "][1]) > 1",
                            "a value and its " + pair[1] + " are of different elements");
                }
            }
        });
    }

    private static void collectValues(Element element, Map<Element, String> into) {
        if (XSL.equals(element.getNamespaceURI()) && "value-of".equals(element.getLocalName()))
            into.put(element, element.getAttribute("select").trim());
        for (Node n = element.getFirstChild(); n != null; n = n.getNextSibling())
            if (n instanceof Element e) collectValues(e, into);
    }

    /** The loop or template that decides from where the paths of this instruction start. */
    private static Node context(Element instruction) {
        Node n = instruction.getParentNode();
        while (n instanceof Element e
                && !(XSL.equals(e.getNamespaceURI())
                        && java.util.Set.of("for-each", "template").contains(e.getLocalName()))) n = n.getParentNode();
        return n;
    }

    private static void refuseWhen(Element before, String test, String reason) {
        Element check = condition(before, test);
        Element refusal = before.getOwnerDocument().createElementNS(XSL, "xsl:value-of");
        refusal.setAttribute("select", "error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), '" + reason + "')");
        check.appendChild(refusal);
        before.getParentNode().insertBefore(check, before);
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
        value.setAttribute("select", "@displayName");
        each.appendChild(value);
        td.appendChild(each);
        return td;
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
