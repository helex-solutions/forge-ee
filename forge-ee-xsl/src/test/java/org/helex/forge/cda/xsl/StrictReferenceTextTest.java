package org.helex.forge.cda.xsl;

import static org.helex.forge.cda.xsl.StrictUncomparedTest.end;
import static org.helex.forge.cda.xsl.StrictUncomparedTest.number;
import static org.helex.forge.cda.xsl.StrictUncomparedTest.value;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;
import java.util.TreeSet;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.junit.jupiter.api.Test;

/**
 * The words of a reference beside its bounds, in the laboratory tables of 4.0 to 7.0 (provisional, 2026-12-26). The page
 * writes them in some cells alone. They can say for whom the bounds hold, so none may be lost or stand beside the result
 * of another reference.
 */
class StrictReferenceTextTest {

    private static final String NOT = " [võrdlemata]";
    private static final String RANGE = value(end("low", 3, "true") + end("high", 9, "true"));

    /** One parameter of an analysis: its name, its result and its ranges. */
    private record Parameter(String name, String result, String ranges) {}

    private static String text(String words) {
        return "<text>" + words + "</text>";
    }

    private static String range(String of) {
        return "<referenceRange typeCode=\"REFV\"><observationRange>" + of + "</observationRange></referenceRange>";
    }

    private static Map<String, Document> tables() throws Exception {
        var tables = new TreeMap<>(StrictAttributeResultsTest.laboratories());
        tables.putAll(StrictUncomparedTest.certificates("6.1", "7.0"));
        tables.keySet().removeIf(e -> !e.matches("[4-7].*") || e.endsWith("/main.xsl"));
        return tables;
    }

    /** The page with one analysis for each list, a day apart. */
    private static org.jsoup.nodes.Document page(Document from, String entry, List<List<Parameter>> analyses)
            throws Exception {
        Document document = from.clone();
        document.selectFirst("ClinicalDocument").attr("xmlns:ext", "urn:hl7-EE-DL-Ext:v1");
        var sections = document.select("section:has(> code[code~=^[MB]?ANA$])");
        sections.forEach(s -> s.select("> entry").remove());
        int day = 0;
        for (List<Parameter> parameters : analyses) {
            String time = "<effectiveTime value=\"2020040" + ++day + "0800\"/>";
            var parts = new StringBuilder();
            for (Parameter p : parameters)
                parts.append("<entryRelationship typeCode=\"COMP\"><observation classCode=\"OBS\" moodCode=\"EVN\">"
                        + "<code code=\"" + p.name() + "\" displayName=\"" + p.name() + "\"/>"
                        + "<entryRelationship typeCode=\"COMP\"><observation classCode=\"OBS\" moodCode=\"EVN\">"
                        + "<code code=\"ANA\"/>" + time + p.result() + "</observation></entryRelationship>" + p.ranges()
                        + "</observation></entryRelationship>");
            sections.get(0)
                    .append("<entry typeCode=\"COMP\"><procedure classCode=\"PROC\" moodCode=\"EVN\">"
                            + "<code code=\"Qx\" displayName=\"Qpanel\"/>" + time
                            + "<ext:specimen><ext:productOf><ext:process>" + time.replace("<eff", "<ext:eff")
                            + "</ext:process></ext:productOf></ext:specimen>" + parts + "</procedure></entry>");
        }
        return Jsoup.parse(CdaStylesheets.renderStrict(
                        StrictVisitsAndAnswersTest.versioned(document, entry, 5), StrictEvidence.OPTIONS)
                .html());
    }

    /** The cells of the row with this text, or nothing. */
    private static List<String> row(Document page, String with) {
        Element row = page.select("tr").stream()
                .filter(r -> r.select("tr").size() == 1
                        && (r.text().contains("- Q") || r.text().contains("Qpanel"))
                        && r.select("> td").eachText().stream().anyMatch(c -> c.matches("(.* )?" + with + "( .*)?")))
                .findFirst()
                .orElse(null);
        return row == null ? List.of() : row.select("> td").eachText();
    }

    @Test
    void everyParameterShowsTheWordsOfItsReference() throws Exception {
        var wrong = new ArrayList<String>();
        var versions = new TreeSet<String>();
        for (var one : tables().entrySet()) {
            String entry = one.getKey();
            versions.add(entry.substring(0, 3));
            boolean compares = entry.matches("[45].*");
            var page = page(
                    one.getValue(),
                    entry,
                    List.of(List.of(
                            new Parameter("Qfirst", number("101"), range(text("meestel") + RANGE)),
                            new Parameter("Qsecond", number("5"), range(text("naistel") + RANGE)),
                            new Parameter("Qwords", number("103"), range(text("vanusest"))),
                            new Parameter("Qpart", number("104"), range(RANGE) + range(text("rasedatel"))),
                            new Parameter("Qdigit", number("105"), range(text("4 - 8 lastel") + RANGE)),
                            new Parameter("Qplain", number("6"), range(RANGE)),
                            new Parameter("Qblank", number("107"), range(text(" "))))));
            var firstOnly = page(
                    one.getValue(),
                    entry,
                    List.of(List.of(new Parameter("Qalone", number("108"), range(text("vanusest"))))));
            String mark = compares ? " (!)" : "", not = compares ? NOT : "";
            for (String[] want : new String[][] {
                {"Qfirst", "(meestel 3 - 9|3 - 9 meestel)", "101" + mark},
                {"Qsecond", "(naistel 3 - 9|3 - 9 naistel)", "5"},
                {"Qwords", "vanusest", "103" + not},
                {
                    "Qpart",
                    "(rasedatel 3 - 9|3 - 9 ; rasedatel)" + (entry.endsWith("tsk.xsl") ? "|3 - 9 rasedatel" : "") + "",
                    "104" + not
                },
                {"Qdigit", "(4 - 8 lastel 3 - 9|3 - 9 ; 4 - 8 lastel)", "105" + mark},
                {"Qplain", "3 - 9", "6"},
                {"Qblank", null, "107"},
                {"Qalone", "vanusest", "108" + not}
            }) {
                List<String> cells = row(want[0].equals("Qalone") ? firstOnly : page, want[0]);
                boolean shown = want[1] == null
                        ? cells.stream().noneMatch(c -> c.matches(".*(3 - 9|vanusest).*"))
                        : cells.stream().filter(c -> c.matches(want[1])).count() == 1;
                if (!shown || !cells.contains(want[2])) wrong.add(entry + " " + want[0] + ": " + cells);
            }
        }
        assertEquals("", String.join("\n", wrong));
        assertEquals("[4.0, 5.0, 5.1, 5.2, 6.0, 6.1, 7.0]", versions.toString());
    }

    /** Four days with the same bounds: the words tell them apart, and white space does not. */
    @Test
    void noResultStandsBesideTheWordsOfAnother() throws Exception {
        var wrong = new ArrayList<String>();
        for (var one : tables().entrySet()) {
            String entry = one.getKey();
            for (String bounds : List.of(RANGE, "")) {
                var page = page(
                        one.getValue(),
                        entry,
                        List.of(
                                List.of(new Parameter("Qpar", number("5"), range(text("meestel") + bounds))),
                                List.of(new Parameter("Qpar", number("6"), range(text("naistel") + bounds))),
                                List.of(new Parameter("Qpar", number("7"), range(text("  meestel\n") + bounds))),
                                List.of(new Parameter("Qpar", number("8"), bounds.isEmpty() ? "" : range(bounds)))));
                String[][] want = {{"5", "meestel"}, {"6", "naistel"}, {"7", "meestel"}, {"8", null}};
                for (String[] w : want) {
                    String cells = row(page, w[0] + "( \\[võrdlemata\\])?").toString();
                    if (cells.equals("[]")
                            || cells.contains("meestel") != "meestel".equals(w[1])
                            || cells.contains("naistel") != "naistel".equals(w[1])
                            || cells.contains("(!)")) wrong.add(entry + " " + w[0] + ": " + cells);
                }
                // One row in a table with a column for each day.
                if (entry.matches(".*/(epikriis|ambulatoorne|saatekiri).xsl")
                        && !row(page, "5( \\[võrdlemata\\])?").equals(row(page, "7( \\[võrdlemata\\])?")))
                    wrong.add(entry + ": white space splits a row");
            }
        }
        assertEquals("", String.join("\n", wrong));
    }

    /** Words alone are not compared: no mark, and no silence either where a table marks, but for the same words. */
    @Test
    void nothingIsComparedWithWordsAlone() throws Exception {
        var wrong = new ArrayList<String>();
        for (var one : tables().entrySet()) {
            String not = one.getKey().matches("[45].*") ? NOT : "";
            for (String[] result : new String[][] {
                {number("5"), "5" + not},
                {"<value xsi:type=\"ST\">Negatiivne</value>", "Negatiivne"},
                {"<value xsi:type=\"ST\">positiivne</value>", "positiivne" + not},
                {"<value xsi:type=\"CD\" code=\"N\" displayName=\"negatiivne\"/>", "negatiivne"},
                {number(""), "[ei ole märgitud]"}
            }) {
                var cells = row(
                        page(
                                one.getValue(),
                                one.getKey(),
                                List.of(List.of(new Parameter("Qpar", result[0], range(text("negatiivne")))))),
                        "Qpar");
                if (!cells.contains(result[1]) || !cells.contains("negatiivne"))
                    wrong.add(one.getKey() + " " + result[1] + ": " + cells);
            }
        }
        assertEquals("", String.join("\n", wrong));
    }

    /** Two ranges with bounds: the table wrote the first and nothing of the second, whose words would stand beside it. */
    @Test
    void severalRangesGiveWay() throws Exception {
        String other = value(end("low", 7, "true"));
        var wrong = new ArrayList<String>();
        for (var one : tables().entrySet())
            for (String ranges : List.of(
                    range(RANGE) + range(other),
                    range(text("meestel") + RANGE) + range(text("naistel") + other),
                    range(RANGE) + range(RANGE))) {
                var cells = row(
                        page(
                                one.getValue(),
                                one.getKey(),
                                List.of(List.of(new Parameter("Qpar", number("5"), ranges)))),
                        "Qpar");
                boolean both = cells.stream().anyMatch(c -> c.contains("3 - 9") && c.contains(">=7"));
                boolean same = ranges.equals(range(RANGE) + range(RANGE));
                if (cells.isEmpty()
                        || !same && !both && cells.stream().noneMatch(c -> c.contains("[ei saa töödelda]"))
                        || !same && !both && cells.toString().contains("3 - 9"))
                    wrong.add(one.getKey() + " " + ranges.length() + ": " + cells);
            }
        assertEquals("", String.join("\n", wrong));
    }

    /** The same bounds for men and for women: nobody can tell whether one of them is a slip, so there is no mark. */
    @Test
    void theSameBoundsWithTwoTextsAreNotCompared() throws Exception {
        var wrong = new ArrayList<String>();
        for (var one : tables().entrySet()) {
            var cells = pair(
                    one.getValue(),
                    one.getKey(),
                    "150",
                    range(text("meestel") + RANGE) + range(text("naistel") + RANGE));
            String all = cells.toString();
            if (all.contains("(!)") || one.getKey().matches("[45].*") && !all.contains(NOT.strip()))
                wrong.add(one.getKey() + ": " + cells);
        }
        assertEquals("", String.join("\n", wrong));
    }

    /** A range that has only a unit can have the one that the other lacks: the page does not show the bounds alone. */
    @Test
    void aUnitInARangeOfItsOwnIsNotLost() throws Exception {
        var tables = new TreeMap<>(StrictAttributeResultsTest.laboratories());
        tables.keySet().removeIf(e -> !e.matches("[4-7].*") || e.endsWith("/main.xsl"));
        tables.putAll(StrictUncomparedTest.generalPages());
        var wrong = new ArrayList<String>();
        for (var one : tables.entrySet())
            for (boolean first : new boolean[] {true, false}) {
                String unit = range("<value xsi:type=\"PQ\" unit=\"g/L\"/>"), bounds = range(RANGE);
                var cells = pair(one.getValue(), one.getKey(), "150", first ? unit + bounds : bounds + unit);
                if (cells == null) continue;
                String all = cells.toString();
                if (!all.contains("3 - 9 g/L") && !all.contains("[ei saa töödelda]") || all.contains("(!)"))
                    wrong.add(one.getKey() + " " + first + ": " + cells);
            }
        assertEquals("", String.join("\n", wrong));
    }

    private static final java.util.regex.Pattern BOUNDS_AND_UNITS =
            java.util.regex.Pattern.compile("\\b3((?: (?:g/L|mmol/L|mg/dL))?) - 9((?: (?:g/L|mmol/L|mg/dL))*)");

    /**
     * Every unit of the document stands on the page, or the words do: that of the result, that of a range, and that of another
     * parameter in the same table, whatever ranges stand beside each other.
     */
    @Test
    void noUnitIsLostBesideTwoRanges() throws Exception {
        var ranges = new TreeMap<String, String>();
        ranges.put("g/L on the value", RANGE.replace("<value>", "<value unit=\"g/L\">"));
        ranges.put("g/L on the bounds", RANGE.replace("/>", " unit=\"g/L\"/>"));
        ranges.put("mmol/L on the value", RANGE.replace("<value>", "<value unit=\"mmol/L\">"));
        ranges.put(
                "two units on the bounds",
                RANGE.replaceFirst("/>", " unit=\"g/L\"/>").replace("\"true\"/>", "\"true\" unit=\"mg/dL\"/>"));
        ranges.put("no unit", RANGE);
        ranges.put("g/L alone", "<value xsi:type=\"PQ\" unit=\"g/L\"/>");
        ranges.put("mmol/L alone", "<value xsi:type=\"PQ\" unit=\"mmol/L\"/>");
        ranges.put("text", text("rasedatel"));
        ranges.put("nothing", "");
        String result = "<value xsi:type=\"PQ\" value=\"200\" unit=\"g/L\"/>";
        var tables = new TreeMap<>(StrictAttributeResultsTest.laboratories());
        tables.keySet().removeIf(e -> e.endsWith("/main.xsl"));
        tables.putAll(StrictUncomparedTest.certificates("6.1", "7.0", "8.0", "9.0"));
        tables.putAll(StrictUncomparedTest.generalPages());
        // Every pair, and the same bounds twice with a unit alone before, between and after them.
        var together = new ArrayList<List<String>>();
        for (String a : ranges.keySet()) for (String b : ranges.keySet()) together.add(List.of(a, b));
        for (String bounds : List.of("g/L on the bounds", "g/L on the value", "no unit")) {
            together.add(List.of("mmol/L alone", bounds, bounds));
            together.add(List.of(bounds, "mmol/L alone", bounds));
            together.add(List.of(bounds, bounds, "mmol/L alone"));
        }
        var wrong = new ArrayList<String>();
        var seen = new TreeSet<String>();
        for (var one : tables.entrySet())
            for (int form : new int[] {0, 1, 5})
                for (List<String> kinds : together) {
                    // These two refuse bounds in two units, also those of one range alone.
                    boolean tsk = one.getKey().matches("(6.1|7.0)/tsk.xsl");
                    if (tsk && kinds.contains("two units on the bounds")) continue;
                    String inner = kinds.stream()
                            .map(ranges::get)
                            .collect(java.util.stream.Collectors.joining("</observationRange></referenceRange>"
                                    + "<referenceRange typeCode=\"REFV\"><observationRange>"));
                    var page = StrictUncomparedTest.page(
                            one.getValue().clone(),
                            one.getKey(),
                            StrictUncomparedTest.parameter(
                                            form, "Qpar", new StrictUncomparedTest.Pair(result, inner, ""))
                                    + StrictUncomparedTest.parameter(
                                            form,
                                            "Qother",
                                            new StrictUncomparedTest.Pair(
                                                    result.replace("200", "70").replace("g/L", "mg/dL"), "", "")),
                            Math.max(form, 1));
                    Element row = page.select("tr:contains(Qpar)").last(),
                            other = page.select("tr:contains(Qother)").last();
                    if (row == null || other == null) continue;
                    String all = row.select("> td").eachText().toString(),
                            where = one.getKey() + " " + form + " " + String.join(" | ", kinds) + ": " + all;
                    boolean said = all.contains("[ei saa töödelda]");
                    if (!other.text().contains("70")) {
                        // The table does not read this form of an old document. A line after it says so, or the
                        // list has it.
                        String body = page.body().text();
                        if (!body.contains("Qpar: [ei saa töödelda]") && !body.matches(".*\\b200 g/L.*")
                                || !body.contains("Qother: [ei saa töödelda]") && !body.matches(".*\\b70 mg/dL.*"))
                            wrong.add("lost " + where);
                        continue;
                    }
                    seen.add(one.getKey() + " " + form);
                    // A result that gives way too has no number that could be read without its unit.
                    if (all.contains("200") && !all.contains("g/L")) wrong.add("result " + where);
                    // The same bounds in two units, or in one that the other does not have, are not one range.
                    var units = new TreeSet<String>();
                    for (String kind : kinds)
                        if (ranges.get(kind).contains("<low"))
                            units.add(kind.startsWith("two") ? "g/L mg/dL" : kind.replaceAll(" .*", ""));
                    if (units.size() > 1 && !said && !tsk) wrong.add("one of two " + where);
                    // No bounds stand with the unit of another range, with one twice, or after a unit.
                    for (var m = BOUNDS_AND_UNITS.matcher(all); m.find(); ) {
                        var beside =
                                List.of((m.group(1) + " " + m.group(2)).trim().split(" +"));
                        boolean known = String.join(" ", units)
                                .contains(String.join(" ", new java.util.LinkedHashSet<>(beside)));
                        if (!beside.equals(List.of("")) && !known
                                || m.group(2).trim().split(" +").length > 1) wrong.add("unit of another " + where);
                    }
                    if (all.matches(".*(g/L|mmol/L|mg/dL)\\d.*")) wrong.add("runs together " + where);
                    if (all.matches(".*\\b200 (mmol/L|mg/dL).*")) wrong.add("result with another unit " + where);
                    // These two pages leave out the unit of a reference, and compare nothing.
                    if (tsk) said = true;
                    if (kinds.toString().contains("mmol/L") && !said && !all.contains("mmol/L"))
                        wrong.add("range " + where);
                    if (!other.text().contains("mg/dL")) wrong.add("other " + where + " " + other.text());
                }
        assertEquals("", String.join("\n", wrong));
        for (String entry :
                List.of("4.0/epikriis.xsl 1", "9.0/paevaravi.xsl 0", "8.0/vastusSaatekirjale.xsl 0", "5.0/main.xsl 5"))
            assertTrue(seen.contains(entry), entry + " " + seen);
    }

    /** The general page keeps every unit, also in another analysis, when a parameter has the same bounds twice. */
    @Test
    void theSameBoundsTwiceTakeNoUnitFromAnotherAnalysis() throws Exception {
        String result = "<value xsi:type=\"PQ\" value=\"200\" unit=\"g/L\"/>",
                other = "<value xsi:type=\"PQ\" value=\"70\" unit=\"mg/dL\"/>";
        var wrong = new ArrayList<String>();
        for (var one : StrictUncomparedTest.generalPages().entrySet())
            for (String twice : List.of(
                    range(RANGE) + range(RANGE), range(text("meestel") + RANGE) + range(text("naistel") + RANGE))) {
                var page = page(
                        one.getValue(),
                        one.getKey(),
                        List.of(
                                List.of(new Parameter("Qpar", result, twice)),
                                List.of(new Parameter("Qother", other, ""))));
                for (String[] want : new String[][] {{"Qpar", "200 g/L"}, {"Qother", "70 mg/dL"}}) {
                    var row = page.select("tr:contains(" + want[0] + ")").last();
                    if (row == null || !row.select("> td").eachText().contains(want[1]))
                        wrong.add(one.getKey() + " " + twice.contains("meestel") + ": " + row);
                }
            }
        assertEquals("", String.join("\n", wrong));
    }

    /** Two lines or two items are two words, also where the page writes them on one line. */
    @Test
    void theLinesOfATextDoNotRunTogether() throws Exception {
        var wrong = new ArrayList<String>();
        for (var one : tables().entrySet()) {
            if (!one.getKey().matches(".*/(epikriis|ambulatoorne|saatekiri).xsl")) continue;
            for (String words : List.of("mehed<br/>naised", "<list><item>mehed</item><item>naised</item></list>")) {
                var cells = pair(one.getValue(), one.getKey(), "5", range(text(words) + RANGE));
                if (!cells.contains("3 - 9 mehed naised")) wrong.add(one.getKey() + " " + words + ": " + cells);
            }
        }
        assertEquals("", String.join("\n", wrong));
    }

    /** Kinds of a reference; each with what identifies it in a cell. */
    private static final Map<String, String> KINDS = Map.of(
            "3 - 9",
            RANGE,
            "<=9",
            value(end("high", 9, "true")),
            ">=100",
            value(end("low", 100, "true")),
            "100 - 200",
            value(end("low", 100, "true") + end("high", 200, "true")),
            "negatiivne",
            "<value xsi:type=\"ST\">negatiivne</value>",
            "alla 7",
            text("alla 7"),
            "half",
            StrictHalfRatioTest.HALF,
            "nothing",
            "<value xsi:type=\"IVL_PQ\"><low nullFlavor=\"UNK\"/><high nullFlavor=\"UNK\"/></value>");

    /**
     * Two ranges of one parameter, in both orders and in every table. Two that differ never become one limit, and nothing is compared
     * with either. One that says nothing does not hide the other, half a ratio leaves the words beside it, and two that are equal
     * are one, or give way.
     */
    @Test
    void twoRangesOfAnyKindAreNeverOneLimitThatNobodyWrote() throws Exception {
        String part = "[ei saa töödelda]";
        var tables = new TreeMap<>(StrictAttributeResultsTest.laboratories());
        tables.keySet().removeIf(e -> e.endsWith("/main.xsl"));
        tables.putAll(StrictUncomparedTest.certificates("6.1", "7.0", "8.0", "9.0"));
        tables.putAll(StrictUncomparedTest.generalPages());
        var wrong = new ArrayList<String>();
        var seen = new TreeSet<String>();
        for (var one : tables.entrySet()) {
            String entry = one.getKey();
            boolean compares = !entry.matches("[67].*|.*/main.xsl"), marksNothing = entry.matches("[67].*/tsk.xsl");
            for (String result : List.of("5", "150"))
                for (String a : KINDS.keySet())
                    for (String b : KINDS.keySet()) {
                        var cells = pair(one.getValue(), entry, result, range(KINDS.get(a)) + range(KINDS.get(b)));
                        if (cells == null) continue;
                        seen.add(entry);
                        String all = cells.toString(),
                                where = entry + " " + result + " " + a + " | " + b + ": " + cells;
                        boolean said = cells.stream().anyMatch(c -> c.contains(part));
                        var known = new TreeSet<>(List.of(a, b));
                        known.removeAll(List.of("half", "nothing"));
                        // One made of both, or a bound with the unit of the other.
                        if (all.matches(".*(100 - 9|3 - 200|3 - 100|100 - 3)\\b.*")) wrong.add("made of two " + where);
                        if (known.size() == 2) {
                            boolean both = known.stream().allMatch(all::contains);
                            if (all.contains("(!)") || !said && !both) wrong.add("two " + where);
                            if (compares && !said && !all.contains(NOT.strip())) wrong.add("compared " + where);
                            if (compares
                                    && said
                                    && !all.contains(NOT.strip())
                                    && all.indexOf(part) == all.lastIndexOf(part)) wrong.add("silent " + where);
                        } else if (known.size() == 1 && a.equals(b)) {
                            var alone = pair(one.getValue(), entry, result, range(KINDS.get(a)));
                            if (!cells.equals(alone) && !said && !(marksNothing || all.contains(a)))
                                wrong.add("equal " + where);
                            if (said && all.contains("(!)")) wrong.add("equal, marked " + where);
                        } else if (known.size() == 1) {
                            String only = known.first();
                            if (Set.of(a, b).contains("half")) {
                                if (!all.contains(only) || !said) wrong.add("half " + where);
                            } else if (!cells.equals(pair(one.getValue(), entry, result, range(KINDS.get(only))))
                                    && !said) wrong.add("nothing " + where);
                        }
                    }
        }
        assertEquals("", String.join("\n", wrong));
        for (String version : List.of("4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "9.0"))
            assertTrue(seen.stream().anyMatch(e -> e.startsWith(version)), version + " " + seen);
    }

    private static List<String> pair(Document from, String entry, String result, String ranges) throws Exception {
        String inner = ranges.substring(
                "<referenceRange typeCode=\"REFV\"><observationRange>".length(),
                ranges.length() - "</observationRange></referenceRange>".length());
        Element row =
                StrictUncomparedTest.row(from.clone(), entry, new StrictUncomparedTest.Pair(number(result), inner, ""));
        return row == null ? null : row.select("> td").eachText();
    }
}
