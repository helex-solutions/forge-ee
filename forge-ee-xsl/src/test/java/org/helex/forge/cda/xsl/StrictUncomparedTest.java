package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.ArrayList;
import java.util.List;
import java.util.TreeSet;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Element;
import org.junit.jupiter.api.Test;

/**
 * Pairs of a result and a reference that nothing can compare (product owner, 2026-12-24). They read the same in every lab
 * table that marks a result: the older ones of 4.0 to 5.2 and the shared one of 8.0 to 9.0.
 */
class StrictUncomparedTest {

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

    private static String value(String inside) {
        return "<value>" + inside + "</value>";
    }

    private static String number(String number) {
        return "<value xsi:type=\"PQ\" value=\"" + number + "\"/>";
    }

    /** The result, its reference, and what the cell of the result says. */
    private record Pair(String result, String reference, String said) {}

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
                new Pair(TO_FIVE, RANGE, "<=5" + NOT),
                new Pair(value("<low value=\"300\" inclusive=\"true\"/>"), RANGE, ">=300" + NOT),
                new Pair(value("<low value=\"150\"/><high value=\"250\"/>"), RANGE, "150..250" + NOT),
                new Pair(value("<low value=\"120\"/><high value=\"150\"/>"), RANGE, "120..150"),
                new Pair(value("<low value=\"100\"/><high value=\"200\"/>"), RANGE, "100..200"),
                new Pair(value("<low value=\"300\"/><high value=\"400\"/>"), RANGE, "300..400" + MARK),
                new Pair(value("<low value=\"120\"/><high value=\"150\"/>"), text("100 - 200"), "120..150"),
                new Pair(value("<low value=\"300\"/><high value=\"400\"/>"), text("100 - 200"), "300..400" + MARK)));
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
                        // The older tables write bounds as "<150 >120" and leave out the "=" of a bound.
                        .map(c -> c.replaceFirst("^<([0-9]+) >([0-9]+)", "$2..$1")
                                .replaceFirst("^([0-9]+) - ([0-9]+)", "$1..$2"))
                        .toList();
                String said = pair.said().replaceFirst("^([0-9]+) - ([0-9]+)", "$1..$2");
                if (!cells.contains(said)
                        && !(entry.startsWith("5")
                                && !pair.result().contains("ST")
                                && cells.contains(said.replace("=", ""))))
                    wrong.add(entry + " " + pair.reference() + " wants " + said + ": " + cells);
            }
        }
        assertEquals("", String.join("\n", wrong));
        assertTrue(tables.stream().anyMatch(t -> t.startsWith("4.0")), tables.toString());
        assertTrue(tables.stream().filter(t -> t.startsWith("5")).count() > 3, tables.toString());
        assertTrue(tables.stream().filter(t -> t.matches("[89].*")).count() > 5, tables.toString());
    }

    /** The row of the parameter in a lab table of this page, or null when the table is of a kind that compares nothing. */
    private static Element row(org.jsoup.nodes.Document document, String entry, Pair pair) throws Exception {
        String time = "<effectiveTime value=\"202004010800\"/>";
        document.selectFirst("ClinicalDocument").attr("xmlns:ext", "urn:hl7-EE-DL-Ext:v1");
        var sections = document.select("section:has(> code[code~=^[MB]?ANA$])");
        sections.forEach(s -> s.select("> entry").remove());
        sections.get(0)
                .append("<entry typeCode=\"COMP\"><procedure classCode=\"PROC\" moodCode=\"EVN\">"
                        + "<code code=\"Qx\" displayName=\"Qpanel\"/>" + time
                        + "<ext:specimen><ext:productOf><ext:process>" + time.replace("<eff", "<ext:eff")
                        + "</ext:process></ext:productOf></ext:specimen>"
                        + "<entryRelationship typeCode=\"COMP\"><observation classCode=\"OBS\" moodCode=\"EVN\">"
                        + "<code code=\"Qp\" displayName=\"Qpar\"/><entryRelationship typeCode=\"COMP\">"
                        + "<observation classCode=\"OBS\" moodCode=\"EVN\"><code code=\"ANA\"/>" + time + pair.result()
                        + "</observation></entryRelationship><referenceRange typeCode=\"REFV\"><observationRange>"
                        + pair.reference() + "</observationRange></referenceRange></observation></entryRelationship>"
                        + "</procedure></entry>");
        String html = CdaStylesheets.renderStrict(
                        StrictVisitsAndAnswersTest.versioned(document, entry, 5), StrictEvidence.OPTIONS)
                .html();
        return Jsoup.parse(html).select("tr:contains(Qpar)").last();
    }
}
