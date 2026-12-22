package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.ValueSource;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

/**
 * The ambulance card of {@code elustamine.xsl} ({@code strict/controls-resuscitation.xsl}). The published sample is
 * compared with its page in Chrome by {@link StrictPageTextTest}; here stand the shapes the sample does not have, each
 * made from it. The four versions have one stylesheet, so most cases draw 9.0 alone.
 */
class StrictResuscitationTest {
    private static final String NONE = "[ei ole märgitud]";
    private static final String UNREADABLE = "[ei saa töödelda]";
    /** The heading of what the page leaves out. */
    private static final String REST = "Dokumendi ülejäänud andmed";
    /** The reason of a line of {@code resuscitation.tsv} whose text differs from the page's by spaces alone. */
    private static final String SPACES = "the same text, with a space between a name and its value";

    private static Path pages() throws Exception {
        return Path.of(StrictResuscitationTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
    }

    private static String sample() throws Exception {
        return Files.readString(pages().resolve("cases/8.0/CDA_Kiirabikaart.xml"))
                .replaceAll("(?s)<!--.*?-->", "");
    }

    private static Document draw(String cda) {
        return draw(cda, "9.0");
    }

    private static Document draw(String cda, String version) {
        return Jsoup.parse(CdaStylesheets.renderStrict(
                        StrictEvidence.naming(cda.getBytes(StandardCharsets.UTF_8), version + "/elustamine.xsl"),
                        StrictEvidence.OPTIONS)
                .html());
    }

    /** The text of the page itself, and after it what the page leaves out. */
    private static String[] parts(Document page) {
        String text = page.body().text();
        int at = text.indexOf(REST);
        return at < 0 ? new String[] {text, ""} : new String[] {text.substring(0, at), text.substring(at)};
    }

    private static String replaced(String text, String from, String to) {
        assertTrue(text.contains(from), "the sample has no " + from);
        return text.replace(from, to);
    }

    private static String section(String cda, String code) {
        int start = cda.lastIndexOf("<section", cda.indexOf("code=\"" + code + "\""));
        return cda.substring(start, cda.indexOf("</section>", start));
    }

    private static List<String> entries(String section) {
        List<String> out = new ArrayList<>();
        Matcher match = Pattern.compile("(?s)<entry\\b.*?</entry>").matcher(section);
        while (match.find()) out.add(match.group());
        return out;
    }

    /** The entry of the nervous system findings, the first group of the objective state. */
    private static String nerves(String cda) {
        return entries(section(cda, "PATOBJ")).stream()
                .filter(entry -> entry.contains("desorienteeritud"))
                .findFirst()
                .orElseThrow();
    }

    /** The cells of the row with this label in the table with this heading, without the label. */
    private static List<String> row(Document page, String table, String label) {
        for (Element row : page.select("tr"))
            if (!row.children().isEmpty()
                    && row.child(0).text().equals(label)
                    && row.closest("table").text().contains(table))
                return row.children().stream().skip(1).map(Element::text).toList();
        return List.of();
    }

    private static List<String> filled(List<String> cells) {
        return cells.stream().filter(cell -> !cell.isBlank()).toList();
    }

    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "9.0"})
    void theLinesDeclaredForTheirSpacesDifferByNothingElse(String version) throws Exception {
        String entry = version + "/elustamine.xsl";
        Map<String, String> declared =
                new StrictPages(Path.of(System.getProperty("forge.cda.samples")), pages()).missing.get(entry);
        String strict = draw(sample(), version).body().text().replaceAll("[\\s\\p{Z}]", "");
        JsonNode baseline = new ObjectMapper()
                .readTree(pages().resolve("baseline/" + version + "-elustamine__8.0_CDA_Kiirabikaart.json")
                        .toFile());
        int seen = 0;
        for (JsonNode piece : baseline.get("text")) {
            if (!SPACES.equals(declared.get(piece.asString()))) continue;
            seen++;
            assertTrue(strict.contains(piece.asString().replaceAll("[\\s\\p{Z}]", "")), piece.asString());
        }
        assertTrue(seen >= 40, seen + " lines");
    }

    private static List<String> squeezed(Element row) {
        return row.children().stream()
                .map(cell -> cell.text().replaceAll("[\\s\\p{Z}]", ""))
                .filter(cell -> !cell.isEmpty())
                .toList();
    }

    /** The published page's rows: their cells, in their order, stand in one row of the strict page. */
    @Test
    void everyRowOfThePublishedPageIsARowOfTheStrictOne() throws Exception {
        byte[] cda = StrictEvidence.naming(sample().getBytes(StandardCharsets.UTF_8), "9.0/elustamine.xsl");
        var strict = draw(sample()).select("tr").stream()
                .map(StrictResuscitationTest::squeezed)
                .toList();
        List<List<String>> lost = new ArrayList<>();
        for (Element row : Jsoup.parse(StrictPages.published(cda)).select("tr")) {
            List<String> cells = squeezed(row);
            if (cells.size() > 1 && !strict.contains(cells)) lost.add(cells);
        }
        // The sample's 200215235959 is no time: the page prints 23.15.2002 59:59, strict [ei saa töödelda].
        // It gives blood in vomit the code of blood in stool: the page has both answers in one row, strict in two.
        assertEquals(3, lost.size(), lost.toString());
        for (List<String> cells : lost)
            assertTrue(
                    cells.toString().contains("59:59") || cells.equals(List.of("Veriroe", "Jah;Jah")),
                    cells.toString());
    }

    /** Every name, text and number of the body, each made a word of its own, is somewhere on the page. */
    @Test
    void nothingThatTheDocumentSaysIsLost() throws Exception {
        String cda = sample();
        int body = cda.indexOf("<structuredBody");
        String entries = cda.substring(body);
        List<String> words = new ArrayList<>();
        // The names of values and the free texts. The names of codes say where a value stands.
        Matcher match = Pattern.compile(
                        "(<value xsi:type=\"C[DE]\"[^>]*displayName=\")([^\"]+)|(<originalText>)([^<]*[^<\\s])")
                .matcher(entries);
        StringBuilder out = new StringBuilder();
        while (match.find()) {
            String word = "sõna" + words.size() + "x";
            words.add(word);
            String start = match.group(1) != null ? match.group(1) : match.group(3);
            String said = match.group(1) != null ? match.group(2) : match.group(4);
            match.appendReplacement(out, Matcher.quoteReplacement(start + said + " " + word));
        }
        match.appendTail(out);
        String text = draw(cda.substring(0, body) + out).body().text();
        assertTrue(words.size() > 150, words.size() + " words");
        assertEquals(
                List.of(), words.stream().filter(word -> !text.contains(word)).toList());
    }

    @Test
    void everyMeasurementHasAColumnInTheOrderOfTime() throws Exception {
        String cda = sample();
        String first = nerves(cda);
        String time = "200702152359";
        String later = replaced(first, time, "200702160130").replace("desorienteeritud", "teine");
        String same = later.replace("teine", "kolmas");
        String without = first.replaceAll("<effectiveTime[^>]*/>", "").replace("desorienteeritud", "ajata");
        String earlier = replaced(first, time, "200702152100").replace("desorienteeritud", "varaseim");
        Document page = draw(cda.replace(first, without + later + same + first + earlier));
        assertEquals(
                List.of("varaseim", "desorienteeritud", "teine", "kolmas", "ajata"),
                filled(row(page, "Neuroloogiline leid", "Teadvus")));
        assertEquals(
                List.of("15.02.2007 21:00", "15.02.2007 23:59", "16.02.2007 01:30", "16.02.2007 01:30"),
                filled(row(page, "Teadvus", "Neuroloogiline leid")));
    }

    @Test
    void aTimeThatCannotBeReadIsNamedAndItsColumnStandsLast() throws Exception {
        String cda = sample();
        String first = nerves(cda);
        String odd = replaced(first, "200702152359", "eile").replace("desorienteeritud", "loetamatu");
        Document page = draw(cda.replace(first, odd + first));
        assertEquals(List.of("desorienteeritud", "loetamatu"), filled(row(page, "Neuroloogiline leid", "Teadvus")));
        assertEquals(List.of("15.02.2007 23:59", UNREADABLE), filled(row(page, "Teadvus", "Neuroloogiline leid")));
    }

    @Test
    void paralysisStandsUnderItsLimb() throws Exception {
        Document page = draw(sample());
        assertEquals(List.of("parees"), filled(row(page, "Motoorne defitsiit", "parem jalg")));
        assertEquals(List.of("pleegia"), filled(row(page, "Motoorne defitsiit", "vasak käsi")));
        assertTrue(row(page, "Motoorne defitsiit", "parem käsi").isEmpty());
        assertTrue(parts(page)[0].contains("Kl. surma tunnistamine tunnistajateta"), parts(page)[0]);
    }

    @Test
    void aFailedProcedureReadsAsFailed() throws Exception {
        String cda = sample();
        int name = cda.indexOf("displayName=\"Endotrahheaalne intubatsioon\"");
        int success = cda.indexOf("displayName=\"Protseduuri õnnestumine\"", name);
        int answer = cda.lastIndexOf("value=\"true\"", success);
        assertTrue(name > 0 && answer > name);
        String failed = cda.substring(0, answer) + "value=\"false\"" + cda.substring(answer + 12);
        assertTrue(parts(draw(failed))[0].contains("Endotrahheaalne intubatsioon (Protseduuri õnnestumine: Ei)"));
        assertFalse(parts(draw(cda))[0].contains("Endotrahheaalne intubatsioon (Protseduuri õnnestumine: Ei)"));
    }

    /** The page would show each as a fact. */
    @ParameterizedTest
    @CsvSource({"negationInd=\"true\",''", "negationInd=\"1\",''", "'',cancelled", "'',nullified", "'',' cancelled'"})
    void whatIsDeniedOrCancelledIsNoFact(String attribute, String status) throws Exception {
        String cda = sample();
        int at = cda.indexOf("displayName=\"Endotrahheaalne intubatsioon\"");
        int start = cda.lastIndexOf("<procedure", at);
        int code = cda.lastIndexOf("<code", at);
        int end = cda.indexOf("/>", at) + 2;
        String changed = cda.substring(0, start) + "<procedure " + attribute + cda.substring(start + 10, code)
                + cda.substring(code, end)
                + (status.isEmpty() ? "" : "<statusCode code=\"" + status + "\"/>")
                + cda.substring(end);
        Document page = draw(changed);
        assertFalse(parts(page)[0].contains("Endotrahheaalne intubatsioon"), "on the page as a fact");
        assertTrue(parts(page)[1].contains(UNREADABLE));
        assertTrue(page.body().text().startsWith("Osa sellest dokumendist ei saanud töödelda."));
    }

    private static String visit(String cda, String code) {
        int at = cda.indexOf("code=\"AMBVISITSUMMARY\"");
        return cda.substring(0, at)
                + cda.substring(at)
                        .replaceFirst(
                                "<value xsi:type=\"CD\" code=\"B\"([^>]*)displayName=\"[^\"]*\"",
                                "<value xsi:type=\"CD\" code=\"" + code + "\"$1displayName=\"anti üle\"");
    }

    @ParameterizedTest
    @CsvSource({"C1,HANDOVERAMB,Tartu4", "C3,C3,vanaema Maie Tamm"})
    void aHandoverHasItsOwnDate(String result, String act, String whom) throws Exception {
        String cda = visit(sample(), result);
        String own = "<code code=\"" + act + "\"";
        int at = cda.indexOf(own, cda.indexOf("code=\"AMBVISITSUMMARY\""));
        int date = cda.indexOf("<effectiveTime", at);
        int end = cda.indexOf("/>", date) + 2;
        String dated = cda.substring(0, date) + "<effectiveTime value=\"20070216031700\"/>" + cda.substring(end);
        String page = parts(draw(dated))[0];
        String handover = page.substring(page.indexOf("Visiidi tulemus"));
        assertTrue(handover.startsWith("Visiidi tulemus 16.02.2007 03:17"), handover);
        assertTrue(handover.contains(whom), handover);
        assertFalse(handover.contains("02:29:15"), handover);
        page = parts(draw(cda.substring(0, date) + cda.substring(end)))[0];
        handover = page.substring(page.indexOf("Visiidi tulemus"));
        assertTrue(handover.startsWith("Visiidi tulemus " + NONE), handover);
    }

    /** The page compares names with their prefix and would show almost nothing. */
    @Test
    void aDocumentWithPrefixesReadsTheSame() throws Exception {
        String cda = sample();
        String prefixed = cda.replaceAll("<(/?)(?![?!]|ext:|xsi:)([A-Za-z])", "<$1v3:$2")
                .replace("xmlns=\"urn:hl7-org:v3\"", "xmlns:v3=\"urn:hl7-org:v3\"");
        assertEquals(draw(cda).body().text(), draw(prefixed).body().text());
    }

    @Test
    void aSectionThatThePageDoesNotKnowIsShown() throws Exception {
        String cda = sample();
        int end = cda.lastIndexOf("</structuredBody>");
        String added = "<component><section><title>Uus jaotis</title><text><paragraph>ainult tekst</paragraph></text>"
                + "<component><section><title>Sisemine jaotis</title><text>sisemine tekst</text></section></component>"
                + "</section></component>";
        String rest = parts(draw(cda.substring(0, end) + added + cda.substring(end)))[1];
        for (String text : List.of("Uus jaotis", "ainult tekst", "Sisemine jaotis", "sisemine tekst"))
            assertTrue(rest.contains(text), text);
    }

    /** The page adds up the shocks; how many there were of each energy stands in the list. */
    @Test
    void theShocksOfEachEnergyAreInTheList() throws Exception {
        String[] parts = parts(draw(sample()));
        assertTrue(parts[0].contains("Defibrilleerimine (Kordade arv: 3)"));
        assertTrue(parts[1].contains("Energia: 150 J Kordade arv: 2"), parts[1]);
        assertTrue(parts[1].contains("Energia: 100 J Kordade arv: 1"), parts[1]);
    }

    /** The items of the list, each without those below it. */
    private static List<String> items(Document page) {
        return page.select("li").stream()
                .map(item -> {
                    Element alone = item.clone();
                    alone.select("ul").remove();
                    return alone.text();
                })
                .toList();
    }

    /** The document with another value of the first observation that has this name. */
    private static String answered(String cda, String name, String value) {
        int at = -1;
        int start;
        do {
            at = cda.indexOf("displayName=\"" + name + "\"", at + 1);
            assertTrue(at > 0, "the sample does not ask " + name);
            start = cda.lastIndexOf("<observation", at);
        } while (start < cda.lastIndexOf("</observation>", at) || start < cda.lastIndexOf("<section", at));
        Matcher match =
                Pattern.compile("(?s)<value\\b[^>]*?(?:/>|(?<!/)>.*?</value>)").matcher(cda);
        assertTrue(match.find(start), name);
        assertTrue(match.start() < cda.indexOf("</observation>", start), name + " has no value");
        return cda.substring(0, match.start()) + value + cda.substring(match.end());
    }

    /** The name of a question alone would read as a yes. */
    @ParameterizedTest
    @ValueSource(
            strings = {"<value xsi:type=\"BL\" nullFlavor=\"UNK\"/>", "<value xsi:type=\"CD\" nullFlavor=\"UNK\"/>", ""
            })
    void aQuestionWithoutAnAnswerSaysSo(String value) throws Exception {
        // Without any value a question is a heading when something stands below it, as the duration of a loss of
        // consciousness.
        for (String name : value.isEmpty()
                ? List.of("Rasedus", "Põhihaigus")
                : List.of("Teadvusekaotus", "Allergia", "Rasedus", "Põhihaigus")) {
            String cda = answered(sample(), name, value);
            var said = items(draw(cda)).stream()
                    .filter(item -> item.startsWith(name))
                    .toList();
            assertTrue(said.stream().anyMatch(item -> item.contains(NONE)), name + ": " + said);
            assertFalse(said.contains(name), name + ": " + said);
        }
        // What the page says itself is not in the list as well.
        String cda = replaced(
                sample(),
                nerves(sample()),
                nerves(sample())
                        .replaceFirst(
                                "<value xsi:type=\"CD\"[^>]*displayName=\"desorienteeritud\"[^>]*/>",
                                "<value xsi:type=\"CD\" nullFlavor=\"UNK\"/>"));
        Document page = draw(cda);
        assertEquals(List.of(NONE), filled(row(page, "Neuroloogiline leid", "Teadvus")));
        assertFalse(
                items(page).stream().anyMatch(item -> item.startsWith("Teadvus:")),
                items(page).toString());
    }

    /** The document gives both the code of the first. */
    @ParameterizedTest
    @CsvSource({"true,true", "true,false", "false,true"})
    void bloodInVomitIsNotBloodInStool(String stool, String vomit) throws Exception {
        String type = "<value xsi:type=\"BL\" value=\"";
        String cda = answered(answered(sample(), "Veriroe", type + stool + "\"/>"), "Veriokse", type + vomit + "\"/>");
        Document page = draw(cda);
        assertEquals(List.of(stool.equals("true") ? "Jah" : "Ei"), filled(row(page, "Kõhu", "Veriroe")));
        assertEquals(List.of(vomit.equals("true") ? "Jah" : "Ei"), filled(row(page, "Kõhu", "Veriokse")));
        page = draw(replaced(cda, "displayName=\"Veriokse\"", "displayName=\"Veri mujal\""));
        assertEquals(List.of(stool.equals("true") ? "Jah" : "Ei"), filled(row(page, "Kõhu", "Veriroe")));
        assertTrue(
                items(page).contains("Veri mujal: " + (vomit.equals("true") ? "Jah" : "Ei")),
                items(page).toString());
    }

    /** The number of people in need is an attribute of the code that names it. */
    @Test
    void aNumberBesideTheNameOfACodeIsShown() throws Exception {
        assertTrue(parts(draw(sample()))[1].contains("oletatav abivajajate arv: 2"));
    }

    @Test
    void aValueOfATypeThatThePageDoesNotKnowIsShown() throws Exception {
        String cda = sample();
        String changed = replaced(
                cda,
                nerves(cda),
                nerves(cda)
                        .replaceFirst(
                                "<value xsi:type=\"CD\"[^>]*displayName=\"desorienteeritud\"[^>]*/>",
                                "<value xsi:type=\"ST\">tekstina vastus</value>"));
        assertTrue(draw(changed).body().text().contains("tekstina vastus"));
    }

    @ParameterizedTest
    @CsvSource({"en,[not recorded]", "ru,[не указано]"})
    void ourWordsAreInTheLanguageOfTheDocument(String language, String none) throws Exception {
        String cda = visit(sample(), "C1")
                .replaceFirst("<languageCode code=\"[^\"]*\"", "<languageCode code=\"" + language + "\"");
        int at = cda.indexOf("code=\"HANDOVERAMB\"");
        int date = cda.indexOf("<effectiveTime", at);
        String page = parts(draw(cda.substring(0, date) + cda.substring(cda.indexOf("/>", date) + 2)))[0];
        assertTrue(page.contains("Visiidi tulemus " + none), page.substring(page.indexOf("Visiidi tulemus")));
    }
}
