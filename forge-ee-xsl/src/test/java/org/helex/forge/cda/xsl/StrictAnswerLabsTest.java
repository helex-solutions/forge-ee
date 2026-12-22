package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.List;
import java.util.stream.Stream;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

/** The lab tables of the referral answers 8.0 to 9.0 and of the birth summaries, for made-up analyses. */
class StrictAnswerLabsTest {
    private static final String WORDS = "[ei saa töödelda]";

    static Stream<String> answers() {
        return Stream.of("8.0/vastusSaatekirjale.xsl", "8.1/vastusSaatekirjale.xsl", "9.0/vastusSaatekirjale.xsl");
    }

    static Stream<String> all() {
        return Stream.concat(answers(), Stream.of("8.1/synniepikriis.xsl", "9.0/synniepikriis.xsl"));
    }

    private static String specimen(String container, String time) {
        return "<ext:specimen><ext:id root=\"1.2\" extension=\"" + container + "\"/><ext:specimenNatural>"
                + "<ext:code code=\"B\" displayName=\"Veri\"/></ext:specimenNatural><ext:productOf><ext:process>"
                + "<ext:effectiveTime value=\"" + time + "\"/></ext:process></ext:productOf></ext:specimen>";
    }

    private static String analysis(String head, String below) {
        return "<procedure classCode=\"PROC\" moodCode=\"EVN\"><code code=\"K7\" displayName=\"Kaalium 7\"/>"
                + "<statusCode code=\"completed\"/>" + head + below + "</procedure>";
    }

    private static String result(String value, String more) {
        return "<entryRelationship><observation><code code=\"ANA\"/>" + value + more
                + "</observation></entryRelationship>";
    }

    private static final String TIME = "<effectiveTime value=\"202004031200\"/>";
    private static final String NUMBER = "<value value=\"7497\" unit=\"g/L\"/>";

    private static String range(String low, String high, String unit) {
        return "<referenceRange><observationRange><value><low value=\"" + low + "\" unit=\"" + unit
                + "\"/><high value=\"" + high + "\" unit=\"" + unit
                + "\"/></value></observationRange></referenceRange>";
    }

    /** The page of a document with this analysis alone. */
    private static Document page(String entry, String analysis) throws Exception {
        boolean birth = entry.contains("synniepikriis");
        byte[] cda = StrictRunTogetherTest.at(
                entry, 8, "section:has(> code[code=" + (birth ? "BANA" : "ANA") + "])", lab -> {
                    for (Element other :
                            List.copyOf(lab.ownerDocument().select("section:has(> code[code~=^[MB]?ANA$]) > entry")))
                        other.remove();
                    lab.append("<entry>" + analysis + "</entry>");
                });
        return Jsoup.parse(
                CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html());
    }

    private static List<String> cells(Document page) {
        return page.select("td").eachText();
    }

    @ParameterizedTest
    @MethodSource("answers")
    void everySpecimenOfAnAnalysisIsShown(String entry) throws Exception {
        String two =
                analysis(TIME + specimen("P71", "202004030800") + specimen("P72", "202004031000"), result(NUMBER, ""));
        String text = page(entry, two).text();
        for (String said : List.of("P71", "03.04.2020 08:00", "P72", "03.04.2020 10:00"))
            assertTrue(text.contains(said), said);
        // Of two days, nobody can say which one the result is of.
        String days =
                analysis(TIME + specimen("P71", "202004030800") + specimen("P72", "202004051000"), result(NUMBER, ""));
        assertEquals(
                "UNSAFE_FIDELITY",
                assertThrows(CdaXmlException.class, () -> page(entry, days)).getMessage());
    }

    @ParameterizedTest
    @MethodSource("answers")
    void aTimeThatCannotBeReadGivesWayAlone(String entry) throws Exception {
        Document page = page(entry, analysis(TIME + specimen("P71", "2020ab"), result(NUMBER, "")));
        assertTrue(page.text().contains("Proovinõu ID: P71, Võetud: " + WORDS), page.text());
        assertTrue(cells(page).contains("7497"));
        Document confirmed = page(
                entry, analysis("<effectiveTime value=\"2020ab\"/>" + specimen("P71", "20200403"), result(NUMBER, "")));
        assertTrue(cells(confirmed).contains("7497"));
        assertTrue(cells(confirmed).stream().anyMatch(cell -> cell.contains(WORDS)));
    }

    @ParameterizedTest
    @MethodSource("answers")
    void aResultOfAProcedureItselfIsNotLost(String entry) throws Exception {
        Document page = page(entry, analysis(TIME + NUMBER, result("<value value=\"5\" unit=\"g/L\"/>", "")));
        assertTrue(page.text().contains("7497") || page.text().contains(WORDS));
    }

    /** Why an analysis was not done stands beside its interpretation. */
    @ParameterizedTest
    @MethodSource("answers")
    void theTextOfAnActStandsBesideAnInterpretation(String entry) throws Exception {
        Document page = page(
                entry,
                analysis(
                        TIME,
                        result(
                                        NUMBER,
                                        "<interpretationCode><originalText>tõlgendus 7</originalText></interpretationCode>")
                                + "<entryRelationship><act><text>hemolüüs 7</text></act></entryRelationship>"));
        assertTrue(page.text().contains("tõlgendus 7") && page.text().contains("hemolüüs 7"), page.text());
    }

    @ParameterizedTest
    @MethodSource("all")
    void aResultIsComparedInItsOwnUnitAlone(String entry) throws Exception {
        String[][] cases = {
            // The value, its reference in g/L, and what the cell of the result says.
            {"<value value=\"150\" unit=\"g/L\"/>", "150 (!)"},
            {"<value value=\"140\" unit=\"g/L\"/>", "140"},
            {"<value value=\"150\" unit=\"G/L\"/>", "150 (!)"},
            {"<value value=\"4\" unit=\"mmol/L\"/>", "4 [võrdlemata: erinev ühik]"},
            {"<value>150,5</value>", "150,5 (!)"},
            {"<value>140,5</value>", "140,5"},
            {"<value>&lt;5</value>", "<5 [võrdlemata]"},
            {"<value>negatiivne</value>", "negatiivne (!)"}, // As published.
        };
        for (String[] c : cases) {
            Document page =
                    page(entry, analysis(TIME + specimen("P71", "20200403"), result(c[0], range("136", "145", "g/L"))));
            assertTrue(cells(page).contains(c[1]), c[0] + " reads " + cells(page));
        }
    }
}
