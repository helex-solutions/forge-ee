package org.helex.forge.cda.xsl;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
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
    /** The processing instruction that stands for a doctype the stylesheet writes itself; its data is the nonce. */
    static final String DOCTYPE = "forge-strict-doctype";

    static final String XSL = "http://www.w3.org/1999/XSL/Transform";
    static final String REFERRAL_TYPE =
            "(urn:code/@code ='63.5') or (urn:code/@code ='63.6') or (urn:code/@code ='63.7')";
    /**
     * The conditions an {@code ALWAYS} or {@code NAME} record may name: that the document is of an older version, or the
     * one {@code saatekiri.xsl} 9.0 has in its place, which compares the wrong code and never holds.
     */
    static final Pattern VERSION =
            Pattern.compile("number\\(\\$documentVersion\\) < [1-9]|" + Pattern.quote(REFERRAL_TYPE));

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

    private static final String UNITS = "Q{urn:forge-strict:units}";

    /** Whether a reference is written with the bounds, the unit or the name of more than one, or as a text and bounds. */
    private static final String MIXED = "count(REF[urn:low/@value or urn:numerator/urn:low/@value][1]"
            + " | REF[urn:high/@value or urn:numerator/urn:high/@value][1] | REF[urn:numerator/@value][1]"
            + " | REF[@displayName][1] | REF[@unit][1] | REF[normalize-space(.)][1]) > 1"
            + " or REF[normalize-space(.)]//@value";

    private static final String RESULT = "urn:entryRelationship/urn:observation/urn:value";

    /** The analyses with a result that the older lab tables put in one row. */
    private static final String RESULTS = "$data/urn:entry/urn:procedure[urn:code/@code = %s]/urn:entryRelationship"
            + "/urn:observation[urn:entryRelationship/urn:observation/urn:value]%s";

    private static final String SAME_PARAMETER = "[urn:code/@code = $ThisParameter]";

    /** The same in the answers of the first versions: the result is of the analysis itself. */
    private static final String OWN_RESULTS =
            "$data/urn:entry/urn:procedure[urn:code/@code = $ThisAnalysis]/urn:entryRelationship/urn:observation";

    private static final String SAME_SPECIMEN =
            "[urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code/@code = $ThisParameter]";

    /**
     * A unit in one spelling, from the unit in the context: those that the specification takes for one unit. The case
     * of a letter stays, but for the litre: these tables print one unit for a row, and {@code G/L} (giga) read as
     * {@code g/L} (gram) would be wrong.
     */
    private static final String UNIT = spelling();

    private static String spelling() {
        String unit = "translate(., '\u00A0\u2044\u2215\u03BC\u00D7l', ' //\u00B5xL')";
        for (String[] one : new String[][] {
            {"\\s*/\\s*", "/"},
            {"10([\u2070\u00B9\u00B2\u00B3\u2074-\u2079]+)", "10*$1"},
            {"^\\s*[x*]\\s*10", "10"},
            {"10[\\^E]([0-9])", "10*$1"},
            {"(^|/)(mcg|ug)", "$1\u00B5g"},
            {"(^|/)u([A-Za-z\\[])", "$1\u00B5$2"},
            {"^\\s*/", "1/"},
            {"mm\\[Hg\\]", "mmHg"},
            {"\u00B0C", "CeL"},
            {"\\[iU\\]", "IU"}
        }) unit = "replace(" + unit + ", '" + one[0] + "', '" + one[1] + "')";
        return "normalize-space(translate(" + unit
                + ", '\u2070\u00B9\u00B2\u00B3\u2074\u2075\u2076\u2077\u2078\u2079', '0123456789'))";
    }

    /** A unit that only names a pure number, so that the unit "1" beside it is no difference. */
    private static final String PURE = "matches(., '^(\\{[^{}]*\\}|INR|pH|\\[pH\\])$', 'i')";

    /** The reference of an analysis as one text; 5 and 5.0 are one number, and the unit "1" is none. */
    private static final String REFERENCE = "string-join(for $v in urn:referenceRange/urn:observationRange/urn:value"
            + " return (string-join(distinct-values($v//@unit/" + UNIT + "[. != '1']), '+'),"
            + " string-join($v//@displayName, '+'),"
            + " for $b in $v//*[@value] | $v[@value] return concat(local-name($b), $b/@inclusive = 'true',"
            + " if (number($b/@value) = number($b/@value)) then string(number($b/@value)) else $b/@value),"
            + " normalize-space($v)), '|')";

    /** The words of a reference, which stand beside its bounds; white space is no difference. */
    private static final String REFERENCE_WORDS =
            "normalize-space(string-join(urn:referenceRange/urn:observationRange/urn:text, ' '))";

    /** The same with one text for every reference that says nothing. */
    private static final String REFERENCE_OR_NONE =
            "(" + REFERENCE + " ! (if (translate(., '|', '') = '') then '' else .) || '#' || " + REFERENCE_WORDS + ")";

    /**
     * The analyses of one row in the table of {@code epikriis.xsl} 4.0. It asks for the same bounds, so an analysis without
     * any stands beside every reference of the document; here the whole reference is the same (rule 28).
     */
    private static final String SAME_ROW = "[urn:code/@code = $param/urn:code/@code][" + REFERENCE_OR_NONE
            + " = $param/" + REFERENCE_OR_NONE + "][" + UNITS + "unit-alone(.) = $param/" + UNITS + "unit-alone(.)]";

    private static final String SAME_BOUNDS_40 = "[urn:code/@code = $param/urn:code/@code"
            + " and (not(urn:referenceRange//urn:low/@value) or urn:referenceRange//urn:low/@value"
            + " = $param/urn:referenceRange//urn:low/@value)"
            + " and (not(urn:referenceRange//urn:high) or urn:referenceRange//urn:high/@value"
            + " = $param/urn:referenceRange//urn:high/@value)]";
    /**
     * Whether the page leaves a result unmarked without having compared it. The result is a number, an interval or a
     * ratio, or a text that is a number; a coded one or another text is not compared with bounds and needs no mark.
     * Refused: a bound or a result without a number in it; bounds of a number beside a ratio, and the reverse; and an
     * interval beside two bounds. A number that cannot be read, such as "3,5", is shown with the words that it was not
     * compared ({@code fu:uncertain}).
     */
    private static final String UNCOMPARED = """
            (some $forge-result in number(string($väärtus)),
                  $forge-bounds in count($referents/(urn:low | urn:high)/@value),
                  $forge-ratios in count($referents/urn:denominator//@value) satisfies
              ($andmed//@value or $forge-result = $forge-result)
              and $forge-bounds + $forge-ratios > 0
              and ((some $forge-n in ($referents//@value, $andmed//@value) satisfies not(number($forge-n) = number($forge-n)))
                or ($forge-bounds > 0 and not($forge-result = $forge-result)
                    and ($referents/urn:low/@value and $referents/urn:high/@value or not($andmed/(urn:low | urn:high)/@value)))
                or ($forge-bounds = 0 and not($andmed/urn:denominator//@value))))
            """.replaceAll("\\s+", " ").strip();

    /** Whether a result is empty, so that there is nothing to compare. */
    private static final String NO_RESULT = UNITS + "empty-result(%s)";

    /** Two attributes of one element that a page writes side by side. */
    private static final String[][] PAIRS = {{"@value", "@unit"}, {"@code", "@displayName"}};

    /** Whether an element says something; one with a unit alone does not. */
    private static final String SAYS = "@value or @code or @displayName or .//@value or normalize-space(.)";

    private static final String LAB_SECTION =
            "urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']";

    /** The name of a coded value. */
    private static final String NAME = "@displayName";

    private static final Pattern HTML_DOCTYPE = Pattern.compile("[ \t\r\n]*<!DOCTYPE html>[ \t\r\n]*");

    /** The instructions whose content is a value or a text, not a part of the page: a doctype there is left as it is. */
    private static final java.util.Set<String> VALUES = java.util.Set.of(
            "variable", "param", "with-param", "attribute", "comment", "message", "processing-instruction");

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
        Map<String, Element> byPath = new HashMap<>();
        index(root, "/" + clark(root) + "[1]", byPath);
        Map<StrictCatalogue.Record, Element> named = new java.util.LinkedHashMap<>();
        Map<StrictCatalogue.Record, Element> units = new java.util.LinkedHashMap<>();
        var tables = new java.util.ArrayList<Element>();
        Map<Element, String> oneTime = resultsOfOneTime(root);
        List<Element> texts = new java.util.ArrayList<>();
        // The tables of 4.0 to 5.2 compare a result with its reference, the later ones do not.
        boolean compares = false;
        // Whether the stylesheet draws a table of laboratory results itself.
        boolean ownTable = false;
        for (StrictCatalogue.Record record : records) {
            Element site = byPath.get(record.path());
            if (site == null || !record.tag().equals(site.getLocalName())) {
                throw new IllegalStateException("catalogue record " + record.id() + " names no such site");
            }
            if (record.action().addsToThePage()
                    && record.action() != StrictCatalogue.Action.SPACE
                    && record.action() != StrictCatalogue.Action.UNITS
                    && !inPathology(site))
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
            } else if (record.action() == StrictCatalogue.Action.UNITS) {
                units.put(record, site);
                ownTable = true;
            } else if (record.action() == StrictCatalogue.Action.ADEQUACY) {
                addAdequacy(site, record);
            } else if (record.action() == StrictCatalogue.Action.SPACE) {
                space(site, record);
            } else if (record.action() == StrictCatalogue.Action.COMPARED) {
                compared(site, record);
                compares = true;
            } else if (record.action() == StrictCatalogue.Action.DATED) {
                if (dated(site, record)) tables.add(site);
                ownTable = true;
            } else if (record.action() == StrictCatalogue.Action.REFERENCE
                    && "variable".equals(site.getLocalName())
                    && text(site)) {
                texts.add(site);
            } else if (record.action() == StrictCatalogue.Action.NARRATIVE) {
                narrative(site, record);
            } else if (!record.action().guarded().isEmpty()) {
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
                if (record.attributeResult()) addAttributeResults(site, record);
            }
        }
        // Last: the heading it copies has its own markers by now.
        named.forEach((record, site) -> addName(site, record));
        // After the variables of each row.
        units.forEach((record, site) -> units(site, record));
        guardOneTime(oneTime);
        // With the units, which the page without what strict adds does not have either.
        if (!units.isEmpty()) texts.forEach(StrictInstrumenter::oneReference);
        guardPairs(root);
        guardFirst(root);
        if (emptyDrops) {
            wholePurpose(root);
            signTheResult(root);
            if (signTheReference(root)) titleTheDays(root);
        } else if (!units.isEmpty()) wordsOfTheReference(root);
        wordsForDenied(root);
        catchRefusals(root);
        // Those of the answers have no date to go by, and so no record.
        for (Element loop : instructions(root, "for-each"))
            if (loop.getAttribute("select").startsWith("urn:entry/urn:procedure[urn:entryRelationship/urn:observation")
                    && loop.getParentNode() instanceof Element table
                    && "table".equals(table.getLocalName())) {
                writeUnplaced(table, ".", "");
                writeEmpty(table, ".", "", !compares);
            }
        // Last: this names the analyses in what the others have written.
        for (Element site : tables) rowForEachName(site);
        if (ownTable)
            for (Element value : instructions(root, "value-of"))
                if (value.getAttribute("select").matches("\\.\\./urn:text|.*urn:observationRange/urn:text"))
                    onOneLine(value);
        if (entryModule) {
            nameDoctypes(root);
            declareNonce(doc, root);
        }
        return doc;
    }

    /** A text of a reference with marks in it: lines do not run together, and a raised number is told from the others. */
    private static void onOneLine(Element value) {
        value.setAttribute("select", value.getAttribute("select") + "/Q{urn:forge-strict:status}line(.)");
    }

    /** Before an instruction that writes values of a document, the check that none is misread (rule 22). */
    private static void guard(Element site, StrictCatalogue.Record record) {
        String kind = site.getLocalName();
        if (!XSL.equals(site.getNamespaceURI()) || !record.action().guarded().contains(kind)) {
            throw new IllegalStateException("catalogue record " + record.id() + " names another instruction");
        }
        boolean param = "param".equals(kind);
        String values = param ? "$" + site.getAttribute("name") : "(" + site.getAttribute("select") + ")";
        String test;
        if (record.action() == StrictCatalogue.Action.REFERENCE) {
            if (param) {
                test = MIXED.replace("REF", values);
            } else {
                String shown = shownReference(site);
                // The reference shown can be that of an analysis without a result.
                String row = shown == null ? row(site) : "(" + shown + "/../../.. | " + row(site) + ")";
                // 4.0 has a row for each reference already.
                if (shown != null && shown.endsWith(OF_ITS_ANALYSIS) && !row.contains(SAME_ROW)) {
                    row = rowForEachReference(site, shown, row(site));
                    shown = OF_ITS_ANALYSIS;
                }
                String reference = row + "/" + REFERENCE;
                if (shown != null || marksByComparing(site)) {
                    // Each result has its own reference, so the row must show that one (rule 28).
                    test = "count(distinct-values(" + row + "/" + REFERENCE_OR_NONE + ")) > 1";
                    declareRow(site, shown, row + "/" + RESULT);
                } else {
                    String says = "[translate(., '|', '') != '']";
                    String first = shown == null ? "(" + row + ")[1]" : shown + "/../../..";
                    test = "count(distinct-values(" + reference + says + ")) > 1"
                            // The row shows no reference, and a later result has one.
                            + " or (exists(" + reference + says + ") and empty(" + first
                            + reference.substring(row.length()) + says + "))";
                }
            }
        } else if (record.action() == StrictCatalogue.Action.APART) {
            if (before(site, "for-each") instanceof Element loop)
                values = "(" + loop.getAttribute("select") + ", " + site.getAttribute("select") + ")";
            // Without white space and characters that nobody sees; then one sign more, but no letter, on each side.
            test = "matches(replace(string-join(for $n in " + values + " return concat('" + BETWEEN
                    + "', $n), ''), '[\\p{Z}\\p{Cf}\\s]', ''), '\\p{N}[^\\p{L}\\p{N}]?" + BETWEEN
                    + "+[^\\p{L}\\p{N}]?\\p{N}')";
        } else if ("value-of".equals(kind)) {
            if (before(site, "value-of") instanceof Element first)
                values = "(" + first.getAttribute("select") + " | " + site.getAttribute("select") + ")";
            test = "count(" + values + "[normalize-space(.)]) > 1";
        } else {
            test = "count(" + values + "[" + SAYS + "]) > 1";
        }
        Node at = site;
        while (param && at instanceof Element e && "param".equals(e.getLocalName())) at = nextElement(at);
        if (!(at instanceof Element first))
            throw new IllegalStateException(
                    "catalogue record " + record.id() + " names a template that writes nothing");
        giveWayWhen(first, test, "values would run together or be mixed");
    }

    /** An observation that stands for the analysis itself. */
    private static final String NO_PARAMETER = "[" + UNITS + "parameter(urn:code) = 'ANA']";

    private static final String OF_ITS_ANALYSIS = "urn:referenceRange/urn:observationRange/urn:value";

    /**
     * Puts the row of this variable in a loop, so that each reference has a row of its own (rule 7a of the specification,
     * rule 28 here), in the order of their first day. One without a result is left out, unless the row has none at all.
     * Returns the analyses of the row.
     */
    private static String rowForEachReference(Element site, String shown, String row) {
        String page =
                shown.substring(0, shown.length() - OF_ITS_ANALYSIS.length()).replaceFirst("/$", "");
        // The page puts the results of all parameters in the row of an analysis that has one of its own, without their
        // names.
        String own = page.isEmpty() ? "" : NO_PARAMETER;
        if (!own.isEmpty()) {
            page += own;
            row += own;
        }
        // A table that compares nothing says in no other way that two results of a row are in different units.
        String key = "concat(" + REFERENCE_OR_NONE + ", '#', " + UNITS
                + (marksByComparing(site) ? "unit-alone(.))" : "own-row(.))");
        // The time by which the page chooses the column of a result.
        String day = instructions((Element) site.getParentNode(), "variable").stream()
                .filter(v -> "ThisTime".equals(v.getAttribute("name")))
                .map(v -> v.getAttribute("select"))
                .findFirst()
                .orElseThrow()
                .replaceFirst("^urn:procedure/", "urn:procedure[1]/");
        Element loop = site.getOwnerDocument().createElementNS(XSL, "xsl:for-each");
        loop.setAttribute(
                "select",
                "let $forge-all := " + row + "[" + RESULT + "], $forge-list := (("
                        + (page.isEmpty() ? "." : page) + ")[1], $forge-all), $forge-keys := $forge-list ! " + key
                        + ", $forge-with := $forge-all ! " + key
                        + " return if (empty($forge-all)) then $forge-list else sort("
                        + "for $forge-i in 1 to count($forge-list)"
                        + " return $forge-list[$forge-i][index-of($forge-keys, $forge-keys[$forge-i])[1] = $forge-i"
                        + " and $forge-keys[$forge-i] = $forge-with], (), function($forge-row) { min($forge-all["
                        + key
                        + " = $forge-row/" + key + "]/ancestor::" + day + "/string()) })");
        Node parent = site.getParentNode();
        parent.insertBefore(loop, site);
        Element reference = site.getOwnerDocument().createElementNS(XSL, "xsl:variable");
        reference.setAttribute("name", "forge-reference");
        reference.setAttribute("select", key);
        loop.appendChild(reference);
        for (Node n = loop.getNextSibling(); n != null; ) {
            Node next = n.getNextSibling();
            loop.appendChild(n);
            n = next;
        }
        for (Element call : instructions(site, "call-template"))
            for (Element param : instructions(call, "with-param"))
                if ("ref".equals(param.getAttribute("name"))) param.setAttribute("select", OF_ITS_ANALYSIS);
        String same = own + "[" + key + " = $forge-reference]";
        int cells = 0;
        for (Element call : instructions(loop, "call-template"))
            for (Element param : instructions(call, "with-param")) {
                String values = param.getAttribute("select");
                if (!"andmed".equals(param.getAttribute("name")) || !values.endsWith("urn:observation/" + RESULT))
                    continue;
                String analysis = values.substring(0, values.length() - RESULT.length() - 1) + same;
                param.setAttribute("select", analysis + "/" + RESULT);
                if ("LaboriVäärtus".equals(call.getAttribute("name"))) {
                    // No empty line in the cell for a result of another row.
                    Element cell = (Element) call.getParentNode();
                    while (!"if".equals(cell.getLocalName())) cell = (Element) cell.getParentNode();
                    cell.setAttribute("test", "(" + cell.getAttribute("test") + ") and " + analysis);
                    cells++;
                }
            }
        if (cells != 1) throw new IllegalStateException("a row with " + cells + " places for its results");
        return row + "[" + key + " = $forge-reference]";
    }

    /** A space before each unit in this instruction that directly follows its number (rule 25). */
    private static void space(Element site, StrictCatalogue.Record record) {
        var written = new java.util.LinkedHashMap<Element, String>();
        collectValues(site, written);
        int spaced = 0;
        for (var unit : written.entrySet()) {
            String select = unit.getValue();
            if (!select.endsWith("/@unit") || !"value-of".equals(unit.getKey().getLocalName())) continue;
            Element number = before(unit.getKey(), "value-of");
            if (number == null
                    || !number.getAttribute("select").trim().equals(select.replaceFirst("/@unit$", "/@value")))
                continue;
            Element space = site.getOwnerDocument().createElementNS(XSL, "xsl:text");
            space.setTextContent(" ");
            Element there = condition(unit.getKey(), "normalize-space((" + select + ")[1]) != ''");
            there.appendChild(space);
            unit.getKey().getParentNode().insertBefore(there, unit.getKey());
            spaced++;
        }
        if (spaced == 0)
            throw new IllegalStateException(
                    "catalogue record " + record.id() + " names no unit that directly follows its number");
    }

    /**
     * After the variable with the reference, the check that the older lab tables can compare the result with it (rule
     * 24). They mark a result by {@code number(..)}, and a text that is no number is neither above nor below a bound.
     */
    private static void compared(Element site, StrictCatalogue.Record record) {
        if (!XSL.equals(site.getNamespaceURI())
                || !"variable".equals(site.getLocalName())
                || !"referents".equals(site.getAttribute("name"))
                || !(nextElement(site) instanceof Element choose)
                || !"choose".equals(choose.getLocalName())) {
            throw new IllegalStateException("catalogue record " + record.id() + " names another variable");
        }
        // The table of 4.0 knows a number and a text, and no other kind of result.
        boolean numbers = instructions(site.getOwnerDocument().getDocumentElement(), "value-of").stream()
                .noneMatch(e -> e.getAttribute("select").equals("$andmed/@code"));
        // A reference such as "3.5 - 7.5" in one text has bounds, where the text is certain (rule 28).
        Element bounds = site.getOwnerDocument().createElementNS(XSL, "xsl:variable");
        bounds.setAttribute("name", "referents");
        bounds.setAttribute("select", UNITS + "read-reference($referents, $andmed)");
        site.getParentNode().insertBefore(bounds, choose);
        // A text such as "3,5" is a number, which number(..) cannot read (rule 28).
        Element read = site.getOwnerDocument().createElementNS(XSL, "xsl:variable");
        read.setAttribute("name", "väärtus");
        read.setAttribute(
                "select",
                UNITS + "read($andmed, " + (numbers ? UNITS + "shown($andmed)" : "$väärtus") + ", $referents)");
        site.getParentNode().insertBefore(read, choose);
        // The class of the result is the nonce where it cannot be compared, and its cell gives way.
        Element apart = site.getOwnerDocument().createElementNS(XSL, "xsl:variable");
        apart.setAttribute("name", "forge-apart");
        apart.setAttribute(
                "select",
                "string(" + UNITS + "other-units($referents[1], $andmed) or " + UNITS + "in-words($referents[1])"
                        + " or " + UNITS + "other-reference($andmed) or " + UNITS + "says-stopped($andmed/..)"
                        + " or " + UNITS + "uncertain($referents[1], $andmed)"
                        + " or " + UNITS + "uncompared($referents[1], $andmed)"
                        + (numbers ? " or " + UNITS + "no-comparison($referents[1], $andmed)" : "") + ")");
        site.getParentNode().insertBefore(apart, choose);
        outsideTwoBounds(choose, record);
        String otherUnits = "$forge-apart = 'true'";
        // The page knows no bounds as a result beside two bounds. Wholly outside they are abnormal, wholly inside not.
        String place = "not(" + otherUnits + ") and " + UNITS + "place($referents[1], $andmed) = ";
        writeWhen(
                choose,
                "not(" + NO_RESULT.formatted("$andmed") + ") and not(" + otherUnits + " or " + place
                        + "('inside', 'outside')) and ($forge-apart != 'false' or " + UNCOMPARED + ")",
                "$" + NONCE_PARAM);
        Element mark = (Element) instructions(choose, "if").get(0).cloneNode(true);
        mark.setAttribute("test", place + "'outside'");
        Element placed = site.getOwnerDocument().createElementNS(XSL, "xsl:when");
        placed.setAttribute("test", place + "('inside', 'outside')");
        placed.appendChild(mark);
        choose.insertBefore(placed, choose.getFirstChild());
        // Numbers in two units are not compared (rule 28).
        Element unmarked = site.getOwnerDocument().createElementNS(XSL, "xsl:when");
        unmarked.setAttribute("test", otherUnits);
        choose.insertBefore(unmarked, choose.getFirstChild());
        // An empty result has words, and no mark beside them.
        Element nothing = site.getOwnerDocument().createElementNS(XSL, "xsl:when");
        nothing.setAttribute("test", NO_RESULT.formatted("$andmed"));
        choose.insertBefore(nothing, choose.getFirstChild());
        writeTheResult(site);
    }

    /**
     * The page has no case for two bounds of which neither says that it is inside, and leaves every result beside them
     * without a mark. One outside them is abnormal however they are meant. One on a bound that does not say it is not
     * compared.
     */
    private static void outsideTwoBounds(Element choose, StrictCatalogue.Record record) {
        Element cases = instructions((Element) nextElement(choose.getFirstChild(), true), "choose").stream()
                .findFirst()
                .orElseThrow();
        List<Element> known = instructions(cases, "if");
        if (known.size() != 3 || !instructions(cases, "otherwise").isEmpty())
            throw new IllegalStateException("catalogue record " + record.id() + " has other cases for two bounds");
        Element mark = (Element) known.get(0).cloneNode(true);
        mark.setAttribute(
                "test",
                "number($referents/urn:low/@value) >= number($väärtus) or number($väärtus) >= number($referents/urn:high/@value)");
        Element otherwise = choose.getOwnerDocument().createElementNS(XSL, "xsl:otherwise");
        otherwise.appendChild(mark);
        cases.appendChild(otherwise);
    }

    /** The unit of a result written as text stands in a value of its own, which can be the first. */
    private static void writeTheResult(Element site) {
        for (Element written : instructions(site.getOwnerDocument().getDocumentElement(), "value-of"))
            if (written.getAttribute("select").equals("$andmed"))
                written.setAttribute("select", UNITS + "result($andmed)");
    }

    /**
     * A slip of 5.0 to 7.0: whether an end of an interval belongs to it is asked of a ratio, so that {@code <=5} loses its
     * "=" and reads {@code <5}.
     */
    private static void signTheResult(Element root) {
        for (Element sign : instructions(root, "if"))
            for (String end : List.of("high", "low"))
                if (sign.getAttribute("test")
                                .replace(" ", "")
                                .equals("$andmed/urn:numerator/urn:" + end + "/@inclusive='true'")
                        && nextElement(sign) instanceof Element written
                        && written.getAttribute("select").equals("$andmed/urn:" + end + "/@value")) {
                    sign.setAttribute("test", "$andmed/urn:" + end + "/@inclusive='true'");
                    // Its sign goes with a value: beside an empty one the page writes "<=5 >".
                    if (sign.getParentNode() instanceof Element whole
                            && whole.getAttribute("test").equals(written.getAttribute("select")))
                        whole.setAttribute("test", written.getAttribute("select") + "[normalize-space(.)]");
                }
    }

    private static final Pattern END_OF_REFERENCE =
            Pattern.compile("\\$ref/(urn:(?:numerator|denominator)/)?urn:(low|high)/@value");

    /**
     * The sign or the dash of a reference goes with a number: beside an empty one the page writes {@code - 9}, and of a
     * ratio with a number in one part alone {@code <=}. Such a ratio has no limit that can be read: the words stand for
     * it, after what else the reference says.
     *
     * @return whether the days have this reference as their title
     */
    private static boolean signTheReference(Element root) {
        boolean titles = false;
        for (Element template : instructions(root, "template"))
            if ("Referents".equals(template.getAttribute("name"))) {
                for (String kind : List.of("when", "if", "value-of"))
                    for (Element one : instructions(template, kind)) {
                        String name = "value-of".equals(kind) ? "select" : "test";
                        one.setAttribute(
                                name,
                                END_OF_REFERENCE
                                        .matcher(one.getAttribute(name))
                                        .replaceAll(end -> java.util.regex.Matcher.quoteReplacement(end.group()
                                                + "[normalize-space(.)]"
                                                + ("urn:numerator/".equals(end.group(1))
                                                        ? "[../../../urn:denominator/urn:" + end.group(2)
                                                                + "/@value[normalize-space(.)]]"
                                                        : ""))));
                    }
                titles |= writes(template, "$ref/@displayName");
                wordsAfterTheReference(template);
            }
        for (Element call : instructions(root, "call-template"))
            if ("Referents".equals(call.getAttribute("name")) && ".".equals(passed(call, "ref")))
                readableFirst((Element) call.getParentNode());
        wordsOfTheReference(root);
        // A copy, since the words stand in an element.
        for (Element written : instructions(root, "value-of"))
            if (written.getAttribute("select").equals("$spec") && hasTheReference(written))
                written.getParentNode()
                        .replaceChild(instruction(written, "copy-of", "select", "$spec/node()"), written);
        return titles;
    }

    private static final String HALF = UNITS + "half-ratio(.)";

    /**
     * The words of a reference beside its bounds, and alone where it has nothing else: the template writes a value alone.
     * Where the page writes one range after the other, as in the first row of an analysis in an answer, it has them already
     * in some cells, and not for a range without a value.
     */
    private static void wordsOfTheReference(Element root) {
        for (Element template : instructions(root, "template"))
            if ("Referents".equals(template.getAttribute("name"))) {
                List<Element> params = instructions(template, "param");
                Element words = instruction(template, "param", "name", REFERENCE_TEXTS);
                words.setAttribute("select", "()");
                template.insertBefore(words, nextElement(params.get(params.size() - 1)));
                Element half = instructions(template, "if").stream()
                        .filter(i -> "$forge-half".equals(i.getAttribute("test")))
                        .findFirst()
                        .orElse(null);
                template.insertBefore(
                        instruction(
                                template,
                                "value-of",
                                "select",
                                "if (" + (half == null ? UNITS + "several($ref)" : "$forge-several")
                                        + ") then '' else " + UNITS + "reference-words($" + REFERENCE_TEXTS
                                        + ", $ref)"),
                        half);
            }
        for (Element call : instructions(root, "call-template")) {
            if (!"Referents".equals(call.getAttribute("name"))) continue;
            String ref = passed(call, "ref");
            if (ref.endsWith("urn:observationRange/urn:value")) {
                Element words = instruction(call, "with-param", "name", REFERENCE_TEXTS);
                words.setAttribute("select", ref.replaceFirst("urn:value$", "urn:text"));
                call.appendChild(words);
            } else if (".".equals(ref)
                    && call.getParentNode() instanceof Element loop
                    && loop.getAttribute("select").contains("urn:observationRange/urn:value")) {
                String each = loop.getAttribute("select");
                String ranges =
                        each.substring(0, each.indexOf("urn:observationRange/urn:value")) + "urn:observationRange";
                if (instructions(loop, "if").stream()
                        .noneMatch(i -> i.getAttribute("test").startsWith("../urn:text"))) {
                    Element words =
                            condition(loop, "../urn:text and . is (../urn:value[not(" + HALF + ")], ../urn:value)[1]");
                    words.appendChild(instruction(loop, "value-of", "select", "../urn:text"));
                    words.appendChild(loop.getOwnerDocument().createElement("br"));
                    loop.insertBefore(words, loop.getFirstChild());
                }
                loop.getParentNode()
                        .insertBefore(
                                instruction(
                                        loop,
                                        "value-of",
                                        "select",
                                        UNITS + "reference-words(" + ranges + "[empty(urn:value)]/urn:text, " + ranges
                                                + "/urn:value)"),
                                loop.getNextSibling());
                textOfAKnownUnit(loop, call);
            }
        }
    }

    /** Of a range that has only the unit of the bounds beside it, this loop writes the text alone: the unit is there. */
    private static void textOfAKnownUnit(Element loop, Element call) {
        String known =
                "not(" + UNITS + "says(.)) and exists(../../../urn:referenceRange/urn:observationRange/urn:value["
                        + UNITS + "says(.)])";
        Element sign = instruction(loop, "if", "test", known + " and ../urn:text"),
                write = instruction(loop, "text", null, null),
                unless = instruction(loop, "if", "test", "not(" + known + ")");
        write.setTextContent("; ");
        sign.appendChild(write);
        loop.insertBefore(sign, loop.getFirstChild());
        loop.replaceChild(unless, call);
        unless.appendChild(call);
    }

    private static final String REFERENCE_TEXTS = "forge-texts";

    /** The template writes what is no half ratio, and then the words for one that is. */
    private static void wordsAfterTheReference(Element template) {
        List<Element> params = instructions(template, "param");
        Node after = nextElement(params.get(params.size() - 1));
        Element half = instruction(template, "variable", "name", "forge-half");
        // Several references with a value too: the template writes the bounds of one and nothing of the other.
        Element several = instruction(template, "variable", "name", "forge-several");
        several.setAttribute("select", UNITS + "several($ref)");
        half.setAttribute("select", "exists($ref[" + HALF + "]) or $forge-several");
        Element whole = instruction(template, "variable", "name", "ref");
        // The template writes the first of several, which must not be one that says nothing.
        whole.setAttribute(
                "select",
                "if ($forge-several) then () else $ref[" + UNITS + "says(.) or empty($ref[" + UNITS + "says(.)])][not("
                        + HALF + ")]");
        template.insertBefore(several, after);
        template.insertBefore(half, after);
        template.insertBefore(whole, after);
        Element words = condition(template, "$forge-half");
        words.appendChild(space(template));
        words.appendChild(place(template.getOwnerDocument()));
        template.appendChild(words);
    }

    /** A cell that writes one reference after the other: half a ratio last, and the text of a reference once. */
    private static void readableFirst(Element loop) {
        String each = loop.getAttribute("select");
        if (!"for-each".equals(loop.getLocalName()) || !each.endsWith("urn:value")) return;
        // The same reference a second time is written once.
        String whole = "[not(" + HALF + ")][not(" + UNITS + "repeats(.))]";
        // A unit alone says nothing beside the bounds of another range; its text does, and never stands before them.
        String says = "[" + UNITS + "says(.)]",
                silent =
                        "[not(" + UNITS + "says(.))][../urn:text or empty(../../../urn:referenceRange/"
                                + "urn:observationRange/urn:value" + says + ")]";
        loop.setAttribute(
                "select", each + whole + says + ", " + each + whole + silent + ", " + each + "[" + HALF + "]");
        if (loop.getPreviousSibling() instanceof Element guard
                && guard.getAttribute("test").contains("(" + each + ")"))
            // Bounds and another unit alone are two references too: written one after the other they would be a limit
            // of both.
            guard.setAttribute(
                    "test",
                    guard.getAttribute("test").replace("(" + each + ")", "(" + each + ")" + whole) + " or " + UNITS
                            + "several(" + each + ")");
        for (Element text : instructions(loop, "if"))
            if (text.getAttribute("test").equals("../urn:text"))
                text.setAttribute("test", "../urn:text and . is (../urn:value[not(" + HALF + ")], ../urn:value)[1]");
    }

    /** Whether the variable that this instruction writes was read by the template of the reference. */
    private static boolean hasTheReference(Element written) {
        for (Node n = written; n instanceof Element e; n = n.getParentNode())
            for (Node before = e.getPreviousSibling(); before != null; before = before.getPreviousSibling())
                if (before instanceof Element v
                        && "variable".equals(v.getLocalName())
                        && "spec".equals(v.getAttribute("name")))
                    return instructions(v, "call-template").stream()
                            .anyMatch(c -> "Referents".equals(c.getAttribute("name")));
        return false;
    }

    private static final String GENERAL_RANGE = "urn:observation/urn:referenceRange/urn:observationRange";
    private static final String GENERAL_REFERENCE = GENERAL_RANGE + "/urn:value";
    private static final String GENERAL_RESULT = "urn:observation/" + RESULT;

    /** The functions of {@code strict/controls-main.xsl}, which stands beside every page that has this table. */
    private static final String MAIN = "Q{urn:forge-strict:main}";

    private static final Pattern END_OF_A_LIMIT =
            Pattern.compile("/urn:value/(?:urn:(?:numerator|denominator)/)?(?:urn:(?:low|high)/)?@value");

    /**
     * The laboratory table of the general page, with the same rules: a number that is empty is none, half a ratio has the
     * words after what else the reference says, and so has a result without anything in it. The page of 5.0 gets the forms
     * for a ratio and for bounds that the later ones have. The page lists what it leaves out, so nothing else changes in
     * its shared modules.
     *
     * @return the module, or null when it does not draw that table
     */
    static Document generalReference(byte[] module) throws IOException, SAXException {
        Document doc = parse(module);
        boolean draws = false;
        for (Element value : instructions(doc.getDocumentElement(), "value-of")) {
            if (value.getAttribute("select").equals(GENERAL_RANGE + "/urn:text")) onOneLine(value);
            boolean reference = value.getAttribute("select").equals(GENERAL_REFERENCE);
            if (!reference && !value.getAttribute("select").equals(GENERAL_RESULT)) continue;
            Element cell = (Element) value.getParentNode();
            while (XSL.equals(cell.getNamespaceURI())) cell = (Element) cell.getParentNode();
            if (!"td".equals(cell.getLocalName()) || !writes(cell, "@displayName")) continue;
            if (reference) generalReferenceCell(cell, value);
            else generalResultCell(cell);
            draws = true;
        }
        return draws ? doc : null;
    }

    private static void generalReferenceCell(Element cell, Element value) {
        Element choose = instructions(cell, "choose").get(0);
        for (Element name : instructions(choose, "when"))
            if (name.getAttribute("test").equals(GENERAL_REFERENCE + "/@displayName")
                    && !writes(cell, GENERAL_REFERENCE + "/urn:numerator/"))
                ratioForms(choose, name, GENERAL_REFERENCE);
        // A slip of 5.0, which writes "<=" and no number.
        replaceIn(cell, "/urn:hith/", "/urn:high/");
        sayNumbersAlone(cell);
        String apart = MAIN + "ranges-apart(" + GENERAL_RANGE + ")";
        replaceIn(cell, GENERAL_REFERENCE, GENERAL_REFERENCE + "[" + MAIN + "is-whole(.)]");
        String
                half =
                        "(exists(" + GENERAL_REFERENCE + "[" + MAIN + "is-half(.)]) or " + MAIN + "lone-unit("
                                + GENERAL_RANGE + "))",
                told = "exists(" + GENERAL_RANGE + "[" + MAIN + "is-told(.)])";
        writeWhen(value, half + " and not(" + told + ")", "$" + NONCE_PARAM);
        // Two that differ: the page wrote one limit made of both, or the first alone.
        Element several = instruction(cell, "when", "test", apart);
        several.appendChild(place(cell.getOwnerDocument()));
        choose.insertBefore(several, choose.getFirstChild());
        Element beside = condition(cell, half + " and " + told + " and not(" + apart + ")");
        beside.appendChild(space(cell));
        beside.appendChild(place(cell.getOwnerDocument()));
        cell.appendChild(beside);
    }

    private static void generalResultCell(Element cell) {
        List<Element> kinds = instructions(cell, "choose");
        if (kinds.isEmpty()) {
            Element choose = instruction(cell, "choose", null, null),
                    other = instruction(cell, "otherwise", null, null);
            for (Element written : instructions(cell, "value-of")) other.appendChild(written);
            choose.appendChild(other);
            cell.insertBefore(choose, cell.getFirstChild());
            String low = GENERAL_RESULT + "/urn:low/@value", high = GENERAL_RESULT + "/urn:high/@value";
            Element both = instruction(cell, "when", "test", low + " and " + high);
            both.appendChild(instruction(cell, "value-of", "select", low));
            both.appendChild(text(cell, " - "));
            both.appendChild(instruction(cell, "value-of", "select", high));
            choose.insertBefore(both, other);
            choose.insertBefore(limit(cell, GENERAL_RESULT, "low", ">", ""), other);
            choose.insertBefore(limit(cell, GENERAL_RESULT, "high", "<", ""), other);
            ratioForms(choose, other, GENERAL_RESULT);
            kinds = List.of(choose);
        }
        sayNumbersAlone(cell);
        Element empty = instruction(
                cell,
                "when",
                "test",
                "exists(" + GENERAL_RESULT + ") and empty(" + GENERAL_RESULT + "[not(@fm-empty)])");
        empty.appendChild(instruction(cell, "value-of", "select", "$" + MAIN + "NONE"));
        // One that says more than that nothing is known, or another place has the result.
        Element more = instruction(
                cell,
                "when",
                "test",
                empty.getAttribute("test") + " and exists(" + GENERAL_RESULT + "[@fm-empty = 'part'])");
        more.appendChild(place(cell.getOwnerDocument()));
        // Half a ratio beside another result: the page writes them as one, and the other one stands.
        Element half = instruction(
                cell,
                "when",
                "test",
                "count(" + GENERAL_RESULT + ") = 1 and exists(" + GENERAL_RESULT + "[" + MAIN + "is-half(.)])");
        half.appendChild(place(cell.getOwnerDocument()));
        Element choose = kinds.get(0);
        choose.insertBefore(half, choose.getFirstChild());
        choose.insertBefore(empty, half);
        choose.insertBefore(more, empty);
    }

    /** In the tests and the values of a cell, only the numbers that are there. */
    private static void sayNumbersAlone(Element cell) {
        for (String kind : List.of("when", "value-of"))
            for (Element one : instructions(cell, kind)) {
                String name = "value-of".equals(kind) ? "select" : "test";
                one.setAttribute(
                        name, END_OF_A_LIMIT.matcher(one.getAttribute(name)).replaceAll("$0[normalize-space(.)]"));
            }
    }

    /** The forms for "1:100", "<=1:100" and ">=1:100". */
    private static void ratioForms(Element choose, Element before, String value) {
        String numerator = value + "/urn:numerator/@value", denominator = value + "/urn:denominator/@value";
        Element plain = instruction(choose, "when", "test", numerator + " and " + denominator);
        plain.appendChild(instruction(choose, "value-of", "select", numerator));
        plain.appendChild(text(choose, ":"));
        plain.appendChild(instruction(choose, "value-of", "select", denominator));
        choose.insertBefore(plain, before);
        choose.insertBefore(limit(choose, value, "high", "<", "urn:numerator/"), before);
        choose.insertBefore(limit(choose, value, "low", ">", "urn:numerator/"), before);
    }

    private static Element limit(Element site, String value, String end, String sign, String part) {
        String first = value + "/" + part + "urn:" + end + "/@value",
                second = part.isEmpty() ? null : value + "/urn:denominator/urn:" + end + "/@value";
        Element when = instruction(site, "when", "test", second == null ? first : first + " and " + second);
        when.appendChild(text(site, sign));
        Element inside = condition(site, first.replaceFirst("@value$", "@inclusive='true'"));
        inside.appendChild(text(site, "="));
        when.appendChild(inside);
        when.appendChild(instruction(site, "value-of", "select", first));
        if (second != null) {
            when.appendChild(text(site, ":"));
            when.appendChild(instruction(site, "value-of", "select", second));
        }
        return when;
    }

    private static Element text(Element site, String written) {
        Element text = instruction(site, "text", null, null);
        text.setTextContent(written);
        return text;
    }

    /** The cells of the days have the reference of their row as a title. */
    private static void titleTheDays(Element in) {
        for (Node n = in.getFirstChild(); n != null; n = n.getNextSibling())
            if (n instanceof Element e) {
                if ("td".equals(e.getLocalName()) && "{$spec}".equals(e.getAttribute("title")) && inARow(e))
                    e.setAttribute("title", "{" + UNITS + "title($spec, $" + SHOWN + ")}");
                titleTheDays(e);
            }
    }

    private static final String OF_THE_ROW = "forge-results";
    private static final String SHOWN = "forge-shown";

    /** Whether the stylesheet marks a result by comparing it, so that a result in another unit can say so (rule 28). */
    private static boolean marksByComparing(Element site) {
        return instructions(site.getOwnerDocument().getDocumentElement(), "template").stream()
                .anyMatch(t -> "LaboriVäärtusNormistVäljas".equals(t.getAttribute("name")));
    }

    private static List<Element> instructions(Element in, String kind) {
        var found = new java.util.ArrayList<Element>();
        for (Node n = in.getFirstChild(); n != null; n = n.getNextSibling())
            if (n instanceof Element e) {
                if (XSL.equals(e.getNamespaceURI()) && kind.equals(e.getLocalName())) found.add(e);
                found.addAll(instructions(e, kind));
            }
        return found;
    }

    /** The parameter of this name that an {@code xsl:call-template} passes, or null. */
    private static String passed(Element call, String name) {
        for (Element param : instructions(call, "with-param"))
            if (name.equals(param.getAttribute("name"))) return param.getAttribute("select");
        return null;
    }

    /** The reference that the row of this variable shows. */
    private static String shownReference(Element variable) {
        for (Element call : instructions(variable, "call-template"))
            if ("Referents".equals(call.getAttribute("name"))) return passed(call, "ref");
        return declares((Element) variable.getParentNode(), "abnormal")
                ? "$param/urn:referenceRange/urn:observationRange/urn:value"
                : null;
    }

    /** Before the row of this variable, its reference and all its results, which each result and the unit go by. */
    private static void declareRow(Element site, String shown, String results) {
        Element at = site;
        for (Node n = site.getParentNode(); n instanceof Element e; n = n.getParentNode())
            if ("tr".equals(e.getLocalName())) at = e;
        for (String[] one : new String[][] {{SHOWN, shown}, {OF_THE_ROW, results}}) {
            Element variable = site.getOwnerDocument().createElementNS(XSL, "xsl:variable");
            variable.setAttribute("name", one[0]);
            variable.setAttribute("select", one[1]);
            at.getParentNode().insertBefore(variable, at);
        }
        for (Element call : instructions((Element) at.getParentNode(), "call-template"))
            if ("Referents".equals(call.getAttribute("name"))) {
                Element param = site.getOwnerDocument().createElementNS(XSL, "xsl:with-param");
                param.setAttribute("name", OF_THE_ROW);
                param.setAttribute("select", "$" + OF_THE_ROW);
                call.appendChild(param);
            }
    }

    /** Whether an instruction stands where the variables of a row can be read. */
    private static boolean inARow(Element instruction) {
        for (Node n = instruction; n instanceof Element e; n = n.getParentNode())
            for (Node before = e.getPreviousSibling(); before != null; before = before.getPreviousSibling())
                if (before instanceof Element v
                        && "variable".equals(v.getLocalName())
                        && OF_THE_ROW.equals(v.getAttribute("name"))) return true;
        return false;
    }

    /**
     * The units of a result and of a reference where the page shows one unit for both (rule 28): after a result its own
     * and the words, and in the template of the reference the unit that the page does not show.
     */
    private static void units(Element site, StrictCatalogue.Record record) {
        String select = site.getAttribute("select");
        boolean call = "call-template".equals(site.getLocalName());
        if (!XSL.equals(site.getNamespaceURI()))
            throw new IllegalStateException("catalogue record " + record.id() + " names another instruction");
        if (!call && select.equals("$ref/@unit")) {
            Element template = (Element) site.getParentNode();
            Element ref = instructions(template, "param").stream()
                    .filter(p -> "ref".equals(p.getAttribute("name")))
                    .findFirst()
                    .orElseThrow();
            Element results = site.getOwnerDocument().createElementNS(XSL, "xsl:param");
            results.setAttribute("name", OF_THE_ROW);
            results.setAttribute("select", "$ref/../../../" + RESULT);
            template.insertBefore(results, ref.getNextSibling());
            site.setAttribute("select", UNITS + "reference-unit($ref, $" + OF_THE_ROW + ")");
            for (Element low : instructions(template, "value-of"))
                if (low.getAttribute("select").equals("$ref/urn:low/@value")) writeAfter(low, UNITS + "low-unit($ref)");
                // A slip in 4.0: it writes "<" for an upper bound alone, and no number.
                else if (low.getAttribute("select").equals("$ref/urn:hith/@value"))
                    low.setAttribute("select", "$ref/urn:high/@value");
                // Nor does it write a reference that is a name or a ratio.
                else if (low.getAttribute("select").equals("$ref") && !writes(template, "$ref/@displayName"))
                    writeAfter(low, UNITS + "reference-shown($ref)");
            return;
        }
        String values = call
                ? "LaboriVäärtus".equals(site.getAttribute("name")) ? passed(site, "andmed") : null
                : select.endsWith("/" + RESULT + "/@value") ? select.substring(0, select.length() - 7) : null;
        if (values == null)
            throw new IllegalStateException("catalogue record " + record.id() + " writes no result and no unit");
        if (!call) showEveryKind(site, values, record);
        values = values.replace(SAME_BOUNDS_40, SAME_ROW);
        wordsForNoResult(site, values);
        if (!marksByComparing(site)) {
            writeTheResult(site);
            // A row of its own, or the results of the first answers beside a reference in words.
            if (!inARow(site)) {
                writeAfter(
                        site,
                        UNITS + "unit-beside(" + values + ", " + values
                                + "/../../../urn:referenceRange/urn:observationRange/urn:value, " + values + ")");
                return;
            }
            writeAfter(site, UNITS + "unit-beside(" + values + ", $" + SHOWN + ", $" + OF_THE_ROW + ")");
            return;
        }
        writeAfter(
                site,
                UNITS + (call ? "beside(" : "beside-any(") + values + ", "
                        + (inARow(site) ? "$" + SHOWN + ", $" + OF_THE_ROW : "(), ()") + ")");
    }

    /**
     * In place of what this instruction writes, words when the result is empty or half a ratio. A loop over the values of a
     * cell writes them once, before it.
     */
    private static void wordsForNoResult(Element site, String values) {
        Document doc = site.getOwnerDocument();
        if (values.equals(".")) {
            Element loop = (Element) site.getParentNode();
            values = loop.getAttribute("select");
            Element words = instruction(loop, "choose", null, null);
            loop.getParentNode().insertBefore(words, loop);
            wordsWhenEmptyOrHalf(words, values);
            Element otherwise = instruction(loop, "otherwise", null, null);
            words.appendChild(otherwise);
            otherwise.appendChild(loop);
            return;
        }
        Element choose = instruction(site, "choose", null, null);
        site.getParentNode().insertBefore(choose, site);
        wordsWhenEmptyOrHalf(choose, values);
        Element otherwise = doc.createElementNS(XSL, "xsl:otherwise");
        choose.appendChild(otherwise);
        otherwise.appendChild(site);
    }

    private static final String NOTHING_KNOWN = UNITS + "empty-result(%s) and " + UNITS + "not-recorded(%s)";

    private static void wordsWhenEmptyOrHalf(Element choose, String values) {
        Element empty = instruction(choose, "when", "test", NOTHING_KNOWN.formatted(values, values));
        // Of a value itself: the root of a copy that the page has made is no document with a language.
        empty.appendChild(instruction(choose, "value-of", "select", UNITS + "none((" + values + ")[1])"));
        Element half = instruction(
                choose,
                "when",
                "test",
                UNITS + "empty-result(" + values + ") or " + UNITS + "half-result(" + values + ")");
        half.appendChild(place(choose.getOwnerDocument()));
        choose.appendChild(empty);
        choose.appendChild(half);
    }

    /**
     * The table of 4.0 prints only the number of a result, and has no row for one without. It gets a row for each analysis
     * and reference, with a result of any kind.
     */
    private static void showEveryKind(Element site, String values, StrictCatalogue.Record record) {
        site.setAttribute("select", UNITS + "shown(" + values.replace(SAME_BOUNDS_40, SAME_ROW) + ")");
        Element row = null, first = null, template = site;
        for (Node n = site.getParentNode(); n instanceof Element e && first == null; n = n.getParentNode()) {
            if (!"if".equals(e.getLocalName())) continue;
            if (e.getAttribute("test").endsWith("/" + RESULT + "/@value")) row = e;
            else if (e.getAttribute("test").startsWith("$position2 = 1 or ")) first = e;
        }
        if (row == null || first == null || !row.getAttribute("test").contains(SAME_BOUNDS_40))
            throw new IllegalStateException("catalogue record " + record.id() + " stands in no row for a result");
        row.setAttribute("test", row.getAttribute("test").replaceFirst("/@value$", ""));
        // The first with this name and reference in the list, which need not stand beside the next.
        first.setAttribute("test", "$param is $paramNodeList" + SAME_ROW + "[1]");
        while (!"template".equals(template.getLocalName())) template = (Element) template.getParentNode();
        replaceIn(template, SAME_BOUNDS_40, SAME_ROW);
        // The rows of one analysis in the order of their first day; the list has them by name.
        Element list = (Element) first.getParentNode();
        for (String order : new String[] {
            "index-of($paramNodeList/" + UNITS + "parameter(urn:code), " + UNITS + "parameter(urn:code))[1]",
            "min($data/urn:entry/urn:procedure[urn:code/@code = $procedure/urn:code/@code][urn:entryRelationship/urn:observation"
                    + SAME_ROW.replace("$param", "current()") + "/" + RESULT + "]/urn:effectiveTime/@value/string())"
        }) {
            Element sort = site.getOwnerDocument().createElementNS(XSL, "xsl:sort");
            sort.setAttribute("select", order);
            list.insertBefore(sort, instructions(list, "variable").get(0));
        }
    }

    private static void replaceIn(Element in, String old, String by) {
        for (String name : new String[] {"select", "test"})
            if (in.hasAttribute(name))
                in.setAttribute(name, in.getAttribute(name).replace(old, by));
        for (Node n = in.getFirstChild(); n != null; n = n.getNextSibling())
            if (n instanceof Element e) replaceIn(e, old, by);
    }

    private static void writeAfter(Element instruction, String select) {
        Element written = instruction.getOwnerDocument().createElementNS(XSL, "xsl:value-of");
        written.setAttribute("select", select);
        instruction.getParentNode().insertBefore(written, instruction.getNextSibling());
    }

    /**
     * After the variable that an older lab table is drawn from, what becomes of a result without the time it is placed by
     * (rule 26). Which time that is, the stylesheet says: in its {@code TimeKey}, or in the list of times it collects.
     * It stands after the table, as does one that no row reads. In the tables for the oldest documents and answers it would
     * move the columns: a result without any time has the date of the document there, one with another time stands after the table. True for a table with a row for each analysis and parameter.
     */
    private static boolean dated(Element site, StrictCatalogue.Record record) {
        Element next = XSL.equals(site.getNamespaceURI()) ? (Element) nextElement(site) : null;
        String data = "", time = null, undated = null, read = null;
        if (next != null
                && "data".equals(site.getAttribute("name"))
                && LAB_SECTION.equals(site.getAttribute("select"))) {
            data = "$data/";
            time = timeOfKey(site);
            // The table of the first answers shows only a result of the analysis itself, the others only one below.
            if (time != null && !writes(site.getParentNode(), "urn:observation/" + RESULT)) {
                undated = "$data/urn:entry/urn:procedure[" + twice(time) + "]" + RESULT_BELOW + " or " + ROWLESS_BY_KEY;
                read = "$data/" + ANALYSIS.replace("urn:procedure", "urn:procedure" + at(time));
            }
        } else if (next != null && "allTimeList".equals(site.getAttribute("name"))) {
            var lists = instructions(site, "for-each").stream()
                    .map(e -> e.getAttribute("select"))
                    .toList();
            if (!lists.isEmpty() && lists.stream().allMatch("urn:entry/urn:procedure/urn:effectiveTime"::equals))
                time = "urn:effectiveTime/@value";
            else {
                undated = undatedInList(site);
                // It shows a result of the analysis itself only when it has a column for the time of one.
                String at = at("urn:effectiveTime/@value");
                read = ANALYSIS + "/urn:entryRelationship/urn:observation" + at
                        + (lists.contains(ANALYSIS + "/urn:effectiveTime") ? " | " + ANALYSIS + at : "");
            }
        }
        if (time == null && undated == null)
            throw new IllegalStateException("catalogue record " + record.id() + " names another variable");
        if (undated != null) {
            fromTheDatedDocument(site, data.isEmpty());
            refuseWhen(next, undated, "a lab result with two times that its table is ordered by");
            if (!data.isEmpty()) undatedBesideAnother(site);
            writeDated(table(site), read);
            writeLost(
                    table(site),
                    data.isEmpty() ? "." : "$data",
                    data + "urn:entry//urn:observation[urn:value[" + SAYS + "]] except (" + read + ")");
            // The first answers have a row for a parameter and no place for a result below it, so the row stays empty.
            if (!data.isEmpty()) {
                String unread = "(" + data + "urn:entry//urn:observation[urn:value] except (" + read + "))";
                writeLines(table(site), UNITS + "empty-lines(" + unread + ")");
                writeAfterTable(table(site), UNITS + "empty-parts(" + unread + ")", "title");
            } else
                writeAfterTable(
                        table(site),
                        UNITS + "empty-parts(" + UNITS + "without-a-cell(urn:entry//urn:observation[urn:value] except ("
                                + read + ")))" + WITH_A_TEXT,
                        "title");
            return false;
        }
        // Neither is allowed in a document: the page would write the results of one analysis below another, or twice.
        String twice = "urn:entry[count(urn:procedure) > 1]", more = "count(distinct-values(" + time + ")) > 1";
        refuseWhen(
                next,
                data
                        + twice
                        + RESULT_BELOW
                        + (time.contains("ext:")
                                ? ""
                                : " or " + data + "urn:entry/urn:procedure[" + more + "]" + RESULT_BELOW),
                "an entry with two analyses, or an analysis with two times");
        return true;
    }

    /**
     * Gives each name of an analysis or a parameter its rows, where the page puts all results of one code under the first
     * name; draws the parameters of an analysis beside a result of its own; and writes what the table cannot show: the
     * words in the place of a result whose date or name is in doubt, and after the table for one without a place.
     */
    private static void rowForEachName(Element site) {
        Element template = site;
        while (!"template".equals(template.getLocalName())) template = (Element) template.getParentNode();
        Document doc = site.getOwnerDocument();
        if ("allTimeList".equals(site.getAttribute("name"))) {
            writeUnplaced(table(site), ".", "analysis");
            writeEmpty(table(site), ".", "analysis", false);
            // A time without a value takes the column from the one after it: nothing is unequal to no value.
            for (Element times : instructions(site, "for-each"))
                times.setAttribute(
                        "select", times.getAttribute("select") + "[normalize-space(@value)][" + POSSIBLE + "]");
            for (Element rows : instructions(doc.getDocumentElement(), "template"))
                if ("AnalüüsidSisu".equals(rows.getAttribute("name"))) rowForEachName40(rows);
            return;
        }
        boolean samples = timeOfKey(site).contains("ext:");
        writeUnplaced(table(site), "$data", samples ? "sample" : "analysis");
        writeEmpty(table(site), "$data", samples ? "sample" : "analysis", !samples);
        if (!samples) noColumnForAnImpossibleDay(template);
        String of = "$data/urn:entry/urn:procedure", mine = of + "[" + UNITS + "named(urn:code) = $ThisAnalysis]";
        int loops = 0;
        for (Element loop : instructions(template, "for-each")) {
            String select = loop.getAttribute("select");
            if (select.contains("key('AnalysisKey'")) {
                loop.setAttribute("select", UNITS + "firsts(" + of + ")/..");
                loops++;
            } else if (select.contains("key('ParamKey'")) {
                String below = "/urn:entryRelationship/urn:observation";
                loop.setAttribute(
                        "select", UNITS + "firsts(" + mine + below + "[" + UNITS + "parameter(urn:code) != 'ANA'])");
                loops++;
            }
        }
        if (loops != 2) throw new IllegalStateException("a lab table with " + loops + " loops for its rows");
        int both = 0;
        for (Element choose : instructions(template, "choose")) if (ownRowAndParameters(choose, mine)) both++;
        if (both != 1) throw new IllegalStateException("a lab table with " + both + " choices of its rows");
        if (samples) {
            columnForEachTime(doc.getDocumentElement());
            wordsForADateInDoubt(template);
        }
        String code = "urn:code/@code";
        for (String variable : new String[] {"ThisAnalysis", "ThisParameter"}) {
            replaceIn(template, code + " = $" + variable, UNITS + "named(urn:code) = $" + variable);
            for (Element v : instructions(template, "variable")) {
                String select = v.getAttribute("select");
                if (variable.equals(v.getAttribute("name")) && select.endsWith(code))
                    v.setAttribute(
                            "select", select.substring(0, select.length() - code.length()) + UNITS + "named(urn:code)");
                if ((variable + "Name").equals(v.getAttribute("name")) && select.endsWith("/" + NAME)) {
                    Element doubt = doc.createElementNS(XSL, "xsl:variable");
                    doubt.setAttribute("name", "forge-doubt-" + variable);
                    doubt.setAttribute(
                            "select",
                            UNITS + "name-in-doubt(" + select.substring(0, select.length() - NAME.length() - 1) + ")");
                    v.getParentNode().insertBefore(doubt, v);
                }
            }
            for (Element name : instructions(template, "value-of"))
                if (name.getAttribute("select").equals("$" + variable + "Name"))
                    wordsInstead(name, "$forge-doubt-" + variable);
        }
    }

    /** The same in the table of 4.0, which goes through a list of analyses and one of parameters, both by name. */
    private static void rowForEachName40(Element template) {
        String code = "urn:code/@code", list = "$procedureNodeList", param = "$param/", procedure = "$procedure/";
        int firsts = 0;
        for (Element first : instructions(template, "if"))
            if (first.getAttribute("test").startsWith("$position1 = 1 or ")) {
                first.setAttribute(
                        "test",
                        "$procedure is " + list + "[" + UNITS + "named(urn:code) = $procedure/" + UNITS
                                + "named(urn:code)][1]");
                firsts++;
            }
        if (firsts != 1) throw new IllegalStateException("a lab table with " + firsts + " tests for its rows");
        replaceIn(
                template,
                code + " = " + procedure + code,
                UNITS + "named(urn:code) = " + procedure + UNITS + "named(urn:code)");
        replaceIn(
                template,
                code + " = " + param + code,
                UNITS + "parameter(urn:code) = " + param + UNITS + "parameter(urn:code)");
        for (String of : new String[] {"$procedure", "$param"})
            for (Element name : instructions(template, "value-of"))
                if (name.getAttribute("select").equals(of + "/urn:code/" + NAME))
                    wordsInstead(name, UNITS + "name-in-doubt(" + of + "/urn:code)");
    }

    /** An analysis with a result of its own has a row for it, and then one for each parameter: the page has only one. */
    private static boolean ownRowAndParameters(Element choose, String analyses) {
        Element when = (Element) nextElement(choose.getFirstChild(), true);
        String test = when.getAttribute("test"), below = "/urn:entryRelationship/urn:observation";
        if (!test.equals("urn:procedure" + below + "/urn:code/@code='ANA'")) return false;
        Element otherwise = (Element) nextElement(when);
        String results = "[" + RESULT + "]", parameters = "[" + UNITS + "parameter(urn:code) != 'ANA']";
        String all = analyses + below, named = "exists(" + all + parameters + results + ")";
        for (Object[] one : new Object[][] {
            {when, "exists(" + all + NO_PARAMETER + results + ") or " + test + " and not(" + named + ")"},
            {otherwise, named + " or not(" + test + ")"}
        }) {
            Element rows = condition(choose, (String) one[1]);
            while (((Element) one[0]).getFirstChild() != null) rows.appendChild(((Element) one[0]).getFirstChild());
            choose.getParentNode().insertBefore(rows, choose);
        }
        choose.getParentNode().removeChild(choose);
        return true;
    }

    /** Whether the time in the context is no day that every calendar lacks, as 20149999. */
    private static final String POSSIBLE = "not(" + UNITS + "impossible(string(@value)))";

    /** The columns of a table that goes by the time of the analysis; a result without one has a line after it. */
    private static void noColumnForAnImpossibleDay(Element template) {
        int columns = 0;
        for (Element loop : instructions(template.getOwnerDocument().getDocumentElement(), "for-each")) {
            String select = loop.getAttribute("select"), time = "urn:procedure/urn:effectiveTime";
            if (!select.contains("key('TimeKey'") || !select.contains(time)) continue;
            loop.setAttribute("select", select.replace(time, time + "[" + POSSIBLE + "]"));
            columns++;
        }
        if (columns < 4) throw new IllegalStateException("a lab table with " + columns + " loops for its columns");
    }

    /** A column for each time of a sample: the page has one for each analysis that comes first with one of its times. */
    private static void columnForEachTime(Element root) {
        String sampled = "urn:procedure/ext:specimen/ext:productOf/ext:process/ext:effectiveTime",
                time = sampled + "/@value",
                moment = UNITS + "moment(.)";
        int columns = 0, cells = 0;
        for (Element loop : instructions(root, "for-each")) {
            if (!loop.getAttribute("select").contains("key('TimeKey'")) continue;
            loop.setAttribute(
                    "select",
                    "for $forge-time in sort(distinct-values($data/urn:entry/urn:procedure/" + UNITS
                            + "sampled(.))) return ($data/urn:entry/" + sampled + ")[" + moment
                            + " = $forge-time][1]");
            for (Element sort : instructions(loop, "sort")) loop.removeChild(sort);
            for (String kind : new String[] {"variable", "with-param"})
                for (Element e : instructions(loop, kind))
                    if (e.getAttribute("select").equals(time)) e.setAttribute("select", moment);
            columns++;
        }
        for (Element test : instructions(root, "if")) {
            String is = test.getAttribute("test"), same = time + " = $ThisTime";
            if (!is.contains(same)) continue;
            test.setAttribute("test", is.replace(same, sampled + "/" + moment + " = $ThisTime"));
            cells++;
        }
        if (cells != 2) throw new IllegalStateException("a lab table with " + cells + " cells for a time");
        if (columns < 4) throw new IllegalStateException("a lab table with " + columns + " loops for its columns");
    }

    /** The words in the place of a result whose sample is not surely that of its column. */
    private static void wordsForADateInDoubt(Element template) {
        int cells = 0;
        for (Element call : instructions(template, "call-template")) {
            if (!"LaboriVäärtus".equals(call.getAttribute("name"))) continue;
            Element span = (Element) call.getParentNode();
            while (XSL.equals(span.getNamespaceURI())) span = (Element) span.getParentNode();
            Element cell = (Element) span.getParentNode();
            Element choose = cell.getOwnerDocument().createElementNS(XSL, "xsl:choose");
            Element when = cell.getOwnerDocument().createElementNS(XSL, "xsl:when");
            Element otherwise = cell.getOwnerDocument().createElementNS(XSL, "xsl:otherwise");
            when.setAttribute("test", UNITS + "date-in-doubt(" + passed(call, "andmed") + ")");
            when.appendChild(place(cell.getOwnerDocument()));
            cell.insertBefore(choose, cell.getFirstChild());
            choose.appendChild(when);
            choose.appendChild(otherwise);
            for (Node n = choose.getNextSibling(), next; n != null; n = next) {
                next = n.getNextSibling();
                boolean last = n == span;
                otherwise.appendChild(n);
                if (last) break;
            }
            cells++;
        }
        if (cells != 2) throw new IllegalStateException("a lab table with " + cells + " places for its results");
    }

    /** The lab table that this variable stands in, or before. */
    private static Element table(Element variable) {
        for (Node n = variable.getParentNode(); n instanceof Element e; n = n.getParentNode())
            if (e.getNamespaceURI() == null && "table".equals(e.getLocalName())) return e;
        for (Node n = variable.getNextSibling(); n != null; n = n.getNextSibling())
            if (n instanceof Element e && firstTable(e) instanceof Element table) return table;
        throw new IllegalStateException("a variable of a lab table without one");
    }

    private static Element firstTable(Element in) {
        if (in.getNamespaceURI() == null && "table".equals(in.getLocalName())) return in;
        for (Node n = in.getFirstChild(); n != null; n = n.getNextSibling())
            if (n instanceof Element e && firstTable(e) instanceof Element table) return table;
        return null;
    }

    /**
     * After the table of the narrative, a line for each analysis with results that the narrative does not have, and one
     * more when nobody can tell whether it has them (rule 21). The page reads the narrative alone.
     */
    private static void narrative(Element site, StrictCatalogue.Record record) {
        if (!XSL.equals(site.getNamespaceURI())
                || !"data".equals(site.getAttribute("name"))
                || !LAB_SECTION.equals(site.getAttribute("select")))
            throw new IllegalStateException("catalogue record " + record.id() + " names another variable");
        Element table = table(site);
        if (!writes(table, "$data/urn:text/urn:table/urn:tbody/urn:tr"))
            throw new IllegalStateException("catalogue record " + record.id() + " names another table");
        Document doc = site.getOwnerDocument();
        Element more = doc.createElementNS(XSL, "xsl:if");
        more.setAttribute("test", UNITS + "narrative-unsure($data)");
        Element line = doc.createElementNS(null, "p");
        Element text = doc.createElementNS(XSL, "xsl:value-of");
        text.setAttribute("select", UNITS + "narrative-line($data[1])");
        line.appendChild(text);
        more.appendChild(line);
        table.getParentNode().insertBefore(more, table.getNextSibling());
        // That text can show a stopped result like a finished one.
        writeLines(table, UNITS + "stopped-lines($data, $data/urn:entry//urn:observation)");
        writeAfterTable(table, UNITS + "narrative-lost($data)", "withdrawn-title");
    }

    private static void writeUnplaced(Element table, String sections, String by) {
        writeLost(table, sections, UNITS + "unplaced(" + sections + ", '" + by + "')");
    }

    /** After a lab table, a line for each result of these sections that has no place in it, and for what was stopped. */
    private static void writeLost(Element table, String sections, String lost) {
        writeAfterTable(table, UNITS + "lost-texts(" + sections + ")", "title");
        writeLines(table, UNITS + "remark-lines(" + sections + ")");
        writeLines(table, UNITS + "stopped-lines(" + sections + ", " + lost + ")");
        writeAfterTable(table, "(" + lost + ")[not(" + UNITS + "says-stopped(.))]", "title");
    }

    private static final String WITH_A_TEXT = "[urn:text ! Q{urn:forge-strict:status}has-text(.) = true()]";

    /**
     * After a lab table, a line for each parameter whose place for a result is empty and has no cell in it (rule 22).
     *
     * @param decided whether the words for such a result in this table are decided; if not, only one with a text has any,
     *     since that text can be the result
     */
    private static void writeEmpty(Element table, String sections, String by, boolean decided) {
        String empty = UNITS + "unplaced-empty(" + sections + ", '" + by + "')";
        if (decided) writeLines(table, UNITS + "empty-lines(" + empty + ")");
        writeAfterTable(table, UNITS + "empty-parts(" + empty + ")" + (decided ? "" : WITH_A_TEXT), "title");
    }

    /** After a table for the oldest documents, a line for each result that stands there under the date of the document. */
    private static void writeDated(Element table, String results) {
        writeLines(table, UNITS + "dated-lines(" + results + ")");
    }

    private static void writeLines(Element table, String lines) {
        Document doc = table.getOwnerDocument();
        Element each = doc.createElementNS(XSL, "xsl:for-each");
        each.setAttribute("select", lines);
        Element line = doc.createElementNS(null, "p");
        Element text = doc.createElementNS(XSL, "xsl:value-of");
        text.setAttribute("select", ".");
        line.appendChild(text);
        each.appendChild(line);
        table.getParentNode().insertBefore(each, table.getNextSibling());
    }

    /** After a lab table, the words for each of these results, with the name of its analysis (rule 26). */
    private static void writeAfterTable(Element table, String results, String title) {
        Document doc = table.getOwnerDocument();
        Element each = doc.createElementNS(XSL, "xsl:for-each");
        each.setAttribute("select", results);
        Element line = doc.createElementNS(null, "p");
        Element name = doc.createElementNS(XSL, "xsl:value-of");
        name.setAttribute("select", UNITS + title + "(.)");
        line.appendChild(name);
        line.appendChild(place(doc));
        each.appendChild(line);
        table.getParentNode().insertBefore(each, table.getNextSibling());
    }

    /** The words in the place of what this instruction writes, when the test holds. */
    private static void wordsInstead(Element written, String test) {
        Document doc = written.getOwnerDocument();
        Element choose = doc.createElementNS(XSL, "xsl:choose");
        Element when = doc.createElementNS(XSL, "xsl:when");
        when.setAttribute("test", test);
        when.appendChild(place(doc));
        Element otherwise = doc.createElementNS(XSL, "xsl:otherwise");
        choose.appendChild(when);
        choose.appendChild(otherwise);
        written.getParentNode().replaceChild(choose, written);
        otherwise.appendChild(written);
    }

    /** The place that gets the unprocessable words. */
    private static Element place(Document doc) {
        Element place = doc.createElementNS(null, "span");
        place.setAttributeNS(null, MARKER, "{$" + NONCE_PARAM + "}:" + StrictParts.PLACE);
        return place;
    }

    private static final String ANALYSIS = "urn:entry/urn:procedure/urn:entryRelationship/urn:observation";

    private static final String RESULT_BELOW = "//urn:observation/urn:value[" + SAYS + "]";

    /**
     * Whether no row shows a result (rule 26). These tables have a row for each code of an analysis. When the first
     * analysis of a code has a parameter "ANA", which stands for none, all results of that code are in that row; else
     * there is a row for each code of a parameter, but not for "ANA".
     */
    private static final String ROWLESS_BY_KEY = "$data/urn:entry/urn:procedure[not(urn:code/@code)]" + RESULT_BELOW
            + " or (some $forge-a in $data/urn:entry/urn:procedure/urn:entryRelationship/urn:observation"
            + "[not(urn:code/@code != 'ANA')][." + RESULT_BELOW + "] satisfies"
            + " not(key('AnalysisKey', $forge-a/../../urn:code/@code, root($forge-a))[1]/ancestor::urn:entry[1]"
            + "/urn:procedure/urn:entryRelationship/urn:observation/urn:code/@code = 'ANA'))";

    /** The time that the columns of this table go by, from its analysis, or null. */
    private static String timeOfKey(Element data) {
        String analyses = LAB_SECTION + "/urn:entry/urn:procedure/";
        for (Node n = data.getOwnerDocument().getDocumentElement().getFirstChild(); n != null; n = n.getNextSibling())
            if (n instanceof Element key
                    && "key".equals(key.getLocalName())
                    && "TimeKey".equals(key.getAttribute("name"))
                    && key.getAttribute("match").startsWith(analyses))
                return key.getAttribute("match").substring(analyses.length()).replaceFirst("/@value$", "") + "/@value";
        return null;
    }

    /** With two times a result would stand in the columns of both, one perhaps the date of another sample. */
    private static String twice(String time) {
        return "count(distinct-values(" + time + ")) > 1";
    }

    /** What has this time. A result without it is in no column, so it has a line after the table (rule 26). */
    private static String at(String time) {
        return "[" + time + "[normalize-space()]]";
    }

    /**
     * The tables for the oldest documents and answers read a document in which a result without any time has the date of
     * the document (rule 26). One that has a time, but not the one they go by, has a line after them. In the
     * first answers a template of its own writes the headings of the days, and must read the same document.
     */
    private static void fromTheDatedDocument(Element variable, boolean byResult) {
        var readers = new java.util.ArrayList<Element>();
        if (byResult) {
            Node loop = variable.getParentNode();
            while (loop instanceof Element e && !"for-each".equals(e.getLocalName())) loop = loop.getParentNode();
            if (loop instanceof Element e) readers.add(e);
        } else {
            readers.add(variable);
            for (Element template : instructions(variable.getOwnerDocument().getDocumentElement(), "template"))
                if ("AllTimes".equals(template.getAttribute("name")))
                    for (Element data : instructions(template, "variable"))
                        if (LAB_SECTION.equals(data.getAttribute("select"))) readers.add(data);
        }
        String sections = LAB_SECTION.substring(0, LAB_SECTION.indexOf('[') + 1);
        if (readers.size() != (byResult ? 1 : 2)
                || !readers.stream().allMatch(e -> e.getAttribute("select").startsWith(sections)))
            throw new IllegalStateException("a lab table for the oldest documents without its section");
        for (Element reader : readers)
            reader.setAttribute("select", UNITS + "dated(., " + byResult + "())/" + reader.getAttribute("select"));
    }

    /**
     * A cell of the first answers has every result of its analysis, parameter and day, one below the other. When one of
     * several is there by the date of the document alone, nobody can tell which, so the cell gives way. The tables that go
     * by the time of a result have the words for any two in one cell.
     */
    private static void undatedBesideAnother(Element data) {
        int cells = 0;
        for (Element results : instructions((Element) data.getParentNode(), "for-each")) {
            if (!"$data/urn:entry".equals(results.getAttribute("select"))
                    || !"td".equals(results.getParentNode().getLocalName())) continue;
            boolean parameter = false;
            for (Node n = results.getParentNode(); n instanceof Element e && !parameter; n = n.getParentNode())
                parameter = declares(e, "ThisParameter");
            wordsInstead(
                    results,
                    UNITS + "undated-meets($data, $ThisAnalysis, " + (parameter ? "$ThisParameter" : "()")
                            + ", $ThisTime)");
            cells++;
        }
        if (cells != 2) throw new IllegalStateException("the table of the first answers has " + cells + " cells");
    }

    /** Whether a result has two times in this list of times, from which a time without a value is taken out. */
    private static String undatedInList(Element list) {
        String analysis = "urn:entry/urn:procedure", time = "/urn:effectiveTime";
        var undated = new java.util.ArrayList<String>();
        for (Node n = nextElement(list.getFirstChild(), true); n instanceof Element e; n = nextElement(n)) {
            String select = e.getAttribute("select");
            if (!"for-each".equals(e.getLocalName()) || !select.startsWith(analysis) || !select.endsWith(time))
                return null;
            String holder = select.substring(0, select.length() - time.length());
            if (holder.equals(analysis)) return null;
            undated.add(
                    holder + "[" + twice("urn:effectiveTime/@value[normalize-space()]") + "]/urn:value[" + SAYS + "]");
            // It would take the column from the time after it: nothing is unequal to no value.
            e.setAttribute("select", select + "[normalize-space(@value)]");
        }
        return undated.isEmpty() ? null : String.join(" or ", undated);
    }

    private static Node nextElement(Node n, boolean itself) {
        return itself && n instanceof Element ? n : n == null ? null : nextElement(n);
    }

    private static Node nextElement(Node n) {
        do n = n.getNextSibling();
        while (n != null && !(n instanceof Element));
        return n;
    }

    /** The analyses whose results the row of this variable shows. */
    private static String row(Element variable) {
        for (Node n = variable.getParentNode(); n instanceof Element e; n = n.getParentNode()) {
            if (!XSL.equals(e.getNamespaceURI())) continue;
            if ("AnalüüsidSisu".equals(e.getAttribute("name")))
                return RESULTS.formatted("$procedure/urn:code/@code", SAME_ROW);
            if ("template".equals(e.getLocalName())) return RESULTS.formatted("$ThisAnalysis", "");
            if (declares(e, "ThisParameter")) return "(. | " + RESULTS.formatted("$ThisAnalysis", SAME_PARAMETER) + ")";
        }
        throw new IllegalStateException("a reference outside a template");
    }

    /** Whether the reference of the row is a text, as in the answers of the first versions, drawn by 6.0 to 9.0. */
    private static boolean text(Element variable) {
        return writes(variable, "urn:observationRange/urn:text");
    }

    private static boolean writes(Node in, String path) {
        for (Node n = in.getFirstChild(); n != null; n = n.getNextSibling())
            if (n instanceof Element e && (e.getAttribute("select").contains(path) || writes(e, path))) return true;
        return false;
    }

    private static boolean declares(Element parent, String variable) {
        for (Node n = parent.getFirstChild(); n != null; n = n.getNextSibling())
            if (n instanceof Element e
                    && XSL.equals(e.getNamespaceURI())
                    && "variable".equals(e.getLocalName())
                    && variable.equals(e.getAttribute("name"))) return true;
        return false;
    }

    /** Such an instruction directly before this one, so that its last text touches the first one of this, or null. */
    private static Element before(Element site, String kind) {
        Node n = site.getPreviousSibling();
        while (n instanceof org.w3c.dom.Comment
                || n instanceof org.w3c.dom.Text t && t.getData().isBlank()) n = n.getPreviousSibling();
        return n instanceof Element e && XSL.equals(e.getNamespaceURI()) && kind.equals(e.getLocalName()) ? e : null;
    }

    /**
     * Where a stylesheet writes {@code P/@value} and then {@code P/@unit}, each is taken from the first element that has
     * it. With several elements at P a number could get the unit of another, and a code the name of another; and of
     * several numbers only the first is shown, without a word on the others. Such a document is refused (rule 22). This
     * needs no record, since it can only refuse.
     */
    private static void guardPairs(Element root) {
        var written = new java.util.LinkedHashMap<Element, String>();
        collectValues(root, written);
        written.forEach((second, select) -> {
            if (!"value-of".equals(second.getLocalName())) return;
            for (String[] pair : PAIRS) {
                if (!select.endsWith("/" + pair[1])) continue;
                String path = select.substring(0, select.length() - pair[1].length() - 1);
                boolean both = written.entrySet().stream()
                        .anyMatch(first -> first.getValue().equals(path + "/" + pair[0])
                                && context(first.getKey()) == context(second));
                if (both) {
                    giveWayWhen(
                            second,
                            "count((" + path + ")[" + pair[0] + "][1] | (" + path + ")[" + pair[1] + "][1]) > 1"
                                    + ("@unit".equals(pair[1]) ? " or count((" + path + ")[" + SAYS + "]) > 1" : ""),
                            "a value and its " + pair[1] + " are of different elements, or one of several values");
                }
            }
        });
    }

    /** The way to the one vaccine that a row or a line on a vaccination shows, and to its number in the series. */
    private static final Pattern FIRST_VACCINE =
            Pattern.compile("(.*)urn:entryRelationship\\[1]/urn:(?:substanceAdministration|sequenceNumber)/.*");

    /** The way to the date of the next vaccination, which stands after the vaccine. */
    private static final Pattern NEXT_DATE = Pattern.compile("(.*)urn:entryRelationship\\[2]/urn:procedure/.*");

    /** The way to what is said of a performer or of a method. */
    private static final Pattern PERFORMER_OR_METHOD =
            Pattern.compile("([^\\[\\]]*?urn:(?:performer|methodCode))/(.*)");

    /**
     * Where a page writes of several vaccines, performers or methods only the first one and says nothing of the others, the
     * words stand in that place (rule 22). A second performer counts only for what is said of both and is not the same.
     */
    private static void guardFirst(Element root) {
        var written = new java.util.LinkedHashMap<Element, String>();
        collectValues(root, written);
        written.forEach((site, select) -> {
            if (select.contains("|") || select.contains(",") || !select.matches("(?:\\.\\./|urn:|ext:|\\./).*")) return;
            Element place = "with-param".equals(site.getLocalName()) ? (Element) site.getParentNode() : site;
            if (!holdsWhatItWrites(place)) return;
            Matcher vaccine = FIRST_VACCINE.matcher(select), next = NEXT_DATE.matcher(select);
            Matcher performer = PERFORMER_OR_METHOD.matcher(select);
            String another = "exists(%surn:entryRelationship[position() gt 1]/urn:substanceAdministration)";
            if (vaccine.matches()) giveWayWhen(place, another.formatted(vaccine.group(1)), "one of several vaccines");
            else if (next.matches())
                giveWayWhen(
                        place,
                        another.formatted(next.group(1)) + " and exists(" + next.group(1)
                                + "urn:entryRelationship[position() gt 2]/urn:procedure)",
                        "a next vaccination after several vaccines");
            else if (performer.matches() && "value-of".equals(site.getLocalName()))
                giveWayWhen(
                        place,
                        "count(distinct-values((" + performer.group(1) + ")/normalize-space(string-join("
                                + performer.group(2) + ", ' '))[. != ''])) > 1",
                        "one of several performers or methods");
        });
    }

    private static void collectValues(Element element, Map<Element, String> into) {
        if (XSL.equals(element.getNamespaceURI())
                && java.util.Set.of("value-of", "with-param").contains(element.getLocalName()))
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

    /** Where a function of the units refuses what an instruction asks, the nonce, and the part round it gives way. */
    private static void catchRefusals(Element root) {
        for (String kind : new String[] {"value-of", "variable"})
            for (Element found : instructions(root, kind)) {
                Element asks = found;
                String select = asks.getAttribute("select");
                if (!select.contains(UNITS)
                        || kind.equals("variable")
                                && !java.util.Set.of("väärtus", "forge-apart").contains(asks.getAttribute("name")))
                    continue;
                // The try writes the text itself: Saxon may compute what a try selects only after it has left it.
                Document doc = root.getOwnerDocument();
                Element attempt = doc.createElementNS(XSL, "xsl:try");
                if (kind.equals("variable")) {
                    asks.removeAttribute("select");
                    asks.appendChild(attempt);
                    asks = doc.createElementNS(XSL, "xsl:value-of");
                    asks.setAttribute("select", select);
                } else asks.getParentNode().replaceChild(attempt, asks);
                attempt.appendChild(asks);
                Element refused = doc.createElementNS(XSL, "xsl:catch");
                refused.setAttribute("errors", "*:UNSAFE_FIDELITY");
                refused.setAttribute("select", "$" + NONCE_PARAM);
                attempt.appendChild(refused);
            }
    }

    /** Refuses the document when the test holds. */
    private static void refuseWhen(Element before, String test, String reason) {
        writeWhen(before, test, "error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), '" + reason + "')");
    }

    private static void writeWhen(Element before, String test, String select) {
        Element check = condition(before, test);
        Element written = before.getOwnerDocument().createElementNS(XSL, "xsl:value-of");
        written.setAttribute("select", select);
        check.appendChild(written);
        before.getParentNode().insertBefore(check, before);
    }

    /**
     * When the test holds, the part of the page round this instruction gives way to the unprocessable words (rule 20): the
     * nonce stands there, and {@link StrictResultTree} replaces the smallest part round it. Where what the instruction
     * writes would stand outside that part, the document is refused.
     */
    private static void giveWayWhen(Element before, String test, String reason) {
        List<Element> rows = "variable".equals(before.getLocalName()) ? rowsAfter(before) : List.of();
        if (!rows.isEmpty())
            for (Element row : rows)
                writeWhen((Element) nextElement(row.getFirstChild(), true), test, "$" + NONCE_PARAM);
        else if (holdsWhatItWrites(before)) writeWhen(before, test, "$" + NONCE_PARAM);
        else refuseWhen(before, test, reason);
    }

    /** The rows that follow a variable and are drawn for what it was read from. */
    private static List<Element> rowsAfter(Element variable) {
        var rows = new java.util.ArrayList<Element>();
        for (Node n = nextElement(variable); n != null; n = nextElement(n)) rows(n, rows);
        return rows;
    }

    private static void rows(Node in, List<Element> rows) {
        if (!(in instanceof Element e)) return;
        if ("tr".equals(e.getLocalName()) && !XSL.equals(e.getNamespaceURI())) rows.add(e);
        else if (XSL.equals(e.getNamespaceURI())
                && java.util.Set.of("if", "choose", "when", "otherwise").contains(e.getLocalName()))
            for (Node n = e.getFirstChild(); n != null; n = n.getNextSibling()) rows(n, rows);
    }

    /** The variables whose text the page shows, or takes a class from: a reference, a result and its mark. */
    private static final java.util.Set<String> SHOWN_LATER =
            java.util.Set.of("spec", "väärtus", "abnormal", "abnormalTulem");

    private static boolean holdsWhatItWrites(Element site) {
        String round = null;
        for (Node n = site.getParentNode(); n instanceof Element e; n = n.getParentNode()) {
            if (!XSL.equals(e.getNamespaceURI())) {
                if (round == null) round = e.getLocalName();
            } else if (VALUES.contains(e.getLocalName())
                    && !("variable".equals(e.getLocalName()) && SHOWN_LATER.contains(e.getAttribute("name"))))
                return false;
        }
        if (round != null && java.util.Set.of("table", "tbody", "thead", "tr").contains(round)) return true;
        return !"variable".equals(site.getLocalName()) && !writesBlocks(site);
    }

    private static boolean writesBlocks(Element in) {
        for (Node n = in.getFirstChild(); n != null; n = n.getNextSibling())
            if (n instanceof Element e
                    && (!XSL.equals(e.getNamespaceURI())
                                    && !java.util.Set.of("b", "i", "u", "span", "br", "font", "sup", "sub")
                                            .contains(e.getLocalName())
                            || writesBlocks(e))) return true;
        return false;
    }

    /**
     * Puts the {@link #DOCTYPE} instruction in place of a constant {@code <!DOCTYPE html>} written without escaping. In
     * the result tree such a text looks the same whether the stylesheet or the document wrote it; the nonce tells.
     */
    private static void nameDoctypes(Element parent) {
        for (Node n = parent.getFirstChild(), next; n != null; n = next) {
            next = n.getNextSibling();
            if (!(n instanceof Element e)) continue;
            if (XSL.equals(e.getNamespaceURI()) && VALUES.contains(e.getLocalName())) continue;
            if (!XSL.equals(e.getNamespaceURI())
                    || !"text".equals(e.getLocalName())
                    || !"yes".equals(e.getAttribute("disable-output-escaping"))
                    || !HTML_DOCTYPE.matcher(e.getTextContent()).matches()) {
                nameDoctypes(e);
                continue;
            }
            Element instruction = e.getOwnerDocument().createElementNS(XSL, "xsl:processing-instruction");
            instruction.setAttribute("name", DOCTYPE);
            Element nonce = e.getOwnerDocument().createElementNS(XSL, "xsl:value-of");
            nonce.setAttribute("select", "$" + NONCE_PARAM);
            instruction.appendChild(nonce);
            parent.replaceChild(instruction, e);
        }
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

    /** The mark of a denied or cancelled statement in its {@code negationInd} ({@link StrictMarkedDocument}). */
    private static final String MARKED = "@negationInd[matches(., '^\\p{Co}$')]";

    private static final Pattern NEGATION =
            Pattern.compile("(.*)@negationInd\\s*=\\s*'(?:true|false)'", Pattern.DOTALL);

    /** By the text of a statement the passport writes in English that the vaccinations have ended. */
    private static final Pattern BY_TEXT = Pattern.compile("((?:urn:procedure|\\.\\.)/.*/urn:procedure/)urn:text");

    /**
     * Where the page writes a word of its own for a statement, the place of the unprocessable words when that statement
     * has given way (rule 32): an answer by {@code negationInd}, and the heading of a death.
     */
    private static void wordsForDenied(Element root) {
        for (Element choose : instructions(root, "choose")) {
            Element first = (Element) nextElement(choose.getFirstChild(), true);
            var negation = NEGATION.matcher(first.getAttribute("test"));
            if (!negation.matches() && !(negation = BY_TEXT.matcher(first.getAttribute("test"))).matches()) continue;
            Element none = root.getOwnerDocument().createElementNS(XSL, "xsl:value-of");
            none.setAttribute("select", NOT_RECORDED);
            answer(choose, first, negation.group(1) + MARKED, place(root.getOwnerDocument()));
            answer(
                    choose,
                    first,
                    negation.group(1) + "@negationInd[. = '" + StrictMarkedDocument.UNANSWERED + "']",
                    none);
        }
        for (Element asks : instructions(root, "if")) wordsBelowAHeading(asks);
        for (Element choose : instructions(root, "choose")) {
            Element first = (Element) nextElement(choose.getFirstChild(), true);
            if (!namesACode(choose)) continue;
            Element when = root.getOwnerDocument().createElementNS(XSL, "xsl:when");
            when.setAttribute("test", "ancestor::*/" + MARKED);
            when.appendChild(place(root.getOwnerDocument()));
            choose.insertBefore(when, first);
        }
        writeDeath(root);
        for (String mark : List.of("b", "i")) for (Element label : within(root, mark)) wordsAfterALabel(label);
    }

    /**
     * The labels that a page writes whatever follows, with the marks of the statement whose value would stand there. A
     * number or a time of a statement that has given way leaves nothing, so the words stand after the label (rule 32).
     */
    private static final Map<String, String> LABELS = Map.of(
            "Vanus:",
                    "/urn:ClinicalDocument/urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='AGE']"
                            + "/urn:entry/urn:observation/" + MARKED,
            "Kasutamise ajaline kestvus:", MARKED,
            "Proovimaterjali mitteadekvaatsuse põhjus:", "ancestor::*/" + MARKED);

    private static void wordsAfterALabel(Element label) {
        String marks = LABELS.get(label.getTextContent().strip());
        if (marks == null) return;
        Element when = instruction(label, "if", "test", marks);
        when.appendChild(place(label.getOwnerDocument()));
        label.getParentNode().insertBefore(when, label.getNextSibling());
    }

    private static List<Element> within(Element root, String name) {
        var found = root.getElementsByTagNameNS("*", name);
        List<Element> out = new java.util.ArrayList<>();
        for (int i = 0; i < found.getLength(); i++) out.add((Element) found.item(i));
        return out;
    }

    /** A block that the page draws when a statement is not denied. */
    private static final Pattern NOT_DENIED = Pattern.compile("(.*)@negationInd\\s*!=\\s*'true'", Pattern.DOTALL);

    /**
     * Such a block has a heading that states a fact, and below it the parts of the statement, of which there can be none.
     * When the statement has given way or has no answer, that stands first below the heading.
     */
    private static void wordsBelowAHeading(Element asks) {
        var negation = NOT_DENIED.matcher(asks.getAttribute("test"));
        if (!negation.matches()) return;
        Document doc = asks.getOwnerDocument();
        Element parts = instructions(asks, "for-each").get(0);
        String statement = negation.group(1).replaceFirst("/$", "");
        if (!parts.getAttribute("select").startsWith(statement + "/"))
            throw new IllegalStateException("a block for a statement that lists the parts of another");
        String nothing = "empty(" + parts.getAttribute("select") + ")";
        Element choose = doc.createElementNS(XSL, "xsl:choose");
        Element unanswered = doc.createElementNS(XSL, "xsl:when"), denied = doc.createElementNS(XSL, "xsl:when");
        unanswered.setAttribute("test", negation.group(1) + "@negationInd = '" + StrictMarkedDocument.UNANSWERED + "'");
        Element none = doc.createElementNS(XSL, "xsl:value-of");
        none.setAttribute("select", NOT_RECORDED);
        Element line = doc.createElementNS(null, "p");
        line.appendChild(none);
        unanswered.appendChild(line);
        denied.setAttribute("test", "exists(" + negation.group(1) + MARKED + ") and " + nothing);
        denied.appendChild(place(doc));
        choose.appendChild(unanswered);
        choose.appendChild(denied);
        parts.getParentNode().insertBefore(choose, parts);
    }

    /** What the document does not record, in its language. Without a prefix: the dental stylesheets have another one. */
    private static final String NOT_RECORDED =
            "for $l in upper-case(normalize-space((/*:ClinicalDocument/*:languageCode/@code)[1]))"
                    + " return if ($l = 'RUS') then '[не указано]' else if ($l = 'ENG') then '[not recorded]'"
                    + " else '[ei ole märgitud]'";

    /** Writes this before the first answer when the test holds, in a cell when the answers are cells. */
    private static void answer(Element choose, Element first, String test, Element written) {
        Document doc = choose.getOwnerDocument();
        Element when = doc.createElementNS(XSL, "xsl:when");
        when.setAttribute("test", test);
        Node cell = nextElement(first.getFirstChild(), true);
        Element in = when;
        if (cell instanceof Element e && "td".equals(e.getLocalName()) && e.getNamespaceURI() == null) {
            in = doc.createElementNS(null, "td");
            when.appendChild(in);
        }
        in.appendChild(written);
        choose.insertBefore(when, first);
    }

    /** Whether the page only writes a text of its own for each code, such as a disease in English. */
    private static boolean namesACode(Element choose) {
        for (Node n = nextElement(choose.getFirstChild(), true); n != null; n = nextElement(n.getNextSibling(), true)) {
            if (!((Element) n).getLocalName().equals("when")
                    || !((Element) n).getAttribute("test").matches("@code\\s*=\\s*'[^']*'")) return false;
            Node text = nextElement(n.getFirstChild(), true);
            if (text == null || !"text".equals(text.getLocalName()) || nextElement(text.getNextSibling(), true) != null)
                return false;
        }
        return true;
    }

    private static void writeDeath(Element in) {
        for (Node n = in.getFirstChild(); n != null; n = n.getNextSibling()) {
            if (!(n instanceof Element e)) continue;
            if (!"b".equals(e.getLocalName())
                    || !"SURM".equals(e.getTextContent().strip())) {
                writeDeath(e);
                continue;
            }
            Document doc = in.getOwnerDocument();
            Element choose = doc.createElementNS(XSL, "xsl:choose");
            Element when = doc.createElementNS(XSL, "xsl:when");
            when.setAttribute(
                    "test",
                    "descendant-or-self::*[urn:code/@code = ('399753006', '15355001', 'DEATHDOC', 'DEATH')]/" + MARKED);
            when.appendChild(place(doc));
            Element otherwise = doc.createElementNS(XSL, "xsl:otherwise");
            in.replaceChild(choose, e);
            choose.appendChild(when);
            choose.appendChild(otherwise);
            otherwise.appendChild(e);
            n = choose;
        }
    }

    /** The place of the words when the element at this path has no name to show; nothing when there is no element. */
    private static Element unnamed(Document doc, String path) {
        Element when = doc.createElementNS(XSL, "xsl:if");
        when.setAttribute("test", path + "/self::*[not(normalize-space(" + NAME + "))]");
        when.appendChild(place(doc));
        return when;
    }

    /**
     * After each result this cell writes, that result where it has no text: its value and unit, or the unprocessable
     * words when it says something else, such as a code (HTML policy rule 21). For two of one time the words too.
     */
    private static void addAttributeResults(Element site, StrictCatalogue.Record record) {
        List<Element> written = resultsAlone(site);
        if (written == null)
            throw new IllegalStateException("catalogue record " + record.id() + " names no cell of results alone");
        for (Element result : written) {
            Element first = instruction(site, "for-each", "select", result.getAttribute("select"));
            Element bare = instruction(site, "if", "test", "not(" + VISIBLE.formatted(".") + ")");
            first.appendChild(bare);
            Element choose = instruction(site, "choose", null, null);
            bare.appendChild(choose);
            Element number = instruction(site, "when", "test", VISIBLE.formatted("@value"));
            choose.appendChild(number);
            number.appendChild(instruction(site, "value-of", "select", "@value"));
            Element other = instruction(site, "otherwise", null, null);
            Element place = site.getOwnerDocument().createElementNS(null, "span");
            place.setAttributeNS(null, MARKER, "{$" + NONCE_PARAM + "}:" + StrictParts.PLACE);
            other.appendChild(place);
            choose.appendChild(other);
            // Its unit, which can stand in a value of its own, and whether it has another reference than its row.
            first.appendChild(instruction(site, "value-of", "select", UNITS + "beside-alone(.)"));
            site.insertBefore(first, result.getNextSibling());
        }
        addReference(site, record);
    }

    /** What a cell writes when it writes results of the oldest tables and nothing else, else null. */
    private static List<Element> resultsAlone(Element cell) {
        List<Element> written = new java.util.ArrayList<>();
        for (Node n = cell.getFirstChild(); n != null; n = n.getNextSibling()) {
            if (n instanceof Element e) {
                if (!XSL.equals(e.getNamespaceURI())
                        || !"value-of".equals(e.getLocalName())
                        || !OF_ONE_TIME.matcher(e.getAttribute("select")).matches()) return null;
                written.add(e);
            } else if (n instanceof org.w3c.dom.Text text && !text.getData().isBlank()) return null;
        }
        return written.isEmpty() ? null : written;
    }

    private static final Pattern OF_ONE_TIME = Pattern.compile("\\$param\\b.*\\$time/@value\\]/urn:value|"
            + "\\(\\$param\\b.*\\$time/@value\\]/urn:value\\)\\[.*\\]\\[1\\]");

    /**
     * Of two results of one time the oldest tables show the first, or both as one number: 3 and 500 read as 3500. The
     * words stand there (rule 22), and one that says nothing does not hide the other. This needs no record, so it holds
     * for every page with such a cell. Returns the results of each cell; {@link #guardOneTime} writes the test when the cells are
     * ready.
     */
    private static Map<Element, String> resultsOfOneTime(Element root) {
        Map<Element, String> tests = new java.util.LinkedHashMap<>();
        var cells = root.getElementsByTagNameNS("*", "td");
        for (int i = 0; i < cells.getLength(); i++) {
            Element cell = (Element) cells.item(i);
            List<Element> written = resultsAlone(cell);
            if (written == null) continue;
            String results = written.stream()
                    .map(e -> "(" + e.getAttribute("select") + ")")
                    .collect(java.util.stream.Collectors.joining(" | "));
            for (Element e : written)
                e.setAttribute("select", "(" + e.getAttribute("select") + ")[" + SOMETHING + "][1]");
            tests.put(cell, results);
        }
        return tests;
    }

    private static void guardOneTime(Map<Element, String> results) {
        results.forEach((cell, of) -> {
            giveWayWhen(
                    (Element) nextElement(cell.getFirstChild(), true),
                    "count((" + of + ")[" + SOMETHING + "]) > 1",
                    "values would run together or be mixed");
            // Results of this time, and none of them says anything.
            Element none = instruction(cell, "if", "test", NOTHING_KNOWN.formatted(of, of));
            none.appendChild(instruction(cell, "value-of", "select", UNITS + "none((" + of + ")[1])"));
            Element part = instruction(
                    cell,
                    "if",
                    "test",
                    UNITS + "empty-result(" + of + ") and not(" + UNITS + "not-recorded(" + of + "))");
            part.appendChild(place(cell.getOwnerDocument()));
            cell.appendChild(none);
            cell.appendChild(part);
        });
    }

    /** Whether there is a character that a reader sees. */
    private static final String VISIBLE = "matches(%s, '[^\\s\\p{Z}\\p{Cf}]')";

    /** Whether a result says something, as its text or in an attribute. A unit alone is no result. */
    private static final String SOMETHING = VISIBLE.formatted("string(.)")
            + " or (some $said in descendant-or-self::*/@*[local-name() = ('value', 'code', 'displayName')] satisfies "
            + VISIBLE.formatted("$said") + ")";

    /** The reference as the title of a result, unless it has the words for a part, which stand in its own cell. */
    private static final String TITLE = "{if (contains($spec, $" + NONCE_PARAM + ") or $spec/*) then '' else $spec}";

    /** The words for half a ratio, which this instruction leaves out of what it writes. */
    private static Element wordsForHalf(Element written, String shown) {
        written.setAttribute("select", "translate(" + shown + ", '\uE001', '')");
        Element half = instruction(written, "if", "test", "contains(" + shown + ", '\uE001')");
        half.appendChild(place(written.getOwnerDocument()));
        return half;
    }

    /** A copy of the reference of a row, since the words stand in an element. */
    private static void copyTheReference(Document doc) {
        for (Element written : instructions(doc.getDocumentElement(), "value-of"))
            if (written.getAttribute("select").equals("$spec"))
                written.getParentNode()
                        .replaceChild(instruction(written, "copy-of", "select", "$spec/node()"), written);
    }

    /** The reference of the row of this cell: the page prints its text alone, and not one that is written as bounds. */
    private static void addReference(Element cell, StrictCatalogue.Record record) {
        Element text = null;
        for (Node n = cell; n != null && text == null; n = n.getParentNode())
            for (Node m = n.getPreviousSibling(); m != null && text == null; m = m.getPreviousSibling())
                if (m instanceof Element e
                        && XSL.equals(e.getNamespaceURI())
                        && "variable".equals(e.getLocalName())
                        && "spec".equals(e.getAttribute("name"))) text = (Element) nextElement(e.getFirstChild(), true);
        if (text == null || !"urn:referenceRange/urn:observationRange/urn:text".equals(text.getAttribute("select")))
            throw new IllegalStateException("catalogue record " + record.id() + " names a row without a reference");
        copyTheReference(text.getOwnerDocument());
        String shown = UNITS + "bounds-shown(urn:referenceRange/urn:observationRange/urn:value)";
        Element bare = instruction(
                cell,
                "if",
                "test",
                "not(" + VISIBLE.formatted("string((" + text.getAttribute("select") + ")[1])") + ")");
        Element bounds = instruction(cell, "value-of", "select", shown);
        bare.appendChild(bounds);
        // Both, when the text does not say the same as the bounds: neither may be lost.
        String both = UNITS + "bounds-beside(urn:referenceRange/urn:observationRange)";
        Element beside = instruction(cell, "value-of", "select", both);
        text.getParentNode().insertBefore(beside, text.getNextSibling());
        Element half = wordsForHalf(beside, both);
        text.getParentNode().insertBefore(bare, beside);
        text.getParentNode().insertBefore(half, beside.getNextSibling());
        giveWayWhen(beside, "empty(" + both + ")", "a reference that its table cannot show");
        giveWayWhen(bounds, "empty(" + shown + ")", "a reference that its table cannot show");
        // The cell of a result repeats the reference as its title; the words there would take the result with them.
        if ("{$spec}".equals(cell.getAttribute("title"))) cell.setAttribute("title", TITLE);
    }

    /**
     * The reference of a row in the table for the first versions of an answer. The page takes it from one result, writes a
     * text alone, and shows beside it the results of every day. Here it is that of each of them, as a text or as bounds
     * (rules 21 and 22), or the words. The page repeats the row of an analysis and parameter for each entry that has one,
     * and the reference is the same in all of them, so that none reads as another result.
     */
    private static void oneReference(Element spec) {
        boolean parameter = declares((Element) spec.getParentNode(), "ThisParameter");
        String shown = UNITS + "row-reference(" + OWN_RESULTS + (parameter ? SAME_SPECIMEN : "") + ")";
        while (spec.hasChildNodes()) spec.removeChild(spec.getFirstChild());
        copyTheReference(spec.getOwnerDocument());
        Element reference = instruction(spec, "value-of", "select", shown);
        spec.appendChild(reference);
        spec.appendChild(wordsForHalf(reference, shown));
        giveWayWhen(reference, "empty(" + shown + ")", "a reference that is not that of each result of its row");
        for (Element cell : cellsAfter(spec))
            if ("{$spec}".equals(cell.getAttribute("title"))) cell.setAttribute("title", TITLE);
    }

    /**
     * The purpose of a referral. In a footnote the page draws some parts of it and leaves others out without a word, and
     * elsewhere it copies deleted text like any other. So what it draws goes to {@code forge-purpose} in {@code
     * strict/controls-remarks.xsl}, which has the whole and gives the words for a deleted part (rule 33).
     */
    private static void wholePurpose(Element root) {
        List<Element> all = new java.util.ArrayList<>(instructions(root, "for-each"));
        all.addAll(instructions(root, "copy-of"));
        for (Element drawn : all) {
            boolean copied = drawn.getLocalName().equals("copy-of") && ofPurpose(drawn);
            if (!copied && !drawn.getAttribute("select").equals("urn:footnote/urn:*")) continue;
            Element call = instruction(drawn, "call-template", "name", "forge-purpose");
            if (copied) {
                Element whole = instruction(drawn, "with-param", "name", "copied");
                whole.setAttribute("select", "true()");
                call.appendChild(whole);
            }
            Element given = instruction(drawn, "with-param", "name", "drawn");
            drawn.getParentNode().replaceChild(call, drawn);
            given.appendChild(drawn);
            call.appendChild(given);
        }
    }

    /** Whether a copy is that of a purpose, or of all in it, in the loop over it. */
    private static boolean ofPurpose(Element copy) {
        if (!List.of(".", "./node()").contains(copy.getAttribute("select"))) return false;
        for (Node n = copy.getParentNode(); n instanceof Element e; n = n.getParentNode())
            if (e.getLocalName().equals("for-each"))
                return e.getAttribute("select").endsWith("[@ID='REFCAUSE']");
        return false;
    }

    private static List<Element> cellsAfter(Element variable) {
        List<Element> cells = new java.util.ArrayList<>();
        for (Node n = nextElement(variable); n != null; n = nextElement(n)) {
            var found = ((Element) n).getElementsByTagNameNS("*", "td");
            for (int i = 0; i < found.getLength(); i++) cells.add((Element) found.item(i));
        }
        return cells;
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
