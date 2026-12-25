package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.*;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.List;
import java.util.Set;
import java.util.concurrent.ConcurrentSkipListSet;
import java.util.regex.Pattern;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.jsoup.nodes.TextNode;
import org.jsoup.parser.Parser;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.ValueSource;

/**
 * The text of a section can tell as a fact what one of its entries denies. So above such a text the page says that it is as
 * in the document (HTML policy rule 32).
 */
class StrictDeniedTextTest {
    private static final String AS_WRITTEN = "Tekst on esitatud nii, nagu see on dokumendis.";
    private static final String DENIED = "Selles jaotises on eitatud või tühistatud kanne. " + AS_WRITTEN;

    private static List<StrictPages.Page> pages() throws Exception {
        Path root = Path.of(StrictDeniedTextTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
        return new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root).pages;
    }

    private static Document cda(String entry) throws Exception {
        return cda(entry, "");
    }

    private static Document cda(String entry, String name) throws Exception {
        for (var page : pages()) if (page.entry().equals(entry) && page.name().contains(name)) return read(page);
        throw new AssertionError(entry + " has no sample " + name);
    }

    private static Document read(StrictPages.Page page) {
        try {
            return parsed(page.cda());
        } catch (Exception failure) {
            throw new AssertionError(page.name(), failure);
        }
    }

    private static Document parsed(byte[] cda) {
        String xml = new String(cda, StandardCharsets.UTF_8)
                .replaceAll("(</?)ns:", "$1")
                .replace("xmlns:ns=", "xmlns=");
        Document document = Jsoup.parse(xml, "", Parser.xmlParser());
        document.outputSettings().prettyPrint(false);
        return document;
    }

    private static Document page(Document cda) {
        return Jsoup.parse(
                CdaStylesheets.renderStrict(cda.outerHtml().getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS)
                        .html());
    }

    private static Element section(Document cda, String code) {
        return cda.selectFirst("section:has(> code[code=" + code + "])");
    }

    /** Each statement of a section is denied. */
    private static void deny(Element section) {
        for (Element entry : section.select("> entry"))
            for (Element statement : entry.children())
                if (StrictDenied.STATEMENTS.contains(statement.tagName())
                        // Whether the teeth were put in order: a dental page writes the no itself.
                        && statement.select("> code[code=90910008]").isEmpty()) statement.attr("negationInd", "true");
    }

    private static int count(String text, String part) {
        return text.split(Pattern.quote(part), -1).length - 1;
    }

    /** The general page, the ambulance card and the declarations of will say it themselves and have tests of their own. */
    private static boolean saysItItself(String entry) {
        return entry.endsWith("/main.xsl")
                || entry.endsWith("/elustamine.xsl")
                || entry.endsWith("/certificatemain.xsl");
    }

    /** Every text of the document has a sign of its section, by which the page is asked what it has above the first one. */
    @ParameterizedTest
    @ValueSource(strings = {"as it is", "plain cells", "inline"})
    void everyPageSaysItAboveEachTextThatItShows(String shape) throws Exception {
        var wrong = new ConcurrentSkipListSet<String>();
        Set<String> seen = new ConcurrentSkipListSet<>();
        pages().parallelStream().filter(p -> !saysItItself(p.entry())).forEach(sample -> {
            Document cda = read(sample);
            // The words of a cell can stand in it alone.
            if (shape.equals("plain cells"))
                cda.select("section > text th > *, section > text td > *").unwrap();
            int number = 0;
            for (Element section : cda.select("section:has(> entry)")) {
                number++;
                deny(section);
                // A page can write the content in a line of its own.
                if (shape.equals("inline"))
                    section.select("> text").forEach(text -> text.html("<content>" + text.text() + "</content>"));
                for (Element text : section.select("> text"))
                    for (TextNode part : text.selectXpath("descendant-or-self::*/text()", TextNode.class))
                        if (!part.isBlank()) part.text(part.getWholeText() + " Qx" + number + "z ");
            }
            String page = page(cda).text();
            var found = Pattern.compile("Qx(\\d+)z|" + Pattern.quote(DENIED)).matcher(page);
            boolean said = false;
            String last = "";
            while (found.find()) {
                if (found.group(1) == null) said = true;
                else if (!found.group(1).equals(last)) {
                    last = found.group(1);
                    if (!said)
                        wrong.add(sample.entry() + " " + page.substring(Math.max(0, found.start() - 80), found.end()));
                    else seen.add(sample.entry());
                    said = false;
                }
            }
        });
        assertEquals("", String.join("\n", wrong));
        // Some pages draw nothing but the lists or the tables of a text.
        if (shape.equals("inline"))
            assertTrue(
                    seen.containsAll(List.of("9.0/oendusepikriis.xsl", "9.0/tsk_t.xsl", "9.0/hambakaart.xsl")),
                    seen.toString());
        else
            assertTrue(
                    seen.containsAll(List.of(
                            "9.0/epikriis.xsl",
                            "9.0/saatekiri.xsl",
                            "9.0/tsk_t.xsl",
                            "9.0/hambakaart.xsl",
                            "9.0/synniepikriis.xsl",
                            "9.0/immuniseerimiseTeatis.xsl")),
                    seen.toString());
    }

    /** What the document knows nothing of is neither denied nor cancelled, but the text can tell more than it. */
    @ParameterizedTest
    @CsvSource({"negationInd, true, true", "nullFlavor, UNK, false", "negationInd, false,"})
    void theSentenceSaysWhatIsWithheld(String mark, String value, Boolean denied) throws Exception {
        Document cda = cda("9.0/epikriis.xsl");
        String before = page(cda).text();
        Element text = section(cda, "STATE").selectFirst("> text");
        assertTrue(before.contains(text.text()), before);
        for (Element statement : section(cda, "STATE").select("> entry > *")) statement.attr(mark, value);
        String page = page(cda).text();
        assertEquals(denied == null ? 0 : 1, count(page, AS_WRITTEN), page);
        assertEquals(Boolean.TRUE.equals(denied) ? 1 : 0, count(page, DENIED), page);
        if (denied != null) assertTrue(page.contains(AS_WRITTEN + " " + text.text()), page);
    }

    @ParameterizedTest
    @CsvSource({"ENG, ENG", "RUS, RUS", "et-EE, EST"})
    void theSentenceFollowsTheLanguageOfTheDocument(String code, StrictParts.Words words) throws Exception {
        Document cda = cda("9.0/epikriis.xsl");
        cda.selectFirst("languageCode").attr("code", code);
        deny(section(cda, "STATE"));
        assertEquals(1, count(page(cda).text(), words.deniedHere + " " + words.asWritten));
        String module =
                new String(getClass().getResourceAsStream("strict/status.xsl").readAllBytes(), StandardCharsets.UTF_8);
        assertTrue(module.contains("'" + words.deniedHere + "'") && module.contains("'" + words.asWritten + "'"));
    }

    /** The sentence would push the first cell of the table aside, so it stands above the table. */
    @ParameterizedTest
    @CsvSource({
        "8.0/saatekiri.xsl, false",
        "9.0/saatekiri.xsl, false",
        "8.0/saatekiri.xsl, true",
        "9.0/saatekiri.xsl, true"
    })
    void aTableOfTheTextStaysAsItIs(String entry, boolean plain) throws Exception {
        String name = entry.startsWith("9") ? "analuusile" : "ANALYSIS";
        Document cda = cda(entry, name);
        String table = "table:has(th:contains(Analüüsi nimetus))";
        // The words of a cell can stand in it alone.
        if (plain) cda.select("text th > *, text td > *").unwrap();
        Element before = page(cda).select(table).last();
        deny(section(cda, "ANA"));
        Document page = page(cda);
        assertEquals(before.outerHtml(), page.select(table).last().outerHtml());
        assertEquals(1, count(page.text(), DENIED));
        assertTrue(page.text().indexOf(DENIED) < page.text().indexOf("Analüüsi nimetus"));
    }

    /** The page draws the findings from the entries, and of their text only what stands outside its lists. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0/tsk_t.xsl", "8.1/tsk_t.xsl", "8.2/tsk_t.xsl", "9.0/tsk_t.xsl"})
    void noSentenceStandsWhereThePageHasNoText(String entry) throws Exception {
        Document cda = cda(entry);
        Element text = section(cda, "OBJFIND").selectFirst("> text");
        deny(section(cda, "OBJFIND"));
        text.html("<list><item>loendi rida</item></list>");
        String page = page(cda).text();
        assertFalse(page.contains("loendi rida") || page.contains(AS_WRITTEN), page);
        for (String shown :
                List.of("lihtne tekst", "<content>lihtne tekst</content>", "<paragraph>lihtne tekst</paragraph>")) {
            text.html(shown + "<list><item>loendi rida</item></list>");
            page = page(cda).text();
            if (page.contains("lihtne tekst")) assertTrue(page.contains(DENIED + " lihtne tekst"), shown + page);
            assertEquals(page.contains("lihtne tekst") ? 1 : 0, count(page, DENIED), shown + page);
        }
        text.html("lihtne tekst");
        assertTrue(page(cda).text().contains(DENIED + " lihtne tekst"));
    }

    /** The description of the state of health has the summary of a stay among the summaries and again below the visit. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0/tsk.xsl", "9.0/tsk.xsl"})
    void aTextThatThePageHasTwiceSaysItTwice(String entry) throws Exception {
        Document cda = cda(entry);
        String text = "Patsient täielikult paranenud, edasist ravi ei vaja.";
        int times = count(page(cda).text(), text);
        assertTrue(times > 1, entry);
        cda.select("section:has(> text:contains(" + text + "))").forEach(StrictDeniedTextTest::deny);
        String page = page(cda).text();
        assertEquals(times, count(page, DENIED + " " + text), page);
        assertEquals(times, count(page, DENIED), page);
    }

    /** The list after a dental page has the sentence above the text already, and gets no empty line. */
    @ParameterizedTest
    @ValueSource(strings = {"5.1", "9.0"})
    void theListOfADentalPageSaysItOnce(String version) throws Exception {
        Document cda = cda(version + "/hambastaatus.xsl");
        cda.select("section").forEach(StrictDeniedTextTest::deny);
        Document page = page(cda);
        assertEquals(1, count(page.text(), DENIED), page.text());
        for (Element line : page.select("li")) assertTrue(line.hasText(), page.text());
    }

    /** The published dental documents deny that the teeth are intact, and the page says so: nothing is withheld. */
    @Test
    void noPublishedDocumentHasTheSentence() throws Exception {
        var wrong = new ConcurrentSkipListSet<String>();
        pages().parallelStream().forEach(sample -> {
            Document page = page(read(sample));
            if (page.text().contains(AS_WRITTEN)) wrong.add(sample.entry() + " " + sample.name());
        });
        assertEquals(Set.of(), wrong);
    }

    /** What the page answers itself is not withheld: the patient does not snore, or nobody recorded whether. */
    @ParameterizedTest
    @CsvSource({"negationInd, true", "nullFlavor, UNK"})
    void anAnswerThatThePageGivesIsNoDenial(String mark, String value) throws Exception {
        Set<String> seen = new ConcurrentSkipListSet<>();
        for (var sample : pages()) {
            if (saysItItself(sample.entry()) || seen.contains(sample.entry())) continue;
            Document cda = read(sample);
            List<Element> answers = cda.select("section:has(> code[code=OBJFIND]) observation:has(> code[code=SNOR])");
            if (answers.isEmpty()) continue;
            answers.forEach(answer -> answer.removeAttr("negationInd")
                    .attr(mark, value)
                    .select("> value")
                    .remove());
            assertFalse(page(cda).text().contains(AS_WRITTEN), sample.entry());
            seen.add(sample.entry());
        }
        assertTrue(seen.containsAll(List.of("9.0/tsk_t.xsl", "9.0/ambulatoorne.xsl")), seen.toString());
    }

    /** The text of a section over others can tell what theirs do. */
    @Test
    void aTextOverAnotherSectionSaysItToo() throws Exception {
        Document cda = cda("9.0/epikriis.xsl");
        Element section = section(cda, "STATE"), inner = section.clone();
        String text = section.selectFirst("> text").text();
        section.select("> entry").remove();
        inner.select("> text").remove();
        deny(inner);
        section.appendElement("component").appendChild(inner);
        String page = page(cda).text();
        assertTrue(page.contains(DENIED + " " + text), page);
    }
}
