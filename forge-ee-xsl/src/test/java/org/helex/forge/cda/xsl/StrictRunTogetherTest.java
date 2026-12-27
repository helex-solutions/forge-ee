package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.List;
import java.util.function.Consumer;
import java.util.stream.Stream;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.jsoup.parser.Parser;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

/**
 * HTML policy rule 22: two values that the published page writes with nothing between them are never shown as one. The
 * published page does the same, so comparing with it cannot find this.
 */
class StrictRunTogetherTest {
    static final String LAB = "procedure > entryRelationship > observation > entryRelationship > observation";
    private static final String DRUG = "substanceAdministration > entryRelationship:has(> substanceAdministration)";
    private static final String NAME = "manufacturedLabeledDrug > name";
    private static final String SIZE = "entryRelationship:has(> observation > code[code=255506008])";

    static final String GRID = "section:has(> code[code=ANA]) > entry > " + LAB + " > value[value]";

    private static StrictPages pages;

    private static synchronized StrictPages pages() throws Exception {
        if (pages == null) {
            Path root = Path.of(StrictRunTogetherTest.class
                    .getResource("/org/helex/forge/cda/xsl/strict-pages")
                    .toURI());
            pages = new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root);
        }
        return pages;
    }

    /**
     * How many checks of each kind every entry has. Written out: were it read from the catalogue, an entry that lost its
     * records would lose its tests with them.
     */
    private static final String CHECKS = """
            4.0/epikriis.xsl           COMPARED=1 DATED=2 REFERENCE=2 SINGLE=2 UNITS=2
            5.0/epikriis.xsl           COMPARED=1 DATED=2 REFERENCE=3 SINGLE=2 UNITS=3
            5.0/vastusSaatekirjale.xsl APART=2 COMPARED=1 DATED=1 REFERENCE=1 SINGLE=4 UNITS=3
            5.1/ambulatoorne.xsl       COMPARED=1 DATED=2 REFERENCE=3 SINGLE=2 SPACE=2 UNITS=3
            5.1/epikriis.xsl           COMPARED=1 DATED=2 REFERENCE=3 SINGLE=2 UNITS=3
            5.1/vastusSaatekirjale.xsl APART=2 COMPARED=1 DATED=1 REFERENCE=1 SINGLE=4 UNITS=3
            5.2/ambulatoorne.xsl       COMPARED=1 DATED=2 REFERENCE=3 SINGLE=2 SPACE=2 UNITS=3
            5.2/epikriis.xsl           COMPARED=1 DATED=2 REFERENCE=3 SINGLE=2 UNITS=3
            5.2/vastusSaatekirjale.xsl APART=2 COMPARED=1 DATED=1 REFERENCE=1 SINGLE=4 UNITS=3
            6.0/ambulatoorne.xsl       DATED=2 REFERENCE=3 SINGLE=2 UNITS=3
            6.0/epikriis.xsl           DATED=2 REFERENCE=3 SINGLE=2 UNITS=3
            6.0/saatekiri.xsl          APART=4 DATED=1 NARRATIVE=1 REFERENCE=3 SINGLE=1 UNITS=3
            6.0/vastusSaatekirjale.xsl APART=2 DATED=1 REFERENCE=3 SINGLE=5 UNITS=5
            6.1/saatekiri.xsl          APART=4 DATED=1 NARRATIVE=1 REFERENCE=3 SINGLE=1 UNITS=3
            7.0/ambulatoorne.xsl       DATED=2 REFERENCE=3 SINGLE=2 UNITS=3
            7.0/epikriis.xsl           DATED=2 REFERENCE=3 SINGLE=2 UNITS=3
            7.0/saatekiri.xsl          APART=4 DATED=1 NARRATIVE=1 REFERENCE=3 SINGLE=1 UNITS=3
            7.0/vastusSaatekirjale.xsl APART=2 DATED=1 REFERENCE=3 SINGLE=5 UNITS=5
            8.0/ambulatoorne.xsl       NARRATIVE=1
            8.0/epikriis.xsl           NARRATIVE=1
            8.0/oendusepikriis.xsl     APART=12 SINGLE=8 SPACE=6
            8.0/saatekiri.xsl          APART=13 NARRATIVE=1 SINGLE=1 SPACE=6
            8.0/vastusSaatekirjale.xsl DATED=1 REFERENCE=3 SINGLE=1 UNITS=3
            8.1/ambulatoorne.xsl       DATED=1 NARRATIVE=1
            8.1/epikriis.xsl           DATED=1 NARRATIVE=1
            8.1/oendusepikriis.xsl     APART=12 SINGLE=8 SPACE=6
            8.1/paevaravi.xsl          DATED=1 NARRATIVE=1
            8.1/saatekiri.xsl          APART=13 DATED=1 NARRATIVE=1 SINGLE=1 SPACE=6
            8.1/synniepikriis.xsl      DATED=1 SPACE=4
            8.1/vastusSaatekirjale.xsl DATED=1 REFERENCE=3 SINGLE=1 UNITS=3
            8.2/oendusepikriis.xsl     APART=12 SINGLE=8 SPACE=6
            8.2/saatekiri.xsl          APART=13 NARRATIVE=1 SINGLE=1 SPACE=6
            9.0/ambulatoorne.xsl       DATED=1 NARRATIVE=1
            9.0/epikriis.xsl           DATED=1 NARRATIVE=1
            9.0/oendusepikriis.xsl     APART=12 SINGLE=8 SPACE=6
            9.0/paevaravi.xsl          DATED=1 NARRATIVE=1
            9.0/saatekiri.xsl          APART=13 DATED=1 NARRATIVE=1 SINGLE=1 SPACE=6
            9.0/synniepikriis.xsl      DATED=1 SPACE=4
            9.0/vastusSaatekirjale.xsl DATED=1 REFERENCE=3 SINGLE=1 UNITS=3
            """;

    /** The entries with a check of this kind. */
    static Stream<String> entries(StrictCatalogue.Action action) {
        return CHECKS.lines().filter(line -> line.contains(" " + action + "=")).map(line -> line.split(" ")[0]);
    }

    /** From 8.0 on an answer has the table for its first two versions alone, which has tests of its own. */
    static Stream<String> oldLabTables() {
        return entries(StrictCatalogue.Action.SINGLE).filter(e -> e.matches("[67].*vastusSaatekirjale.*"));
    }

    static Stream<String> devices() {
        return entries(StrictCatalogue.Action.SINGLE).filter(e -> e.matches("[89].*(?<!vastusSaatekirjale.xsl)"));
    }

    static Stream<String> nursing() {
        return devices().filter(e -> e.contains("oendusepikriis"));
    }

    /** The pages of 4.0 to 7.0 that draw a table with a row for each analysis and a column for each time. */
    static Stream<String> grids() {
        return entries(StrictCatalogue.Action.REFERENCE).filter(e -> !e.contains("vastusSaatekirjale"));
    }

    static Stream<String> medicines() {
        return entries(StrictCatalogue.Action.APART).filter(e -> !e.contains("vastusSaatekirjale"));
    }

    @Test
    void everyEntryHasItsChecks() {
        var found = new StringBuilder();
        StrictCatalogue.pinned().entries().values().stream()
                .sorted(java.util.Comparator.comparing(StrictCatalogue.Entry::name))
                .forEach(entry -> {
                    var checks = new java.util.TreeMap<String, Integer>();
                    entry.records().values().stream()
                            .filter(r -> !r.action().guarded().isEmpty())
                            .forEach(r -> checks.merge(r.action().name(), 1, Integer::sum));
                    if (!checks.isEmpty())
                        found.append(entry.name())
                                .append(checks.toString().replaceAll("[{,]? ?([A-Z]+=[0-9]+)}?", " $1"))
                                .append('\n');
                });
        assertEquals(CHECKS.replaceAll(" +", " "), found.toString());
    }

    @ParameterizedTest
    @MethodSource("oldLabTables")
    void twoResultsInOneCellAreRefused(String entry) throws Exception {
        refused(entry, LAB + " > value[value]", "572", value -> {
            twin(value).attr("value", "72");
            value.attr("value", "5");
        });
        refused(entry, LAB + ":has(> value[value])", "572", result -> {
            twin(result.parent()).selectFirst("value").attr("value", "72");
            result.selectFirst("value").attr("value", "5");
        });
        // One result and an empty one read as the one.
        shown(entry, LAB + " > value[value]", "777", value -> {
            twin(value).removeAttr("value").removeAttr("unit");
            value.attr("value", "777");
        });
    }

    @ParameterizedTest
    @MethodSource("oldLabTables")
    void twoReferencesInOneCellAreRefused(String entry) throws Exception {
        String holder = "observation:has(> entryRelationship > observation > value) > referenceRange";
        String bounds =
                "<observationRange><value unit=\"10*9\"><low value=\"3\"/><high value=\"%s\"/></value></observationRange>";
        refused(entry, holder, "10*93 - 8", range -> {
            range.children().remove();
            range.append(bounds.formatted(7));
            twin(range).select("high").attr("value", "8");
        });
        // The same reference twice is one.
        byte[] twice = changed(entry, holder, range -> {
            range.children().remove();
            range.append(bounds.formatted(7));
            twin(range);
        });
        String text = Jsoup.parse(CdaStylesheets.renderStrict(twice, StrictEvidence.OPTIONS)
                        .html())
                .text();
        assertTrue(text.contains("3 - 7 10*9") && !text.contains("10*93") && !text.contains(WORDS), text);
    }

    /** One row, one reference and one unit for all results: a result in another unit would be read in the first one. */
    @ParameterizedTest
    @MethodSource("grids")
    void aRowOfResultsHasOneReference(String entry) throws Exception {
        Consumer<Element> same = value -> {
            Element first = value.closest("entry");
            first.select("referenceRange").remove();
            value.parent().parent().parent().appendChild(range(3, 9, "g/L"));
            value.attr("value", "777").attr("unit", "g/L");
            Element next = twin(first);
            next.select("value[value=777]").attr("value", "888");
            // Of another time: 4.0 has one cell for each time and shows one result in it.
            for (Element e : next.getAllElements())
                if (e.normalName().endsWith("effectivetime") && e.hasAttr("value")) e.attr("value", "20200102");
        };
        String shown = drawn(entry, 5, GRID, same);
        assertTrue(shown.contains("3 - 9 g/L") && shown.contains("777") && shown.contains("888"), entry);
        for (Consumer<Element> other : List.<Consumer<Element>>of(
                v -> unit(v, "mg/L"),
                // A giga is no gram, and the row prints one unit.
                v -> unit(v, "G/L"),
                v -> v.removeAttr("unit"),
                v -> v.selectFirst("high").attr("value", "8"),
                v -> {
                    v.selectFirst("high").remove();
                    v.selectFirst("low").attr("value", "3.0");
                })) {
            Consumer<Element> change = same.andThen(value ->
                    other.accept(value.closest("entry").nextElementSibling().selectFirst("referenceRange value")));
            ownRow(entry, change, "777", "888");
        }
        // 5 and 5.0 are one number.
        drawn(
                entry,
                5,
                GRID,
                same.andThen(value -> value.closest("entry")
                        .nextElementSibling()
                        .selectFirst("referenceRange low")
                        .attr("value", "3.0")));
        // Beside the reference of another, a result without one would seem to have been compared with it.
        Consumer<Element> later = same.andThen(value -> value.closest("entry")
                .nextElementSibling()
                .select("referenceRange")
                .remove());
        Element none = ownRow(entry, later, "777", "888").get(1);
        assertEquals("", none.select("> td").get(3).text(), entry);
        assertTrue(!none.text().contains("(!)") && !none.text().contains("["), entry + none);
        ownRow(
                entry,
                same.andThen(
                        value -> value.closest("entry").select("referenceRange").remove()),
                "777",
                "888");
        // In the order of the first day.
        Consumer<Element> earlier = later.andThen(value -> {
            for (Element e : value.closest("entry").nextElementSibling().getAllElements())
                if (e.normalName().endsWith("effectivetime") && e.hasAttr("value")) e.attr("value", "19990102");
        });
        ownRow(entry, earlier, "888", "777");
    }

    /** Two results of one entry without a parameter, which the page reads as one cell of its day. */
    @ParameterizedTest
    @MethodSource("grids")
    void twoReferencesOfOneEntryHaveTheirRows(String entry) throws Exception {
        Consumer<Element> two = value -> {
            Element link = value.parent().parent().parent().parent();
            for (Element other : List.copyOf(link.siblingElements()))
                if (other.normalName().equals("entryrelationship")) other.remove();
            Element analysis = link.selectFirst("> observation");
            analysis.selectFirst("> code").attr("code", "ANA");
            analysis.select("> referenceRange").remove();
            analysis.appendChild(range(3, 9, "g/L"));
            value.attr("value", "777").attr("unit", "g/L");
            Element second = link.clone();
            link.after(second);
            second.select("value[value=777]").attr("value", "888");
            second.select("referenceRange high").attr("value", "8");
        };
        var rows = ownRow(entry, two, "777", "888");
        assertTrue(
                rows.get(0).text().contains("3 - 9 g/L") && rows.get(1).text().contains("3 - 8 g/L"), entry + rows);
    }

    /** Of the reference and of its result. */
    private static void unit(Element reference, String unit) {
        reference.attr("unit", unit);
        reference.closest("entry").select("value[value=888]").attr("unit", unit);
    }

    /** The rows of these two results, which stand one after the other, each with one of the two. */
    private static List<Element> ownRow(String entry, Consumer<Element> change, String one, String other)
            throws Exception {
        var rows = Jsoup.parse(CdaStylesheets.renderStrict(at(entry, 5, GRID, change), StrictEvidence.OPTIONS)
                        .html())
                .select("tr:not(:has(tr)):matches(\\b(777|888)\\b)");
        String where = entry + rows;
        assertEquals(2, rows.size(), where);
        assertTrue(rows.get(0).text().contains(one) && !rows.get(0).text().contains(other), where);
        assertTrue(rows.get(1).text().contains(other) && !rows.get(1).text().contains(one), where);
        assertEquals(rows.get(1), rows.get(0).nextElementSibling(), where);
        return rows;
    }

    /** The tables print the unit of the reference alone: a result in another unit would be read in that one. */
    @ParameterizedTest
    @MethodSource("grids")
    void aResultIsNeverReadInTheUnitOfAnother(String entry) throws Exception {
        for (boolean reference : new boolean[] {true, false})
            for (String[] units : new String[][] {
                // The unit of the first result, that of the second, and what becomes of the page.
                {"g/L", "g/L", "shown"},
                {"g/L", "g / l", "shown"},
                {"g/L", "", "shown"},
                {"g/L", "1", "named"},
                {"g/L", "mg/L", "named"},
                {"g/L", "G/L", "named"},
                {"", "mg/L", reference ? "named" : "shown"},
                {"mg/L", "mg/L", reference ? "named" : "shown"},
                {"u[iU]/mL", "\u00B5IU/mL", reference ? "named" : "shown"}
            }) {
                Consumer<Element> two = value -> {
                    Element first = value.closest("entry");
                    first.select("referenceRange").remove();
                    if (reference) value.parent().parent().parent().appendChild(range(3, 9, "g/L"));
                    value.attr("value", "777").attr("unit", units[0]);
                    Element next = twin(first);
                    next.select("value[value=777]").attr("value", "888").attr("unit", units[1]);
                    for (Element e : next.getAllElements())
                        if (e.normalName().endsWith("effectivetime") && e.hasAttr("value")) e.attr("value", "20200102");
                };
                String where = entry + " " + reference + " " + String.join(", ", units);
                String shown = drawn(entry, 5, GRID, two);
                assertTrue(shown.contains("777") && shown.contains("888"), where);
                if (units[2].equals("named") && (reference || !units[1].equals("1")))
                    assertTrue(shown.contains("888 " + units[1].replace("1", "[võrdlemata")), where);
            }
    }

    @ParameterizedTest
    @MethodSource("oldLabTables")
    void aResultIsNeverReadInTheUnitOfItsReference(String entry) throws Exception {
        // The first row of an analysis and a later one are written by two loops.
        for (boolean later : new boolean[] {false, true})
            for (String unit : List.of("g/L", "g/l", "", "1", "mg/L", "G/L")) {
                Consumer<Element> one = value -> {
                    Element analysis = value.parent().parent().parent();
                    if (later) {
                        Element before = analysis.parent().clone();
                        before.select("referenceRange").remove();
                        analysis.parent().before(before);
                    }
                    analysis.select("> referenceRange").remove();
                    analysis.appendChild(range(3, 9, "g/L"));
                    value.attr("value", "777").attr("unit", unit);
                };
                // Another spelling of the unit is shown, another unit is also not compared.
                String says = "777" + (unit.matches("mg/L|G/L") ? " " + unit : "")
                        + (unit.matches("1|mg/L") ? " [võrdlemata: erinev ühik]" : "");
                shown(entry, LAB + " > value[value]", says, one);
            }
    }

    /** The answers of the first versions, drawn by 6.0 to 9.0: the reference is a text and the result its analysis's. */
    @Test
    void aResultOfAnOldAnswerIsNeverReadInTheUnitOrBesideTheReferenceOfAnother() throws Exception {
        String range = "<referenceRange><observationRange><text>%s</text></observationRange></referenceRange>";
        int tables = 0;
        for (var table : StrictDatedTest.tables().toList()) {
            if (!table.entry().matches("[6-9].*vastus.*")) continue;
            tables++;
            for (boolean parameter : new boolean[] {true, false}) {
                Consumer<Element> kind = second -> {
                    if (parameter)
                        for (Element result : List.of(first(second), StrictDatedTest.result(second)))
                            result.after("<specimen><specimenRole><specimenPlayingEntity><code code=\"P\""
                                    + " displayName=\"kaalium\"/></specimenPlayingEntity></specimenRole></specimen>");
                };
                Consumer<Element> units = kind.andThen(second -> {
                    first(second).attr("unit", "10*9/L");
                    StrictDatedTest.result(second).attr("unit", "10^9/L");
                });
                assertEquals("777 888", StrictDatedTest.outcome(table, units));
                // The table shows no unit, so each number has its own.
                var cells = StrictDatedTest.page(
                                table,
                                units.andThen(
                                        second -> StrictDatedTest.result(second).attr("unit", "mg/L")))
                        .select("td")
                        .eachText();
                assertTrue(cells.containsAll(List.of("777 10*9/L", "888 mg/L")), cells.toString());
                Consumer<Element> references = units.andThen(second -> {
                    first(second).after(range.formatted("3 - 9"));
                    StrictDatedTest.result(second).after(range.formatted("3 -  9"));
                });
                assertEquals("777 888", StrictDatedTest.outcome(table, references));
                // The words stand in the place of the reference alone.
                assertEquals(
                        "777 888 words",
                        StrictDatedTest.outcome(
                                table,
                                references.andThen(second -> second.selectFirst("referenceRange text")
                                        .text("3 - 7"))));
            }
        }
        assertEquals(5, tables);
    }

    private static Element first(Element second) {
        return StrictDatedTest.result(second.previousElementSibling());
    }

    /** A second reference with a unit, a name, a text or a ratio alone, and one reference with a text and bounds. */
    @ParameterizedTest
    @MethodSource("grids")
    void noPartOfAReferenceIsLostOrReadWithAnother(String entry) throws Exception {
        for (String value : List.of(
                "<value unit=\"g/L\"/>",
                "<value code=\"N\" displayName=\"negatiivne\"/>",
                "<value>kuni 9</value>",
                "<value><numerator value=\"1\"/><denominator value=\"40\"/></value>"))
            refusedAt(entry, 5, GRID, result -> {
                Element analysis = result.parent().parent().parent();
                analysis.select("> referenceRange").remove();
                result.removeAttr("unit");
                Element bounds = range(3, 9, "g/L");
                bounds.selectFirst("value").removeAttr("unit");
                analysis.appendChild(bounds);
                analysis.append("<referenceRange><observationRange>" + value + "</observationRange></referenceRange>");
            });
        refusedAt(entry, 5, GRID, StrictRunTogetherTest::textAndBounds);
    }

    @ParameterizedTest
    @MethodSource("oldLabTables")
    void aReferenceWithATextAndBoundsIsRefused(String entry) throws Exception {
        refused(entry, LAB + " > value[value]", "3 - 93 - 9 g/L", StrictRunTogetherTest::textAndBounds);
    }

    private static void textAndBounds(Element result) {
        Element analysis = result.parent().parent().parent();
        analysis.select("> referenceRange").remove();
        result.attr("unit", "g/L");
        Element range = range(3, 9, "g/L");
        range.selectFirst("value").prependText("3 - 9");
        analysis.appendChild(range);
    }

    /** Two scores of one scale without a text, 5 and 12, read 512 on the published page. */
    @ParameterizedTest
    @MethodSource("nursing")
    void twoScoresOfOneScaleAreRefused(String entry) throws Exception {
        for (String scale :
                List.of("35489007", "197480006", "191722009", "25501002", "13791008", "193462001", "443428004")) {
            String score = "entryRelationship:has(> observation > code[code=" + scale + "])";
            refused(entry, score, "512", first -> {
                first.select("> observation > text").remove();
                Element second = twin(first);
                first.selectFirst("> observation > value").attr("value", "5");
                second.selectFirst("> observation > value").attr("value", "12");
            });
            shown(
                    entry,
                    score,
                    "555",
                    first -> first.selectFirst("> observation > value").attr("value", "555"));
        }
    }

    /** Two remarks on one result: refused when their numbers would touch, as names of preparations are. */
    @ParameterizedTest
    @MethodSource("oldLabTables")
    void remarksAreRefusedOnlyWhenTheirNumbersTouch(String entry) throws Exception {
        String remark = "<interpretationCode code=\"N\"><originalText>%s</originalText></interpretationCode>";
        for (boolean later : new boolean[] {false, true})
            for (String[] two : new String[][] {{"72", "5"}, {"normis", "5 korda"}}) {
                Consumer<Element> remarks = value -> {
                    value.parent().select("> interpretationCode").remove();
                    if (later) {
                        Element analysis = value.parent().parent().parent().parent();
                        analysis.before(analysis.clone());
                    }
                    value.after(remark.formatted(two[0]) + remark.formatted(two[1]));
                };
                if (two[0].equals("72")) refused(entry, LAB + " > value[value]", "725", remarks);
                else shown(entry, LAB + " > value[value]", "normis5 korda", remarks);
            }
    }

    /** What may stand between two digits that a reader would still take for one number, seen or not. */
    @ParameterizedTest
    @MethodSource("medicines")
    void numbersTouchAcrossASignOrASpaceNobodySees(String entry) throws Exception {
        for (String[] two : new String[][] {
            {"A 3", "2 tbl"},
            {"A 3-", "2 tbl"},
            {"A 3", ".5 mg"},
            {"A 3,", "5 mg"},
            {"A 3/", "5 mg"},
            {"A 3 ", " 2 tbl"},
            {"A 3\u00A0", "2 tbl"},
            {"A 3", "\u20092 tbl"},
            {"A 3\u200B", "2 tbl"},
            {"A 3\u00AD", "2 tbl"},
            {"A 3", "\u22122 tbl"},
            {"A 3\u00D7", "2 tbl"},
            {"A 0.9%", "5-FU"},
            {"A 10", "\u00B2 B"}
        }) {
            byte[] cda = changed(entry, DRUG, names(two));
            inWords(cda, entry + " " + String.join("|", two));
        }
        shown(entry, DRUG, "vitamiin D3 tbl", names("vitamiin D", "3 tbl"));
    }

    private static Consumer<Element> names(String... two) {
        return drug -> {
            twin(drug).selectFirst(NAME).text(two[1]);
            drug.selectFirst(NAME).text(two[0]);
        };
    }

    @ParameterizedTest
    @MethodSource("grids")
    void aSecondResultOfOneAnalysisIsNotLeftOut(String entry) throws Exception {
        refusedAt(entry, 5, GRID, value -> twin(value).attr("value", "72"));
        refusedAt(
                entry,
                5,
                GRID,
                value -> twin(value.parent().parent()).selectFirst("value").attr("value", "72"));
    }

    /** From one reference the lower bound and from the next the upper one: a range nobody wrote. */
    @ParameterizedTest
    @MethodSource("grids")
    void aReferenceIsNeverMadeOfTwo(String entry) throws Exception {
        refusedAt(entry, 5, GRID, value -> {
            Element analysis = value.parent().parent().parent();
            analysis.select("> referenceRange").remove();
            Element low = range(3, 9, "g/L");
            low.selectFirst("high").remove();
            Element high = range(3, 7, "g/L");
            high.selectFirst("low").remove();
            analysis.appendChild(low);
            analysis.appendChild(high);
        });
    }

    /** Documents of the first versions: a result of the analysis and one below it, both of one time. */
    @ParameterizedTest
    @MethodSource("grids")
    void twoResultsOfOneTimeAreRefusedInTheFirstVersions(String entry) throws Exception {
        if (entry.contains("saatekiri")) return; // They show the table of the narrative.
        Consumer<Element> below = value -> {
            value.parent().select("> effectiveTime").remove();
            value.before("<effectiveTime value=\"20200102\"/>");
            value.text("5");
            StrictDatedTest.date(value.ownerDocument());
        };
        assertTrue(drawn(entry, 2, GRID, below).contains("02.01.2020"), entry);
        refusedAt(
                entry,
                2,
                GRID,
                below.andThen(value ->
                        twin(value.parent().parent()).selectFirst("value").text("72")));
        if (entry.matches("[67].*")) {
            refusedAt(entry, 2, GRID, below.andThen(value -> {
                Element analysis = value.parent().parent().parent();
                analysis.select("> effectiveTime, > value").remove();
                analysis.selectFirst("> code").after("<effectiveTime value=\"20200102\"/><value>72</value>");
            }));
        }
    }

    @ParameterizedTest
    @MethodSource("devices")
    void twoSizesOfADeviceAreRefused(String entry) throws Exception {
        refused(entry, SIZE, "1820", size -> {
            size.selectFirst("value").attr("value", "18").removeAttr("unit");
            twin(size).selectFirst("value").attr("value", "20");
        });
    }

    @ParameterizedTest
    @MethodSource("medicines")
    void preparationsAreRefusedOnlyWhenTheirNumbersTouch(String entry) throws Exception {
        refused(entry, DRUG, "Naatriumkloriid 0.95-FU", drug -> {
            twin(drug).selectFirst(NAME).text("5-FU 250 mg");
            drug.selectFirst(NAME).text("Naatriumkloriid 0.9");
        });
        shown(entry, DRUG, "Amoxin 500 mgNaatriumkloriid 0.9%", drug -> {
            twin(drug).selectFirst(NAME).text("Naatriumkloriid 0.9%");
            drug.selectFirst(NAME).text("Amoxin 500 mg");
        });
    }

    /** The stylesheets from 8.0 on write the instructions one after the other, the earlier ones only the first. */
    @ParameterizedTest
    @MethodSource("medicines")
    void instructionsForADoseAreRefusedWhenTheirNumbersTouch(String entry) throws Exception {
        if (entry.startsWith("6.") || entry.startsWith("7.")) return;
        String kind = "<entryRelationship typeCode=\"SUBJ\"><act classCode=\"ACT\" moodCode=\"INT\">"
                + "<code code=\"PINSTRUCT\"/><text>%s</text></act></entryRelationship>";
        String medicine =
                "section > entry > substanceAdministration:has(> entryRelationship > substanceAdministration)";
        refused(entry, medicine, "1 tbl x 32 tbl x 2", m -> {
            m.append(kind.formatted("1 tbl x 3") + kind.formatted("2 tbl x 2"));
        });
        refused(entry, medicine, "1 tbl x 32 tbl x 2", m -> {
            m.select("> text").remove();
            m.selectFirst("> code").after("<text>1 tbl x 3</text>");
            m.append(kind.formatted("2 tbl x 2"));
        });
        shown(entry, medicine, "1 tbl x 3.Rohke veega.", m -> {
            m.append(kind.formatted("1 tbl x 3.") + kind.formatted("Rohke veega."));
        });
    }

    /** The number is of one element and the unit of the next: the page would read 777 mmHg where nobody wrote it. */
    @Test
    void aNumberNeverGetsTheUnitOfAnother() throws Exception {
        for (String entry : List.of("5.1/ambulatoorne.xsl", "7.0/saatekiri.xsl", "8.2/oendusepikriis.xsl")) {
            String pressure = "section observation > value[unit=mmHg]";
            String read = "777 mmHg";
            refused(entry, pressure, entry.startsWith("5.") ? "777mmHg" : read, value -> {
                twin(value);
                value.attr("value", "777").removeAttr("unit");
            });
            shown(entry, pressure, read, value -> value.attr("value", "777"));
        }
    }

    /** The code is of one element and the name of the next. */
    @Test
    void aCodeNeverGetsTheNameOfAnother() throws Exception {
        String aid = "section observation > entryRelationship > supply:has(> code[code][displayName])";
        for (String entry : List.of("6.0/ambulatoorne.xsl", "7.0/ambulatoorne.xsl")) {
            shown(
                    entry,
                    aid,
                    "K777 - prillid",
                    supply -> supply.selectFirst("> code").attr("code", "K777").attr("displayName", "prillid"));
            refused(entry, aid, "K777 - prillid", supply -> {
                Element code = supply.selectFirst("> code");
                twin(code).attr("displayName", "prillid").removeAttr("code");
                code.attr("code", "K777").removeAttr("displayName");
            });
        }
    }

    /** Of two values of one finding the page shows the first alone, and nothing says that there is another. */
    @Test
    void aSecondValueOfAFindingIsNotLeftOut() throws Exception {
        for (String entry : List.of(
                "5.1/ambulatoorne.xsl",
                "5.2/ambulatoorne.xsl",
                "6.0/ambulatoorne.xsl",
                "7.0/ambulatoorne.xsl",
                "6.1/tsk.xsl",
                "7.0/tsk.xsl",
                "7.0/saatekiri.xsl",
                "8.2/oendusepikriis.xsl")) {
            // Weight, height and waist, of the entries that have them, and a pressure.
            for (String finding : List.of(
                    "section observation:has(> code[code=363809009]) > value[value]",
                    "section observation:has(> code[code=50373000]) > value[value]",
                    "section observation:has(> code[code=276361009]) > value[value]",
                    "section observation > value[unit=mmHg]")) {
                if (!has(entry, finding)) {
                    assertTrue(!entry.startsWith("5."), entry + " has no " + finding);
                    continue;
                }
                shown(entry, finding, "777", value -> value.attr("value", "777"));
                refused(entry, finding, "777", value -> {
                    value.attr("value", "777");
                    twin(value).attr("value", "888");
                });
            }
        }
        for (String entry : List.of("5.1/ambulatoorne.xsl", "5.2/ambulatoorne.xsl"))
            refused(entry, "section observation > value:has(> numerator[unit])", "kg", StrictRunTogetherTest::twin);
    }

    /** Every entry that has a row for a vaccination, but the health certificates, which show each vaccine. */
    static List<String> vaccinations() {
        return StrictCatalogue.pinned().entries().keySet().stream()
                .filter(e -> !e.contains("tsk") && !e.contains("elustamine"))
                .filter(e -> {
                    try {
                        return has(e, VACCINE);
                    } catch (Exception ex) {
                        throw new IllegalStateException(ex);
                    }
                })
                .toList();
    }

    private static final String VACCINE =
            "section:has(> code[code=IMM]) > entry > procedure > entryRelationship:has(> substanceAdministration)";

    /**
     * Of two vaccines of one vaccination the row has room for one: its cells have the words, and the others stay. The
     * template for the older documents has a line for each.
     */
    @ParameterizedTest
    @MethodSource("vaccinations")
    void aSecondVaccineIsNotLeftOut(String entry) throws Exception {
        String lot = VACCINE + " manufacturedMaterial > lotNumberText";
        shown(entry, lot, "ESIMENE", first -> first.text("ESIMENE"));
        bothOrWords(entry, lot, first -> {
            first.text("ESIMENE");
            twin(first.closest("entryRelationship"))
                    .selectFirst("lotNumberText")
                    .text("TEINE");
        });
    }

    /** Of two people who gave a vaccine the line names one. The same person twice is one. */
    @ParameterizedTest
    @MethodSource("vaccinations")
    void aSecondPerformerIsNotLeftOut(String entry) throws Exception {
        String name = "section:has(> code[code=IMM]) > entry > procedure > performer > assignedEntity > assignedPerson"
                + " > name > family";
        if (!has(entry, name)) return;
        java.util.function.BiConsumer<Element, String> with = (family, other) -> {
            family.text("ESIMENE");
            twin(family.closest("performer")).selectFirst("family").text(other);
        };
        shown(entry, name, "ESIMENE", family -> with.accept(family, "ESIMENE"));
        bothOrWords(entry, name, family -> with.accept(family, "TEINE"));
    }

    private static void bothOrWords(String entry, String selector, Consumer<Element> change) throws Exception {
        String text = Jsoup.parse(CdaStylesheets.renderStrict(changed(entry, selector, change), StrictEvidence.OPTIONS)
                        .html())
                .text();
        boolean one = text.contains("ESIMENE"), two = text.contains("TEINE");
        assertEquals(one, two, entry + " shows one of the two");
        assertTrue(one || text.contains(WORDS), entry + ": nothing says that a part is missing");
    }

    /** Two results of one parameter and one time, in one document entry or in two: both are shown, or the words. */
    @ParameterizedTest
    @MethodSource("grids")
    void aSecondResultOfOneTimeIsNotLeftOut(String entry) throws Exception {
        for (int version : new int[] {2, 5}) {
            if (version == 2 && entry.contains("saatekiri")) continue; // They show the table of the narrative.
            for (String again : List.of("parameter", "entry")) {
                byte[] cda = at(entry, version, GRID, value -> {
                    value.closest("entry").select("referenceRange").remove();
                    if (version == 2) {
                        // The table for the oldest documents goes by the time of each result.
                        for (Element result : value.closest("section").select("observation > value")) {
                            result.parent().select("> effectiveTime").remove();
                            result.before("<effectiveTime value=\"20200102\"/>");
                        }
                        value.text("777");
                    } else value.attr("value", "777");
                    Element whole = again.equals("entry")
                            ? value.closest("entry")
                            : value.parent().parent().parent().parent();
                    Element second =
                            twin(whole).selectFirst(version == 2 ? "value:containsOwn(777)" : "value[value=777]");
                    if (version == 2) second.text("888");
                    else second.attr("value", "888");
                });
                String text = Jsoup.parse(CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS)
                                .html())
                        .text();
                assertTrue(
                        text.contains("777") && text.contains("888") || text.contains(WORDS),
                        entry + " " + version + ": a second " + again + " is left out");
            }
        }
    }

    /** The unit of the published sample: pulse 65 and 1/min read 651/min on the published page (rule 25). */
    @Test
    void aPulseReadsAsItsNumberAndItsUnit() throws Exception {
        for (String entry : List.of("5.1/ambulatoorne.xsl", "5.2/ambulatoorne.xsl")) {
            byte[] cda = changed(entry, "section observation > value[unit=1/min]", value -> {});
            String published = Jsoup.parse(CdaStylesheets.render(cda, CdaStylesheets.Scripts.KEEP)
                            .html())
                    .text();
            assertTrue(published.contains("löögisagedus: 651/min"), entry);
            String strict = Jsoup.parse(CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS)
                            .html())
                    .text();
            assertTrue(strict.contains("löögisagedus: 65 1/min"), entry);
            // Without a unit there is no space to put.
            shown(entry, "section observation > value[unit=1/min]", "löögisagedus: 65", v -> v.removeAttr("unit"));
        }
    }

    /** Every unit of every document begins with digits of its own here: none may stand directly after a digit. */
    @Test
    void noUnitThatBeginsWithADigitRunsIntoItsNumber() throws Exception {
        var found = new java.util.TreeSet<String>();
        int units = 0;
        // No sample has these digits; one has a document number with 4321.
        for (var page : pages().pages) {
            Document doc = Jsoup.parse(new String(page.cda(), StandardCharsets.UTF_8), "", Parser.xmlParser());
            doc.outputSettings().prettyPrint(false);
            // The certificate computes the body mass index from a height in m2, refuses another unit and shows none.
            boolean certificate = page.entry().endsWith("/tsk.xsl");
            for (Element e : doc.select(certificate ? "[unit]:not(*|denominator[unit=m2])" : "[unit]"))
                if (!e.attr("unit").equals("1") && !e.attr("unit").isBlank()) {
                    e.attr("unit", "8642" + e.attr("unit"));
                    units++;
                }
            String text = Jsoup.parse(CdaStylesheets.renderStrict(
                                    doc.outerHtml().getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS)
                            .html())
                    .text();
            var run = java.util.regex.Pattern.compile(".{0,30}[0-9]8642\\S*").matcher(text);
            while (run.find()) found.add(page.entry() + ": " + run.group());
        }
        assertTrue(units > 1000, "units: " + units);
        assertEquals(java.util.Set.of(), found);
    }

    /** The same in the stylesheets, where no document reaches the place. */
    @Test
    void everyUnitWrittenDirectlyAfterItsNumberHasASpace() throws Exception {
        String xsl = "http://www.w3.org/1999/XSL/Transform";
        int spaced = 0;
        var without = new java.util.TreeSet<String>();
        for (var entry : StrictCatalogue.pinned().entries().values()) {
            if (entry.name().endsWith("/tsk.xsl")) continue; // It has a repair of its own.
            for (String file : entry.resources().keySet()) {
                if (!file.endsWith(".xsl") || file.startsWith("strict/")) continue;
                byte[] bytes = CdaStylesheets.class
                        .getResourceAsStream(CdaStylesheets.XSL_ROOT + file)
                        .readAllBytes();
                var values = StrictInstrumenter.instrument(bytes, entry.recordsFor(file), true, false)
                        .getElementsByTagNameNS(xsl, "value-of");
                for (int i = 0; i < values.getLength(); i++) {
                    var unit = (org.w3c.dom.Element) values.item(i);
                    String select = unit.getAttribute("select").trim();
                    if (!select.endsWith("/@unit")) continue;
                    boolean space = false;
                    var before = unit.getPreviousSibling();
                    // The checks and the space that strict puts there stand between the two.
                    while (before != null
                            && (before.getNodeType() == org.w3c.dom.Node.COMMENT_NODE
                                    || before instanceof org.w3c.dom.Text text
                                            && text.getData().isBlank()
                                    || "if".equals(before.getLocalName()))) {
                        if (" ".equals(before.getTextContent())
                                && before.getFirstChild() instanceof org.w3c.dom.Element) space = true;
                        before = before.getPreviousSibling();
                    }
                    if (!(before instanceof org.w3c.dom.Element number)
                            || !number.getAttribute("select").trim().equals(select.replaceFirst("/@unit$", "/@value")))
                        continue;
                    if (space) spaced++;
                    else without.add(entry.name() + " " + file + " " + select);
                }
            }
        }
        assertEquals(java.util.Set.of(), without);
        assertEquals(100, spaced);
    }

    private static boolean has(String entry, String selector) throws Exception {
        for (var page : pages().pages)
            if (page.entry().equals(entry)
                    && Jsoup.parse(new String(page.cda(), StandardCharsets.UTF_8), "", Parser.xmlParser())
                                    .selectFirst(selector)
                            != null) return true;
        return false;
    }

    private static Element range(int low, int high, String unit) {
        return Jsoup.parse(
                        "<referenceRange><observationRange><value unit=\"" + unit
                                + "\"><low inclusive=\"true\" value=\"" + low
                                + "\"/><high inclusive=\"true\" value=\"" + high
                                + "\"/></value></observationRange></referenceRange>",
                        "",
                        Parser.xmlParser())
                .selectFirst("referenceRange");
    }

    private static Element twin(Element e) {
        Element copy = e.clone();
        e.after(copy);
        return copy;
    }

    private static void refused(String entry, String selector, String misread, Consumer<Element> change)
            throws Exception {
        byte[] cda = changed(entry, selector, change);
        String published = Jsoup.parse(
                        CdaStylesheets.render(cda, CdaStylesheets.Scripts.KEEP).html())
                .text();
        assertTrue(published.contains(misread), entry + ": the published page does not read " + misread);
        String strict = inWords(cda, entry);
        assertTrue(times(misread, strict) < times(misread, published), entry + " reads " + misread);
    }

    static final String WORDS = "[ei saa töödelda]";

    /** The text of the strict page, which has the words in the place of a part and is not refused. */
    static String inWords(byte[] cda, String entry) throws Exception {
        String text = Jsoup.parse(
                        CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html())
                .text();
        assertTrue(text.contains(WORDS), entry + ": nothing says that a part is missing");
        return text;
    }

    private static int times(String part, String text) {
        return text.split(java.util.regex.Pattern.quote(part), -1).length - 1;
    }

    private static void shown(String entry, String selector, String text, Consumer<Element> change) throws Exception {
        String html = CdaStylesheets.renderStrict(changed(entry, selector, change), StrictEvidence.OPTIONS)
                .html();
        assertTrue(Jsoup.parse(html).text().contains(text), entry + ": " + text);
    }

    private static String drawn(String entry, int version, String selector, Consumer<Element> change) throws Exception {
        return Jsoup.parse(CdaStylesheets.renderStrict(at(entry, version, selector, change), StrictEvidence.OPTIONS)
                        .html())
                .text();
    }

    private static void refusedAt(String entry, int version, String selector, Consumer<Element> change)
            throws Exception {
        inWords(at(entry, version, selector, change), entry);
    }

    static byte[] at(String entry, int version, String selector, Consumer<Element> change) throws Exception {
        String cda = new String(changed(entry, selector, change), StandardCharsets.UTF_8);
        return StrictVisitsAndAnswersTest.versioned(Jsoup.parse(cda, "", Parser.xmlParser()), entry, version);
    }

    /** A page of the entry that has such an element, with the first one changed; else one of version 8.0. */
    static byte[] changed(String entry, String selector, Consumer<Element> change) throws Exception {
        // A page without a sample of its own that has one: that of 8.0, whose templates are the same.
        String other = "8.0" + entry.substring(entry.indexOf('/'));
        for (boolean own : new boolean[] {true, false}) {
            for (var page : pages().pages) {
                if (own ? !page.entry().equals(entry) : !page.entry().equals(other)) continue;
                Document doc = Jsoup.parse(new String(page.cda(), StandardCharsets.UTF_8), "", Parser.xmlParser());
                doc.outputSettings().prettyPrint(false);
                Element found = doc.selectFirst(selector);
                if (found == null) continue;
                change.accept(found);
                return own
                        ? doc.outerHtml().getBytes(StandardCharsets.UTF_8)
                        : StrictVisitsAndAnswersTest.versioned(doc, entry, 9);
            }
        }
        throw new AssertionError(entry + " has no " + selector);
    }
}
