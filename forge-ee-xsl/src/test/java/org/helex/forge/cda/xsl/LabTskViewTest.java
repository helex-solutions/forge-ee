package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Set;
import java.util.TreeSet;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.ValueSource;
import tools.jackson.databind.ObjectMapper;

/**
 * The laboratory table of the state of health description, 8.0 to 9.0 ({@code strict/labs-tsk.xsl}), against the table
 * the published page's script draws in Chrome ({@code strict-labs-tsk/baseline}). A case reads as the page, or its test
 * writes out what the page shows and what ours shows. The 9.0 cases stand for 8.1 and 8.2, whose file is the same.
 */
class LabTskViewTest {
    private static final List<String> VERSIONS = List.of("8.0", "9.0");
    /** The cases that read as the page in both versions. */
    private static final List<String> SAME = List.of(
            "values",
            "groups",
            "bounds",
            "length-250",
            // An analysis without a sample date, whose own day is not that of the analysis below it.
            "own-day-first",
            "own-day-second",
            "material-codes");

    /** The cases a test below reads. */
    private static final List<String> OTHER = List.of(
            "text",
            "sample-dates",
            "sample-day-in-two-groups",
            "own-days-differ",
            "two-specimens",
            "result-not-given",
            "note-main",
            "note-sub",
            "note-both",
            "statuses",
            "several-results",
            "long-words",
            "long-run",
            "long-lines",
            "material-names",
            "number-at-bound",
            "levels",
            "nested",
            "two-values",
            "coded-normal",
            "less-than-in-attribute",
            "refused-short-date",
            "unit-first",
            "unit-apart",
            "refused-markup-in-result");

    private static Path path(String name) throws Exception {
        return Path.of(LabTskViewTest.class
                        .getResource("/org/helex/forge/cda/xsl/strict-labs-tsk")
                        .toURI())
                .resolve(name);
    }

    static byte[] document(String version, String name) throws Exception {
        return Files.readAllBytes(path("cases/" + version + "/" + name + ".xml"));
    }

    private static List<LabTable.Block> baseline(String name) throws Exception {
        return LabTskTable.published(
                new ObjectMapper().readTree(path("baseline/" + name + ".json").toFile()));
    }

    private static Document page(byte[] cda) {
        return Jsoup.parse(
                CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html());
    }

    private static List<String> published(String version, String name) throws Exception {
        return LabTskTable.lines(baseline("case__" + version + "_" + name));
    }

    private static List<String> strict(String version, String name) throws Exception {
        return LabTskTable.lines(LabTskTable.strict(page(document(version, name))));
    }

    @Test
    void theSameTableAsThePage() throws Exception {
        for (String version : VERSIONS) {
            for (String name : SAME) {
                // One of its analyses has no time at all, where the page writes nothing.
                if (name.equals("groups")) {
                    List<String> lines = LabTskTable.lines(baseline("case__" + version + "_" + name)).stream()
                            .map(line -> line.replaceFirst("^# +\\|", "# [ei ole märgitud] |"))
                            .toList();
                    assertEquals(
                            1,
                            lines.stream()
                                    .filter(line -> line.contains("märgitud"))
                                    .count());
                    assertEquals(lines, strict(version, name));
                    continue;
                }
                String difference = LabTable.difference(
                        baseline("case__" + version + "_" + name), LabTskTable.strict(page(document(version, name))));
                // The published page leaves out the unit of a reference whose result has none.
                if (name.equals("values")) {
                    String row = "Row[level=1, shape=2, name=interval-high-only, results=[Result[value=<0.5,"
                            + " abnormal=false, bold=false]], unit=null, reference=<1%s, time=null]";
                    assertEquals(
                            "group 0 row 9\n expected " + row.formatted("") + "\n actual   " + row.formatted(" mmol/L"),
                            difference);
                    continue;
                }
                assertNull(difference, version + " " + name);
            }
        }
        assertNull(LabTable.difference(
                baseline("case__9.0_less-than-in-attribute"),
                LabTskTable.strict(page(document("9.0", "less-than-in-attribute")))));
        assertNull(LabTable.difference(
                baseline("case__9.0_coded-normal"), LabTskTable.strict(page(document("9.0", "coded-normal")))));
    }

    /**
     * The published sample: its one text of more than 250 characters is whole here. The unit of a reference stands beside
     * it where the document writes it otherwise than that of the result, and a value that only gives the unit is no
     * second, empty result.
     */
    @ParameterizedTest
    @CsvSource({"8.0,8.0", "8.2,8.1", "8.2,8.2", "8.2,9.0"})
    void thePublishedSampleReadsAsThePageButForFourLines(String sample, String version) throws Exception {
        byte[] cda = StrictEvidence.naming(
                Files.readAllBytes(path("../strict-pages/cases/" + sample + "/CDA_TSK_KM_1.xml")
                        .normalize()),
                version + "/tsk.xsl");
        Document page = page(cda);
        List<String> wanted = LabTskTable.lines(baseline("sample__" + sample + "_CDA_TSK_KM_1"));
        List<String> actual = LabTskTable.lines(LabTskTable.strict(page));
        assertEquals(wanted.size(), actual.size());
        int whole = 0, units = 0, diagnostic = 0;
        for (int i = 0; i < wanted.size(); i++) {
            if (wanted.get(i).equals(actual.get(i))) continue;
            if (wanted.get(i).equals("2 B-WBC: 7.95, 10^9/L, 4.0 - 10.0")) {
                assertEquals("2 B-WBC: 7.95, 10^9/L, 4.0 - 10.0 10*9/L", actual.get(i));
                units++;
                continue;
            }
            // The range has the code A: it is diagnostic, not normal.
            if (wanted.get(i).startsWith("1 fS,fP-Gluc: 7.68, ")) {
                assertEquals(wanted.get(i).replace("7.68", "7.68 [võrdlemata]"), actual.get(i));
                diagnostic++;
                continue;
            }
            if (wanted.get(i).equals("2 Glükoos: 28; , mmol/L, 0,28-44,4")) {
                assertEquals("2 Glükoos: 28, mmol/L, 0,28-44,4", actual.get(i));
                units++;
                continue;
            }
            String cut = wanted.get(i);
            assertTrue(cut.endsWith("..."), cut + "\n" + actual.get(i));
            assertTrue(actual.get(i).startsWith(cut.substring(0, cut.length() - 3)), actual.get(i));
            whole++;
        }
        assertEquals(1, whole);
        assertEquals(2, units);
        assertEquals(1, diagnostic);

        // The table stands where the page has it.
        List<String> headings = page.select("h2").eachText();
        int at = headings.indexOf("Laboratoorsed uuringud");
        assertEquals("Diagnoosid", headings.get(at - 1), headings.toString());
        assertEquals(1, LabTskTable.tables(page).size());
    }

    /** Product owner, 2026-12-22: each result under the date of its own sample. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void eachResultStandsUnderItsOwnSampleDate(String version) throws Exception {
        // The page puts the sample of 3 April under 1 April, and 3 April is nowhere.
        assertEquals(
                List.of(
                        "# 01.04.2014 | VERI",
                        "1 sampled on the first: 1, mmol/L",
                        "1 sampled on the third: 2, mmol/L"),
                published(version, "sample-dates"));
        assertEquals(
                List.of(
                        "# 03.04.2014 | VERI",
                        "1 sampled on the third: 2, mmol/L",
                        "# 01.04.2014 | VERI",
                        "1 sampled on the first: 1, mmol/L"),
                strict(version, "sample-dates"));
        // It parts one day's samples when the laboratory worked on two.
        assertEquals(
                List.of(
                        "# 01.04.2014 | VERI",
                        "1 analysed on the sixth: 2, mmol/L",
                        "# 01.04.2014 | VERI",
                        "1 analysed on the fifth: 1, mmol/L"),
                published(version, "sample-day-in-two-groups"));
        assertEquals(
                List.of(
                        "# 01.04.2014 | VERI",
                        "1 analysed on the fifth: 1, mmol/L",
                        "1 analysed on the sixth: 2, mmol/L"),
                strict(version, "sample-day-in-two-groups"));
    }

    /** The page groups by the last time below an analysis and heads the group with the first analysis' own. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void noResultStandsUnderTheDateOfAnother(String version) throws Exception {
        String first = "# 01.04.2014 | VERI";
        assertEquals(
                List.of(first, "1 own day", "2 below: 1, mmol/L", "1 other day", "2 below: 1, mmol/L"),
                published(version, "own-days-differ"));
        assertEquals(
                List.of(
                        "# 02.04.2014 | VERI",
                        "1 other day",
                        "2 below: 1, mmol/L",
                        first,
                        "1 own day",
                        "2 below: 1, mmol/L"),
                strict(version, "own-days-differ"));
        assertEquals(
                List.of(first, "1 sampled twice: 1, mmol/L", "1 sampled on the third: 2, mmol/L"),
                published(version, "two-specimens"));
    }

    /** HTML policy rule 12: a mark alone would call a missing result abnormal. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aResultThatIsNotGivenHasNoMark(String version) throws Exception {
        var table =
                LabTskTable.tables(page(document(version, "result-not-given"))).getFirst();
        var rows = table.select("tr:contains(mmol/L)");
        assertEquals(2, rows.size());
        for (var row : rows) {
            assertEquals("[ei ole märgitud]", row.child(1).text(), row.text());
            assertEquals("3.5 - 7.5", row.child(3).text());
        }
        assertEquals(0, table.select(":containsOwn((!))").size());
    }

    /** Product owner, 2026-12-22: each note once, at its own analysis, in 8.0 too. */
    @ParameterizedTest
    @CsvSource({"note-main,true,false", "note-sub,false,true", "note-both,true,true"})
    void eachNoteStandsOnceAtItsOwnAnalysis(String name, boolean main, boolean sub) throws Exception {
        String label = "+ Analüüsi märkus: ";
        for (String version : VERSIONS) {
            // 8.0 shows no note; later the main note stands under every analysis below it, and theirs are nowhere.
            String repeated = main && version.equals("9.0") ? label + "main note" : null;
            assertEquals(
                    noted(repeated, repeated, repeated), published(version, name), "the page, " + version + " " + name);
            assertEquals(
                    noted(
                            main ? label + "main note" : null,
                            sub ? label + "sub note" : null,
                            sub ? label + "subsub note" : null),
                    strict(version, name),
                    version + " " + name);
        }
    }

    private static List<String> noted(String main, String sub, String subsub) {
        return java.util.stream.Stream.of(
                        "# 16.05.2014 | VERI", "1 main", main, "2 sub: 1, mmol/L", sub, "3 subsub: 2, mmol/L", subsub)
                .filter(java.util.Objects::nonNull)
                .toList();
    }

    /** Product owner, 2026-12-16: a status in place of "undefined", marked by the rule the page has at its third level. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aStatusIsNamed(String version) throws Exception {
        assertEquals(
                List.of(
                        "# 16.05.2014 | VERI",
                        "1 main cancelled: undefined (!), mmol/L",
                        "1 main ordered: undefined (!), mmol/L, 3.5 - 7.5",
                        "1 main void: undefined (!), mmol/L, 3.5 - 7.5",
                        "1 panel",
                        "2 sub cancelled: undefined (!), mmol/L",
                        "2 sub void: undefined (!), mmol/L, 3.5 - 7.5"),
                published(version, "statuses"));
        assertEquals(
                List.of(
                        "# 16.05.2014 | VERI",
                        "1 main cancelled: katkestatud, mmol/L",
                        "1 main ordered: tellitud, mmol/L, 3.5 - 7.5",
                        "1 main void: tühistatud, mmol/L, 3.5 - 7.5",
                        "1 panel",
                        "2 sub cancelled: katkestatud, mmol/L",
                        "2 sub void: tühistatud, mmol/L, 3.5 - 7.5"),
                strict(version, "statuses"));
    }

    /** Product owner, 2026-12-24: the word for what was stopped is no value, so it has no mark on either description. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aStoppedResultHasNoMark(String version) throws Exception {
        String statuses = string(document(version, "statuses"));
        assertTrue(statuses.contains("<statusCode code=\"active\"/>"));
        assertTrue(words(bytes(statuses), 0).contains("1 main ordered: tellitud, mmol/L, 3.5 - 7.5"));
        var lines = words(bytes(statuses.replace("code=\"active\"", "code=\"aborted\"")), 0);
        assertTrue(lines.contains("1 main ordered: katkestatud, mmol/L, 3.5 - 7.5"), lines + "");
        // By its own status, in an analysis that was finished.
        String results = string(document(version, "several-results"));
        lines = words(
                bytes(results.replaceFirst(
                        "(<value [^>]*value=\"9\")",
                        java.util.regex.Matcher.quoteReplacement("<statusCode code=\"aborted\"/>") + "$1")),
                0);
        assertTrue(lines.contains("1 two answers: katkestatud, mmol/L, 3.5 - 7.5"), lines + "");
    }

    /** Product owner, 2026-12-16: every result of an analysis, where the page shows the first alone. */
    @ParameterizedTest
    @CsvSource({"8.0,Märkus", "9.0,Tulemuse märkus"})
    void everyResultOfAnAnalysisIsShown(String version, String remark) throws Exception {
        var first =
                List.of("# 16.05.2014 | VERI", "1 two answers: 4, mmol/L, 3.5 - 7.5", "+ " + remark + ": first remark");
        assertEquals(first, published(version, "several-results"));
        var both = new java.util.ArrayList<>(first);
        both.add("1 two answers: 9 (!), mmol/L, 3.5 - 7.5");
        both.add("+ " + remark + ": second remark");
        assertEquals(both, strict(version, "several-results"));
    }

    /**
     * Product owner, 2026-12-22: a long text is whole. The page cuts it after 250 characters. A place to break stands
     * only inside a run of more than 40 characters, and adds none.
     */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aLongTextIsWhole(String version) throws Exception {
        String words =
                "Kasv puudub kõikidel söötmetel. ".repeat(10).substring(0, 300).strip();
        var run = new StringBuilder();
        for (int i = 0; i < 300; i++) run.append((char) ('A' + i % 26));
        var numbered = new java.util.ArrayList<String>();
        for (int i = 1; i <= 18; i++) numbered.add("rida %02d tekstiga".formatted(i));
        String lines = String.join(" ", numbered);
        String label = version.equals("8.0") ? "+ " : "+ Tulemuse tõlgendus: ";

        assertLong(version, "long-words", words, List.of("1 words: ", label), 0);
        assertLong(version, "long-lines", lines, List.of("1 lines: ", label), 0);
        assertLong(version, "long-run", run.toString(), List.of("1 run: ", label, "2 sub: ", "3 subsub: "), 7);
        // At the limit the page shows the whole text, and so do we: SAME has the case.
        assertEquals(
                "1 250 characters: " + run.substring(0, 250),
                published(version, "length-250").get(1));
    }

    private static void assertLong(String version, String name, String text, List<String> starts, int breaks)
            throws Exception {
        List<String> page = published(version, name), ours = strict(version, name);
        assertEquals(starts.size() + 1, page.size());
        assertEquals(starts.size() + 1, ours.size());
        for (int i = 0; i < starts.size(); i++) {
            // The page counts the white space of its copy, which breaks and indents a long line, so it cuts text with
            // spaces before its 250th character.
            String cut = page.get(i + 1);
            assertTrue(cut.startsWith(starts.get(i)) && cut.endsWith("..."), cut);
            cut = cut.substring(starts.get(i).length(), cut.length() - 3);
            assertTrue(cut.length() <= 250 && text.startsWith(cut), "the page, " + name + ": " + cut);
            if (!text.contains(" ")) assertEquals(250, cut.length());
            assertEquals(starts.get(i) + text, ours.get(i + 1), name);
        }
        Document strict = page(document(version, name));
        for (var cell : LabTskTable.tables(strict).getFirst().select("td"))
            if (cell.text().contains(text))
                assertEquals(breaks, cell.select("wbr").size(), name);
    }

    /** Product owner, 2026-12-22: two materials under one code are two groups; the page names the first for both. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void eachResultStandsUnderItsOwnMaterial(String version) throws Exception {
        assertEquals(
                List.of("# 16.05.2014 | VERI", "1 from blood: 1, mmol/L", "1 from urine: 2, mmol/L"),
                published(version, "material-names"));
        assertEquals(
                List.of(
                        "# 16.05.2014 | URIIN",
                        "1 from urine: 2, mmol/L",
                        "# 16.05.2014 | VERI",
                        "1 from blood: 1, mmol/L"),
                strict(version, "material-names"));
    }

    /** Product owner, 2026-12-16: 3.50 is at a bound of 3.5; the page compares the two as text. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aResultAtABoundIsComparedAsANumber(String version) throws Exception {
        assertEquals(
                "1 two decimals: 3.50 (!), mmol/L, 3.5 - 7.5",
                published(version, "number-at-bound").get(1));
        assertEquals(
                "1 two decimals: 3.50, mmol/L, 3.5 - 7.5",
                strict(version, "number-at-bound").get(1));
    }

    /** Product owner, 2026-12-22, as in labs-8.0.xsl: two defects of the 8.0 script that 8.1 corrected. */
    @Test
    void theDefectsOf80ThatItsNextVersionCorrected() throws Exception {
        assertEquals(
                "1 coded: negatiivne (!), negatiivne",
                published("8.0", "coded-normal").get(1));
        assertEquals(
                "1 coded: negatiivne, negatiivne", strict("8.0", "coded-normal").get(1));
        assertEquals(List.of("not drawn"), published("8.0", "less-than-in-attribute"));
        assertEquals(List.of("# 16.05.2014 | VERI", "1 coded: alla <5"), strict("8.0", "less-than-in-attribute"));
    }

    /**
     * Product owner, 2026-12-22: results of one analysis have a row each when their units or references differ, when
     * their remarks differ, or beside a result of the analysis itself. A result without a unit takes no other's.
     * Each is compared with its own reference. The page compares with the first one, or with none, and shows one remark.
     */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aResultOneLevelDeeperHasTheRowItNeeds(String version) throws Exception {
        String label = version.equals("8.0") ? "+ Märkus: " : "+ Tulemuse märkus: ";
        assertEquals(
                List.of(
                        "# 16.05.2014 | VERI",
                        "1 panel",
                        "2 sees: 9 (!); 5; 2 (!), mmol/L, 3.5 - 7.5",
                        "1 main",
                        "2 sub: 9 (!); 5, mmol/L, 3.5 - 7.5",
                        "1 main",
                        "2 sub",
                        "3 subsub: 9 (!), mmol/L, 3.5 - 7.5",
                        "1 single: 9, mmol/L, 3.5 - 7.5",
                        "1 own ranges: 9; 5; 2, mmol/L, 3.5 - 7.5",
                        "1 one range: 9; 9, mmol/L, 3.5 - 7.5",
                        "1 two units: 9; 9, mmol/L",
                        "1 one without unit: 9; 8, mmol/L",
                        "1 two remarks: 1; 2, mmol/L",
                        label + "esimene",
                        "1 one remark: 1; 2, mmol/L",
                        label + "ainus",
                        "1 nothing own: 1; 2, mmol/L",
                        "1 own and deeper: 4, mmol/L, 3.5 - 7.5",
                        "1 reference deeper: 9, mmol/L, 3.5 - 7.5"),
                published(version, "nested"));
        assertEquals(
                List.of(
                        "# 16.05.2014 | VERI",
                        "1 panel",
                        "2 sees: Tulemus: 9 (!), mmol/L, 3.5 - 7.5",
                        "2 sees: Tulemus: 5 (!), mmol/L, 6 - 8",
                        "2 sees: Tulemus: 2, mmol/L, 1 - 3",
                        "1 main",
                        "2 sub: Tulemus: 9 (!), mmol/L, 3.5 - 7.5",
                        "2 sub: Tulemus: 5 (!), mmol/L, 6 - 8",
                        "1 main",
                        "2 sub",
                        "3 subsub: Tulemus: 9 (!), mmol/L, 3.5 - 7.5",
                        "3 subsub: Tulemus: 5 (!), mmol/L, 6 - 8",
                        "1 single: Tulemus: 9 (!), mmol/L, 3.5 - 7.5",
                        "1 own ranges: Tulemus: 9 (!), mmol/L, 3.5 - 7.5",
                        "1 own ranges: Tulemus: 5 (!), mmol/L, 6 - 8",
                        "1 own ranges: Tulemus: 2, mmol/L, 1 - 3",
                        "1 one range: Tulemus: 9 (!), mmol/L, 3.5 - 7.5",
                        "1 one range: Tulemus: 9, mmol/L",
                        "1 two units: Tulemus: 9, mmol/L",
                        "1 two units: Tulemus: 9, g/L",
                        "1 one without unit: Tulemus: 9, mmol/L",
                        "1 one without unit: Tulemus: 8",
                        "1 two remarks: Tulemus: 1, mmol/L",
                        label + "esimene",
                        "1 two remarks: Tulemus: 2, mmol/L",
                        label + "teine",
                        "1 one remark: Tulemus: 1, mmol/L",
                        label + "ainus",
                        "1 one remark: Tulemus: 2, mmol/L",
                        "1 nothing own: Tulemus: 1; 2, mmol/L",
                        "1 own and deeper: 4, mmol/L",
                        "1 own and deeper: Tulemus: 9 (!), mmol/L, 3.5 - 7.5",
                        "1 reference deeper: 9 (!), mmol/L, 3.5 - 7.5"),
                strict(version, "nested"));
        assertEquals(
                List.of("1 two values: 21.0, %"),
                published(version, "two-values").subList(1, 2));
        assertEquals(
                List.of("1 two values: 21.0", "1 two values: 7, %"),
                strict(version, "two-values").subList(1, 3));
    }

    /** The page compares a result of the third level with the reference of its analysis and does not show that one. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void theReferenceComparedWithIsShownAtTheThirdLevel(String version) throws Exception {
        assertEquals(
                published(version, "levels").stream()
                        .map(line -> line.equals("3 antibiotic one: resistentne (!)") ? line + ", tundlik" : line)
                        // Product owner, 2026-12-24: the word for a cancelled one has no mark.
                        .map(line -> line.replace("tühistatud (!)", "tühistatud"))
                        .toList(),
                strict(version, "levels"));
        assertTrue(published(version, "levels").contains("3 antibiotic one: resistentne (!)"));
    }

    /** A result written as text has its unit in a second value: that value is no result, whichever stands first. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aValueThatOnlyGivesTheUnitIsNoResult(String version) throws Exception {
        assertEquals(
                "2 sub, answer: 21.0; , %", published(version, "unit-apart").get(4));
        assertEquals(
                published(version, "unit-apart").stream()
                        .map(line -> line.replace("21.0; ,", "21.0,"))
                        .toList(),
                strict(version, "unit-apart"));
        // The page compares 21 % with a range in mmol/L.
        assertEquals(
                "1 unit first: 21.0 (!), %, 3.5 - 7.5",
                published(version, "unit-first").get(1));
        assertEquals(
                "1 unit first: 21.0 [võrdlemata: erinev ühik], %, 3.5 - 7.5 mmol/L",
                strict(version, "unit-first").get(1));
    }

    /** The page takes a no-break space out of a result, so that two numbers read as one: 1 2 as 12. */
    @Test
    void aNoBreakSpaceInAResultStays() throws Exception {
        assertNull(LabTable.difference(baseline("case__8.0_text"), LabTskTable.strict(page(document("8.0", "text")))));
        List<String> wanted = new java.util.ArrayList<>(published("9.0", "text"));
        int at = wanted.indexOf("1 nbspname: 12, gL");
        assertTrue(at >= 0, wanted.toString());
        wanted.set(at, "1 nbspname: 1 2, gL");
        // LabTable reads every white space alike.
        assertEquals(
                wanted,
                strict("9.0", "text").stream()
                        .map(l -> l.replace('\u00A0', ' '))
                        .toList());
    }

    /** A plain number written as text is compared with its range (product owner, 2026-12-22); the page compares none. */
    @ParameterizedTest
    @CsvSource(
            nullValues = "-",
            value = {
                "21.0,mmol/L,21.0 (!)",
                "5.0,mmol/L,5.0",
                "7.50,mmol/L,7.50",
                "7.51,mmol/L,7.51 (!)",
                "'9,5',mmol/L,'9,5 (!)'",
                "'5,0',mmol/L,'5,0'",
                "<5,mmol/L,<5 [võrdlemata]",
                "1 000,mmol/L,1 000 [võrdlemata]",
                "<5,g/L,<5 [võrdlemata: erinev ühik]",
                "neg,mmol/L,neg [võrdlemata]",
                "21.0,g/L,21.0 [võrdlemata: erinev ühik]"
            })
    void aNumberWrittenAsTextIsCompared(String text, String unit, String shown) throws Exception {
        for (String version : VERSIONS) {
            String reference = unit.equals("mmol/L") ? "3.5 - 7.5" : "3.5 - 7.5 mmol/L";
            assertEquals(
                    "1 unit first: " + shown + ", " + unit + ", " + reference,
                    LabTskTable.lines(LabTskTable.strict(page(changed(
                                    version,
                                    "unit-first",
                                    ">21.0<",
                                    ">" + text.replace("<", "&lt;") + "<",
                                    "unit=\"%\"",
                                    "unit=\"" + unit + "\""))))
                            .get(1),
                    version);
        }
    }

    /** The unit 1 beside a real one: 0.45 beside 40 - 50 % would read as 0.45 % (product owner, 2026-12-22). */
    @Test
    void aNumberWithTheUnitOneIsNotComparedWithAnotherUnit() throws Exception {
        for (String version : VERSIONS) {
            // The published samples give the unit beside a text; here the result is one number with its unit.
            byte[] number = changed(
                    version,
                    "unit-first",
                    "<value xsi:type=\"ED\">21.0</value>",
                    "",
                    "unit=\"%\"",
                    "value=\"21.0\" unit=\"1\"");
            assertEquals(
                    "1 unit first: 21.0 [võrdlemata: erinev ühik], 1, 3.5 - 7.5 mmol/L",
                    LabTskTable.lines(LabTskTable.strict(page(number))).get(1),
                    version);
        }
    }

    /** Nobody can say of which day a result is; one time of day more is the same day. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void anAnalysisWithSamplesOfTwoDaysHasTheWordsForItsDate(String version) throws Exception {
        List<String> parted = List.of(
                "# 03.04.2014 | VERI",
                "1 sampled on the third: 2, mmol/L",
                "# " + WORDS + " | VERI",
                "1 sampled twice: 1, mmol/L");
        assertEquals(parted, words(document(version, "two-specimens"), 1));
        // In the other order of the samples the page is the same.
        assertEquals(
                parted,
                words(
                        bytes(string(document(version, "two-specimens"))
                                .replace("201404010800", "FIRST")
                                .replaceFirst("201404030800", "201404010800")
                                .replace("FIRST", "201404030800")),
                        1));
        // Two such analyses are two groups, in the order of the document.
        String twice = string(document(version, "two-specimens"));
        int start = twice.lastIndexOf("<entry", twice.indexOf("sampled twice"));
        int end = twice.indexOf("</entry>", start) + "</entry>".length();
        String other = twice.substring(start, end).replace("sampled twice", "sampled again");
        assertEquals(
                List.of(
                        "# 03.04.2014 | VERI",
                        "1 sampled on the third: 2, mmol/L",
                        "# " + WORDS + " | VERI",
                        "1 sampled twice: 1, mmol/L",
                        "# " + WORDS + " | VERI",
                        "1 sampled again: 1, mmol/L"),
                words(bytes(twice.substring(0, end) + other + twice.substring(end)), 2));
        String more = "</ext:productOf><ext:productOf><ext:process moodCode=\"EVN\"><ext:effectiveTime value=\"%s\"/>"
                + "</ext:process></ext:productOf></ext:specimen>";
        String last = "</ext:productOf></ext:specimen>";
        List<String> one = strict(version, "unit-first");
        assertEquals(one, words(changed(version, "unit-first", last, more.formatted("201405161700")), 0));
        List<String> two = words(changed(version, "unit-first", last, more.formatted("201405170900")), 1);
        assertEquals("# " + WORDS + " | VERI", two.get(0));
        assertEquals(one.subList(1, one.size()), two.subList(1, two.size()));
    }

    /** The page takes no notice of a sample below the analysis, so its result stood under another day and material. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aSampleBelowTheAnalysisCounts(String version) throws Exception {
        String at = "</observationRange></referenceRange>";
        String sample = at + "<ext:specimen><ext:specimenNatural><ext:code code=\"%s\" displayName=\"%s\"/>"
                + "</ext:specimenNatural><ext:productOf><ext:process moodCode=\"EVN\"><ext:effectiveTime value=\"%s\"/>"
                + "</ext:process></ext:productOf></ext:specimen>";
        List<String> one = strict(version, "unit-first");
        String code =
                string(document(version, "unit-first")).replaceFirst("(?s).*?<ext:code code=\"([^\"]*)\".*", "$1");
        assertEquals(one, words(changed(version, "unit-first", at, sample.formatted(code, "Veri", "201405160700")), 0));
        List<String> day = words(changed(version, "unit-first", at, sample.formatted(code, "Veri", "201405190700")), 0);
        assertEquals("# 19.05.2014 | VERI", day.get(0));
        assertEquals(one.subList(1, one.size()), day.subList(1, day.size()));
        assertEquals(
                "# 16.05.2014 | URIIN",
                words(changed(version, "unit-first", at, sample.formatted("U", "Uriin", "")), 0)
                        .get(0));
    }

    static String string(byte[] cda) {
        return new String(cda, StandardCharsets.UTF_8);
    }

    static byte[] bytes(String cda) {
        return cda.getBytes(StandardCharsets.UTF_8);
    }

    /** A sample of two materials: its result does not say which it comes from, so the words stand for them. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void severalMaterialsHaveTheWords(String version) throws Exception {
        String end = "</ext:productOf></ext:specimen>";
        String more = end + "<ext:specimen><ext:specimenNatural><ext:code code=\"U\" displayName=\"%s\"/>"
                + "</ext:specimenNatural></ext:specimen>";
        List<String> one = strict(version, "unit-first");
        assertEquals("# 16.05.2014 | VERI", one.get(0));
        // The same one twice is one. Another code is another material, also under the same name.
        String code =
                string(document(version, "unit-first")).replaceFirst("(?s).*?<ext:code code=\"([^\"]*)\".*", "$1");
        String same = more.replace("code=\"U\"", "code=\"" + code + "\"").formatted("veri");
        assertEquals(one, words(changed(version, "unit-first", end, same), 0));
        assertEquals(
                "# 16.05.2014 | " + WORDS,
                words(changed(version, "unit-first", end, more.formatted("veri")), 1)
                        .get(0));
        List<String> both = words(changed(version, "unit-first", end, more.formatted("Uriin")), 1);
        assertEquals("# 16.05.2014 | " + WORDS, both.get(0));
        assertEquals(one.subList(1, one.size()), both.subList(1, both.size()));
        // One with a code but no name has them too, beside the other and alone.
        List<String> nameless = words(changed(version, "unit-first", end, more.replace(" displayName=\"%s\"", "")), 1);
        assertEquals("# 16.05.2014 | " + WORDS, nameless.get(0));
        assertEquals(one.subList(1, one.size()), nameless.subList(1, nameless.size()));
        List<String> alone = words(changed(version, "unit-first", "displayName=\"Veri\"", ""), 1);
        assertEquals("# 16.05.2014 | " + WORDS, alone.get(0));
    }

    /** A result deeper than the table reads would be lost without a sign, so its analysis has the words. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aResultTooDeepGivesWay(String version) throws Exception {
        String open = "<entryRelationship typeCode=\"REFR\"><observation classCode=\"OBS\" moodCode=\"EVN\">"
                + "<code code=\"ANA\" codeSystem=\"1.3.6.1.4.1.28284.6.2.2.5.1\"/>";
        String close = "</observation></entryRelationship>";
        String value = "<value xsi:type=\"PQ\" value=\"9\" unit=\"%\"/>";
        // One level deeper is shown, two are not.
        assertTrue(LabTskTable.lines(LabTskTable.strict(page(changed(
                        version,
                        "unit-first",
                        "</observationRange></referenceRange>",
                        "</observationRange></referenceRange>" + open + value + close))))
                .stream()
                .anyMatch(line -> line.contains(": 9")));
        List<String> deep = words(
                changed(
                        version,
                        "unit-first",
                        "</observationRange></referenceRange>",
                        "</observationRange></referenceRange>" + open + open + value + close + close),
                1);
        assertEquals("1 unit first: " + WORDS + ", %, 3.5 - 7.5 mmol/L", deep.get(1), deep.toString());
    }

    private static final String CODED = "<value xsi:type=\"CD\" code=\"N\" displayName=\"negatiivne\"/>";
    private static final String BOUNDS =
            "<value xsi:type=\"IVL_PQ\" unit=\"mmol/L\"><low value=\"136\" inclusive=\"true\"/>"
                    + "<high value=\"145\" inclusive=\"true\"/></value>";

    /** An empty reference of a result, or one with a text alone, hides neither the reference of its analysis nor the mark. */
    @ParameterizedTest
    @CsvSource(
            nullValues = "-",
            value = {"-,", "'',", "<text>vaata lisa</text>,vaata lisa"})
    void aReferenceThatSaysNothingHidesNone(String own, String told) throws Exception {
        String result = observation("R", pq("147", "mmol/L") + (own == null ? "" : range(own)));
        for (byte[] cda : both(result, range(CODED))) {
            List<String> lines = LabTskTable.lines(LabTskTable.strict(page(cda)));
            String line =
                    lines.stream().filter(l -> l.contains("147")).findFirst().orElseThrow();
            assertTrue(line.contains("147 [võrdlemata], mmol/L, negatiivne"), lines.toString());
            if (told != null) assertTrue(lines.toString().contains(told), lines.toString());
        }
    }

    /**
     * A reference written as text is compared where it can mean one thing, and a ratio with no text (product owner,
     * 2026-12-23). The text beside a reference is no reference.
     */
    @ParameterizedTest
    @CsvSource({
        "ED 3.5 - 7.5,5.0,5.0",
        "'ED 3,5–7,5',7.6,7.6 (!)",
        "ED alla 5.0,4.8,4.8",
        "ED alla 5.0,5.0,5.0 (!)",
        "ED &lt;= 5,5.0,5.0",
        "ED üle 60,59,59 (!)",
        "ED kuni 5,9.0,9.0 [võrdlemata]",
        "ED 7.5 - 3.5,9.0,9.0 [võrdlemata]",
        "ED &lt; 40,1:80,1:80 [võrdlemata]",
        "text alla 5.0,9.0,9.0"
    })
    void aReferenceWrittenAsTextIsCompared(String reference, String result, String shown) throws Exception {
        String said = reference.substring(reference.indexOf(' ') + 1);
        String own = range(
                reference.startsWith("ED")
                        ? "<value xsi:type=\"ED\">" + said + "</value>"
                        : "<text>" + said + "</text>");
        String value = result.contains(":")
                ? "<value xsi:type=\"RTO\"><numerator value=\"1\"/><denominator value=\"80\"/></value>"
                : pq(result, "mmol/L");
        for (byte[] cda : both(observation("R", value + own), "")) {
            List<String> lines = LabTskTable.lines(LabTskTable.strict(page(cda)));
            assertTrue(lines.stream().anyMatch(l -> l.contains(": " + shown + ", ")), lines.toString());
        }
    }

    /** Of two results the one in the unit of the reference is compared with it, whichever the analysis has itself. */
    @ParameterizedTest
    @ValueSource(
            strings = {
                "<value xsi:type=\"ED\">vaata lisa</value>",
                "<value xsi:type=\"CD\" code=\"K\" displayName=\"kontrollitud\"/>",
                "<value xsi:type=\"PQ\" value=\"140\"/>",
                "<value xsi:type=\"PQ\" value=\"4.0\" unit=\"g/L\"/>"
            })
    void theResultInTheUnitOfTheReferenceKeepsItsMark(String own) throws Exception {
        for (byte[] cda : both(observation("R", pq("150", "mmol/L")), own + range(BOUNDS))) {
            List<String> lines = LabTskTable.lines(LabTskTable.strict(page(cda)));
            assertTrue(lines.stream().anyMatch(l -> l.contains("150 (!), mmol/L, 136 - 145")), lines.toString());
            assertTrue(lines.stream().noneMatch(l -> l.contains("4.0 (!)")), lines.toString());
        }
    }

    /** The deeper result under an analysis of the first and of the second level, on both descriptions of both versions. */
    private static List<byte[]> both(String deeper, String own) throws Exception {
        var out = new java.util.ArrayList<byte[]>();
        for (String version : VERSIONS) {
            String cda = new String(document(version, "unit-first"), StandardCharsets.UTF_8);
            int from = cda.indexOf("<entryRelationship"), to = cda.indexOf("</procedure>");
            assertTrue(from > 0 && from < to);
            for (String code : List.of("ANA", "sub")) {
                byte[] made = (cda.substring(0, from) + observation(code, own + deeper) + cda.substring(to))
                        .getBytes(StandardCharsets.UTF_8);
                out.add(made);
                out.add(StrictEvidence.naming(made, version + "/tsk_t.xsl"));
            }
        }
        return out;
    }

    private static String observation(String code, String content) {
        return "<entryRelationship typeCode=\"REFR\"><observation classCode=\"OBS\" moodCode=\"EVN\"><code code=\""
                + code
                + "\" codeSystem=\"1.3.6.1.4.1.28284.6.2.2.5.1\" displayName=\"" + code + "\"/>" + content
                + "</observation></entryRelationship>";
    }

    private static String pq(String value, String unit) {
        return "<value xsi:type=\"PQ\" value=\"" + value + "\" unit=\"" + unit + "\"/>";
    }

    private static String range(String content) {
        return "<referenceRange typeCode=\"REFV\"><observationRange>" + content
                + "</observationRange></referenceRange>";
    }

    private static byte[] changed(String version, String name, String... pairs) throws Exception {
        String cda = new String(document(version, name), StandardCharsets.UTF_8);
        for (int i = 0; i < pairs.length; i += 2) {
            assertEquals(2, cda.split(java.util.regex.Pattern.quote(pairs[i]), -1).length, pairs[i]);
            cda = cda.replace(pairs[i], pairs[i + 1]);
        }
        return cda.getBytes(StandardCharsets.UTF_8);
    }

    private static final String WORDS = StrictParts.Words.EST.part;

    /** The lines of the lab table of a page with this many parts that give way, the same on both descriptions. */
    static List<String> words(byte[] cda, int parts) {
        String xml = new String(cda, StandardCharsets.UTF_8);
        String version = xml.replaceFirst("(?s).*?Standards/([0-9.]+)/XSL/tsk.*", "$1");
        List<String> lines = null;
        for (byte[] document : List.of(cda, StrictEvidence.naming(cda, version + "/tsk_t.xsl"))) {
            var rendered = CdaStylesheets.renderStrict(document, StrictEvidence.OPTIONS);
            assertEquals(parts, rendered.unprocessedParts());
            List<String> here = LabTskTable.lines(LabTskTable.strict(Jsoup.parse(rendered.html())));
            if (lines != null) assertEquals(lines, here);
            lines = here;
        }
        return lines;
    }

    /** What the shared lab rules cannot show has the words here too: a result, a reference beside it, or the whole table. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void whatCannotBeReadGivesWayAlone(String version) throws Exception {
        // Two references: nobody can say which one the result belongs to. It stays, compared with neither.
        String end = "</observationRange></referenceRange>";
        List<String> lines = words(changed(version, "unit-first", end, end + range("<text>teine</text>")), 1);
        assertEquals("1 unit first: 21.0 [võrdlemata], %, " + WORDS, lines.get(1), lines.toString());
        // A result that cannot be read leaves those of the other analyses, with their marks.
        String panel = new String(document(version, "several-results"), StandardCharsets.UTF_8);
        String other = panel.replaceFirst("(?s).*?(<entry\\b.*?</entry>).*", "$1");
        lines = words(changed(version, "refused-markup-in-result", "</entry>", "</entry>" + other), 1);
        assertTrue(lines.stream().anyMatch(l -> l.startsWith("1 markup: " + WORDS)), lines.toString());
        assertTrue(lines.stream().anyMatch(l -> l.contains(": 9 (!), mmol/L")), lines.toString());
        assertTrue(lines.stream().noneMatch(l -> l.contains("510") || l.contains(WORDS + " (!)")), lines.toString());
        // Without the day of a group nobody can say what stands together, so the words stand for the table.
        assertEquals(List.of(), words(document(version, "refused-short-date"), 1));
        String page = page(document(version, "refused-short-date")).body().text();
        assertTrue(page.contains("Laboratoorsed uuringud " + WORDS), page);
    }

    /**
     * The page shows "NaN.NaN.NaN" for the date, and joins the two numbers of "5, line break, 10" to 510. A number
     * that the script reads in part has the words in its place.
     */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void whatThePublishedPageReadsWrongly(String version) throws Exception {
        assertEquals(
                "# NaN.NaN.NaN | VERI", published(version, "refused-short-date").get(0));
        assertEquals(
                "1 markup: 510", published(version, "refused-markup-in-result").get(1));
        String value = " value=\"4\" unit=\"mmol/L\"";
        for (String number : List.of("3,5", "1 000")) {
            List<String> lines = words(changed(version, "several-results", value, value.replace("4", number)), 1);
            assertTrue(lines.stream().noneMatch(l -> l.contains(number)), lines.toString());
        }
    }

    @Test
    void everyCaseHasABaselineAndATest() throws Exception {
        Set<String> wanted = new TreeSet<>(List.of("sample__8.0_CDA_TSK_KM_1", "sample__8.2_CDA_TSK_KM_1"));
        for (String version : VERSIONS) {
            Set<String> cases = new TreeSet<>();
            try (var files = Files.list(path("cases/" + version))) {
                files.forEach(f -> cases.add(f.getFileName().toString().replace(".xml", "")));
            }
            Set<String> tested = new TreeSet<>(SAME);
            tested.addAll(OTHER);
            assertEquals(tested, cases, version);
            for (String name : cases) wanted.add("case__" + version + "_" + name);
        }
        Set<String> recorded = new TreeSet<>();
        try (var files = Files.list(path("baseline"))) {
            files.forEach(f -> recorded.add(f.getFileName().toString().replace(".json", "")));
        }
        assertEquals(wanted, recorded);
    }
}
