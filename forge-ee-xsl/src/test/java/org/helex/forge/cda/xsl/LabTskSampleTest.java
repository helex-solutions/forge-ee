package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.TreeSet;
import java.util.regex.Pattern;
import org.jsoup.Jsoup;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

/**
 * The groups of the laboratory table of the state of health description (tsk.xsl and tsk_t.xsl, 8.0 to 9.0) when the
 * results of one analysis are of several samples: HTML policy rule 23 and the owner's decision of 2026-12-22, each result
 * under the day and the material of its own sample.
 */
class LabTskSampleTest {
    private static final String WORDS = StrictParts.Words.EST.part;
    private static final String FIRST = sample("201404010800", "B", "Veri");
    private static final String NOON = sample("201404011200", "B", "Veri");
    private static final String THIRD = sample("201404030800", "B", "Veri");
    private static final String RANGE =
            "<referenceRange typeCode=\"REFV\"><observationRange><value xsi:type=\"IVL_PQ\">"
                    + "<low value=\"3.5\" unit=\"mmol/L\" inclusive=\"true\"/><high value=\"7.5\" unit=\"mmol/L\" inclusive=\"true\"/>"
                    + "</value></observationRange></referenceRange>";

    private static String sample(String time, String code, String name) {
        return "<ext:specimen><ext:specimenNatural><ext:code code=\"" + code + "\" displayName=\"" + name
                + "\"/></ext:specimenNatural>"
                + (time == null
                        ? ""
                        : "<ext:productOf><ext:process moodCode=\"EVN\"><ext:effectiveTime value=\"" + time
                                + "\"/></ext:process></ext:productOf>")
                + "</ext:specimen>";
    }

    private static String procedure(String name, String status, String content) {
        return "<procedure classCode=\"PROC\" moodCode=\"EVN\"><code code=\"" + name + "\" displayName=\"" + name
                + "\"/><statusCode code=\"" + status + "\"/>" + content + "</procedure>";
    }

    private static String analysis(String name, String content) {
        return analysis(name, "completed", content);
    }

    private static String analysis(String name, String status, String content) {
        return "<entry typeCode=\"COMP\">"
                + procedure(name, status, "<effectiveTime value=\"201404051000\"/>" + content) + "</entry>";
    }

    private static String sub(String name, String content) {
        return "<entryRelationship typeCode=\"COMP\">" + procedure(name, "completed", content) + "</entryRelationship>";
    }

    private static String result(String value, String content) {
        return "<entryRelationship typeCode=\"REFR\"><observation classCode=\"OBS\" moodCode=\"EVN\">"
                + "<code code=\"ANA\" codeSystem=\"1.3.6.1.4.1.28284.6.2.2.5.1\"/><value xsi:type=\"PQ\" value=\""
                + value
                + "\" unit=\"mmol/L\"/>" + content + "</observation></entryRelationship>";
    }

    private static String note(String text) {
        return "<text>" + text + "</text>";
    }

    private static byte[] document(String version, String... entries) throws Exception {
        String cda = LabTskViewTest.string(LabTskViewTest.document(version, "levels"));
        int start = cda.indexOf("<entry ");
        int end = cda.lastIndexOf("</entry>") + "</entry>".length();
        return LabTskViewTest.bytes(cda.substring(0, start) + String.join("", entries) + cda.substring(end));
    }

    private static List<String> lines(String version, int parts, String... entries) throws Exception {
        return LabTskViewTest.words(document(version, entries), parts);
    }

    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void theNearestSampleDecides(String version) throws Exception {
        // One result has a sample of its own, the other cannot say which of the two it is of.
        for (String both : List.of(FIRST + THIRD, THIRD + FIRST))
            assertEquals(
                    List.of(
                            "# 01.04.2014 | VERI",
                            "1 panel",
                            "2 own: 1, mmol/L",
                            "# " + WORDS + " | VERI",
                            "1 panel",
                            "2 other: 2, mmol/L"),
                    lines(
                            version,
                            1,
                            analysis("panel", both + sub("own", result("1", FIRST)) + sub("other", result("2", "")))));
        assertEquals(
                List.of("# 01.04.2014 | VERI", "1 main: 1, mmol/L"),
                lines(version, 0, analysis("main", FIRST + NOON + result("1", ""))));
        // Below another analysis of that day, under the name of its own.
        assertEquals(
                List.of(
                        "# 03.04.2014 | VERI",
                        "1 panel",
                        "2 third: 3, mmol/L",
                        "# 01.04.2014 | VERI",
                        "1 main: 1, mmol/L",
                        "1 panel",
                        "2 first: 2, mmol/L"),
                lines(
                        version,
                        0,
                        analysis("main", FIRST + result("1", "")),
                        analysis(
                                "panel",
                                THIRD + sub("first", FIRST + result("2", "")) + sub("third", result("3", "")))));
        assertEquals(
                List.of(
                        "# 03.04.2014 | VERI",
                        "1 panel",
                        "2 third: 3, mmol/L",
                        "# " + WORDS + " | VERI",
                        "1 panel",
                        "2 both: 2, mmol/L"),
                lines(
                        version,
                        1,
                        analysis(
                                "panel",
                                THIRD + sub("both", FIRST + THIRD + result("2", "")) + sub("third", result("3", "")))));
        // Two analyses never share such a group.
        assertEquals(
                List.of(
                        "# 03.04.2014 | VERI",
                        "1 dated: 3, mmol/L",
                        "# " + WORDS + " | VERI",
                        "1 one: 1, mmol/L",
                        "# " + WORDS + " | VERI",
                        "1 two: 2, mmol/L"),
                lines(
                        version,
                        2,
                        analysis("one", FIRST + THIRD + result("1", "")),
                        analysis("two", FIRST + THIRD + result("2", "")),
                        analysis("dated", THIRD + result("3", ""))));
    }

    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void theMaterialIsLookedForOnItsOwn(String version) throws Exception {
        for (String time : new String[] {"201404010900", null})
            assertEquals(
                    List.of(
                            "# 01.04.2014 | URIIN",
                            "1 panel",
                            "2 urine: 2, mmol/L",
                            "# 01.04.2014 | VERI",
                            "1 panel",
                            "2 blood: 1, mmol/L"),
                    lines(
                            version,
                            0,
                            analysis(
                                    "panel",
                                    FIRST
                                            + sub("blood", result("1", ""))
                                            + sub("urine", sample(time, "U", "Uriin") + result("2", "")))));
        assertEquals(
                List.of("# 01.04.2014 | " + WORDS, "1 main: 1, mmol/L"),
                lines(version, 1, analysis("main", FIRST + sample("201404010800", "U", "Uriin") + result("1", ""))));
    }

    /** Without a sample and a time of the analysis each result stands under its own day, or that of what is round it. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void partsOfSeveralDaysStandUnderTheirOwn(String version) throws Exception {
        String first = "<effectiveTime value=\"201404010800\"/>";
        String noon = "<effectiveTime value=\"201404011200\"/>";
        String third = "<effectiveTime value=\"201404030800\"/>";
        List<String> both = List.of("1 panel", "2 a: 1, mmol/L", "2 b: 2, mmol/L");
        for (String[] one : new String[][] {
            {first + result("1", ""), noon + result("2", "")}, {result("1", first), result("2", noon)}
        }) {
            var expected = new ArrayList<>(List.of("# 01.04.2014 |"));
            expected.addAll(both);
            assertEquals(expected, lines(version, 0, undated("panel", sub("a", one[0]) + sub("b", one[1]))));
        }
        // On the part, on the result, and in either order.
        String a1 = sub("a", first + result("1", "")), a2 = sub("a", result("1", first));
        String b1 = sub("b", third + result("2", "")), b2 = sub("b", result("2", third));
        for (String parts : List.of(a1 + b1, b1 + a1, a2 + b2, a1 + b2, b2 + a2))
            assertEquals(
                    List.of(
                            "# 03.04.2014 |",
                            "1 panel",
                            "2 b: 2, mmol/L",
                            "# 01.04.2014 |",
                            "1 panel",
                            "2 a: 1, mmol/L"),
                    lines(version, 0, undated("panel", parts)));
        // Two results of one part, which would share a row.
        assertEquals(
                List.of("# 03.04.2014 |", "1 panel", "2 a: 2, mmol/L", "# 01.04.2014 |", "1 panel", "2 a: 1, mmol/L"),
                lines(version, 0, undated("panel", sub("a", result("1", first) + result("2", third)))));
        // A part without a result gives no day to the result of another.
        List<String> alone = lines(version, 0, undated("panel", sub("a", first + result("1", "")) + sub("b", third)));
        assertEquals(List.of("# 03.04.2014 |", "1 panel", "2 b", "# 01.04.2014 |", "1 panel", "2 a: 1, mmol/L"), alone);
        // The time of the analysis and a sample each go before the parts.
        String parts = sub("a", first + result("1", "")) + sub("b", third + result("2", ""));
        assertEquals(
                "# 05.04.2014 |", lines(version, 0, analysis("panel", parts)).get(0));
        assertEquals(
                "# 01.04.2014 | VERI",
                lines(version, 0, undated("panel", FIRST + parts)).get(0));
        // Where one part has a sample, the others keep their own days.
        assertEquals(
                List.of(
                        "# 03.04.2014 |",
                        "1 panel",
                        "2 b: 2, mmol/L",
                        "# 01.04.2014 |",
                        "1 panel",
                        "2 a: 1, mmol/L",
                        "# 01.04.2014 | VERI",
                        "1 panel",
                        "2 s: 3, mmol/L"),
                lines(version, 0, undated("panel", sub("s", FIRST + result("3", "")) + parts)));
    }

    /** The day of a sample of one part is not that of a result that has none, whether this has a time of its own or not. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void theSampleOfAnotherPartIsNoDay(String version) throws Exception {
        String sampled = sub("s", FIRST + result("3", ""));
        for (String time : List.of("", "<effectiveTime value=\"201403310900\"/>")) {
            String day = time.isEmpty() ? "[ei ole märgitud]" : "31.03.2014";
            String bare = sub("a", time + result("1", ""));
            for (String parts : List.of(sampled + bare, bare + sampled))
                assertEquals(
                        List.of(
                                "# 01.04.2014 | VERI",
                                "1 panel",
                                "2 s: 3, mmol/L",
                                "# " + day + " |",
                                "1 panel",
                                "2 a: 1, mmol/L"),
                        lines(version, 0, undated("panel", parts)));
        }
        // With a time of the analysis the result has that day; with a sample for each nothing is open.
        assertEquals(
                "# 05.04.2014 |",
                lines(version, 0, analysis("panel", sampled + sub("a", result("1", ""))))
                        .get(0));
        assertEquals(
                List.of("# 01.04.2014 | VERI", "1 panel", "2 s: 3, mmol/L", "2 a: 1, mmol/L"),
                lines(version, 0, undated("panel", sampled + sub("a", NOON + result("1", "")))));
        // A sample without a result under it says nothing of the results.
        List<String> named = lines(
                version,
                0,
                undated(
                        "panel",
                        sub("a", "<effectiveTime value=\"201404010900\"/>" + result("1", "")) + sub("s", THIRD)));
        assertEquals(
                List.of("# 01.04.2014 |", "1 panel", "2 a: 1, mmol/L"), named.subList(named.size() - 3, named.size()));
    }

    /** A sample that was taken from one hour to another of a day has that day; over two days nobody can say which. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aSampleTakenWithinOneDayHasThatDay(String version) throws Exception {
        Map<String, String> times = Map.of(
                "<ext:low value=\"201404010800\"/><ext:high value=\"201404011000\"/>", "01.04.2014",
                "<ext:low value=\"20140401\"/><ext:high value=\"20140401235959\"/>", "01.04.2014",
                "<ext:low value=\"201404012300\"/><ext:high value=\"201404020100\"/>", WORDS,
                "<ext:low value=\"201404\"/><ext:high value=\"201404\"/>", WORDS,
                "<ext:low value=\"20149999\"/><ext:high value=\"20149999\"/>", WORDS,
                "<ext:low value=\"20140229\"/><ext:high value=\"201402291000\"/>", WORDS,
                "<ext:low value=\"20140401\"/><ext:high nullFlavor=\"UNK\"/>", WORDS,
                "<ext:high value=\"20140401\"/>", WORDS);
        for (String time : times.keySet()) {
            String sample = sample("x", "B", "Veri").replace(" value=\"x\"/>", ">" + time + "</ext:effectiveTime>");
            assertTrue(sample.contains(time), sample);
            String day = times.get(time);
            List<String> shown = lines(version, day.equals(WORDS) ? 1 : 0, analysis("panel", sample + result("1", "")));
            assertEquals("# " + day + " | VERI", shown.get(0), time);
            // The time of a part too.
            String own = "<effectiveTime>" + time.replace("ext:", "") + "</effectiveTime>";
            shown = lines(version, day.equals(WORDS) ? 1 : 0, undated("panel", sub("a", own + result("1", ""))));
            assertEquals("# " + day + " |", shown.get(0), own);
        }
    }

    /** A time whose digits are no day of the calendar has the words, wherever it stands; the last of February is one. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aTimeThatIsNoDateHasTheWords(String version) throws Exception {
        Map<String, String> times =
                Map.of("20149999", WORDS, "201402290800", WORDS, "00000000", WORDS, "20160229", "29.02.2016");
        for (var time : times.entrySet()) {
            int marked = time.getValue().equals(WORDS) ? 1 : 0;
            String own = "<effectiveTime value=\"" + time.getKey() + "\"/>";
            assertEquals(
                    "# " + time.getValue() + " | VERI",
                    lines(version, marked, analysis("panel", sample(time.getKey(), "B", "Veri") + result("1", "")))
                            .get(0));
            for (String parts : List.of(own + sub("a", result("1", "")), sub("a", own + result("1", ""))))
                assertEquals(
                        "# " + time.getValue() + " |",
                        lines(version, marked, undated("panel", parts)).get(0),
                        parts);
        }
    }

    /** A result far below the analysis has its own day too, and one that has none has not that of another part. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void noResultStandsUnderTheDayOfAnotherPart(String version) throws Exception {
        String first = "<effectiveTime value=\"201404010800\"/>";
        String third = "<effectiveTime value=\"201404030800\"/>";
        String range = "<effectiveTime><low value=\"20140401\"/></effectiveTime>";
        String none = "[ei ole märgitud]";
        Map<String, List<String>> cases = new java.util.LinkedHashMap<>();
        // An organism without a time, and two antibiotics of their own days below it.
        cases.put(
                sub("org", result("9", "") + sub("ab1", third + result("1", "")) + sub("ab2", first + result("2", ""))),
                List.of("03.04.2014", "01.04.2014", none));
        cases.put(sub("org", result("9", "") + sub("ab1", third + result("1", ""))), List.of("03.04.2014", none));
        cases.put(
                sub("x", first + result("1", "")) + sub("org", sub("ab1", result("2", third))),
                List.of("03.04.2014", "01.04.2014"));
        // The day of the part is that of what stands below it without one.
        cases.put(sub("org", first + sub("ab1", result("2", ""))), List.of("01.04.2014"));
        // The observation has another time than its part, and one that names no day.
        cases.put(sub("x", first + result("1", third)), List.of("03.04.2014"));
        cases.put(sub("x", first + result("1", range)), List.of(WORDS));
        cases.put(sub("x", first + result("1", first)), List.of("01.04.2014"));
        // An analysis without a result gives no day to another.
        cases.put(sub("a", result("1", "")) + sub("b", third), List.of("03.04.2014", none));
        cases.put(sub("b", third) + sub("a", result("1", "")), List.of("03.04.2014", none));
        // The result stands on the part itself.
        cases.put(sub("a", first + VALUE) + sub("b", result("2", third)), List.of("03.04.2014", "01.04.2014"));
        cases.put(sub("a", first + VALUE), List.of("01.04.2014"));
        for (var one : cases.entrySet()) {
            List<String> shown = lines(version, one.getValue().contains(WORDS) ? 1 : 0, undated("panel", one.getKey()));
            assertEquals(
                    one.getValue().stream().map(day -> "# " + day + " |").toList(),
                    shown.stream().filter(line -> line.startsWith("#")).toList(),
                    one.getKey() + shown);
        }
        // A sample above a result on the part itself is one of another part too.
        for (String time : List.of(first, "")) {
            List<String> shown =
                    lines(version, 0, undated("panel", sub("a", THIRD + VALUE) + sub("b", time + result("2", ""))));
            assertEquals(
                    List.of("# 03.04.2014 | VERI", "# " + (time.isEmpty() ? none : "01.04.2014") + " |"),
                    shown.stream().filter(line -> line.startsWith("#")).toList(),
                    shown::toString);
        }
    }

    private static final String VALUE = "<value xsi:type=\"PQ\" value=\"1\" unit=\"mmol/L\"/>";

    /** The day of one result is not that of another, which has no time at all. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aResultWithoutATimeStandsApart(String version) throws Exception {
        String first = "<effectiveTime value=\"201404010800\"/>";
        String none = "# [ei ole märgitud] |";
        String bare = sub("a", result("1", "")), dated = sub("b", first + result("2", ""));
        for (String parts : List.of(bare + dated, dated + bare))
            assertEquals(
                    List.of("# 01.04.2014 |", "1 panel", "2 b: 2, mmol/L", none, "1 panel", "2 a: 1, mmol/L"),
                    lines(version, 0, undated("panel", parts)));
        // Two results of one part, which would share a row.
        for (String both : List.of(result("1", "") + result("2", first), result("2", first) + result("1", "")))
            assertEquals(
                    List.of("# 01.04.2014 |", "1 panel", "2 a: 2, mmol/L", none, "1 panel", "2 a: 1, mmol/L"),
                    lines(version, 0, undated("panel", sub("a", both))));
        // A material that has no time stays beside both.
        List<String> material = lines(version, 0, undated("panel", sample(null, "B", "Veri") + bare + dated));
        assertEquals(
                List.of("# 01.04.2014 | VERI", none + " VERI"),
                material.stream().filter(line -> line.startsWith("#")).toList());
        // The time of the analysis is that of both. Beside several days it stands apart as well.
        assertEquals(
                "# 05.04.2014 |",
                lines(version, 0, analysis("panel", bare + dated)).get(0));
        List<String> several = lines(
                version,
                0,
                undated("panel", bare + dated + sub("c", "<effectiveTime value=\"201404030800\"/>" + result("3", ""))));
        assertEquals(
                List.of("# 03.04.2014 |", "# 01.04.2014 |", none),
                several.stream().filter(line -> line.startsWith("#")).toList(),
                several::toString);
    }

    /** A text with the unit 1 in a second value is a result like any other, at each level. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aTextWithTheUnitOneIsShownAtEachLevel(String version) throws Exception {
        for (String text : List.of("91.1", "leitud")) {
            String one = "<entryRelationship><observation><code code=\"ANA\"/><value xsi:type=\"ST\">" + text
                    + "</value><value xsi:type=\"PQ\" unit=\"1\"/></observation></entryRelationship>";
            String said = ": " + text + ", 1";
            assertEquals(
                    "1 panel" + said, lines(version, 0, analysis("panel", one)).get(1));
            assertEquals(
                    "2 a" + said,
                    lines(version, 0, analysis("panel", sub("a", one))).get(2));
            assertEquals(
                    "3 b" + said,
                    lines(version, 0, analysis("panel", sub("a", sub("b", one))))
                            .get(3));
        }
    }

    /** The page looks for results in the analyses of the section alone, and says nothing of another one. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0/tsk", "9.0/tsk", "8.0/tsk_t", "9.0/tsk_t"})
    void aResultInNoAnalysisIsNamedBelowTheTable(String entry) throws Exception {
        String version = entry.replaceAll("/.*", ""), placed = analysis("panel", result("3", ""));
        String named =
                "<entry><observation><code code=\"K\" displayName=\"Kaalium\"/>" + VALUE + "</observation></entry>";
        String nameless =
                "<entry><organizer><component><observation>" + VALUE + "</observation></component></organizer></entry>";
        String words = "Kaalium: " + WORDS + " " + WORDS;
        for (boolean alone : List.of(false, true)) {
            byte[] cda = alone ? document(version, named, nameless) : document(version, placed, named, nameless);
            var page = CdaStylesheets.renderStrict(StrictEvidence.naming(cda, entry + ".xsl"), StrictEvidence.OPTIONS);
            assertEquals(
                    2,
                    page.unprocessedParts(),
                    org.jsoup.Jsoup.parse(page.html()).body().text());
            String body = org.jsoup.Jsoup.parse(page.html()).body().text(),
                    text =
                            org.jsoup.Jsoup.parse(page.html())
                                    .selectFirst("h2:containsOwn(Laboratoorsed uuringud)")
                                    .parent()
                                    .text();
            assertTrue(text.endsWith((alone ? "Ref.väärtus " : "3 mmol/L ") + words), text);
            // This page has the text of the section too, which may say more.
            if (entry.endsWith("_t")) assertTrue(body.contains(words + " Laboratoorsed uuringud synthetic"), body);
            byte[] silent = LabTskViewTest.string(cda)
                    .replaceFirst("(?s)<text>synthetic</text>", "")
                    .getBytes(java.nio.charset.StandardCharsets.UTF_8);
            assertTrue(silent.length < cda.length);
            assertEquals(
                    2,
                    CdaStylesheets.renderStrict(StrictEvidence.naming(silent, entry + ".xsl"), StrictEvidence.OPTIONS)
                            .unprocessedParts());
        }
    }

    /** Whatever the table does not read has a line below it with its names: on a procedure, in an analysis, in a section inside. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0/tsk", "9.0/tsk", "8.0/tsk_t", "9.0/tsk_t"})
    void noResultIsLostWithoutASign(String entry) throws Exception {
        String version = entry.substring(0, entry.indexOf('/'));
        String on = "<code code=\"K\" displayName=\"Kaalium\"/><value xsi:type=\"PQ\" value=\"71\" unit=\"mmol/L\"/>";
        String procedure = "<procedure>" + on + "</procedure>", observation = "<observation>" + on + "</observation>";
        String organizer = "<organizer><component>%s</component></organizer>";
        String good = analysis("main", FIRST + result("5", ""));
        String kaalium = "Kaalium: " + WORDS, own = "main: " + kaalium;
        String section = "</section></component>";
        String inner = "<component><section><code code=\"%s\"/>%s</section></component>";
        Map<String, String> cases = new java.util.LinkedHashMap<>();
        // On a procedure outside an analysis.
        cases.put(good + "<entry>" + organizer.formatted(procedure) + "</entry>", kaalium);
        cases.put(
                good + "<entry>"
                        + organizer.formatted(
                                "<procedure><entryRelationship>" + procedure + "</entryRelationship></procedure>")
                        + "</entry>",
                kaalium);
        cases.put(good + "<entry><act><entryRelationship>" + procedure + "</entryRelationship></act></entry>", kaalium);
        cases.put(
                good + "<entry><observation><entryRelationship>" + procedure
                        + "</entryRelationship></observation></entry>",
                kaalium);
        // Inside an analysis, where no row reads.
        for (String deep : List.of(
                organizer.formatted(observation),
                "<act><entryRelationship>" + observation + "</entryRelationship></act>",
                organizer.formatted(procedure)))
            cases.put(analysis("main", FIRST + "<entryRelationship>" + deep + "</entryRelationship>"), own);
        cases.put(analysis("main", FIRST + "<value xsi:type=\"PQ\" value=\"71\"/>"), "main: " + WORDS);
        cases.put(
                analysis("main", FIRST + sub("a", "<entryRelationship>" + procedure + "</entryRelationship>")),
                "main: a: " + kaalium);
        // In a section inside: the table reads an analysis there when it is a laboratory section.
        cases.put(good + inner.formatted("ANA", "<entry>" + observation + "</entry>"), kaalium);
        cases.put(good + inner.formatted("OTHER", "<entry>" + observation + "</entry>"), kaalium);
        cases.put(good + inner.formatted("OTHER", good), "main: " + WORDS);
        cases.put(good + inner.formatted("ANA", good), "");
        // A laboratory section inside another one of the document has its lines after the first table.
        String elsewhere =
                inner.formatted("OTHER", inner.formatted("ANA", good + "<entry>" + observation + "</entry>"));
        cases.put(good + section + elsewhere.substring(0, elsewhere.length() - section.length()), kaalium);
        for (var one : cases.entrySet()) {
            var page = CdaStylesheets.renderStrict(
                    StrictEvidence.naming(document(version, one.getKey()), entry + ".xsl"), StrictEvidence.OPTIONS);
            String text = org.jsoup.Jsoup.parse(page.html())
                    .selectFirst("h2:containsOwn(Laboratoorsed uuringud)")
                    .parent()
                    .text();
            if (one.getValue().isEmpty()) assertTrue(!text.contains(WORDS), one.getKey() + text);
            else {
                assertTrue(text.endsWith(" " + one.getValue()), one.getKey() + text);
                assertEquals(1, text.split(java.util.regex.Pattern.quote(WORDS), -1).length - 1, one.getKey() + text);
            }
            // The table draws all of the section inside, so nothing more is said of it.
            if (one.getValue().isEmpty()) assertEquals(0, page.unprocessedParts(), one.getKey());
        }
    }

    /** The heading of an analysis without any time says so, in the language of the document; a material stays beside it. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void noTimeAtAllIsNotRecorded(String version) throws Exception {
        String parts = sub("a", result("1", "")) + sub("b", result("2", ""));
        List<String> results = List.of("1 panel", "2 a: 1, mmol/L", "2 b: 2, mmol/L");
        for (String material : List.of("", sample(null, "B", "Veri"))) {
            var expected = new ArrayList<>(List.of("# [ei ole märgitud] |" + (material.isEmpty() ? "" : " VERI")));
            expected.addAll(results);
            assertEquals(expected, lines(version, 0, undated("panel", material + parts)));
        }
        String cda = new String(document(version, undated("panel", parts)), java.nio.charset.StandardCharsets.UTF_8);
        for (var words :
                java.util.Map.of("ENG", "[not recorded]", "RUS", "[не указано]").entrySet()) {
            String other = cda.replaceFirst("(<(?:ns:)?languageCode code=)\"[^\"]*\"", "$1\"" + words.getKey() + "\"");
            assertTrue(!other.equals(cda));
            assertEquals(
                    "# " + words.getValue() + " |",
                    LabTskViewTest.words(other.getBytes(java.nio.charset.StandardCharsets.UTF_8), 0)
                            .get(0));
        }
    }

    /** A time given as a range is not passed over for that of something further out. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aRangeIsNoDay(String version) throws Exception {
        for (String kind : List.of("low", "high", "center")) {
            String span = FIRST.replace(
                    " value=\"201404010800\"/>", "><ext:" + kind + " value=\"20140401\"/></ext:effectiveTime>");
            assertTrue(span.contains("ext:" + kind));
            assertEquals(
                    List.of(
                            "# 03.04.2014 | VERI",
                            "1 panel",
                            "2 b: 2, mmol/L",
                            "# " + WORDS + " | VERI",
                            "1 panel",
                            "2 a: 1, mmol/L"),
                    lines(
                            version,
                            1,
                            analysis("panel", THIRD + sub("a", span + result("1", "")) + sub("b", result("2", "")))));
            for (String samples : List.of(span, span + THIRD, THIRD + span))
                assertEquals(
                        List.of("# " + WORDS + " | VERI", "1 main: 1, mmol/L"),
                        lines(version, 1, analysis("main", samples + result("1", ""))));
            // Without a sample: that of the analysis, and that of a part.
            String time = "<effectiveTime><" + kind + " value=\"20140401\"/></effectiveTime>";
            assertEquals(
                    "# " + WORDS + " |",
                    lines(version, 1, undated("main", time + result("1", ""))).get(0));
            assertEquals(
                    "# " + WORDS + " |",
                    lines(version, 1, undated("panel", sub("a", time + result("1", ""))))
                            .get(0));
        }
    }

    private static String undated(String name, String content) {
        return analysis(name, content).replace("<effectiveTime value=\"201404051000\"/>", "");
    }

    /** An antibiotic keeps the organism and the analysis it belongs to, and what is said of them. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void theNamesRoundAResultStandAboveIt(String version) throws Exception {
        String organism = "<value xsi:type=\"CD\" code=\"E1\" displayName=\"Escherichia coli\"/>";
        List<String> lines = lines(
                version,
                0,
                analysis(
                        "culture",
                        note("analysis note")
                                + THIRD
                                + sub(
                                        "organism",
                                        note("organism note")
                                                + organism
                                                + sub("antibiotic", FIRST + result("9", RANGE)))));
        assertEquals(
                List.of(
                        "# 03.04.2014 | VERI",
                        "1 culture",
                        "+ Analüüsi märkus: analysis note",
                        "2 organism: Escherichia coli",
                        "+ Analüüsi märkus: organism note",
                        "# 01.04.2014 | VERI",
                        "1 culture",
                        "+ Analüüsi märkus: analysis note",
                        "2 organism",
                        "+ Analüüsi märkus: organism note",
                        "3 antibiotic: 9 (!), mmol/L, 3.5 - 7.5"),
                lines.stream().map(String::strip).toList());
    }

    /** The result that stands under another day is still compared with the reference of its analysis, and marked. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aResultKeepsTheReferenceOfItsAnalysis(String version) throws Exception {
        String inner = "<entryRelationship typeCode=\"REFR\"><observation classCode=\"OBS\" moodCode=\"EVN\">"
                + "<code code=\"R\" displayName=\"%1$s\"/><value xsi:type=\"PQ\" value=\"%2$s\" unit=\"mmol/L\"/>%3$s"
                + "</observation></entryRelationship>";
        String deeper = "<entryRelationship typeCode=\"REFR\"><observation classCode=\"OBS\" moodCode=\"EVN\">"
                + "<code code=\"ANA\" codeSystem=\"1.3.6.1.4.1.28284.6.2.2.5.1\"/>"
                + inner.formatted("esimene", "5", FIRST) + inner.formatted("teine", "9", THIRD) + RANGE
                + "</observation></entryRelationship>";
        List<String> lines = lines(version, 0, analysis("main", THIRD + deeper));
        assertEquals(
                List.of(
                        "# 03.04.2014 | VERI",
                        "1 main: teine: 9 (!), mmol/L, 3.5 - 7.5",
                        "# 01.04.2014 | VERI",
                        "1 main: esimene: 5, mmol/L, 3.5 - 7.5"),
                lines);
    }

    /** In another group a name has nothing that is said of its own result, but what is said of all below it. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void whatIsSaidOfAResultStaysWithIt(String version) throws Exception {
        String said = note("tulemuse märkus")
                + "<interpretationCode><originalText>tõlgendus</originalText></interpretationCode>";
        String other = sub("other", FIRST + result("2", ""));
        boolean old = version.equals("8.0");
        List<String> own = List.of(
                old ? "+ tõlgendus" : "+ Tulemuse tõlgendus: tõlgendus",
                (old ? "+ Märkus: " : "+ Tulemuse märkus: ") + "tulemuse märkus");
        List<String> name = List.of("1 main", "+ Analüüsi märkus: analüüs");
        var expected =
                new ArrayList<>(List.of("# 03.04.2014 | VERI", "1 main: 1, mmol/L", "+ Analüüsi märkus: analüüs"));
        expected.addAll(own);
        expected.add("# 01.04.2014 | VERI");
        expected.addAll(name);
        expected.add("2 other: 2, mmol/L");
        assertEquals(
                expected, lines(version, 0, analysis("main", note("analüüs") + THIRD + result("1", said) + other)));
        // Without a result it is said of all below, in each group. Whether the text is the result nobody can say, so
        // the analysis has a group of its own with the words in the place of a result.
        String only = result("1", said).replaceFirst("<value [^>]*/>", "");
        String fifth = sub("late", FIRST.replace("20140401", "20140405") + result("3", ""));
        expected.clear();
        for (var group : List.of(
                List.of("05.04.2014", "2 late: 3, mmol/L"),
                List.of("03.04.2014"),
                List.of("01.04.2014", "2 other: 2, mmol/L"))) {
            expected.add("# " + group.get(0) + " | VERI");
            expected.add(group.size() == 1 ? "1 main: " + StrictParts.Words.EST.part : "1 main");
            expected.add("+ Analüüsi märkus: analüüs");
            expected.addAll(own);
            expected.addAll(group.subList(1, group.size()));
        }
        assertEquals(expected, lines(version, 1, analysis("main", note("analüüs") + THIRD + only + other + fifth)));
    }

    /** A cancelled analysis stays one in every group, also above a result of another sample. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aStatusStaysWithTheName(String version) throws Exception {
        String subs = sub("first", FIRST + result("1", "")) + sub("third", result("2", ""));
        List<String> lines = lines(version, 0, analysis("panel", "aborted", THIRD + subs));
        List<String> names =
                lines.stream().filter(line -> line.startsWith("1 ")).toList();
        assertEquals(2, names.size(), lines.toString());
        assertTrue(names.get(0).startsWith("1 panel: "), lines.toString());
        assertEquals(names.get(0), names.get(1));
    }

    private static final List<String> CASES = List.of(
            "values",
            "text",
            "levels",
            "groups",
            "bounds",
            "unit-apart",
            "statuses",
            "several-results",
            "nested",
            "note-both",
            "result-not-given",
            "own-days-differ",
            "material-names",
            "unit-first");

    /** Whatever samples the results have: together the groups hold each one that the table of one day has, once. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void theGroupsHoldEveryResultOnce(String version) throws Exception {
        String[] many = {FIRST, THIRD, sample("201404030800", "U", "Uriin"), ""};
        for (String name : CASES) {
            byte[] cda = LabTskViewTest.document(version, name);
            var one = table(sampled(cda, new String[] {FIRST}));
            for (int turn = 0; turn < many.length; turn++) {
                String[] samples = new String[many.length];
                for (int i = 0; i < many.length; i++) samples[i] = many[(i + turn) % many.length];
                var groups = table(sampled(cda, samples));
                String at = version + " " + name + " " + turn;
                assertEquals(results(one), results(groups), at);
                assertEquals(remarks(one), remarks(groups), at);
            }
        }
    }

    /** The document with a sample at every analysis, sub-analysis and result, by turns. */
    private static byte[] sampled(byte[] cda, String[] samples) {
        String text = LabTskViewTest.string(cda);
        int start = text.indexOf("<entry ");
        int[] n = {0};
        String entries = Pattern.compile("<(?:procedure|observation) classCode=\"[A-Z]+\" moodCode=\"EVN\">")
                .matcher(text.substring(start).replaceAll("(?s)<ext:specimen>.*?</ext:specimen>", ""))
                .replaceAll(found -> found.group() + samples[n[0]++ % samples.length]);
        return LabTskViewTest.bytes(text.substring(0, start) + entries);
    }

    private static List<LabTable.Row> table(byte[] cda) {
        var rendered = CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS);
        List<LabTable.Row> rows = new ArrayList<>();
        for (var block : LabTskTable.strict(Jsoup.parse(rendered.html())))
            for (var group : block.groups()) rows.addAll(group.rows());
        return rows;
    }

    /** Each result with its mark, unit and reference; the row it stands in may differ. */
    private static List<String> results(List<LabTable.Row> rows) {
        List<String> out = new ArrayList<>();
        for (var row : rows)
            if (row.shape() != 0)
                for (var result : row.results())
                    if (!result.value().isBlank())
                        out.add(row.level() + " " + result + " " + row.unit() + " " + row.reference());
        return out.stream().sorted().toList();
    }

    private static TreeSet<String> remarks(List<LabTable.Row> rows) {
        var out = new TreeSet<String>();
        for (var row : rows) if (row.shape() == 0) out.add(row.name());
        return out;
    }
}
