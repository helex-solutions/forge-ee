package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.function.Consumer;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.jsoup.parser.Parser;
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
    private static final String DATES =
            "the same text, with the date of each time: the day of the call cannot be read in this document";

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

    /** The page without the texts of the sections, which say much of what the entries do and would answer for them. */
    private static Document draw(String cda, String version) {
        Document page = whole(cda, version);
        for (Element label :
                page.select("p").stream().filter(p -> p.text().equals("Tekst:")).toList()) {
            while (label.nextElementSibling() != null
                    && !label.nextElementSibling().is("h4"))
                label.nextElementSibling().remove();
            label.remove();
        }
        return page;
    }

    private static Document whole(String cda, String version) {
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
        String strict = bare(draw(sample(), version).body().text());
        JsonNode baseline = new ObjectMapper()
                .readTree(pages().resolve("baseline/" + version + "-elustamine__8.0_CDA_Kiirabikaart.json")
                        .toFile());
        int seen = 0;
        for (JsonNode piece : baseline.get("text")) {
            if (!Set.of(SPACES, DATES).contains(String.valueOf(declared.get(piece.asString())))) continue;
            seen++;
            assertTrue(strict.contains(bare(piece.asString())), piece.asString());
        }
        assertTrue(seen >= 45, seen + " lines");
    }

    /** Without spaces, and without the date before a time: the day of the sample's call cannot be read, so strict writes each. */
    private static String bare(String text) {
        return text.replaceAll("\\d\\d\\.\\d\\d\\.\\d{4} (?=\\d\\d:)", "").replaceAll("[\\s\\p{Z}]", "");
    }

    private static List<String> squeezed(Element row) {
        return row.children().stream()
                .map(cell -> bare(cell.text()))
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
    @CsvSource({
        "negationInd=\"true\",''",
        "negationInd=\"1\",''",
        "'',cancelled",
        "'',nullified",
        "'',' cancelled'",
        "'','\u00a0nullified\u202f'",
        "'',CANCELLED",
        "'',Nullified"
    })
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
        assertEquals(
                whole(cda, "9.0").body().text(), whole(prefixed, "9.0").body().text());
    }

    @Test
    void aSectionThatThePageDoesNotKnowIsShown() throws Exception {
        String cda = sample();
        int end = cda.lastIndexOf("</structuredBody>");
        String added = "<component><section><title>Uus jaotis</title><text><paragraph>ainult tekst</paragraph></text>"
                + "<component><section><title>Sisemine jaotis</title><text>sisemine tekst</text></section></component>"
                + "</section></component>";
        Document page = whole(cda.substring(0, end) + added + cda.substring(end), "9.0");
        assertEquals("Tekst: ainult tekst", textOf(page, "Uus jaotis"));
        assertEquals("Tekst: sisemine tekst", textOf(page, "Sisemine jaotis"));
    }

    private static final String TEXT_OF_DENIED =
            "Selles jaotises on eitatud või tühistatud kanne. Tekst on esitatud nii, nagu see on dokumendis.";

    /** The text of the section with this heading, with what stands over it. */
    private static String textOf(Document page, String heading) {
        List<Element> headings =
                page.select("h4").stream().filter(h -> h.text().equals(heading)).toList();
        assertEquals(1, headings.size(), heading);
        String text = headings.getFirst().nextElementSiblings().stream()
                .takeWhile(next -> !next.is("h4"))
                .map(Element::text)
                .collect(Collectors.joining(" "));
        assertTrue(text.contains("Tekst: "), heading + ": " + text);
        return text.substring(text.indexOf("Tekst: "));
    }

    /** No comparison tells whether the text says more than the entries, so it is always there. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "9.0"})
    void theTextOfEverySectionIsShownWhole(String version) throws Exception {
        String cda = sample();
        Document page = whole(cda, version);
        List<String> shown = page.select("p").stream()
                .filter(p -> p.text().equals("Tekst:"))
                .map(p -> p.nextElementSibling().text().replaceAll("\\s+", ""))
                .toList();
        List<String> written = Jsoup.parse(cda, "", Parser.xmlParser()).select("section > text").stream()
                .map(text -> text.text().replaceAll("\\s+", ""))
                .filter(text -> !text.isEmpty())
                .toList();
        assertTrue(written.size() > 25, written.size() + " texts");
        assertEquals(written, shown);
        assertFalse(page.body().text().contains(TEXT_OF_DENIED));
    }

    @Test
    void theTextOfASectionWithADeniedEntrySaysSo() throws Exception {
        for (String how : List.of("negationInd=\"true\"", "negationInd=\"1\"", "")) {
            String cda = sample();
            String denied = section(cda, "ALL");
            String changed = how.isEmpty()
                    ? denied.replaceFirst("<statusCode[^>]*/>", "")
                            .replaceFirst("(<observation[^>]*>)", "$1<statusCode code=\"cancelled\"/>")
                    : denied.replaceFirst("<observation ", "<observation " + how + " ");
            Document page = whole(replaced(cda, denied, changed), "9.0");
            assertTrue(textOf(page, "Allergia").startsWith("Tekst: " + TEXT_OF_DENIED + " Kuupäev Materjal"), how);
            // The text of the section over it tells of the allergy as well.
            assertTrue(
                    textOf(page, "Aeg-kriitilised andmed patsiendi kohta").startsWith("Tekst: " + TEXT_OF_DENIED), how);
            assertFalse(textOf(page, "Immuniseerimine").contains(TEXT_OF_DENIED), how);
        }
    }

    /** What the document knows nothing of is not denied, but its text can tell more than it, of a procedure as well. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "9.0"})
    void theTextOfASectionWithAnUnknownEntrySaysSo(String version) throws Exception {
        String line = "Tekst: Tekst on esitatud nii, nagu see on dokumendis. ";
        int kinds = 0;
        for (String code : List.of("ALL", "IMM", "STPROC", "DRUG", "EMCALL", "INJURY", "AMBULANCEPROC", "REJECT")) {
            Document cda = Jsoup.parse(sample(), "", Parser.xmlParser());
            cda.outputSettings().prettyPrint(false);
            Element section = cda.selectFirst("section:has(> code[code=" + code + "])");
            section.select("> entry > *").attr("nullFlavor", "UNK");
            String page = whole(cda.outerHtml(), version).body().text();
            String text = section.selectFirst("> text").text();
            String start = text.substring(0, Math.min(12, text.length()));
            assertTrue(page.contains(line + start), code + " " + start + ": " + page);
            assertFalse(page.contains(TEXT_OF_DENIED), code);
            kinds++;
        }
        assertEquals(8, kinds);
    }

    @Test
    void theTextOfASectionKeepsItsLinesAndCells() throws Exception {
        String text =
                "<text>enne<list listType=\"ordered\"><caption>Loend</caption><item>üks</item><item>kaks</item></list>"
                        + "<paragraph>10<sup>9</sup>/L ja H<sub>2</sub>O<br/>uus rida<footnote>märkus</footnote></paragraph>"
                        + "<paragraph><content>5</content><content>6</content> <content revised=\"delete\">kustutatud</content>"
                        + "<renderMultiMedia referencedObject=\"p1\"/></paragraph>"
                        + "<paragraph>esimene rida\n   teine rida\n\n</paragraph>"
                        + "<table><caption>Tabel</caption><tfoot><tr><td>jalus</td></tr></tfoot><thead><tr><th colspan=\"2\">pea</th></tr></thead>"
                        + "<tbody><tr><td>1</td><td>0</td></tr></tbody></table></text>";
        String cda = sample();
        int end = cda.lastIndexOf("</structuredBody>");
        Document page = whole(
                cda.substring(0, end) + "<component><section><title>Uus jaotis</title>" + text
                        + "</section></component>" + cda.substring(end),
                "9.0");
        Element shown = page.select("h4").last().nextElementSibling().nextElementSibling();
        assertEquals("üks|kaks", String.join("|", shown.select("ol > li").eachText()));
        assertEquals("pea|1|0|jalus", String.join("|", shown.select("th, td").eachText()));
        assertEquals("2", shown.selectFirst("th").attr("colspan"));
        assertEquals("9", shown.selectFirst("sup").text());
        assertEquals("2", shown.selectFirst("sub").text());
        assertEquals("Loend|Tabel", String.join("|", shown.select("b").eachText()));
        assertEquals(
                List.of(
                        "Loend",
                        "109/L ja H2O uus rida (märkus)",
                        "5 6 " + UNREADABLE + " " + UNREADABLE,
                        "esimene rida teine rida",
                        "Tabel"),
                shown.select("p").eachText());
        assertEquals(2, shown.select("br").size(), shown.outerHtml());
        assertTrue(shown.text().startsWith("enne Loend "), shown.text());
        assertTrue(page.body().text().startsWith("Osa sellest dokumendist ei saanud töödelda."));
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
        String type = "<value xsi:type=\"BL\" value=\"",
                differ = "nimi ja kood erinevad, vt ",
                other = "teise leiu " + differ;
        String inStool = stool.equals("true") ? "Jah" : "Ei", inVomit = vomit.equals("true") ? "Jah" : "Ei";
        String cda = answered(answered(sample(), "Veriroe", type + stool + "\"/>"), "Veriokse", type + vomit + "\"/>");
        // The published document has the code of blood in stool at both. Either may be the wrong one, so both rows say
        // it.
        Document page = draw(cda);
        assertEquals(List.of(inStool + "; " + other + "Veriokse"), filled(row(page, "Kõhu", "Veriroe")));
        assertEquals(List.of(inVomit + " (" + differ + "Veriroe)"), filled(row(page, "Kõhu", "Veriokse")));
        page = draw(replaced(cda, "displayName=\"Veriokse\"", "displayName=\"Veri mujal\""));
        assertEquals(List.of(inStool + "; " + other + "Veri mujal"), filled(row(page, "Kõhu", "Veriroe")));
        assertTrue(
                items(page).contains("Veri mujal: " + inVomit + "; " + differ + "Veriroe"),
                items(page).toString());
        // The finding with the other name may stand first.
        page = changed(document -> named(document, "Veriroe")
                .parent()
                .before(named(document, "Veriokse").parent()));
        assertEquals(List.of(other + "Veriokse; Jah"), filled(row(page, "Kõhu", "Veriroe")));
        // Without a finding of its own the row of the code is there all the same.
        page = changed(document -> named(document, "Veriroe").parent().remove());
        assertEquals(List.of(other + "Veriokse"), filled(row(page, "Kõhu", "Veriroe")));
        // With the right codes nothing is said, and crossed ones say it at both.
        page = changed(document ->
                named(document, "Veriokse").selectFirst("> interpretationCode").attr("code", "13.6.7"));
        assertEquals(List.of("Jah"), filled(row(page, "Kõhu", "Veriroe")));
        assertEquals(List.of("Jah"), filled(row(page, "Kõhu", "Veriokse")));
        page = changed(document -> {
            named(document, "Veriokse").parent().remove();
            named(document, "Veriroe").selectFirst("> interpretationCode").attr("code", "13.6.7");
        });
        assertEquals(List.of("Jah (" + differ + "Veriokse)"), filled(row(page, "Kõhu", "Veriroe")));
        assertEquals(List.of(other + "Veriroe"), filled(row(page, "Kõhu", "Veriokse")));
    }

    private static Element named(Document cda, String name) {
        return one(cda, "observation:has(> interpretationCode[displayName=" + name + "])");
    }

    private static final String REFUSES = "Patsient keeldub edasisest abist";

    private static Element refusal(Document cda) {
        return one(cda, "section:has(> code[code=REJECT]) > entry > act");
    }

    /** The published page says it for the section, whatever the document says of the refusal in it. */
    @Test
    void onlyAValidRefusalIsOne() throws Exception {
        String valid = REFUSES + ", Situatsiooni kirjeldav tekst";
        assertTrue(parts(draw(sample()))[0].contains(valid));
        Map<String, Consumer<Document>> changes = Map.of(
                "denied", cda -> refusal(cda).attr("negationInd", "true"),
                "cancelled", cda -> refusal(cda).append("<statusCode code=\"cancelled\"/>"),
                "aborted", cda -> refusal(cda).append("<statusCode code=\"aborted\"/>"),
                "unknown", cda -> refusal(cda).attr("nullFlavor", "UNK"),
                "unknown alone",
                        cda -> refusal(cda)
                                .attr("nullFlavor", "UNK")
                                .select("> text, > effectiveTime")
                                .remove(),
                "no act", cda -> refusal(cda).remove(),
                "no entry", cda -> refusal(cda).parent().remove());
        for (String name : changes.keySet()) {
            Document page = changed(changes.get(name));
            // Nor does the title of the section say it in the list.
            assertFalse(
                    page.body().text().contains(REFUSES),
                    name + ": " + page.body().text());
            assertTrue(parts(page)[0].contains("Visiidi tulemus"), name);
            Element heading = page.select("h4").stream()
                    .filter(h -> h.text().equals("Edasisest abist keeldumine"))
                    .findFirst()
                    .orElseThrow();
            String said = heading.nextElementSibling().text();
            String expected = switch (name) {
                case "denied", "cancelled" -> UNREADABLE;
                case "aborted" ->
                    "Edasisest abist keeldumine: Situatsiooni kirjeldav tekst; Aeg: 16.02.2007 02:39:15; katkestatud";
                case "unknown" ->
                    "Edasisest abist keeldumine: Situatsiooni kirjeldav tekst; Aeg: 16.02.2007 02:39:15; " + NONE;
                case "unknown alone" -> "Edasisest abist keeldumine: " + NONE;
                default -> NONE;
            };
            assertEquals(expected, said, name);
        }
        // Of two the valid one stays, without the words of the other.
        Document page = changed(cda -> {
            Element second = again(refusal(cda).parent()).selectFirst("act");
            second.attr("negationInd", "true").selectFirst("> text").text("teine põhjus");
        });
        assertTrue(parts(page)[0].contains(valid), parts(page)[0]);
        assertFalse(page.body().text().contains("teine põhjus"));
    }

    /** One that is on hold or replaced is none, and one beside a valid one adds nothing to it. */
    @ParameterizedTest
    @ValueSource(strings = {"aborted", "held", "suspended", "obsolete", "OBSOLETE", "nullFlavor"})
    void aRefusalThatDoesNotStandSaysNothingOnThePage(String how) throws Exception {
        Consumer<Element> change = act -> {
            if (how.equals("nullFlavor")) act.attr("nullFlavor", "UNK");
            else act.append("<statusCode code=\"" + how + "\"/>");
        };
        Document page = changed(cda -> change.accept(refusal(cda)));
        assertFalse(page.body().text().contains(REFUSES), page.body().text());
        assertFalse(parts(page)[0].contains(QUESTION), parts(page)[0]);
        page = changed(cda -> {
            Element second = again(refusal(cda).parent()).selectFirst("act");
            second.selectFirst("> text").text("teine põhjus");
            second.selectFirst("> effectiveTime").attr("value", "20070217111100");
            change.accept(second);
        });
        String row = visitResult(page);
        assertTrue(row.contains(REFUSES + ", Situatsiooni kirjeldav tekst"), row);
        assertFalse(row.contains("teine põhjus") || row.contains("17.02.2007"), row);
        assertTrue(parts(page)[1].contains("teine põhjus"), parts(page)[1]);
    }

    private static final String QUESTION = "Edasisest abist keeldumine";

    private static String visitResult(Document page) {
        return page.selectFirst("td:has(> span:contains(Visiidi tulemus))").text();
    }

    /** Where the title alone says that the patient refuses, nobody can tell whether it is so. */
    @Test
    void aRefusalThatOnlyTheTitleTellsOfIsUnclear() throws Exception {
        for (String title : List.of(
                REFUSES, "Patsient  keeldub\n edasisest   abist", "Patsient\u00a0keeldub \u00a0edasisest\u202fabist"))
            for (String code : List.of("OTHER", "")) {
                Consumer<Document> titled = cda -> {
                    Element section = refusal(cda).parent().parent();
                    if (code.isEmpty()) section.select("> code").remove();
                    else section.selectFirst("> code").attr("code", code);
                    section.select("> title").remove();
                    section.prepend("<title>" + title + "</title>");
                    section.selectFirst("> entry > act").selectFirst("> code").attr("code", "MUU");
                };
                String name = title + code;
                Document page = changed(titled);
                assertTrue(visitResult(page).endsWith(QUESTION + ": " + UNREADABLE), name + visitResult(page));
                assertFalse(page.body().text().replaceAll("[\\s\\p{Z}]+", " ").contains(REFUSES), name);
                // A text alone tells of one too; without either there is nothing to say, nor for one that is denied.
                page = changed(titled.andThen(cda -> {
                    Element section = titledSection(cda);
                    section.select("> entry, > text").remove();
                    section.append("<text>Ei soovi abi</text>");
                }));
                assertTrue(visitResult(page).endsWith(QUESTION + ": " + UNREADABLE), name + visitResult(page));
                page = changed(titled.andThen(
                        cda -> titledSection(cda).select("> entry, > text").remove()));
                assertFalse(visitResult(page).contains(QUESTION), name + visitResult(page));
                page = changed(titled.andThen(
                        cda -> titledSection(cda).select("> entry > act").attr("negationInd", "true")));
                assertFalse(visitResult(page).contains(QUESTION), name + visitResult(page));
            }
    }

    private static Element titledSection(Document cda) {
        return cda.select("section:has(> title)").stream()
                .filter(s -> s.selectFirst("> title")
                        .text()
                        .replaceAll("[\\s\\p{Z}]+", " ")
                        .equals(REFUSES))
                .findFirst()
                .orElseThrow();
    }

    /** The published page says that the patient refuses for whatever is in the section, so a refusal may not get lost. */
    @Test
    void aRefusalWrittenInAnotherWayIsNotLost() throws Exception {
        for (String code : List.of("reject", " REJECT ", "Reject")) {
            Document page = changed(cda -> refusal(cda).selectFirst("> code").attr("code", code));
            assertTrue(visitResult(page).contains(REFUSES + ", Situatsiooni kirjeldav tekst"), code);
            assertFalse(page.body().text().contains(QUESTION), code);
        }
        Map<String, Consumer<Document>> unclear = Map.of(
                "no code", cda -> refusal(cda).select("> code").remove(),
                "an unknown code",
                        cda -> refusal(cda)
                                .selectFirst("> code")
                                .removeAttr("code")
                                .attr("nullFlavor", "NI"),
                "another code", cda -> refusal(cda).selectFirst("> code").attr("code", "REFUSED"),
                "an observation", cda -> refusal(cda).tagName("observation"),
                "in an organizer", cda -> refusal(cda).wrap("<organizer><component></component></organizer>"));
        for (String name : unclear.keySet()) {
            Document page = changed(unclear.get(name));
            String row = visitResult(page);
            assertTrue(row.endsWith(QUESTION + ": " + UNREADABLE), name + ": " + row);
            assertFalse(page.body().text().contains(REFUSES), name);
            assertTrue(parts(page)[1].contains("Situatsiooni kirjeldav tekst"), name);
            // Denied or stopped it may not be one.
            for (String attribute : List.of("negationInd=true", "nullFlavor=UNK", "status=cancelled", "status=held")) {
                String[] pair = attribute.split("=");
                page = changed(cda -> {
                    Element act = refusal(cda);
                    if (pair[0].equals("status")) act.append("<statusCode code=\"" + pair[1] + "\"/>");
                    else act.attr(pair[0], pair[1]);
                    unclear.get(name).accept(cda);
                });
                assertFalse(visitResult(page).contains(QUESTION), name + " " + attribute + visitResult(page));
            }
        }
        // Beside a valid one nothing is in doubt.
        Document page = changed(
                cda -> again(refusal(cda).parent()).selectFirst("act > code").attr("code", "REFUSED"));
        assertTrue(visitResult(page).contains(REFUSES), visitResult(page));
        assertFalse(visitResult(page).contains(UNREADABLE), visitResult(page));
    }

    private static Element refusalSection(Document cda) {
        return refusal(cda).parent().parent();
    }

    /** The published page knows the section by its exact code. */
    @Test
    void theSectionOfARefusalIsKnownInOtherLettersToo() throws Exception {
        for (String code : List.of("reject", " REJECT ", "Reject")) {
            Document page =
                    changed(cda -> refusalSection(cda).selectFirst("> code").attr("code", code));
            assertTrue(visitResult(page).contains(REFUSES + ", Situatsiooni kirjeldav tekst"), code);
            assertFalse(page.body().text().contains(QUESTION), code);
            page = changed(cda -> {
                refusal(cda).attr("negationInd", "true");
                refusalSection(cda).selectFirst("> code").attr("code", code);
            });
            assertFalse(page.body().text().contains(REFUSES), code + page.body().text());
        }
    }

    /** In a section of another code, or none, a refusal is one all the same, and nothing on the page would say so. */
    @Test
    void aRefusalInAnotherSectionHasTheWords() throws Exception {
        Map<String, Consumer<Element>> sections = Map.of(
                "none", section -> section.select("> code").remove(),
                "empty", section -> section.selectFirst("> code").attr("code", ""),
                "another", section -> section.selectFirst("> code").attr("code", "KEELDUMINE"));
        for (String name : sections.keySet()) {
            Document page = changed(cda -> sections.get(name).accept(refusalSection(cda)));
            assertTrue(visitResult(page).endsWith(QUESTION + ": " + UNREADABLE), name + ": " + visitResult(page));
            assertTrue(parts(page)[1].contains("Situatsiooni kirjeldav tekst"), name);
            assertFalse(page.body().text().contains(REFUSES), name);
            for (String how : List.of("negationInd=true", "nullFlavor=UNK")) {
                page = changed(cda -> {
                    Element section = refusalSection(cda);
                    refusal(cda).attr(how.split("=")[0], how.split("=")[1]);
                    sections.get(name).accept(section);
                });
                assertFalse(visitResult(page).contains(QUESTION), name + how);
                assertFalse(page.body().text().contains(REFUSES), name + how);
            }
        }
        // The title of the section says that the patient refuses, also over another entry or an act without the code.
        for (String how : List.of("negationInd=true", "nullFlavor=UNK"))
            for (String name : sections.keySet())
                for (boolean other : List.of(true, false)) {
                    Document page = changed(cda -> {
                        Element section = refusalSection(cda);
                        refusal(cda).attr(how.split("=")[0], how.split("=")[1]);
                        if (other)
                            section.append(
                                    "<entry><observation><code code=\"X\" displayName=\"Muu asi\"/></observation></entry>");
                        else refusal(cda).select("> code").remove();
                        sections.get(name).accept(section);
                    });
                    assertFalse(page.body().text().contains(REFUSES), name + how + other);
                    assertTrue(page.select("h4").eachText().contains(QUESTION), name + how + other);
                }
        // A section with other entries and a title of its own keeps it.
        Document page = changed(cda -> one(cda, "section:has(> code[code=AMBVISITSUMMARY])")
                .appendChild(refusal(cda).parent()));
        assertTrue(visitResult(page).contains(QUESTION + ": " + UNREADABLE), visitResult(page));
        assertEquals(
                draw(sample()).select("h4").eachText().stream()
                                .filter(h -> h.equals(QUESTION))
                                .count()
                        + 1,
                page.select("h4").eachText().stream()
                        .filter(h -> h.equals(QUESTION))
                        .count(),
                page.select("h4").eachText().toString());
    }

    /** A text alone may tell of a refusal, which nobody but its reader can say. */
    @Test
    void aRefusalInTheTextAloneHasTheWords() throws Exception {
        String told = "Patsient keeldus kell 02.39";
        Document page = changedWhole(cda -> {
            Element section = refusalSection(cda);
            section.select("> text, > entry").remove();
            section.append("<text>" + told + "</text>");
        });
        assertTrue(visitResult(page).endsWith(QUESTION + ": " + UNREADABLE), visitResult(page));
        assertTrue(parts(page)[1].contains(told), parts(page)[1]);
        page = changedWhole(cda -> refusalSection(cda).select("> text, > entry").remove());
        assertFalse(visitResult(page).contains(QUESTION), visitResult(page));
        // Beside a valid refusal nothing is in doubt.
        page = changedWhole(cda -> refusalSection(cda)
                .parent()
                .after("<component><section><code code=\"REJECT\"/><text>" + told + "</text></section></component>"));
        assertTrue(visitResult(page).contains(REFUSES), visitResult(page));
        assertFalse(visitResult(page).contains(UNREADABLE), visitResult(page));
        assertTrue(parts(page)[1].contains(told), parts(page)[1]);
    }

    @Test
    void anUnknownObservationInARefusalHasItsSign() throws Exception {
        for (String kind : List.of("observation", "encounter")) {
            Document page =
                    changed(cda -> refusal(cda).attr("nullFlavor", "UNK").tagName(kind));
            assertTrue(
                    items(page).stream()
                            .anyMatch(item ->
                                    item.contains("Situatsiooni kirjeldav tekst") && item.endsWith("; " + NONE)),
                    kind + items(page));
            page = changed(cda -> refusal(cda)
                    .attr("nullFlavor", "UNK")
                    .tagName(kind)
                    .select("> text, > effectiveTime")
                    .remove());
            assertTrue(items(page).contains(QUESTION + ": " + NONE), kind + items(page));
            page = changed(cda -> {
                Element section = refusalSection(cda);
                refusal(cda).attr("nullFlavor", "UNK").tagName(kind);
                section.selectFirst("> code").attr("code", "KEELDUMINE");
            });
            assertTrue(
                    items(page).stream()
                            .anyMatch(item ->
                                    item.contains("Situatsiooni kirjeldav tekst") && item.endsWith("; " + NONE)),
                    kind + items(page));
        }
    }

    /** "130/" looks cut off. */
    @Test
    void aPressureIsNotCutOff() throws Exception {
        String state = "section:has(> code[code=CPR]) > entry > observation:has(> interpretationCode[code=12.24])";
        String measurement = "observation:has(> interpretationCode[code=13.3])";
        Map<String, Consumer<Element>> denied = Map.of(
                "itself", o -> o.attr("negationInd", "true"),
                "without a value",
                        o -> o.attr("negationInd", "true").select("> value").remove(),
                "its relation", o -> o.parent().attr("negationInd", "true"));
        for (String name : denied.keySet()) {
            Document page = changed(cda -> denied.get(name).accept(finding(one(cda, state), "12.24.8.2")));
            assertTrue(parts(page)[0].contains("Vererõhk 130/" + UNREADABLE), name + parts(page)[0]);
            page = changed(cda -> denied.get(name).accept(finding(one(cda, measurement), "12.24.8.2")));
            String cell = filled(row(page, "Hemodünaamika", "Vererõhk")).get(0);
            assertTrue(cell.startsWith("130/" + UNREADABLE), name + cell);
        }
        Map<String, Consumer<Element>> missing = Map.of(
                "no statement", o -> o.parent().remove(),
                "no value", o -> o.select("> value").remove());
        for (String name : missing.keySet()) {
            Document page = changed(cda -> missing.get(name).accept(finding(one(cda, state), "12.24.8.2")));
            assertTrue(parts(page)[0].contains("Vererõhk 130/" + NONE), name + parts(page)[0]);
            if (name.equals("no value")) {
                page = changed(cda -> missing.get(name).accept(finding(one(cda, state), "12.24.8.1")));
                assertTrue(parts(page)[0].contains("Vererõhk " + NONE + "/80"), parts(page)[0]);
            }
            // A measurement has no stroke without a second number.
            page = changed(cda -> missing.get(name).accept(finding(one(cda, measurement), "12.24.8.2")));
            assertEquals(List.of("130 keskm 80"), filled(row(page, "Hemodünaamika", "Vererõhk")), name);
            // Nor has it the sign for a systolic one: its column is the page's.
            page = changed(cda -> missing.get(name).accept(finding(one(cda, measurement), "12.24.8.1")));
            assertFalse(row(page, "Hemodünaamika", "Vererõhk").toString().contains(NONE), name);
        }
    }

    /** An entry that is denied as a whole is off the page, so the list may not have it as a fact. */
    @Test
    void aDeniedEntryIsNoFact() throws Exception {
        Document page = changed(cda -> refusal(cda).parent().attr("negationInd", "true"));
        assertFalse(
                page.body().text().contains("Situatsiooni kirjeldav tekst"),
                page.body().text());
        assertTrue(items(page).contains(UNREADABLE), items(page).toString());
    }

    @Test
    void aShockThatIsUnknownGivesWayToAnother() throws Exception {
        for (String time : List.of("200702152350", "200702160030")) {
            Document page = changed(cda -> {
                call(cda, "20070215235959");
                Element first = again(procedure(cda, "CPR", "12.14").parent()).selectFirst("procedure");
                first.attr("nullFlavor", "UNK").selectFirst("> effectiveTime").attr("value", time);
            });
            // It may have been the first.
            String which = time.compareTo("20070215235959") < 0 ? "üks" : "esimene";
            assertTrue(
                    parts(page)[0].contains("Defibrilleerimine 23:59 (" + which + " 2-st, ülejäänud lehe lõpus) "),
                    parts(page)[0]);
            assertTrue(item(page, "Defibrilleerimine").contains(NONE), item(page, "Defibrilleerimine"));
        }
    }

    @Test
    void emptyBracketsOfTheDocumentStay() throws Exception {
        String own = "3 () ja ( ) edasi";
        Document page = changed(cda -> refusal(cda).selectFirst("> text").text(own));
        assertTrue(visitResult(page).contains(REFUSES + ", " + own), visitResult(page));
        page = changed(cda ->
                refusal(cda).attr("nullFlavor", "UNK").selectFirst("> text").text(own));
        assertTrue(
                items(page).toString().contains(QUESTION + ": " + own),
                items(page).toString());
        page = changedWhole(cda -> refusalSection(cda).selectFirst("> text").text(own));
        assertTrue(parts(page)[1].contains("Tekst: " + own), parts(page)[1]);
    }

    /** What the document does not know has its sign, also when the page has all its values. */
    @Test
    void anUnknownActHasItsSign() throws Exception {
        // Those that the page shows whole, so that the list has them for their sign alone.
        List<String> before = items(draw(sample()));
        var names = new ArrayList<String>();
        changed(cda -> cda.select("structuredBody act:not([nullFlavor], [negationInd]) > code[displayName]")
                .forEach(code -> names.add(code.attr("displayName"))));
        names.removeIf(name -> before.stream().anyMatch(item -> item.contains(name)));
        assertFalse(names.isEmpty());
        for (String name : names) {
            Document shown = changed(
                    cda -> one(cda, "act:has(> code[displayName=" + name + "])").attr("nullFlavor", "UNK"));
            assertTrue(
                    items(shown).stream().anyMatch(item -> item.startsWith(name + ": ") && item.endsWith(NONE)),
                    name + items(shown));
        }
        Document page;
        page = changed(cda -> {
            Element summary = one(cda, "section:has(> code[code=AMBVISITSUMMARY]) > entry > observation");
            summary.selectFirst("> value").attr("code", "C1").attr("displayName", "anti üle");
            one(cda, "act:has(> code[code=HANDOVERAMB])").attr("nullFlavor", "UNK");
        });
        assertTrue(visitResult(page).matches(".*\\d\\d:\\d\\d \\Q" + NONE + "\\E anti üle:.*"), visitResult(page));
    }

    /** The published page writes a number with its unit alone, so that another amount leaves an empty place. */
    @ParameterizedTest
    @CsvSource({
        "'<value xsi:type=\"IVL_PQ\"><low value=\"10\" unit=\"l/min\"/><high value=\"15\" unit=\"l/min\"/></value>',10 l/min - 15 l/min",
        "'<value xsi:type=\"IVL_PQ\"><low value=\"10\" unit=\"l/min\"/></value>',>=10 l/min",
        "'<value xsi:type=\"PQ\" nullFlavor=\"UNK\" unit=\"l/min\"/>',[ei ole märgitud]",
        "'<value xsi:type=\"ST\">10-15 l/min</value>',10-15 l/min",
        "'<value xsi:type=\"PQ\" value=\"12\" unit=\"l/min\"/>',12 l/min"
    })
    void everyAmountOfOxygenIsShown(String value, String said) throws Exception {
        String page = parts(changed(cda -> {
            Element amount = value(procedure(cda, "AMBULANCEPROC", "16.17"), "12.18.2.1");
            amount.before(value);
            amount.remove();
        }))[0];
        assertTrue(
                page.contains("Hapnikravi (Manustamise kogus: " + said + ")")
                        || page.contains("Hapnikravi (Manustamise kogus: " + said + " )"),
                page);
    }

    /** Of which the document says that it knows nothing; the published page shows it as done. */
    @Test
    void whatIsWhollyUnknownIsNotShownAsDone() throws Exception {
        String shown = parts(changed(cda -> {
            Element tube = procedure(cda, "AMBULANCEPROC", "16.18");
            tube.attr("nullFlavor", "NI");
        }))[0];
        assertTrue(shown.contains("Endotrahheaalne intubatsioon " + NONE), shown);
        shown = parts(changed(
                cda -> one(cda, "substanceAdministration:contains(Citromon)").attr("nullFlavor", "UNK")))[0];
        assertTrue(shown.contains("Citromon " + NONE), shown);
        // An act has no name on the page, so the list has it.
        Document page =
                changed(cda -> one(cda, "act:has(> code[code=HANDOVERHOSP])").attr("nullFlavor", "UNK"));
        assertTrue(
                items(page).stream().anyMatch(item -> item.endsWith(NONE)),
                items(page).toString());
        // A shock says it beside its time.
        shown = parts(changed(cda -> procedure(cda, "CPR", "12.14").attr("nullFlavor", "UNK")))[0];
        assertTrue(shown.matches("(?s).*Defibrilleerimine [0-9.: ]*\\(\\Q" + NONE + "\\E\\).*"), shown);
    }

    /** One without a time may have been earlier than the one on the page. */
    @Test
    void theEarliestIsCalledSoOnlyWhenAllHaveATime() throws Exception {
        String shown = parts(changed(cda -> again(procedure(cda, "CPR", "12.14").parent())
                .selectFirst("procedure > effectiveTime")
                .remove()))[0];
        assertTrue(shown.contains("(varaseim teadaoleva ajaga 2-st, ülejäänud lehe lõpus)"), shown);
        // The one on the page, whose time nobody can read, is not the earliest with a known time.
        shown = parts(changed(cda -> {
            Element known = again(procedure(cda, "CPR", "12.14").parent()).selectFirst("procedure");
            known.attr("nullFlavor", "UNK");
            procedure(cda, "CPR", "12.14").selectFirst("> effectiveTime").attr("value", "eile");
        }))[0];
        assertTrue(shown.contains("(üks 2-st, ülejäänud lehe lõpus)"), shown);
    }

    @Test
    void anUnknownDoseIsInTheList() throws Exception {
        String list = parts(changed(cda -> {
            Element dose = one(cda, "section:has(> code[code=REJECT])").parent();
            dose.after(
                    "<component><section><title>Uus</title><entry><substanceAdministration><doseQuantity nullFlavor=\"UNK\"/>"
                            + "<consumable><manufacturedProduct><manufacturedMaterial><code displayName=\"Uus ravim\"/>"
                            + "</manufacturedMaterial></manufacturedProduct></consumable></substanceAdministration></entry></section></component>");
        }))[1];
        assertTrue(list.contains("Annus: " + NONE), list);
    }

    /** The first measurement has no paralysis in any limb, the second has. */
    @Test
    void noneStandsInTheColumnOfItsMeasurement() throws Exception {
        String limbs = "observation:has(> interpretationCode[code=13.1.9])";
        Document page = changed(cda -> {
            Element first = one(cda, "entry:has(> observation > interpretationCode[code=13.1])");
            Element second = again(first);
            second.selectFirst("> observation > effectiveTime").attr("value", "200702160030");
            String[] names = {"parem käsi", "vasak käsi", "parem jalg", "vasak jalg"};
            first.select(limbs).stream()
                    .skip(1)
                    .toList()
                    .forEach(limb -> limb.parent().remove());
            for (int i = 0; i < 4; i++) {
                Element limb = i == 0
                        ? first.selectFirst(limbs)
                        : again(first.selectFirst(limbs).parent()).selectFirst(limbs);
                limb.selectFirst("> targetSiteCode").attr("displayName", names[i]);
                limb.selectFirst("> value")
                        .clearAttributes()
                        .attr("xsi:type", "CD")
                        .attr("code", "A")
                        .attr("displayName", "puudub");
            }
        });
        List<List<String>> rows = page.select("tr").stream()
                .filter(row -> row.children().size() == 3 && row.text().contains("Puudub"))
                .map(row -> row.children().stream().map(Element::text).toList())
                .toList();
        assertEquals(List.of(List.of("Motoorne defitsiit", "Puudub", "")), rows);
    }

    /** The site of a value is the name of its row for a limb and nowhere else. */
    @Test
    void theListHasTheSiteThatNoRowNames() throws Exception {
        String list = parts(draw(sample()))[1];
        assertFalse(list.contains("Koht: parem jalg") || list.contains("Koht: vasak käsi"), list);
        list = parts(changed(cda -> one(cda, "observation:has(> value[displayName=desorienteeritud])")
                .append("<targetSiteCode code=\"1\" displayName=\"kogu keha\"/>")))[1];
        assertTrue(list.contains("Koht: kogu keha"), list);
    }

    /** The type of a value may have the prefix of the document; only it tells that 1 is a yes. */
    @Test
    void aTypeWithAPrefixIsTheSameType() throws Exception {
        for (String type : List.of("BL", "v3:BL"))
            assertTrue(
                    row(
                                    draw(answered(
                                            sample(),
                                            "Veriroe",
                                            "<value xmlns:v3=\"urn:hl7-org:v3\" xsi:type=\"" + type
                                                    + "\" value=\"1\"/>")),
                                    "Kõhu",
                                    "Veriroe")
                            .getFirst()
                            .startsWith("Jah;"),
                    type);
    }

    /** The page has the brackets in any case, and nothing between a time and what follows it. */
    @Test
    void nothingStandsInEmptyBracketsAndTheWordsStandApart() throws Exception {
        String shown = parts(changed(cda -> {
            finding(procedure(cda, "AMBULANCEPROC", "16.41"), "16.41.2").attr("negationInd", "true");
            value(one(cda, "section:has(> code[code=CPR])"), "12.21")
                    .clearAttributes()
                    .attr("xsi:type", "CD")
                    .attr("nullFlavor", "UNK");
        }))[0];
        assertTrue(shown.contains("Põletuspinna käsitlus"), shown);
        assertFalse(shown.contains("()") || shown.contains("( )"), shown);
        assertTrue(shown.matches("(?s).*Elustamise tulemus [0-9.: ]+ \\Q" + NONE + "\\E.*"), shown);
    }

    /** What an observation asks is no claim, so its name stays, with the limb; that of a medicine would be one. */
    @Test
    void aDeniedFindingKeepsItsName() throws Exception {
        for (String how : List.of("negationInd", "cancelled")) {
            Document page = changed(cda -> {
                List<Element> denied = new ArrayList<>(List.of(
                        one(cda, "section:has(> code[code=ALL]) > entry:nth-of-type(1) > observation"),
                        one(cda, "observation:has(> code[code=AGE])"),
                        cda.select("observation:has(> interpretationCode[code=13.1.9]):has(> targetSiteCode)")
                                .getFirst(),
                        cda.selectFirst("section:has(> code[code=AMBULANCEDRUG]) substanceAdministration")));
                for (Element entry : denied) {
                    if (how.equals("negationInd")) entry.attr("negationInd", "true");
                    else {
                        entry.select("> statusCode").remove();
                        entry.prependElement("statusCode").attr("code", how);
                    }
                }
            });
            List<String> said = items(page);
            for (String line : List.of(
                    "Allergia: " + UNREADABLE,
                    "Vanus: " + UNREADABLE,
                    "Motoorne defitsiit, parem käsi: " + UNREADABLE,
                    UNREADABLE)) assertTrue(said.contains(line), line + " in " + said);
            for (String kind : List.of("Diagnoos: ", "hinnang: ", "Hinnang: "))
                assertFalse(said.contains(kind + UNREADABLE), said.toString());
        }
    }

    /**
     * Of a finding of which the document says that it knows nothing no value stays, on the page or after it, whatever it asks:
     * an allergy, a pregnancy, the date of death. Each has the words once more than before.
     */
    @Test
    void nothingStaysOfAFindingThatIsUnknown() throws Exception {
        String findings = "structuredBody section:not(:has(> code[code=REJECT])) > entry observation,"
                + " structuredBody section:not(:has(> code[code=REJECT])) > entry organizer";
        int count =
                Jsoup.parse(sample(), "", Parser.xmlParser()).select(findings).size();
        assertTrue(count > 60, "only " + count);
        List<String> left = new ArrayList<>();
        int seen = 0;
        for (int i = 0; i < count; i++) {
            int at = i;
            Consumer<Document> named = cda -> {
                cda.select("section > text").remove();
                Element finding = cda.select(findings).get(at);
                int n = 0;
                for (Element value : finding.select("value")) {
                    if (value.hasAttr("displayName")) value.attr("displayName", "Zq" + n++ + "z");
                    for (Element text : value.select("originalText")) text.text("Zq" + n++ + "z");
                    if (value.attr("xsi:type").matches("PQ|INT|REAL")) value.attr("value", "73" + (10 + n++));
                    else if (value.childrenSize() == 0 && value.hasText()) value.text("Zq" + n++ + "z");
                }
            };
            String before = changed(named).body().text();
            String after = changed(
                            named.andThen(cda -> cda.select(findings).get(at).attr("nullFlavor", "UNK")))
                    .body()
                    .text();
            var token = java.util.regex.Pattern.compile("Zq\\d+z|\\b73[1-9]\\d\\b");
            if (token.matcher(before).find()) seen++;
            var stays = token.matcher(after);
            if (stays.find()) left.add(at + " " + stays.group());
            else if (token.matcher(before).find() && !after.contains(UNREADABLE)) left.add(at + " without the words");
        }
        assertEquals(List.of(), left);
        assertTrue(seen > 50, "only " + seen);
    }

    /** The text of the section can still tell what an unknown finding says; nothing there was denied. */
    @Test
    void theTextOverAnUnknownFindingIsSaidToBeAsWritten() throws Exception {
        for (String how : List.of("nullFlavor=UNK", "negationInd=true")) {
            Document page = changedWhole(cda -> {
                Element section = one(cda, "section:has(> code[code=ALL])");
                section.select("> text").remove();
                section.selectFirst("> code").after("<text>ALLERGIATEKST</text>");
                section.selectFirst("> entry > observation").attr(how.split("=")[0], how.split("=")[1]);
            });
            String text = page.body().text();
            int at = text.indexOf("ALLERGIATEKST");
            assertTrue(at > 0, how);
            String above = text.substring(Math.max(0, at - 110), at);
            assertTrue(above.endsWith("Tekst on esitatud nii, nagu see on dokumendis. "), above);
            assertEquals(how.startsWith("negation"), above.contains("on eitatud või tühistatud kanne"), above);
        }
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
    @CsvSource({"ENG,[not recorded]", "rus,[не указано]"})
    void ourWordsAreInTheLanguageOfTheDocument(String language, String none) throws Exception {
        String cda = visit(sample(), "C1")
                .replaceFirst("<languageCode code=\"[^\"]*\"", "<languageCode code=\"" + language + "\"");
        int at = cda.indexOf("code=\"HANDOVERAMB\"");
        int date = cda.indexOf("<effectiveTime", at);
        String page = parts(draw(cda.substring(0, date) + cda.substring(cda.indexOf("/>", date) + 2)))[0];
        assertTrue(page.contains("Visiidi tulemus " + none), page.substring(page.indexOf("Visiidi tulemus")));
    }

    /** The way of transport has its name and its value on the card, and the word after the name (rule 34). */
    @Test
    void aStoppedTransportSaysSo() throws Exception {
        String transport = "section:has(> code[code=TRANSP]) observation:has(> interpretationCode[code=19.1])";
        for (String version : List.of("6.1", "7.0", "8.0", "9.0")) {
            String name = one(Jsoup.parse(sample(), "", Parser.xmlParser()), transport + " > interpretationCode")
                    .attr("displayName");
            String done = parts(draw(sample(), version))[0];
            assertTrue(done.contains(name + ":"), version + done);
            for (String status : List.of("aborted", " Aborted\u200b", "completed")) {
                String page = parts(draw(
                        altered(cda -> {
                            Element one = one(cda, transport);
                            one.select("> statusCode").remove();
                            one.prependElement("statusCode").attr("code", status);
                        }),
                        version))[0];
                // One of several with this name, and nothing else changes.
                assertEquals(status.equals("completed") ? 1 : 2, page.split(" \\(katkestatud\\)", -1).length, page);
                assertEquals(status.equals("completed"), !page.contains(name + " (katkestatud):"), version + page);
                assertEquals(done, page.replace(" (katkestatud)", ""), version);
            }
        }
    }

    /** What is planned, by a mood with a character that does not show, is planned; what is done is not. */
    @Test
    void aMoodCountsWithoutWhatDoesNotShow() throws Exception {
        for (String mood : List.of("EVN\u200b", "\u00a0EVN", "INT\u200b"))
            assertEquals(
                    mood.contains("INT"),
                    parts(changed(cda -> procedure(cda, "CPR", "12.14").attr("moodCode", mood)))[0].contains(
                            "planeeritud"),
                    mood);
    }

    /** The sample after a change of its elements. */
    private static Document changed(Consumer<Document> change) throws Exception {
        return draw(altered(change));
    }

    /** With the texts of the sections. */
    private static Document changedWhole(Consumer<Document> change) throws Exception {
        return whole(altered(change), "9.0");
    }

    private static String altered(Consumer<Document> change) throws Exception {
        Document cda = Jsoup.parse(sample(), "", Parser.xmlParser());
        cda.outputSettings().prettyPrint(false);
        change.accept(cda);
        return cda.outerHtml();
    }

    private static Element one(Document cda, String query) {
        Element found = cda.selectFirst(query);
        assertNotNull(found, "the sample has no " + query);
        return found;
    }

    private static Element procedure(Document cda, String section, String code) {
        return one(cda, "section:has(> code[code=" + section + "]) > entry > procedure:has(> code[code=" + code + "])");
    }

    private static Element finding(Element within, String code) {
        Element found = within.selectFirst("observation:has(> interpretationCode[code=" + code + "])");
        assertNotNull(found, "no " + code);
        return found;
    }

    private static Element value(Element within, String code) {
        return finding(within, code).selectFirst("> value");
    }

    private static void call(Document cda, String time) {
        one(cda, "encompassingEncounter > effectiveTime").attr("value", time);
    }

    /** The element once more after itself, to be changed. */
    private static Element again(Element element) {
        Element copy = element.clone();
        element.after(copy);
        return copy;
    }

    private static String item(Document page, String start) {
        return page.select("li").stream()
                .map(Element::text)
                .filter(text -> text.startsWith(start))
                .collect(Collectors.joining(" | "));
    }

    @ParameterizedTest
    @ValueSource(strings = {"0", "false"})
    void whatIsNotDeniedStays(String negation) throws Exception {
        Document page = changed(cda -> procedure(cda, "AMBULANCEPROC", "16.8").attr("negationInd", negation));
        assertTrue(parts(page)[0].contains("Kardioversioon"));
        assertFalse(parts(page)[1].contains(UNREADABLE));
    }

    @Test
    void nothingWithinADeniedStatementIsListed() throws Exception {
        Document page = changed(cda -> {
            Element shock = procedure(cda, "AMBULANCEPROC", "12.14");
            shock.attr("negationInd", "true");
            value(shock, "12.14.1").attr("displayName", "ainulaadne");
        });
        assertFalse(page.body().text().contains("ainulaadne"));
        // The link to a part can deny it as well.
        page = changed(cda -> {
            Element phase =
                    value(procedure(cda, "AMBULANCEPROC", "12.14"), "12.14.1").attr("displayName", "ainulaadne");
            phase.closest("entryRelationship").attr("negationInd", "true");
        });
        assertFalse(page.body().text().contains("ainulaadne"));
    }

    /** By the code of the question or by its name, and by any answer that is not yes. */
    @ParameterizedTest
    @CsvSource({
        "BL,false,,Protseduuri õnnestumine,16.1.4,Ei",
        "BL,0,,Protseduuri õnnestumine,muu,Ei",
        "BL,false,,,16.1.4,Ei",
        "CD,,ebaõnnestus,tulemus,16.1.4,ebaõnnestus",
        "BL,,,Protseduuri õnnestumine,16.1.4,[ei ole märgitud]",
        "BL,true,,,16.1.4,",
        "BL,1,,Protseduuri õnnestumine,muu,",
        "CD,,Jah,tulemus,16.1.4,"
    })
    void aProcedureThatDidNotSucceedSaysSo(
            String type, String answer, String name, String question, String code, String said) throws Exception {
        for (boolean text : new boolean[] {false, true}) {
            Document page = changed(cda -> {
                Element procedure = procedure(cda, "AMBULANCEPROC", "16.1");
                if (text)
                    one(cda, "section:has(> code[code=CPR]) organizer:has(> code[code=12.18]) procedure > code")
                            .empty()
                            .appendElement("originalText")
                            .text("nimi tekstina");
                Element about = text
                        ? one(cda, "section:has(> code[code=CPR]) organizer:has(> code[code=12.18]) procedure")
                        : procedure;
                if (text)
                    about.appendElement("entryRelationship")
                            .appendChild(finding(procedure, "16.1.4").clone());
                Element observation = finding(about, "16.1.4");
                observation
                        .selectFirst("> interpretationCode")
                        .attr("code", code)
                        .attr("displayName", question == null ? "" : question);
                Element value = observation.selectFirst("> value");
                value.clearAttributes().attr("xsi:type", type);
                if (answer != null) value.attr("value", answer);
                if (name != null) value.attr("code", "X").attr("displayName", name);
            });
            String shown = parts(page)[0];
            String subject = text ? "nimi tekstina" : "Veeni kanüleerimine";
            if (said == null) assertFalse(shown.contains(subject + " (Protseduuri"), shown);
            else assertTrue(shown.contains(subject + " (Protseduuri õnnestumine: " + said + ")"), shown);
        }
    }

    @Test
    void aDeniedAnswerIsNoFailure() throws Exception {
        Document page = changed(cda -> {
            Element answer = finding(procedure(cda, "AMBULANCEPROC", "16.1"), "16.1.4");
            answer.attr("negationInd", "true").selectFirst("> value").attr("value", "false");
        });
        assertFalse(parts(page)[0].contains("Protseduuri õnnestumine"));
    }

    /** The page writes the name of the medicine, and fixed headings for the shock and the pacing. */
    @Test
    void whatWasBrokenOffSaysSoWhereThePageHasIt() throws Exception {
        Document page = changed(cda -> {
            call(cda, "20070215235959");
            for (String code : List.of("AMBULANCEDRUG", "CPR"))
                for (Element medicine : cda.select("section:has(> code[code=" + code + "]) substanceAdministration")) {
                    medicine.select("> statusCode").remove();
                    medicine.prependElement("statusCode").attr("code", "Aborted");
                }
            for (String code : List.of("12.14", "12.16"))
                procedure(cda, "CPR", code).prependElement("statusCode").attr("code", "aborted");
        });
        String shown = parts(page)[0];
        assertTrue(
                shown.contains("Citromon (katkestatud) , 20 ml") || shown.contains("Citromon (katkestatud), 20 ml"),
                shown);
        assertTrue(shown.contains("Naloksoon (0.4 mg/1 ml 1 ml) (katkestatud), 0.4 mg"), shown);
        assertTrue(shown.contains("Defibrilleerimine 23:59 (katkestatud)"), shown);
        assertTrue(shown.contains("Elektrokardiostimulatsioon 23:59 (katkestatud) - 16.02.2007 00:12"), shown);
        assertFalse(shown.contains("16.02.2007 00:12 (katkestatud)"), "said once, beside the beginning: " + shown);
        assertTrue(item(page, "Manustatud ravim: Citromon").contains("katkestatud"), item(page, "Manustatud ravim"));
    }

    /** Work that was only planned and then stopped was never begun, so it is cancelled; one that was begun says that it was stopped. */
    @ParameterizedTest
    @CsvSource({"INT,aborted,true", "RQO, Held ,true", "EVN,aborted,false", "INT,active,false"})
    void plannedWorkThatWasStoppedIsCancelled(String mood, String status, boolean cancelled) throws Exception {
        Document page = changed(cda -> procedure(cda, "AMBULANCEPROC", "12.14")
                .attr("moodCode", mood)
                .prependElement("statusCode")
                .attr("code", status));
        String usual = parts(draw(sample()))[0], shown = parts(page)[0];
        assertEquals(cancelled, count(shown, "Defibrilleerimine") < count(usual, "Defibrilleerimine"), shown);
        assertEquals(
                cancelled,
                count(page.body().text(), UNREADABLE)
                        > count(draw(sample()).body().text(), UNREADABLE),
                page.body().text());
        assertEquals(status.equals("aborted") && !cancelled, shown.contains("katkestatud"), shown);
    }

    private static int count(String text, String word) {
        return text.split(java.util.regex.Pattern.quote(word), -1).length - 1;
    }

    /** The page writes the text of a medicine, and its name when there is none. */
    @Test
    void aMedicineWithANameAloneSaysSoToo() throws Exception {
        String shown = parts(changed(cda -> {
            Element medicine = cda.selectFirst("section:has(> code[code=AMBULANCEDRUG]) substanceAdministration");
            medicine.select("> statusCode").remove();
            medicine.prependElement("statusCode").attr("code", "aborted");
            Element code = medicine.selectFirst("manufacturedMaterial > code");
            code.select("> originalText").remove();
            code.attr("displayName", "Nimega ravim");
        }))[0];
        assertTrue(shown.contains("Nimega ravim (katkestatud)"), shown);
    }

    /** Of these two the published page gives a count only when it is more than one. */
    @ParameterizedTest
    @CsvSource({"16.15,1,false", "16.16,1,false", "16.15,2,true", "16.8,1,true"})
    void onceIsSaidWhereThePageSaysIt(String code, String count, boolean said) throws Exception {
        String shown = parts(changed(cda -> {
            Element shock = procedure(cda, "AMBULANCEPROC", "12.14");
            Element name = shock.selectFirst("> code");
            name.attr("code", code).attr("displayName", "Muu protseduur");
            var counts = shock.select("observation:has(> interpretationCode[code=16.45])");
            for (int i = 1; i < counts.size(); i++) counts.get(i).parent().remove();
            counts.get(0).selectFirst("> value").attr("value", count);
        }))[0];
        assertTrue(shown.contains("Muu protseduur"), shown);
        assertEquals(said, shown.contains("Muu protseduur (Kordade arv: " + count + ")"), shown);
    }

    @Test
    void whatHasNoPlaceForItsFailureIsInTheListAlone() throws Exception {
        Document page = changed(cda -> {
            Element shock = procedure(cda, "CPR", "12.14");
            shock.select("> effectiveTime").remove();
            shock.prependElement("statusCode").attr("code", "aborted");
            Element medicine = one(cda, "section:has(> code[code=AMBULANCEDRUG]) substanceAdministration");
            medicine.select("manufacturedMaterial > code").remove();
            medicine.select("> statusCode").remove();
            medicine.prependElement("statusCode").attr("code", "aborted");
            medicine.selectFirst("> consumable manufacturedMaterial")
                    .appendElement("name")
                    .text("nimeta ravim");
        });
        assertFalse(parts(page)[0].contains("150 J"), parts(page)[0]);
        assertTrue(item(page, "Defibrilleerimine").contains("katkestatud"), item(page, "Defibrilleerimine"));
        assertTrue(item(page, "Defibrilleerimine").contains("150 J"));
        assertFalse(parts(page)[0].contains("0.1 mg/ml"), parts(page)[0]);
        assertTrue(item(page, "Manustatud ravim").contains("nimeta ravim"), item(page, "Manustatud ravim"));
    }

    /** The published page adds up whatever it finds, and fails on a count that is no number. */
    @ParameterizedTest
    @CsvSource({
        "2,1,(Kordade arv: 3)",
        "2,,(Kordade arv: [ei ole märgitud])",
        "2,kolm,(Kordade arv: [ei saa töödelda])",
        "'2,0',1,(Kordade arv: [ei saa töödelda])",
        "-,1,(Kordade arv: [ei saa töödelda])",
        "none,none,"
    })
    void aCountOfShocksIsTheWholeOneOrSaysThatItIsNot(String first, String second, String said) throws Exception {
        Document page = changed(cda -> {
            List<Element> counts = procedure(cda, "AMBULANCEPROC", "12.14")
                    .select("observation:has(> interpretationCode[code=16.45])");
            assertEquals(2, counts.size());
            List<String> values = Arrays.asList(first, second);
            for (int i = 0; i < 2; i++) {
                String value = values.get(i);
                if ("none".equals(value)) counts.get(i).parent().remove();
                else if (value == null)
                    counts.get(i).selectFirst("> value").removeAttr("value").attr("nullFlavor", "UNK");
                else if ("-".equals(value)) counts.get(i).attr("negationInd", "true");
                else counts.get(i).selectFirst("> value").attr("value", value);
            }
        });
        String shown = parts(page)[0];
        assertTrue(shown.contains("Defibrilleerimine" + (said == null ? ";" : " " + said + ";")), shown);
        if ("kolm".equals(second)) assertTrue(parts(page)[1].contains("Kordade arv: kolm"), parts(page)[1]);
    }

    @Test
    void aTimeOnAnotherDayThanTheCallHasItsDate() throws Exception {
        String shown = parts(changed(cda -> {
            call(cda, "20070215235959");
            one(cda, "act:has(> code[code=CLINDEATH]) > effectiveTime").attr("value", "200702140005");
        }))[0];
        assertTrue(shown.contains("15.02.2007 Teatatud 23:59 Korraldus 23:59 Väljasõit 16.02.2007 01:36"), shown);
        assertTrue(shown.contains("Kl.surma tekke aeg 14.02.2007 00:05"), shown);
        assertTrue(shown.contains("Defibrilleerimine 23:59"), shown);
        // Without a day over the times each has its own.
        assertTrue(parts(draw(sample()))[0].contains("Defibrilleerimine 15.02.2007 23:59"));
        // A date alone has no time of day to stand under that day.
        shown = parts(changed(cda -> {
            call(cda, "20070215235959");
            one(cda, "act:has(> code[code=CLINDEATH]) > effectiveTime").attr("value", "20070215");
        }))[0];
        assertTrue(shown.contains("Kl.surma tekke aeg 15.02.2007"), shown);
    }

    /** The day over the times comes from the first of three places that the document has. */
    @Test
    void theDayOfTheCallIsTheOneThatThePageWrites() throws Exception {
        String shown = parts(changed(cda -> {
            one(cda, "encompassingEncounter > effectiveTime").remove();
            one(cda, "section:has(> code[code=EMCALL_ENTER]) act:has(> code[code=EMCALL]) > effectiveTime")
                    .attr("value", "20070214000100");
        }))[0];
        assertTrue(shown.contains("14.02.2007 Teatatud Korraldus 00:01 Väljasõit 16.02.2007 01:36"), shown);
        assertTrue(shown.contains("Defibrilleerimine 15.02.2007 23:59"), shown);
        shown = parts(changed(cda -> {
            one(cda, "encompassingEncounter > effectiveTime").remove();
            cda.select("section:has(> code[code=EMCALL_ENTER]) act:has(> code[code=EMCALL]) > effectiveTime")
                    .remove();
        }))[0];
        assertTrue(shown.contains("16.02.2007 Teatatud"), shown);
        assertTrue(shown.contains("Väljasõit 01:36"), shown);
    }

    @ParameterizedTest
    @CsvSource({"C1,HANDOVERAMB", "C3,C3"})
    void eachWhoTakesOverHasTheirOwnDate(String result, String code) throws Exception {
        String shown = parts(changed(cda -> {
            Element summary = one(cda, "section:has(> code[code=AMBVISITSUMMARY]) > entry > observation");
            summary.selectFirst("> value").attr("code", result).attr("displayName", "anti üle");
            Element first = summary.selectFirst("act:has(> code[code=" + code + "])");
            first.select("> effectiveTime").remove();
            first.selectFirst("> code").after("<effectiveTime value=\"20070216031700\"/>");
            Element act = again(first.parent()).selectFirst("act");
            act.selectFirst("> effectiveTime").attr("value", "20070216050505");
            act.select("performer > assignedEntity > id").attr("extension", "Tartu9");
            act.select("> code > originalText").forEach(name -> name.text("naaber"));
        }))[0];
        shown = shown.substring(shown.indexOf("Visiidi tulemus"));
        boolean crew = result.equals("C1");
        assertTrue(
                shown.contains("16.02.2007 03:17:00 anti üle: " + (crew ? "Tartu4" : "vanaema Maie Tamm")
                        + "; 16.02.2007 05:05:05 anti üle: " + (crew ? "Tartu9" : "naaber")),
                shown);
    }

    @Test
    void aHandoverHasNoDateOfAnotherAct() throws Exception {
        String shown = parts(changed(cda -> {
            Element summary = one(cda, "section:has(> code[code=AMBVISITSUMMARY]) > entry > observation");
            summary.selectFirst("> value").attr("code", "C1").attr("displayName", "anti üle");
            summary.select("act:has(> code[code=HANDOVERAMB])")
                    .forEach(act -> act.parent().remove());
            assertFalse(summary.select("act > effectiveTime").isEmpty());
        }))[0];
        assertTrue(shown.contains("Visiidi tulemus " + NONE + " anti üle:"), shown);
    }

    /** The published page writes the values of both side by side. */
    @Test
    void ofTwoShocksThePageHasTheEarliestAndTheListTheOther() throws Exception {
        Document page = changed(cda -> {
            call(cda, "20070215235959");
            Element second = procedure(cda, "CPR", "12.14");
            Element first = again(second.parent()).selectFirst("procedure");
            first.selectFirst("> effectiveTime").attr("value", "200702152350");
            value(first, "12.14.3").attr("value", "200");
            value(first, "16.45").attr("value", "7");
        });
        String shown = parts(page)[0];
        assertTrue(
                shown.contains(
                        "Defibrilleerimine 23:50 (esimene 2-st, ülejäänud lehe lõpus) Faasilisus bi Energia 200 J Max 150 J"),
                shown);
        assertTrue(shown.contains("Kordade arv 7 Esimese"), shown);
        String other = item(page, "Defibrilleerimine");
        for (String said : List.of("Aeg: 15.02.2007 23:59", "Esmane energia: 150 J", "Kordade arv: 2"))
            assertTrue(other.contains(said), other);
    }

    @ParameterizedTest
    @CsvSource({"12.24,Seisund vereringe taastumise järgselt", "12.25,Seisund haiglasse saabumisel"})
    void twoStatesOfThePatientAreNotMixed(String code, String heading) throws Exception {
        Document page = changed(cda -> {
            call(cda, "20070215235959");
            Element state = one(
                    cda,
                    "section:has(> code[code=CPR]) > entry > observation:has(> interpretationCode[code=" + code + "])");
            Element later = again(state.parent()).selectFirst("observation");
            later.selectFirst("> effectiveTime").attr("value", "200702160030");
            value(later, "12.24.8.1").attr("value", "90");
            value(later, "12.24.8.2").attr("value", "50");
        });
        String shown = parts(page)[0];
        assertTrue(shown.contains(heading + " 23:59 (esimene 2-st, ülejäänud lehe lõpus)"), shown);
        assertTrue(shown.contains("Vererõhk 130/80 "), shown);
        assertFalse(shown.contains("90/"), shown);
        String other = item(page, "Patsiendi seisund");
        for (String said : List.of("16.02.2007 00:30", "Vererõhk süstoolne: 90 mmHg", "Vererõhk diastoolne: 50 mmHg"))
            assertTrue(other.contains(said), other);
    }

    @Test
    void twoPressuresOfOneMeasurementAreNotMixed() throws Exception {
        String battery = "observation:has(> interpretationCode[code=13.3]) organizer:has(> code[code=13.3.2])";
        Document page = changed(cda -> {
            Element second = again(one(cda, battery).parent());
            value(second, "12.24.8.1").attr("value", "91");
            value(second, "12.24.8.2").attr("value", "51");
        });
        assertEquals(List.of("130/80 keskm 80"), filled(row(page, "Hemodünaamika", "Vererõhk")));
        assertTrue(
                items(page).contains("Vererõhk süstoolne: 91 mmHg"), items(page).toString());
        assertTrue(items(page).contains("Vererõhk diastoolne: 51 mmHg"));
        // The only diastolic one is of the other measuring.
        page = changed(cda -> {
            Element first = one(cda, battery), second = again(first.parent());
            finding(first, "12.24.8.2").parent().remove();
            value(second, "12.24.8.1").attr("value", "91");
            value(second, "12.24.8.2").attr("value", "51");
        });
        assertEquals(List.of(), filled(row(page, "Hemodünaamika", "Vererõhk")));
        for (String said : List.of("130", "91"))
            assertTrue(items(page).contains("Vererõhk süstoolne: " + said + " mmHg"));
        assertTrue(items(page).contains("Vererõhk diastoolne: 51 mmHg"));
        // Nobody can tell which of the two the diastolic pressures belong to.
        page = changed(cda -> {
            Element systolic = finding(one(cda, battery), "12.24.8.1").parent();
            again(systolic).selectFirst("value").attr("value", "91");
        });
        assertEquals(List.of(), filled(row(page, "Hemodünaamika", "Vererõhk")));
        for (String said :
                List.of("Vererõhk süstoolne: 130 mmHg", "Vererõhk süstoolne: 91 mmHg", "Vererõhk diastoolne: 80 mmHg"))
            assertTrue(items(page).contains(said), said);
    }

    @Test
    void aPressureSaysAnotherUnitAndAnUnknownNumber() throws Exception {
        String state = "section:has(> code[code=CPR]) > entry > observation:has(> interpretationCode[code=12.24])";
        String shown = parts(changed(
                cda -> value(one(cda, state), "12.24.8.1").attr("value", "17").attr("unit", "kPa")))[0];
        assertTrue(shown.contains("Vererõhk 17 kPa/80"), shown);
        shown = parts(changed(
                cda -> value(one(cda, state), "12.24.8.1").removeAttr("value").attr("nullFlavor", "UNK")))[0];
        assertTrue(shown.contains("Vererõhk [ei ole märgitud]/80"), shown);
        // One that is denied has the words in its place, in a state and in a measurement.
        shown = parts(changed(cda -> finding(one(cda, state), "12.24.8.2").attr("negationInd", "true")))[0];
        assertTrue(shown.contains("Vererõhk 130/" + UNREADABLE), shown);
        Document page =
                changed(cda -> finding(one(cda, "observation:has(> interpretationCode[code=13.3])"), "12.24.8.2")
                        .attr("negationInd", "true"));
        assertTrue(
                filled(row(page, "Hemodünaamika", "Vererõhk")).get(0).startsWith("130/" + UNREADABLE),
                row(page, "Hemodünaamika", "Vererõhk").toString());
        page = changed(cda -> finding(one(cda, state), "12.24.8.1").parent().remove());
        assertFalse(parts(page)[0].contains("Vererõhk /80"), parts(page)[0]);
        assertTrue(items(page).contains("Vererõhk diastoolne: 80 mmHg"));
    }

    @Test
    void aWitnessWithoutANameKeepsItsOwnCode() throws Exception {
        String shown = parts(changed(cda -> finding(one(cda, "section:has(> code[code=CPR])"), "C")
                .selectFirst("> value")
                .attr("code", "12.1.3")
                .removeAttr("displayName")))[0];
        assertTrue(shown.contains("Kl. surma tunnistamine 12.1.3"), shown);
    }

    /** Beside its labels, which are on the page in any case, stand the words. */
    @ParameterizedTest
    @CsvSource({"12.14,Defibrilleerimine", "12.16,Elektrokardiostimulatsioon"})
    void aDeniedShockHasTheWordsInItsPlace(String code, String heading) throws Exception {
        String shown = parts(changed(cda -> procedure(cda, "CPR", code).attr("negationInd", "true")))[0];
        assertTrue(shown.contains(heading + " " + UNREADABLE), shown);
        assertFalse(shown.contains(code.equals("12.14") ? "150 J" : "100 mA"), shown);
    }

    @Test
    void fourLimbsWithoutParalysisAreOneNone() throws Exception {
        String limbs = "observation:has(> interpretationCode[code=13.1.9])";
        String[][] names = {
            {"Parem käsi", "vasak  käsi", "PAREM JALG", "vasak jalg"},
            {"parem käsi", "vasak käsi", "parem jalg", "saba"}
        };
        for (String[] four : names) {
            Document page = changed(cda -> {
                Element first = one(cda, limbs);
                cda.select(limbs).stream()
                        .filter(limb -> limb != first)
                        .toList()
                        .forEach(limb -> limb.parent().remove());
                for (int i = 0; i < 4; i++) {
                    Element limb = i == 0 ? first : again(first.parent()).selectFirst(limbs);
                    limb.selectFirst("> value")
                            .clearAttributes()
                            .attr("xsi:type", "CD")
                            .attr("code", "A")
                            .attr("displayName", "puudub");
                    limb.selectFirst("> targetSiteCode").attr("displayName", four[3 - i]);
                }
            });
            boolean known = !four[3].equals("saba");
            assertEquals(known ? 0 : 4, parts(page)[1].split("puudub", -1).length - 1, parts(page)[1]);
            assertEquals(!known, parts(page)[1].contains("saba"));
            // The page says "none" of all four, so not when one of them is no limb that it knows.
            assertEquals(known, parts(page)[0].contains("Motoorne defitsiit Puudub"), parts(page)[0]);
        }
    }

    /** A limb has its row when another measurement has paralysis there. */
    @Test
    void aLimbStandsBesideTheOneOfAnotherMeasurement() throws Exception {
        Document page = changed(cda -> {
            Element first = one(cda, "entry:has(> observation > interpretationCode[code=13.1])");
            Element second = again(first);
            second.selectFirst("> observation > effectiveTime").attr("value", "200702160030");
            second.select(
                            "observation:has(> interpretationCode[code=13.1.9]):has(> targetSiteCode[displayName=parem jalg]) > value")
                    .attr("code", "A")
                    .attr("displayName", "puudub");
        });
        assertEquals(List.of("parees", "puudub"), filled(row(page, "Motoorne defitsiit", "parem jalg")));
        assertEquals(List.of("pleegia", "pleegia"), filled(row(page, "Motoorne defitsiit", "vasak käsi")));
        assertEquals(
                1,
                page.select("tr").stream()
                        .filter(row -> row.children().size() == 3
                                && row.child(0).text().equals("Motoorne defitsiit"))
                        .count());
    }

    @Test
    void theListNamesWhatElseAStatementSays() throws Exception {
        Document page = changed(cda -> {
            Element procedure = procedure(cda, "AMBULANCEPROC", "16.8");
            procedure.select("> statusCode").remove();
            procedure.prependElement("statusCode").attr("code", "SUSPENDED");
            Element medicine = one(cda, "section:has(> code[code=AMBULANCEDRUG]) substanceAdministration");
            medicine.select("> routeCode").first().empty().attr("code", "Z9").removeAttr("displayName");
            finding(one(cda, "section:has(> code[code=PATOBJ])"), "13.1.7")
                    .selectFirst("> targetSiteCode")
                    .attr("code", "1")
                    .attr("displayName", "kolmas silm");
            finding(one(cda, "section:has(> code[code=PATOBJ])"), "13.4.3")
                    .selectFirst("> value")
                    .clearAttributes()
                    .attr("xsi:type", "IVL_PQ")
                    .append("<low value=\"33.3\" unit=\"C\" inclusive=\"false\"/>");
        });
        assertTrue(parts(page)[1].contains("Olek: SUSPENDED"), parts(page)[1]);
        assertTrue(parts(page)[1].contains("Manustamistee: Z9"), parts(page)[1]);
        assertTrue(parts(page)[1].contains("Koht: kolmas silm"), parts(page)[1]);
        assertTrue(page.body().text().contains(">33.3 C"));
    }

    @Test
    void twoAuthorsDoNotRunTogether() throws Exception {
        String shown = parts(changed(cda -> {
            Element second = again(one(cda, "ClinicalDocument > author"));
            second.select("assignedPerson > name").first().empty().text("Ants Teinearst");
        }))[0];
        assertTrue(shown.contains("(D90014); SA Tartu Kiirabi"), shown);
        assertTrue(shown.contains(", Ants Teinearst ("), shown);
    }

    /** The text of the page with each name, bold or in the first cell of a row, between ‹ and ›. */
    private static String named(Document page) {
        Document copy = page.clone();
        for (Element name : copy.select("b, td:first-child:not(:only-child)"))
            if (name.is("b") || name.select("b, table").isEmpty())
                name.prependText("‹").appendText("›");
        return copy.body().text();
    }

    private static String nameOf(String named, String word) {
        int at = named.indexOf(word);
        if (at < 0) return "";
        int end = named.lastIndexOf('›', at);
        return named.substring(named.lastIndexOf('‹', end) + 1, end)
                .replaceAll("[›:]", "")
                .strip();
    }

    /** Each value of the body, made a word of its own, stands beside its name. The file has what the document asks and what the page calls it. */
    @Test
    void everyValueStandsBesideItsName() throws Exception {
        Document cda = Jsoup.parse(sample(), "", Parser.xmlParser());
        cda.outputSettings().prettyPrint(false);
        List<String> asked = new ArrayList<>();
        for (Element value : cda.select("structuredBody observation > value")) {
            Element question = value.parent().selectFirst("> interpretationCode");
            if (question == null) continue;
            String word = "sõna" + asked.size() + "x";
            if (value.hasAttr("displayName")) value.attr("displayName", word);
            else if (value.hasAttr("unit")) value.attr("unit", word);
            else if (!value.hasAttr("value")
                    && value.childrenSize() == 0
                    && !value.text().isBlank()) value.text(word);
            else continue;
            asked.add(question.attr("code") + " " + question.attr("displayName"));
        }
        Document page = draw(cda.outerHtml());
        String named = named(page);
        List<String> pairs = new ArrayList<>();
        for (int i = 0; i < asked.size(); i++) {
            // Their label is not in the first cell of its row, or their own name is the value.
            if (Set.of(
                            "4.2",
                            "11.1",
                            "11.5",
                            "14.3",
                            "14.1.1.2",
                            "14.3.1.3",
                            "14.3.1.4",
                            "15.1.1.2",
                            "BY_ILLNESS",
                            "OUTER",
                            "MAIN")
                    .contains(asked.get(i).split(" ")[0])) continue;
            pairs.add(asked.get(i) + "\t" + nameOf(named, "sõna" + i + "x"));
        }
        assertEquals(
                Files.readString(pages().resolve("../strict-names/ambulance-card.tsv"))
                        .strip(),
                String.join("\n", pairs));
    }
}
