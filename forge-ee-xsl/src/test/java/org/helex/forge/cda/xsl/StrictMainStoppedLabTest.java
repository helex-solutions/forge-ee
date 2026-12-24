package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.TreeSet;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.junit.jupiter.api.Test;

/** The general page says that a laboratory result or analysis was stopped (product owner, 2026-12-24). */
class StrictMainStoppedLabTest {
    private static final String WORD = "katkestatud", LOST = "[ei saa töödelda]";
    private static final String LABORATORY = "section:has(> code[code~=^[MB]?ANA$])";
    private static final String RESULT = LABORATORY + " observation:not(:has(observation)):has(> value)";
    private static final String STOP = "<statusCode code=\"aborted\"/>";
    private static final String NOTE =
            "Tekst: Selles jaotises on katkestatud analüüs. Tekst on esitatud nii, nagu see on dokumendis.";

    private static Document page(Document cda, String entry) {
        var page = Jsoup.parse(CdaStylesheets.renderStrict(
                        StrictEvidence.naming(cda.outerHtml().getBytes(StandardCharsets.UTF_8), entry),
                        StrictEvidence.OPTIONS)
                .html());
        page.select("br").forEach(e -> e.replaceWith(new org.jsoup.nodes.TextNode(" ")));
        return page;
    }

    private static void stop(Element statement) {
        statement.select("> statusCode").remove();
        statement.selectFirst("> code").after(new Element("statusCode").attr("code", " Aborted\u200b"));
    }

    /** What the cells and the items of the list say themselves. */
    private static List<String> parts(Document page) {
        return page.select("td:not(:has(td)), li").stream()
                .map(e -> e.normalName().equals("td")
                        ? e.text()
                        : (e.select("> b").text() + e.ownText()).strip())
                // The words before the text of the document have a test of their own.
                .map(text -> text.equals(NOTE) ? "Tekst" : text)
                .filter(text -> !text.isEmpty())
                .toList();
    }

    private static List<String> without(List<String> all, List<String> some) {
        var rest = new ArrayList<>(all);
        some.forEach(rest::remove);
        return rest;
    }

    /** The page looks for the word that the renderer wrote, so an English document has the English one alone. */
    @Test
    void anEnglishDocumentHasTheWordThatThePageLooksFor() throws Exception {
        var documents = StrictAttributeResultsTest.laboratories();
        String entry = documents.keySet().stream()
                .filter(name -> name.endsWith("/main.xsl"))
                .findFirst()
                .orElseThrow();
        var cda = documents.get(entry).clone();
        cda.select("ClinicalDocument > languageCode").attr("code", "ENG");
        assertFalse(cda.select("ClinicalDocument > languageCode").isEmpty());
        cda.select(RESULT).forEach(StrictMainStoppedLabTest::stop);
        String text = page(cda, entry).body().text();
        assertTrue(text.contains("stopped") && !text.contains("katkestatud"), text);
    }

    /** Each result of the published samples in turn: the word is in the place of its value, and nothing else changes. */
    @Test
    void aStoppedResultHasTheWordInPlaceOfItsValue() throws Exception {
        var pages = new StrictPages(
                Path.of(System.getProperty("forge.cda.samples")),
                Path.of(StrictMainStoppedLabTest.class
                        .getResource("/org/helex/forge/cda/xsl/strict-pages")
                        .toURI()));
        var faults = new ArrayList<String>();
        var entries = new TreeSet<String>();
        for (var sample : pages.pages) {
            if (!sample.entry().endsWith("/main.xsl")) continue;
            Document cda = StrictMainEntriesTest.parsed(sample.cda());
            int results = cda.select(RESULT).size();
            if (results == 0) continue;
            entries.add(sample.entry());
            var before = parts(page(cda, sample.entry()));
            for (int i = 0; i < results; i++) {
                Document changed = cda.clone();
                Element result = changed.select(RESULT).get(i);
                Element value = result.selectFirst("> value");
                String said = value.hasText() ? value.text() : value.attr("value") + value.attr("displayName");
                stop(result);
                var after = parts(page(changed, sample.entry()));
                var gone = without(before, after);
                var come = without(after, before);
                // A result that the table does not draw stands in the list, with its name. An item that had nothing
                // else goes.
                if (gone.isEmpty()
                        || !gone.stream()
                                .allMatch(text -> text.contains(said)
                                        || gone.stream().anyMatch(other -> other.startsWith(text + ": " + said)))
                        || come.isEmpty()
                        || !come.stream().allMatch(text -> text.endsWith(WORD)))
                    faults.add(sample.name() + " " + said + ": " + gone + " > " + come);
            }
            // A stopped analysis keeps its finished results, and its line says that it was stopped.
            for (int i = 0; i < cda.select(LABORATORY + " > entry > procedure").size(); i++) {
                Document changed = cda.clone();
                Element analysis =
                        changed.select(LABORATORY + " > entry > procedure").get(i);
                // Its own result says it. In the oldest documents a result with a named sample is that of a parameter.
                if (!analysis.select("> entryRelationship > observation:has(> code[code=ANA])"
                                + ":not(:has(> specimen specimenPlayingEntity > code[displayName]))")
                        .isEmpty()) continue;
                stop(analysis);
                var after = parts(page(changed, sample.entry()));
                String name = analysis.selectFirst("> code").attr("displayName");
                // Some samples have two panels of one name, and the other one is finished.
                String word = cda.select(LABORATORY + " > entry > procedure:has(value)").stream()
                                        .filter(one -> one.selectFirst("> code")
                                                .attr("displayName")
                                                .equals(name))
                                        .count()
                                > (analysis.select("value").isEmpty() ? 0 : 1)
                        ? "veel üks tulemus, " + WORD
                        : WORD;
                // An item that has the analysis for another reason gets the word.
                var said = without(after, before).stream()
                        .map(line -> line.replace(": " + word + "; ", ": "))
                        .toList();
                var gone = without(before, after);
                if (!said.equals(gone.equals(List.of(name)) || gone.isEmpty() ? List.of(name + ": " + word) : gone))
                    faults.add(sample.name() + " " + gone + " > " + said);
            }
        }
        assertEquals("", String.join(" ## ", faults));
        assertEquals(13, entries.size(), entries.toString());
    }

    /** Of this analysis the page draws everything, so without the word nothing would be listed. */
    @Test
    void aStoppedAnalysisIsNamedAlsoWhenThePageDrawsAllOfIt() throws Exception {
        String birth = Files.readString(Path.of(StrictMainStoppedLabTest.class
                        .getResource("/org/helex/forge/cda/xsl/strict-pages/cases")
                        .toURI())
                .resolve("5.1/CDA_Synniepikriis.xml"));
        for (String entry : List.of("5.1/main.xsl", "9.0/main.xsl")) {
            Document cda = StrictMainEntriesTest.parsed(birth.getBytes(StandardCharsets.UTF_8));
            Element analysis = cda.selectFirst(LABORATORY + " > entry > procedure:has(> code[displayName^=B-CBC])");
            String name = "Näidisanalüüs";
            analysis.selectFirst("> code").attr("displayName", name).empty();
            // The table has the day alone, and no assessment.
            analysis.select("> *").stream()
                    .filter(e -> !List.of("code", "ext:specimen", "entryrelationship")
                            .contains(e.normalName()))
                    .toList()
                    .forEach(Element::remove);
            analysis.select("interpretationCode").remove();
            for (Element time : analysis.getAllElements())
                if (time.normalName().endsWith("effectivetime"))
                    time.attr("value", time.attr("value").substring(0, 8));
            assertEquals(List.of(), listed(page(cda, entry), name), entry);
            stop(analysis);
            assertEquals(List.of(name + ": " + WORD), listed(page(cda, entry), name), entry);
        }
    }

    private static List<String> listed(Document page, String name) {
        return page.select("li").eachText().stream()
                .filter(line -> line.startsWith(name))
                .toList();
    }

    private static String observation(String code, String within) {
        return "<observation classCode=\"OBS\" moodCode=\"EVN\"><code " + code + "/>" + within + "</observation>";
    }

    private static String analysis(String status, String parameter, String result) {
        return "<procedure classCode=\"PROC\" moodCode=\"EVN\"><code code=\"P\" displayName=\"Paneel\"/>" + status
                + "<entryRelationship typeCode=\"COMP\">"
                + observation(
                        "code=\"N\" displayName=\"Aone\"",
                        parameter + "<entryRelationship typeCode=\"COMP\">"
                                + observation(
                                        "code=\"ANA\"", result + "<value xsi:type=\"PQ\" value=\"301\" unit=\"g/L\"/>")
                                + "</entryRelationship>")
                + "</entryRelationship></procedure>";
    }

    /** A panel that was stopped and done again: the line may not seem to call the finished one stopped. */
    @Test
    void aPanelThatWasDoneAgainIsNotCalledStopped() throws Exception {
        String empty = "<procedure classCode=\"PROC\" moodCode=\"EVN\"><code code=\"P\" displayName=\"Paneel\"/>" + STOP
                + "</procedure>";
        String finished = analysis("", "", ""), next = "</entry><entry>";
        int result = finished.lastIndexOf("moodCode=\"EVN\"");
        String planned = finished.substring(0, result) + "moodCode=\"INT\"" + finished.substring(result + 14);
        String another = "Paneel: veel üks tulemus, katkestatud", alone = "Paneel: katkestatud";
        for (String entry : List.of("1.0/1.0/main.xsl", "5.1/main.xsl", "8.0/main.xsl")) {
            for (String both : List.of(empty + next + finished, finished + next + empty))
                assertTrue(listed(entry, "ANA", "", both).contains(another), entry);
            assertTrue(
                    listed(entry, "ANA", "", empty + next + finished, "ENG")
                            .contains("Paneel: another result, stopped"),
                    entry);
            // Its own finished parameter, no other result, another name that begins alike, and one that is not
            // finished.
            for (String other : List.of(
                    analysis(STOP, "", ""),
                    analysis(STOP, "", "")
                            .replace("<code code=\"N\" displayName=\"Aone\"/>", "<code nullFlavor=\"UNK\"/>"),
                    empty,
                    empty + next + finished.replace("\"Paneel\"", "\"Paneel B\""),
                    empty + next + finished.replace("\"Paneel\"", "\"Pan\""),
                    empty + next + analysis("", "", STOP),
                    empty + next + analysis("", STOP, ""),
                    // Planned, by its status or its mood: a value does not make it a finished one.
                    empty + next + analysis("", "", "<statusCode code=\"new\"/>"),
                    empty + next + analysis("", "<statusCode code=\"new\"/>", ""),
                    empty + next + planned,
                    empty + next + analysis("<statusCode code=\"cancelled\"/>", "", ""),
                    empty + next + analysis("", "", "").replaceAll("<value [^>]*>", ""))) {
                String page = listed(entry, "ANA", "", other);
                assertTrue(page.contains(alone) && !page.contains("veel üks"), entry + " " + other + ": " + page);
            }
        }
    }

    /** What is listed of the laboratory in a document whose page has no table for it. */
    private static String listed(String entry, String code, String text, String analysis) throws Exception {
        return listed(entry, code, text, analysis, "EST");
    }

    private static String listed(String entry, String code, String text, String analysis, String language)
            throws Exception {
        String notice = Files.readString(Path.of(StrictMainStoppedLabTest.class
                        .getResource("/org/helex/forge/cda/xsl/strict-pages/cases")
                        .toURI())
                .resolve("8.0/CDA_Tervisekontroll_kasvamise_teatis.xml"));
        String section = "<component><section><code code=\"" + code + "\"/><title>Labor</title><text>" + text
                + "</text><entry>" + analysis + "</entry></section></component></structuredBody>";
        Document cda = StrictMainEntriesTest.parsed(
                notice.replace("</structuredBody>", section).getBytes(StandardCharsets.UTF_8));
        cda.select("ClinicalDocument > languageCode").remove();
        cda.selectFirst("ClinicalDocument > code").after("<languageCode code=\"" + language + "\"/>");
        Element heading = page(cda, entry).selectFirst("h4:matchesOwn(^Labor$)");
        return heading == null ? "" : heading.nextElementSibling().text();
    }

    @Test
    void theListSaysItInTheLanguageOfTheDocument() throws Exception {
        String text = "<table><tbody><tr><td>Aone</td><td>301 g/L</td></tr></tbody></table>";
        for (String entry : List.of("1.0/1.0/main.xsl", "5.1/main.xsl", "8.0/main.xsl")) {
            assertEquals(
                    "Paneel Aone Aone: stopped Tekst: This section has a stopped analysis. The text is shown as it is in"
                            + " the document. Aone | 301 g/L",
                    listed(entry, "ANA", text, analysis("", "", STOP), "ENG"),
                    entry);
            assertEquals(
                    "Paneel Aone Aone: прервано Tekst: В этом разделе есть прерванный анализ. Текст показан так, как он"
                            + " записан в документе. Aone | 301 g/L",
                    listed(entry, "ANA", text, analysis("", "", STOP), "RUS"),
                    entry);
            assertEquals(
                    "Paneel: stopped Aone Aone: 301 g/L",
                    listed(entry, "ANA", text, analysis(STOP, "", ""), "ENG"),
                    entry);
        }
    }

    @Test
    void theListSaysWhatWasStopped() throws Exception {
        String text = "<table><tbody><tr><td>Aone</td><td>301 g/L</td></tr></tbody></table>";
        for (String entry : List.of("1.0/1.0/main.xsl", "4.0/main.xsl", "5.1/main.xsl", "8.0/main.xsl"))
            for (String code : List.of("ANA", "MANA", "BANA")) {
                String where = entry + " " + code;
                assertEquals("Paneel Aone Aone: 301 g/L", listed(entry, code, text, analysis("", "", "")), where);
                assertEquals(
                        "Paneel: katkestatud Aone Aone: 301 g/L",
                        listed(entry, code, text, analysis(STOP, "", "")),
                        where);
                // The text has the value too, and a reader must not take it for a finished one.
                for (String stopped : List.of(analysis("", "", STOP), analysis("", STOP, "")))
                    assertEquals(
                            "Paneel Aone Aone: katkestatud " + NOTE + " Aone | 301 g/L",
                            listed(entry, code, text, stopped),
                            where);
                String empty =
                        "<procedure classCode=\"PROC\" moodCode=\"EVN\"><code code=\"P\" displayName=\"Paneel\"/>"
                                + STOP + "</procedure>";
                assertEquals("Paneel: katkestatud", listed(entry, code, "", empty), where);
                assertEquals(
                        "Paneel: katkestatud " + NOTE + " Aone | 301 g/L", listed(entry, code, text, empty), where);
            }
    }

    /** The assessment of a stopped result would read as its value, also where the result has none or its parameter has it. */
    @Test
    void theAssessmentOfAStoppedResultIsLeftOut() throws Exception {
        String high = "<interpretationCode code=\"H\" displayName=\"KORGE\"/>";
        for (String entry : List.of("5.1/main.xsl", "8.0/main.xsl")) {
            String finished = listed(entry, "ANA", "", analysis("", high, high));
            assertTrue(finished.contains("KORGE") && !finished.contains(WORD), entry + " " + finished);
            for (String one : List.of(
                    analysis("", "", STOP + high),
                    analysis("", STOP + high, ""),
                    analysis("", STOP, high),
                    analysis("", STOP + high, "").replaceAll("<value [^>]*>", ""),
                    analysis("", "", STOP + high).replaceAll("<value [^>]*>", ""))) {
                String list = listed(entry, "ANA", "", one);
                assertTrue(list.contains(WORD) && !list.contains("KORGE"), entry + " " + one + " " + list);
            }
            // The results of the parameters of a stopped analysis stay.
            String below = listed(entry, "ANA", "", analysis(STOP, high, ""));
            assertTrue(below.contains("KORGE") && below.contains("301"), entry + " " + below);
        }
    }

    /** A laboratory can write the word itself. No status says that the result was stopped, so nothing is said of it. */
    @Test
    void aFinishedResultWithTheWordAsItsTextIsNotCalledStopped() throws Exception {
        String high = "<interpretationCode code=\"H\" displayName=\"KORGE\"/>";
        String text = "<table><tbody><tr><td>Aone</td><td>muu tekst</td></tr></tbody></table>";
        for (String entry : List.of("5.1/main.xsl", "8.0/main.xsl")) {
            String list = listed(
                    entry,
                    "ANA",
                    text,
                    analysis("", "", high).replaceAll("<value [^>]*>", "<value xsi:type=\"ST\">katkestatud</value>"));
            assertTrue(
                    list.contains(WORD) && list.contains("KORGE") && list.contains("Tekst Aone"), entry + " " + list);
            assertFalse(list.contains("Selles jaotises"), entry + " " + list);
        }
    }

    /** What is withdrawn or only planned keeps the words for that. */
    @Test
    void aWithdrawnOrPlannedResultIsNotCalledStopped() throws Exception {
        for (String entry : List.of("5.1/main.xsl", "8.0/main.xsl"))
            for (String one : List.of(
                    analysis("", "", STOP + "<statusCode code=\"cancelled\"/>"),
                    analysis("", "<statusCode code=\"nullified\"/>", STOP),
                    analysis(STOP, "", "").replace("EVN", "RQO"))) {
                String list = listed(entry, "ANA", "", one);
                assertTrue(list.contains(LOST) && !list.contains(WORD) && !list.contains("301"), entry + one + list);
            }
    }
}
