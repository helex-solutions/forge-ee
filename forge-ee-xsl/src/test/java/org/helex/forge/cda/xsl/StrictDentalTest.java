package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.TreeMap;
import java.util.regex.Pattern;
import java.util.stream.IntStream;
import org.helex.forge.cda.CdaXmlException;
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

    /** Every picture of the page is the one the published script puts in the place with that class, in every version. */
    @Test
    void everyPictureIsTheOneOfThePublishedScript() throws Exception {
        for (String version : VERSIONS) {
            for (String page : List.of(RECORD, STATUS)) {
                String entry = version + "/" + page + ".xsl";
                var script = new TreeMap<String, String>();
                var lines = SCRIPT.matcher(published(entry));
                while (lines.find()) script.put(lines.group(1), lines.group(2).replaceAll("\\s", ""));
                assertEquals(209, script.size(), entry);
                var html = render(entry, sample(page));
                assertTrue(html.select("img").size() > 60, entry);
                for (var img : html.select("img")) {
                    String alt = img.attr("alt");
                    String name = alt.equals("Kogu hammaskond")
                            ? "tooth-image-full"
                            : (alt.endsWith(", andmed olemas") ? "active-" : "") + "tooth-image-"
                                    + alt.replaceAll("^Hammas L?(\\d\\d), .*$", "$1");
                    String expected = (name.equals("tooth-image-full") ? "data:image/png" : "data:image/jpeg")
                            + ";base64," + script.get(name);
                    assertEquals(expected, img.attr("src"), entry + " " + alt);
                }
            }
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

    /** The status of something that is no tooth: the chart would show the tooth that was meant without it. */
    @ParameterizedTest
    @ValueSource(strings = {"19", "56", "99", "l17", "L51", " 17", "17 tooth-image-18", "active-tooth-image-18", ""})
    void aStatusOfNoToothRefusesTheDocument(String code) throws Exception {
        for (String page : List.of(RECORD, STATUS)) {
            String xml = changed(
                    sample(page),
                    "(displayName=\"Hamba staatus\"/>\\s*(?:<text>[^<]*</text>\\s*)?)<targetSiteCode code=\"17\"",
                    "$1<targetSiteCode code=\"" + code + "\"");
            var refusal =
                    assertThrows(CdaXmlException.class, () -> render("8.0/" + page + ".xsl", xml), page + " " + code);
            assertEquals("UNSAFE_FIDELITY", refusal.getMessage());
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
