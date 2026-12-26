package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Stream;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Element;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

/**
 * HTML policy rule 28: the lab tables that mark by comparing never compare two units, and say so. A result that is
 * written in another unit than the reference beside it has its own unit after its number.
 */
class StrictUnitsTest {
    private static final String DIFFERENT = " [võrdlemata: erinev ühik]";
    private static final String UNCOMPARED = " [võrdlemata]";
    private static final String REFUSED = "refused";

    /** From 8.0 on an answer has the table for its first two versions alone: StrictAnswerLabsTest reads its units. */
    static Stream<String> tables() {
        return StrictRunTogetherTest.entries(StrictCatalogue.Action.UNITS)
                .filter(e -> !e.matches("[89].*vastusSaatekirjale.*"));
    }

    /** The values of a result and of its reference, and what the two cells read. */
    private record Case(String values, String reference, String result, String shown) {}

    private static String number(String value, String unit) {
        return "<value xsi:type=\"PQ\" value=\"" + value + "\" unit=\"" + unit + "\"/>";
    }

    private static String range(String low, String high, String unit) {
        return "<value xsi:type=\"IVL_PQ\" unit=\"" + unit + "\"><low value=\"" + low
                + "\" inclusive=\"true\"/><high value=\"" + high + "\" inclusive=\"true\"/></value>";
    }

    private static String bounds(String low, String lowUnit, String high, String highUnit) {
        return "<value xsi:type=\"IVL_PQ\"><low value=\"" + low + "\"" + unit(lowUnit)
                + " inclusive=\"true\"/><high value=\"" + high + "\"" + unit(highUnit)
                + " inclusive=\"true\"/></value>";
    }

    private static String unit(String unit) {
        return unit == null ? "" : " unit=\"" + unit + "\"";
    }

    private static String ratio(String numerator, String numeratorUnit, String denominator, String denominatorUnit) {
        return "<value xsi:type=\"RTO\"><numerator value=\"" + numerator + "\"" + unit(numeratorUnit)
                + "/><denominator value=\"" + denominator + "\"" + unit(denominatorUnit) + "/></value>";
    }

    private static String text(String text, String unit) {
        String written = "<value xsi:type=\"ED\">" + text + "</value>";
        return unit == null ? written : written + "<value xsi:type=\"PQ\" unit=\"" + unit + "\"/>";
    }

    /** The unit of a reference that stands on its bounds: beside it, the page shows none. */
    private static final List<Case> CASES = List.of(
            // Not compared, with the number outside the reference and within.
            new Case(number("4.0", "g/L"), range("136", "145", "mmol/L"), "4.0 g/L" + DIFFERENT, "136 - 145 mmol/L"),
            new Case(number("140", "g/L"), range("136", "145", "mmol/L"), "140 g/L" + DIFFERENT, "136 - 145 mmol/L"),
            new Case(number("11.2", "G/L"), range("3.5", "8.8", "10*9/L"), "11.2 G/L" + DIFFERENT, "3.5 - 8.8 10*9/L"),
            new Case(number("150", "U/L"), range("0", "40", "IU/L"), "150 U/L" + DIFFERENT, "0 - 40 IU/L"),
            new Case(number("4000", "mg/L"), range("35", "50", "g/L"), "4000 mg/L" + DIFFERENT, "35 - 50 g/L"),
            new Case(number("0.4", "%"), range("0.4", "0.5", "L/L"), "0.4 %" + DIFFERENT, "0.4 - 0.5 L/L"),
            new Case(
                    number("4.0", "g/L"),
                    bounds("136", "mmol/L", "145", "mmol/L"),
                    "4.0 g/L" + DIFFERENT,
                    "136 - 145 mmol/L"),
            new Case(
                    number("4.0", "g/L"),
                    bounds("136", null, "145", "mmol/L"),
                    "4.0 g/L" + DIFFERENT,
                    "136 - 145 mmol/L"),
            // A bound that cannot be compared does not matter then.
            new Case(number("4,0", "g/L"), range("136", "145", "mmol/L"), "4,0 g/L" + DIFFERENT, "136 - 145 mmol/L"),
            // Compared, and both units stand on the page when they are not written alike.
            new Case(number("11.2", "10^9/L"), range("3.5", "8.8", "10*9/L"), "11.2 10^9/L (!)", "3.5 - 8.8 10*9/L"),
            new Case(number("5.2", "10^9/L"), range("3.5", "8.8", "10*9/L"), "5.2 10^9/L", "3.5 - 8.8 10*9/L"),
            new Case(
                    number("11.2", "10^9/L"),
                    bounds("3.5", "10*9/L", "8.8", "10*9/L"),
                    "11.2 10^9/L (!)",
                    "3.5 - 8.8 10*9/L"),
            new Case(number("150", "G/L"), range("136", "145", "g/L"), "150 G/L (!)", "136 - 145 g/L"),
            new Case(
                    number("150", "mmol/L"),
                    bounds("136", "mmol/L", "145", "mmol/l"),
                    "150 mmol/L (!)",
                    "136 mmol/L - 145 mmol/l"),
            // As published, but for the unit where the reference shows none.
            new Case(number("150", "mmol/L"), range("136", "145", "mmol/L"), "150 (!)", "136 - 145 mmol/L"),
            new Case(number("140", "mmol/L"), range("136", "145", "mmol/L"), "140", "136 - 145 mmol/L"),
            new Case(number("150", " mmol/L "), range("136", "145", "mmol/L"), "150 (!)", "136 - 145 mmol/L"),
            new Case(number("150", "mmol/L"), bounds("136", "mmol/L", "145", "mmol/L"), "150 mmol/L (!)", "136 - 145"),
            new Case(number("150", "mmol/L"), bounds("136", null, "145", "mmol/L"), "150 mmol/L (!)", "136 - 145"),
            new Case(number("150", "mmol/L"), bounds("136", null, "145", null), "150 mmol/L (!)", "136 - 145"),
            new Case(number("150", ""), range("136", "145", "mmol/L"), "150 (!)", "136 - 145 mmol/L"),
            // The unit "1" names a pure number: no difference beside another name of one, but beside a real unit.
            new Case(number("0.45", "1"), range("40", "50", "%"), "0.45" + DIFFERENT, "40 - 50 %"),
            new Case(number("45", "%"), range("0.4", "0.5", "1"), "45 %" + DIFFERENT, "0.4 - 0.5 1"),
            new Case(number("5", "1"), range("0", "10", "U/L"), "5" + DIFFERENT, "0 - 10 U/L"),
            new Case(number("5", "1"), range("0", "10", "10*3{cells}/uL"), "5" + DIFFERENT, "0 - 10 10*3{cells}/uL"),
            new Case(number("1.3", "1"), range("0.9", "1.2", "1"), "1.3 (!)", "0.9 - 1.2 1"),
            new Case(number("1.3", "1"), range("0.9", "1.2", ""), "1.3 (!)", "0.9 - 1.2"),
            new Case(number("1.3", "1"), range("0.9", "1.2", "{ratio}"), "1.3 (!)", "0.9 - 1.2 {ratio}"),
            new Case(number("1.3", "1"), range("0.9", "1.2", " inr "), "1.3 (!)", "0.9 - 1.2 inr"),
            new Case(number("7.4", "1"), range("7.35", "7.45", "[pH]"), "7.4", "7.35 - 7.45 [pH]"),
            // Nobody can say what it is compared with.
            new Case(number("150", "mmol/L"), bounds("136", "mmol/L", "2.5", "g/L"), REFUSED, ""),
            new Case(number("150", ""), bounds("136", "mmol/L", "2.5", "g/L"), REFUSED, ""));

    /** Results and references written as text. 4.0 has no row for such a result by itself. */
    private static final String IN_WORDS = "<value xsi:type=\"ED\">3.5 - 7.5</value>";

    private static final List<Case> OTHER_KINDS = List.of(
            new Case(text("21.0", "%"), range("3.5", "7.5", "%"), "21.0 (!)", "3.5 - 7.5 %"),
            new Case(text(" 21.0 ", "%"), range("3.5", "7.5", "%"), "21.0 (!)", "3.5 - 7.5 %"),
            new Case(text("5.0", "%"), range("3.5", "7.5", "%"), "5.0", "3.5 - 7.5 %"),
            new Case(text("21.0", null), range("3.5", "7.5", "%"), "21.0 (!)", "3.5 - 7.5 %"),
            new Case(text("21.0", "g/L"), range("3.5", "7.5", "%"), "21.0 g/L" + DIFFERENT, "3.5 - 7.5 %"),
            // The value with the unit alone comes first.
            new Case(
                    "<value xsi:type=\"PQ\" unit=\"g/L\"/>" + text("21.0", null),
                    range("3.5", "7.5", "%"),
                    "21.0 g/L" + DIFFERENT,
                    "3.5 - 7.5 %"),
            new Case(text("negatiivne", "g/L"), range("3.5", "7.5", "%"), "negatiivne" + UNCOMPARED, "3.5 - 7.5 %"),
            // A comma is a decimal sign, but not where it can mean a thousand.
            new Case(text("9,5", "%"), range("3.5", "7.5", "%"), "9,5 (!)", "3.5 - 7.5 %"),
            new Case(text("3,5", "%"), range("3.5", "7.5", "%"), "3,5", "3.5 - 7.5 %"),
            new Case(text("0,125", null), range("3.5", "7.5", "%"), "0,125 (!)", "3.5 - 7.5 %"),
            new Case(text("-0,125", null), range("3.5", "7.5", "%"), "-0,125 (!)", "3.5 - 7.5 %"),
            new Case(text("1,234", "%"), range("3.5", "7.5", "%"), "1,234" + UNCOMPARED, "3.5 - 7.5 %"),
            new Case(text("+1,234", null), range("3.5", "7.5", "%"), "+1,234" + UNCOMPARED, "3.5 - 7.5 %"),
            new Case(text("&lt;5", "%"), range("3.5", "7.5", "%"), "<5" + UNCOMPARED, "3.5 - 7.5 %"),
            new Case(text("&gt;100", null), range("3.5", "7.5", "%"), ">100" + UNCOMPARED, "3.5 - 7.5 %"),
            new Case(text("1 000", null), range("3.5", "7.5", "%"), "1 000" + UNCOMPARED, "3.5 - 7.5 %"),
            new Case(text("&lt;5", "g/L"), range("3.5", "7.5", "%"), "<5 g/L" + DIFFERENT, "3.5 - 7.5 %"),
            // Beside a text the page compares the two as texts.
            new Case(text("&lt;5", null), "<value xsi:type=\"ED\">vt markust</value>", "<5" + UNCOMPARED, "vt markust"),
            new Case(text("5 ml", null), "<value xsi:type=\"ED\">vt markust</value>", "5 ml (!)", "vt markust"),
            // A reference written as text; StrictLabRowsTest has the texts that are certain and those that are not.
            new Case(number("5.0", "%"), IN_WORDS, "5.0 %", "3.5 - 7.5"),
            new Case(number("9.5", ""), IN_WORDS, "9.5 (!)", "3.5 - 7.5"),
            new Case(text("5.0", "%"), IN_WORDS, "5.0 %", "3.5 - 7.5"),
            new Case(text("&lt;5", null), IN_WORDS, "<5" + UNCOMPARED, "3.5 - 7.5"),
            new Case(text("4\u00A05", null), range("3.5", "7.5", "%"), "4~5" + UNCOMPARED, "3.5 - 7.5 %"),
            new Case(text("4\u200B5", null), range("3.5", "7.5", "%"), "4|5" + UNCOMPARED, "3.5 - 7.5 %"),
            new Case(text("INF", null), range("3.5", "7.5", "%"), "INF" + UNCOMPARED, "3.5 - 7.5 %"));

    private static final String CODED = "<value xsi:type=\"CD\" code=\"POS\" displayName=\"positiivne\"/>";

    private static String coded(String code) {
        return "<value xsi:type=\"CD\" code=\"" + code + "\" displayName=\"negatiivne\"/>";
    }

    /** Bounds and ratios. */
    private static final List<Case> SHAPES = List.of(
            new Case(
                    "<value xsi:type=\"IVL_PQ\"><high value=\"12\" unit=\"l/min\"/></value>",
                    "<value unit=\"mL/min\"><high value=\"4\" inclusive=\"true\"/></value>",
                    "<12 l/min" + DIFFERENT,
                    "<=4 mL/min"),
            new Case(
                    ratio("1", "mg", "80", "mL"),
                    ratio("1", "g", "40", "mL"),
                    "1:80 mg / mL" + DIFFERENT,
                    "1:40 g / mL"),
            new Case(
                    ratio("1", null, "80", "mL"), ratio("1", null, "40", "L"), "1:80 1 / mL" + DIFFERENT, "1:40 1 / L"),
            new Case(ratio("1", null, "80", null), ratio("1", null, "40", null), "1:80 (!)", "1:40"),
            new Case(
                    "<value xsi:type=\"IVL_PQ\"><low value=\"10\" unit=\"l/min\"/><high value=\"12\" unit=\"g\"/></value>",
                    "<value unit=\"l/min\"><high value=\"4\" inclusive=\"true\"/></value>",
                    REFUSED,
                    ""));

    /** 4.0 has no comparison for them. */
    private static final List<Case> SHAPES_OF_40 = SHAPES.stream()
            .map(c -> c.result().equals("1:80 (!)")
                    ? new Case(c.values(), c.reference(), "1:80" + UNCOMPARED, c.shown())
                    : c)
            .toList();

    /** The document with this result alone in its row. */
    private static byte[] only(String entry, String values, String reference) throws Exception {
        java.util.function.Consumer<Element> change = value -> {
            Element analysis = value.parent().parent().parent();
            analysis.select("> referenceRange").remove();
            if (reference != null)
                analysis.append(
                        "<referenceRange><observationRange>" + reference + "</observationRange></referenceRange>");
            String code = value.closest("procedure").selectFirst("> code").attr("code");
            value.closest("entry")
                    .siblingElements()
                    .select("> procedure > code")
                    .forEach(e -> {
                        if (e.attr("code").equals(code)) e.closest("entry").remove();
                    });
            value.after(values);
            value.remove();
            analysis.attr("forge-test", "row");
        };
        return entry.contains("vastusSaatekirjale")
                ? StrictRunTogetherTest.changed(entry, StrictRunTogetherTest.LAB + " > value[value]", change)
                : StrictRunTogetherTest.at(entry, 5, StrictRunTogetherTest.GRID, change);
    }

    /** Every cell of the lab tables. */
    private static List<String> cells(byte[] cda) throws Exception {
        String html = CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html();
        // Text() leaves out a character that nobody sees.
        return Jsoup.parse(html.replace("\u200B", "|").replaceAll("\u00A0|&nbsp;|&#160;|&#xa0;", "~"))
                .select("td")
                .eachText();
    }

    /** The tables of 6.0 to 7.0 compare nothing. */
    private static boolean marks(String entry) {
        return entry.compareTo("6") < 0;
    }

    /** The result as such a table reads it. */
    private static String unmarked(String result) {
        return result.replace(" (!)", "").replace(UNCOMPARED, "");
    }

    private static List<String> wrong(String entry, List<Case> all) throws Exception {
        var wrong = new ArrayList<String>();
        List<Case> cases = marks(entry)
                ? all
                : all.stream()
                        .map(c -> new Case(c.values(), c.reference(), unmarked(c.result()), c.shown()))
                        .toList();
        for (Case c : cases) {
            byte[] cda = only(entry, c.values(), c.reference());
            try {
                List<String> cells = cells(cda);
                if (c.result().equals(REFUSED)) {
                    if (!cells.contains(StrictRunTogetherTest.WORDS)) wrong.add(c + " has no words: " + cells);
                    if (cells.contains("150")) wrong.add(c + " is shown as if it were compared");
                } else if (!cells.contains(c.result()) || !cells.contains(c.shown()))
                    wrong.add(c.result() + " | " + c.shown() + " reads "
                            + cells.stream()
                                    .filter(x ->
                                            x.matches("(?s)[<>=]*(" + c.shown().replaceAll("[^0-9.].*", "") + "|"
                                                    + c.result().replaceAll("[ (\\[].*", "") + ").{0,60}"))
                                    .limit(6)
                                    .toList());
            } catch (CdaXmlException refusal) {
                wrong.add(c + ": " + refusal.getMessage());
            }
        }
        return wrong;
    }

    @ParameterizedTest
    @MethodSource("tables")
    void aNumberIsComparedInItsOwnUnitAlone(String entry) throws Exception {
        assertEquals(List.of(), wrong(entry, CASES), entry);
        assertEquals(List.of(), wrong(entry, OTHER_KINDS), entry);
        assertEquals(List.of(), wrong(entry, entry.startsWith("4.") ? SHAPES_OF_40 : SHAPES), entry);
    }

    /** The published page leaves out the row of a result that is no number, and the number of an upper bound alone. */
    @Test
    void theTableOf40ShowsEveryKindOfResult() throws Exception {
        String entry = "4.0/epikriis.xsl",
                upper = "<value unit=\"mmol/L\"><high value=\"140.5\" inclusive=\"true\"/></value>";
        assertEquals(
                List.of(),
                wrong(
                        entry,
                        List.of(
                                new Case(number("150.1", "mmol/L"), upper, "150.1 (!)", "<=140.5 mmol/L"),
                                new Case(number("140.5", "mmol/L"), upper, "140.5", "<=140.5 mmol/L"),
                                new Case(CODED, range("3.5", "7.5", "%"), "positiivne" + UNCOMPARED, "3.5 - 7.5 %"),
                                new Case(CODED, coded("POS"), "positiivne", "negatiivne"),
                                new Case(CODED, coded("NEG"), "positiivne" + UNCOMPARED, "negatiivne"),
                                new Case(text("5", null), coded("NEG"), "5" + UNCOMPARED, "negatiivne"),
                                new Case(
                                        CODED, "<value xsi:type=\"ED\">positiivne</value>", "positiivne", "positiivne"),
                                new Case(
                                        "<value xsi:type=\"IVL_PQ\"><low value=\"500\" inclusive=\"true\"/></value>",
                                        range("3", "41", "U/L"),
                                        ">=500 (!)",
                                        "3 - 41 U/L"),
                                new Case(
                                        "<value xsi:type=\"IVL_PQ\"><low value=\"5\"/><high value=\"12\"/></value>",
                                        upper,
                                        "5 - 12",
                                        "<=140.5 mmol/L"),
                                new Case(
                                        ratio("1", null, "80", null),
                                        "<value xsi:type=\"RTO\"><numerator><high value=\"1\" inclusive=\"true\"/></numerator>"
                                                + "<denominator><high value=\"40\"/></denominator></value>",
                                        "1:80" + UNCOMPARED,
                                        "<=1:40"))));
        // No words beside a result that says nothing.
        String empty = "<value xsi:type=\"PQ\" unit=\"%\"/>";
        for (String page : List.of(entry, "5.0/epikriis.xsl"))
            assertEquals(
                    List.of(),
                    cells(only(page, empty, IN_WORDS)).stream()
                            .filter(c -> c.contains("[võrdlemata"))
                            .filter(c -> !c.matches("(<|>|1:).*"))
                            // Of the sample itself: its range is diagnostic, not normal.
                            .filter(c -> !c.equals("7.68 [võrdlemata]"))
                            .toList());
        // Without a reference the row stands as well.
        assertTrue(cells(only(entry, text("negatiivne", null), null)).contains("negatiivne"));
        assertTrue(cells(only(entry, CODED, null)).contains("positiivne"));
    }

    /** The list that the product owner decided, and pairs that are not on it. */
    @Test
    void theSpellingsOfOneUnitAreCompared() throws Exception {
        String[][] pairs = {
            {"mmol / L", "mmol/L"},
            {"mmol\u00A0/L", "mmol/L"},
            {"mmol/l", "mmol/L"},
            {"10^9/L", "10*9/L"},
            {"10E9/L", "10*9/L"},
            {"10\u2079/L", "10*9/L"},
            {"x10^9/L", "10*9/L"},
            {"\u00D710\u2079/L", "10*9/L"},
            {"\u00B5mol/L", "\u03BCmol/L"},
            {"umol/L", "\u00B5mol/L"},
            {"mcg/L", "\u00B5g/L"},
            {"\u00B5IU/mL", "u[iU]/mL"},
            {"mmol\u2044L", "mmol/L"},
            {"mmol\u2215L", "mmol/L"},
            {"1/min", "/min"},
            {"\u00B5[iU]/mL", "u[iU]/mL"},
            {"mm[Hg]", "mmHg"},
            {"\u00B0C", "Cel"},
            {"[iU]/L", "IU/L"},
            {"G/L", "g/L"}
        };
        var wrong = new ArrayList<String>();
        for (String[] pair : pairs)
            for (int i = 0; i < 2; i++) {
                var cells = cells(only("5.2/epikriis.xsl", number("150", pair[i]), range("136", "145", pair[1 - i])));
                if (cells.stream().noneMatch(x -> x.startsWith("150 ") && x.endsWith(" (!)"))) wrong.add(pair[i]);
            }
        for (String[] pair : new String[][] {
            {"U/L", "IU/L"}, {"RÜ/L", "IU/L"}, {"TÜ/L", "IU/L"}, {"mg/L", "ug/L"}, {"10*9/L", "10*12/L"}, {"L", "mL"}
        }) {
            var cells = cells(only("5.2/epikriis.xsl", number("150", pair[0]), range("136", "145", pair[1])));
            if (!cells.contains("150 " + pair[0] + DIFFERENT)) wrong.add(pair[0] + " is " + pair[1]);
        }
        assertEquals(List.of(), wrong);
    }

    @ParameterizedTest
    @MethodSource("tables")
    void theWordsAreInTheLanguageOfTheDocument(String entry) throws Exception {
        String cda =
                new String(only(entry, number("4.0", "g/L"), range("136", "145", "mmol/L")), StandardCharsets.UTF_8);
        for (String[] one : new String[][] {
            {"ENG", " [not compared: different unit]"},
            {"rus", " [не сравнивалось: другая единица]"},
            {"EST", DIFFERENT},
            {"FIN", DIFFERENT}
        }) {
            var doc = Jsoup.parse(cda, "", org.jsoup.parser.Parser.xmlParser());
            doc.outputSettings().prettyPrint(false);
            doc.selectFirst("ClinicalDocument > languageCode").attr("code", one[0]);
            assertTrue(cells(doc.outerHtml().getBytes(StandardCharsets.UTF_8)).contains("4.0 g/L" + one[1]), one[0]);
        }
    }

    /** The first result has the reference that the row shows; the second is of another day. */
    static Stream<String> grids() {
        return tables().filter(e -> !e.contains("vastusSaatekirjale"));
    }

    @ParameterizedTest
    @MethodSource("grids")
    void aResultOfAnotherDayShowsItsUnitBesideTheReferenceOfTheRow(String entry) throws Exception {
        String reference = range("136", "145", "mmol/L");
        String[][] cases = {
            // The first result, the second, the reference of the first, that of the second, and what the cells read.
            {number("150", "mmol/L"), number("4.0", "g/L"), reference, reference, "150 (!)", "4.0 g/L" + DIFFERENT},
            {number("4.0", "g/L"), number("150", "mmol/L"), reference, reference, "4.0 g/L" + DIFFERENT, "150 (!)"},
            {number("150", "mmol/L"), number("151", "mmol/l"), reference, reference, "150 (!)", "151 mmol/l (!)"},
            // Without any reference two units would be read as one.
            {number("150", "mmol/L"), number("4.0", "g/L"), null, null, "150 mmol/L", "4.0 g/L"},
            {number("150", "mmol/L"), number("151", "mmol/L"), null, null, "150 mmol/L", "151 mmol/L"},
        };
        for (String[] c : cases) {
            byte[] cda = twoDays(entry, c);
            List<String> cells = cells(cda);
            if (!marks(entry)) for (int k : new int[] {4, 5}) c[k] = c[k].replace(" (!)", "");
            assertTrue(cells.contains(c[4]) && cells.contains(c[5]), entry + " " + c[4] + " | " + c[5] + ": " + cells);
        }
    }

    /** A result with another reference than the first, or with none, stands in a row of its own, once and beside its own. */
    @ParameterizedTest
    @MethodSource("grids")
    void aResultWhoseReferenceTheRowDoesNotShowHasARowOfItsOwn(String entry) throws Exception {
        String first = number("150", "mmol/L"), second = number("151", "mmol/L");
        String sodium = range("136", "145", "mmol/L");
        String[][] cases = {
            {first, second, sodium, null},
            {first, second, null, sodium},
            {first, second, sodium, range("136", "145", "")},
            {first, second, sodium, range("136", "145", "g/L")},
            {first, second, range("136", "145", "1"), range("136", "145", "%")}
        };
        for (String[] c : cases) {
            byte[] cda = twoDays(entry, c);
            ownRows(cda, c);
        }
    }

    /**
     * A table that compares nothing has no other sign that two results of a row are in different units; and in every
     * table two results without a reference share a row only in one unit.
     */
    @ParameterizedTest
    @MethodSource("grids")
    void aResultInAnotherUnitHasARowOfItsOwn(String entry) throws Exception {
        String sodium = range("136", "145", "mmol/L");
        String[][] cases = {
            // The first result, the second, the reference of both, the rows, and what the second cell reads.
            {number("150", "mmol/L"), number("4.0", "g/L"), sodium, "2", "4.0 g/L" + DIFFERENT},
            {number("150", "mmol/L"), number("4.0", "1"), sodium, "2", "4.0" + DIFFERENT},
            {number("150", "mmol/L"), number("4.0", "g/L"), null, "2", "4.0 g/L"},
            {number("150", "mmol/L"), number("4.0", ""), null, "2", "4.0"},
            {number("150", "mmol/L"), number("4.0", "mmol/L"), sodium, "1", "4.0"},
            {number("150", "mmol/L"), number("4.0", "mmol/l"), sodium, "1", "4.0 mmol/l"},
            {number("150", "mmol/L"), number("4.0", ""), sodium, "1", "4.0"},
            {number("150", "mmol/L"), number("4.0", "mmol/L"), null, "1", "4.0 mmol/L"},
        };
        for (String[] c : cases) {
            byte[] cda = twoDays(entry, new String[] {c[0], c[1], c[2], c[2]});
            var rows = new java.util.LinkedHashSet<>(resultRows(cda, "150"));
            assertEquals(1, rows.size());
            String where = entry + " " + c[1] + " " + c[2] + " " + rows;
            assertEquals(
                    marks(entry) && c[2] != null || c[3].equals("1"),
                    rows.iterator().next().select("> td:gt(3)").eachText().stream()
                            .anyMatch(t -> t.startsWith("4.0")),
                    where);
            if (!marks(entry) || c[2] == null) {
                Element own = resultRows(cda, "4.0").get(0);
                assertTrue(own.select("> td").eachText().contains(c[4]), where + own);
                assertEquals(
                        c[2] == null ? "" : "136 - 145 mmol/L",
                        own.select("> td").get(3).text(),
                        where);
            }
        }
    }

    /** 4.0 has a row for each reference, and each result stands beside its own. */
    private static void ownRows(byte[] cda, String[] c) throws Exception {
        var rows = Jsoup.parse(
                        CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html())
                .select("tr");
        for (int i : new int[] {0, 1}) {
            String result = i == 0 ? "150" : "151";
            var own = rows.stream()
                    .filter(r -> r.select("> td:gt(3)").eachText().stream().anyMatch(t -> t.startsWith(result)))
                    .toList();
            assertEquals(1, own.size(), result + " of " + List.of(c[0], c[1]));
            String reference = own.get(0).select("> td").get(3).text();
            assertEquals(c[2 + i] == null, reference.isEmpty(), result + " beside " + reference);
            if (c[2 + i] != null) assertTrue(reference.startsWith("136 - 145"), reference);
        }
    }

    private static byte[] twoDays(String entry, String[] c) throws Exception {
        var doc = Jsoup.parse(
                new String(only(entry, c[0], c[2]), StandardCharsets.UTF_8), "", org.jsoup.parser.Parser.xmlParser());
        doc.outputSettings().prettyPrint(false);
        Element analysis = doc.selectFirst("[forge-test]");
        Element first = analysis.closest("entry");
        Element second = first.clone();
        first.after(second);
        for (Element e : second.getAllElements())
            if (e.normalName().endsWith("effectivetime") && e.hasAttr("value")) e.attr("value", "20200102");
        Element other = second.selectFirst("[forge-test]");
        other.select("> referenceRange").remove();
        if (c[3] != null)
            other.append("<referenceRange><observationRange>" + c[3] + "</observationRange></referenceRange>");
        Element observation = other.selectFirst("> entryRelationship > observation");
        observation.select("> value").remove();
        observation.append(c[1]);
        return doc.outerHtml().getBytes(StandardCharsets.UTF_8);
    }

    /** The page shows the reference of the first analysis also when that has no result; here it lends it to no other. */
    @ParameterizedTest
    @MethodSource("grids")
    void theReferenceOfAnAnalysisWithoutAResultIsNotThatOfAnother(String entry) throws Exception {
        if (entry.startsWith("4.")) return; // It has a row for each reference.
        byte[] cda = twoDays(entry, new String[] {
            number("150", "mmol/L"), number("4.0", "g/L"), range("137", "146", "mmol/L"), range("3", "5", "g/L")
        });
        // A named parameter has a row of its own; "ANA" stands for none, and the row is that of the analysis.
        for (boolean named : new boolean[] {true, false}) {
            var doc = Jsoup.parse(new String(cda, StandardCharsets.UTF_8), "", org.jsoup.parser.Parser.xmlParser());
            doc.outputSettings().prettyPrint(false);
            if (!named)
                for (Element analysis : doc.select("[forge-test]")) {
                    analysis.selectFirst("> code").attr("code", "ANA");
                    for (Element other : List.copyOf(analysis.parent().siblingElements()))
                        if (other.normalName().equals("entryrelationship")) other.remove();
                }
            assertTrue(
                    doc.selectFirst("[forge-test] > code").attr("code").equals("ANA") != named, "the code of the row");
            doc.selectFirst("[forge-test] > entryRelationship").remove();
            var rows = resultRows(doc.outerHtml().getBytes(StandardCharsets.UTF_8), "4.0");
            assertEquals(1, rows.size(), entry + " " + named);
            assertTrue(rows.get(0).text().contains("3 - 5 g/L"), entry + " " + named + rows);
            assertEquals(
                    List.of(),
                    rows.get(0)
                            .ownerDocument()
                            .select("tr:not(:has(tr)):contains(137 - 146)")
                            .eachText(),
                    entry + " " + named);
        }
    }

    private static List<Element> resultRows(byte[] cda, String result) throws Exception {
        return Jsoup.parse(
                        CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html())
                .select("tr")
                .stream()
                .filter(r -> r.select("> td:gt(3)").eachText().stream().anyMatch(t -> t.startsWith(result)))
                .toList();
    }

    /** Three days, the first and the last with one reference: two rows, with each result in the column of its day. */
    @ParameterizedTest
    @MethodSource("grids")
    void resultsWithOneReferenceShareTheirRow(String entry) throws Exception {
        for (boolean named : new boolean[] {true, false}) {
            var doc = Jsoup.parse(
                    new String(
                            twoDays(entry, new String[] {
                                number("150", "mmol/L"),
                                number("151", "mmol/L"),
                                range("136", "145", "mmol/L"),
                                range("130", "140", "mmol/L")
                            }),
                            StandardCharsets.UTF_8),
                    "",
                    org.jsoup.parser.Parser.xmlParser());
            doc.outputSettings().prettyPrint(false);
            Element first = doc.selectFirst("[forge-test]").closest("entry");
            Element third = first.clone();
            first.nextElementSibling().after(third);
            for (Element e : third.getAllElements())
                if (e.normalName().endsWith("effectivetime") && e.hasAttr("value")) e.attr("value", "20200103");
            third.select("[forge-test] value[value=150]").attr("value", "152");
            if (!named)
                for (Element analysis : doc.select("[forge-test]")) {
                    analysis.selectFirst("> code").attr("code", "ANA");
                    for (Element other : List.copyOf(analysis.parent().siblingElements()))
                        if (other.normalName().equals("entryrelationship")) other.remove();
                }
            byte[] cda = doc.outerHtml().getBytes(StandardCharsets.UTF_8);
            Element one = resultRows(cda, "150").get(0),
                    two = resultRows(cda, "151").get(0);
            String where = entry + " " + named + " " + one + two;
            assertEquals(1, resultRows(cda, "150").size(), where);
            assertEquals(1, resultRows(cda, "151").size(), where);
            assertTrue(one.text().contains("136 - 145") && one.text().contains("152"), where);
            assertTrue(two.text().contains("130 - 140"), where);
            assertEquals(two.html(), one.nextElementSibling().html(), "one after the other");
            assertEquals(one.childrenSize(), two.childrenSize(), where);
            // The cells of the other days are empty, without a line for a result that stands elsewhere.
            assertEquals(
                    1,
                    two.select("> td:gt(3)").stream()
                            .filter(td -> !td.text().isBlank())
                            .count(),
                    where);
            assertEquals(
                    2,
                    one.select("> td:gt(3)").stream()
                            .filter(td -> !td.text().isBlank())
                            .count(),
                    where);
            assertEquals(one.select("hr").size(), 2 * two.select("hr").size(), where);
        }
    }

    /** The unit of the reference stands on its bounds, and only the result of the second day writes it otherwise. */
    @ParameterizedTest
    @MethodSource("grids")
    void theReferenceHasItsUnitForAnyResultOfItsRow(String entry) throws Exception {
        String reference = bounds("136", "mmol/L", "145", "mmol/L");
        List<String> cells = cells(
                twoDays(entry, new String[] {number("150", "mmol/L"), number("151", "mmol/l"), reference, reference}));
        String mark = marks(entry) ? " (!)" : "";
        assertTrue(cells.containsAll(List.of("150" + mark, "151 mmol/l" + mark, "136 - 145 mmol/L")), entry + cells);
        assertTrue(!cells.contains("136 - 145"), "a reference without its unit " + entry);
    }
}
