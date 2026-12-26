package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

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
 * HTML policy rule 24: a lab result that the published page could not compare with its reference never stands without a
 * mark, as if it were normal. The published page shows it so, and comparing with it cannot find this.
 */
class StrictComparedTest {
    /** The words stand for the result, and the rest of the page is shown. */
    private static final String REFUSED = "words";

    /** The value stands there as it is written, and says that it was not compared. */
    private static final String UNCOMPARED = "uncompared";

    private static final String MARKED = "marked";
    private static final String PLAIN = "plain";

    static Stream<String> oldLabTables() throws Exception {
        return StrictRunTogetherTest.entries(StrictCatalogue.Action.COMPARED);
    }

    /** What the document holds as the result and as the reference, and what strict does with it. */
    private record Case(String value, String reference, String outcome) {}

    private static String number(String value) {
        return "<value xsi:type=\"PQ\" value=\"" + value + "\"/>";
    }

    private static String bounds(String low, String high) {
        return "<value xsi:type=\"IVL_PQ\">" + bound("low", low) + bound("high", high) + "</value>";
    }

    /** A bound with the value, inclusive unless it is written with "ex "; with "no " it does not say so. */
    private static String bound(String name, String value) {
        if (value == null) return "";
        if (value.startsWith("no ")) return "<" + name + " value=\"" + value.substring(3) + "\"/>";
        boolean inclusive = !value.startsWith("ex ");
        return "<" + name + " value=\"" + value.replaceFirst("^ex ", "") + "\" inclusive=\"" + inclusive + "\"/>";
    }

    private static String ratio(String denominator) {
        return "<value><numerator value=\"1\"/><denominator value=\"" + denominator + "\"/></value>";
    }

    private static final List<Case> CASES = List.of(
            new Case(number("4.0"), bounds("3.5", "5.1"), PLAIN),
            new Case(number("3.2"), bounds("3.5", "5.1"), MARKED),
            new Case(number("3.5"), bounds("3.5", "5.1"), PLAIN),
            new Case(number("3.2"), bounds("3,5", "5.1"), UNCOMPARED),
            new Case(number("5.9"), bounds("3,5", "5.1"), UNCOMPARED),
            new Case(number("5,9"), bounds("3.5", "5.5"), UNCOMPARED),
            new Case(number("4"), bounds("1 000", "9 000"), UNCOMPARED),
            new Case(number("4.0"), bounds("3.5", "abc"), UNCOMPARED),
            new Case(number("3.2"), bounds("3,5", null), UNCOMPARED),
            new Case(number("3.2"), bounds("3.5", null), MARKED),
            new Case(number("4,2"), bounds("3.5", null), UNCOMPARED),
            new Case(number("5.9"), bounds(null, "5,1"), UNCOMPARED),
            new Case(number("5.9"), bounds(null, "5.1"), MARKED),
            new Case("<value>3.2</value>", bounds("3,5", "5.1"), UNCOMPARED),
            new Case("<value>mitteleitav</value>", bounds("3,5", "5.1"), UNCOMPARED),
            new Case("<value>mitteleitav</value>", bounds("3.5", "5.1"), UNCOMPARED),
            // The page has no case for two bounds of which neither is inclusive.
            new Case(number("4.0"), bounds("ex 3.5", "ex 5.1"), PLAIN),
            new Case(number("3.2"), bounds("ex 3.5", "ex 5.1"), MARKED),
            new Case(number("5.1"), bounds("ex 3.5", "ex 5.1"), MARKED),
            new Case(number("88250"), bounds("no 88100", "no 88200"), MARKED),
            new Case(number("88050"), bounds("no 88100", "no 88200"), MARKED),
            new Case(number("88150"), bounds("no 88100", "no 88200"), PLAIN),
            new Case("<value>88250</value>", bounds("no 88100", "no 88200"), MARKED),
            // Whether a result on such a bound is abnormal nobody can tell.
            new Case(number("88100"), bounds("no 88100", "no 88200"), UNCOMPARED),
            new Case(number("88200.0"), bounds("no 88100", "no 88200"), UNCOMPARED),
            new Case("<value>88200</value>", bounds("no 88100", "no 88200"), UNCOMPARED),
            new Case(number("88100"), bounds("no 88100", "ex 88200"), UNCOMPARED),
            new Case(number("88200"), bounds("no 88100", "ex 88200"), MARKED),
            new Case(number("88100"), bounds("no 88100", "88200"), MARKED),
            new Case(number("3.2"), bounds("ex 3.5", "5.1"), MARKED),
            // An open result beside two bounds; StrictUncomparedTest has the closed ones.
            new Case("<value><high value=\"4\"/></value>", bounds("3.5", "5.1"), UNCOMPARED),
            new Case("<value><high value=\"2\"/></value>", bounds("3.5", "5.1"), MARKED),
            // A number beside a ratio and a ratio beside bounds.
            new Case(number("80"), ratio("40"), REFUSED),
            new Case(ratio("80"), bounds("3.5", null), REFUSED));

    @ParameterizedTest
    @MethodSource("oldLabTables")
    void aResultThatCannotBeComparedIsRefused(String entry) throws Exception {
        boolean answer = entry.contains("vastusSaatekirjale");
        var wrong = new ArrayList<String>();
        for (Case c : CASES) {
            java.util.function.Consumer<Element> change = value -> {
                Element analysis = value.parent().parent().parent();
                analysis.select("> referenceRange").remove();
                analysis.append(
                        "<referenceRange><observationRange>" + c.reference() + "</observationRange></referenceRange>");
                // Only this result is in the row, and it is the only one with its text.
                value.closest("entry")
                        .siblingElements()
                        .select("> procedure > code")
                        .forEach(e -> {
                            if (e.attr("code")
                                    .equals(value.closest("procedure")
                                            .selectFirst("> code")
                                            .attr("code"))) e.closest("entry").remove();
                        });
                value.after(c.value());
                value.remove();
            };
            String selector = StrictRunTogetherTest.GRID;
            byte[] cda = answer
                    ? StrictRunTogetherTest.changed(entry, StrictRunTogetherTest.LAB + " > value[value]", change)
                    : StrictRunTogetherTest.at(entry, 5, selector, change);
            String outcome;
            try {
                String html =
                        CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html();
                String shown = Jsoup.parse("<x>" + c.value() + "</x>")
                                .selectFirst("value")
                                .hasAttr("value")
                        ? c.value().replaceAll(".*value=\"([^\"]*)\"/>", "$1")
                        : c.value().contains("<high")
                                ? "<" + c.value().replaceAll(".*<high value=\"([^\"]*)\".*", "$1")
                                : Jsoup.parse(c.value()).text();
                outcome = Jsoup.parse(html).select("td, span").eachText().contains(shown + " (!)") ? MARKED : PLAIN;
                if (outcome.equals(PLAIN)
                        && !Jsoup.parse(html).select("td, span").eachText().contains(shown)) outcome = "not shown";
                if (outcome.equals("not shown")
                        && Jsoup.parse(html).select("td, span").eachText().contains(shown + " [võrdlemata]"))
                    outcome = UNCOMPARED;
                if (outcome.equals("not shown") && html.contains(StrictRunTogetherTest.WORDS)) outcome = REFUSED;
                // 4.0 has no comparison for such a result, so it says so instead.
                if (entry.startsWith("4.")
                        && outcome.equals("not shown")
                        && Jsoup.parse(html).select("td").eachText().stream()
                                .anyMatch(t -> t.endsWith(" [võrdlemata]"))) outcome = REFUSED;
            } catch (CdaXmlException refusal) {
                outcome = refusal.getMessage();
            }
            // 4.0 has no comparison for such a result, so it says so instead.
            if (entry.startsWith("4.")
                    && outcome.equals(UNCOMPARED)
                    && c.outcome().equals(REFUSED)) continue;
            if (!outcome.equals(c.outcome())) wrong.add(c + " is " + outcome);
        }
        assertEquals(List.of(), wrong, entry);
    }

    @Test
    void everyTableThatMarksByComparingIsChecked() throws Exception {
        var marks = new ArrayList<String>();
        for (String entry : StrictCatalogue.pinned().entries().keySet()) {
            String xsl = new String(
                    CdaStylesheets.class
                            .getResourceAsStream(CdaStylesheets.XSL_ROOT + entry)
                            .readAllBytes(),
                    java.nio.charset.StandardCharsets.UTF_8);
            if (xsl.contains("template name=\"LaboriVäärtusNormistVäljas\"")) marks.add(entry);
        }
        assertEquals(9, marks.size(), marks.toString());
        for (String entry : marks)
            for (var action : List.of(StrictCatalogue.Action.COMPARED, StrictCatalogue.Action.UNITS))
                assertTrue(
                        StrictCatalogue.pinned().entry(entry).records().values().stream()
                                .anyMatch(r -> r.action() == action),
                        entry + " " + action);
    }

    /** The tables that a script draws on the published page. It reads 3,5 as 3 and 1 000 as 1. */
    @Test
    void aNumberThatTheScriptReadsInPartIsRefused() throws Exception {
        String twin = new String(
                LabViewEquivalenceTest.class
                        .getResourceAsStream("strict-labs/cases/twin-number-in-part.xml")
                        .readAllBytes(),
                java.nio.charset.StandardCharsets.UTF_8);
        String[][] cases = {
            {"3.2", "3.5", "5.1", MARKED},
            {"4.0", "3.5", "5.1", PLAIN},
            {"4.0", "0.35e1", "5.1", PLAIN},
            {"3.2", "3,5", "5.1", REFUSED},
            {"5,9", "3.5", "5.5", REFUSED},
            {"4", "1 000", "9 000", REFUSED},
            {"4.0", "3.5", "abc", REFUSED},
            {"3.2", "3,5", null, REFUSED},
            {"3,2", "3.5", null, REFUSED},
            {"5.9", null, "5,1", REFUSED},
            {"5,9", null, "5.1", REFUSED},
            {"5.9", null, "5.1", MARKED}
        };
        for (String[] c : cases) {
            var doc = Jsoup.parse(twin, "", org.jsoup.parser.Parser.xmlParser());
            doc.outputSettings().prettyPrint(false);
            Element range = doc.selectFirst("observationRange > value");
            for (int i = 1; i < 3; i++) {
                Element bound = range.selectFirst(i == 1 ? "low" : "high");
                if (c[i] == null) bound.remove();
                else bound.attr("value", c[i]);
            }
            range.closest("observation").selectFirst("> value").attr("value", c[0]);
            byte[] cda = doc.outerHtml().getBytes(java.nio.charset.StandardCharsets.UTF_8);
            String name = String.join(" ", java.util.Arrays.asList(c));
            if (c[3].equals(REFUSED)) {
                // The reference as it is written, and the words for the result.
                assertTrue(StrictRunTogetherTest.inWords(cda, name).contains(c[1] == null ? c[2] : c[1]), name);
                continue;
            }
            String text = Jsoup.parse(CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS)
                            .html())
                    .text();
            assertTrue(text.contains(c[0]), name);
            assertEquals(c[3].equals(MARKED), text.contains(c[0] + " (!)"), name);
        }
    }
}
