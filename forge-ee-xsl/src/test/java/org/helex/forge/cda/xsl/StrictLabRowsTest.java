package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Stream;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Element;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;
import org.junit.jupiter.params.provider.ValueSource;

/**
 * HTML policy rules 26, 28 and 29: which row and which date a lab result stands under, in the older tables with a column
 * for each day and in the shared table that has a group for each.
 */
class StrictLabRowsTest {
    private static final String WORDS = "[ei saa töödelda]";
    private static final String ONE = "20200401", TWO = "20200403";

    /** The tables with a row for each analysis and parameter. */
    static Stream<String> grids() {
        return StrictUnitsTest.grids();
    }

    /** Those that go by the sample. */
    static Stream<String> samples() {
        return grids().filter(e -> e.startsWith("5."));
    }

    /** One entry of each kind that draws the shared table. */
    static Stream<String> shared() {
        return Stream.of("8.0/epikriis.xsl", "8.1/epikriis.xsl", "8.1/ambulatoorne.xsl", "9.0/paevaravi.xsl");
    }

    private static String sample(String day) {
        return day == null
                ? ""
                : "<ext:specimen><ext:productOf><ext:process><ext:effectiveTime value=\"" + day
                        + "\"/></ext:process></ext:productOf></ext:specimen>";
    }

    private static String time(String day) {
        return day == null ? "" : "<effectiveTime value=\"" + day + "\"/>";
    }

    private static String code(String code, String name) {
        return "<code" + (code == null ? "" : " code=\"" + code + "\"")
                + (name == null ? "" : " displayName=\"" + name + "\"") + "/>";
    }

    /** An analysis of this day, with its sample of the same. */
    private static String analysis(String code, String name, String day, String... parts) {
        return entry(code(code, name), time(day), sample(day), parts);
    }

    private static String entry(String code, String time, String sample, String... parts) {
        return "<entry><procedure>" + code + time + sample + String.join("", parts) + "</procedure></entry>";
    }

    /** A parameter with its reference, its result and what else it has. */
    private static String part(String code, String reference, String value, String... more) {
        return "<entryRelationship><observation>" + code + String.join("", more)
                + (value == null
                        ? ""
                        : "<entryRelationship><observation>" + value + "</observation></entryRelationship>")
                + (reference == null
                        ? ""
                        : "<referenceRange><observationRange>" + reference + "</observationRange></referenceRange>")
                + "</observation></entryRelationship>";
    }

    /** An analysis within another one. */
    private static String inside(String code, String content) {
        return "<entryRelationship><procedure>" + code + content + "</procedure></entryRelationship>";
    }

    private static String value(String number, String unit) {
        return "<value value=\"" + number + "\"" + (unit == null ? "" : " unit=\"" + unit + "\"") + "/>";
    }

    private static String range(String low, String high, String unit) {
        return "<value" + (unit == null ? "" : " unit=\"" + unit + "\"") + "><low value=\"" + low
                + "\" inclusive=\"true\"/><high value=\"" + high + "\" inclusive=\"true\"/></value>";
    }

    private static final String OWN = code("ANA", "Analüüs");

    private static org.jsoup.nodes.Document page(String entry, String... entries) throws Exception {
        byte[] cda = StrictOwnResultTest.document(entry, entry.matches("[45].*|[67].*") ? 5 : 9, analysis -> {
            Element first = analysis.closest("entry");
            first.after(String.join("", entries));
            first.remove();
        });
        return Jsoup.parse(
                CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html());
    }

    /** The rows of the older table, each cell but the first between bars, and the lines after it. */
    private static List<String> rows(String entry, String... entries) throws Exception {
        var page = page(entry, entries);
        Element table = null;
        for (Element t : page.select("table"))
            if (t.select("table").size() == 1 && t.text().contains("Referentsväärtus ja ühik")) table = t;
        var rows = new ArrayList<String>();
        for (Element row : table.select("tr")) {
            List<String> cells = row.select("> td").stream().map(Element::text).toList();
            if (cells.size() > 3 && !String.join("", cells).isBlank())
                rows.add(String.join(" | ", cells.subList(1, cells.size()))
                        .replace(" (!)", "")
                        .strip());
        }
        for (Element line = table.nextElementSibling();
                line != null && line.normalName().equals("p");
                line = line.nextElementSibling()) rows.add(line.text());
        return rows;
    }

    /** The lines of the shared table and those after it. */
    private static List<String> groups(String entry, String... entries) throws Exception {
        var page = page(entry, entries);
        Element table = page.select("table").stream()
                .filter(t -> t.select("table").size() == 1 && t.text().contains("Kinnitamise aeg"))
                .findFirst()
                .orElseThrow();
        var lines = new ArrayList<String>();
        for (Element row : table.select("tbody tr"))
            if (row.selectFirst("th") != null) lines.add(row.text());
            else {
                List<String> cells =
                        row.select("> td").stream().map(Element::text).toList();
                lines.add(cells.get(0).replaceAll("[\\s\\u00A0]+", " ").strip()
                        + (cells.get(1).isEmpty() ? "" : " " + cells.get(1)));
            }
        for (Element line = table.nextElementSibling();
                line != null && line.normalName().equals("p");
                line = line.nextElementSibling()) lines.add(line.text());
        return lines;
    }

    @ParameterizedTest
    @MethodSource("grids")
    void anAnalysisWithAResultOfItsOwnAlsoHasARowForEachParameter(String entry) throws Exception {
        for (String[] ranges : new String[][] {{"100", "500"}, {"100", "600"}}) {
            var rows = rows(
                    entry,
                    analysis(
                            "A",
                            "Paneel",
                            ONE,
                            part(OWN, range("100", "500", "U/L"), value("700", "U/L")),
                            part(code("X1", "Üks"), range(ranges[0], ranges[1], "U/L"), value("300", "U/L")),
                            part(code("X2", "Kaks"), null, value("450", "U/L"))));
            assertEquals(3, rows.size(), entry + rows);
            assertTrue(rows.contains("Paneel |  | 100 - 500 U/L | 700"), entry + rows);
            assertTrue(rows.contains("Paneel | Üks | " + ranges[0] + " - " + ranges[1] + " U/L | 300"), entry + rows);
            assertTrue(rows.contains("Paneel | Kaks |  | 450 U/L"), entry + rows);
        }
    }

    /** Also when it has no code, and when the first analysis of the code has parameters alone. */
    @ParameterizedTest
    @MethodSource("grids")
    void aResultWithoutAParameterHasTheRowOfItsAnalysis(String entry) throws Exception {
        var rows = rows(
                entry,
                analysis("A", "Paneel", ONE, part(code("X1", "Üks"), null, value("300", null))),
                analysis("A", "Paneel", TWO, part(code(null, null), null, value("700", null))));
        assertEquals(2, rows.size(), entry + rows);
        assertTrue(rows.contains("Paneel | Üks |  | 300 |"), entry + rows);
        assertTrue(rows.contains("Paneel |  |  |  | 700"), entry + rows);
    }

    @ParameterizedTest
    @MethodSource("grids")
    void eachNameOfACodeHasItsRows(String entry) throws Exception {
        String reference = range("1", "9", "g/L");
        var rows = rows(
                entry,
                analysis("A", "Naatrium", ONE, part(OWN, reference, value("2", "g/L"))),
                analysis("A", "Kaalium", TWO, part(OWN, reference, value("3", "g/L"))),
                analysis("A", " naatrium", TWO, part(OWN, reference, value("4", "g/L"))),
                analysis(
                        "B",
                        "Paneel",
                        ONE,
                        part(code("P", "üks"), reference, value("5", "g/L")),
                        part(code("P", "kaks"), reference, value("6", "g/L"))));
        assertEquals(4, rows.size(), entry + rows);
        assertTrue(rows.stream().anyMatch(r -> r.equalsIgnoreCase("Naatrium |  | 1 - 9 g/L | 2 | 4")), entry + rows);
        assertTrue(rows.contains("Kaalium |  | 1 - 9 g/L |  | 3"), entry + rows);
        assertTrue(rows.contains("Paneel | üks | 1 - 9 g/L | 5 |"), entry + rows);
        assertTrue(rows.contains("Paneel | kaks | 1 - 9 g/L | 6 |"), entry + rows);
    }

    /** Two names at once, or none where the code has one elsewhere: the words stand for the name, beside the result. */
    @ParameterizedTest
    @MethodSource("grids")
    void aNameInDoubtIsNotGuessed(String entry) throws Exception {
        var rows = rows(
                entry,
                entry(
                        code("A", "Naatrium") + code("A", "Kaalium"),
                        time(ONE),
                        sample(ONE),
                        part(OWN, null, value("2", null))),
                analysis("B", "Paneel", ONE, part(code("P", "üks"), null, value("5", null))),
                analysis("B", "Paneel", ONE, part(code("P", null), null, value("6", null))),
                analysis("C", null, ONE, part(OWN, null, value("7", null))));
        assertEquals(4, rows.size(), entry + rows);
        assertTrue(rows.contains(WORDS + " |  |  | 2"), entry + rows);
        assertTrue(rows.contains("Paneel | üks |  | 5"), entry + rows);
        assertTrue(rows.contains("Paneel | " + WORDS + " |  | 6"), entry + rows);
        // As published: no other name to take it for.
        assertTrue(rows.contains("|  |  | 7"), entry + rows);
    }

    /** The parameter of one analysis is not drawn beside the reference that another one has for it. */
    @ParameterizedTest
    @MethodSource("grids")
    void aParameterOfTwoAnalysesHasNoRowWithTheReferenceOfTheOther(String entry) throws Exception {
        String parameter = code("P", "osa");
        var rows = rows(
                entry,
                analysis("A", "Veri", ONE, part(parameter, range("1", "2", "g/L"), value("1.5", "g/L"))),
                analysis("B", "Uriin", ONE, part(parameter, range("7", "9", "g/L"), value("8", "g/L"))),
                analysis("C", "Liikvor", ONE, part(parameter, range("3", "4", "g/L"), null)));
        assertTrue(rows.contains("Veri | osa | 1 - 2 g/L | 1.5"), entry + rows);
        assertTrue(rows.contains("Uriin | osa | 7 - 9 g/L | 8"), entry + rows);
        assertTrue(rows.stream().noneMatch(r -> r.startsWith("Liikvor | osa | 1")), entry + rows);
        assertEquals(entry.startsWith("4.") ? 2 : 3, rows.size(), entry + rows);
    }

    @ParameterizedTest
    @MethodSource("grids")
    void theUnitStandsAfterTheNumberWhereverTheRowShowsNone(String entry) throws Exception {
        String text = "<value xsi:type=\"ED\">norm</value>";
        for (String reference : new String[] {null, range("1", "9", null), text}) {
            var rows = rows(entry, analysis("A", "Naatrium", ONE, part(OWN, reference, value("5", "g/L"))));
            assertEquals(1, rows.size(), entry + rows);
            assertTrue(rows.get(0).matches("Naatrium \\|  \\| .*\\| 5 g/L.*"), entry + rows);
        }
        // The bounds alone have it: the same reference as one that has it on the value, so one row.
        var rows = rows(
                entry,
                analysis(
                        "A",
                        "Naatrium",
                        ONE,
                        part(
                                OWN,
                                "<value><low value=\"1\" unit=\"g/L\" inclusive=\"true\"/><high value=\"9\" unit=\"g/L\""
                                        + " inclusive=\"true\"/></value>",
                                value("5", "g/L"))),
                analysis("A", "Naatrium", TWO, part(OWN, range("1", "9", "g/L"), value("6", "g/L"))));
        assertEquals(List.of("Naatrium |  | 1 - 9 | 5 g/L | 6 g/L"), rows, entry);
        // The unit in a value of its own, before a number that has none.
        assertEquals(
                List.of("Naatrium |  |  | 700 g/L"),
                rows(
                        entry,
                        analysis("A", "Naatrium", ONE, part(OWN, null, "<value unit=\"g/L\"/>" + value("700", null)))),
                entry);
    }

    /** The answers of all versions but the first do the same, in a table that has the result before the reference. */
    @ParameterizedTest
    @ValueSource(
            strings = {
                "5.0/vastusSaatekirjale.xsl",
                "5.1/vastusSaatekirjale.xsl",
                "5.2/vastusSaatekirjale.xsl",
                "6.0/vastusSaatekirjale.xsl",
                "7.0/vastusSaatekirjale.xsl"
            })
    void anAnswerShowsTheUnitThatItsReferenceHasNot(String entry) throws Exception {
        for (String reference : new String[] {null, range("100", "900", null)}) {
            String text = page(entry, analysis("A", "Naatrium", ONE, part(OWN, reference, value("777", "g/L"))))
                    .text();
            assertTrue(text.contains("777 g/L"), entry + " " + reference + ": " + text);
        }
        String text = page(entry, analysis("A", "Naatrium", ONE, part(OWN, range("1", "9", "g/L"), value("777", "%"))))
                .text();
        assertTrue(text.contains("777 % [võrdlemata: erinev ühik]") && text.contains("1 - 9 g/L"), entry + text);
    }

    /** The unit of a reference that gives way is not on the page, so the result has its own, also when they are the same. */
    @ParameterizedTest
    @ValueSource(
            strings = {
                "4.0/epikriis.xsl",
                "5.2/epikriis.xsl",
                "7.0/epikriis.xsl",
                "5.0/vastusSaatekirjale.xsl",
                "5.2/vastusSaatekirjale.xsl",
                "6.0/vastusSaatekirjale.xsl",
                "7.0/vastusSaatekirjale.xsl"
            })
    void aResultKeepsItsUnitWhenItsReferenceGivesWay(String entry) throws Exception {
        String one = range("100", "500", "g/L"), other = range("600", "700", "g/L");
        String mixed = one.replace("</value>", "3 - 9</value>");
        for (String reference : new String[] {
            one + "</observationRange></referenceRange><referenceRange><observationRange>" + other, one + other, mixed
        }) {
            String text = page(entry, analysis("A", "Naatrium", ONE, part(OWN, reference, value("444", "g/L"))))
                    .text();
            assertTrue(!text.contains("444") || text.contains("444 g/L"), entry + " " + reference + ": " + text);
            assertTrue(text.contains("444") || text.contains(WORDS), entry + " " + reference + ": " + text);
        }
    }

    /** A reference that gives way says nothing in the cell of a day without a result. */
    @ParameterizedTest
    @ValueSource(strings = {"5.2/epikriis.xsl", "7.0/epikriis.xsl"})
    void aDayWithoutAResultHasNoWords(String entry) throws Exception {
        String mixed = range("100", "500", "g/L").replace("</value>", "3 - 9</value>");
        var rows = rows(
                entry,
                analysis("A", "Naatrium", ONE, part(OWN, range("100", "500", "g/L"), value("444", "g/L"))),
                analysis("A", "Naatrium", TWO, part(OWN, mixed, value("445", "g/L"))));
        assertEquals(2, rows.size(), entry + rows);
        assertEquals("Naatrium |  | " + WORDS + " |  | " + WORDS, rows.get(1), entry);
    }

    /** What was withdrawn with all in it: no part of it reads as valid, in any spelling of the status. */
    @ParameterizedTest
    @MethodSource("shared")
    void theResultsBelowANullifiedAnalysisAreNullified(String entry) throws Exception {
        for (String status : new String[] {
            "nullified",
            " NULLIFIED ",
            "\u00a0nullified\u202f",
            "nullified\u200b",
            "nulli\u00adfied",
            "completed\"/><statusCode code=\"nullified"
        }) {
            String withdrawn = "<statusCode code=\"" + status + "\"/>";
            String parts = part(code("H", "Hemoglobiin"), range("1", "9", "g/L"), value("777", "g/L"))
                    + part(code("L", "Leukotsüüdid"), null, value("888", "g/L"));
            String other = analysis("B", "Kaalium", ONE, part(OWN, null, value("999", "g/L")));
            String text = String.join("\n", groups(entry, analysis("A", "Hemogramm", ONE, withdrawn, parts), other));
            assertFalse(text.contains("777") || text.contains("888"), entry + text);
            for (String name : new String[] {"Hemogramm", "Hemoglobiin", "Leukotsüüdid"})
                assertTrue(text.contains(name + " tühistatud"), entry + text);
            // The word is no value, so it has no mark (product owner, 2026-12-24).
            assertFalse(text.contains("tühistatud (!)"), entry + text);
            assertTrue(text.contains("999"), entry + text);
            // A level deeper, beside a reference that the value is outside of.
            String deeper =
                    inside(code("S", "Osa"), withdrawn + part(OWN, range("1", "9", "g/L"), null, value("777", "g/L")));
            text = String.join(
                    "\n", groups(entry, analysis("A", "Hemogramm", ONE, inside(code("H", "Hemoglobiin"), deeper))));
            assertTrue(text.contains("Osa tühistatud"), entry + text);
            assertFalse(text.contains("777") || text.contains("tühistatud (!)"), entry + text);
            // One parameter of an analysis that holds: only it.
            text = String.join(
                    "\n",
                    groups(
                            entry,
                            analysis(
                                    "A",
                                    "Hemogramm",
                                    ONE,
                                    part(code("H", "Hemoglobiin"), null, value("777", "g/L"), withdrawn),
                                    part(code("L", "Leukotsüüdid"), null, value("888", "g/L")))));
            assertFalse(text.contains("777"), entry + text);
            assertTrue(text.contains("Hemoglobiin tühistatud") && text.contains("888"), entry + text);
            // A result that is nullified itself has no row that says so, and has the words.
            text = String.join(
                    "\n",
                    groups(
                            entry,
                            analysis(
                                    "A",
                                    "Hemogramm",
                                    ONE,
                                    part(code("H", "Hemoglobiin"), null, withdrawn + value("777", "g/L")))));
            assertFalse(text.contains("777"), entry + text);
            assertTrue(text.contains(WORDS), entry + text);
        }
    }

    /**
     * A number beside a reference that is a text without one is not compared: no mark, and the words say so (product
     * owner, 2026-12-24). The page marks each of them. A result in words stays as on the page. StrictUncomparedTest has
     * the other pairs.
     */
    @ParameterizedTest
    @MethodSource("shared")
    void aNumberBesideAReferenceInWordsIsNotCompared(String entry) throws Exception {
        for (String reference : List.of(
                "<value xsi:type=\"ST\">negatiivne</value>", "<value xsi:type=\"ST\">vanusest sõltuv</value>")) {
            for (var one : java.util.Map.of(
                            value("4.0", "g/L"),
                            "4.0",
                            "<value xsi:type=\"ST\">4.0</value>",
                            "4.0",
                            "<value xsi:type=\"ST\">&lt;5</value>",
                            "<5",
                            "<value><high value=\"5\" inclusive=\"true\"/></value>",
                            "<=5")
                    .entrySet()) assertUncompared(entry, reference, one.getKey(), one.getValue());
            for (String words : List.of(
                    "<value xsi:type=\"ST\">positiivne</value>",
                    "<value xsi:type=\"CD\" code=\"P\" displayName=\"positiivne\"/>")) {
                String text = own(entry, reference, words);
                assertTrue(text.contains("Naatrium positiivne (!)"), entry + reference + text);
            }
        }
        String same = "<value xsi:type=\"ST\">negatiivne</value>";
        String text = own(entry, same, same);
        assertFalse(text.contains("(!)") || text.contains("[võrdlemata"), entry + text);
        // A code whose name has a digit stays as on the page: "tase 1" can be more than a word.
        text = own(entry, "<value xsi:type=\"CD\" code=\"N\" displayName=\"tase 1\"/>", value("4.0", "g/L"));
        assertTrue(text.contains("Naatrium 4.0 (!)"), entry + text);
    }

    /** A reference in words stands beside its result, whatever type it has: the page shows it only with the type ED. */
    @ParameterizedTest
    @MethodSource("shared")
    void aReferenceInWordsIsShown(String entry) throws Exception {
        for (String type : List.of("ST", "ED"))
            for (String result : List.of(value("4.0", "g/L"), "<value xsi:type=\"ST\">positiivne</value>")) {
                String words = "<value xsi:type=\"" + type + "\">vanusest sõltuv</value>";
                String text = page(entry, analysis("A", "Naatrium", ONE, part(OWN, words, result)))
                        .text();
                assertEquals(1, text.split("vanusest sõltuv", -1).length - 1, entry + type + text);
            }
    }

    /**
     * Bounds as a result beside two bounds: one that can be inside or outside is shown and not compared (product owner,
     * 2026-12-24). One that is wholly inside or outside is compared, also when it has one end alone.
     */
    @ParameterizedTest
    @MethodSource("shared")
    void boundsBesideTwoBoundsAreShown(String entry) throws Exception {
        String reference = range("100", "200", null);
        assertUncompared(entry, reference, "<value><high value=\"150\" inclusive=\"true\"/></value>", "<=150");
        assertUncompared(entry, reference, "<value><low value=\"150\"/><high value=\"250\"/></value>", "<250 >150");
        String inside = own(entry, reference, "<value><low value=\"120\"/><high value=\"150\"/></value>");
        assertTrue(inside.contains("Naatrium <150 >120"), entry + inside);
        assertFalse(inside.contains("(!)") || inside.contains("[võrdlemata"), entry + inside);
        String outside = own(entry, reference, "<value><low value=\"300\"/><high value=\"400\"/></value>");
        assertTrue(outside.contains("Naatrium <400 >300 (!)"), entry + outside);
        for (String[] open : new String[][] {{"high", "5", "<=5"}, {"low", "300", ">=300"}}) {
            outside = own(
                    entry, reference, "<value><" + open[0] + " value=\"" + open[1] + "\" inclusive=\"true\"/></value>");
            assertTrue(outside.contains("Naatrium " + open[2] + " (!)"), entry + outside);
        }
        // An end without a value is none (HTML policy rule 24): this one ends below the reference, wherever it begins.
        outside = own(entry, reference, "<value><low nullFlavor=\"UNK\"/><high value=\"5\"/></value>");
        assertTrue(outside.contains("Naatrium <5 (!)"), entry + outside);
        // A bound that is no plain number, or an empty one, still gives way.
        for (String bounds : List.of(
                "<low value=\"2e1\"/><high value=\"250\"/>",
                "<high value=\"2e1\"/>",
                "<low value=\"\"/><high value=\"5\"/>")) {
            String unread = own(entry, reference, "<value>" + bounds + "</value>");
            assertTrue(unread.contains("Naatrium " + WORDS), entry + bounds + unread);
        }
    }

    private static void assertUncompared(String entry, String reference, String result, String shown) throws Exception {
        String text = own(entry, reference, result);
        assertTrue(text.contains("Naatrium " + shown + " [võrdlemata]"), entry + reference + result + text);
        assertFalse(text.contains("(!)"), entry + reference + result + text);
    }

    /** The groups of a page with this result of an analysis of its own alone. */
    private static String own(String entry, String reference, String result) throws Exception {
        return String.join("\n", groups(entry, analysis("A", "Naatrium", ONE, part(OWN, reference, result))));
    }

    /**
     * An analysis that is only ordered says so in place of its value. The word is no value, so it has no mark, also when
     * the value that it hides is outside its reference (product owner, 2026-12-24).
     */
    @ParameterizedTest
    @MethodSource("shared")
    void anOrderedAnalysisHasNoMark(String entry) throws Exception {
        String ordered = "<statusCode code=\"active\"/>", outside = range("1", "9", "g/L"), value = value("777", "g/L");
        String deeper = code("S", "Osa") + ordered + part(OWN, outside, null, value);
        for (String analysis : List.of(
                analysis("A", "Osa", ONE, ordered, part(OWN, outside, value)),
                analysis("A", "Hemogramm", ONE, part(code("S", "Osa"), outside, value, ordered)),
                // Two results, which one row could not show: the word can be read whatever they are.
                analysis("A", "Hemogramm", ONE, part(code("S", "Osa"), outside, value + value("778", "g/L"), ordered)),
                analysis("A", "Hemogramm", ONE, inside(code("H", "Hemoglobiin"), inside(deeper, ""))))) {
            String text = String.join("\n", groups(entry, analysis));
            assertTrue(text.contains("Osa tellitud"), entry + text);
            assertFalse(text.contains("777") || text.contains("778") || text.contains("(!)"), entry + text);
        }
    }

    /** The interpretation of a withdrawn result, as "anaemia", is withdrawn too; a remark may say why, and stays. */
    @ParameterizedTest
    @MethodSource("shared")
    void theInterpretationOfAWithdrawnAnalysisSaysSo(String entry) throws Exception {
        String remarks = "<text>MARKUS</text>",
                meaning = "<interpretationCode><originalText>ANEEMIA</originalText></interpretationCode>";
        String told = remarks + meaning + value("777", "g/L");
        String own = remarks.replace("MARKUS", "PROTSEDUUR");
        String label = entry.startsWith("8.0") ? "" : "Tulemuse tõlgendus: ";
        for (String status : List.of("nullified", "completed", "aborted")) {
            boolean withdrawn = status.equals("nullified");
            String said = "<statusCode code=\"" + status + "\"/>";
            for (String analysis : List.of(
                    analysis("A", "Hemogramm", ONE, said, own, part(code("H", "Hemoglobiin"), null, told)),
                    analysis("A", "Hemogramm", ONE, part(code("H", "Hemoglobiin"), null, told, said)))) {
                String text = page(entry, analysis).text();
                assertEquals(!withdrawn, text.contains("ANEEMIA"), entry + status + text);
                assertTrue(text.contains(label + (withdrawn ? "tühistatud" : "ANEEMIA")), entry + status + text);
                assertTrue(text.contains("MARKUS"), entry + status + text);
                if (withdrawn) assertFalse(text.contains("777 g/L"), entry + text);
            }
        }
    }

    /** A result that was broken off by its own status says so in place of its value, as its analysis would; others stay. */
    @ParameterizedTest
    @MethodSource("shared")
    void aResultThatWasBrokenOffSaysSo(String entry) throws Exception {
        String reference = range("1", "5", "g/L");
        for (String status :
                List.of("aborted", "completed aborted", "completed", "cancelled aborted", "aborted cancelled")) {
            // What one of them cancels does not hold, whatever the other says.
            boolean cancelled = status.contains("cancelled"), broken = !cancelled && status.endsWith("aborted");
            // Two are not allowed; the older tables read both, and a stopped result must not read as a finished one.
            String said = "<statusCode code=\"" + status.replace(" ", "\"/><statusCode code=\"") + "\"/>";
            for (String analysis : List.of(
                    analysis("A", "Hemogramm", ONE, part(OWN, reference, said + value("777", "g/L"))),
                    analysis(
                            "A",
                            "Hemogramm",
                            ONE,
                            part(code("H", "Hemoglobiin"), reference, said + value("777", "g/L"))),
                    analysis("A", "Hemogramm", ONE, part(code("H", "Hemoglobiin"), null, said + value("777", "g/L"))),
                    analysis(
                            "A",
                            "Hemogramm",
                            ONE,
                            inside(
                                    code("H", "Hemoglobiin"),
                                    inside(
                                            code("S", "Osa"),
                                            part(OWN, reference, null, said + value("777", "g/L"))))))) {
                String text = page(entry, analysis, analysis("B", "Naatrium", ONE, part(OWN, null, value("666", null))))
                        .text();
                assertEquals(broken, text.contains("katkestatud"), entry + status + text);
                assertFalse(text.contains("katkestatud (!)"), entry + status + text);
                assertEquals(!broken && !cancelled, text.matches("(?s).*777( \\(!\\))? g/L.*"), entry + status + text);
                assertEquals(cancelled, text.contains("[ei saa töödelda]"), entry + status + text);
                assertTrue(text.contains("666"), entry + text);
            }
        }
    }

    /** The own reference of a result has the last word, also when it is a text that nobody can compare with. */
    @ParameterizedTest
    @MethodSource("shared")
    void anUncertainReferenceOfItsOwnIsNotPassedOver(String entry) throws Exception {
        String round = range("100", "200", null), text = "<value xsi:type=\"ED\">100 - 200</value>";
        for (String outer : List.of(round, text))
            for (String result : List.of("5", "150")) {
                String own = "<referenceRange><observationRange><value xsi:type=\"ED\">kuni 9</value>"
                        + "</observationRange></referenceRange>";
                String analysis = analysis("A", "Naatrium", ONE, part(OWN, outer, value(result, null) + own));
                String page = page(entry, analysis).text();
                assertTrue(page.contains(result + " [võrdlemata]"), entry + " " + outer + result + ": " + page);
                page = page(entry, analysis.replace("kuni 9", "negatiivne")).text();
                assertFalse(page.contains(result + " [võrdlemata]"), entry + " " + outer + result + ": " + page);
            }
    }

    /** The tables that mark a result; those of the certificates have the comparison of the shared one. */
    static Stream<String> comparing() {
        return Stream.concat(StrictUnitsTest.tables().filter(e -> e.compareTo("6") < 0), shared());
    }

    /** What a reference written as text means is read when it is certain, and else nothing is compared with it. */
    @ParameterizedTest
    @MethodSource("comparing")
    void aReferenceWrittenAsTextIsReadWhenItIsCertain(String entry) throws Exception {
        String inside = "", outside = " (!)", not = " [võrdlemata]";
        String ratio = "<value xsi:type=\"RTO\"><numerator value=\"1\"/><denominator value=\"80\"/></value>";
        String[][] cases = {
            {"3.5 - 7.5", "5.0", inside},
            {"3.5 - 7.5", "9.5", outside},
            {"3.5 - 7.5", "3.5", inside},
            {"3.5 - 7.5", "7.5", inside},
            {"3.5 - 7.5", "3.4", outside},
            {"3.5 - 7.5", "T9.5", outside},
            {"3.5 - 7.5", "T5,0", inside},
            {"3.5 - 7.5", "T&lt;5", not},
            {"3.5 - 7.5", "Tnegatiivne", not},
            {"3,5–7,5", "5.0", inside},
            {" 3.5 ..\u00A07.5 ", "8", outside},
            {"-7.5 - -3.5", "-5", inside},
            {"-7.5 - -3.5", "5", outside},
            {"0,125 - 1", "0.1", outside},
            {"alla 5.0", "4.8", inside},
            {"alla 5.0", "5.0", outside},
            {"alla 5.0", "5.6", outside},
            {"Alla 5,0", "4.8", inside},
            {"ALLA 5,0", "5.0", outside},
            {"&lt; 5,0", "4.8", inside},
            {"&lt;5,0", "5.0", outside},
            {"&lt; 5,0", "5.6", outside},
            {"&lt;= 5.0", "5.0", inside},
            {"≤5", "5.1", outside},
            {"üle 60", "60", outside},
            {"ÜLE 60", "61", inside},
            {"&gt; 60", "59", outside},
            {"&gt;=60", "60", inside},
            {"≥ 60", "59.9", outside},
            {"N: 4,1-9,4", "5.0", not},
            {"82..98 (18a ..)", "5.0", not},
            {"20 %", "5.0", not},
            {"120-170 g/L", "5.0", not},
            {"kuni 5", "5.0", not},
            {"7.5 - 3.5", "5.0", not},
            {"alla5", "5.0", not},
            {"1,234 - 2", "5.0", not},
            {"alla 1,234", "5.0", not},
            {"3.5 - 7.5 - 9", "5.0", not},
            {"5", "5.0", not},
            {"&lt; 40", ratio, not},
            {"40 - 80", ratio, not},
        };
        var analyses = new String[cases.length];
        for (int i = 0; i < cases.length; i++) {
            String said = cases[i][1];
            analyses[i] = analysis(
                    "A" + i,
                    "Nimi" + i,
                    ONE,
                    part(
                            OWN,
                            "<value xsi:type=\"ED\">" + cases[i][0] + "</value>",
                            said.startsWith("T")
                                    ? "<value xsi:type=\"ED\">" + said.substring(1) + "</value>"
                                    : said.startsWith("<") ? said : value(said, null)));
        }
        var rows = page(entry, analyses).select("tr").stream()
                .filter(row -> row.select("tr").size() == 1)
                .map(row -> row.select("> td").stream().map(Element::text).toList())
                .toList();
        var wrong = new ArrayList<String>();
        for (int i = 0; i < cases.length; i++) {
            String name = "Nimi" + i, said = cases[i][1].startsWith("<") ? "1:80" : cases[i][1].replaceFirst("^T", "");
            var row = rows.stream()
                    .filter(cells -> cells.stream().anyMatch(c -> c.strip().endsWith(name)))
                    .findFirst()
                    .orElse(List.of());
            String result = Jsoup.parse(said).text() + cases[i][2];
            String reference = Jsoup.parse(cases[i][0]).text().strip();
            if (!row.contains(result) || row.stream().noneMatch(c -> c.strip().equals(reference)))
                wrong.add(reference + " | " + result + " reads " + row);
        }
        assertEquals(List.of(), wrong, entry);
    }

    /** The reference is its value; a text beside that can say something else, as in a published sample. */
    @ParameterizedTest
    @MethodSource("comparing")
    void aTextBesideTheReferenceIsNotCompared(String entry) throws Exception {
        String reference = range("25", "125", "mmol/d");
        String text = page(
                        entry,
                        analysis(
                                "A",
                                "Naatrium",
                                ONE,
                                part(OWN, reference, value("130", "mmol/d"))
                                        .replace(
                                                "<observationRange>", "<observationRange><text>&lt;=150 ng/mL</text>")),
                        analysis(
                                "B",
                                "Kaalium",
                                ONE,
                                part(OWN, reference, value("100", "mmol/d"))
                                        .replace("<observationRange>", "<observationRange><text>&lt;=90 ng/mL</text>")))
                .text();
        assertTrue(text.contains("130 (!)"), entry + text);
        assertTrue(text.contains("100") && !text.contains("100 (!)") && !text.contains("[võrdlemata"), entry + text);
    }

    /** A document entry with two analyses is against the format, and the table could write one below the other. */
    @ParameterizedTest
    @MethodSource("grids")
    void anEntryWithTwoAnalysesIsNotDrawn(String entry) throws Exception {
        String one = analysis("A", "Naatrium", ONE, part(OWN, null, value("777", null)));
        String two = analysis("B", "Kaalium", ONE, part(OWN, null, value("888", null)));
        assertEquals(2, rows(entry, one, two).size(), entry);
        String both = one.replace("</entry>", "") + two.replace("<entry>", "");
        var refusal = assertThrows(CdaXmlException.class, () -> page(entry, both), entry);
        assertEquals("UNSAFE_FIDELITY", refusal.getMessage());
    }

    /** Units that cannot be read give way to the words, also where they make the key of a row; the next row stays. */
    @ParameterizedTest
    @MethodSource("grids")
    void unitsThatCannotBeReadGiveWay(String entry) throws Exception {
        String two = "<value><low value=\"1\" unit=\"g/L\"/><high value=\"9\" unit=\"mmol/L\"/></value>";
        for (String[] one : new String[][] {
            {two, value("5", "g/L")},
            {range("1", "9", "g/L"), two},
            {range("1", "9", "g/L"), "<value xsi:type=\"ED\">5</value><value unit=\"g/L\"/><value unit=\"mmol/L\"/>"}
        }) {
            String rows = String.valueOf(rows(
                    entry,
                    analysis("A", "Naatrium", ONE, part(OWN, one[0], one[1])),
                    analysis("B", "Kaalium", ONE, part(OWN, null, value("7", null)))));
            assertTrue(rows.contains(WORDS) && rows.contains("Kaalium |  |  | 7"), entry + one[0] + one[1] + rows);
        }
    }

    private static final String MATERIAL = "<specimen><specimenRole><specimenPlayingEntity>" + code("S", "Veri")
            + "</specimenPlayingEntity></specimenRole></specimen>";

    /** A result without a place stands after the table with its name, not its material, and the others keep theirs. */
    @ParameterizedTest
    @MethodSource("grids")
    void aResultWithoutADateIsNamedAfterTheTable(String entry) throws Exception {
        assertEquals(
                List.of("Naatrium |  |  | 2", "Kaalium: " + WORDS, "Paneel: osa: " + WORDS),
                rows(
                                entry,
                                analysis("A", "Naatrium", ONE, part(OWN, null, value("2", null))),
                                analysis("B", "Kaalium", null, MATERIAL, part(OWN, null, value("3", null))),
                                analysis("C", "Paneel", ONE, part(code("P", "osa"), null, null, value("4", null))))
                        .stream()
                        .filter(r -> !r.startsWith("Paneel |") && !r.startsWith("Kaalium |"))
                        .toList(),
                entry);
    }

    /** One part sampled on another day has the words for its date to be wrong; the others keep theirs. */
    @ParameterizedTest
    @MethodSource("samples")
    void aPartWithASampleOfAnotherDayHasTheWords(String entry) throws Exception {
        assertEquals(
                List.of("Paneel | kaks |  | " + WORDS, "Paneel | sama |  | 5", "Paneel | üks |  | 4"),
                rows(
                        entry,
                        analysis(
                                "A",
                                "Paneel",
                                ONE,
                                part(code("P1", "üks"), null, value("4", null)),
                                part(code("P2", "sama"), null, value("5", null), sample(ONE)),
                                part(code("P3", "kaks"), null, value("6", null), sample(TWO)))),
                entry);
        // Samples of two days on the analysis: the words in the columns of both, and none for another analysis.
        assertEquals(
                List.of("Naatrium |  |  | " + WORDS + " | " + WORDS, "Paneel |  |  | 7 |"),
                rows(
                        entry,
                        entry(
                                code("A", "Naatrium"),
                                time(ONE),
                                sample(ONE) + sample(TWO),
                                part(OWN, null, value("6", null))),
                        analysis("B", "Paneel", ONE, part(OWN, null, value("7", null)))),
                entry);
    }

    /** A sample that took a while has the column of its day, without an hour, when it began and ended on one day. */
    @ParameterizedTest
    @MethodSource("samples")
    void aSampleThatTookAWhileHasItsDay(String entry) throws Exception {
        String result = part(OWN, null, value("6", null)), code = code("A", "Naatrium");
        String fifth = time("20200405"), other = analysis("B", "Paneel", TWO, part(OWN, null, value("7", null)));
        String morning = took("202004010800", "202004011200");
        assertEquals(
                List.of("Naatrium |  |  | 6 |", "Paneel |  |  |  | 7"),
                rows(entry, entry(code, fifth, morning, result), other),
                entry);
        String heading = page(entry, entry(code, fifth, morning, result), other).text();
        assertTrue(heading.contains("(01.04.2020)") && heading.contains("(03.04.2020)"), entry + heading);
        for (String sample : List.of(
                took(ONE, TWO),
                took(ONE, "teadmata"),
                morning.replaceFirst("<ext:high[^>]*>", ""),
                morning.replaceFirst("<ext:low[^>]*>", ""))) {
            var rows = rows(entry, entry(code, fifth, sample, result), other);
            assertTrue(rows.contains("Naatrium: " + WORDS), entry + sample + rows);
            assertTrue(rows.contains("Paneel |  |  | 7"), entry + sample + rows);
            assertTrue(rows.stream().noneMatch(row -> row.contains("| 6")), entry + sample + rows);
        }
        // The same of one part, whose result does not take the day of the analysis.
        assertEquals(
                List.of("Paneel | kaks |  | " + WORDS, "Paneel | üks |  | 4"),
                rows(
                        entry,
                        analysis(
                                "A",
                                "Paneel",
                                ONE,
                                part(code("P1", "üks"), null, value("4", null)),
                                part(code("P2", "kaks"), null, value("6", null), took(ONE, TWO)))),
                entry);
    }

    private static final String FIRST = "Proovi kuupäev: 01.04.2020",
            THIRD = "Proovi kuupäev: 03.04.2020",
            UNKNOWN = "Proovi kuupäev: " + WORDS;

    /** Each result has the day of its nearest sample, else of the analysis, else of its own nearest time (rule 29). */
    @ParameterizedTest
    @MethodSource("shared")
    void eachResultStandsUnderItsOwnDay(String entry) throws Exception {
        String one = code("P1", "üks"), two = code("P2", "kaks"), panel = code("A", "Paneel");
        String r1 = value("1", null), r2 = value("2", null);
        String fifth = "Proovi kuupäev: 05.04.2020", none = "Proovi kuupäev: [ei ole märgitud]";
        String long1 = "<effectiveTime><low value=\"202004030800\"/><high value=\"202004031200\"/></effectiveTime>";
        String long2 = "<effectiveTime><low value=\"" + ONE + "\"/><high value=\"" + TWO + "\"/></effectiveTime>";
        String unended = "<effectiveTime><low value=\"" + ONE + "\"/></effectiveTime>";
        List<String> both = List.of("Paneel", "üks 1", "kaks 2");
        Object[][] cases = {
            // Every result has a sample of one day, or that of the analysis.
            {both(FIRST), entry(panel, "", "", part(one, null, r1, sample(ONE)), part(two, null, r2, sample(ONE)))},
            {both(FIRST), entry(panel, time(TWO), sample(ONE), part(one, null, r1), part(two, null, r2, time(TWO)))},
            {
                both(FIRST),
                entry(
                        panel,
                        time(TWO),
                        sample("202004010800") + sample("202004011200"),
                        part(one, null, r1),
                        part(two, null, r2))
            },
            // Of two days.
            {
                apart(THIRD, "kaks 2", FIRST, "üks 1"),
                entry(panel, "", "", part(one, null, r1, sample(ONE)), part(two, null, r2, sample(TWO)))
            },
            {
                apart(THIRD, "üks 1", FIRST, "kaks 2"),
                entry(panel, "", "", part(one, null, r1, sample(TWO)), part(two, null, r2, sample(ONE)))
            },
            {
                apart(THIRD, "kaks 2", FIRST, "üks 1"),
                entry(panel, "", sample(ONE), part(one, null, r1), part(two, null, r2, sample(TWO)))
            },
            {both(UNKNOWN), entry(panel, time(ONE), sample(ONE) + sample(TWO), part(one, null, r1), part(two, null, r2))
            },
            {
                apart(FIRST, "üks 1", UNKNOWN, "kaks 2"),
                entry(panel, "", sample(ONE), part(one, null, r1), part(two, null, r2, sample(ONE) + sample(TWO)))
            },
            // One without a sample is of the day of the analysis, else of its own, else of none.
            {both(FIRST), entry(panel, time(ONE), "", part(one, null, r1, sample(ONE)), part(two, null, r2, time(TWO)))
            },
            {
                apart(THIRD, "kaks 2", FIRST, "üks 1"),
                entry(panel, time(TWO), "", part(one, null, r1, sample(ONE)), part(two, null, r2))
            },
            {
                apart(FIRST, "üks 1", none, "kaks 2"),
                entry(panel, "", "", part(one, null, r1, sample(ONE)), part(two, null, r2))
            },
            {
                apart(THIRD, "kaks 2", FIRST, "üks 1"),
                entry(panel, "", "", part(one, null, r1, sample(ONE)), part(two, null, r2, time(TWO)))
            },
            // Without any sample.
            {both(FIRST), entry(panel, "", "", part(one, null, r1, time(ONE)), part(two, null, r2, time(ONE)))},
            {
                apart(THIRD, "kaks 2", FIRST, "üks 1"),
                entry(panel, "", "", part(one, null, r1, time(ONE)), part(two, null, r2, time(TWO)))
            },
            {
                apart(FIRST, "üks 1", none, "kaks 2"),
                entry(panel, "", "", part(one, null, r1, time(ONE)), part(two, null, r2))
            },
            {
                apart(FIRST, "üks 1", UNKNOWN, "kaks 2"),
                entry(panel, "", "", part(one, null, r1, time(ONE)), part(two, null, r2, long2))
            },
            {both(none), entry(panel, "", "", part(one, null, r1), part(two, null, r2))},
            // A part without a result gives no day to the others.
            {
                List.of(FIRST, "Paneel", "üks 1", "kaks"),
                entry(panel, "", "", part(one, null, r1, time(ONE)), part(two, null, null, time(TWO)))
            },
            {
                List.of(none, "Paneel", "üks 1", "kaks"),
                entry(panel, "", "", part(one, null, r1), part(two, null, null, time(TWO)))
            },
            // A time that took a while has a day when both its ends are of that day.
            {both(FIRST), entry(panel, time("20200405"), took(ONE, ONE), part(one, null, r1), part(two, null, r2))},
            {both(UNKNOWN), entry(panel, time("20200405"), took(ONE, TWO), part(one, null, r1), part(two, null, r2))},
            {
                both(UNKNOWN),
                entry(
                        panel,
                        time("20200405"),
                        took(ONE, ONE).replaceFirst("<ext:high[^>]*>", ""),
                        part(one, null, r1),
                        part(two, null, r2))
            },
            {both(THIRD), entry(panel, long1, "", part(one, null, r1), part(two, null, r2))},
            {both(THIRD), entry(panel, "", "", part(one, null, r1, long1), part(two, null, r2, long1))},
            {both(UNKNOWN), entry(panel, "", "", part(one, null, r1, unended), part(two, null, r2, unended))},
            {both(fifth), entry(panel, time("20200405"), "", part(one, null, r1, long2), part(two, null, r2))},
            // Nobody can tell the day when no calendar has it.
            {both(UNKNOWN), entry(panel, time(ONE), sample("20149999"), part(one, null, r1), part(two, null, r2))},
            {both(UNKNOWN), entry(panel, time("20140229"), "", part(one, null, r1), part(two, null, r2))},
            {
                both(UNKNOWN),
                entry(panel, time(ONE), took("20149999", "20149999"), part(one, null, r1), part(two, null, r2))
            },
            {both(FIRST), entry(panel, time("20149999"), sample(ONE), part(one, null, r1), part(two, null, r2))}
        };
        for (Object[] c : cases) assertEquals(c[0], groups(entry, (String) c[1]), entry + c[1]);
        // Those without a day hold one analysis alone and come last; the other analysis keeps its day.
        String half = entry(panel, "", "", part(one, null, r1, time(ONE)), part(two, null, r2));
        assertEquals(
                List.of(
                        THIRD,
                        "Naatrium 3",
                        FIRST,
                        "Paneel",
                        "üks 1",
                        "Teine",
                        "üks 1",
                        none,
                        "Paneel",
                        "kaks 2",
                        none,
                        "Teine",
                        "kaks 2"),
                groups(
                        entry,
                        half,
                        analysis("B", "Naatrium", TWO, part(OWN, null, value("3", null))),
                        half.replace("\"Paneel\"", "\"Teine\"")),
                entry);
    }

    private static List<String> both(String heading) {
        return List.of(heading, "Paneel", "üks 1", "kaks 2");
    }

    private static List<String> apart(String heading, String result, String other, String second) {
        return List.of(heading, "Paneel", result, other, "Paneel", second);
    }

    /** Two results of one parameter have one row, but not when their samples are of two days. */
    @ParameterizedTest
    @MethodSource("shared")
    void resultsOfTwoDaysDoNotShareARow(String entry) throws Exception {
        String of = "<entryRelationship><observation>", end = "</observation></entryRelationship>";
        String one = of + value("1", null) + sample(ONE) + end, two = of + value("2", null) + sample(TWO) + end;
        assertEquals(
                List.of(THIRD, "Naatrium 2", FIRST, "Naatrium 1"),
                groups(entry, analysis("A", "Naatrium", ONE, part(OWN, null, null, one, two))),
                entry);
        assertEquals(
                2,
                groups(entry, analysis("A", "Naatrium", ONE, part(OWN, null, null, one, one)))
                        .size(),
                entry);
    }

    /** At any depth, and each part below the names of what is round it, with what is said of the whole. */
    @ParameterizedTest
    @MethodSource("shared")
    void eachGroupOfAnAnalysisHasItsNamesItsStatusAndItsRemarks(String entry) throws Exception {
        String none = "Proovi kuupäev: [ei ole märgitud]", r1 = value("1", null), r2 = value("2", null);
        String panel = code("A", "Paneel"),
                s = "<entryRelationship><procedure>",
                e = "</procedure></entryRelationship>";
        // A part of one day with a result of another inside it.
        assertEquals(
                List.of(THIRD, "Paneel", "sees 1", FIRST, "Paneel", "väljas 2"),
                groups(
                        entry,
                        entry(
                                panel,
                                "",
                                "",
                                s + code("S", "sees") + time(ONE) + part(OWN, null, null, time(TWO), r1) + e,
                                s + code("V", "väljas") + time(ONE) + part(OWN, null, null, r2) + e)),
                entry);
        // An organism of the sample of the analysis, with an antibiotic that has another.
        String organism = s
                + code("O", "organism")
                + part(OWN, null, null, value("3", null))
                + s
                + code("AB", "ravim")
                + sample(ONE)
                + part(OWN, null, null, r1)
                + e
                + s
                + code("AC", "teine")
                + part(OWN, null, null, r2)
                + e
                + e;
        String whole = entry(panel, "", sample(TWO), "<text>märkus</text>", organism);
        List<String> lines = groups(entry, whole);
        // The published page of 8.0 leaves such a text out.
        assertEquals(2, lines.stream().filter(l -> l.endsWith("märkus")).count(), entry + lines);
        assertEquals(
                List.of(THIRD, "Paneel", "organism 3", "teine 2", FIRST, "Paneel", "organism", "ravim 1"),
                lines.stream().filter(l -> !l.endsWith("märkus")).toList(),
                entry);
        // A withdrawn analysis is so in each of its groups, with its results; one that was stopped keeps what it has.
        for (String status : List.of("nullified", "aborted")) {
            boolean withdrawn = status.equals("nullified");
            String said = withdrawn ? "Paneel tühistatud" : "Paneel katkestatud";
            String ended = entry(
                    panel,
                    "<statusCode code=\"" + status + "\"/>",
                    "",
                    part(code("P1", "üks"), null, r1, sample(ONE)),
                    part(code("P2", "kaks"), null, r2, sample(TWO)),
                    part(code("P3", "kolm"), null, value("4", null)));
            String mark = "tühistatud";
            assertEquals(
                    List.of(
                            THIRD,
                            said,
                            "kaks " + (withdrawn ? mark : "2"),
                            FIRST,
                            said,
                            "üks " + (withdrawn ? mark : "1"),
                            none,
                            said,
                            "kolm " + (withdrawn ? mark : "4")),
                    groups(entry, ended),
                    entry + status);
        }
        // What is said of the whole stands in both; a reference without a result stays on the page, and so do the words
        // for the result that its text stands for.
        String held = entry(
                panel,
                "",
                "",
                part(OWN, range("1", "5", "g/L"), null, "<text>ühine</text>"),
                part(code("P1", "üks"), null, r1, sample(ONE)),
                part(code("P2", "kaks"), null, r2, sample(TWO)));
        lines = groups(entry, held);
        assertEquals(
                List.of("Paneel", "Paneel " + WORDS),
                lines.stream().filter(l -> l.startsWith("Paneel")).toList(),
                entry + lines);
        assertEquals(2, lines.stream().filter(l -> l.contains("ühine")).count(), entry + lines);
        assertEquals(2, page(entry, held).text().split("1 - 5").length, entry);
    }

    private static String took(String from, String to) {
        return sample(ONE)
                .replace(
                        "<ext:effectiveTime value=\"" + ONE + "\"/>",
                        "<ext:effectiveTime><ext:low value=\"" + from + "\"/><ext:high value=\"" + to
                                + "\"/></ext:effectiveTime>");
    }

    /** The published page looks for results in the analyses of a section alone. */
    @ParameterizedTest
    @MethodSource("shared")
    void aResultInNoAnalysisIsNamedAfterTheTable(String entry) throws Exception {
        assertEquals(
                List.of(FIRST, "Naatrium 3", "Kaalium: Kalium: " + WORDS, WORDS),
                groups(
                        entry,
                        analysis("B", "Naatrium", ONE, part(OWN, null, value("3", null))),
                        "<entry><observation>" + code("K", "Kaalium") + code("K", "Kalium") + value("4", null)
                                + "</observation></entry>",
                        "<entry><organizer><component><observation>" + value("5", null)
                                + "</observation></component></organizer></entry>"),
                entry);
    }

    /** Neither one on a procedure, nor one in a section inside, nor one of a third level on the analysis itself. */
    @ParameterizedTest
    @MethodSource("shared")
    void noResultIsLostWithoutASign(String entry) throws Exception {
        String on = code("K", "Kaalium") + value("4", null),
                good = analysis("B", "Naatrium", ONE, part(OWN, null, value("3", null)));
        String inside = "<component><section><code code=\"ANA\"/><entry><observation>" + on
                + "</observation></entry></section></component>";
        for (String lost : List.of(
                "<entry><organizer><component><procedure>" + on + "</procedure></component></organizer></entry>",
                inside))
            assertEquals(List.of(FIRST, "Naatrium 3", "Kaalium: " + WORDS), groups(entry, good, lost), entry + lost);
        // Such an analysis has a row with the words, as for an observation that no row reads.
        List<String> shown =
                groups(entry, analysis("A", "Paneel", ONE, "<value xsi:type=\"PQ\" value=\"4\" unit=\"mmol/L\"/>"));
        assertEquals("Paneel " + WORDS, shown.get(shown.size() - 1), entry + shown);
    }

    /** A single result whose observation has a name of its own is not that of its analysis. */
    @ParameterizedTest
    @MethodSource("shared")
    void theNameOfAResultStandsBesideThatOfItsAnalysis(String entry) throws Exception {
        String deeper = "<entryRelationship><observation>" + code("DX", "suhkur") + value("92", null)
                + "</observation></entryRelationship>";
        assertEquals(
                List.of(FIRST, "Paneel", "osa: suhkur 92"),
                groups(entry, analysis("A", "Paneel", ONE, part(code("P", "osa"), null, null, deeper))),
                entry);
        // The same below an analysis within the analysis.
        String within = "<entryRelationship><procedure>" + code("S", "alla")
                + part(code("P", "osa"), null, null, value("91", null)) + "</procedure></entryRelationship>";
        assertEquals(
                List.of(FIRST, "Paneel", "alla: osa 91"), groups(entry, analysis("A", "Paneel", ONE, within)), entry);
    }

    /**
     * A reference of the result that only says that it is not known does not hide the one at its parameter or its
     * analysis: the row is the same as without it (product owner, 2026-12-24).
     */
    @ParameterizedTest
    @MethodSource("shared")
    void anUnknownReferenceHidesNoneAboveIt(String entry) throws Exception {
        String unknown = above("<value xsi:type=\"IVL_PQ\" nullFlavor=\"UNK\"/>");
        for (String reference : List.of(
                "<text>100 - 200</text>",
                "<text>kuni 5</text>",
                "<text>vt markust</text>",
                "<value nullFlavor=\"UNK\"/><text>100 - 200</text>",
                "<value xsi:type=\"ED\">100 - 200</value>",
                range("100", "200", "g/L")))
            for (String number : List.of("50.11", "150"))
                for (boolean parameter : new boolean[] {true, false}) {
                    String without = below(entry, parameter, number, "", reference);
                    String with = below(entry, parameter, number, unknown, reference);
                    String where = entry + reference + number + parameter;
                    assertEquals(without, with, where);
                    String shown = Jsoup.parse(reference).text();
                    assertTrue(with.contains(shown.isEmpty() ? "100 - 200" : shown), where + with);
                    // A text beside the value of a reference is a remark, which no result is compared with.
                    assertEquals(
                            number.equals("50.11") && !reference.contains("<text>"),
                            with.contains("(!)"),
                            where + with);
                }
    }

    /** A remark where the reference of the result stands does not hide the text beside an unknown one at its parameter. */
    @ParameterizedTest
    @MethodSource("shared")
    void aRemarkDoesNotHideTheTextOfAnUnknownReference(String entry) throws Exception {
        String row = below(
                entry, true, "150", above("<text>eakas</text>"), "<value nullFlavor=\"UNK\"/><text>100 - 200</text>");
        assertTrue(row.contains("100 - 200") && row.contains("eakas"), entry + row);
    }

    private static String above(String reference) {
        return "<referenceRange><observationRange>" + reference + "</observationRange></referenceRange>";
    }

    /** The row of the shared table for this result, with a reference of its own and one at what is above it. */
    private static String below(String entry, boolean parameter, String number, String own, String reference)
            throws Exception {
        return page(
                        entry,
                        analysis(
                                "A",
                                "Paneel",
                                "20200403",
                                "<entryRelationship><observation>"
                                        + (parameter ? code("P", "Naatrium") : code("ANA", ""))
                                        + "<entryRelationship><observation>" + code("ANA", "")
                                        + value(number, "g/L") + own + "</observation></entryRelationship>"
                                        + above(reference) + "</observation></entryRelationship>"))
                .select("tr:not(:has(tr)):contains(" + number + ")")
                .text();
    }
}
