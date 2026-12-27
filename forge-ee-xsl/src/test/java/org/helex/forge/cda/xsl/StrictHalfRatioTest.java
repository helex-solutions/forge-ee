package org.helex.forge.cda.xsl;

import static org.helex.forge.cda.xsl.StrictUncomparedTest.end;
import static org.helex.forge.cda.xsl.StrictUncomparedTest.number;
import static org.helex.forge.cda.xsl.StrictUncomparedTest.ratio;
import static org.helex.forge.cda.xsl.StrictUncomparedTest.value;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import java.util.TreeSet;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.junit.jupiter.api.Test;

/**
 * A result without anything in it, and half a ratio as a result or a reference, in every laboratory table of 4.0 to 9.0
 * and in the general page with its list (provisional, 2026-12-26). No page may lose one or write a part of it that reads as
 * another value.
 */
class StrictHalfRatioTest {

    private static final String UNREADABLE = "[ei saa töödelda]", NONE = "[ei ole märgitud]";
    private static final String NOT = " [võrdlemata]", MARK = " (!)";

    private static final String RANGE = value(end("low", 3, "true") + end("high", 9, "true"));
    private static final String TITRE = value(part("numerator", "value=\"1\"") + part("denominator", "value=\"40\""));
    private static final String MOST = ratio(end("high", 1, "true"), end("high", 40, "true"));
    static final String HALF = ratio(end("high", 17, "true"), "<high nullFlavor=\"UNK\"/>");

    /** References that say something, and none. */
    private static final List<String> REFERENCES =
            List.of("", RANGE, value(end("high", 9, "true")), TITRE, MOST, "<value xsi:type=\"ST\">negatiivne</value>");

    /** Between two ranges of their own. */
    private static final String APART =
            "</observationRange></referenceRange><referenceRange typeCode=\"REFV\"><observationRange>";

    private static String part(String name, String attribute) {
        return "<" + name + " " + attribute + "/>";
    }

    /** What the list below the general page says of each half ratio. */
    private static Map<String, String> halves() {
        String one = part("numerator", "value=\"1\""), forty = part("denominator", "value=\"40\"");
        String most = "<numerator>" + end("high", 1, "true") + "</numerator>";
        var halves = new LinkedHashMap<String, String>();
        halves.put(one + "<denominator>" + end("high", 40, "true") + "</denominator>", "1 / <=40");
        halves.put(one + "<denominator>" + end("low", 40, "false") + "</denominator>", "1 / >40");
        halves.put(most + "<denominator>" + end("low", 40, "true") + "</denominator>", "<=1 / >=40");
        halves.put(most + forty, "<=1 / 40");
        halves.put(one + part("denominator", "nullFlavor=\"UNK\""), "1 / " + NONE);
        halves.put(one + part("denominator", "value=\"\""), "1 / " + NONE);
        halves.put(one, "1 / " + NONE);
        halves.put(part("numerator", "nullFlavor=\"UNK\"") + forty, NONE + " / 40");
        halves.put(most + "<denominator><high nullFlavor=\"UNK\"/></denominator>", "<=1 / " + NONE);
        halves.put(most + "<denominator><high value=\"\"/></denominator>", "<=1 / " + NONE);
        return halves;
    }

    private static List<String> empties() {
        var empties = new ArrayList<String>();
        for (String type : List.of("PQ", "INT", "REAL")) {
            empties.add("<value xsi:type=\"" + type + "\" value=\"\"/>");
            empties.add("<value xsi:type=\"" + type + "\" nullFlavor=\"UNK\"/>");
        }
        for (String text : List.of("", " ")) empties.add("<value xsi:type=\"ST\">" + text + "</value>");
        empties.add("<value xsi:type=\"CD\" code=\"\" displayName=\"\"/>");
        empties.add("<value/>");
        for (String none : List.of("value=\"\"", "nullFlavor=\"UNK\"")) {
            empties.add(value(part("low", none) + part("high", none)));
            empties.add(value(part("numerator", none) + part("denominator", none)));
            empties.add(ratio(part("high", none), part("high", none)));
        }
        return empties;
    }

    private static Map<String, Document> tables() throws Exception {
        var tables = new TreeMap<>(StrictAttributeResultsTest.laboratories());
        tables.keySet().removeIf(entry -> entry.endsWith("/main.xsl"));
        tables.putAll(StrictUncomparedTest.certificates("6.1", "7.0", "8.0", "8.1", "8.2", "9.0"));
        tables.putAll(StrictUncomparedTest.generalPages());
        return tables;
    }

    private static List<String> cells(String entry, Document document, String result, String reference)
            throws Exception {
        Element row =
                StrictUncomparedTest.row(document.clone(), entry, new StrictUncomparedTest.Pair(result, reference, ""));
        return row == null ? null : row.select("> td").eachText();
    }

    /** Each result beside each reference has these words alone in its cell, in every table. */
    private static void assertWords(Iterable<String> results, String words) throws Exception {
        var wrong = new ArrayList<String>();
        var lost = new ArrayList<String>();
        var seen = new TreeSet<String>();
        for (var table : tables().entrySet())
            for (String result : results)
                for (String reference : REFERENCES) {
                    List<String> cells = cells(table.getKey(), table.getValue(), result, reference);
                    if (cells == null) {
                        lost.add(table.getKey() + " " + result + " beside " + reference + ": no row");
                        continue;
                    }
                    seen.add(table.getKey());
                    if (!cells.contains(words)
                            || cells.stream().anyMatch(c -> c.contains(NOT.strip()) || c.contains(MARK.strip())))
                        wrong.add(table.getKey() + " " + result + " beside " + reference + ": " + cells);
                }
        // An entry without a laboratory table has no row at all; in the others each result keeps its own.
        lost.removeIf(line -> !seen.contains(line.substring(0, line.indexOf(' '))));
        wrong.addAll(lost);
        assertEquals("", String.join("\n", wrong));
        assertEveryTable(seen);
    }

    private static void assertEveryTable(TreeSet<String> seen) {
        for (String version : List.of("5.0", "5.1", "5.2", "6.0", "7.0", "8.0", "9.0"))
            assertTrue(seen.contains(version + "/main.xsl"), version + " " + seen);
        for (String version : List.of("6.1", "7.0", "8.0", "8.1", "8.2", "9.0"))
            assertTrue(seen.contains(version + "/tsk.xsl"), version + " " + seen);
        for (String version : List.of("4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.1", "8.2", "9.0"))
            assertTrue(
                    seen.stream().anyMatch(e -> e.startsWith(version) && !e.matches(".*/(main|tsk).xsl")),
                    version + " " + seen);
    }

    @Test
    void halfARatioAsAResultHasTheWords() throws Exception {
        assertWords(halves().keySet().stream().map(StrictUncomparedTest::value).toList(), UNREADABLE);
    }

    @Test
    void anEmptyResultSaysThatItIsNotRecorded() throws Exception {
        assertWords(empties(), NONE);
    }

    /** "A trace" or "withheld" is no result that was not recorded, and neither is one with a text beside it. */
    @Test
    void aReasonThatSaysMoreIsNotCalledNotRecorded() throws Exception {
        var none = new ArrayList<String>();
        for (String reason : List.of("NI", "NASK", "ASKU", "NAV", "NA"))
            none.add("<value xsi:type=\"PQ\" nullFlavor=\"" + reason + "\"/>");
        assertWords(none, NONE);
        var more = new ArrayList<String>();
        for (String reason : List.of("TRC", "QS", "MSK", "OTH", "NINF", "PINF", "DER", "UNC", "INV", "NP"))
            more.add("<value xsi:type=\"PQ\" nullFlavor=\"" + reason + "\"/>");
        more.add(value(part("low", "nullFlavor=\"NINF\"") + part("high", "nullFlavor=\"UNK\"")));
        more.add("<text>jälg</text><value xsi:type=\"PQ\" nullFlavor=\"UNK\"/>");
        assertWords(more, UNREADABLE);
    }

    /** The same when a text or such a reason stands on another level of the parameter. */
    @Test
    void aReasonOnAnotherLevelIsNotCalledNotRecorded() throws Exception {
        String trace = "<value xsi:type=\"PQ\" nullFlavor=\"TRC\"/>", text = "<text>jälg</text>" + NOTHING;
        var wrong = new ArrayList<String>();
        var rows = new Rows();
        for (var table : tables().entrySet())
            for (int version : new int[] {5, 1})
                for (String more : List.of(trace, text))
                    for (String[] at : new String[][] {{more, NOTHING, ""}, {"", NOTHING, more}, {NOTHING, more, ""}}) {
                        List<String> cells =
                                levels(table.getValue().clone(), table.getKey(), version, at[0], at[1], at[2]);
                        if (rows.has(table.getKey(), version, cells) && cells.contains(NONE))
                            wrong.add(table.getKey() + " " + version + " " + List.of(at) + ": " + cells);
                    }
        assertEquals("", String.join("\n", wrong));
        rows.assertAll();
    }

    /** The list after the general page says the same as its table; a question of its own below is no other level. */
    @Test
    void theListDoesNotCallAResultNotRecordedBesideWhatItShows() throws Exception {
        String time = "<effectiveTime value=\"202004010800\"/>", text = "<text>jälg</text>";
        var pages = new java.util.LinkedHashMap<String, Boolean>();
        pages.put(onLevels(5, "", NOTHING, ""), true);
        pages.put(
                analysis("Qpanel", observation("Qp", "Qpar", time + NOTHING + observation("Qs", "Qsub", number("5")))),
                true);
        pages.put(onLevels(5, "", text + NOTHING, ""), false);
        pages.put(onLevels(5, NOTHING, number("7793"), ""), false);
        pages.put(onLevels(5, NOTHING, text + NOTHING, ""), false);
        var wrong = new ArrayList<String>();
        for (var table : StrictUncomparedTest.generalPages().entrySet())
            for (var one : pages.entrySet()) {
                String list = page(table.getValue().clone(), table.getKey(), 5, one.getKey())
                        .select("li:contains(Qpar)")
                        .text();
                if (list.isEmpty() || list.contains(NONE) != one.getValue())
                    wrong.add(table.getKey() + " " + one.getKey() + ": " + list);
            }
        assertEquals("", String.join("\n", wrong));
    }

    /** On the general page the words stand also for a result that was cancelled, whatever its empty value says. */
    @Test
    void aCancelledResultKeepsTheWords() throws Exception {
        String half = value(halves().keySet().iterator().next());
        var wrong = new ArrayList<String>();
        for (var table : StrictUncomparedTest.generalPages().entrySet())
            for (String result : List.of(
                    NOTHING,
                    "<value xsi:type=\"PQ\" nullFlavor=\"TRC\"/>",
                    "<text>jälg</text>" + NOTHING,
                    half,
                    number("5"))) {
                String content = "<statusCode code=\"nullified\"/><effectiveTime value=\"202004010800\"/>" + result;
                List<String> cells = drawn(
                        table.getValue().clone(),
                        table.getKey(),
                        analysis("Qpanel", observation("Qp", "Qpar", observation("ANA", "", content))));
                if (cells == null || !cells.contains(UNREADABLE))
                    wrong.add(table.getKey() + " " + result + ": " + cells);
            }
        assertEquals("", String.join("\n", wrong));
    }

    /**
     * The tables that have a row in each version of a document: one that has it in one version has it in the other. Only the
     * referrals of 6.0 to 8.2 show the table of the document's text for the oldest ones.
     */
    private static final class Rows {
        private final Map<Integer, TreeSet<String>> seen = Map.of(5, new TreeSet<>(), 1, new TreeSet<>());

        boolean has(String entry, int version, List<String> cells) {
            if (cells != null) seen.get(version).add(entry);
            return cells != null;
        }

        void assertAll() {
            var expected = new TreeSet<>(seen.get(5));
            expected.removeIf(entry -> entry.matches("[678][.]./saatekiri[.]xsl"));
            assertEquals(expected, seen.get(1));
            assertEveryTable(seen.get(5));
        }
    }

    /** The words follow the language of the document also where the page draws from a copy of a part of it. */
    @Test
    void theWordsForNothingFollowTheLanguage() throws Exception {
        var wrong = new ArrayList<String>();
        var rows = new Rows();
        for (var table : tables().entrySet())
            for (var word :
                    Map.of("ENG", "[not recorded]", "RUS", "[не указано]").entrySet())
                for (int version : new int[] {5, 1}) {
                    Document document = table.getValue().clone();
                    document.select("ClinicalDocument > languageCode").attr("code", word.getKey());
                    List<String> cells = levels(document.clone(), table.getKey(), version, "", NOTHING, "");
                    if (!rows.has(table.getKey(), version, cells)) continue;
                    // The first answers do not read a result below its parameter: a line after the table has the words.
                    if (version == 1 && table.getKey().endsWith("/vastusSaatekirjale.xsl"))
                        cells = List.of(page(document, table.getKey(), version, onLevels(version, "", NOTHING, ""))
                                .body()
                                .text());
                    if (cells.stream().noneMatch(c -> c.contains(word.getValue()))
                            || cells.stream().anyMatch(c -> c.contains(NONE)))
                        wrong.add(table.getKey() + " " + version + " " + word.getKey() + ": " + cells);
                }
        assertEquals("", String.join("\n", wrong));
        rows.assertAll();
    }

    /** Where another level of the parameter has the result, the cell does not say that there is none. */
    @Test
    void aResultOnAnotherLevelIsNotCalledNotRecorded() throws Exception {
        String result = number("7793");
        var wrong = new ArrayList<String>();
        var rows = new Rows();
        for (var table : tables().entrySet())
            for (int version : new int[] {5, 1})
                for (String[] at : new String[][] {
                    {result, NOTHING, ""}, {"", NOTHING, result}, {NOTHING, "", result}, {NOTHING, result, ""}
                }) {
                    String where = table.getKey() + " " + version + " " + List.of(at);
                    List<String> cells;
                    try {
                        cells = levels(table.getValue().clone(), table.getKey(), version, at[0], at[1], at[2]);
                    } catch (org.helex.forge.cda.CdaXmlException refused) {
                        // Some tables refuse a result on two levels; no reader is told that there is none.
                        continue;
                    }
                    if (!rows.has(table.getKey(), version, cells)) continue;
                    // No row reads a level under an observation without a value: a line after the table names its
                    // result.
                    boolean unread =
                            at[1].isEmpty() || version == 1 && table.getKey().endsWith("/vastusSaatekirjale.xsl");
                    if (unread) {
                        String all = page(
                                        table.getValue().clone(),
                                        table.getKey(),
                                        version,
                                        onLevels(version, at[0], at[1], at[2]))
                                .body()
                                .text();
                        all = all.replace(StrictParts.Words.EST.topLine, "");
                        if (!all.contains("7793") && !all.contains(UNREADABLE)) wrong.add(where + " lost: " + cells);
                    }
                    if (cells.contains(NONE)
                            || !unread && cells.stream().noneMatch(c -> c.startsWith("7793") || c.contains(UNREADABLE)))
                        wrong.add(where + ": " + cells);
                }
        assertEquals("", String.join("\n", wrong));
        rows.assertAll();
    }

    private static final String NOTHING = "<value xsi:type=\"PQ\" nullFlavor=\"UNK\"/>";

    /** The row of a parameter with these values in itself, in an observation under it and in one under that. */
    private static List<String> levels(
            Document document, String entry, int version, String own, String below, String deeper) throws Exception {
        return drawn(document, entry, version, onLevels(version, own, below, deeper));
    }

    private static String onLevels(int version, String own, String below, String deeper) {
        String time = "<effectiveTime value=\"202004010800\"/>";
        String last = deeper.isEmpty() ? "" : observation("ANA", "", time + deeper);
        String middle = below.isEmpty() && last.isEmpty() ? "" : observation("ANA", "", time + below + last);
        // The tables for the oldest documents take the name of a parameter from its sample.
        String sample = version > 1
                ? ""
                : "<specimen typeCode=\"SPC\"><specimenRole><specimenPlayingEntity><code code=\"S1\" displayName=\"Qpar\"/>"
                        + "</specimenPlayingEntity></specimenRole></specimen>";
        return analysis("Qpanel", observation("Qp", "Qpar", time + own + middle + sample));
    }

    /** The result of an analysis without a parameter, and one of an analysis inside an analysis inside another, which only 8.0 to 9.0 draw. */
    @Test
    void anEmptyResultSaysSoAtEveryLevel() throws Exception {
        var wrong = new ArrayList<String>();
        var seen = new TreeSet<String>();
        String none = "<value xsi:type=\"PQ\" nullFlavor=\"UNK\"/>",
                half = value(halves().keySet().iterator().next());
        for (var table : tables().entrySet()) {
            String entry = table.getKey();
            // The referral of 9.0 has no laboratory table.
            if (entry.endsWith("/main.xsl") || entry.equals("9.0/saatekiri.xsl")) continue;
            for (int level : new int[] {1, 3}) {
                if (level == 3 && !entry.matches("[89].*")) continue;
                for (String[] want : new String[][] {{none, NONE}, {half, UNREADABLE}, {number("5"), "5"}}) {
                    String result = observation("ANA", "", "<effectiveTime value=\"202004010800\"/>" + want[0]);
                    String page = level == 1
                            ? analysis("Qpar", observation("ANA", "", result))
                            : analysis("Qpanel", procedure("Q2", "Qmiddle", procedure("Q3", "Qpar", result)));
                    List<String> cells = drawn(table.getValue().clone(), entry, page);
                    if (cells == null || !cells.contains(want[1]))
                        wrong.add(entry + " level " + level + " " + want[0] + ": " + cells);
                    else seen.add(entry);
                }
            }
        }
        assertEquals("", String.join("\n", wrong));
        assertTrue(seen.size() > 30, seen.toString());
    }

    private static String observation(String code, String name, String content) {
        return "<entryRelationship typeCode=\"COMP\"><observation classCode=\"OBS\" moodCode=\"EVN\"><code code=\""
                + code + "\" displayName=\"" + name + "\"/>" + content + "</observation></entryRelationship>";
    }

    private static String procedure(String code, String name, String content) {
        return observation(code, name, content)
                .replaceFirst("<observation classCode=\"OBS\"", "<procedure classCode=\"PROC\"")
                .replaceFirst("</observation></entryRelationship>$", "</procedure></entryRelationship>");
    }

    private static String analysis(String name, String content) {
        return "<entry typeCode=\"COMP\"><procedure classCode=\"PROC\" moodCode=\"EVN\"><code code=\"Qx\" displayName=\""
                + name + "\"/><effectiveTime value=\"202004010800\"/><ext:specimen><ext:productOf><ext:process>"
                + "<ext:effectiveTime value=\"202004010800\"/></ext:process></ext:productOf></ext:specimen>" + content
                + "</procedure></entry>";
    }

    private static List<String> drawn(Document document, String entry, String analysis) throws Exception {
        return drawn(document, entry, 5, analysis);
    }

    private static List<String> drawn(Document document, String entry, int version, String analysis) throws Exception {
        Element row = page(document, entry, version, analysis)
                .select("tr:contains(Qpar)")
                .last();
        return row == null ? null : row.select("> td").eachText();
    }

    private static Document page(Document document, String entry, int version, String analysis) throws Exception {
        document.selectFirst("ClinicalDocument").attr("xmlns:ext", "urn:hl7-EE-DL-Ext:v1");
        var sections = document.select("section:has(> code[code~=^[MB]?ANA$])");
        sections.forEach(s -> s.select("> entry").remove());
        sections.get(0).append(analysis);
        String html = CdaStylesheets.renderStrict(
                        StrictVisitsAndAnswersTest.versioned(document, entry, version), StrictEvidence.OPTIONS)
                .html();
        return org.jsoup.Jsoup.parse(html);
    }

    /** A number, a text, a code, bounds and a ratio, also beside an empty value or one that has only a unit. */
    @Test
    void aResultThatSaysSomethingNeverHasThoseWords() throws Exception {
        var results = new ArrayList<>(List.of(
                number("5"),
                number("0"),
                "<value xsi:type=\"ST\">negatiivne</value>",
                "<value xsi:type=\"CD\" code=\"N\" displayName=\"negatiivne\"/>",
                value(end("high", 5, "true")),
                value(end("low", 4, "true") + "<high value=\"\"/>"),
                RANGE,
                TITRE,
                MOST,
                number("5") + number(""),
                number("") + number("5"),
                "<value xsi:type=\"ED\">5</value><value xsi:type=\"PQ\" unit=\"g/L\"/>"));
        var wrong = new ArrayList<String>();
        for (var table : tables().entrySet())
            for (String result : results)
                for (String reference : REFERENCES) {
                    List<String> cells = cells(table.getKey(), table.getValue(), result, reference);
                    if (cells != null && cells.contains(NONE))
                        wrong.add(table.getKey() + " " + result + " beside " + reference + ": " + cells);
                }
        assertEquals("", String.join("\n", wrong));
    }

    /**
     * Half a ratio beside a complete reference or a text, before it or after it: what can be read stands, then the words,
     * and the result with its mark where it is beyond the known limit. Else nobody can say that it is normal.
     */
    @Test
    void whatCanBeReadStandsBesideHalfARatio() throws Exception {
        String remark = "<text>meestel alla 18</text>";
        var wrong = new ArrayList<String>();
        var seen = new TreeSet<String>();
        for (var table : tables().entrySet()) {
            String entry = table.getKey();
            boolean compares = !entry.matches("[67].*|.*/main.xsl");
            for (String[] want : new String[][] {
                {HALF, UNREADABLE, NOT, NOT, NOT},
                {HALF + RANGE, "3 - 9 " + UNREADABLE, NOT, MARK, NOT},
                {RANGE + HALF, "3 - 9 " + UNREADABLE, NOT, MARK, NOT},
                {remark + HALF, "meestel alla 18 " + UNREADABLE, NOT, NOT, NOT},
                {HALF + APART + RANGE, "3 - 9 " + UNREADABLE, NOT, MARK, NOT},
                {RANGE + APART + HALF, "3 - 9 " + UNREADABLE, NOT, MARK, NOT},
                {HALF + APART + HALF, UNREADABLE, NOT, NOT, NOT},
                {HALF + APART + remark, "meestel alla 18 " + UNREADABLE, NOT, NOT, NOT},
                {remark + APART + HALF, "meestel alla 18 " + UNREADABLE, NOT, NOT, NOT},
                {HALF + APART, UNREADABLE, NOT, NOT, NOT},
                {APART + HALF, UNREADABLE, NOT, NOT, NOT},
                {HALF + APART + "<value nullFlavor=\"UNK\"/>", UNREADABLE, NOT, NOT, NOT},
            })
                for (String[] result : new String[][] {
                    {number("5"), "5", want[2]},
                    {number("12"), "12", want[3]},
                    {value(end("high", 5, "true")), "<=5", want[4]}
                }) {
                    List<String> cells = cells(entry, table.getValue(), result[0], want[0]);
                    if (cells == null) continue;
                    seen.add(entry);
                    String said = result[1] + (compares ? result[2] : "");
                    // The answers write the text of another range after a semicolon, and some tables say it of each
                    // range.
                    String after = UNREADABLE + "; " + want[1].replace(" " + UNREADABLE, "");
                    boolean reference = cells.stream()
                            .map(c -> c.replace(UNREADABLE + " " + UNREADABLE, UNREADABLE))
                            .anyMatch(c -> c.equals(want[1])
                                    || want[0].contains(APART) && want[0].contains(remark) && c.equals(after));
                    if (!reference || !cells.contains(said))
                        wrong.add(entry + " " + want[0] + " wants " + want[1] + " and " + said + ": " + cells);
                }
        }
        assertEquals("", String.join("\n", wrong));
        assertEveryTable(seen);
    }

    /** The table of 4.0 wrote "<=17:", and refused to write a limit that is complete beside half another one. */
    @Test
    void theTableOf40WritesOnlyAWholeLimit() throws Exception {
        String entry = "4.0/epikriis.xsl", other = "<low value=\"17.5\"/>";
        Document document = StrictAttributeResultsTest.laboratories().get(entry);
        String one = end("high", 1, "true"), forty = end("high", 40, "true");
        for (String reference : List.of(HALF, ratio("<high value=\"\"/>", forty)))
            assertEquals(UNREADABLE, reference(cells(entry, document, number("5"), reference)), reference);
        for (String reference : List.of(ratio(one, other + forty), ratio(other + one, forty), MOST))
            assertEquals("<=1:40", reference(cells(entry, document, number("5"), reference)), reference);
        assertEquals(
                UNREADABLE,
                reference(cells(
                        entry,
                        document,
                        number("5"),
                        ratio(end("low", 1, "true") + one, end("low", 20, "true") + forty))));
    }

    private static String reference(List<String> cells) {
        return cells.get(cells.size() - 2);
    }

    /** The table of the general page of 5.0 to 9.0 has one form for each kind of limit and result. */
    @Test
    void theGeneralPageHasTheSameFormsInEveryVersion() throws Exception {
        var forms = new LinkedHashMap<String, String>();
        for (String[] side : new String[][] {{"high", "<"}, {"low", ">"}})
            for (String inclusive : List.of("true", "false")) {
                String sign = side[1] + (inclusive.equals("true") ? "=" : "");
                String nine = end(side[0], 9, inclusive);
                forms.put(value(nine), sign + "9");
                String blank = part(side[0].equals("low") ? "high" : "low", "value=\"\"");
                forms.put(value(side[0].equals("low") ? nine + blank : blank + nine), sign + "9");
                forms.put(ratio(end(side[0], 1, inclusive), end(side[0], 40, inclusive)), sign + "1:40");
            }
        forms.put(RANGE, "3 - 9");
        forms.put(TITRE, "1:40");
        // A stray end above the complete one: the page takes no interval whose ends are the wrong way round.
        String one = end("high", 1, "true"), forty = end("high", 40, "true"), stray = "<low value=\"17.5\"/>";
        var references = new LinkedHashMap<>(forms);
        references.put(ratio(stray + one, forty), "<=1:40");
        references.put(ratio(one, "<low value=\"50\"/>" + forty), "<=1:40");
        var wrong = new ArrayList<String>();
        for (var page : StrictUncomparedTest.generalPages().entrySet()) {
            for (var form : references.entrySet()) {
                var cells = cells(page.getKey(), page.getValue(), number("5"), form.getKey());
                if (!form.getValue().equals(reference(cells)) || !"5".equals(cells.get(cells.size() - 1)))
                    wrong.add(page.getKey() + " " + form.getKey() + ": " + cells);
            }
            for (var form : forms.entrySet()) {
                var cells = cells(page.getKey(), page.getValue(), form.getKey(), RANGE);
                if (!form.getValue().equals(cells.get(cells.size() - 1)) || !"3 - 9".equals(reference(cells)))
                    wrong.add(page.getKey() + " result " + form.getKey() + ": " + cells);
            }
        }
        assertEquals("", String.join("\n", wrong));
    }

    /** The list below the general page says the same, with the sign of each part, and never "1 / 40" for "at most 40". */
    @Test
    void theListBelowTheGeneralPageKeepsEachSign() throws Exception {
        var wants = new LinkedHashMap<String, String>();
        halves().forEach((half, said) -> wants.put(value(half), said));
        for (String empty : empties()) wants.put(empty, NONE);
        wants.put(TITRE, "1 / 40");
        wants.put(MOST, "<=1 / 40");
        wants.put(ratio(end("low", 1, "true"), end("low", 40, "true")), ">=1 / 40");
        var wrong = new ArrayList<String>();
        for (var page : StrictUncomparedTest.generalPages().entrySet())
            for (var want : wants.entrySet()) {
                String line = line(page.getKey(), page.getValue().clone(), want.getKey());
                if (!line.endsWith("; " + want.getValue()))
                    wrong.add(page.getKey() + " " + want.getKey() + " wants " + want.getValue() + ": " + line);
            }
        assertEquals("", String.join("\n", wrong));
    }

    private static String line(String entry, Document document, String result) throws Exception {
        Element row = StrictUncomparedTest.row(document, entry, new StrictUncomparedTest.Pair(result, RANGE, ""));
        return row.ownerDocument().select("li:contains(Qpar)").last().text();
    }
}
