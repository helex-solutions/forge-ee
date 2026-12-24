package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.TreeMap;
import java.util.regex.Pattern;
import java.util.stream.IntStream;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.ValueSource;

/**
 * The dental pages, hambakaart.xsl and hambastaatus.xsl of 5.1 to 9.0 ({@code strict/dental.xsl}, HTML policy rule 7).
 * Each case is a published sample with one change.
 */
class StrictDentalTest {
    private static final String WORDS = "[ei saa töödelda]";
    private static final String RECORD = "hambakaart";
    private static final String STATUS = "hambastaatus";
    private static final List<String> VERSIONS = List.of("5.1", "6.0", "7.0", "8.0", "9.0");
    /** The lines by which the published script gives a place its picture. */
    private static final Pattern SCRIPT = Pattern.compile(
            "\\$\\('\\.((?:active-)?tooth-image-\\w+)'\\)\\.attr\\('src'\\s*,\\s*'data:image/\\w+;base64,([^']*)'\\)");

    private static String sample(String page) throws Exception {
        return Files.readString(Path.of(StrictDentalTest.class
                        .getResource("/org/helex/forge/cda/xsl/strict-pages/cases/8.0")
                        .toURI())
                .resolve(page.equals(RECORD) ? "CDA_Hambaravikaart.xml" : "CDA_Hamba_staatus.xml"));
    }

    private static String changed(String xml, String pattern, String replacement) {
        String result = Pattern.compile(pattern, Pattern.DOTALL).matcher(xml).replaceFirst(replacement);
        assertNotEquals(xml, result, pattern);
        return result;
    }

    /** The document with this written into the start tag of the status entry of a tooth, and into its content. */
    private static String status(String page, String tooth, String attribute, String content) throws Exception {
        return changed(
                sample(page),
                "(<observation classCode=\"OBS\" moodCode=\"EVN\")(>\\s*<code code=\"270479002\"[^>]*/>)"
                        + "(\\s*(?:<text>[^<]*</text>\\s*)?<targetSiteCode code=\"" + tooth + "\")",
                "$1 " + attribute + "$2" + content + "$3");
    }

    private static Document render(String entry, String xml) {
        var result = CdaStylesheets.renderStrict(
                StrictEvidence.naming(xml.getBytes(StandardCharsets.UTF_8), entry), StrictEvidence.OPTIONS);
        assertEquals(entry, result.entry());
        return Jsoup.parse(result.html());
    }

    /** The chart: the only table with 32 pictures or more in two rows of 16. */
    private static List<Element> chart(Document html) {
        var tables = html.select("table").stream()
                .filter(t -> t.select("> tbody > tr").size() == 2
                        && t.select("> tbody > tr > td").size() == 32)
                .toList();
        assertEquals(1, tables.size());
        return tables.get(0).select("> tbody > tr > td");
    }

    private static Element place(Document html, String number) {
        var places = chart(html).stream()
                .filter(td -> td.text().matches(Pattern.quote(number) + "(\\(.*| .*)?"))
                .toList();
        assertEquals(1, places.size(), number);
        return places.get(0);
    }

    private static List<String> pictures(Element where) {
        return where.select("img").eachAttr("alt");
    }

    private static String published(String entry) throws Exception {
        try (var in = CdaStylesheets.class.getResourceAsStream("/org/helex/forge/cda/xsl/" + entry)) {
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    private static final String TARGET = "\" codeSystem=\"1.3.6.1.4.1.28284.6.2.1.92.1\" codeSystemName=\"Hambavalem\"";
    private static final String CARIES =
            "<value xsi:type=\"CD\" code=\"Ce1\" displayName=\"Emailikaaries\" codeSystem=\"1.2.3\"/>";

    /** A finding under the status of a tooth. */
    private static String finding(String code, String attribute, String content) {
        return "<entryRelationship typeCode=\"COMP\"><observation classCode=\"OBS\" moodCode=\"EVN\" " + attribute
                + "><code code=\"" + code
                + "\" codeSystem=\"2.16.840.1.113883.6.96\" displayName=\"Leid\"/><statusCode code=\"completed\"/>"
                + content + "</observation></entryRelationship>";
    }

    /** The entry with the status of a tooth. */
    private static String entry(String tooth, String attribute, String findings) {
        return "<entry><observation classCode=\"OBS\" moodCode=\"EVN\" " + attribute
                + "><code code=\"270479002\" codeSystem=\"2.16.840.1.113883.6.96\" displayName=\"Hamba staatus\"/>"
                + "<targetSiteCode code=\"" + tooth + TARGET + "/>" + findings + "</observation></entry>";
    }

    /** The published sample with only these entries about the teeth, and with this content of the one visit. */
    private static String document(String page, String statuses, String visit) throws Exception {
        String xml = sample(page);
        var section = Pattern.compile(
                "(<code code=\"DENTCLINOBS\"(?:(?!<entry[ >]).)*)<entry[ >].*?(</section>)", Pattern.DOTALL);
        var match = section.matcher(xml);
        assertTrue(match.find(), page);
        xml = xml.substring(0, match.start())
                + match.group(1).replaceAll("(?s)<text>.*</text>", "")
                + statuses
                + match.group(2)
                + xml.substring(match.end());
        var visits = Pattern.compile(
                        "(<code code=\"DENTDISE\"(?:(?!<text>|<entry[ >]).)*).*?(</section>)", Pattern.DOTALL)
                .matcher(xml);
        if (!visits.find()) return xml;
        return xml.substring(0, visits.start())
                + visits.group(1)
                + visit
                + visits.group(2)
                + xml.substring(visits.end());
    }

    private static String visit(String attribute, String time, String content) {
        return "<entry><encounter classCode=\"ENC\" " + attribute
                + "><code code=\"DENT\" codeSystem=\"1.3.6.1.4.1.28284.6.2.2.3.3\" displayName=\"Hambaravi ravijuhtum\"/>"
                + time + content + "</encounter></entry>";
    }

    private static String diagnosis(String name, String site) {
        return "<entryRelationship typeCode=\"CAUS\"><observation classCode=\"OBS\" moodCode=\"EVN\"><code code=\"DGN\""
                + " codeSystem=\"1.3.6.1.4.1.28284.6.2.2.5.1\" displayName=\"Diagnoos\"/><statusCode code=\"completed\"/>"
                + "<value xsi:type=\"CD\" code=\"K02.1\" codeSystem=\"1.3.6.1.4.1.28284.6.2.1.13.5\" displayName=\""
                + name
                + "\"/>" + site + "</observation></entryRelationship>";
    }

    private static String work(String mood, String name, String text, String site) {
        return "<entryRelationship typeCode=\"COMP\"><procedure classCode=\"PROC\" moodCode=\"" + mood
                + "\"><code code=\"5437\" codeSystem=\"1.3.6.1.4.1.28284.6.2.1.6\" displayName=\"" + name
                + "\"><originalText>"
                + text + "</originalText></code>" + site + "</procedure></entryRelationship>";
    }

    private static String site(String tooth, String... surfaces) {
        if (surfaces.length == 0) return "<targetSiteCode code=\"" + tooth + TARGET + "/>";
        return "<targetSiteCode code=\"" + tooth + TARGET + "><qualifier>"
                + java.util.Arrays.stream(surfaces)
                        .map(s -> "<value " + (s.isEmpty() ? "nullFlavor=\"UNK\"" : "code=\"" + s + "\"")
                                + " codeSystem=\"1.3.6.1.4.1.28284.6.2.1.220.1\" codeSystemName=\"Hambapind\"/>")
                        .collect(java.util.stream.Collectors.joining("</qualifier><qualifier>"))
                + "</qualifier></targetSiteCode>";
    }

    private static final String TIME = "<effectiveTime value=\"20261201\"/>";

    private static Element workTable(Document html) {
        var tables = html.select("table:has(> tbody > tr > th:containsOwn(Visiidi kuupäev))");
        assertEquals(1, tables.size());
        return tables.first();
    }

    /** The list after the page, item by item. */
    private static List<String> rest(Document html) {
        return html.select("h3:containsOwn(Dokumendi ülejäänud andmed) ~ ul li").eachText();
    }

    /** The place of the chart in which a tooth stands, from 0 for 18 to 31 for 38. */
    private static int placeOf(int quarter, int nth) {
        int permanent = quarter > 4 ? quarter - 4 : quarter;
        int column = permanent == 1 || permanent == 4 ? 8 - nth : 7 + nth;
        return (permanent > 2 ? 16 : 0) + column;
    }

    /**
     * Every kind of tooth in every place, one document for each: its box is the one where it stands in the mouth, and its
     * picture the one that the published script gives this tooth. The place and the picture come from the number alone.
     */
    @Test
    void everyToothHasItsPlaceAndItsPicture() throws Exception {
        for (String version : VERSIONS) {
            String entry = version + "/" + STATUS + ".xsl";
            var script = new TreeMap<String, String>();
            var lines = SCRIPT.matcher(published(entry));
            while (lines.find()) script.put(lines.group(1), lines.group(2).replaceAll("\\s", ""));
            assertEquals(209, script.size(), entry);
            for (int quarter = 1; quarter <= 8; quarter++)
                for (int nth = 1; nth <= (quarter > 4 ? 5 : 8); nth++)
                    for (String kind : quarter > 4 ? List.of("") : List.of("", "L")) {
                        // Other versions than 8.0 have the same script; one quarter of each kind is enough there.
                        if (!version.equals("8.0") && quarter % 4 != 1) continue;
                        String number = "" + quarter + nth;
                        String tooth = kind + number;
                        var html =
                                render(entry, document(STATUS, entry(tooth, "", finding("80967001", "", CARIES)), ""));
                        var cells = chart(html);
                        for (int place = 0; place < 32; place++) {
                            var blue = cells.get(place).select("img[alt$=andmed olemas]");
                            assertEquals(
                                    place == placeOf(quarter, nth) ? 1 : 0,
                                    blue.size(),
                                    entry + " " + tooth + " " + place);
                            if (blue.isEmpty()) continue;
                            assertEquals("Hammas " + tooth + ", andmed olemas", blue.attr("alt"));
                            assertEquals(
                                    "data:image/jpeg;base64," + script.get("active-tooth-image-" + number),
                                    blue.attr("src"));
                            assertTrue(
                                    cells.get(place).text().contains("Ce1"),
                                    cells.get(place).text());
                            assertFalse(
                                    cells.get(place).text().contains(WORDS),
                                    cells.get(place).text());
                        }
                        // The grey teeth beside it, each the picture of its own place.
                        for (int[] other : new int[][] {{1, 1}, {2, 6}, {3, 8}, {4, 2}}) {
                            if (placeOf(other[0], other[1]) == placeOf(quarter, nth)) continue;
                            String grey = "" + other[0] + other[1];
                            var img = cells.get(placeOf(other[0], other[1])).select("img");
                            assertEquals("Hammas " + grey + ", andmeteta", img.attr("alt"));
                            assertEquals(
                                    "data:image/jpeg;base64," + script.get("tooth-image-" + grey), img.attr("src"));
                        }
                    }
        }
    }

    /** The pictures of the rows: the tooth of the row, or the whole mouth for what is of no tooth. */
    @Test
    void everyRowHasThePictureOfItsTooth() throws Exception {
        for (String version : VERSIONS) {
            String entry = version + "/" + RECORD + ".xsl";
            var script = new TreeMap<String, String>();
            var lines = SCRIPT.matcher(published(entry));
            while (lines.find()) script.put(lines.group(1), lines.group(2).replaceAll("\\s", ""));
            for (String tooth : List.of("11", "28", "36", "47", "55", "64", "73", "82", "L21")) {
                var rows = workTable(render(
                                entry,
                                document(
                                        RECORD,
                                        "",
                                        visit(
                                                "moodCode=\"EVN\"",
                                                TIME,
                                                diagnosis("Kaaries", site(tooth))
                                                        + diagnosis("Igemepõletik", "")
                                                        + work("EVN", "Täidis", "Sisu 1", site(tooth))))))
                        .select("img");
                assertEquals(List.of("Hammas " + tooth + ", andmed olemas", "Kogu hammaskond"), rows.eachAttr("alt"));
                assertEquals(
                        List.of(
                                "data:image/jpeg;base64," + script.get("active-tooth-image-" + tooth.replace("L", "")),
                                "data:image/png;base64," + script.get("tooth-image-full")),
                        rows.eachAttr("src"));
            }
        }
    }

    /** Nothing is held back in a published sample, so none has the words or the banner that says so. */
    @Test
    void aPublishedSampleHasNoWarning() throws Exception {
        for (String version : VERSIONS)
            for (String page : List.of(RECORD, STATUS)) {
                var html = render(version + "/" + page + ".xsl", sample(page));
                assertFalse(html.text().contains(WORDS), version + page);
                assertFalse(html.text().contains("staatus märkimata"), version + page);
            }
    }

    /** A diagnosis of one tooth without work is never one of the whole mouth. */
    @Test
    void aDiagnosisWithoutWorkNamesItsTooth() throws Exception {
        String denied = work("EVN\" negationInd=\"true", "Täidis", "Sisu 1", site("17"));
        for (String version : VERSIONS)
            for (String more : List.of("", denied)) {
                String entry = version + "/hambakaart.xsl";
                var html = render(
                        entry,
                        document(
                                RECORD,
                                "",
                                visit(
                                        "moodCode=\"EVN\"",
                                        TIME,
                                        diagnosis("Dentiinikaaries", site("17"))
                                                + diagnosis("Igemepõletik", "")
                                                + diagnosis("Tundmatu koht", "<targetSiteCode nullFlavor=\"UNK\"/>")
                                                + more)));
                var rows = workTable(html).select("tr:has(td)");
                assertEquals(3, rows.size(), rows.text());
                // The denied work would stand in the row of its tooth.
                assertEquals(
                        "01.12.2026 17 K02.1 - Dentiinikaaries" + (more.isEmpty() ? "" : " " + WORDS),
                        rows.get(0).text());
                assertEquals(List.of("Hammas 17, andmed olemas"), pictures(rows.get(0)));
                assertEquals(WORDS + " K02.1 - Tundmatu koht", rows.get(1).text());
                assertEquals(List.of(), pictures(rows.get(1)));
                assertEquals(List.of("Kogu hammaskond"), pictures(rows.get(2)));
                assertEquals(
                        more.isEmpty() ? "17 17 staatus märkimata" : "17 17 " + WORDS,
                        place(html, "17").text());
                assertFalse(pictures(place(html, "17")).toString().contains("andmeteta"));
            }
    }

    /** Each work has its own text and all its surfaces, also without a diagnosis; planned work says so. */
    @Test
    void theRowOfAWorkSaysWhatThatWorkIs() throws Exception {
        String works = work("EVN", "Kolme pinna täidis, 2 seansi töö, 1 kiht", "Sisu 1", site("46", "1", "2", "3"))
                + work("EVN", "Täidis", "Sisu 2", site("46", "4") + site("35", "5", ""))
                + work("INT", "Täidis", "Sisu 3", site("46"));
        for (String version : VERSIONS) {
            var html =
                    render(version + "/hambakaart.xsl", document(RECORD, "", visit("moodCode=\"EVN\"", TIME, works)));
            assertEquals(
                    List.of(
                            "01.12.2026 35 5437 - Täidis",
                            "Sisu: Sisu 2 Hamba pind: 5[ei ole märgitud]",
                            "46 5437 - Kolme pinna täidis, 2 seansi töö, 1 kiht",
                            "Sisu: Sisu 1 Hamba pind: 123",
                            "5437 - Täidis",
                            "Sisu: Sisu 2 Hamba pind: 4",
                            "5437 - Täidis (planeeritud)",
                            "Sisu: Sisu 3"),
                    workTable(html).select("tr:has(td)").eachText());
            String rest = String.join("\n", rest(html));
            assertTrue(rest.contains("Koht: 46, pinnad 1, 2, 3"), rest);
            assertTrue(rest.contains("Koht: 46, pind 4; Koht: 35, pinnad 5, [ei ole märgitud]"), rest);
        }
        var planned = render(
                "8.0/hambakaart.xsl",
                document(RECORD, "", visit("moodCode=\"INT\"", TIME, work("EVN", "Täidis", "Sisu", site("46")))));
        assertTrue(
                workTable(planned).text().contains("01.12.2026 (planeeritud) 46"),
                workTable(planned).text());
    }

    /** A character that does not show, or the case of a letter, makes no plan of work that was done, and none of a plan. */
    @Test
    void aMoodCountsWithoutWhatDoesNotShow() throws Exception {
        for (String version : VERSIONS)
            for (String mood : List.of("EVN\u200b", "\u00a0EVN", "evn", "INT\u200b", "XYZ")) {
                var html = render(
                        version + "/hambakaart.xsl",
                        document(
                                RECORD, "", visit("moodCode=\"EVN\"", TIME, work(mood, "Täidis", "Sisu", site("46")))));
                assertEquals(
                        mood.contains("INT") || mood.contains("XYZ"),
                        html.text().contains("5437 - Täidis (planeeritud)"),
                        version + " " + mood);
            }
    }

    /** The surfaces of the published sample stand in the list as the document has them. */
    @Test
    void theListNamesEverySurface() throws Exception {
        for (String entry : List.of("5.1/hambakaart.xsl", "8.0/hambakaart.xsl", "9.0/hambakaart.xsl", "8.0/main.xsl")) {
            String rest = String.join("\n", rest(render(entry, sample(RECORD))));
            for (String said : List.of(
                    "Koht: 17, pinnad 1, 2, 3; Koht: 35, pinnad 1, 2, 3",
                    "Koht: 14, pinnad 1, 2",
                    "Koht: 14, pinnad 4, 5")) assertTrue(rest.contains(said), entry + " " + said + "\n" + rest);
        }
    }

    /** A digit without a name, such as a degree, is not taken for said because the words above it have the same digit. */
    @Test
    void aDigitIsNotSaidByTheWordsAboveIt() throws Exception {
        String worn =
                "<value code=\"W\" displayName=\"Kulumine, 3 pinda\"><qualifier><value code=\"3\"/></qualifier></value>";
        for (String entry : List.of("8.0/hambakaart.xsl", "8.0/main.xsl")) {
            var html = render(entry, document(RECORD, entry("17", "", finding("80967001", "", worn)), ""));
            assertTrue(rest(html).toString().contains("Leid: Kulumine, 3 pinda; 3"), entry + rest(html));
        }
    }

    /** The page has no date for a visit that has a first and a last day. */
    @Test
    void aVisitFromOneDayToAnotherHasBoth() throws Exception {
        String time = "<effectiveTime><low value=\"20261130\"/><high value=\"20261201\"/></effectiveTime>";
        var html = render(
                "8.0/hambakaart.xsl",
                document(RECORD, "", visit("moodCode=\"EVN\"", time, work("EVN", "Täidis", "Sisu", site("46")))));
        assertTrue(
                workTable(html).text().contains("30.11.2026 - 01.12.2026 46"),
                workTable(html).text());
    }

    /** A denied finding is no fact, whichever it is; the page writes no yes or no beside a finding of a tooth. */
    @ParameterizedTest
    @CsvSource({
        "278651003, true",
        "251333000, true",
        "80967001, true",
        "278651003, 1",
        "278651003, maybe",
        "251333000, 1"
    })
    void aDeniedFindingIsNoFact(String code, String mark) throws Exception {
        String value = "<value xsi:type=\"CD\" code=\"AH4\" codeSystem=\"1.2.3\" displayName=\"Hamba arenguhäire\"/>";
        for (String version : VERSIONS)
            for (String page : List.of(RECORD, STATUS))
                for (String content : List.of(value, "")) {
                    var html = render(
                            version + "/" + page + ".xsl",
                            document(
                                    page, entry("17", "", finding(code, "negationInd=\"" + mark + "\"", content)), ""));
                    String at = version + page + code + mark + content;
                    assertEquals("17 17 " + WORDS, place(html, "17").text(), at);
                    var tables = html.select("table:not(:has(table))").text();
                    assertFalse(tables.contains("AH4") || tables.contains("arenguhäire"), at + tables);
                    assertTrue(
                            rest(html).toString().contains("Leid: " + WORDS)
                                    || rest(html).toString().contains("Leid: Ei"),
                            at + rest(html));
                }
    }

    /** What would look like a healthy tooth: a finding without a code to write, or a status without a finding. */
    @ParameterizedTest
    @ValueSource(
            strings = {
                "<value nullFlavor=\"UNK\"/>",
                "",
                "<value displayName=\"Kaaries\"/>",
                "<value code=\"Ce1\" nullFlavor=\"UNK\"/>",
                "none"
            })
    void aToothWithoutAKnownFindingIsNotHealthy(String value) throws Exception {
        String findings = value.equals("none") ? "" : finding("80967001", "", value);
        for (String page : List.of(RECORD, STATUS)) {
            var html = render("8.0/" + page + ".xsl", document(page, entry("17", "", findings), ""));
            assertTrue(
                    place(html, "17").text().endsWith("17 " + WORDS),
                    place(html, "17").text());
            var healthy = render(
                    "8.0/" + page + ".xsl",
                    document(
                            page,
                            entry(
                                    "17",
                                    "",
                                    finding("80967001", "", "<value code=\"T\" displayName=\"Terve hammas\"/>")),
                            ""));
            assertEquals("17", place(healthy, "17").text());
        }
    }

    /** Three findings have a letter of their own in the chart and need no code. */
    @ParameterizedTest
    @CsvSource({"286546002, ITS", "4356008, IT", "66383009, G"})
    void aFindingWithItsOwnLetterIsShown(String code, String letter) throws Exception {
        var html = render("8.0/hambakaart.xsl", document(RECORD, entry("17", "", finding(code, "", "")), ""));
        assertEquals("17 " + letter, place(html, "17").text());
    }

    /** The chart does not read these, so it must not call the tooth one without data. */
    @Test
    void aToothThatTheChartLeavesOutIsNamed() throws Exception {
        String status = entry("17", "", finding("80967001", "", CARIES));
        String organized = status.replace(
                        "<entry>",
                        "<entry><organizer classCode=\"CLUSTER\" moodCode=\"EVN\"><statusCode code=\"completed\"/><component>")
                .replace("</entry>", "</component></organizer></entry>");
        String alone =
                "<entry><observation classCode=\"OBS\" moodCode=\"EVN\"><code code=\"80967001\" displayName=\"Kaaries\"/>"
                        + site("17") + CARIES + "</observation></entry>";
        for (String page : List.of(RECORD, STATUS))
            for (String entries : List.of(organized, alone)) {
                var place = place(render("8.0/" + page + ".xsl", document(page, entries, "")), "17");
                assertEquals("17 17 " + WORDS, place.text());
                assertEquals(List.of("Hammas 17, andmeid ei saa näidata"), pictures(place));
            }
        // Only work names the milk tooth: its place has the permanent one, of which nothing is said.
        var html = render(
                "8.0/hambakaart.xsl",
                document(RECORD, "", visit("moodCode=\"EVN\"", TIME, work("EVN", "Täidis", "Sisu", site("51")))));
        assertEquals("11 51 staatus märkimata", place(html, "11").text());
        assertEquals(List.of("Hammas 11, andmeteta"), pictures(place(html, "11")));
    }

    /** The finding of another tooth in a status: neither of the two is shown as if it were the whole truth. */
    @Test
    void aFindingOfAnotherToothMarksBoth() throws Exception {
        var html = render(
                "8.0/hambakaart.xsl",
                document(RECORD, entry("16", "", finding("80967001", "", site("17") + CARIES)), ""));
        assertEquals("16 Ce1 16 " + WORDS, place(html, "16").text());
        assertEquals("17 17 " + WORDS, place(html, "17").text());
        for (String version : VERSIONS)
            for (String page : List.of(RECORD, STATUS)) {
                html = render(
                        version + "/" + page + ".xsl",
                        document(page, entry("16", "", finding("80967001", "", site("17") + CARIES)), ""));
                assertEquals("16 Ce1 - Emailikaaries (hammas 17) " + WORDS, rowOf(html));
                // One of the same tooth, with its surface, has no remark.
                html = render(
                        version + "/" + page + ".xsl",
                        document(page, entry("16", "", finding("80967001", "", site("16", "4") + CARIES)), ""));
                assertFalse(rowOf(html).contains("hammas"), rowOf(html));
            }
    }

    /** Work that the document does not know is not done, for whatever reason it is not known. */
    @ParameterizedTest
    @ValueSource(strings = {"NA", "NI", "UNK"})
    void workThatIsNotKnownIsNotDone(String reason) throws Exception {
        String done = work("EVN", "Täidis", "Sisu", site("17"));
        String unknown = done.replace("moodCode=\"EVN\"", "moodCode=\"EVN\" nullFlavor=\"" + reason + "\"");
        assertFalse(done.equals(unknown));
        for (String version : VERSIONS) {
            var html =
                    render(version + "/hambakaart.xsl", document(RECORD, "", visit("moodCode=\"EVN\"", TIME, unknown)));
            assertTrue(rest(html).contains("Täidis: Sisu: " + WORDS), rest(html).toString());
            assertFalse(html.text().contains("5437 - Täidis"), html.text());
            assertTrue(place(html, "17").text().contains("17 " + WORDS));
        }
    }

    /** A stopped finding with a code and no name. */
    @Test
    void aStoppedFindingWithoutANameSaysSo() throws Exception {
        for (String name : List.of("", " displayName=\"\"")) {
            String caries = finding("80967001", "", CARIES.replace(" displayName=\"Emailikaaries\"", name))
                    .replace("completed", "aborted");
            for (String page : List.of(RECORD, STATUS)) {
                var html = render("8.0/" + page + ".xsl", document(page, entry("17", "", caries), ""));
                assertEquals("17 Ce1 - (katkestatud)", rowOf(html, "Ce1 - "));
            }
        }
    }

    /** Held back above or below what names the tooth: work in a cancelled visit, a denied finding without a tooth of its own. */
    @Test
    void whatIsHeldBackAboveOrBelowMarksTheTooth() throws Exception {
        String cancelled = visit(
                "moodCode=\"EVN\"",
                "<statusCode code=\"cancelled\"/>" + TIME,
                work("EVN", "Täidis", "Sisu", site("17")));
        assertEquals(
                "17 17 " + WORDS,
                place(render("8.0/hambakaart.xsl", document(RECORD, "", cancelled)), "17")
                        .text());
        String findings = finding("80967001", "", CARIES) + finding("287451003", "negationInd=\"true\"", CARIES);
        assertEquals(
                "17 Ce1 17 " + WORDS,
                place(render("8.0/hambakaart.xsl", document(RECORD, entry("17", "", findings), "")), "17")
                        .text());
    }

    /** The answers of the page to the questions about all the teeth stand in the list with their answer, never by their name. */
    @Test
    void aDeniedAnswerIsNeverABareName() throws Exception {
        for (String version : VERSIONS)
            for (String page : List.of(RECORD, STATUS)) {
                String xml = sample(page)
                        .replaceAll(
                                "negationInd=\"(?:true|false)\"(>\\s*<code code=\"(?:163151002|251333000|90910008)\")",
                                "negationInd=\"true\"$1");
                for (String item : rest(render(version + "/" + page + ".xsl", xml)))
                    assertFalse(
                            item.matches("Saneeritud|Intaktne hammaskond|Kõrge kaariese risk"), version + page + item);
            }
    }

    /** The 32 places stand as in the mouth seen from the front: the upper teeth 18 to 28, the lower 48 to 38. */
    @ParameterizedTest
    @ValueSource(strings = {RECORD, STATUS})
    void thePlacesStandInTheirOrder(String page) throws Exception {
        String minimal = sample(page)
                .replaceAll(
                        "(?s)<entry(?=[ >])(?:(?!</entry>).)*?displayName=\"Hamba staatus\"(?:(?!</entry>).)*</entry>",
                        "")
                .replaceAll("<targetSiteCode code=\"L?\\d\\d\"", "<targetSiteCode code=\"99\"");
        var expected = new java.util.ArrayList<String>();
        for (int[] row : new int[][] {{1, 2}, {4, 3}}) {
            IntStream.iterate(8, n -> n > 0, n -> n - 1).forEach(n -> expected.add("" + row[0] + n));
            IntStream.rangeClosed(1, 8).forEach(n -> expected.add("" + row[1] + n));
        }
        var places = chart(render("8.0/" + page + ".xsl", minimal));
        assertEquals(expected, places.stream().map(Element::text).toList());
        for (var place : places) assertEquals(List.of("Hammas " + place.text() + ", andmeteta"), pictures(place));
    }

    /** A tooth with a status is blue and has its codes; of two teeth in one place each has its number. */
    @ParameterizedTest
    @ValueSource(strings = {RECORD, STATUS})
    void aPlaceTellsItsTeethApart(String page) throws Exception {
        var html = render("8.0/" + page + ".xsl", sample(page));
        assertEquals("17 A123", place(html, "17").text());
        assertEquals(List.of("Hammas 17, andmed olemas"), pictures(place(html, "17")));
        assertEquals("28(L28) L28 Ce1 28", place(html, "28").text());
        assertEquals(List.of("Hammas L28, andmed olemas", "Hammas 28, andmeteta"), pictures(place(html, "28")));
        assertEquals("37(L37) L37 X 37", place(html, "37").text());
        assertTrue(place(html, "11").text().contains("51 X"), place(html, "11").text());
        assertTrue(place(html, "11").text().contains("11 O"), place(html, "11").text());
    }

    /** A status that is no fact must not leave its tooth grey, as one of which nothing is recorded. */
    @ParameterizedTest
    @CsvSource({
        "hambakaart, negationInd=\"true\", ''",
        "hambastaatus, negationInd=\"true\", ''",
        "hambakaart, negationInd=\"maybe\", ''",
        "hambastaatus, nullFlavor=\"UNK\", '<value code=\"1\"/>'",
        "hambakaart, '', '<statusCode code=\"cancelled\"/>'",
        "hambastaatus, '', '<statusCode code=\"nullified\"/>'"
    })
    void aStatusThatIsNoFactIsMarkedInTheChart(String page, String attribute, String content) throws Exception {
        for (String version : VERSIONS) {
            var html = render(version + "/" + page + ".xsl", status(page, "17", attribute, content));
            assertEquals("17 17 " + WORDS, place(html, "17").text());
            assertFalse(html.text().contains("Amalgaam Täidise tüüp: Jääv"), "the filling of the tooth");
            assertEquals("16", place(html, "16").text());
        }
    }

    /** One finding of a tooth is cancelled; the others stay, and the place says that something is held back. */
    @Test
    void aCancelledFindingIsMarkedBesideTheOthers() throws Exception {
        String xml = changed(
                sample(RECORD),
                "(<targetSiteCode code=\"22\"(?:(?!<observation).)*<entryRelationship[^>]*>\\s*<observation classCode=\"OBS\" moodCode=\"EVN\")",
                "$1 negationInd=\"true\"");
        var place = place(render("8.0/hambakaart.xsl", xml), "22");
        assertEquals("22 Kr 22 " + WORDS, place.text());
    }

    /** The page draws two teeth in a place; a third one, whose status it leaves out of the chart, is named there. */
    @Test
    void aThirdToothInAPlaceIsNamed() throws Exception {
        String xml = sample(RECORD).replace("<targetSiteCode code=\"17\"", "<targetSiteCode code=\"L11\"");
        assertNotEquals(sample(RECORD), xml);
        String text = place(render("8.0/hambakaart.xsl", xml), "11").text();
        assertTrue(text.contains("L11 " + WORDS), text);
        assertTrue(text.contains("11 O") && text.contains("51 X"), text);
    }

    /** What stands below the chart, for the entries that have no place in it. */
    private static List<String> besideChart(Document html) {
        return chart(html).get(0).closest("table").parent().select("> p").eachText();
    }

    /** The status of something that is no tooth: it stands beside the chart, and at the teeth that it may mean. */
    @ParameterizedTest
    @CsvSource({
        "19, ''",
        "56, ''",
        "99, ''",
        "l17, L17",
        "L51, ''",
        "' 17', 17",
        "1 7, 17",
        "17-16, 17 16",
        "17 tooth-image-18, 17 18",
        "1L7, 17 L17",
        "17L, 17 L17",
        "LL17, 17 L17",
        "017, 17",
        "117, 11 17",
        "11-13, 11 12 13",
        "12-21, 12 11 21",
        "active-tooth-image-18, 18",
        "'', ''"
    })
    void aStatusOfNoToothStandsBesideTheChart(String code, String meant) throws Exception {
        String status = entry(code, "", finding("80967001", "", CARIES));
        for (String version : VERSIONS)
            for (String page : List.of(RECORD, STATUS)) {
                String at = version + " " + page + " " + code;
                var html = render(
                        version + "/" + page + ".xsl",
                        document(page, status + entry("15", "", finding("80967001", "", CARIES)), ""));
                assertEquals(List.of((code.strip() + " " + WORDS).strip()), besideChart(html), at);
                if (code.equals("11-13")) assertFalse(place(html, "14").text().contains(WORDS), at);
                for (String tooth : meant.isEmpty() ? List.<String>of() : List.of(meant.split(" "))) {
                    var place = place(html, tooth.replace("L", ""));
                    assertTrue(place.text().contains(tooth + " " + WORDS), at + ": " + place.text());
                    // Beside an additional tooth stands the permanent one, of which nothing is said.
                    if (!tooth.startsWith("L"))
                        assertFalse(pictures(place).toString().contains("andmeteta"), at);
                }
                // The other tooth is as before.
                assertEquals("15 Ce1", place(html, "15").text(), at);
                // The finding stands with the code as it was written, and with no picture of a tooth.
                var row = html.select("tr:has(td:containsOwn(Emailikaaries))").stream()
                        .filter(tr -> !tr.text().startsWith("15"))
                        .findFirst()
                        .orElseThrow();
                assertEquals((code.strip() + " " + WORDS + " Ce1 - Emailikaaries").strip(), row.text(), at);
                assertEquals(List.of(), pictures(row), at);
            }
        // From one milk tooth to another stand milk teeth.
        String milk = chartText(render(
                "8.0/hambakaart.xsl", document(RECORD, entry("53-51", "", finding("80967001", "", CARIES)), "")));
        for (String tooth : List.of("53", "52", "51")) assertTrue(milk.contains(tooth + " " + WORDS), milk);
        for (String tooth : List.of("13", "12", "11", "54")) assertFalse(milk.contains(tooth + " " + WORDS), milk);
        // One that is no fact has its words in the list and no row.
        var denied = render(
                "8.0/hambastaatus.xsl",
                document(STATUS, entry(code, "negationInd=\"true\"", finding("80967001", "", CARIES)), ""));
        assertEquals(List.of((code.strip() + " " + WORDS).strip()), besideChart(denied));
        assertTrue(
                rest(denied).contains("Hamba staatus: " + WORDS), rest(denied).toString());
        assertFalse(denied.text().contains("Emailikaaries"));
    }

    /** A status of two teeth: the page would show the finding on both, or on the first of them. */
    @Test
    void aStatusOfTwoTeethIsMarkedAtBoth() throws Exception {
        String two = entry("17", "", finding("80967001", "", CARIES)).replace(site("17"), site("17") + site("16"));
        for (String page : List.of(RECORD, STATUS)) {
            var html = render("8.0/" + page + ".xsl", document(page, two, ""));
            assertEquals(List.of("17, 16 " + WORDS), besideChart(html));
            for (String tooth : List.of("17", "16")) {
                assertTrue(
                        place(html, tooth).text().contains(tooth + " " + WORDS),
                        place(html, tooth).text());
                assertFalse(pictures(place(html, tooth)).toString().contains("andmeteta"));
            }
            assertEquals("17, 16 " + WORDS + " Ce1 - Emailikaaries", rowOf(html));
            // The finding says itself of which of the two it is.
            var one = render("8.0/" + page + ".xsl", document(page, two.replace(CARIES, site("16") + CARIES), ""));
            assertEquals("17, 16 " + WORDS + " Ce1 - Emailikaaries (hammas 16)", rowOf(one));
            var other = render("8.0/" + page + ".xsl", document(page, two.replace(CARIES, site("15") + CARIES), ""));
            assertEquals("17, 16 " + WORDS + " Ce1 - Emailikaaries (hammas 15) " + WORDS, rowOf(other));
        }
        // The samples have no such line.
        for (String page : List.of(RECORD, STATUS))
            assertEquals(List.of(), besideChart(render("8.0/" + page + ".xsl", sample(page))));
    }

    private static String chartText(Document html) {
        return chart(html).stream().map(Element::text).collect(java.util.stream.Collectors.joining(" | "));
    }

    /** The row of the table of the teeth with the only finding. */
    private static String rowOf(Document html) {
        return rowOf(html, "Emailikaaries");
    }

    private static String rowOf(Document html, String text) {
        // The record has the table of every tooth and one for each kind of finding; the row is the same.
        var rows = html.select("tr:has(> td:containsOwn(" + text + "))").stream()
                .map(Element::text)
                .distinct()
                .toList();
        assertEquals(1, rows.size(), rows.toString());
        return rows.get(0);
    }

    /** A finding below another one, or in a group: the page does not read it, so a healthy tooth would hide it. */
    @Test
    void aHealthyToothHidesNoFindingBelow() throws Exception {
        String healthy = "<value xsi:type=\"CD\" code=\"T\" displayName=\"Terve hammas\" codeSystem=\"1.2.3\"/>";
        for (String own : List.of("", site("17", "4"))) {
            String caries = finding("80967001", "", CARIES + own);
            String group =
                    "<entryRelationship typeCode=\"COMP\"><organizer classCode=\"CLUSTER\" moodCode=\"EVN\"><statusCode code=\"completed\"/>"
                            + caries.replace("entryRelationship typeCode=\"COMP\"", "component")
                                    .replace("entryRelationship", "component")
                            + "</organizer></entryRelationship>";
            for (String findings :
                    List.of(finding("278651003", "", healthy + caries), finding("278651003", "", healthy) + group))
                for (String version : VERSIONS)
                    for (String page : List.of(RECORD, STATUS)) {
                        var html = render(version + "/" + page + ".xsl", document(page, entry("17", "", findings), ""));
                        assertTrue(
                                place(html, "17").text().contains("17 " + WORDS),
                                place(html, "17").text());
                        assertTrue(
                                String.join("\n", rest(html)).contains("Emailikaaries"),
                                rest(html).toString());
                    }
        }
        // The measures of these four are read by the page, or listed.
        for (String code : List.of("286546002", "4356008", "66383009", "278615005")) {
            String measured = entry(
                    "17",
                    "",
                    finding(
                            code,
                            "",
                            CARIES + finding("81827009", "", "<value xsi:type=\"PQ\" value=\"3\" unit=\"mm\"/>")));
            assertFalse(
                    place(render("8.0/hambastaatus.xsl", document(STATUS, measured, "")), "17")
                            .text()
                            .contains(WORDS),
                    code);
        }
    }

    /** Work or a finding that was begun and not finished says so, as planned work does. */
    @ParameterizedTest
    @CsvSource({
        "aborted, katkestatud",
        "Aborted, katkestatud",
        "held, peatatud",
        "suspended, peatatud",
        "new, planeeritud"
    })
    void whatWasStoppedSaysSo(String status, String word) throws Exception {
        String label = " (" + word + ")",
                code = "<statusCode code=\"" + status + "\"/>",
                done = "<statusCode code=\"completed\"/>";
        String caries = finding("80967001", "", CARIES), gum = finding("66383009", "", CARIES);
        String other = finding("80967001", "", CARIES.replace("Emailikaaries", "Dentiinikaaries"));
        String visits = visit(
                        "moodCode=\"EVN\"",
                        TIME,
                        diagnosis("Kaaries", site("17")).replace(done, code)
                                + work("EVN", "Täidis", "Sisu 1", site("17")).replace("</code>", "</code>" + code)
                                + work("EVN", "Kroon", "Sisu 2", site("17")))
                + visit(
                        "moodCode=\"EVN\"",
                        code + TIME.replace("1201", "1202"),
                        work("EVN", "Kroon", "Sisu 3", site("16")));
        for (String version : VERSIONS)
            for (String page : List.of(RECORD, STATUS)) {
                // Of two findings only the stopped one has the word; one under a stopped status has it too.
                String statuses = entry("17", "", caries.replace(done, code) + other)
                        + entry("16", "", code + gum).replace(site("16") + code, code + site("16"));
                var html = render(version + "/" + page + ".xsl", document(page, statuses, visits));
                assertEquals(
                        "17 Ce1 Ce1 17 Emailikaaries" + label, place(html, "17").text(), version);
                assertTrue(
                        place(html, "16").text().endsWith("16 Leid" + label),
                        place(html, "16").text());
                var table = html.select("tr:has(td:containsOwn(kaaries)), tr:has(td:containsOwn(G - ))")
                        .text();
                assertTrue(table.contains("Ce1 - Emailikaaries" + label), table);
                assertTrue(table.contains("G - Leid" + label), table);
                assertFalse(table.contains("Dentiinikaaries" + label), table);
                String rest = String.join("\n", rest(html));
                assertTrue(rest.contains("Hamba staatus" + label), rest);
                if (page.equals(STATUS)) continue;
                assertEquals(
                        List.of(
                                "01.12.2026 17 K02.1 - Kaaries" + label + " 5437 - Täidis" + label,
                                "Sisu: Sisu 1",
                                "5437 - Kroon",
                                "Sisu: Sisu 2",
                                "02.12.2026" + label + " 16 5437 - Kroon",
                                "Sisu: Sisu 3"),
                        workTable(html).select("tr:has(td)").eachText());
            }
        // The general page says it too, but not of what is only paused.
        String general = render("8.0/main.xsl", document(RECORD, "", visits)).text();
        assertEquals(!word.equals("peatatud"), general.contains("Täidis" + label), general);
    }

    /** A good status of a tooth does not cover one that may mean the same tooth. */
    @Test
    void aSecondStatusWithAnotherCodeMarksTheToothToo() throws Exception {
        String caries = finding("80967001", "", CARIES);
        String both = entry("17", "", caries) + entry(" 17", "", caries);
        for (String page : List.of(RECORD, STATUS))
            assertTrue(place(render("8.0/" + page + ".xsl", document(page, both, "")), "17")
                    .text()
                    .endsWith("17 " + WORDS));
    }

    /** An index has no place for the word on the page, so it stands in the list. */
    @Test
    void aStoppedIndexSaysSoInTheList() throws Exception {
        String index =
                "<entry><observation classCode=\"OBS\" moodCode=\"EVN\"><code code=\"364126007\" displayName=\"HI indeks\"/>"
                        + "<statusCode code=\"%s\"/><value xsi:type=\"INT\" value=\"3\"/></observation></entry>";
        for (String page : List.of(RECORD, STATUS)) {
            String rest = rest(render("8.0/" + page + ".xsl", document(page, index.formatted("aborted"), "")))
                    .toString();
            assertTrue(rest.contains("HI indeks (katkestatud)"), rest);
            rest = rest(render("8.0/" + page + ".xsl", document(page, index.formatted("completed"), "")))
                    .toString();
            assertFalse(rest.contains("HI indeks"), rest);
        }
    }

    /** Only a leading L stands for an additional tooth: 1L7 is no tooth. */
    @Test
    void aLetterWithinACodeIsNoTooth() throws Exception {
        for (var code : java.util.Map.of("1L7", 0, "LL7", 0, "17L", 0, "L17", 1, "17", 1)
                .entrySet()) {
            var html = render(
                    "8.0/hambakaart.xsl",
                    document(
                            RECORD,
                            "",
                            visit("moodCode=\"EVN\"", TIME, work("EVN", "Täidis", "Sisu", site(code.getKey())))));
            assertEquals(code.getValue(), pictures(workTable(html)).size(), code.getKey());
            assertTrue(workTable(html).text().contains(code.getKey()), code.getKey());
        }
    }

    /** Without a value a diagnosis or work would be an empty dash. */
    @Test
    void aDiagnosisWithoutAValueSaysSo() throws Exception {
        String known = diagnosis("Kaaries", site("17"));
        String done = work("EVN", "Täidis", "Sisu", site("17"));
        for (String value : List.of("", "<value xsi:type=\"CD\"/>", "<value xsi:type=\"CD\" nullFlavor=\"UNK\"/>")) {
            var html = render(
                    "8.0/hambakaart.xsl",
                    document(
                            RECORD,
                            "",
                            visit("moodCode=\"EVN\"", TIME, known.replaceAll("<value [^>]*>", value) + done)));
            assertEquals(
                    "01.12.2026 17 [ei ole märgitud] 5437 - Täidis",
                    workTable(html).select("tr:has(td)").first().text());
        }
        String unnamed = done.replaceAll("<code code=\"5437\"[^>]*>", "<code nullFlavor=\"UNK\">");
        var html = render("8.0/hambakaart.xsl", document(RECORD, "", visit("moodCode=\"EVN\"", TIME, known + unnamed)));
        assertTrue(
                workTable(html).text().contains("K02.1 - Kaaries [ei ole märgitud]"),
                workTable(html).text());
    }

    /** The module alone with a chart of these places: no published page has another number, order or name of them. */
    private static String chartOf(List<String> numbers, String statuses) throws Exception {
        String places = numbers.stream()
                .map(n -> "<div class='tooth-container'><div id='status-tooth-" + n
                        + "'><img class='tooth-image tooth-image-" + n
                        + "'/></div><div class='number-container-top'><p>" + n
                        + "</p></div></div>")
                .collect(java.util.stream.Collectors.joining());
        String main =
                "<xsl:stylesheet version='3.0' xmlns:xsl='http://www.w3.org/1999/XSL/Transform' xmlns:fm='urn:forge-strict:main'>"
                        + "<xsl:import href='dental.xsl'/><xsl:template match='/' priority='99'><xsl:variable name='page'><div class='teeth-container'>"
                        + places + "</div></xsl:variable><xsl:apply-templates select='$page' mode='fm:clean'>"
                        + "<xsl:with-param name='document' select='*' tunnel='yes'/></xsl:apply-templates></xsl:template></xsl:stylesheet>";
        var factory = new net.sf.saxon.TransformerFactoryImpl();
        factory.setURIResolver((href, base) -> new javax.xml.transform.stream.StreamSource(
                CdaStylesheets.class.getResourceAsStream(
                        "/org/helex/forge/cda/xsl/strict/" + href.replaceAll("^.*/", "")),
                href));
        var out = new java.io.StringWriter();
        factory.newTransformer(new javax.xml.transform.stream.StreamSource(new java.io.StringReader(main)))
                .transform(
                        new javax.xml.transform.stream.StreamSource(new java.io.StringReader(
                                "<ClinicalDocument xmlns='urn:hl7-org:v3' xmlns:xsi='http://www.w3.org/2001/XMLSchema-instance'>"
                                        + "<component><structuredBody><component><section><code code='DENTCLINOBS'/>"
                                        + statuses
                                        + "</section></component></structuredBody></component></ClinicalDocument>")),
                        new javax.xml.transform.stream.StreamResult(out));
        return out.toString();
    }

    @Test
    void aChartOfOtherPlacesGivesWayToTheList() throws Exception {
        var places = new java.util.ArrayList<String>();
        for (int[] row : new int[][] {{1, 2}, {4, 3}}) {
            IntStream.iterate(8, n -> n > 0, n -> n - 1).forEach(n -> places.add("" + row[0] + n));
            IntStream.rangeClosed(1, 8).forEach(n -> places.add("" + row[1] + n));
        }
        assertEquals(32, Jsoup.parse(chartOf(places, "")).select("td").size());
        var swapped = new java.util.ArrayList<>(places);
        java.util.Collections.swap(swapped, 3, 4);
        var more = new java.util.ArrayList<>(places);
        more.add("11");
        for (var wrong : List.of(places.subList(0, 31), more, swapped)) {
            var html = Jsoup.parse(chartOf(
                    wrong, entry("17", "", finding("80967001", "", CARIES)) + entry("16", "negationInd=\"true\"", "")));
            // The words themselves are written later, where this empty element stands.
            html.select("span[data-forge-strict]").forEach(place -> place.text(WORDS));
            assertEquals(0, html.select("table, img").size());
            assertEquals(WORDS, html.select("p").text());
            // Everything that the document says of the teeth, whatever the page shows elsewhere.
            assertEquals(
                    List.of(
                            "Hamba staatus: Koht: 17 Leid: Emailikaaries",
                            "Leid: Emailikaaries",
                            "Hamba staatus: " + WORDS),
                    html.select("li").eachText());
        }
    }

    /** Work on something that is no tooth has no picture of one. */
    @ParameterizedTest
    @ValueSource(strings = {"19", "20", "56", "99", "active-tooth-image-18", "17 tooth-image-18"})
    void workOnNoToothHasNoPicture(String code) throws Exception {
        // Only the work and its diagnosis name the tooth in the section of the visits.
        String xml = sample(RECORD);
        int from = xml.indexOf("<code code=\"DENTDISE\"");
        int to = xml.indexOf("</section>", from);
        String visits = xml.substring(from, to);
        String changed = visits.replace("<targetSiteCode code=\"17\"", "<targetSiteCode code=\"" + code + "\"");
        assertNotEquals(visits, changed);
        var html = render("8.0/hambakaart.xsl", xml.replace(visits, changed));
        var rows = html.select("tr:contains(arsti sõnaline diagnoos 2):not(:has(table))");
        assertEquals(1, rows.size());
        assertEquals(List.of(), pictures(rows.first()), rows.text());
        assertTrue(rows.text().startsWith(code + " " + WORDS), rows.text());
    }

    /** Yes and no that the page writes itself. */
    @ParameterizedTest
    @CsvSource({"true, ei", "1, ei", "false, jah", "0, jah"})
    void theQuestionsOfThePageKeepTheirAnswer(String said, String shown) throws Exception {
        for (String page : List.of(RECORD, STATUS)) {
            String question = "negationInd=\"true\"(>\\s*<code code=\"163151002\")";
            assertTrue(Pattern.compile(question).matcher(sample(page)).find(), page);
            String xml = sample(page).replaceAll(question, "negationInd=\"" + said + "\"$1");
            var cells = render("8.0/" + page + ".xsl", xml).select("td:containsOwn(Intaktne hammaskond) + td");
            assertEquals(List.of(shown), cells.eachText(), page);
        }
    }

    @ParameterizedTest
    @CsvSource({"' negationInd=\"false\"', JAH", "' negationInd=\"true\"', EI", "'', [ei saa töödelda]"})
    void aMouthWithoutAnAnswerIsNotSaidToBeUntreated(String mark, String shown) throws Exception {
        String xml = sample(RECORD).replaceAll(" negationInd=\"false\"(>\\s*<code code=\"90910008\")", mark + "$1");
        var html = render("8.0/hambakaart.xsl", xml);
        assertEquals(
                "Saneerimine: " + shown, html.select("p:contains(Saneerimine:)").text());
    }

    /** The card of the teeth has no line for it, so each answer stands in the list, on both pages. */
    @ParameterizedTest
    @CsvSource({
        "negationInd=\"false\", Jah",
        "negationInd=\"true\", Ei",
        "negationInd=\"1\", Ei",
        "negationInd=\"ehk\", [ei saa töödelda]",
        "nullFlavor=\"UNK\", [ei ole märgitud]"
    })
    void aDeniedAnswerOfTheSummaryIsNeverLost(String mark, String shown) throws Exception {
        String xml = sample(RECORD).replaceAll("negationInd=\"false\"(>\\s*<code code=\"90910008\")", mark + "$1");
        for (String page : List.of(RECORD, STATUS))
            for (String version : VERSIONS)
                assertTrue(
                        render(version + "/" + page + ".xsl", xml).select("li").eachText().stream()
                                .anyMatch(li -> li.equals("Saneeritud: " + shown)),
                        version + " " + page);
    }

    /** The work done has a row for each procedure, and a denied one has none. */
    @Test
    void theWorkDoneIsShownAndDeniedWorkIsNot() throws Exception {
        String work = "5464 - Kolme või enama kanaliga hamba juurekanali avamine ja laiendamine";
        for (String version : VERSIONS) {
            String entry = version + "/hambakaart.xsl";
            var html = render(entry, sample(RECORD));
            assertEquals(2, html.select("td:containsOwn(" + work + ")").size(), entry);
            assertTrue(html.text().contains("Hamba pind: 123"), entry);
            String denied = changed(
                    sample(RECORD),
                    "(<procedure classCode=\"PROC\" moodCode=\"EVN\")(>\\s*<code code=\"5464\")",
                    "$1 negationInd=\"true\"$2");
            html = render(entry, denied);
            assertEquals(1, html.select("td:containsOwn(" + work + ")").size(), entry);
            assertTrue(place(html, "14").text().contains(WORDS), entry);
        }
    }

    private static final String VISIT = "<effectiveTime value=\"20091201\"/>";

    /** The rows of the work done of the visits with this date. */
    private static List<String> work(Document html, String date) {
        var rows = html.select("table:has(> tbody > tr > th:containsOwn(Visiidi kuupäev)) > tbody > tr");
        var found = new java.util.ArrayList<String>();
        boolean here = false;
        for (var row : rows) {
            // The first row of a visit has its date before the tooth, the diagnosis, the work and an empty cell.
            if (row.select("> td").size() == 5)
                here = row.selectFirst("> td").text().equals(date);
            if (here && !row.text().isBlank()) found.add(row.text());
        }
        return found;
    }

    /** The page finds the work of a visit by its time; a visit without one, or with that of another, keeps its own work. */
    @Test
    void eachVisitKeepsItsOwnWork() throws Exception {
        for (String version : VERSIONS) {
            String entry = version + "/hambakaart.xsl";
            var own = work(render(entry, sample(RECORD)), "01.12.2009");
            assertTrue(own.size() >= 4, own.toString());
            var without = own.stream()
                    .map(row -> row.replaceFirst("^01.12.2009 ?", ""))
                    .toList();
            for (String time : List.of("", "<effectiveTime nullFlavor=\"UNK\"/>", "<effectiveTime value=\"\"/>")) {
                var shown = work(render(entry, sample(RECORD).replace(VISIT, time)), "");
                assertEquals(without, shown, entry + time);
            }
            var html = render(entry, sample(RECORD).replace(VISIT, "<effectiveTime value=\"200911301147\"/>"));
            var both = work(html, "30.11.2009 11:47");
            assertEquals(own.get(own.size() - 1), both.get(both.size() - 1), entry);
            assertFalse(html.text().contains("Sisu: Sisu 2 Sisu: Sisu 2"), entry);
        }
    }

    /** A date that is none, wherever the page writes one. */
    @Test
    void aDateThatIsNoneIsNotCutIntoOne() throws Exception {
        for (String version : VERSIONS) {
            for (String page : List.of(RECORD, STATUS)) {
                String entry = version + "/" + page + ".xsl";
                var html = render(entry, sample(page).replaceAll("(ime value=\")20\\d{6}", "$120091535"));
                assertFalse(html.text().contains("15.2009") || html.text().contains("35.15"), entry);
                assertTrue(html.text().contains(WORDS), entry);
            }
        }
    }

    @Test
    void thePictureModuleIsWhatThePublishedStylesheetsGive() throws Exception {
        String module = published("strict/teeth.xsl");
        var parts = Pattern.compile("<!-- ([0-9a-f]{64}) -->\\s*<xsl:variable name=\"fd:p\\d+\"[^>]*base64,([^']*)'")
                .matcher(module);
        int seen = 0;
        while (parts.find()) {
            byte[] picture = java.util.Base64.getDecoder().decode(parts.group(2));
            var digest = java.security.MessageDigest.getInstance("SHA-256").digest(picture);
            assertEquals(parts.group(1), java.util.HexFormat.of().formatHex(digest));
            seen++;
        }
        assertEquals(65, seen);
    }
}
