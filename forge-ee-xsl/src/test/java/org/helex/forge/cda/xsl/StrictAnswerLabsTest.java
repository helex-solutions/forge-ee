package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.List;
import java.util.stream.Stream;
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
        return page(entry, 8, analysis);
    }

    private static Document page(String entry, int version, String analysis) throws Exception {
        boolean birth = entry.contains("synniepikriis");
        byte[] cda = StrictRunTogetherTest.at(
                entry, version, "section:has(> code[code=" + (birth ? "BANA" : "ANA") + "])", lab -> {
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
        // Of two days, nobody can say which one the result is of. The other analyses stay readable.
        Document days = page(
                entry,
                analysis(TIME + specimen("P71", "202004030800") + specimen("P72", "202004051000"), result(NUMBER, "")));
        for (String said : List.of("P71, Võetud: " + WORDS, "P72, Võetud: " + WORDS))
            assertTrue(days.text().contains(said), days.text());
        assertTrue(cells(days).contains("7497"));
        // One that cannot be read does not take the other with it.
        text = page(
                        entry,
                        analysis(
                                TIME + specimen("P71", "2020ab") + specimen("P72", "202004051000"), result(NUMBER, "")))
                .text();
        assertTrue(text.contains("P71, Võetud: " + WORDS) && text.contains("P72, Võetud: 05.04.2020 10:00"), text);
    }

    /** A result can have a specimen of its own, below that of its analysis. */
    @ParameterizedTest
    @MethodSource("answers")
    void aResultStandsWithTheSpecimenItIsOf(String entry) throws Exception {
        String own = specimen("P72", "202004051000").replace("Veri", "Uriin");
        String line = "Proovimaterjal: URIIN, Proovinõu ID: P72, Võetud: 05.04.2020 10:00";
        for (String below : List.of(
                result(NUMBER, own),
                "<entryRelationship><procedure><code code=\"OSA\" displayName=\"Osa\"/>" + result(NUMBER, own)
                        + "</procedure></entryRelationship>")) {
            Document page = page(entry, analysis(TIME + specimen("P71", "202004030800"), below));
            assertEquals(
                    1, cells(page).stream().filter(cell -> cell.contains(line)).count(), page.text());
        }
        // Two results in one row, each of another specimen.
        Document two = page(
                entry,
                analysis(
                        TIME + specimen("P71", "202004030800"),
                        "<entryRelationship><observation><code code=\"ANA\"/>" + result(NUMBER, own)
                                + result("<value value=\"7498\" unit=\"g/L\"/>", "")
                                + "</observation></entryRelationship>"));
        assertTrue(cells(two).contains(WORDS), two.text());
        // One without a time says so.
        Document undated = page(
                entry, analysis(TIME, result(NUMBER, own.replace("<ext:effectiveTime value=\"202004051000\"/>", ""))));
        assertTrue(
                cells(undated).stream().anyMatch(cell -> cell.contains("Proovinõu ID: P72, Võetud: [ei ole märgitud]")),
                undated.text());
        // Its time cannot be read.
        Document unread = page(
                entry,
                analysis(
                        TIME,
                        "<entryRelationship><procedure><code code=\"OSA\" displayName=\"Osa\"/>"
                                + specimen("P72", "2020ab") + result(NUMBER, "") + "</procedure></entryRelationship>"));
        assertTrue(cells(unread).contains(WORDS), unread.text());
    }

    @ParameterizedTest
    @MethodSource("answers")
    void aSpecimenThatTookAWhileHasItsDay(String entry) throws Exception {
        String[][] cases = {
            {
                "<ext:effectiveTime><ext:low value=\"20200402\"/><ext:high value=\"20200402\"/></ext:effectiveTime>",
                "02.04.2020"
            },
            {
                "<ext:effectiveTime><ext:low value=\"202004020800\"/><ext:high value=\"202004020900\"/></ext:effectiveTime>",
                "02.04.2020"
            },
            {"<ext:effectiveTime><ext:low value=\"20200402\"/><ext:high value=\"20200403\"/></ext:effectiveTime>", WORDS
            },
            {"<ext:effectiveTime value=\"20200402\"/><ext:effectiveTime value=\"20200403\"/>", WORDS},
            {"", "[ei ole märgitud]"},
        };
        for (String[] c : cases) {
            String of = specimen("P71", "1").replace("<ext:effectiveTime value=\"1\"/>", c[0]);
            String text = page(entry, analysis(TIME + of, result(NUMBER, ""))).text();
            assertTrue(text.contains("P71, Võetud: " + c[1] + " Analüüs"), c[0] + text);
        }
    }

    @ParameterizedTest
    @MethodSource("answers")
    void aResultWithoutAnyTimeSaysSo(String entry) throws Exception {
        String none = "Analüüsi kinnitamise aeg: [ei ole märgitud]";
        assertTrue(page(entry, analysis("", result(NUMBER, ""))).text().contains(none));
        // The time of the result, when its analysis has none.
        String own = page(entry, analysis("", result(NUMBER, "<effectiveTime value=\"202004021100\"/>")))
                .text();
        assertTrue(own.contains("Analüüsi kinnitamise aeg: 02.04.2020 11:00"), own);
        // Of two results with different times nobody can say which one the line is of.
        Document two = page(
                entry,
                analysis(
                        "",
                        "<entryRelationship><observation><code code=\"ANA\"/>"
                                + result(NUMBER, "<effectiveTime value=\"202004021100\"/>")
                                + result(
                                        "<value value=\"7498\" unit=\"g/L\"/>",
                                        "<effectiveTime value=\"202004051200\"/>")
                                + "</observation></entryRelationship>"));
        assertTrue(cells(two).contains(WORDS), two.text());
        assertFalse(two.text().contains("02.04.2020 11:00"), two.text());
        // One of the specimen or of the analysis round it is enough.
        String part = "<entryRelationship><procedure><code code=\"OSA\" displayName=\"Osa\"/>" + result(NUMBER, "")
                + "</procedure></entryRelationship>";
        assertFalse(page(entry, analysis(specimen("P71", "202004030800"), part))
                .text()
                .contains(none));
        assertFalse(page(entry, analysis(TIME, part)).text().contains(none));
        assertTrue(page(entry, analysis("", part)).text().contains(none));
    }

    /** The page leaves out a name that has only a code; the words say so. */
    @ParameterizedTest
    @MethodSource("answers")
    void aSpecimenOfWhichOnlyACodeIsKnownSaysSo(String entry) throws Exception {
        String unnamed = specimen("P71", "202004030800").replace(" displayName=\"Veri\"", "");
        assertTrue(page(entry, analysis(TIME + unnamed, result(NUMBER, "")))
                .text()
                .contains("Proovimaterjal: " + WORDS + ", Proovinõu ID: P71"));
        Document below = page(entry, analysis(TIME, result(NUMBER, unnamed)));
        assertTrue(cells(below).contains(WORDS) && below.text().contains("Proovinõu ID: P71"), below.text());
        String event = "<ext:subjectOf1><ext:specimenObservationEvent><ext:value code=\"1\"%s/>"
                + "<ext:value code=\"2\" displayName=\"Hemolüüs 7\"/></ext:specimenObservationEvent></ext:subjectOf1></ext:specimen>";
        String fit = page(
                        entry,
                        analysis(
                                TIME
                                        + specimen("P71", "202004030800")
                                                .replace(
                                                        "</ext:specimen>",
                                                        event.formatted(" displayName=\"Nõuetekohane 7\"")),
                                result(NUMBER, "")))
                .text();
        assertTrue(fit.contains("Nõuetekohane 7; Hemolüüs 7"), fit);
        below = page(
                entry,
                analysis(
                        TIME,
                        result(
                                NUMBER,
                                specimen("P71", "202004030800").replace("</ext:specimen>", event.formatted("")))));
        assertTrue(cells(below).contains(WORDS), below.text());
        fit = page(
                        entry,
                        analysis(
                                TIME + specimen("P71", "202004030800").replace("</ext:specimen>", event.formatted("")),
                                result(NUMBER, "")))
                .text();
        assertTrue(fit.contains("Hemolüüs 7 " + WORDS), fit);
    }

    /** What stands in no analysis has its names and the words below the table; so has the shared table of the births. */
    @ParameterizedTest
    @MethodSource("all")
    void aResultInNoAnalysisIsNamed(String entry) throws Exception {
        String text = page(
                        entry,
                        analysis(TIME, result(NUMBER, ""))
                                + "</entry><entry><observation><code code=\"X\" displayName=\"Kreatiniin 7\"/>" + NUMBER
                                + "</observation>")
                .text();
        assertTrue(text.contains("Kreatiniin 7: " + WORDS), text);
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
        // What can be read stays, and the analysis has a row for what cannot.
        assertTrue(
                cells(page).contains("5") && cells(page).contains(WORDS),
                cells(page).toString());
        assertFalse(page.text().contains("7497"));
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

    /** A row without a specimen reads as one of the row above it, so it says its own when that names another. */
    @ParameterizedTest
    @MethodSource("answers")
    void aResultIsNotReadUnderTheSpecimenOfTheRowAbove(String entry) throws Exception {
        String other = specimen("P79", "202004021000").replace("Veri", "Liikvor");
        String part = "<entryRelationship><procedure><code code=\"OSA\" displayName=\"Osa 7\"/>"
                + result("<value value=\"7498\" unit=\"g/L\"/>", "") + "</procedure></entryRelationship>";
        String[][] cases = {
            {specimen("P71", "202004030800"), "Proovinõu ID: P71, Võetud: 03.04.2020 08:00"},
            {"", "Proovimaterjal: [ei ole märgitud]"}
        };
        for (String[] c : cases) {
            Document page = page(entry, analysis(TIME + c[0], result(NUMBER, other) + part));
            List<Element> rows = page.select("tr:has(td)");
            int at = -1;
            for (int i = 0; i < rows.size(); i++) if (rows.get(i).text().contains("7498")) at = i;
            assertTrue(at > 0 && at + 1 < rows.size(), page.text());
            assertTrue(rows.get(at + 1).text().contains(c[1]), page.text());
            assertFalse(rows.get(at + 1).text().contains("P79"), page.text());
        }
        // When the row above names none, the line over the table is enough.
        Document plain = page(entry, analysis(TIME + specimen("P71", "202004030800"), result(NUMBER, "") + part));
        assertEquals(1, plain.text().split("P71", -1).length - 1, plain.text());
    }
}
