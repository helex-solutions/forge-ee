package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.regex.Pattern;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.ValueSource;

/**
 * main.xsl 2.0 to 9.0 ({@code strict/controls-main.xsl}): what the published page would show wrongly or leave out. Each
 * case is a published sample with one change.
 */
class StrictMainTest {
    private static final String WORDS = "[ei saa töödelda]";
    private static final String NONE = "[ei ole märgitud]";
    private static final String NOTE =
            "Selles dokumendi versioonis ei ole normist kõrvalekalduvad analüüside tulemused esile tõstetud.";
    private static final String DENIED =
            "Selles jaotises on eitatud või tühistatud kanne. Tekst on esitatud nii, nagu see on dokumendis.";

    private static final String GROWTH = "8.0/CDA_Tervisekontroll_kasvamise_teatis.xml";
    private static final String BIRTH = "5.1/CDA_Synniepikriis.xml";
    private static final String STATISTICS = "7.0/CDA_Tervishoiustatistika_koondandmed_AMB.xml";
    private static final String AIDS = "6.0/CDA_NAKIS_AIDS_teatis.xml";
    private static final String SUMMARY = "4.0/CDA_epSOS_PatientSummary_Friendly.xml";
    private static final String AUTHORIZATION = "7.0/CDA_Patsiendi_volitus_usaldusisikule.xml";

    private static final String INVITATION = "5.0/Kutse_RV_skriiningus_osalemiseks.xml";
    private static final String IMAGE = "2.0/CDA_Pildiviit.xml";
    private static final String TEXT = "synthetic/main_text_elements.xml";

    private static final String WEIGHT = "<value xsi:type=\"PQ\" value=\"4500\" unit=\"g\"/>";
    /** The start of the observation with this name, up to the end of its tag and from there to the name. */
    private static String observation(String name) {
        return "(<observation classCode=\"OBS\" moodCode=\"EVN\")(>(?:(?!<observation).)*?displayName=\"" + name
                + "\")";
    }

    /** The mark of the answer whether the mother was treated: the one inside another observation, not the section's own. */
    private static final String MOTHER_TREATED =
            "(<observation classCode=\"OBS\" moodCode=\"EVN\" )negationInd=\"false\"(>\\s*<code code=\"416234007\"[^>]*/>\\s*<subject>)";

    private static String sample(String name) throws Exception {
        return Files.readString(Path.of(StrictMainTest.class
                        .getResource("/org/helex/forge/cda/xsl/strict-pages/cases")
                        .toURI())
                .resolve(name));
    }

    /** The sample with every match changed; a pattern that matches nothing is a mistake in the test. */
    private static String changed(String sample, String pattern, String replacement) throws Exception {
        String xml = sample(sample);
        String result = Pattern.compile(pattern, Pattern.DOTALL).matcher(xml).replaceAll(replacement);
        assertNotEquals(xml, result, pattern);
        return result;
    }

    private record Page(Document html, int parts) {
        /** The page above the list of what it leaves out. */
        String page() {
            Document copy = html.clone();
            copy.select("div:has(> h3)").remove();
            return copy.body().text();
        }

        /** What is listed after the page. */
        String rest() {
            return html.select("div:has(> h3)").text();
        }

        /** The one item of the list that starts so. */
        String item(String start) {
            List<String> items = html.select("div:has(> h3) li").stream()
                    .map(Element::text)
                    .filter(text -> text.startsWith(start))
                    .toList();
            assertEquals(1, items.size(), () -> start + " in " + rest());
            return items.getFirst();
        }

        /** The row of the page with this cell. */
        String row(String cell) {
            List<String> rows = html.select("td").stream()
                    .filter(td -> td.text().equals(cell))
                    .map(td -> td.parent().text())
                    .toList();
            assertEquals(1, rows.size(), () -> cell + " in " + page());
            return rows.getFirst();
        }
    }

    private static Page render(String entry, String xml) {
        var result = CdaStylesheets.renderStrict(
                StrictEvidence.naming(xml.getBytes(StandardCharsets.UTF_8), entry), StrictEvidence.OPTIONS);
        assertEquals(entry, result.entry());
        return new Page(Jsoup.parse(result.html()), result.unprocessedParts());
    }

    @ParameterizedTest
    @ValueSource(strings = {"2.0", "3.0", "4.0", "5.0", "5.1", "5.2", "6.0", "7.0", "8.0", "9.0"})
    void aDeniedEntryIsNoFactInAnyVersion(String version) throws Exception {
        Page page = render(version + "/main.xsl", changed(GROWTH, observation("Kaal"), "$1 negationInd=\"true\"$2"));
        assertFalse(page.page().contains(" 4500 "), page.page());
        assertEquals("Kaal: " + WORDS, page.item("Kaal:"));
        assertEquals(1, page.parts());
        assertTrue(page.item("Tekst: Selles").startsWith("Tekst: " + DENIED), page.rest());
        assertTrue(page.item("Tekst: Selles").contains("Kaal: 4500 g"), page.rest());
    }

    @ParameterizedTest
    @CsvSource({"1", "maybe", "TRUE"})
    void aMarkThatIsNotPlainlyNoIsNotRead(String mark) throws Exception {
        Page page = render("8.0/main.xsl", changed(GROWTH, observation("Kaal"), "$1 negationInd=\"" + mark + "\"$2"));
        assertFalse(page.page().contains(" 4500 "), page.page());
        assertEquals("Kaal: " + WORDS, page.item("Kaal:"));
    }

    @ParameterizedTest
    @CsvSource({"false", "0"})
    void anEntryThatIsNotDeniedStays(String mark) throws Exception {
        Page page = render("8.0/main.xsl", changed(GROWTH, observation("Kaal"), "$1 negationInd=\"" + mark + "\"$2"));
        assertTrue(page.row("Kaal").endsWith("Kaal 4500 g"), page.row("Kaal"));
        assertEquals(0, page.parts());
    }

    @ParameterizedTest
    @CsvSource({"cancelled", "Cancelled", "nullified"})
    void aCancelledEntryIsNoFact(String status) throws Exception {
        Page page = render(
                "8.0/main.xsl",
                changed(
                        GROWTH,
                        "(displayName=\"Kaal\">(?:(?!</code>).)*</code>)",
                        "$1<statusCode code=\"" + status + "\"/>"));
        assertFalse(page.page().contains(" 4500 "), page.page());
        assertEquals("Kaal: " + WORDS, page.item("Kaal:"));
    }

    /** The entry itself says that it is not known; the value beside it is no fact. */
    @ParameterizedTest
    @ValueSource(strings = {"UNK", "NI", "NA", "MSK"})
    void anEntryThatIsNotKnownIsNoFact(String reason) throws Exception {
        Page page = render("8.0/main.xsl", changed(GROWTH, observation("Kaal"), "$1 nullFlavor=\"" + reason + "\"$2"));
        assertFalse(page.page().contains(" 4500 "), page.page());
        assertEquals("Kaal: " + WORDS, page.item("Kaal:"));
    }

    /** One that is planned, stopped or paused must not read as given. Most published samples mark a given one as active. */
    @ParameterizedTest
    @CsvSource({
        "EVN, completed, true",
        "EVN, active, true",
        "EVN, aborted, false",
        "EVN, held, false",
        "EVN, suspended, false",
        "EVN, new, false",
        "INT, active, false",
        "RQO, completed, false"
    })
    void aVaccinationThatDidNotTakePlaceIsNotGiven(String mood, String status, boolean given) throws Exception {
        String start =
                "(<procedure classCode=\"PROC\" moodCode=\")EVN(\">\\s*<code code=\"IMM\"(?:(?!</code>).)*</code>\\s*)";
        String xml = changed(
                BIRTH,
                start + "<statusCode code=\"completed\"/>",
                "$1" + mood + "$2<statusCode code=\"" + status + "\" />");
        Page page = render("5.1/main.xsl", xml);
        assertEquals(given, page.page().contains("BCG VACCINE SSI"), page.page());
        assertEquals(!given, page.rest().contains("Immuniseerimine: " + WORDS), page.rest());
    }

    @Test
    void aDeniedDiagnosisIsNoDiagnosis() throws Exception {
        String plain = render("7.0/main.xsl", sample(STATISTICS)).page();
        assertTrue(plain.contains("M17.1 - Muud esmased gonartroosid"), plain);
        Page page = render(
                "7.0/main.xsl",
                changed(
                        STATISTICS,
                        "(<observation classCode=\"[A-Z]+\" moodCode=\"EVN\")(>(?:(?!<observation).)*?displayName=\"Diagnoos\")",
                        "$1 negationInd=\"true\"$2"));
        assertFalse(page.page().contains("M17.1"), page.page());
        assertTrue(page.rest().contains(": " + WORDS), page.rest());
    }

    @Test
    void aNumberHasItsUnit() throws Exception {
        Page page = render("8.0/main.xsl", sample(GROWTH));
        assertTrue(page.row("Kaal").endsWith("Kaal 4500 g"), page.row("Kaal"));
        assertTrue(page.row("Pikkus").endsWith("Pikkus 51 cm"), page.row("Pikkus"));
        page = render("8.0/main.xsl", changed(GROWTH, WEIGHT, "<value xsi:type=\"PQ\" value=\"4.5\" unit=\"kg\"/>"));
        assertTrue(page.row("Kaal").endsWith("Kaal 4.5 kg"), page.row("Kaal"));
    }

    @Test
    void aSecondValueStandsAfterThePage() throws Exception {
        Page page = render(
                "8.0/main.xsl", changed(GROWTH, WEIGHT, WEIGHT + "<value xsi:type=\"PQ\" value=\"9999\" unit=\"g\"/>"));
        assertTrue(page.row("Kaal").endsWith("Kaal 4500 g"), page.row("Kaal"));
        assertEquals("Kaal: 9999 g", page.item("Kaal:"));
    }

    @Test
    void anIntervalThatThePageDoesNotKnowStandsAfterIt() throws Exception {
        Page page = render(
                "8.0/main.xsl",
                changed(
                        GROWTH,
                        WEIGHT,
                        "<value xsi:type=\"IVL_PQ\"><low value=\"4400\" unit=\"g\"/><high value=\"4600\" unit=\"g\"/></value>"));
        assertEquals("Kaal: 4400 g - 4600 g", page.item("Kaal:"));
    }

    @Test
    void aValueThatIsNotKnownSaysSo() throws Exception {
        Page page = render("8.0/main.xsl", changed(GROWTH, WEIGHT, "<value xsi:type=\"PQ\" nullFlavor=\"UNK\"/>"));
        assertEquals("Kaal: " + NONE, page.item("Kaal:"));
    }

    @Test
    void theBodyMassIndexIsOfKilogramsAndSquareMetres() throws Exception {
        assertTrue(render("8.0/main.xsl", sample(GROWTH)).page().contains("1.73 kg/m²"));
        for (String[] change : new String[][] {
            {"value=\"0.2601\"(\\s+)unit=\"m2\"", "value=\"0.51\"$1unit=\"m\"", "0.45 kg / 0.51 m"},
            {"value=\"0.2601\"(\\s+)unit=\"m2\"", "value=\"2601\"$1unit=\"cm2\"", "0.45 kg / 2601 cm2"},
            {"value=\"0.2601\"", "value=\"0\"", "0.45 kg / 0 m2"},
            {"value=\"0.45\"(\\s+)unit=\"kg\"", "value=\"450\"$1unit=\"g\"", "450 g / 0.2601 m2"}
        }) {
            Page page = render("8.0/main.xsl", changed(GROWTH, change[0], change[1]));
            assertFalse(page.page().contains("kg/m²"), page.page());
            assertEquals("Kehamassi indeks: " + change[2], page.item("Kehamassi indeks:"));
        }
    }

    @Test
    void aDateThatIsNoneIsNotCutIntoOne() throws Exception {
        Page page = render("8.0/main.xsl", changed(GROWTH, "(<effectiveTime value=\")19890605", "$119891305"));
        assertFalse(page.page().contains("05.13.1989"), page.page());
        assertTrue(page.row("Kaal").startsWith(WORDS), page.row("Kaal"));
        // A year, or a year and a month, has no dot before it.
        page = render("2.0/main.xsl", changed(GROWTH, "(<effectiveTime value=\")19890605", "$1198906"));
        assertTrue(page.row("Kaal").startsWith("06.1989 "), page.row("Kaal"));
    }

    @Test
    void twoNamesInOnePlaceAreSetApart() throws Exception {
        String second = "<value xsi:type=\"CD\" code=\"Z99.9\" codeSystem=\"1.3.6.1.4.1.28284.6.2.1.13.1\""
                + " displayName=\"TEINE DIAGNOOS\"/>";
        String page = render(
                        "7.0/main.xsl",
                        changed(
                                STATISTICS,
                                "(displayName=\"Diagnoos\"(?:(?!<observation).)*?<value [^>]*xsi:type=\"CD\".*?</value>)",
                                "$1" + second))
                .page();
        assertFalse(page.contains("gonartroosidZ99.9"), page);
    }

    @Test
    void aQuestionWithoutAnAnswerIsNotYes() throws Exception {
        String question = "Ema ARV ravi raseduse ajal:";
        assertTrue(render("6.0/main.xsl", sample(AIDS)).row(question).endsWith("Jah"));
        Page page = render(
                "6.0/main.xsl",
                changed(
                        AIDS,
                        "(<observation[^>]*?)\\s*(?:negationInd=\"[a-z]+\")?(>(?:(?!<observation).)*?code=\"416234007\")",
                        "$1 nullFlavor=\"UNK\"$2"));
        assertEquals(question, page.row(question));
        assertTrue(page.rest().contains("ravi: " + NONE), page.rest());
        assertFalse(page.rest().contains(DENIED), "nothing is denied here");
        assertEquals(0, page.parts());
    }

    /** The page writes yes or no itself, and knows only the words "true" and "false". */
    @ParameterizedTest
    @CsvSource({"1, Ei", "true, Ei", "0, Jah"})
    void anAnswerMayBeWrittenAsANumber(String mark, String answer) throws Exception {
        String question = "Ema ARV ravi raseduse ajal:";
        Page page = render("6.0/main.xsl", changed(AIDS, MOTHER_TREATED, "$1negationInd=\"" + mark + "\"$2"));
        assertEquals(question + " " + answer, page.row(question));
        assertEquals(0, page.parts());
    }

    @Test
    void twoDifferentAnswersAreNone() throws Exception {
        String question = "Ema ARV ravi raseduse ajal:";
        Page page = render(
                "6.0/main.xsl",
                changed(
                        AIDS,
                        MOTHER_TREATED + "(.*?</observation>\\s*</entryRelationship>)",
                        "$1negationInd=\"false\"$2$3<entryRelationship typeCode=\"COMP\">$1negationInd=\"true\"$2$3"));
        assertEquals(question, page.row(question));
        assertTrue(page.rest().contains(WORDS), page.rest());
        assertTrue(page.parts() > 0);
    }

    /** A medicine that was stopped was given; an appointment that was stopped is none. */
    @Test
    void anAbortedRequestIsNoAppointment() throws Exception {
        String start = "(<encounter classCode=\"ENC\" moodCode=\"RQO\">.*?)(<(?:effectiveTime|performer|priorityCode))";
        Page page = render("5.0/main.xsl", sample(INVITATION));
        assertEquals(0, page.parts());
        assertFalse(page.rest().contains(WORDS), page.rest());
        page = render("5.0/main.xsl", changed(INVITATION, start, "$1<statusCode code=\"aborted\"/>$2"));
        assertTrue(page.rest().contains(WORDS), page.rest());
        assertTrue(page.parts() > 0);
    }

    @Test
    void aLabTableSaysThatItMarksNothing() throws Exception {
        Page page = render("5.1/main.xsl", sample(BIRTH));
        assertTrue(page.page().contains(NOTE), page.page());
        for (Element note : page.html().select("p")) {
            if (!note.text().equals(NOTE)) continue;
            assertEquals("table", note.nextElementSibling().normalName());
            assertTrue(note.nextElementSibling().text().contains("Referents"));
        }
        assertFalse(render("8.0/main.xsl", sample(GROWTH)).html().text().contains(NOTE));
        // Also a table that the document's text brings: every one with a reference and a value stands under the note.
        int tables = 0;
        for (Element head : page.html().select("th, td")) {
            if (!head.select("table").isEmpty() || !head.text().matches("(?i)(referents.*|norm(id)?)")) continue;
            Element table = head.closest("table");
            Element before = table.previousElementSibling();
            assertTrue(before != null && before.text().equals(NOTE), table.text());
            tables++;
        }
        assertTrue(tables > 0);
    }

    @Test
    void aVocabularyThatWasNeverPublishedIsNotReplaced() throws Exception {
        Page page = render("4.0/main.xsl", sample(SUMMARY));
        assertTrue(page.page().contains("Ei ole riiklikult määratletud"), page.page());
        assertEquals(0, page.parts());
        assertFalse(render("6.0/main.xsl", sample(SUMMARY)).page().contains("Ei ole riiklikult määratletud"));
    }

    /** The words are the product owner's (2026-12-22), in the language of the document. */
    @ParameterizedTest
    @CsvSource({
        "EST, Ei ole riiklikult määratletud", "et-EE, Ei ole riiklikult määratletud",
                "RUS, Не определено на национальном уровне",
        "ru, Не определено на национальном уровне", "en-GB, Not defined nationally", "ruc, Not defined nationally"
    })
    void theWordsAreInTheLanguageOfTheDocument(String language, String words) throws Exception {
        String page = render(
                        "4.0/main.xsl",
                        changed(SUMMARY, "<languageCode code=\"[^\"]*\"", "<languageCode  code=\"" + language + "\""))
                .page();
        for (String each : List.of(
                "Ei ole riiklikult määratletud", "Не определено на национальном уровне", "Not defined nationally"))
            assertEquals(each.equals(words), page.contains(each), each);
    }

    @Test
    void theReasonForNoValueIsNamed() throws Exception {
        String page = render("6.0/main.xsl", sample(SUMMARY)).page();
        assertTrue(page.contains("Informatsioon puudub (NA)"), page);
        assertTrue(page.contains("Informatsioon puudub (UNK)"), page);
    }

    @Test
    void aRefusalDoesNotReadAsAnAuthorization() throws Exception {
        assertTrue(render("7.0/main.xsl", sample(AUTHORIZATION)).page().contains("vaatamisõiguslik"));
        String xml = sample(AUTHORIZATION).replaceAll("(<structuredBody.*)", "$1");
        int body = xml.indexOf("<structuredBody");
        xml = xml.substring(0, body)
                + xml.substring(body).replaceAll("<(observation|act|procedure)\\b", "<$1 negationInd=\"true\"");
        Page page = render("7.0/main.xsl", xml);
        assertFalse(page.page().contains("vaatamisõiguslik"), page.page());
        assertFalse(page.page().contains("volitan"), page.page());
        assertEquals("vaatamisõiguslik: " + WORDS, page.item("vaatamisõiguslik"));
        assertFalse(page.rest().contains("Tekst"), page.rest());
    }

    @Test
    void aCancelledDecisionDoesNotReadAsAnAuthorization() throws Exception {
        String xml = sample(AUTHORIZATION);
        int body = xml.indexOf("<structuredBody");
        xml = xml.substring(0, body)
                + xml.substring(body)
                        .replaceAll(
                                "(<(observation|act|procedure)\\b[^>]*[^/]>)", "$1<statusCode code=\"cancelled\"/>");
        Page page = render("7.0/main.xsl", xml);
        assertFalse(page.page().contains("vaatamisõiguslik"), page.page());
        assertFalse(page.page().contains("volitan"), page.page());
        assertTrue(page.item("vaatamisõiguslik").endsWith(WORDS), page.rest());
    }

    /** H2O and m2 are one word each; the page may set values apart, but not the parts of a line of the text. */
    @ParameterizedTest
    @ValueSource(strings = {"2.0", "5.0", "9.0"})
    void aLineOfTheTextStandsAsItIsWritten(String version) throws Exception {
        String line = "Lõik sisu H2O ja m2 viidejoonealune märkus";
        assertTrue(render(version + "/main.xsl", sample(TEXT)).page().contains(line));
    }

    /** 2.0 draws nothing for a type it does not know, so the line stands in the list. */
    @Test
    void aLineOfTheTextStandsInTheListAsItIsWritten() throws Exception {
        Page page = render(
                "2.0/main.xsl", changed(TEXT, "(<ClinicalDocument(?:(?!<code ).)*<code [^>]*?code=\")[^\"]+", "$1999"));
        assertTrue(page.rest().contains("Lõik sisu H2O ja m2 viidejoonealune märkus"), page.rest());
    }

    @Test
    void telephonesInRowsWithoutACellAreSetApart() throws Exception {
        List<String> cells = render("2.0/main.xsl", sample(IMAGE)).html().select("td").stream()
                .map(Element::text)
                .filter(text -> text.matches("\\+372 [0-9 ]+"))
                .toList();
        assertTrue(cells.size() > 1, cells.toString());
        assertTrue(cells.stream().allMatch(text -> text.matches("\\+372 5 000 \\d{3}")), cells.toString());
    }

    /** The page writes "Ei" beside CITO! for every priority but the urgent one. */
    @Test
    void anUnknownPriorityIsNotRoutine() throws Exception {
        assertTrue(cito("R").endsWith("CITO! Ei"), cito("R"));
        assertTrue(cito("S").endsWith("CITO! Jah"), cito("S"));
        assertTrue(cito("EM").endsWith("CITO! " + WORDS), cito("EM"));
    }

    private static String cito(String code) throws Exception {
        return render(
                        "5.0/main.xsl",
                        changed(
                                INVITATION,
                                "<priorityCode [^>]*?(/?)>",
                                "<priorityCode code=\"" + code + "\"$1><!-- -->"))
                .html()
                .select("td:has(> span:containsOwn(CITO!))")
                .first()
                .text();
    }

    @Test
    void aTypeThatThePageDoesNotKnowIsNotEmpty() throws Exception {
        Page page = render(
                "8.0/main.xsl",
                changed(GROWTH, "(<ClinicalDocument(?:(?!<code ).)*<code [^>]*?code=\")12\"", "$1999\""));
        assertFalse(page.page().contains(" 4500 "), "drawn after all: this case shows nothing");
        assertTrue(page.item("Kaal:").contains("4500 g"), page.rest());
        assertTrue(page.rest().contains("Kabuste kirjeldus"), page.rest());
    }

    @Test
    void noTagStaysOnAPage() throws Exception {
        for (String name : List.of(GROWTH, BIRTH, STATISTICS, AIDS, SUMMARY)) {
            String html = render("9.0/main.xsl", sample(name)).html().outerHtml();
            assertTrue(html.codePoints().noneMatch(c -> c >= 0xE000 && c <= 0xF8FF), name);
            assertFalse(html.contains("fm-"), name);
        }
    }
}
