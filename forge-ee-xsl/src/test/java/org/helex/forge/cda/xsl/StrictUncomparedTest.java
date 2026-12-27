package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.TreeSet;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Element;
import org.junit.jupiter.api.Test;

/**
 * Pairs of a result and a reference that nothing can compare (product owner, 2026-12-24). They read the same in every lab
 * table that marks a result: the older ones of 4.0 to 5.2 and the shared one of 8.0 to 9.0.
 */
class StrictUncomparedTest {

    private static final String UNREADABLE = "[ei saa töödelda]";
    private static final String NOT = " [võrdlemata]", MARK = " (!)";
    private static final String NEGATIVE = text("negatiivne"),
            BY_AGE = text("vanusest sõltuv"),
            NEGATIVE_CODE = code("N", "negatiivne"),
            RANGE = value("<low value=\"100\" inclusive=\"true\"/><high value=\"200\" inclusive=\"true\"/>"),
            TO_FIVE = value("<high value=\"5\" inclusive=\"true\"/>"),
            RATIO = value("<numerator value=\"1\"/><denominator value=\"40\"/>");

    private static String text(String said) {
        return "<value xsi:type=\"ST\">" + said + "</value>";
    }

    private static String code(String code, String name) {
        return "<value xsi:type=\"CD\" code=\"" + code + "\" displayName=\"" + name + "\"/>";
    }

    static String value(String inside) {
        return "<value>" + inside + "</value>";
    }

    static String number(String number) {
        return "<value xsi:type=\"PQ\" value=\"" + number + "\"/>";
    }

    /** The result, its reference, and what the cell of the result says. */
    record Pair(String result, String reference, String said) {}

    /** A plain number and bounds beside a reference in words. The page marks each, since the two texts differ. */
    @Test
    void aNumberBesideAReferenceInWordsIsNotCompared() throws Exception {
        var pairs = new ArrayList<Pair>();
        for (String reference : List.of(NEGATIVE, BY_AGE, NEGATIVE_CODE)) {
            pairs.add(new Pair(number("4.0"), reference, "4.0" + NOT));
            pairs.add(new Pair(text("4.0"), reference, "4.0" + NOT));
            pairs.add(new Pair(TO_FIVE, reference, "<=5" + NOT));
            pairs.add(new Pair(text("&lt;=5"), reference, "<=5" + NOT));
            pairs.add(new Pair(text("3 - 5"), reference, "3 - 5" + NOT));
        }
        assertRead(pairs);
    }

    /** They can be a true finding, and a mark that is taken away is the worse mistake. */
    @Test
    void anotherTextWithADigitAndARatioKeepTheirMark() throws Exception {
        assertRead(List.of(
                new Pair(text("1+"), NEGATIVE, "1+" + MARK),
                new Pair(text("2+"), BY_AGE, "2+" + MARK),
                new Pair(text("1:40"), NEGATIVE, "1:40" + MARK),
                new Pair(RATIO, NEGATIVE, "1:40" + MARK)));
    }

    /** A word cannot be compared with bounds. Beside other words the page cannot tell a finding from none. */
    @Test
    void aResultInWordsIsNotComparedWithBounds() throws Exception {
        assertRead(List.of(
                new Pair(NEGATIVE, RANGE, "negatiivne" + NOT),
                new Pair(text("positiivne"), RANGE, "positiivne" + NOT),
                new Pair(code("P", "positiivne"), RANGE, "positiivne" + NOT),
                new Pair("<value xsi:type=\"ED\">positiivne</value>", RANGE, "positiivne" + NOT),
                new Pair(NEGATIVE, TO_FIVE, "negatiivne" + NOT),
                new Pair(NEGATIVE, text("100 - 200"), "negatiivne" + NOT),
                new Pair(NEGATIVE, NEGATIVE, "negatiivne"),
                new Pair(NEGATIVE, BY_AGE, "negatiivne" + MARK),
                new Pair(text("positiivne"), NEGATIVE, "positiivne" + MARK)));
    }

    /** A known limit: the script of 8.0 to 9.0 never marks a text of the type ED, and the older tables do. */
    @Test
    void aTextOfTheTypeEdBesideWordsReadsAsPublished() throws Exception {
        var documents = StrictAttributeResultsTest.laboratories();
        var wrong = new ArrayList<String>();
        var tables = new TreeSet<String>();
        for (String entry : documents.keySet()) {
            if (entry.endsWith("/main.xsl") || !entry.matches("[4589].*")) continue;
            for (String said : List.of("positiivne", "1+")) {
                var pair = new Pair("<value xsi:type=\"ED\">" + said + "</value>", NEGATIVE, "");
                Element row = row(documents.get(entry).clone(), entry, pair);
                if (row == null) continue;
                tables.add(entry);
                List<String> cells = row.select("> td").eachText();
                if (!cells.contains(entry.matches("[45].*") ? said + MARK : said)) wrong.add(entry + ": " + cells);
            }
        }
        assertEquals("", String.join("\n", wrong));
        assertTrue(tables.stream().anyMatch(t -> t.startsWith("5")), tables.toString());
        assertTrue(tables.stream().anyMatch(t -> t.startsWith("9")), tables.toString());
    }

    /** Bounds beside two bounds: shown always, and compared when they are closed and wholly inside or outside. */
    @Test
    void boundsBesideTwoBounds() throws Exception {
        assertRead(List.of(
                new Pair(TO_FIVE, RANGE, "<=5" + MARK),
                new Pair(value("<low value=\"300\" inclusive=\"true\"/>"), RANGE, ">=300" + MARK),
                new Pair(value("<low value=\"150\"/><high value=\"250\"/>"), RANGE, "150..250" + NOT),
                new Pair(value("<low value=\"120\"/><high value=\"150\"/>"), RANGE, "120..150"),
                new Pair(value("<low value=\"100\"/><high value=\"200\"/>"), RANGE, "100..200"),
                new Pair(value("<low value=\"300\"/><high value=\"400\"/>"), RANGE, "300..400" + MARK),
                new Pair(value("<low value=\"120\"/><high value=\"150\"/>"), text("100 - 200"), "120..150"),
                new Pair(value("<low value=\"300\"/><high value=\"400\"/>"), text("100 - 200"), "300..400" + MARK)));
    }

    static String end(String name, int value, String inclusive) {
        return "<" + name + " value=\"" + value + "\"" + (inclusive.isEmpty() ? "" : " inclusive=\"" + inclusive + "\"")
                + "/>";
    }

    /**
     * A result with a sign, on each side of its bounds and exactly on them (provisional, 2026-12-26): certainly outside
     * it is marked, certainly inside not, and one that can be either says that it was not compared.
     */
    @Test
    void aResultWithASignIsMarkedWhenItIsCertainlyOutside() throws Exception {
        String within = "3 to 9 inclusive", open = "3 to 9 exclusive", silent = "3 to 9";
        var references = Map.of(
                within,
                end("low", 3, "true") + end("high", 9, "true"),
                open,
                end("low", 3, "false") + end("high", 9, "false"),
                silent,
                end("low", 3, "") + end("high", 9, ""),
                "<=9",
                end("high", 9, "true"),
                "<9",
                end("high", 9, "false"),
                ">=3",
                end("low", 3, "true"),
                ">3",
                end("low", 3, "false"));
        var pairs = new ArrayList<Pair>();
        for (String line : """
                3 to 9 inclusive: <2! <3! <4? <9? <10? <=2! <=3? <=4? <=9? >10! >9! >8? >3? >2? >=10! >=9? >=8? >=3?
                3 to 9 exclusive: <2! <3! <4? <9? <=2! <=3! <=4? >10! >9! >8? >3? >=10! >=9! >=8?
                3 to 9: <2! <3! <4? <=2! <=3? <=4? >10! >9! >8? >=10! >=9? >=8?
                <=9: <8 <9 <10! <=8 <=9 <=10! >8? >9! >10! >=8? >=9? >=10!
                <9: <8 <9 <10! <=8 <=9! <=10! >8? >9! >=8? >=9! >=10!
                >=3: >4 >3 >2! >=4 >=3 >=2! <4? <3! <2! <=4? <=3? <=2!
                >3: >4 >3 >2! >=4 >=3! >=2! <4? <3! <=4? <=3! <=2!
                """.lines().toList()) {
            String reference = value(references.get(line.split(": ")[0]));
            for (String one : line.split(": ")[1].split(" ")) {
                String result = one.replaceAll("[!?]", "");
                pairs.add(new Pair(
                        value(end(
                                result.startsWith("<") ? "high" : "low",
                                Integer.parseInt(result.replaceAll("[^0-9]", "")),
                                "" + result.contains("="))),
                        reference,
                        result + (one.endsWith("!") ? MARK : one.endsWith("?") ? NOT : "")));
            }
        }
        assertEquals(90, pairs.size());
        // One written as a text is not compared, also when it lies outside for certain (product owner, 2026-12-22).
        String reference = value(end("low", 3, "true") + end("high", 9, "true"));
        for (String said : List.of("&lt;2", "&lt;=2", "&gt;10", "&gt;=100"))
            pairs.add(new Pair(text(said), reference, said.replace("&lt;", "<").replace("&gt;", ">") + NOT));
        assertRead(pairs);
    }

    /** A result with two ends beside one bound: marked as soon as it reaches beyond, on whichever side it begins. */
    @Test
    void aResultWithTwoEndsThatCrossesOneBoundIsMarked() throws Exception {
        String most = value(end("high", 9, "true")),
                least = value(end("low", 3, "true")),
                both = value(end("low", 3, "true") + end("high", 9, "true"));
        var pairs = new ArrayList<Pair>();
        for (String said : List.of("8 - 12", "1 - 12"))
            for (String reference : List.of(most, both))
                pairs.add(new Pair(between(said), reference, said + (reference.equals(most) ? MARK : NOT)));
        pairs.add(new Pair(between("1 - 5"), least, "1 - 5" + MARK));
        pairs.add(new Pair(between("1 - 5"), both, "1 - 5" + NOT));
        pairs.add(new Pair(between("4 - 9"), most, "4 - 9"));
        pairs.add(new Pair(between("3 - 12"), least, "3 - 12"));
        assertRead(pairs);
    }

    private static String between(String said) {
        String[] ends = said.split(" - ");
        return value(end("low", Integer.parseInt(ends[0]), "true") + end("high", Integer.parseInt(ends[1]), "true"))
                .replace(" inclusive=\"true\"", "");
    }

    /**
     * "No lower limit" and "no upper limit", as HL7 writes them, are no ends: the reference reads and compares like the one
     * bound that it has. A result with any end that has no number is as certain as its other end.
     */
    @Test
    void anEndWithoutAValueIsNoEnd() throws Exception {
        String nine = end("high", 9, "true"), three = end("low", 3, "true");
        var pairs = new ArrayList<Pair>();
        String most = value("<low nullFlavor=\"NINF\"/>" + nine), least = value(three + "<high nullFlavor=\"PINF\"/>");
        for (String number : List.of("5", "9")) pairs.add(new Pair(number(number), most, number));
        pairs.add(new Pair(text("5"), most, "5"));
        pairs.add(new Pair(number("12"), most, "12" + MARK));
        pairs.add(new Pair(value(end("high", 5, "true")), most, "<=5"));
        pairs.add(new Pair(value(end("low", 5, "true")), most, ">=5" + NOT));
        pairs.add(new Pair(value(end("low", 10, "true")), most, ">=10" + MARK));
        pairs.add(new Pair(between("4 - 5"), most, "4 - 5"));
        pairs.add(new Pair(between("10 - 12"), most, "10 - 12" + MARK));
        for (String number : List.of("3", "12")) pairs.add(new Pair(number(number), least, number));
        pairs.add(new Pair(number("2"), least, "2" + MARK));
        pairs.add(new Pair(value(end("high", 2, "true")), least, "<=2" + MARK));
        for (String none : List.of("<low nullFlavor=\"NINF\"/>", "<low nullFlavor=\"UNK\"/>", "<low/>")) {
            pairs.add(new Pair(value(none + end("high", 2, "true")), value(three + nine), "<=2" + MARK));
            pairs.add(new Pair(value(none + end("high", 5, "true")), value(three + nine), "<=5" + NOT));
        }
        assertRead(pairs);

        var documents = StrictAttributeResultsTest.laboratories();
        var wrong = new ArrayList<String>();
        for (String entry : documents.keySet()) {
            if (entry.endsWith("/main.xsl")) continue;
            for (String[] open : new String[][] {
                {"<low nullFlavor=\"NINF\"/>" + nine, "<=9"}, {three + "<high nullFlavor=\"PINF\"/>", ">=3"}
            }) {
                Element row = row(documents.get(entry).clone(), entry, new Pair(number("5"), value(open[0]), ""));
                if (row != null && !row.select("> td").eachText().contains(open[1]))
                    wrong.add(entry + ": " + row.text());
            }
        }
        assertEquals("", String.join("\n", wrong));
    }

    /** The ways to write a lower or an upper end that has no number and does not say that there is no limit. */
    private static List<String> unknown(String side) {
        return List.of(
                "<" + side + " nullFlavor=\"UNK\"/>",
                "<" + side + " nullFlavor=\"NI\"/>",
                "<" + side + " nullFlavor=\"NA\"/>",
                "<" + side + "/>",
                "<" + side + " value=\"\"/>",
                "<" + side + " nullFlavor=\"" + (side.equals("low") ? "PINF" : "NINF") + "\"/>");
    }

    /**
     * A limit that is not known is not "no limit". A result beyond the known one has its mark; any other can still be outside,
     * and says that it was not compared. The reference has a sign only beside a number.
     */
    @Test
    void anUnknownLimitOfAReferenceIsNotNoLimit() throws Exception {
        String nine = end("high", 9, "true"), three = end("low", 3, "true");
        var pairs = new ArrayList<Pair>();
        for (String none : unknown("low")) {
            String most = value(none + nine);
            for (String number : List.of("1", "5", "9")) pairs.add(new Pair(number(number), most, number + NOT));
            pairs.add(new Pair(text("5"), most, "5" + NOT));
            pairs.add(new Pair(number("12"), most, "12" + MARK));
            pairs.add(new Pair(text("12"), most, "12" + MARK));
            pairs.add(new Pair(value(end("high", 5, "true")), most, "<=5" + NOT));
            pairs.add(new Pair(value(end("low", 5, "true")), most, ">=5" + NOT));
            pairs.add(new Pair(value(end("low", 10, "true")), most, ">=10" + MARK));
            pairs.add(new Pair(between("4 - 5"), most, "4 - 5" + NOT));
            pairs.add(new Pair(between("8 - 12"), most, "8 - 12" + MARK));
            pairs.add(new Pair(number("9"), value(none + end("high", 9, "false")), "9" + MARK));
        }
        for (String none : unknown("high")) {
            String least = value(three + none);
            for (String number : List.of("3", "5", "12")) pairs.add(new Pair(number(number), least, number + NOT));
            pairs.add(new Pair(number("2"), least, "2" + MARK));
            pairs.add(new Pair(value(end("low", 5, "true")), least, ">=5" + NOT));
            pairs.add(new Pair(value(end("high", 2, "true")), least, "<=2" + MARK));
            pairs.add(new Pair(between("4 - 8"), least, "4 - 8" + NOT));
        }
        assertRead(pairs);
        // The older tables read the reference of the parameter alone, and the result can have the unknown limit in its
        // own.
        String own = "<referenceRange><observationRange>" + value("<low nullFlavor=\"UNK\"/>" + nine)
                + "</observationRange></referenceRange>";
        assertCells(value(nine), number("5") + own, "<=9", "5" + NOT, "[4589].*");
        assertCells(value(nine), number("12") + own, "<=9", "12" + MARK, "[4589].*");
        // Another unit keeps its own words. The newer tables have the unit of a result in a cell of its own.
        for (String none : List.of("<low nullFlavor=\"UNK\"/>", "<low value=\"\"/>"))
            for (String[] table : new String[][] {{"[45].*", " g"}, {"[89].*", ""}})
                assertCells(
                        "<value unit=\"kg\">" + none + nine + "</value>",
                        "<value xsi:type=\"PQ\" value=\"5\" unit=\"g\"/>",
                        "<=9 kg",
                        "5" + table[1] + " [võrdlemata: erinev ühik]",
                        table[0]);
        // A reference of which neither end says anything is none.
        for (String[] open : new String[][] {
            {"<low nullFlavor=\"UNK\"/>" + nine, "<=9", "5" + NOT},
            {"<low value=\"\"/>" + nine, "<=9", "5" + NOT},
            {three + "<high value=\" \"/>", ">=3", "5" + NOT},
            {"<low nullFlavor=\"NINF\"/><high value=\"\"/>", "", "5"},
            {"<low value=\"\"/><high nullFlavor=\"PINF\"/>", "", "5"},
            {"<low nullFlavor=\"UNK\"/><high nullFlavor=\"UNK\"/>", "", "5"}
        }) assertCells(value(open[0]), number("5"), open[1], open[2], "[4-9].*");
    }

    /** The same for the ends of a ratio. The table of 4.0 compares none, and says so beside each. */
    @Test
    void anUnknownLimitOfARatioIsNotNoLimit() throws Exception {
        for (String none : unknown("low")) {
            String most = ratio(none + end("high", 1, "true"), none + end("high", 40, "true"));
            for (String[] result : new String[][] {{"20", NOT}, {"40", NOT}, {"80", MARK}}) {
                String plain = "<value><numerator value=\"1\"/><denominator value=\"" + result[0] + "\"/></value>";
                assertCells(most, plain, "<=1:40", "1:" + result[0] + result[1], "[589].*");
            }
            String below = ratio(end("high", 1, "true"), end("high", 20, "true"));
            assertCells(most, below, "<=1:40", "<=1:20" + NOT, "[589].*");
        }
        for (String none : unknown("high")) {
            String least = ratio(end("low", 1, "true") + none, end("low", 40, "true") + none);
            for (String[] result : new String[][] {{"80", NOT}, {"40", NOT}, {"20", MARK}}) {
                String plain = "<value><numerator value=\"1\"/><denominator value=\"" + result[0] + "\"/></value>";
                assertCells(least, plain, ">=1:40", "1:" + result[0] + result[1], "[589].*");
            }
        }
    }

    /**
     * A ratio with a number in one part alone has no limit that can be read. The cell of the reference says so, and is
     * neither empty nor a bare sign; the result was not compared, whether the other part has an end or none.
     */
    @Test
    void aRatioWithANumberInOnePartAloneIsNoLimit() throws Exception {
        String titre = "<value><numerator value=\"1\"/><denominator value=\"20\"/></value>";
        for (String side : List.of("low", "high")) {
            String number = end(side, 17, "true");
            for (String other : List.of("<" + side + " nullFlavor=\"UNK\"/>", "<" + side + " value=\"\"/>", ""))
                for (String reference : List.of(ratio(number, other), ratio(other, number))) {
                    assertCells(reference, titre, UNREADABLE, "1:20" + NOT, "[5-9].*");
                    assertCells(reference, number("5"), UNREADABLE, "5" + NOT, "[5-9].*");
                }
        }
        assertCells(ratio(end("low", 17, "true"), end("high", 17, "true")), titre, UNREADABLE, "1:20" + NOT, "[5-9].*");
    }

    /** The table of the general page compares nothing, so only its reference changes; the result stands as it is. */
    @Test
    void theGeneralPageDoesNotLoseARatioWithANumberInOnePartAlone() throws Exception {
        String titre = "<value><numerator value=\"1\"/><denominator value=\"20\"/></value>";
        var wants = new ArrayList<String[]>();
        for (String side : List.of("low", "high")) {
            String number = end(side, 17, "true");
            for (String other : List.of("<" + side + " nullFlavor=\"UNK\"/>", "<" + side + " value=\"\"/>", "")) {
                wants.add(new String[] {ratio(number, other), UNREADABLE});
                wants.add(new String[] {ratio(other, number), UNREADABLE});
            }
            // The other limit is complete, and this one has a number in one part alone. The page reads no interval
            // whose
            // lower end is above its upper one.
            String stray = end(side, side.equals("low") ? 1 : 40, "true");
            String full = side.equals("low") ? "high" : "low", sign = side.equals("low") ? "<=" : ">=";
            for (String other : List.of("<" + side + " nullFlavor=\"UNK\"/>", "<" + side + " value=\"\"/>", "")) {
                String one = end(full, 1, "true"), forty = end(full, 40, "true");
                wants.add(new String[] {ratio(stray + one, other + forty), sign + "1:40"});
                wants.add(new String[] {ratio(other + one, stray + forty), sign + "1:40"});
            }
        }
        wants.add(new String[] {ratio(end("low", 17, "true"), end("high", 17, "true")), UNREADABLE});
        wants.add(new String[] {"<value><numerator value=\"1\"/><denominator value=\"40\"/></value>", "1:40"});
        var documents = generalPages();
        var wrong = new ArrayList<String>();
        var pages = new TreeSet<String>();
        for (String entry : documents.keySet()) {
            for (String[] one : wants)
                for (String[] result : new String[][] {{titre, "1:20"}, {number("5"), "5"}}) {
                    Element row = row(documents.get(entry).clone(), entry, new Pair(result[0], one[0], ""));
                    pages.add(entry);
                    List<String> cells = row.select("> td").eachText();
                    if (!cells.contains(one[1]) || !cells.contains(result[1]))
                        wrong.add(entry + " " + one[0] + " wants " + one[1] + " and " + result[1] + ": " + cells);
                }
        }
        assertEquals("", String.join("\n", wrong));
        assertEquals(
                "[5.0/main.xsl, 5.1/main.xsl, 5.2/main.xsl, 6.0/main.xsl, 7.0/main.xsl, 8.0/main.xsl, 9.0/main.xsl]",
                pages.toString());
        for (String version : List.of("5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"))
            try (var module =
                    CdaStylesheets.class.getResourceAsStream(CdaStylesheets.XSL_ROOT + version + "/commonBlocks.xsl")) {
                assertNotNull(StrictInstrumenter.generalReference(module.readAllBytes()), version);
            }
    }

    /** Beside a complete limit a number in one part alone is a limit that is not known, and takes no sign from it. */
    @Test
    void aCompleteLimitOfARatioKeepsItsSign() throws Exception {
        String both = end("low", 1, "true") + end("high", 1, "true");
        for (String[] one : new String[][] {{"high", "<=1:40", "80"}, {"low", ">=1:40", "20"}})
            for (String[] result : new String[][] {{"40", NOT}, {one[2], MARK}})
                assertCells(
                        ratio(both, end(one[0], 40, "true")),
                        "<value><numerator value=\"1\"/><denominator value=\"" + result[0] + "\"/></value>",
                        one[1],
                        "1:" + result[0] + result[1],
                        "[5-9].*");
    }

    static String ratio(String numerator, String denominator) {
        return value("<numerator>" + numerator + "</numerator><denominator>" + denominator + "</denominator>");
    }

    /** The cell of the reference, and in the tables that mark a result also that of the result. */
    private static void assertCells(String reference, String result, String shown, String said, String versions)
            throws Exception {
        var documents = StrictAttributeResultsTest.laboratories();
        var wrong = new ArrayList<String>();
        var tables = new TreeSet<String>();
        for (String entry : documents.keySet()) {
            if (entry.endsWith("/main.xsl") || !entry.matches(versions)) continue;
            Element row = row(documents.get(entry).clone(), entry, new Pair(result, reference, ""));
            if (row == null) continue;
            tables.add(entry);
            List<String> cells = row.select("> td").eachText();
            String value = entry.matches("[67].*") ? said.replace(NOT, "").replace(MARK, "") : said;
            if (!cells.contains(value)
                    || !shown.isEmpty() && !cells.contains(shown)
                    || cells.stream()
                            .anyMatch(
                                    c -> c.matches("([<>]=?|-|:)|- .*|.* -") && !c.matches("- [0-9]{2}\\..*|.* - Q.*")))
                wrong.add(entry + " " + reference + " wants " + shown + " and " + value + ": " + cells);
        }
        assertEquals("", String.join("\n", wrong));
        assertTrue(tables.size() > 8, tables.toString());
    }

    /** The same for a ratio, whose two parts each have the end without a value. */
    @Test
    void aRatioIsReadByTheEndThatHasAValue() throws Exception {
        String least = open("low", 1, 20), most = open("high", 1, 40);
        var documents = StrictAttributeResultsTest.laboratories();
        var wrong = new ArrayList<String>();
        var tables = new TreeSet<String>();
        for (String entry : documents.keySet()) {
            // The older tables compare a ratio in another way, or not at all.
            if (entry.endsWith("/main.xsl") || !entry.matches("[89].*")) continue;
            for (String[] pair : new String[][] {
                {least, "", ">=1:20", ""},
                {least, open("low", 1, 10), ">=1:20", ">=1:10"},
                {open("high", 1, 20), most, "<=1:20", "<=1:40"},
                {open("high", 1, 80), most, "<=1:80" + MARK, "<=1:40"}
            }) {
                Element row = row(documents.get(entry).clone(), entry, new Pair(pair[0], pair[1], ""));
                if (row == null) continue;
                tables.add(entry);
                List<String> cells = row.select("> td").eachText();
                if (!cells.contains(pair[2]) || !pair[3].isEmpty() && !cells.contains(pair[3]))
                    wrong.add(entry + " wants " + pair[2] + " " + pair[3] + ": " + cells);
            }
        }
        assertEquals("", String.join("\n", wrong));
        assertTrue(tables.size() > 5, tables.toString());
    }

    private static String open(String side, int numerator, int denominator) {
        String none = side.equals("low") ? "<high nullFlavor=\"PINF\"/>" : "<low nullFlavor=\"NINF\"/>";
        return value("<numerator>" + none + end(side, numerator, "true") + "</numerator><denominator>" + none
                + end(side, denominator, "true") + "</denominator>");
    }

    /** The sign of a result is that of the document in every table, also in those that compare nothing. */
    @Test
    void noTableChangesTheSignOfAResult() throws Exception {
        var results = new java.util.LinkedHashMap<String, String>();
        for (String inclusive : List.of("true", "false")) {
            String equal = inclusive.equals("true") ? "=" : "";
            results.put("<" + equal + "5", end("high", 5, inclusive));
            results.put(">" + equal + "5", end("low", 5, inclusive));
            results.put("<" + equal + "5 >" + equal + "4", end("low", 4, inclusive) + end("high", 5, inclusive));
            for (String[] way : new String[][] {{"high", "<"}, {"low", ">"}})
                results.put(
                        way[1] + equal + "1:40",
                        "<numerator>" + end(way[0], 1, inclusive) + "</numerator><denominator>"
                                + end(way[0], 40, inclusive) + "</denominator>");
        }
        // The sign goes with the value, and so not with an end that has none.
        results.put("<=5 ", "<low nullFlavor=\"NINF\"/>" + end("high", 5, "true"));
        results.put("<=5  ", "<low value=\"\"/>" + end("high", 5, "true"));
        results.put(">=5 ", end("low", 5, "true") + "<high value=\" \"/>");
        var documents = new java.util.TreeMap<>(StrictAttributeResultsTest.laboratories());
        documents.putAll(certificates("6.1", "7.0"));
        var wrong = new ArrayList<String>();
        var tables = new TreeSet<String>();
        for (String entry : documents.keySet()) {
            if (entry.endsWith("/main.xsl")) continue;
            for (var result : results.entrySet())
                for (String reference : List.of(
                        "", end("high", 20, "true"), end("low", 3, "true"), "<low value=\"3\"/><high value=\"9\"/>")) {
                    // Nothing can compare a ratio with a number, so the older tables have the words for it.
                    if (result.getKey().contains(":") && !reference.isEmpty()) continue;
                    Element row = row(
                            documents.get(entry).clone(),
                            entry,
                            new Pair(value(result.getValue()), reference.isEmpty() ? "" : value(reference), ""));
                    if (row == null) continue;
                    tables.add(entry);
                    // The table of 4.0, which has no form of its own for two ends, writes them as those of a reference.
                    String said = entry.startsWith("4")
                                    && result.getKey().contains("4")
                                    && !result.getKey().contains(":")
                            ? "4 - 5"
                            : result.getKey().strip();
                    List<String> cells = row.select("> td").eachText().stream()
                            .map(c -> c.replace(NOT, "").replace(MARK, ""))
                            .toList();
                    // Beside bounds a result of which a number is empty can give way as a whole (rule 24).
                    if (result.getValue().matches(".*value=\" ?\".*") && cells.contains("[ei saa töödelda]")) continue;
                    if (!cells.contains(said)) wrong.add(entry + " " + reference + " wants " + said + ": " + cells);
                }
        }
        assertEquals("", String.join("\n", wrong));
        assertTrue(
                tables.containsAll(List.of(
                        "4.0/epikriis.xsl",
                        "5.2/epikriis.xsl",
                        "6.0/epikriis.xsl",
                        "6.1/tsk.xsl",
                        "7.0/tsk.xsl",
                        "7.0/vastusSaatekirjale.xsl",
                        "9.0/epikriis.xsl")),
                tables.toString());
    }

    /** The description of the state of health has the same tables and no laboratory section in its samples. */
    static Map<String, org.jsoup.nodes.Document> certificates(String... versions) throws Exception {
        String page = java.nio.file.Files.readString(java.nio.file.Path.of(StrictUncomparedTest.class
                        .getResource("/org/helex/forge/cda/xsl/strict-pages/cases/synthetic/state_of_health_units.xml")
                        .toURI()))
                .replaceAll("(</?)ns:", "$1");
        var documents = new java.util.TreeMap<String, org.jsoup.nodes.Document>();
        for (String version : versions)
            documents.put(
                    version + "/tsk.xsl",
                    Jsoup.parse(
                            page.replace("Standards/7.0/XSL", "Standards/" + version + "/XSL"),
                            "",
                            org.jsoup.parser.Parser.xmlParser()));
        return documents;
    }

    /** A document for the laboratory table of the general page, which has one from 5.0 on. */
    static Map<String, org.jsoup.nodes.Document> generalPages() throws Exception {
        String page =
                StrictAttributeResultsTest.laboratories().get("9.0/main.xsl").outerHtml();
        var documents = new java.util.TreeMap<String, org.jsoup.nodes.Document>();
        for (String version : List.of("5.0", "5.1", "5.2", "6.0", "7.0", "8.0", "9.0"))
            documents.put(
                    version + "/main.xsl",
                    Jsoup.parse(
                            page.replace("Standards/9.0/XSL", "Standards/" + version + "/XSL"),
                            "",
                            org.jsoup.parser.Parser.xmlParser()));
        return documents;
    }

    private static void assertRead(List<Pair> pairs) throws Exception {
        var documents = StrictAttributeResultsTest.laboratories();
        var wrong = new ArrayList<String>();
        var tables = new TreeSet<String>();
        for (String entry : documents.keySet()) {
            if (entry.endsWith("/main.xsl") || !entry.matches("[4589].*")) continue;
            for (Pair pair : pairs) {
                Element row = row(documents.get(entry).clone(), entry, pair);
                if (row == null) continue;
                tables.add(entry);
                List<String> cells = row.select("> td").eachText().stream()
                        // The older tables write bounds as "<150 >120".
                        .map(c -> c.replaceFirst("^<([0-9]+) >([0-9]+)", "$2..$1")
                                .replaceFirst("^([0-9]+) - ([0-9]+)", "$1..$2"))
                        .toList();
                String said = pair.said().replaceFirst("^([0-9]+) - ([0-9]+)", "$1..$2");
                if (!cells.contains(said)) wrong.add(entry + " " + pair.reference() + " wants " + said + ": " + cells);
            }
        }
        assertEquals("", String.join("\n", wrong));
        assertTrue(tables.stream().anyMatch(t -> t.startsWith("4.0")), tables.toString());
        assertTrue(tables.stream().filter(t -> t.startsWith("5")).count() > 3, tables.toString());
        assertTrue(tables.stream().filter(t -> t.matches("[89].*")).count() > 5, tables.toString());
    }

    /**
     * A range whose code is not N says that a result inside it is not normal: no mark and no silence, whatever the result.
     * A range with N, without a code or with an unknown one is compared as ever. The tables of 6.0 to 7.0 and the general
     * page compare nothing.
     */
    @Test
    void nothingIsComparedWithARangeThatIsNotTheNormalOne() throws Exception {
        String range = value(end("low", 3, "true") + end("high", 9, "true"));
        List<String> results = List.of(
                number("5"),
                number("12"),
                value(end("high", 5, "true")),
                value(end("low", 10, "true")),
                "<value xsi:type=\"ST\">negatiivne</value>",
                "<value xsi:type=\"ST\">5</value>");
        List<String> references = List.of(
                range,
                value(end("low", 7, "true")),
                ratio(end("high", 1, "true"), end("high", 40, "true")),
                "<value xsi:type=\"ST\">negatiivne</value>",
                "<value xsi:type=\"ST\">alla 9</value>",
                "<text>diagnostiline</text>" + range,
                // Beside the normal one: the table gives way or says that it did not compare.
                range + "<interpretationCode code=\"N\"/>" + ANOTHER_RANGE + value(end("low", 7, "true")));
        var documents = new java.util.TreeMap<>(StrictAttributeResultsTest.laboratories());
        documents.putAll(certificates("6.1", "7.0", "8.0", "8.1", "8.2", "9.0"));
        documents.putAll(generalPages());
        var wrong = new ArrayList<String>();
        var tables = new TreeSet<String>();
        for (var one : documents.entrySet()) {
            String entry = one.getKey();
            boolean compares = !entry.matches("[67].*|.*/main.xsl");
            for (String reference : references)
                for (String result : results) {
                    Element plain = row(one.getValue().clone(), entry, new Pair(result, reference, ""));
                    if (plain == null) continue;
                    tables.add(entry);
                    String as = plain.select("> td").eachText().toString();
                    for (String code : List.of("code=\"N\"", "code=\" n \"")) {
                        String cells = coded(one.getValue(), entry, result, reference, code);
                        if (!cells.equals(as))
                            wrong.add(entry + " " + code + " " + reference + ": " + cells + " not " + as);
                    }
                    for (String code : OTHER_CODES) {
                        String cells = coded(one.getValue(), entry, result, reference, code);
                        // A number beside a ratio gives way to the words where it would be compared; here it stands.
                        if (compares && as.contains("[ei saa töödelda]")) {
                            boolean says = cells.contains("[võrdlemata]")
                                    || reference.contains(ANOTHER_RANGE) && cells.contains("[ei saa töödelda]");
                            if (!says || cells.contains("(!)"))
                                wrong.add(entry + " " + code + " " + result + " beside " + reference + ": " + cells);
                            continue;
                        }
                        String want = compares ? as.replace(" (!)", "").replace(" [võrdlemata]", "") : as;
                        if (!cells.replace(" [võrdlemata]", "").equals(want)
                                || compares != cells.contains("[võrdlemata]")
                                || cells.contains("(!)"))
                            wrong.add(entry + " " + code + " " + result + " beside " + reference + ": " + cells);
                    }
                }
        }
        assertEquals("", String.join("\n", wrong));
        for (String version : List.of("4.0", "5.0", "5.1", "5.2", "8.0", "8.1", "8.2", "9.0"))
            assertTrue(
                    tables.stream().anyMatch(e -> e.startsWith(version) && !e.endsWith("/main.xsl")),
                    version + " " + tables);
    }

    /** One that is unknown is not the same as none, and a normal one beside another says nothing certain. */
    private static final List<String> OTHER_CODES = List.of(
            "code=\"A\"",
            "code=\"\"",
            "nullFlavor=\"UNK\"",
            "code=\"N\" nullFlavor=\"UNK\"",
            "code=\"N\"/><interpretationCode code=\"A\"",
            "code=\"A\"/><interpretationCode code=\"N\"");

    private static final String ANOTHER_RANGE =
            "</observationRange></referenceRange><referenceRange typeCode=\"REFV\"><observationRange>";

    private static String coded(
            org.jsoup.nodes.Document document, String entry, String result, String reference, String code)
            throws Exception {
        return row(document.clone(), entry, new Pair(result, reference + "<interpretationCode " + code + "/>", ""))
                .select("> td")
                .eachText()
                .toString();
    }

    /** The row of the parameter in a lab table of this page, or null when the table is of a kind that compares nothing. */
    static Element row(org.jsoup.nodes.Document document, String entry, Pair pair) throws Exception {
        return page(document, entry, parameter(5, "Qpar", pair), 5)
                .select("tr:contains(Qpar)")
                .last();
    }

    /**
     * A parameter with its result and what its range says. In the oldest documents, of the forms 0 and 1, its name stands in its sample,
     * and in form 0 it has the result itself.
     */
    static String parameter(int form, String name, Pair pair) {
        String time = "<effectiveTime value=\"202004010800\"/>";
        String result = form > 0
                ? "<entryRelationship typeCode=\"COMP\"><observation classCode=\"OBS\" moodCode=\"EVN\"><code code=\"ANA\"/>"
                        + time + pair.result() + "</observation></entryRelationship>"
                : time + pair.result();
        String sample = form > 1
                ? ""
                : "<specimen typeCode=\"SPC\"><specimenRole><specimenPlayingEntity><code code=\"" + name
                        + "\" displayName=\"" + name + "\"/></specimenPlayingEntity></specimenRole></specimen>";
        return "<entryRelationship typeCode=\"COMP\"><observation classCode=\"OBS\" moodCode=\"EVN\">"
                + "<code code=\"Qp\" displayName=\"" + name + "\"/>" + result + sample
                + "<referenceRange typeCode=\"REFV\"><observationRange>" + pair.reference()
                + "</observationRange></referenceRange></observation></entryRelationship>";
    }

    /** The page with these parameters in one analysis, for a document of this version. */
    static org.jsoup.nodes.Document page(
            org.jsoup.nodes.Document document, String entry, String parameters, int version) throws Exception {
        String html = CdaStylesheets.renderStrict(cda(document, entry, parameters, version), StrictEvidence.OPTIONS)
                .html();
        return Jsoup.parse(html);
    }

    /** The document with this analysis alone. */
    static byte[] cda(org.jsoup.nodes.Document document, String entry, String parameters, int version)
            throws Exception {
        String time = "<effectiveTime value=\"202004010800\"/>";
        document.selectFirst("ClinicalDocument").attr("xmlns:ext", "urn:hl7-EE-DL-Ext:v1");
        var sections = document.select("section:has(> code[code~=^[MB]?ANA$])");
        sections.forEach(s -> s.select("> entry").remove());
        sections.get(0)
                .append("<entry typeCode=\"COMP\"><procedure classCode=\"PROC\" moodCode=\"EVN\">"
                        + "<code code=\"Qx\" displayName=\"Qpanel\"/>" + time
                        + "<ext:specimen><ext:productOf><ext:process>" + time.replace("<eff", "<ext:eff")
                        + "</ext:process></ext:productOf></ext:specimen>"
                        + parameters
                        + "</procedure></entry>");
        return StrictVisitsAndAnswersTest.versioned(document, entry, version);
    }
}
