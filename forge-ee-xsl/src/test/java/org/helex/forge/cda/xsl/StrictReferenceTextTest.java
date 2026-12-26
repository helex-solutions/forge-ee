package org.helex.forge.cda.xsl;

import static org.helex.forge.cda.xsl.StrictUncomparedTest.end;
import static org.helex.forge.cda.xsl.StrictUncomparedTest.number;
import static org.helex.forge.cda.xsl.StrictUncomparedTest.value;
import static org.junit.jupiter.api.Assertions.assertEquals;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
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
                    "104" + mark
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
}
