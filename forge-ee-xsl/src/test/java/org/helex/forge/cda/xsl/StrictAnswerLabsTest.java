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
import org.junit.jupiter.params.provider.Arguments;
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
        // Each has a row with its own.
        assertTrue(cells(two).stream().anyMatch(cell -> cell.contains(line)), two.text());
        assertTrue(cells(two).contains("7497") && cells(two).contains("7498"), two.text());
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
        // Two results of different days have a row each, with its own day.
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
        for (String day : List.of("02.04.2020 11:00", "05.04.2020 12:00"))
            assertEquals(
                    1, cells(two).stream().filter(cell -> cell.contains(day)).count(), two.text());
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
        // Letters, and a day that no calendar has.
        for (String time : List.of("2020ab", "20149999")) {
            Document page = page(entry, analysis(TIME + specimen("P71", time), result(NUMBER, "")));
            assertTrue(page.text().contains("Proovinõu ID: P71, Võetud: " + WORDS), page.text());
            assertTrue(cells(page).contains("7497"));
            Document confirmed = page(
                    entry,
                    analysis(
                            "<effectiveTime value=\"" + time + "\"/>" + specimen("P71", "20200403"),
                            result(NUMBER, "")));
            assertTrue(cells(confirmed).contains("7497"));
            assertTrue(cells(confirmed).stream().anyMatch(cell -> cell.contains(WORDS)));
        }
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
            {"<value>negatiivne</value>", "negatiivne [võrdlemata]"},
        };
        for (String[] c : cases) {
            Document page =
                    page(entry, analysis(TIME + specimen("P71", "20200403"), result(c[0], range("136", "145", "g/L"))));
            assertTrue(cells(page).contains(c[1]), c[0] + " reads " + cells(page));
        }
    }

    /** What was concluded from a withdrawn result is withdrawn too; the remark may say why, so it stays. */
    @ParameterizedTest
    @MethodSource("answers")
    void theInterpretationOfAWithdrawnResultIsWithdrawn(String entry) throws Exception {
        String said =
                result(NUMBER, "<interpretationCode><originalText>tõlgendus 7</originalText></interpretationCode>")
                        + "<entryRelationship><act><text>hemolüüs 7</text></act></entryRelationship>";
        for (String status : List.of("completed", "nullified", "\u00a0Nullified ")) {
            boolean valid = status.equals("completed");
            String text =
                    page(entry, analysis("", said).replace("completed", status)).text();
            assertEquals(valid, text.contains("tõlgendus 7"), text);
            assertEquals(valid, text.contains("7497"), text);
            assertEquals(!valid, text.contains("tühistatud"), text);
            assertTrue(text.contains("hemolüüs 7"), text);
        }
    }

    /** The number of a container is one of its laboratory: two with the same number are not the same container. */
    @ParameterizedTest
    @MethodSource("answers")
    void twoContainersWithOneNumberAreToldApart(String entry) throws Exception {
        String one = specimen("P71", "202004030800");
        for (String root : List.of("1.2", "1.3")) {
            String text = page(
                            entry,
                            analysis(
                                    TIME,
                                    result(NUMBER, one)
                                            + result(
                                                    "<value value=\"7498\" unit=\"g/L\"/>",
                                                    one.replace("1.2", root).replace("0800", "0900"))))
                    .text();
            for (String each : List.of("1.2", "1.3"))
                assertEquals(!root.equals("1.2"), text.contains("Proovinõu ID: P71 (" + each + ")"), text);
        }
    }

    /** A sample that took a while has a day when it began and ended on it; without one end nobody can tell. */
    @ParameterizedTest
    @MethodSource("answers")
    void aSampleThatTookAWhileHasTheDayOfBothEnds(String entry) throws Exception {
        String low = "<ext:low value=\"202004030800\"/>", high = "<ext:high value=\"202004031000\"/>";
        var ways = java.util.Map.of(
                low + high,
                "Võetud: 03.04.2020",
                low + high.replace("0403", "0404"),
                "Võetud: " + WORDS,
                low,
                "Võetud: " + WORDS,
                high,
                "Võetud: " + WORDS);
        for (var way : ways.entrySet()) {
            String sample = specimen("P71", "")
                    .replace(
                            "<ext:effectiveTime value=\"\"/>",
                            "<ext:effectiveTime>" + way.getKey() + "</ext:effectiveTime>");
            String text =
                    page(entry, analysis(TIME + sample, result(NUMBER, ""))).text();
            assertTrue(text.contains(way.getValue()) && text.contains("7497"), way.getKey() + text);
        }
    }

    /** The table for the first two versions of a document writes one value; a second is not lost without a sign. */
    @ParameterizedTest
    @MethodSource("oldTables")
    void aSecondResultOfTheOldestTableIsNotLost(String entry, int version) throws Exception {
        for (String[] two : new String[][] {
            {"<value>7497</value>", "<value>7498</value>"},
            {"<value value=\"7497\"/>", "<value value=\"7498\"/>"},
            {"<value>7497</value>", "<value value=\"7498\"/>"},
            {"<value/>", "<value>7498</value>"},
            {"<value unit=\"g/L\"/>", "<value>7498</value>"}
        }) {
            String parameter =
                    "<specimen><specimenRole><specimenPlayingEntity><code code=\"P7\" displayName=\"Osa 7\"/>"
                            + "</specimenPlayingEntity></specimenRole></specimen>";
            for (String below : List.of(
                    result(two[0], "") + result(two[1], ""),
                    result(two[0] + two[1], ""),
                    result(two[0] + two[1], parameter))) {
                String text = page(entry, version, analysis(TIME, below)).text();
                String where = entry + " " + version + " " + below + ": " + text;
                boolean both = (text.contains("7497") || !two[0].contains("7497")) && text.contains("7498");
                assertTrue(both || text.contains(WORDS), where);
                assertFalse(text.contains("74977498"), where);
            }
            // One value alone is shown, and nothing is said of it.
            String alone =
                    page(entry, version, analysis(TIME, result(two[1], ""))).text();
            assertTrue(alone.contains("7498") && !alone.contains(WORDS), entry + " " + version + " " + alone);
        }
    }

    /** That table prints a reference as a text alone; one written as bounds would be missing without a sign. */
    @ParameterizedTest
    @MethodSource("oldTables")
    void theReferenceOfTheOldestTableIsNotLost(String entry, int version) throws Exception {
        String parameter = "<specimen><specimenRole><specimenPlayingEntity><code code=\"P7\" displayName=\"Osa 7\"/>"
                + "</specimenPlayingEntity></specimenRole></specimen>";
        String text = "<referenceRange><observationRange><text>2 - 8</text></observationRange></referenceRange>";
        var references = new java.util.LinkedHashMap<String, String>();
        references.put(range("3.5", "7.5", "g/L"), "3.5 - 7.5 g/L");
        references.put(text, "2 - 8");
        references.put(
                range("3.5", "7.5", "g/L").replace("</value>", "</value><text>2 - 8</text>"), "2 - 8; 3.5 - 7.5 g/L");
        references.put(
                range("3.5", "7.5", "g/L").replace("</value>", "</value><text>3,5-7.5 g/L</text>"), "3,5-7.5 g/L");
        references.put(
                range("3.5", "7.5", "g/L").replace("</value>", "</value><text>3.5 - 7.5</text>"),
                "3.5 - 7.5; 3.5 - 7.5 g/L");
        references.put(range("3.5", "7.5", "g/L") + range("4.5", "7.5", "g/L"), WORDS);
        references.put(range("3.5", "7.5", "g/L") + text, WORDS);
        String half =
                "<value><numerator><high value=\"1\"/></numerator><denominator><high nullFlavor=\"UNK\"/></denominator></value>";
        references.put(text.replace("2 - 8</text>", "mehed<br/>naised</text>" + half), "mehed naised; " + WORDS);
        for (String more : List.of("", parameter))
            for (var reference : references.entrySet()) {
                Document page = page(entry, version, analysis(TIME, result(NUMBER, more + reference.getKey())));
                Element number = page.select("td:contains(7497):not(:has(td))").first();
                String where = entry + " " + version + " " + more + reference.getKey() + " " + cells(page);
                assertTrue(number != null, where);
                List<String> row = number.closest("tr").children().eachText();
                assertTrue(row.contains(reference.getValue()), where);
                assertEquals(reference.getValue().contains(WORDS), page.text().contains(WORDS), where);
                assertTrue(row.contains("7497 g/L"), where);
            }
    }

    /** A row shows the results of every day beside one reference, so that must be the reference of each of them. */
    @ParameterizedTest
    @MethodSource("oldTables")
    void aReferenceOfTheOldestTableIsThatOfEachResult(String entry, int version) throws Exception {
        String part = "<specimen><specimenRole><specimenPlayingEntity><code code=\"P7\" displayName=\"Osa 7\"/>"
                + "</specimenPlayingEntity></specimenRole></specimen>";
        String text = "<referenceRange><observationRange><text>%s</text></observationRange></referenceRange>";
        String ratio =
                "<referenceRange><observationRange><value><numerator><high value=\"1\"/></numerator><denominator>"
                        + "<high value=\"%s\"/></denominator></value></observationRange></referenceRange>";
        String one = range("3.5", "7.5", "g/L"), other = range("6.0", "9.0", "g/L");
        String[][] cases = {
            // The first result, the second, and what stands beside both.
            {one, one, "3.5 - 7.5 g/L"},
            {one, range("3.50", "7.5", "g/L"), "3.5 - 7.5 g/L"},
            {text.formatted("2 - 8"), text.formatted(" 2 -  8 "), "2 - 8"},
            {"", "", ""},
            {one, other, WORDS},
            {one, "", WORDS},
            {one, text.formatted("3.5 - 9"), WORDS},
            {one, ratio.formatted("100"), WORDS},
            {text.formatted("2 - 8"), text.formatted("2 - 9"), WORDS},
            {text.formatted("2 - 8"), "", WORDS},
            {ratio.formatted("100"), ratio.formatted("200"), WORDS},
            {ratio.formatted("100"), "", WORDS},
            {one, range("3.5", "7.5", "mg/L"), WORDS}
        };
        String later = TIME.replace("0403", "0405"), second = "<value value=\"7498\" unit=\"g/L\"/>";
        for (String below : List.of("", part))
            for (String[] c : cases)
                for (boolean turned : new boolean[] {false, true}) {
                    String first = analysis(TIME, result(NUMBER, below + c[turned ? 1 : 0]));
                    String next = analysis(later, result(second, below + c[turned ? 0 : 1]));
                    Document page = page(entry, version, first + "</entry><entry typeCode=\"COMP\">" + next);
                    String where = entry + " " + version + " " + first + next + " " + cells(page);
                    // The page repeats the row for each entry, but no reference gives it another one.
                    var rows = rowsOf(page, "Kaalium 7");
                    assertEquals(1, rows.stream().distinct().count(), where);
                    assertEquals(below.isEmpty() ? 2 : 4, rows.size(), where);
                    List<String> cells = rows.get(0);
                    assertEquals(1, cells.stream().filter("7497 g/L"::equals).count(), where);
                    assertEquals(1, cells.stream().filter("7498 g/L"::equals).count(), where);
                    String shown =
                            turned && c[2].startsWith("3.5") ? cells.get(2).replace("3.50", "3.5") : cells.get(2);
                    assertEquals(c[2], shown, where);
                    assertEquals(c[2].equals(WORDS), page.text().contains(WORDS), where);

                    // Another analysis with the same parameter has a row and a reference of its own.
                    page = page(
                            entry,
                            version,
                            first + "</entry><entry typeCode=\"COMP\">"
                                    + next.replace("K7", "K8").replace("Kaalium 7", "Naatrium 8"));
                    where = entry + " " + version + " apart " + first + next + " " + cells(page);
                    for (String[] own : new String[][] {
                        {"Kaalium 7", "7497", c[turned ? 1 : 0]}, {"Naatrium 8", "7498", c[turned ? 0 : 1]}
                    }) {
                        rows = rowsOf(page, own[0]);
                        assertEquals(1, rows.stream().distinct().count(), where);
                        String all = rows.get(0).toString();
                        assertEquals(own[1].equals("7497"), all.contains("7497"), where);
                        assertEquals(own[1].equals("7498"), all.contains("7498"), where);
                        String reference = rows.get(0).get(2);
                        assertEquals(own[2].isEmpty(), reference.isEmpty(), where);
                        if (own[2].equals(one)) assertEquals("3.5 - 7.5 g/L", reference, where);
                        if (own[2].equals(other)) assertEquals("6.0 - 9.0 g/L", reference, where);
                        if (own[2].contains("\"200\"")) assertEquals("< 1:200", reference, where);
                    }
                    assertFalse(page.text().contains(WORDS), where);
                }
        // Two parameters of one analysis have a reference each.
        Document two = page(
                entry,
                version,
                analysis(
                        TIME,
                        result(NUMBER, part + one)
                                + result(second, part.replace("P7", "P8").replace("Osa 7", "Osa 8") + other)));
        assertEquals(
                java.util.Set.of(
                        List.of("Kaalium 7", "Osa 7", "3.5 - 7.5 g/L", "7497 g/L"),
                        List.of("Kaalium 7", "Osa 8", "6.0 - 9.0 g/L", "7498 g/L")),
                new java.util.HashSet<>(rowsOf(two, "Kaalium 7")));
        // One without a value lends no reference to the results of the others.
        String without = analysis(later, result("<value/>", other));
        Document page = page(
                entry, version, analysis(TIME, result(NUMBER, one)) + "</entry><entry typeCode=\"COMP\">" + without);
        assertEquals(
                "3.5 - 7.5 g/L",
                rowsOf(page, "Kaalium 7").get(0).get(2),
                cells(page).toString());
    }

    /** The cells of each row of this analysis, without the one for a box: name, parameter, reference, results. */
    private static List<List<String>> rowsOf(Document page, String analysis) {
        return page.select("tr:has(> td)").stream()
                .map(row -> row.select("> td").stream().map(Element::text).toList())
                .map(row -> row.contains(analysis) ? row.subList(row.indexOf(analysis), row.size()) : List.<String>of())
                .filter(row -> !row.isEmpty())
                .toList();
    }

    static Stream<Arguments> oldTables() {
        return Stream.concat(Stream.of("6.0/vastusSaatekirjale.xsl", "7.0/vastusSaatekirjale.xsl"), answers())
                .flatMap(entry -> Stream.of(1, 2).map(version -> Arguments.of(entry, version)));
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
