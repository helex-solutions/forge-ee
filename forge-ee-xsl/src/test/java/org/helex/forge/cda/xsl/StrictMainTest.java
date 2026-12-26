package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import java.util.stream.Stream;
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

    private static final String REFUSAL = "8.0/CDA_Tahteavaldus_isikuandmete_tootlemiseks_valisriigis_ei.xml";
    private static final String CONSENT = "5.1/CDA_Tahteavaldus_isikuandmete_tootlemiseks_valisriigis.xml";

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

        /** What is listed of the section with this title. */
        String rest(String title) {
            Element heading = html.selectFirst("div:has(> h3) > h4:matchesOwn(^" + title + "$)");
            return heading == null ? "" : heading.nextElementSibling().text();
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
    @ValueSource(strings = {"cancelled", "Cancelled", "nullified", "\u00a0nullified\u00a0"})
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
        assertEquals(!given, page.rest().contains("Immuniseerimine 09.07.2007: " + WORDS), page.rest());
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
        // Both, so that the second does not read as the only one.
        assertEquals("Kaal: 4500 g; 9999 g", page.item("Kaal:"));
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
        assertEquals(question + " " + NONE, page.row(question));
        assertTrue(page.rest().contains("ravi: " + NONE), page.rest());
        assertFalse(page.rest().contains(DENIED), "nothing is denied here");
        assertEquals(0, page.parts());
    }

    /** The page can say that an answer is unknown, and the text of the section still give one. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.1", "8.0", "9.0"})
    void theTextBesideAnUnknownAnswerIsSaidToBeThatOfTheDocument(String version) throws Exception {
        String told = "Tekst on esitatud nii, nagu see on dokumendis.", yes = "enne AIDSi haigestumist: Jah";
        String unknown = changed(
                AIDS,
                "(<entry>\\s*<observation classCode=\"OBS\" moodCode=\"EVN\") negationInd=\"false\"(>\\s*<code code=\"416234007\")",
                "$1 nullFlavor=\"UNK\"$2");
        String rest = render(version + "/main.xsl", unknown).rest();
        assertTrue(rest.contains("ravi: " + NONE), rest);
        assertTrue(rest.contains("Tekst: " + told) && rest.indexOf(told) < rest.indexOf(yes), rest);
        assertFalse(rest.contains(DENIED), "nothing is denied here");
        assertFalse(render(version + "/main.xsl", sample(AIDS)).rest().contains(told), "the answer is known");
    }

    /** In the list a value has the sign of the document, also a ratio. */
    @ParameterizedTest
    @CsvSource({"true, <=5, <=1 / 40", "false, <5, <1 / 40", "'', <5, <1 / 40"})
    void theListKeepsTheSignOfAValue(String inclusive, String number, String ratio) throws Exception {
        String end = "<high value=\"%s\"" + (inclusive.isEmpty() ? "" : " inclusive=\"" + inclusive + "\"") + "/>";
        String value = "<value xsi:type=\"IVL_PQ\">" + end.formatted(5) + "</value>";
        String titre = "<value><numerator>" + end.formatted(1) + "</numerator><denominator>" + end.formatted(40)
                + "</denominator></value>";
        var values = new java.util.ArrayList<>(List.of(new String[] {value, number}, new String[] {titre, ratio}));
        // An end without a number has no dash: "- 1" would read as less than nothing.
        for (String none : List.of("<low nullFlavor=\"NINF\"/>", "<low nullFlavor=\"UNK\"/>", "<low value=\"\"/>"))
            values.add(new String[] {titre.replace("<high", none + "<high"), ratio});
        for (String[] one : values) {
            String rest = render(
                            "8.0/main.xsl",
                            changed(
                                    AIDS,
                                    "<observation classCode=\"OBS\" moodCode=\"EVN\">(\\s*)<code code=\"420945005\"",
                                    "<observation classCode=\"OBS\" moodCode=\"EVN\"><code code=\"Qq\" displayName=\"Qname\"/>"
                                            + one[0]
                                            + "</observation></entry><entry><observation classCode=\"OBS\" moodCode=\"EVN\">$1<code code=\"420945005\""))
                    .rest();
            assertTrue(rest.contains("Qname: " + one[1] + " "), rest);
        }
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
        assertEquals(question + " " + WORDS, page.row(question));
        assertTrue(page.rest().contains(WORDS), page.rest());
        assertTrue(page.parts() > 0);
    }

    /** The unit alone in the cell would look like a reference that somebody forgot to fill in. */
    @ParameterizedTest
    @ValueSource(strings = {"5.1", "5.2", "9.0"})
    void aReferenceThatIsImpossibleSaysSoInItsCell(String version) throws Exception {
        String range = "(<low value=\")4\\.5(\" inclusive=\"true\"/>\\s*<high value=\")6\\.0\"";
        String cell = "td:matchesOwn(^B-RBC\\W*$) + td";
        Page before = render(version + "/main.xsl", sample(BIRTH));
        assertEquals("4.5 - 6.0 10*12/L", before.html().selectFirst(cell).text());
        Page page = render(version + "/main.xsl", changed(BIRTH, range, "$199$26.0\""));
        assertFalse(page.html().select(cell).isEmpty());
        for (Element reference : page.html().select(cell)) assertEquals(WORDS, reference.text());
        for (Element row : page.html().select("td:matchesOwn(^B-HGB\\W*$) + td"))
            assertEquals("130 - 180 g/L", row.text(), "the range beside it stays");
        assertTrue(page.parts() > 0);
    }

    /** The page has its own words for a missing value, which say that there is no information. There is some. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "9.0"})
    void aDeniedAllergyIsMarkedInItsRow(String version) throws Exception {
        String code = "code=\"160244002\"\\s+displayName=\"[^\"]*\"";
        String start = "<observation classCode=\"OBS\" moodCode=\"EVN\"(>(?:(?!<observation).)*?)" + code;
        String stated = "code=\"1\" displayName=\"Penitsilliin\"";
        String row = "tr:not(:has(tr))";
        String said = "<observation classCode=\"OBS\" moodCode=\"EVN\"";
        Page fact = render(version + "/main.xsl", changed(SUMMARY, start, said + "$1" + stated));
        assertTrue(
                fact.html().select(row).eachText().stream().anyMatch(t -> t.startsWith("Allergia mingi aine suhtes")),
                fact.page());
        Page denied = render(version + "/main.xsl", changed(SUMMARY, start, said + " negationInd=\"true\"$1" + stated));
        assertTrue(
                denied.html().select(row).eachText().contains(WORDS + " Informatsioon puudub " + WORDS + " " + WORDS),
                denied.page());
        assertFalse(denied.html().text().contains("Penitsilliin"));
        assertTrue(denied.rest().contains("Allergia mingi aine suhtes: " + WORDS), denied.rest());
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

    /** A lowered and a raised number stay in their word; the page may set values apart, but not the parts of a line of the text. */
    @ParameterizedTest
    @ValueSource(strings = {"2.0", "5.0", "9.0"})
    void aLineOfTheTextStandsAsItIsWritten(String version) throws Exception {
        String line = "Lõik sisu H₂O ja m² viide joonealune märkus";
        assertTrue(render(version + "/main.xsl", sample(TEXT)).page().contains(line));
    }

    /** 2.0 draws nothing for a type it does not know, so the line stands in the list. */
    @Test
    void aLineOfTheTextStandsInTheListAsItIsWritten() throws Exception {
        Page page = render(
                "2.0/main.xsl", changed(TEXT, "(<ClinicalDocument(?:(?!<code ).)*<code [^>]*?code=\")[^\"]+", "$1999"));
        assertTrue(page.rest().contains("Lõik sisu H₂O ja m² viide joonealune märkus"), page.rest());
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

    /** The growth notice with one more section. */
    private static String with(String code, String title, String text, String... entries) throws Exception {
        String section = "<component><section><code code=\"" + code + "\" displayName=\"" + title + "\"/><title>"
                + title
                + "</title><text>" + text + "</text>"
                + Stream.of(entries).map(e -> "<entry>" + e + "</entry>").collect(Collectors.joining())
                + "</section></component>";
        return changed(GROWTH, "</structuredBody>", Matcher.quoteReplacement(section) + "</structuredBody>");
    }

    private static String asType(String xml, String type) {
        return xml.replaceFirst("<code code=\"12\"", "<code code=\"" + type + "\"");
    }

    private static String observation(String attributes, String code, String name, String within) {
        return "<observation classCode=\"OBS\" moodCode=\"EVN\" " + attributes + "><code code=\"" + code
                + "\" displayName=\"" + name + "\"/>" + within + "</observation>";
    }

    /** The lines under the title of the declaration, without its text. */
    private static List<String> decisions(Page page) {
        return page.html().select("td").stream()
                .filter(td -> td.selectFirst("table") == null)
                .map(Element::text)
                .filter(text -> text.startsWith("Otsus:") || text.contains(WORDS))
                .toList();
    }

    private static void isARefusal(Page page, String... lines) {
        assertEquals(List.of(lines), decisions(page));
        // The text of a refusal stands below its decision; that of a doubtful one is not shown.
        boolean decided = lines[0].startsWith("Otsus: keeldumine");
        String text = page.html().text();
        if (!decided) assertFalse(text.contains("Kehtivuse algus"), text);
        assertEquals(decided, text.matches(".*(?i)(annan nõusole|nõusoleku tekst).*"), text);
        if (decided) assertTrue(text.matches(".*Otsus: keeldumine.*(?i)(annan nõusole|nõusoleku tekst).*"), text);
        assertEquals("", page.rest());
    }

    /** The title and the words, and nothing else of the declaration: no country, no date, no text. */
    private static void isWithheldWhole(Page page, String where) {
        assertEquals(List.of(WORDS), decisions(page), where);
        assertEquals(1, page.parts(), where);
        assertEquals("", page.rest(), where);
        String text = page.html().text();
        for (String word : List.of("Riik:", "Austria", "Prantsusmaa", "Itaalia", "Kehtiv", "nõusoleku", "Otsus"))
            assertFalse(text.replaceAll("(?i)<title>.*?</title>", "").contains(word), where + " " + word + " " + text);
        // The title is the name of the document, once in the head and once above the words.
        assertTrue(
                text.matches("(?s).*(piiriüleseks kasutamiseks|välisriigis) \\Q" + WORDS + "\\E.*"),
                where + " " + text);
    }

    @Test
    void aRefusalToShareDataIsNoConsent() throws Exception {
        String refused = changed(CONSENT, "negationInd=\"false\"", "negationInd=\"true\"");
        for (String version : List.of("4.0", "5.0", "5.1", "5.2", "6.0")) {
            Page page = render(version + "/main.xsl", sample(REFUSAL));
            isARefusal(page, "Otsus: keeldumine");
            assertEquals(0, page.parts());
            isARefusal(render(version + "/main.xsl", refused), "Otsus: keeldumine");
        }
        // From 7.0 on the certificates have no such line: the title and the words alone, for any mark but "false".
        String austria = "negationInd=\"false\"(>(?:(?!negationInd).)*?displayName=\"Austria\")";
        for (String version : List.of("7.0", "8.0", "9.0")) {
            isWithheldWhole(render(version + "/main.xsl", sample(REFUSAL)), version);
            isWithheldWhole(render(version + "/main.xsl", refused), version);
            for (String mark : List.of("true", "1", "0", "TRUE", "ehk", "")) {
                String where = version + " " + mark;
                isWithheldWhole(
                        render(
                                version + "/main.xsl",
                                changed(CONSENT, "negationInd=\"false\"", "negationInd=\"" + mark + "\"")),
                        where);
                // A consent beside the refusal is not named either.
                isWithheldWhole(
                        render(version + "/main.xsl", changed(CONSENT, austria, "negationInd=\"" + mark + "\"$1")),
                        where);
            }
        }
        // The page knows "true" and "false" alone, so another mark is no clear decision, also a valid one.
        for (String mark : List.of("1", "0"))
            for (String version : List.of("5.1", "6.0")) {
                Page page = render(
                        version + "/main.xsl",
                        changed(CONSENT, "negationInd=\"false\"", "negationInd=\"" + mark + "\""));
                assertEquals(
                        List.of("Riik: Austria " + WORDS, "Riik: Prantsusmaa " + WORDS, "Riik: Itaalia " + WORDS),
                        decisions(page));
                assertFalse(page.page().contains("Kehtivuse algus"), page.page());
            }
        // Either says what it is: the code of the document or its template.
        String template = "1\\.3\\.6\\.1\\.4\\.1\\.28284\\.6\\.1\\.1\\.270[.\\d]*";
        for (String xml :
                List.of(changed(REFUSAL, template, "9"), changed(REFUSAL, "code=\"57016-8\"", "code=\"9999\""))) {
            Page page = render("3.0/main.xsl", xml);
            assertEquals("Otsus: keeldumine", page.item("Otsus"));
            assertTrue(page.rest().matches("(?s).*Otsus: keeldumine .*nõusoleku tekst.*"), page.rest());
        }
        // The oldest pages have no layout for it.
        Page page = render("3.0/main.xsl", sample(REFUSAL));
        assertEquals("Otsus: keeldumine", page.item("Otsus"));
        assertTrue(page.rest().matches("(?s).*Otsus: keeldumine .*nõusoleku tekst.*"), page.rest());
    }

    @Test
    void aConsentToShareDataHasItsDecision() throws Exception {
        Page page = render("5.1/main.xsl", sample(CONSENT));
        assertEquals(List.of("Otsus: nõusolek"), decisions(page));
        assertTrue(
                page.page().contains("Riik: Austria Kehtivuse algus: 22.03.2011 Kehtiv kuni: 23.03.2011"), page.page());
        assertTrue(page.page().contains("Annan nõusoleku"), page.page());
        assertEquals("", page.rest());
        for (String version : List.of("7.0", "8.0", "9.0")) {
            page = render(version + "/main.xsl", sample(CONSENT));
            assertEquals(List.of(), decisions(page));
            assertTrue(page.page().contains("Annan nõusoleku"), page.page());
            assertTrue(page.page().contains("Kehtiv kuni: 23.03.2011"), page.page());
        }
    }

    /** An ended decision reads as one that holds; whether it has ended is seen from the day of the document. */
    @Test
    void theEndOfADecisionStandsBesideIt() throws Exception {
        String high = "(<low value=\"20110322\\d*\"\\s*/>)(\\s*<high[^>]*/>)?";
        String written = "<effectiveTime value=\"20070505";
        assertTrue(sample(CONSENT).contains(written));
        for (var way :
                java.util.Map.of("false", "nõusolek", "true", "keeldumine").entrySet()) {
            String xml = sample(CONSENT).replace("negationInd=\"false\"", "negationInd=\"" + way.getKey() + "\"");
            for (var end : java.util.Map.of(
                            "20070504", "(kehtis kuni 04.05.2007)",
                            "20070505", "(kehtiv kuni 05.05.2007)",
                            "20250401", "(kehtiv kuni 01.04.2025)")
                    .entrySet())
                assertEquals(
                        List.of("Otsus: " + way.getValue() + " " + end.getValue()),
                        decisions(render(
                                "6.0/main.xsl", xml.replaceAll(high, "$1<high value=\"" + end.getKey() + "\"/>"))));
            // An end that nobody can read leaves the decision open.
            for (String end : List.of("value=\"20251399\"", "nullFlavor=\"UNK\"", "value=\"\"")) {
                Page page = render("6.0/main.xsl", xml.replaceAll(high, "$1<high " + end + "/>"));
                assertEquals(
                        List.of("Riik: Austria " + WORDS, "Riik: Prantsusmaa " + WORDS, "Riik: Itaalia " + WORDS),
                        decisions(page));
            }
        }
        // Countries whose refusals end on different days have a line each, also the one without an end.
        String page = render("5.1/main.xsl", changed(CONSENT, "negationInd=\"false\"", "negationInd=\"true\""))
                .page();
        assertTrue(
                page.contains("Otsus: keeldumine Riik: Austria (kehtiv kuni 23.03.2011) Riik: Prantsusmaa"
                        + " Riik: Itaalia (kehtiv kuni 23.03.2016)"),
                page);
    }

    /** The text can still name the country and the dates of a consent that has the words, so a line above says what it is. */
    @Test
    void theTextOfAnUnclearConsentIsSaidToBeThatOfTheDocument() throws Exception {
        String line = "Tekst on esitatud nii, nagu see on dokumendis.";
        String cancelled =
                changed(CONSENT, "completed(\"/>(?:(?!completed).)*?displayName=\"Austria\")", "cancelled$1");
        for (String version : List.of("5.1", "5.2", "6.0", "7.0", "8.0", "9.0")) {
            String page = render(version + "/main.xsl", cancelled).page();
            assertTrue(page.contains("Riik: Austria " + WORDS + " " + line + " "), version + page);
            assertTrue(page.indexOf(line) < page.indexOf("Annan nõusoleku"), version + page);
            assertEquals(page.indexOf(line), page.lastIndexOf(line), version + page);
            // Also when the page would cut the text, which then stands there as a whole.
            page = render(
                            version + "/main.xsl",
                            cancelled.replace("Annan nõusoleku", "Annan <content>oma</content> nõusoleku"))
                    .page();
            assertTrue(page.contains(line + " Annan oma nõusoleku"), version + page);
            // None above a consent that is clear, nor a refusal.
            for (String mark : List.of("false", "true")) {
                Page clear = render(
                        version + "/main.xsl",
                        sample(CONSENT).replace("negationInd=\"false\"", "negationInd=\"" + mark + "\""));
                assertFalse((clear.page() + clear.rest()).contains(line), version + clear.page());
            }
        }
        // The oldest pages have no layout for it, and the text stands in the list after the page, whose own sentence
        // ends so.
        for (String version : List.of("2.0", "3.0", "4.0")) {
            String rest = render(version + "/main.xsl", cancelled).rest();
            assertTrue(rest.contains(line) && rest.indexOf(line) < rest.indexOf("Annan nõusoleku"), version + rest);
        }
    }

    @Test
    void aDecisionThatIsNotClearHasNone() throws Exception {
        String austria = "negationInd=\"false\"(>(?:(?!negationInd).)*?displayName=\"Austria\")";
        String words = "Riik: Austria " + WORDS;
        var ways = new java.util.LinkedHashMap<String, String>();
        ways.put("refused", changed(CONSENT, austria, "negationInd=\"true\"$1"));
        ways.put("unclear", changed(CONSENT, austria, "negationInd=\"ehk\"$1"));
        ways.put("no mark", changed(CONSENT, austria, "$1"));
        for (String mood : List.of("INT", "RQO", "PRMS"))
            ways.put(
                    mood,
                    changed(
                            CONSENT,
                            "moodCode=\"EVN\"( negationInd=\"false\">(?:(?!negationInd).)*?displayName=\"Austria\")",
                            "moodCode=\"" + mood + "\"$1"));
        ways.put("unknown", changed(CONSENT, austria, "negationInd=\"false\" nullFlavor=\"UNK\"$1"));
        for (String status :
                List.of("aborted", "cancelled", "nullified", "held", "suspended", "obsolete", "new", " New ", "kehtib"))
            ways.put(
                    status,
                    changed(CONSENT, "completed(\"/>(?:(?!completed).)*?displayName=\"Austria\")", status + "$1"));
        ways.put(
                "refused within",
                changed(
                        CONSENT,
                        "(displayName=\"Austria\"/>\\s*</participantRole>\\s*</participant>)",
                        "$1<entryRelationship><act negationInd=\"true\"><code code=\"x\"/></act></entryRelationship>"));
        ways.put(
                "two acts",
                changed(
                        CONSENT,
                        "(displayName=\"Austria\"/>\\s*</participantRole>\\s*</participant>\\s*</act>)",
                        "$1<act negationInd=\"false\"><code code=\"64292-6\"/></act>"));
        ways.put(
                "an act within",
                changed(
                        CONSENT,
                        "(displayName=\"Austria\"/>\\s*</participantRole>\\s*</participant>)",
                        "$1<entryRelationship><act><code code=\"x\"/></act></entryRelationship>"));
        ways.put(
                "a mark within",
                changed(
                        CONSENT,
                        "(displayName=\"Austria\"/>\\s*</participantRole>\\s*</participant>)",
                        "$1<entryRelationship><observation negationInd=\"true\"><code code=\"x\"/></observation></entryRelationship>"));
        for (var way : ways.entrySet())
            for (String entry : List.of("6.0/main.xsl", "8.0/main.xsl")) {
                Page page = render(entry, way.getValue());
                String where = entry + " " + way.getKey();
                if (entry.startsWith("8") && way.getValue().matches("(?s).*negationInd=\"(?!false\").*")) {
                    isWithheldWhole(page, where);
                    continue;
                }
                assertEquals(List.of(words), decisions(page), where);
                assertFalse(page.page().contains("Riik: Austria Kehtivuse"), where);
                assertTrue(page.page().contains("Riik: Itaalia Kehtivuse"), where);
                assertEquals(1, page.parts(), where);
            }
        Page page = render("8.0/main.xsl", changed(CONSENT, "negationInd=\"false\"", ""));
        assertEquals(List.of("Otsus: " + NONE), decisions(page));
        // A mark outside the entries, and a section of which nobody can tell the decision.
        for (String xml : List.of(
                changed(CONSENT, "<component typeCode=\"COMP\">", "<component typeCode=\"COMP\" negationInd=\"true\">"),
                changed(
                        CONSENT,
                        "</structuredBody>",
                        "<component><section><title>Lisa</title><text>tekst</text></section></component></structuredBody>"))) {
            page = render("6.0/main.xsl", xml);
            assertEquals(List.of("Otsus: " + WORDS), decisions(page));
            page = render("8.0/main.xsl", xml);
            if (xml.contains("\"true\"")) isWithheldWhole(page, "a mark outside the entries");
            else assertEquals(List.of("Otsus: " + WORDS), decisions(page));
        }
    }

    /** One that is only prepared, or whose status nobody knows, is no decision, as on the certificates. */
    @Test
    void aNewDecisionIsNone() throws Exception {
        for (String version : List.of("5.1", "8.0", "9.0")) {
            for (String status : List.of("new", "kehtib")) {
                Page page = render(version + "/main.xsl", changed(CONSENT, "completed(\"/>)", status + "$1"));
                assertFalse(page.page().contains("Otsus: nõusolek"), page.page());
                assertTrue(page.page().contains("Riik: Austria " + WORDS), version + " " + status + page.page());
            }
            for (String status : List.of(
                    "<statusCode nullFlavor=\"UNK\"/>",
                    "<statusCode>new</statusCode>",
                    "<statusCode displayName=\"new\"/>",
                    "<statusCode code=\"\"/>",
                    "<statusCode/>")) {
                Page unknown =
                        render(version + "/main.xsl", changed(CONSENT, "<statusCode code=\"completed\"(/>)", status));
                assertFalse(unknown.page().contains("Otsus: nõusolek"), status + unknown.page());
                assertTrue(unknown.page().contains("Riik: Austria " + WORDS), version + status + unknown.page());
            }
            Page silent = render(version + "/main.xsl", changed(CONSENT, "<statusCode code=\"completed\"(/>)", ""));
            assertFalse(silent.page().contains(WORDS), silent.page());
            Page page = render(version + "/main.xsl", changed(CONSENT, "completed(\"/>)", "active$1"));
            assertFalse(page.page().contains(WORDS), page.page());
            assertEquals(version.equals("5.1"), page.page().contains("Otsus: nõusolek"), page.page());
        }
    }

    private static final String BLOOD =
            "8.0/CDA_Tahteavaldus_tervishoiuteenuse_osutamiseks_vere_ylekandmine_JAH_kehtuvusajaga.xml";

    /**
     * A will on organs, the body, blood or the Ministry of Defence has only its name and its text, which read as a consent.
     * Without one clear decision it has the words.
     */
    @ParameterizedTest
    @CsvSource({
        "CDA_Tahteavaldus_tervishoiuteenuse_osutamiseks_kudede_ja_elundi_siirdamine_JAH.xml, Nõusolek loovutada surmajärgselt elundeid või kudesid siirdamiseks",
        "CDA_Tahteavaldus_tervishoiuteenuse_osutamiseks_vere_ylekandmine_JAH_kehtuvusajaga.xml, Vere ja verekomponentide ülekanne",
        "CDA_Tahteavaldus_isikuandmete_tootlemiseks_KM_jah.xml, Consent given for electronic record sharing"
    })
    void aWillWithoutAClearDecisionIsNoConsent(String file, String name) throws Exception {
        String will = "8.0/" + file;
        // The first act of the document, the one that is changed below.
        String act =
                "\\A(.*?<entry [^>]*>(?:\\s|<!--(?:(?!-->).)*-->)*<act classCode=\"[A-Z]+\") moodCode=\"EVN\" negationInd=\"false\">";
        String sure = " moodCode=\"EVN\" negationInd=\"false\">";
        var ways = new java.util.LinkedHashMap<String, String>();
        ways.put("no mark", " moodCode=\"EVN\">");
        ways.put("unclear mark", " moodCode=\"EVN\" negationInd=\"ehk\">");
        ways.put("unknown", " moodCode=\"EVN\" negationInd=\"false\" nullFlavor=\"UNK\">");
        for (String mood : List.of("INT", "RQO", "PRMS"))
            ways.put(mood, " moodCode=\"" + mood + "\" negationInd=\"false\">");
        for (String status : List.of(
                "aborted", "cancelled", "nullified", "held", "suspended", "obsolete", "Obsolete", "new", "kehtib"))
            ways.put(status, sure + "<statusCode code=\"" + status + "\"/>");
        ways.put("an act within", sure + "<entryRelationship><act><code code=\"x\"/></act></entryRelationship>");
        ways.put("an end that is no date", sure + "<effectiveTime><high value=\"20271502\"/></effectiveTime>");
        for (String entry : List.of("3.0/main.xsl", "5.2/main.xsl", "8.0/main.xsl")) {
            for (var way : ways.entrySet()) {
                Page page = render(entry, changed(will, act, "$1" + way.getValue()));
                assertTrue(page.rest().contains(name + ": " + WORDS), entry + " " + way.getKey() + page.rest());
                // Only what was cancelled is called so. In every other way nobody knows, and the text stands as it is.
                boolean cancelled = List.of("cancelled", "nullified").contains(way.getKey());
                assertEquals(cancelled, page.rest().contains(DENIED), entry + " " + way.getKey());
                assertTrue(
                        page.rest().contains(DENIED.substring(DENIED.indexOf("Tekst on"))), entry + " " + way.getKey());
            }
            for (String clear : List.of("completed", "active", " Active ")) {
                Page page = render(entry, changed(will, act, "$1" + sure + "<statusCode code=\"" + clear + "\"/>"));
                assertFalse(page.rest().contains(name + ": " + WORDS), entry + " " + clear);
            }
            Page page = render(entry, changed(will, "<entry .*</entry>", ""));
            assertTrue(page.rest().contains("Otsus: " + NONE), entry);
        }
    }

    /** The document is known by its type or by its template; the type alone, when the other says nothing. */
    @Test
    void everyKindOfWillIsKnown() throws Exception {
        String organs = "8.0/CDA_Tahteavaldus_tervishoiuteenuse_osutamiseks_kudede_ja_elundi_siirdamine_JAH.xml";
        String template = "28284.6.1.1.265.1\"", type = "<code code=\"18.1\"", mark = " negationInd=\"false\"";
        String line = "elundeid või kudesid siirdamiseks: " + WORDS;
        String xml = changed(organs, mark, "");
        for (String code : List.of("18", "18.1", "18.2", "18.3", "88"))
            assertTrue(
                    render("8.0/main.xsl", xml.replace(template, "x\"").replace(type, "<code code=\"" + code + "\""))
                            .rest()
                            .contains(line),
                    code);
        for (String number : List.of("129", "265", "266", "267", "298"))
            assertTrue(
                    render(
                                    "8.0/main.xsl",
                                    xml.replace(".265.1\"", "." + number + ".2\"")
                                            .replace(type, "<code code=\"x\""))
                            .rest()
                            .contains(line),
                    number);
    }

    /** The entry with this act, which decides on this party. */
    private static String decision(String code, String party, String mark, String more) {
        return "<entry typeCode=\"COMP\"><act classCode=\"CONS\" moodCode=\"EVN\" negationInd=\"" + mark + "\">"
                + (code.isEmpty() ? "" : "<code code=\"" + code + "\" displayName=\"Luba " + code + "\"/>")
                + more
                + (party.isEmpty()
                        ? ""
                        : "<participant typeCode=\"PRCP\"><participantRole classCode=\"SDLOC\">" + party
                                + "</participantRole></participant>")
                + "</act></entry>";
    }

    /** A consent and a refusal of one matter contradict each other, so nobody can tell which of the two holds. */
    @Test
    void aConsentBesideARefusalOfTheSameIsNone() throws Exception {
        String austria = "<code code=\"AT\" displayName=\"Austria\"/>",
                france = "<code code=\"FR\" displayName=\"Prantsusmaa\"/>";
        String one = "<id root=\"1\" extension=\"7\"/>", other = "<id root=\"1\" extension=\"8\"/>";
        for (String entry : List.of("3.0/main.xsl", "5.2/main.xsl", "8.0/main.xsl"))
            for (String file : List.of(
                    "8.0/CDA_Tahteavaldus_tervishoiuteenuse_osutamiseks_kudede_ja_elundi_siirdamine_JAH.xml",
                    BLOOD,
                    "8.0/CDA_Tahteavaldus_isikuandmete_tootlemiseks_KM_jah.xml")) {
                for (String mark : List.of("true", "1"))
                    for (String[] pair : new String[][] {
                        {decision("1", "", "false", ""), decision("1", "", mark, "")},
                        {decision("1", one, "false", ""), decision("1", one, mark, "")},
                        // The refusal has a code of its own, or none, or does not say to whom.
                        {decision("1", one, "false", ""), decision("2", one, mark, "")},
                        {decision("1", "", "false", ""), decision("", "", mark, "")},
                        {decision("1", one, "false", ""), decision("1", "", mark, "")}
                    })
                        for (String both : List.of(pair[0] + pair[1], pair[1] + pair[0])) {
                            Page page = render(entry, changed(file, "(?s)<entry .*</entry>", both));
                            assertTrue(page.rest().contains("Luba 1: " + WORDS), entry + " " + both + page.rest());
                            assertEquals(2, page.rest().split(Pattern.quote(WORDS), -1).length - 1, page.rest());
                        }
                // Only a refusal that was withdrawn leaves the consent as it is; any other in doubt may still hold.
                String until = "<effectiveTime><high value=\"20300830\"/></effectiveTime>";
                for (boolean withdrawn : new boolean[] {true, false})
                    for (String refusal : withdrawn ? withdrawn("1", one, "") : doubtful("1", one, ""))
                        for (String both : List.of(
                                decision("1", one, "false", until) + refusal,
                                refusal + decision("1", one, "false", until))) {
                            Page page = render(entry, changed(file, "(?s)<entry .*</entry>", both));
                            String where = entry + " " + both + page.rest();
                            int words = page.rest().split(Pattern.quote(WORDS), -1).length - 1;
                            assertEquals(withdrawn ? 1 : 2, words, where);
                            assertEquals(withdrawn, page.html().text().contains("30.08.2030"), where);
                        }
                // A consent in doubt is no refusal.
                String paused = decision("1", one, "false", "<statusCode code=\"held\"/>");
                Page beside = render(
                        entry, changed(file, "(?s)<entry .*</entry>", paused + decision("1", one, "false", until)));
                assertEquals(1, beside.rest().split(Pattern.quote(WORDS), -1).length - 1, beside.rest());
                // Decisions on two matters stand beside each other.
                for (String both : List.of(
                        decision("1", "", "false", "") + decision("2", "", "true", ""),
                        decision("1", one, "false", "") + decision("1", other, "true", ""),
                        decision("1", one, "false", "") + decision("1", one, "false", ""))) {
                    Page page = render(entry, changed(file, "(?s)<entry .*</entry>", both));
                    // Only the refusal itself has the words.
                    int refused = both.contains("\"true\"") ? 1 : 0;
                    assertEquals(
                            refused,
                            page.rest().split(Pattern.quote(WORDS), -1).length - 1,
                            entry + " " + both + page.rest());
                }
            }
        // Across the border: the country has no box with dates when it is refused too.
        String dates = "<effectiveTime><low value=\"20110322\"/></effectiveTime>";
        for (String entry : List.of("5.1/main.xsl", "6.0/main.xsl")) {
            String at = decision("64292-6", austria, "false", dates), fr = decision("64292-6", france, "false", dates);
            Page page = render(
                    entry,
                    changed(CONSENT, "(?s)<entry .*</entry>", at + fr + decision("64292-6", austria, "1", dates)));
            assertEquals(List.of("Riik: Austria " + WORDS, "Riik: Austria " + WORDS), decisions(page));
            assertEquals(1, page.page().split("Kehtivuse algus", -1).length - 1, page.page());
            assertTrue(page.page().contains("Riik: Prantsusmaa Kehtivuse algus"), page.page());
            // Whoever withdrew the refusal has given a consent.
            for (String gone : withdrawn("64292-6", austria, dates))
                for (String both : List.of(at + gone, gone + at)) {
                    page = render(entry, changed(CONSENT, "(?s)<entry .*</entry>", both));
                    assertEquals(List.of("Riik: Austria " + WORDS), decisions(page), both);
                    assertTrue(page.page().contains("Riik: Austria Kehtivuse algus: 22.03.2011"), page.page());
                    // From 7.0 on the refusal decides for all, as on the certificates of these versions.
                    isWithheldWhole(
                            render("8.0/main.xsl", changed(CONSENT, "(?s)<entry .*</entry>", both)), "cancelled");
                }
            // A refusal in doubt may still hold: its country has no consent, and another one keeps its own.
            for (String doubtful : doubtful("64292-6", austria, dates))
                for (String both : List.of(at + fr + doubtful, doubtful + fr + at)) {
                    page = render(entry, changed(CONSENT, "(?s)<entry .*</entry>", both));
                    assertEquals(List.of("Riik: Austria " + WORDS, "Riik: Austria " + WORDS), decisions(page), both);
                    assertFalse(page.page().contains("Riik: Austria Kehtivuse algus"), both + page.page());
                    assertTrue(page.page().contains("Riik: Prantsusmaa Kehtivuse algus"), both + page.page());
                }
        }
    }

    /**
     * A consent by its name alone and a refusal by its code alone may be for one country, and nobody can tell. Both are named, and a
     * country with a code and another name keeps its consent, as on the certificates.
     */
    @Test
    void anUnclearDecisionNamesItsCountryAndLeavesTheOthers() throws Exception {
        String dates = "<effectiveTime><low value=\"20110322\"/></effectiveTime>";
        String code = "<code code=\"AT\"/>",
                name = "<code displayName=\"Austria\"/>",
                both = "<code code=\"AT\" displayName=\"Austria\"/>";
        String others = decision("64292-6", "<code code=\"FR\" displayName=\"Prantsusmaa\"/>", "false", dates)
                + decision("64292-6", "<code code=\"IT\" displayName=\"Itaalia\"/>", "false", dates);
        for (String entry : List.of("4.0/main.xsl", "5.1/main.xsl", "6.0/main.xsl")) {
            for (String[] pair : new String[][] {
                {name, code, "Austria", "AT"},
                {code, both, "AT", "Austria"},
                {both, name.replace("Austria", " AUSTRIA\u00a0"), "Austria", "AUSTRIA"},
                {both, code.replace("AT", " at "), "Austria", "at"}
            })
                for (boolean first : new boolean[] {true, false}) {
                    String consent = decision("64292-6", pair[0], "false", dates),
                            refusal = decision("64292-6", pair[1], "true", dates);
                    Page page = render(
                            entry,
                            changed(
                                    CONSENT,
                                    "(?s)<entry .*</entry>",
                                    first ? consent + others + refusal : refusal + others + consent));
                    String where = entry + " " + pair[0] + pair[1] + page.page() + page.rest();
                    var lines = List.of("Riik: " + pair[2] + " " + WORDS, "Riik: " + pair[3] + " " + WORDS);
                    assertEquals(first ? lines : List.of(lines.get(1), lines.get(0)), said(page), where);
                    for (String country : List.of("Prantsusmaa", "Itaalia"))
                        assertTrue(page.page().contains("Riik: " + country + " Kehtivuse algus"), where);
                    // The text of the document, after the page, has them as it did.
                    assertFalse(page.page().matches("(?is).*Riik: (Austria|AT)?\\s*Kehtivuse.*"), where);
                }
            // A refusal by name beside a consent by code: the list knows that they are one country.
            for (String pair : List.of(
                    decision("64292-6", code, "false", dates) + others + decision("64292-6", name, "true", dates),
                    decision("64292-6", name, "true", dates) + others + decision("64292-6", code, "false", dates)))
                assertEquals(
                        Set.of("AT", "Austria"),
                        said(render(entry, changed(CONSENT, "(?s)<entry .*</entry>", pair))).stream()
                                .map(line -> line.replace("Riik: ", "").replace(" " + WORDS, ""))
                                .collect(java.util.stream.Collectors.toSet()),
                        entry);
            // A country without a name or a code: nobody can tell for which country the refusal is.
            Page page = render(
                    entry,
                    changed(
                            CONSENT,
                            "(?s)<entry .*</entry>",
                            others + decision("64292-6", "<code nullFlavor=\"UNK\"/>", "true", dates)));
            assertEquals(
                    List.of("Riik: Prantsusmaa " + WORDS, "Riik: Itaalia " + WORDS, "Otsus: " + WORDS),
                    said(page),
                    entry);
        }
    }

    /** A country named only in words that no consent has: nobody can tell which consent the refusal means (rule 30). */
    @Test
    void aRefusalForACountryThatNoConsentNamesLeavesNoConsent() throws Exception {
        String dates = "<effectiveTime><low value=\"20110322\"/></effectiveTime>";
        String consents = decision("64292-6", "<code code=\"FR\" displayName=\"Prantsusmaa\"/>", "false", dates)
                + decision("64292-6", "<code code=\"IT\" displayName=\"Itaalia\"/>", "false", dates);
        for (String entry : List.of("4.0/main.xsl", "5.1/main.xsl", "6.0/main.xsl")) {
            var refusals = new java.util.ArrayList<>(doubtful("64292-6", "<code displayName=\"Gallia\"/>", dates));
            refusals.add(decision("64292-6", "<code displayName=\"Gallia\"/>", "true", dates));
            refusals.add(decision("64292-6", "<code code=\" \" displayName=\"Gallia\"/>", "true", dates));
            for (String refusal : refusals)
                for (String all : List.of(consents + refusal, refusal + consents)) {
                    Page page = render(entry, changed(CONSENT, "(?s)<entry .*</entry>", all));
                    assertEquals(
                            Set.of(
                                    "Riik: Prantsusmaa (FR), alates 22.03.2011 " + WORDS,
                                    "Riik: Itaalia (IT), alates 22.03.2011 " + WORDS,
                                    "Riik: Gallia [Kood puudub] " + WORDS),
                            said(page).stream()
                                    // One of the refusals has no begin.
                                    .map(line -> line.replace("Gallia, alates 22.03.2011 ", "Gallia "))
                                    .collect(java.util.stream.Collectors.toSet()),
                            entry + " " + refusal);
                    assertFalse(page.page().contains("Kehtivuse algus"), entry + " " + refusal + page.page());
                }
            // A code, or a name that a consent has, says which one it is. Whoever withdrew the refusal has none.
            var others = new java.util.ArrayList<>(withdrawn("64292-6", "<code displayName=\"Gallia\"/>", dates));
            others.add(decision("64292-6", "<code code=\"DE\" displayName=\"Germany\"/>", "true", dates));
            others.add(decision("64292-6", "<code displayName=\"prantsusmaa \"/>", "true", dates));
            for (String other : others) {
                Page page = render(entry, changed(CONSENT, "(?s)<entry .*</entry>", consents + other));
                assertTrue(page.page().contains("Riik: Itaalia Kehtivuse algus"), entry + " " + other + page.page());
            }
            // A consent that is only prepared says which code the name has: that of a consent under another name.
            String prepared = decision(
                    "64292-6",
                    "<code code=\"FR\" displayName=\"Gallia\"/>",
                    "false",
                    "<statusCode code=\"new\"/>" + dates);
            Page open =
                    render(entry, changed(CONSENT, "(?s)<entry .*</entry>", consents + prepared + refusals.getLast()));
            assertTrue(said(open).contains("Riik: Prantsusmaa " + WORDS), entry + open.page());
            assertTrue(open.page().contains("Riik: Itaalia Kehtivuse algus"), entry + open.page());
            assertFalse(open.page().contains("Riik: Prantsusmaa Kehtivuse"), entry + open.page());
            // A consent for it is no refusal.
            Page page = render(
                    entry,
                    changed(
                            CONSENT,
                            "(?s)<entry .*</entry>",
                            consents + decision("64292-6", "<code displayName=\"Gallia\"/>", "false", dates)));
            assertEquals(List.of(), said(page), entry);
        }
    }

    /**
     * Which consents a refusal takes back when the entries name one country by several names or codes. Each entry is its decision,
     * code and name; then the names of the consents that have the words, with ! when the list of countries does not have theirs and + when it does not have that of the refusal, and
     * of those that keep their dates.
     */
    static final List<List<String>> REFUSED_COUNTRIES = List.of(
            // Another entry says which code the refused name has, whatever its own status.
            List.of("yes FR Prantsusmaa, yes AT Austria, yes FR France, no - France", "Prantsusmaa France", "Austria"),
            List.of("yes FR Prantsusmaa, yes AT Austria, new FR France, no - France", "Prantsusmaa", "Austria"),
            List.of("yes FR Prantsusmaa, yes AT Austria, cancelled FR France, no - France", "Prantsusmaa", "Austria"),
            List.of("yes AT Austria, new FR France, no - France", "", "Austria"),
            // Two codes for one name: it may be either.
            List.of(
                    "yes FR Prantsusmaa, yes XF Gallia, yes AT Austria, new FR France, new XF France, no - France",
                    "Prantsusmaa Gallia",
                    "Austria"),
            // The other way round: the refusal has a code, and its name has another one elsewhere.
            List.of("yes XF Gallia, yes AT Austria, new XF France, no FR France", "Gallia", "Austria"),
            // The code of the refusal has a second name, and that name has a second code.
            List.of(
                    "yes XF Gallia, yes AT Austria, new FR Prantsusmaa, new XF Prantsusmaa, no FR -",
                    "Gallia",
                    "Austria"),
            // The link goes over several entries.
            List.of(
                    "yes XF Gallia, yes AT Austria, new XF Prantsusmaa, new FR Prantsusmaa, new FR France, no - France",
                    "Gallia",
                    "Austria"),
            // The list joins the codes of two and three letters, the digits and the names of one country.
            List.of("yes FR Prantsusmaa, yes AT Austria, no FRA France, no - France", "Prantsusmaa", "Austria"),
            List.of("yes FR Prantsusmaa, yes AUT Austria, no FRA -", "Prantsusmaa", "Austria"),
            List.of("yes FRA Prantsusmaa, yes AT Austria, no 250 -", "Prantsusmaa", "Austria"),
            List.of("yes 250 Prantsusmaa, yes 040 Austria, no FR1 France", "Prantsusmaa", "Austria"),
            List.of("yes GB Suurbritannia, yes AT Austria, no 826 -", "Suurbritannia", "Austria"),
            List.of("yes FR Prantsusmaa, yes - France, yes AT Austria, no - France", "Prantsusmaa France", "Austria"),
            List.of("yes - Itaalia, yes - France, no - France", "France", "Itaalia"),
            // Names that are also usual, or were.
            List.of(
                    "yes GB Ühendkuningriik, yes - Suurbritannia, yes AT Austria, no - Suurbritannia",
                    "Ühendkuningriik Suurbritannia",
                    "Austria"),
            List.of("yes TR Türgi, yes - Türkiye, yes AT Austria, no - Türkiye", "Türgi Türkiye", "Austria"),
            List.of("yes - Turkey, yes AT Austria, no TUR Türkiye", "Turkey", "Austria"),
            List.of("yes MKD Põhja-Makedoonia, yes AT Austria, no - Makedoonia", "Põhja-Makedoonia", "Austria"),
            List.of("yes - Itaalia, no FR -", "", "Itaalia"),
            List.of("yes FR France, no AT Austria, no - Austria", "", "France"),
            // A code and a name of two countries say none.
            List.of("yes FR Austria, yes IT Itaalia, no DE -", "Austria!", "Itaalia"),
            List.of("yes FR Prantsusmaa, yes IT Itaalia, no DE Austria", "Prantsusmaa+ Itaalia+", ""),
            // A code that is given as unknown (?) says no country, but the name of another entry does.
            List.of("yes FR Prantsusmaa, yes AT Austria, no DE? Saksamaa", "Prantsusmaa+ Austria+", ""),
            // Also when a consent has the same code: the refusal does not say that it is for that one.
            List.of("yes FR Prantsusmaa, yes AT Austria, no FR? Prantsusmaa", "Prantsusmaa+ Austria+", ""),
            List.of("yes FR Prantsusmaa, yes AT Austria, no FR? -", "Prantsusmaa+ Austria+", ""),
            List.of("yes FR Prantsusmaa, yes AT Austria, new DE? France, no - France", "Prantsusmaa", "Austria"),
            List.of("yes FR? Prantsusmaa, yes AT Austria, no DE Saksamaa", "Prantsusmaa!", "Austria"),
            List.of("yes FR Prantsusmaa, yes FR? France, yes AT Austria, no - France", "Prantsusmaa France", "Austria"),
            // A country that the list does not have (!) may be the refused one, unless another entry has its code.
            List.of("yes XF Gallia, yes AT Austria, no FR France", "Gallia!", "Austria"),
            List.of("yes - Gallia, yes AT Austria, no FR France", "Gallia!", "Austria"),
            List.of("yes - Gallia, yes AT Austria, new IT Gallia, no FR France", "", "Gallia Austria"),
            List.of("yes AT Austria, yes - Gallia, yes - France, no - France", "France Gallia!", "Austria"),
            // A refusal for one may be for any, also when a consent has the same name: it may have another name for
            // another one.
            List.of("yes FR Prantsusmaa, yes AT Austria, no - Gallia", "Prantsusmaa+ Austria+", ""),
            List.of("yes FR Prantsusmaa, yes 040 Austria, no FR-75 Gallia", "Prantsusmaa+ Austria+", ""),
            List.of("yes FR Prantsusmaa, yes AT Austria, no FR1 -", "Prantsusmaa+ Austria+", ""),
            List.of("yes - Gallia, yes AT Austria, no - Gallia", "Gallia! Austria+", ""),
            List.of("yes - Gallia, yes FR Prantsusmaa, no - Gallia", "Gallia! Prantsusmaa+", ""),
            // An entry with its code, which the list has, says which one it is.
            List.of("yes - Gallia, yes AT Austria, new FR Gallia, no - Gallia", "Gallia", "Austria"),
            // Saint Martin is one island with two countries.
            List.of("yes SX -, yes MF -, yes AT Austria, no - Saint-Martin", "SX+ MF+ Austria+", ""),
            List.of("yes AT Austria, yes - Prantsusmaa, no MF Saint-Martin", "", "Austria Prantsusmaa"),
            // Codes that are not of ISO 3166-1, but usual.
            List.of("yes GB -, yes GR -, yes XK -, yes AT Austria, no UK -, no EL -, no XKX -", "GB GR XK", "Austria"),
            // Whoever withdrew the refusal has none.
            List.of(
                    "yes FR Prantsusmaa, yes AT Austria, yes FR France, gone - France",
                    "",
                    "Prantsusmaa Austria France"));

    static void refusedCountries(
            String where,
            java.util.function.Function<String, String> page,
            java.util.function.BinaryOperator<String> entry) {
        for (List<String> shape : REFUSED_COUNTRIES) {
            var entries = new java.util.ArrayList<String>();
            for (String one : shape.getFirst().split(", ")) {
                String[] said = one.split(" ");
                String code = "<code"
                        + (said[1].equals("-") ? "" : " code=\"" + said[1].replace("?", "") + "\"")
                        + (said[1].endsWith("?") ? " nullFlavor=\"UNK\"" : "")
                        + (said[2].equals("-") ? "" : " displayName=\"" + said[2] + "\"") + "/>";
                entries.add(entry.apply(said[0], code));
            }
            for (List<String> order : List.of(entries, entries.reversed())) {
                String text = page.apply(String.join("", order));
                for (String one : shape.get(1).split(" "))
                    if (!one.isEmpty()) {
                        String name = one.replaceAll("[!+]", "");
                        // An unknown country has its data and the message that its code is missing.
                        assertTrue(
                                one.equals(name)
                                        ? text.contains("Riik: " + name + " " + WORDS)
                                        : text.matches("(?s).*Riik: " + name
                                                + "( \\([^)]+\\))?, (alates )?\\d\\d\\.\\d\\d\\.\\d{4}[^\\[]*"
                                                + (one.endsWith("!") ? "\\[Kood puudub] " : "")
                                                + java.util.regex.Pattern.quote(WORDS) + ".*"),
                                where + " " + shape + text);
                        assertFalse(text.contains("Riik: " + name + " Kehtivuse"), where + " " + shape + text);
                    }
                for (String name : shape.get(2).split(" "))
                    if (!name.isEmpty())
                        assertTrue(text.contains("Riik: " + name + " Kehtivuse algus"), where + " " + shape + text);
            }
        }
    }

    static String statusOf(String decision) {
        return switch (decision) {
            case "new" -> "<statusCode code=\"new\"/>";
            case "cancelled", "gone" -> "<statusCode code=\"cancelled\"/>";
            default -> "<statusCode code=\"completed\"/>";
        };
    }

    /** One country can have several names and codes in a document: a refusal takes back every consent that may be for it. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.1", "6.0"})
    void aRefusalIsForItsCountryUnderAnyNameOrCode(String version) {
        refusedCountries(
                version,
                entries -> {
                    try {
                        return render(version + "/main.xsl", changed(CONSENT, "(?s)<entry .*</entry>", entries))
                                .page();
                    } catch (Exception e) {
                        throw new IllegalStateException(e);
                    }
                },
                (decision, code) -> decision(
                        "64292-6",
                        code,
                        List.of("no", "gone").contains(decision) ? "true" : "false",
                        statusOf(decision) + "<effectiveTime><low value=\"20110322\"/></effectiveTime>"));
    }

    /** The letters of a code make no country when it is of another code system; the name beside it still can. */
    @Test
    void aCodeOfAnotherCodeSystemIsNoCountry() throws Exception {
        String dates = "<effectiveTime><low value=\"20110322\"/></effectiveTime>";
        String kept = " Kehtivuse algus", unknown = ", alates 22.03.2011 [Kood puudub] " + WORDS;
        for (String[] one : new String[][] {
            {"code=\"IT\" codeSystem=\"1.2.3\"", "Riik: IT" + unknown},
            {"code=\"IT\" codeSystem=\"1.2.3\" displayName=\"Gallia\"", "Riik: Gallia (IT)" + unknown},
            // Its letters are not trusted, but they contradict the name: nobody can tell.
            {"code=\"DE\" codeSystem=\"1.2.3\" displayName=\"Itaalia\"", "Riik: Itaalia (DE)" + unknown},
            {"code=\"XF\" codeSystem=\"1.2.3\" displayName=\"Itaalia\"", "Riik: Itaalia" + kept},
            {"code=\"IT\" codeSystem=\"1.2.3\" displayName=\"Itaalia\"", "Riik: Itaalia" + kept},
            {"code=\"IT\" codeSystem=\"1.0.3166.1.2.2\" displayName=\"Itaalia\"", "Riik: Itaalia" + kept},
            {"code=\"IT\" codeSystem=\"urn:iso:std:iso:3166\" displayName=\"Itaalia\"", "Riik: Itaalia" + kept},
            {
                "code=\"IT\" codeSystem=\"1.2.3\" codeSystemName=\"Riikide ja territooriumide klassifikaator\" displayName=\"Itaalia\"",
                "Riik: Itaalia" + kept
            }
        }) {
            Page page = render(
                    "4.0/main.xsl",
                    changed(
                            CONSENT,
                            "(?s)<entry .*</entry>",
                            decision("64292-6", "<code " + one[0] + "/>", "false", dates)
                                    + decision("64292-6", "<code code=\"FR\"/>", "true", dates)));
            assertTrue(page.page().contains(one[1]), one[0] + page.page());
        }
    }

    /** A refusal whose code and name are two countries, in any code system, or that has a participant without a country, may be for any. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.1", "6.0"})
    void aRefusalThatDoesNotSayItsCountryLeavesNoConsent(String version) throws Exception {
        String dates = "<effectiveTime><low value=\"20110322\"/></effectiveTime>";
        String consent = decision("64292-6", "<code code=\"FR\" displayName=\"Prantsusmaa\"/>", "false", dates);
        String germany = "<code code=\"DE\" displayName=\"Saksamaa\"/>";
        String second =
                "</participantRole></participant><participant typeCode=\"PRCP\"><participantRole classCode=\"SDLOC\">";
        for (String party : List.of(
                "<code code=\"FR\" codeSystem=\"1.2.3\" displayName=\"Itaalia\"/>",
                germany + second + "<code nullFlavor=\"UNK\"/>",
                germany + second,
                "<code code=\" \"/>" + second + germany)) {
            Page page = render(
                    version + "/main.xsl",
                    changed(CONSENT, "(?s)<entry .*</entry>", consent + decision("64292-6", party, "true", dates)));
            assertTrue(page.page().contains("Riik: Prantsusmaa "), party + page.page());
            assertFalse(page.page().contains("Kehtivuse algus"), party + page.page());
        }
        // Two countries that are known leave the others.
        Page page = render(
                version + "/main.xsl",
                changed(
                        CONSENT,
                        "(?s)<entry .*</entry>",
                        consent + decision("64292-6", germany + second + "<code code=\"IT\"/>", "true", dates)));
        assertTrue(page.page().contains("Riik: Prantsusmaa Kehtivuse algus"), page.page());
    }

    /** The dates of a withheld consent stand on its line: a dash between two, and a word before one alone, so that nobody takes an end for a beginning. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.1", "6.0"})
    void theDatesOfAWithheldConsentStandOnItsLine(String version) throws Exception {
        String low = "<low value=\"20110322\"/>", high = "<high value=\"20250401\"/>";
        for (String[] one : new String[][] {
            {low + high, ", 22.03.2011 – 01.04.2025 "},
            {low, ", alates 22.03.2011 "},
            {high, ", kuni 01.04.2025 "},
            {"", " "}
        }) {
            Page page = render(
                    version + "/main.xsl",
                    changed(
                            CONSENT,
                            "(?s)<entry .*</entry>",
                            decision(
                                            "64292-6",
                                            "<code code=\"FR\" displayName=\"Prantsusmaa\"/>",
                                            "false",
                                            one[0].isEmpty() ? "" : "<effectiveTime>" + one[0] + "</effectiveTime>")
                                    + decision("64292-6", "<code displayName=\"Gallia\"/>", "true", "")));
            assertTrue(page.page().contains("Riik: Prantsusmaa (FR)" + one[1] + WORDS), one[0] + page.page());
        }
    }

    /** The word before one date is in the language of the document; an unreadable beginning stands like a missing one. */
    @Test
    void theWordBeforeOneDateFollowsTheLanguage() throws Exception {
        for (String[] one : new String[][] {
            {"EST", "<low value=\"20110322\"/>", "alates 22.03.2011 "},
            {"ENG", "<low value=\"20110322\"/>", "from 22.03.2011 "},
            {"ENG", "<high value=\"20250401\"/>", "until 01.04.2025 "},
            {"RUS", "<low value=\"20110322\"/>", "с 22.03.2011 "},
            {"RUS", "<high value=\"20250401\"/>", "до 01.04.2025 "},
            {"EST", "<low value=\"abc\"/><high value=\"20250401\"/>", "kuni 01.04.2025 "}
        }) {
            String cda = changed(
                    CONSENT,
                    "(?s)<entry .*</entry>",
                    decision(
                                    "64292-6",
                                    "<code code=\"FR\" displayName=\"Prantsusmaa\"/>",
                                    "false",
                                    "<effectiveTime>" + one[1] + "</effectiveTime>")
                            + decision("64292-6", "<code displayName=\"Gallia\"/>", "true", ""));
            String page = render(
                            "4.0/main.xsl",
                            cda.replaceFirst("<languageCode [^>]*/>", "<languageCode code=\"" + one[0] + "\"/>"))
                    .page();
            assertTrue(page.contains("Riik: Prantsusmaa (FR), " + one[2] + "["), one[0] + one[1] + page);
        }
    }

    /** Nothing speaks against a consent for a country that the list does not have: it stays, and a line names its country. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.1", "6.0", "7.0", "9.0"})
    void aConsentForAnUnknownCountryStandsWithTheMessage(String version) throws Exception {
        String dates = "<effectiveTime><low value=\"20110322\"/></effectiveTime>";
        String known = decision("64292-6", "<code code=\"FR\" displayName=\"Prantsusmaa\"/>", "false", dates);
        for (String[] one : new String[][] {
            {"<code code=\"XF\" displayName=\"Gallia\"/>", "Riik: Gallia (XF) [Kood puudub]"},
            {"<code displayName=\"Gallia\"/>", "Riik: Gallia [Kood puudub]"},
            {"<code code=\"XF\"/>", "Riik: XF [Kood puudub]"},
            {"<code code=\"250\" displayName=\"Prantsusmaa\"/>", null},
            {"<code displayName=\"Itaalia\"/>", null}
        }) {
            Page page = render(
                    version + "/main.xsl",
                    changed(CONSENT, "(?s)<entry .*</entry>", known + decision("64292-6", one[0], "false", dates)));
            String where = version + one[0] + page.page();
            assertFalse(page.page().contains(WORDS), where);
            if (one[1] == null) assertFalse(page.page().contains("Kood puudub"), where);
            else assertEquals(2, page.page().split(java.util.regex.Pattern.quote(one[1]), -1).length, where);
        }
    }

    /** A consent that is not in force yet, or of which nobody knows whether it is, is neither denied nor cancelled. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.1", "8.0", "9.0"})
    void aConsentThatIsNotInForceIsNotCalledDenied(String version) throws Exception {
        String dates = "<effectiveTime><low value=\"20110322\"/></effectiveTime>";
        String written = "Tekst: " + DENIED.substring(DENIED.indexOf("Tekst on"));
        for (String status : List.of("code=\"new\"", "code=\"kehtib\"", "nullFlavor=\"UNK\"", "code=\"cancelled\"")) {
            String consent = decision(
                    "64292-6",
                    "<code code=\"IT\" displayName=\"Itaalia\"/>",
                    "false",
                    "<statusCode " + status + "/>" + dates);
            String page = render(version + "/main.xsl", changed(CONSENT, "(?s)<entry .*</entry>", consent))
                    .html()
                    .body()
                    .text();
            boolean denied = status.contains("cancelled");
            assertEquals(denied, page.contains("Tekst: " + DENIED), status + page);
            assertEquals(!denied, page.contains(written), status + page);
        }
    }

    /** The same holds for what the document knows nothing of. */
    @ParameterizedTest
    @ValueSource(strings = {"5.1", "9.0"})
    void theTextOfAnUnknownEntryIsNotCalledDenied(String version) throws Exception {
        for (String mark : List.of("nullFlavor=\"UNK\"", "negationInd=\"true\"")) {
            String page = render(
                            version + "/main.xsl",
                            changed(BIRTH, "(<entry\\b[^>]*>\\s*<(?:observation|act|procedure)\\b)", "$1 " + mark))
                    .html()
                    .body()
                    .text();
            assertTrue(
                    page.contains("Tekst: " + DENIED.substring(DENIED.indexOf("Tekst on"))) == mark.startsWith("null"),
                    page);
            assertEquals(mark.startsWith("neg"), page.contains(DENIED), page);
        }
    }

    /** A character that does not show makes no other country of a code. */
    @Test
    void aCodeCountsWithoutWhatDoesNotShow() throws Exception {
        String dates = "<effectiveTime><low value=\"20110322\"/></effectiveTime>";
        String italy = decision("64292-6", "<code code=\"IT\" displayName=\"Itaalia\"/>", "false", dates);
        for (String entry : List.of("4.0/main.xsl", "5.1/main.xsl", "6.0/main.xsl"))
            for (String code : List.of("FR\u200b", "\u00a0fr", "F\u00adR")) {
                String france = "<code code=\"" + code + "\" displayName=\"France\"/>";
                String plain = "<code code=\"FR\" displayName=\"Prantsusmaa\"/>";
                for (String all : List.of(
                        decision("64292-6", plain, "false", dates) + decision("64292-6", france, "true", dates),
                        decision("64292-6", france, "false", dates) + decision("64292-6", plain, "true", dates))) {
                    Page page = render(entry, changed(CONSENT, "(?s)<entry .*</entry>", all + italy));
                    assertEquals(
                            Set.of("Riik: Prantsusmaa " + WORDS, "Riik: France " + WORDS),
                            Set.copyOf(said(page)),
                            entry + " " + code);
                    assertTrue(page.page().contains("Riik: Itaalia Kehtivuse algus"), entry + page.page());
                }
            }
        // Nothing but such a character is no code: the name says the country, and Italy is another one.
        Page page = render(
                "5.1/main.xsl",
                changed(
                        CONSENT,
                        "(?s)<entry .*</entry>",
                        italy + decision("64292-6", "<code code=\"\u200b\" displayName=\"France\"/>", "true", dates)));
        assertTrue(page.page().contains("Riik: Itaalia Kehtivuse algus"), page.page());
    }

    /** The other way round only the consent that is named in words alone has the words (rule 30). */
    @Test
    void aConsentNamedInWordsDoesNotStandBesideACodeThatMayBeItsCountry() throws Exception {
        String dates = "<effectiveTime><low value=\"20110322\"/></effectiveTime>";
        String france = "<code displayName=\"France\"/>", code = "<code code=\"FR\" displayName=\"Prantsusmaa\"/>";
        String consents = decision("64292-6", france, "false", dates)
                + decision("64292-6", "<code code=\"IT\" displayName=\"Itaalia\"/>", "false", dates);
        for (String entry : List.of("4.0/main.xsl", "5.1/main.xsl", "6.0/main.xsl")) {
            var refusals = new java.util.ArrayList<>(doubtful("64292-6", code, dates));
            refusals.add(decision("64292-6", code, "true", dates));
            // A third entry that says which country it is does not help when that is the refused one.
            refusals.add(decision("64292-6", code, "true", dates)
                    + decision("64292-6", "<code code=\"fr\" displayName=\"France\"/>", "false", dates));
            // Nor does a code that the list does not have: the name decides.
            refusals.add(decision("64292-6", code, "true", dates)
                    + decision("64292-6", "<code code=\"XF\" displayName=\"france \"/>", "false", dates));
            for (String refusal : refusals)
                for (String all : List.of(consents + refusal, refusal + consents)) {
                    Page page = render(entry, changed(CONSENT, "(?s)<entry .*</entry>", all));
                    assertTrue(said(page).contains("Riik: France " + WORDS), entry + " " + refusal + page.page());
                    assertFalse(page.page().contains("Riik: France Kehtivuse"), entry + " " + refusal + page.page());
                    assertTrue(page.page().contains("Riik: Itaalia Kehtivuse algus"), entry + refusal + page.page());
                }
            // The refusal was withdrawn: it stays.
            var others = new java.util.ArrayList<>(withdrawn("64292-6", code, dates));
            others.add(decision("64292-6", code, "false", dates));
            for (String other : others) {
                Page page = render(entry, changed(CONSENT, "(?s)<entry .*</entry>", consents + other));
                assertTrue(page.page().contains("Riik: France Kehtivuse algus"), entry + " " + other + page.page());
            }
        }
    }

    private static List<String> said(Page page) {
        return page.html().select("td:not(:has(td)), li").eachText().stream()
                .filter(text -> text.matches("(?s)(Riik|Otsus): .*\\Q" + WORDS + "\\E"))
                .toList();
    }

    private static List<String> withdrawn(String code, String party, String more) {
        return Stream.of("cancelled", "nullified", "obsolete", "\u00a0Cancelled ")
                .map(status -> decision(code, party, "true", "<statusCode code=\"" + status + "\"/>" + more))
                .toList();
    }

    /** Refusals that nobody withdrew, although they are not clear. */
    private static List<String> doubtful(String code, String party, String more) {
        String refusal = decision(code, party, "true", more);
        var ways = new java.util.ArrayList<>(List.of(
                decision(code, party, "ehk", more),
                refusal.replace(" negationInd=\"true\"", ""),
                refusal.replace(" negationInd", " nullFlavor=\"UNK\" negationInd"),
                refusal.replace("\"EVN\"", "\"INT\""),
                decision(code, party, "true", "<effectiveTime><high value=\"20271502\"/></effectiveTime>"),
                decision(code, party, "true", "<effectiveTime><high nullFlavor=\"UNK\"/></effectiveTime>"),
                decision(code, party, "true", "<statusCode code=\"cancelled\"/><statusCode code=\"active\"/>" + more),
                // What is cancelled below it does not withdraw the refusal itself.
                decision(
                        code,
                        party,
                        "true",
                        more + "<entryRelationship><observation><statusCode code=\"cancelled\"/></observation>"
                                + "</entryRelationship>")));
        for (String unknown : List.of(
                "<statusCode nullFlavor=\"UNK\"/>",
                "<statusCode>cancelled</statusCode>",
                "<statusCode code=\"cancelled\"/><statusCode nullFlavor=\"UNK\"/>"))
            ways.add(decision(code, party, "true", unknown + more));
        for (String status : List.of("aborted", "held", "suspended", "new", "kehtib"))
            ways.add(decision(code, party, "true", "<statusCode code=\"" + status + "\"/>" + more));
        return ways;
    }

    /** The page has only the text that stands in a paragraph itself: without its inner parts a no can be a yes. */
    @Test
    void theTextOfAConsentIsNeverCut() throws Exception {
        String said = "AAA <content styleCode=\"Bold\">EI</content> LUBA";
        String text = "<text><paragraph><content>" + said + "</content></paragraph>"
                + "<paragraph>Lahtine lause</paragraph></text>";
        String cut = changed(CONSENT, "(?s)<text>.*?</text>", text);
        for (String version : List.of("4.0", "5.1", "6.0", "7.0", "8.0", "9.0"))
            for (String xml : List.of(cut, cut.replaceFirst("completed(\"/>)", "cancelled$1"))) {
                Page page = render(version + "/main.xsl", xml);
                String shown = page.page();
                assertTrue(shown.contains("AAA EI LUBA Lahtine lause"), shown);
                assertFalse(page.html().text().contains("AAA LUBA"), shown);
                assertTrue(shown.contains("Riik: Itaalia Kehtivuse algus"), shown);
                if (xml.equals(cut)) assertEquals("", page.rest());
            }
        // The oldest pages have no layout for it, so the text stands in the list.
        Page page = render("3.0/main.xsl", cut);
        assertTrue(page.rest().contains("AAA EI LUBA"), page.rest());
        // A text that the page has as a whole stays as published.
        page = render("8.0/main.xsl", sample(CONSENT));
        assertEquals(2, page.page().split("Annan nõusoleku", -1).length - 1);
        assertFalse(page.html().text().contains(" | "), page.page());
    }

    /** A procedure or a medicine has no value: its name alone reads as done or given, whatever the reason it is not known. */
    @ParameterizedTest
    @ValueSource(strings = {"NA", "NI", "UNK"})
    void workThatIsNotKnownIsNotDone(String reason) throws Exception {
        String procedure = "<procedure classCode=\"PROC\" moodCode=\"EVN\" nullFlavor=\"" + reason
                + "\"><code code=\"1\" displayName=\"Toiming 7\"/></procedure>";
        String medicine = "<substanceAdministration classCode=\"SBADM\" moodCode=\"EVN\" nullFlavor=\"" + reason
                + "\"><code code=\"1\" displayName=\"Ravim 7\"/></substanceAdministration>";
        for (String version : List.of("3.0", "6.0", "9.0")) {
            Page page = render(version + "/main.xsl", with("PROC", "Toimingud", "", procedure, medicine));
            assertEquals("Toiming 7: " + WORDS, page.item("Toiming 7"));
            assertEquals("Ravim 7: " + WORDS, page.item("Ravim 7"));
            assertFalse(page.page().contains("Toiming 7"), page.page());
            // An empty one says that there is no data, and nothing that could be taken for done.
            String empty = procedure.replaceAll("<code [^>]*/>", "<id nullFlavor=\"NI\"/><code nullFlavor=\"NI\"/>");
            if (!reason.equals("UNK"))
                assertEquals(
                        0,
                        render(version + "/main.xsl", with("PROC", "Toimingud", "Andmed puuduvad", empty))
                                .parts());
        }
    }

    /** Several wills in one document: the end of the document is that of the first one without an end of its own. */
    @Test
    void theEndOfTheDocumentIsNotLostBehindAnother() throws Exception {
        String own = "<effectiveTime><high value=\"20300101\"/></effectiveTime>";
        for (String both : List.of(
                decision("1", "", "false", own) + decision("2", "", "false", ""),
                decision("2", "", "false", "") + decision("1", "", "false", own))) {
            Page page = render("8.0/main.xsl", changed(BLOOD, "(?s)<entry .*</entry>", both));
            assertTrue(page.rest().contains("Otsus: kehtiv kuni 30.08.2025"), page.rest());
        }
    }

    /** The side of a tooth stands beside a surface in the same way, and is none. */
    @Test
    void anotherQualifierOfAToothIsNoSurface() throws Exception {
        String surface = "<value code=\"1\" codeSystem=\"1.3.6.1.4.1.28284.6.2.1.220.1\"/>";
        String side = "<value code=\"7771000\" codeSystem=\"2.16.840.1.113883.6.96\" displayName=\"Vasak pool\"/>";
        for (String order :
                List.of(surface + "</qualifier><qualifier>" + side, side + "</qualifier><qualifier>" + surface)) {
            String site = "<targetSiteCode code=\"17\"><qualifier>" + order + "</qualifier></targetSiteCode>";
            String rest = render("8.0/main.xsl", with("X", "Hambad", "", observation("", "K", "Kaaries", site)))
                    .rest();
            assertTrue(rest.contains("17, pind 1"), rest);
            assertTrue(rest.contains("Vasak pool"), rest);
            assertFalse(rest.contains("7771000"), rest);
        }
    }

    /** Up to 6.1 the decision stands directly above the whole text of a refusal; the page alone would leave out most of it. */
    @Test
    void aRefusalHasItsWholeTextBelowTheDecision() throws Exception {
        String text =
                "<text><paragraph><caption>Ainult pealkiri</caption></paragraph><paragraph><caption>Pealkiri</caption><content>Esimene lause</content> <content>Teine lause</content></paragraph>"
                        + "<table><thead><tr><th>Riik</th><th>Algus</th></tr></thead><tbody><tr><td>Austria</td><td>täna</td></tr></tbody></table>lahtine sõna</text>";
        String xml = changed(REFUSAL, "(?s)<text>.*?</text>", text);
        String whole =
                "Otsus: keeldumine Ainult pealkiri Pealkiri | Esimene lause Teine lause Riik | Algus Austria | täna lahtine sõna";
        for (String version : List.of("4.0", "5.0", "5.1", "5.2", "6.0")) {
            Page page = render(version + "/main.xsl", xml);
            assertTrue(page.page().contains(whole), page.page());
            assertEquals("", page.rest());
        }
        for (String version : List.of("2.0", "3.0")) {
            Page page = render(version + "/main.xsl", xml);
            assertTrue(page.rest().contains(whole), page.rest());
        }
        for (String version : List.of("7.0", "8.0", "9.0"))
            assertFalse(render(version + "/main.xsl", xml).html().text().contains("lause"));
        // The end stands beside the decision, above the text too.
        String until = render(
                        "5.1/main.xsl",
                        changed(
                                REFUSAL,
                                "(<act [^>]*>)",
                                "$1<effectiveTime><high value=\"20300101\"/></effectiveTime>"))
                .page();
        assertTrue(
                until.matches(
                        "(?s).*Otsus: keeldumine \\(kehtiv kuni 01\\.01\\.2030\\) .*Siia tuleb nõusoleku tekst.*"),
                until);
    }

    /** The day on which it ends is the end of the time of the document, which the page does not show. */
    @Test
    void aWillSaysUntilWhenItHolds() throws Exception {
        assertTrue(render("8.0/main.xsl", sample(BLOOD)).rest().contains("antud Otsus: kehtiv kuni 30.08.2025"));
        String high = "<high value=\"20250830\"/>";
        assertTrue(render("8.0/main.xsl", changed(BLOOD, high, "<high value=\"20110830\"/>"))
                .rest()
                .contains("antud Otsus: kehtis kuni 30.08.2011"));
        for (String unread : List.of("<high value=\"20251530\"/>", "<high nullFlavor=\"UNK\"/>")) {
            Page page = render("8.0/main.xsl", changed(BLOOD, high, unread));
            assertEquals("Vere ja verekomponentide ülekanne: " + WORDS, page.item("Vere ja"));
            assertFalse(page.rest().contains("Otsus:"), page.rest());
        }
        for (String none : List.of("", "<high nullFlavor=\"PINF\"/>"))
            assertFalse(
                    render("8.0/main.xsl", changed(BLOOD, high, none)).rest().contains("Otsus:"));
        // A refusal has no end: the line would read as a consent that holds.
        assertFalse(render("8.0/main.xsl", changed(BLOOD, "negationInd=\"false\"", "negationInd=\"true\""))
                .rest()
                .contains("Otsus:"));
    }

    /** Planned work that was stopped did not take place, whatever it is. A medicine that was stopped was taken. */
    @ParameterizedTest
    @ValueSource(strings = {"procedure", "supply", "observation", "act", "encounter"})
    void aStoppedPlanIsNoFact(String kind) throws Exception {
        String statement =
                "<" + kind + " moodCode=\"%s\"><code code=\"X\" displayName=\"Näidistöö\"/><statusCode code=\"%s\"/></"
                        + kind + ">";
        for (String mood : List.of("RQO", "INT", "APT", "ARQ", "PRP", "PRMS"))
            for (String status : List.of("aborted", "held")) {
                Page page = render("8.0/main.xsl", with("X", "Muu", "", statement.formatted(mood, status)));
                assertEquals("Näidistöö: " + WORDS, page.item("Näidistöö"), mood + " " + status);
            }
        Page page = render("8.0/main.xsl", with("X", "Muu", "", statement.formatted("EVN", "aborted")));
        assertFalse(page.item("Näidistöö").contains(WORDS), page.rest());
        String medicine =
                "<substanceAdministration moodCode=\"RQO\"><statusCode code=\"aborted\"/><consumable><manufacturedProduct>"
                        + "<manufacturedLabeledDrug><code code=\"R\" displayName=\"Näidisravim\"/></manufacturedLabeledDrug></manufacturedProduct>"
                        + "</consumable></substanceAdministration>";
        page = render("8.0/main.xsl", with("X", "Muu", "", medicine));
        assertTrue(page.rest().contains("Näidisravim"), page.rest());
        assertFalse(page.rest().contains("Näidisravim: " + WORDS), page.rest());
    }

    /** A tooth and its surfaces are one fact: none is left out because its digit stands somewhere above. */
    @Test
    void theSurfacesOfAToothAreAllThere() throws Exception {
        String surface = "<qualifier><value code=\"%s\" codeSystem=\"1.3.6.1.4.1.28284.6.2.1.220.1\"%s/></qualifier>";
        String site = "<targetSiteCode code=\"35\" displayName=\"35\">%s</targetSiteCode>";
        java.util.function.Function<String, String> rest = surfaces -> {
            try {
                return render(
                                "8.0/main.xsl",
                                with(
                                        "X",
                                        "Hambad",
                                        "",
                                        observation("", "K", "Kaaries 1 2 3 35", site.formatted(surfaces))))
                        .rest();
            } catch (Exception e) {
                throw new IllegalStateException(e);
            }
        };
        String three = surface.formatted("1", " displayName=\"1\"")
                + surface.formatted("2", "")
                + surface.formatted("3", " displayName=\"3\"");
        assertTrue(rest.apply(three).contains("Koht: 35, pinnad 1, 2, 3"), rest.apply(three));
        assertTrue(rest.apply(surface.formatted("4", "")).contains("Koht: 35, pind 4"));
        String unknown = surface.formatted("5", "")
                + "<qualifier><value nullFlavor=\"UNK\" codeSystem=\"1.3.6.1.4.1.28284.6.2.1.220.1\"/></qualifier>";
        assertTrue(rest.apply(unknown).contains("Koht: 35, pinnad 5, " + NONE), rest.apply(unknown));
    }

    /** A remark on the page that names the medicine does not say that the patient is allergic to it. */
    @Test
    void anAllergyIsNeverLeftOutForItsWords() throws Exception {
        String remark = "Saab ravi: penitsilliin 7 päeva. Raske anafülaksia riskist teavitatud.";
        String xml = with(
                        "ALLERGIAD",
                        "Allergiad",
                        "<list><item>Allergia: penitsilliin</item><item>Allergia: arahhis</item><item>Raskusaste: anafülaksia</item></list>"
                                + "<paragraph>penitsilliin</paragraph>")
                .replace("Kabuste kirjeldus", remark);
        Page page = render("8.0/main.xsl", xml);
        assertTrue(page.page().contains(remark), page.page());
        assertTrue(
                page.rest().contains("Allergia: penitsilliin Allergia: arahhis Raskusaste: anafülaksia penitsilliin"),
                page.rest());
        // Data of the section itself do say it, but not those of another entry, nor without the no.
        String allergy = observation("", "A", "Allergia", "<value code=\"P\" displayName=\"penitsilliin\"/>");
        String table = "<table><tbody><tr><td>Allergia</td><td>%s</td></tr></tbody></table>";
        page = render("8.0/main.xsl", with("ALLERGIAD", "Allergiad", table.formatted("penitsilliin"), allergy));
        assertFalse(page.rest("Allergiad").contains("Tekst"), page.rest());
        for (String line : List.of("ei ole penitsilliin", "arahhis", "penitsilliin; arahhis")) {
            page = render("8.0/main.xsl", with("ALLERGIAD", "Allergiad", table.formatted(line), allergy));
            assertTrue(page.rest().contains("Allergia | " + line), page.rest());
        }
        String other = observation("", "B", "Kaebus", "<value code=\"K\" displayName=\"penitsilliin\"/>");
        page = render("8.0/main.xsl", with("ALLERGIAD", "Allergiad", table.formatted("penitsilliin"), other));
        assertTrue(page.rest().contains("Allergia | penitsilliin"), page.rest());
    }

    /** The medicine of one allergy with the severity of another is what no entry says. */
    @Test
    void aLineOfTheTextIsComparedWithOneEntry() throws Exception {
        String severity = "<entryRelationship>"
                + observation("", "R", "Raskusaste", "<value code=\"S\" displayName=\"%s\"/>") + "</entryRelationship>";
        String
                mild =
                        observation(
                                "",
                                "A",
                                "Allergia",
                                "<value code=\"P\" displayName=\"penitsilliin\"/>" + severity.formatted("kerge köha")),
                grave =
                        observation(
                                "",
                                "A",
                                "Allergia",
                                "<value code=\"Q\" displayName=\"arahhis\"/>" + severity.formatted("anafülaksia"));
        String text = "<list><item>%s</item></list>";
        Page page = render("8.0/main.xsl", with("X", "Lisa", text.formatted("penitsilliin; kerge köha"), mild, grave));
        assertFalse(page.rest("Lisa").contains("Tekst"), page.rest("Lisa"));
        page = render("8.0/main.xsl", with("X", "Lisa", text.formatted("penitsilliin; anafülaksia"), mild, grave));
        assertTrue(page.rest("Lisa").endsWith("Tekst penitsilliin; anafülaksia"), page.rest("Lisa"));
        // What denies something does not say what: it needs its name.
        String smoking = observation("", "S", "Suitsetamine", "<value code=\"N\" displayName=\"ei ole kunagi\"/>");
        page = render("8.0/main.xsl", with("X", "Lisa", text.formatted("ei ole kunagi"), smoking));
        assertTrue(page.rest("Lisa").endsWith("Tekst ei ole kunagi"), page.rest("Lisa"));
        page = render("8.0/main.xsl", with("X", "Lisa", text.formatted("Suitsetamine: ei ole kunagi"), smoking));
        assertFalse(page.rest("Lisa").contains("Tekst"), page.rest("Lisa"));
    }

    /** One line that is missing brings the whole table, with its headings. */
    @Test
    void aTableOfTheTextStandsAsAWhole() throws Exception {
        String table =
                "<table><caption>Uuringud</caption><thead><tr><th>Küsimus</th><th>Vastus</th></tr></thead><tbody>"
                        + "<tr><th>Kas suitsetab</th><td>Ei</td></tr><tr><th>Kaal</th><td>4500 g</td></tr></tbody></table>"
                        + "<list><item><caption>Liikumine</caption>Jah</item></list>";
        Page page = render(
                "8.0/main.xsl",
                with("X", "Küsitlus", table, observation("", "K", "Kaal", "<value value=\"4500\" unit=\"g\"/>")));
        assertTrue(
                page.rest().contains("Uuringud Küsimus | Vastus Kas suitsetab | Ei Kaal | 4500 g Liikumine | Jah"),
                page.rest());
    }

    /** A number, or a no, says nothing without its question. */
    @Test
    void aShortPartOfTheTextNeedsItsName() throws Exception {
        String weight = observation("", "K", "Kaal", "<value value=\"4500\" unit=\"g\"/>");
        Page page = render("8.0/main.xsl", with("X", "Lisa", "<list><item>Kaal: 4500 g</item></list>", weight));
        assertFalse(page.rest("Lisa").contains("Tekst"), page.rest());
        for (String line : List.of("7 g", "g", "51 cm")) {
            page = render("8.0/main.xsl", with("X", "Lisa", "<list><item>" + line + "</item></list>", weight));
            assertTrue(page.rest().endsWith("Tekst " + line), page.rest());
        }
        String snores = observation("negationInd=\"true\"", "SNOR", "Vali norskamine", "");
        page = render("8.0/main.xsl", with("X", "Lisa", "<list><item>Vali norskamine: Ei</item></list>", snores));
        assertTrue(page.rest().endsWith("Lisa Vali norskamine: Ei"), page.rest());
        page = render("8.0/main.xsl", with("X", "Lisa", "<list><item>Suitsetamine: Ei</item></list>", snores));
        assertTrue(page.rest().endsWith("Tekst Suitsetamine: Ei"), page.rest());
    }

    @Test
    void theListGivesADeniedAnswerWithItsNo() throws Exception {
        for (String xml : List.of(
                sample(AIDS),
                sample(AIDS)
                        .replaceAll(
                                "1\\.3\\.6\\.1\\.4\\.1\\.28284\\.6\\.1\\.1\\.1\\d\\d",
                                "1.3.6.1.4.1.28284.6.1.1.999"))) {
            Page page = render("6.0/main.xsl", xml);
            assertTrue(
                    page.rest().contains("Vastsündinu saab praegu/sai spetsiifilist profülaktikat: Ei"), page.rest());
            assertTrue(
                    page.rest().contains("Ema toidab/toitis vastsündinut rinnaga: Ei; Bioloogiline ema"), page.rest());
        }
    }

    @ParameterizedTest
    @CsvSource({
        "observation, SNOR", "observation, TIRED", "observation, BRHALTS", "observation, VMR",
        "observation, REACH_CECUM", "observation, 163151002", "observation, 251333000", "observation, 228366006",
        "observation, 432415000", "observation, 762988003", "act, 168395004", "act, 18629005"
    })
    void thePlainNoOfAQuestionIsNamed(String kind, String code) throws Exception {
        String entry = "<" + kind + " classCode=\"X\" moodCode=\"EVN\" MARK><code code=\"" + code
                + "\" displayName=\"Küsimus 7\"><qualifier><value code=\"L\" displayName=\"Lõuna\"/></qualifier></code></"
                + kind + ">";
        for (var way : java.util.Map.of(
                        "negationInd=\"true\"",
                        "Ei; Lõuna",
                        "negationInd=\"1\"",
                        "Ei; Lõuna",
                        "negationInd=\"false\"",
                        "Jah; Lõuna",
                        "nullFlavor=\"NI\"",
                        NONE,
                        "nullFlavor=\"UNK\"",
                        NONE,
                        "negationInd=\"ehk\"",
                        WORDS)
                .entrySet()) {
            Page page = render("8.0/main.xsl", with("OBJFIND", "Leid", "", entry.replace("MARK", way.getKey())));
            assertEquals("Küsimus 7: " + way.getValue(), page.item("Küsimus 7"), way.getKey());
            assertFalse(page.page().contains("Küsimus 7"), way.getKey());
            assertEquals(way.getValue().equals(WORDS) ? 1 : 0, page.parts(), way.getKey());
        }
    }

    /** Whether there is an orthodontic appliance: the page writes yes or no itself. */
    @ParameterizedTest
    @CsvSource({"true, EI", "false, JAH"})
    void theAnswerAboutAnApplianceStaysOnThePage(String mark, String answer) throws Exception {
        String xml = asType(
                with(
                        "43341003",
                        "Ortodontia",
                        "",
                        observation("negationInd=\"" + mark + "\"", "278430006", "Ortodontiline aparaat", "")),
                "28");
        Page page = render("8.0/main.xsl", xml);
        assertTrue(page.page().contains("Ortodontiline aparaat : " + answer), page.page());
        assertEquals(0, page.parts());
    }

    /** Whether the infection was treated to prevent it. */
    @ParameterizedTest
    @CsvSource({"true, Ei", "false, Jah"})
    void theAnswerAboutPreventionStaysOnThePage(String mark, String answer) throws Exception {
        String xml = with(
                        "64572001",
                        "Haigus",
                        "",
                        "<procedure classCode=\"PROC\" moodCode=\"EVN\" negationInd=\"" + mark
                                + "\"><code code=\"171074006\" displayName=\"Kemoprofülaktika\"/></procedure>")
                .replace("1.3.6.1.4.1.28284.6.1.1.58.3", "1.3.6.1.4.1.28284.6.1.1.180.1");
        Page page = render("8.0/main.xsl", xml);
        assertEquals("Kemoprofülaktika " + answer, page.row("Kemoprofülaktika"));
        assertEquals(0, page.parts());
        assertTrue(page.rest().contains("Kemoprofülaktika: " + answer), page.rest());
    }

    /** The page gives an analysis one cell over its results: one that is denied may not leave a row for the next analysis. */
    @Test
    void aDeniedResultDoesNotMoveTheNextAnalysis() throws Exception {
        Page before = render("5.1/main.xsl", sample(BIRTH));
        Page page = render(
                "5.1/main.xsl",
                changed(
                        BIRTH,
                        "(<observation classCode=\"OBS\" moodCode=\"EVN\")(>\\s*<code [^>]*displayName=\"B-HGB\")",
                        "$1 negationInd=\"true\"$2"));
        List<String> next = rowsAfterTheCount(before, 9);
        assertEquals(2, next.size());
        assertTrue(next.get(0).contains("S,P-Na"), next.get(0));
        assertEquals(next, rowsAfterTheCount(page, 8));
        assertTrue(page.rest().contains("B-HGB: " + WORDS), page.rest());
    }

    /** The cells of the row after each blood count that has so many results. */
    private static List<String> rowsAfterTheCount(Page page, int results) {
        return page.html().select("td[rowspan]:matches(B-CBC)").stream()
                .map(name -> {
                    assertEquals(results + "", name.attr("rowspan"));
                    Element row = name.parent();
                    for (int i = 0; i < results; i++) row = row.nextElementSibling();
                    return row.children().eachText() + "";
                })
                .toList();
    }

    /** The text of a section with a denied entry stands there as a whole, also what the entries say. */
    @Test
    void theTextOfADeniedEntryIsNotFiltered() throws Exception {
        String text = "<list><item>Kaal: 4500 g</item></list><list><item>Pikkus: 51 cm</item></list>";
        String weight = observation("MARK", "K", "Kaal", "<value value=\"4500\" unit=\"g\"/>"),
                height = observation("", "P", "Pikkus", "<value value=\"51\" unit=\"cm\"/>");
        Page page = render("8.0/main.xsl", with("X", "Lisa", text, weight.replace("MARK", ""), height));
        assertFalse(page.rest("Lisa").contains("Tekst"), page.rest());
        page = render("8.0/main.xsl", with("X", "Lisa", text, weight.replace("MARK", "negationInd=\"true\""), height));
        assertTrue(page.rest().endsWith("Tekst: " + DENIED + " Kaal: 4500 g Pikkus: 51 cm"), page.rest());
        // A plain no is an answer, and a question without an answer is not denied.
        page = render(
                "8.0/main.xsl",
                with(
                        "X",
                        "Lisa",
                        text,
                        weight.replace("MARK", ""),
                        height,
                        observation("negationInd=\"true\"", "SNOR", "Norskamine", "")));
        assertFalse(page.rest().contains(DENIED), page.rest());
    }

    /** The dose tells whether a vaccine was given, as well as the vaccination above it. */
    @ParameterizedTest
    @CsvSource({
        "moodCode=\"INT\", , IMM",
        "moodCode=\"EVN\", aborted, IMM",
        "moodCode=\"EVN\", suspended, IMM",
        "moodCode=\"EVN\" negationInd=\"true\", , IMM",
        "moodCode=\"EVN\" nullFlavor=\"UNK\", , IMM",
        "moodCode=\"INT\", , 11369-6",
        "moodCode=\"EVN\", aborted, 11369-6"
    })
    void aDoseThatWasNotGivenIsNoVaccination(String mark, String status, String section) throws Exception {
        String dose =
                "<substanceAdministration classCode=\"SBADM\" MARK>STATUS<effectiveTime value=\"20300101\"/><doseQuantity value=\"7497\"/>"
                        + "<consumable><manufacturedProduct><manufacturedMaterial><name>Teetanus 7</name><lotNumberText>LOT7</lotNumberText>"
                        + "</manufacturedMaterial></manufacturedProduct></consumable></substanceAdministration>";
        String entry = section.equals("IMM")
                ? "<procedure classCode=\"PROC\" moodCode=\"EVN\"><code code=\"IMMUNIZ\" displayName=\"Immuniseerimine\"/>"
                        + "<statusCode code=\"active\"/><effectiveTime value=\"20300101\"/><entryRelationship typeCode=\"SUBJ\">"
                        + dose
                        + "</entryRelationship><entryRelationship typeCode=\"RSON\"><observation><value code=\"X\" "
                        + "displayName=\"vanem keeldus\"/></observation></entryRelationship></procedure>"
                : dose;
        String type = section.equals("IMM") ? "11" : "12";
        Page given = render(
                "8.0/main.xsl",
                asType(
                        with(
                                section,
                                "Immuniseerimised",
                                "",
                                entry.replace("MARK", "moodCode=\"EVN\"")
                                        .replace("STATUS", "<statusCode code=\"active\"/>")),
                        type));
        assertTrue(given.html().text().contains("LOT7"));
        assertEquals(0, given.parts());
        Page page = render(
                "8.0/main.xsl",
                asType(
                        with(
                                section,
                                "Immuniseerimised",
                                "",
                                entry.replace("MARK", mark)
                                        .replace(
                                                "STATUS",
                                                status == null ? "" : "<statusCode code=\"" + status + "\"/>")),
                        type));
        assertFalse(page.html().text().contains("LOT7"), page.html().text());
        assertFalse(page.html().text().contains("7497"), page.html().text());
        assertEquals(
                section.equals("IMM")
                        ? "Immuniseerimine 01.01.2030: " + WORDS + "; vanem keeldus"
                        : "Teetanus 7 01.01.2030: " + WORDS,
                page.item(section.equals("IMM") ? "Immuniseerimine 01" : "Teetanus"));
        assertEquals(1, page.parts());
    }

    /** That the vaccinations have ended is written as planned and denied; it is no denied vaccination. */
    @Test
    void theEndOfTheVaccinationsStaysOnThePage() throws Exception {
        String end =
                "<procedure classCode=\"PROC\" moodCode=\"EVN\"><code code=\"IMMUNIZ\" displayName=\"Immuniseerimine\"/><effectiveTime "
                        + "value=\"20300101\"/><entryRelationship><procedure classCode=\"PROC\" moodCode=\"INT\" MARK><code code=\"171258008\" "
                        + "displayName=\"Immuniseerimine lõpetatud\"/><text>Vaktsineerimine lõpetatud</text></procedure></entryRelationship></procedure>";
        String xml = asType(with("IMM", "Immuniseerimised", "", end), "11");
        Page page = render("8.0/main.xsl", xml.replace("MARK", "negationInd=\"true\""));
        assertTrue(page.page().contains("Vaktsineerimine lõpetatud"), page.page());
        assertEquals(0, page.parts());
        page = render("8.0/main.xsl", xml.replace("MARK", "negationInd=\"false\""));
        assertFalse(page.page().contains("Vaktsineerimine lõpetatud"), page.page());
        assertTrue(page.rest().contains("Immuniseerimine lõpetatud: " + WORDS), page.rest());
    }

    /** A date counts as shown only when it stands above the value of its own entry. */
    @Test
    void theDateOfAnotherEntryIsNotThatOfThisOne() throws Exception {
        assertFalse(render("8.0/main.xsl", sample(GROWTH)).rest().contains("Kaal: Aeg"));
        // The health card shows the length of a cycle in the row of another entry, two days older.
        Page page = render("3.0/main.xsl", sample("3.0/CDA_Tervisekontrolli_kaart_2.xml"));
        assertFalse(page.page().contains("07.07.2003"), page.page());
        assertTrue(page.rest().contains("Tsükli pikkus: Aeg: 07.07.2003; 28 d - 30 d"), page.rest());
    }

    @ParameterizedTest
    @CsvSource({"low, false, >", "low, true, >=", "high, false, <", "high, true, <="})
    void anOpenIntervalKeepsItsSign(String end, String inclusive, String sign) throws Exception {
        Page page = render(
                "8.0/main.xsl",
                changed(
                        GROWTH,
                        WEIGHT,
                        "<value xsi:type=\"IVL_PQ\"><" + end + " value=\"4400\" unit=\"g\" inclusive=\"" + inclusive
                                + "\"/></value>"));
        assertEquals("Kaal: " + sign + "4400 g", page.item("Kaal:"));
    }

    @Test
    void anIntervalFromHighToLowIsNoValue() throws Exception {
        Page page = render(
                "8.0/main.xsl",
                changed(
                        GROWTH,
                        WEIGHT,
                        "<value xsi:type=\"IVL_PQ\"><low value=\"100\" unit=\"g\"/><high value=\"5\" unit=\"g\"/></value>"));
        assertEquals("Kaal: " + WORDS, page.item("Kaal:"));
        assertEquals(1, page.parts());
    }

    @ParameterizedTest
    @CsvSource({"true, Jah", "false, Ei"})
    void aTrueOrFalseValueIsWritten(String value, String word) throws Exception {
        Page page = render(
                "8.0/main.xsl",
                with(
                        "X",
                        "Lisa",
                        "",
                        observation("", "Q", "Küsimus 7", "<value xsi:type=\"BL\" value=\"" + value + "\"/>")));
        assertEquals("Küsimus 7: " + word, page.item("Küsimus 7"));
    }

    @Test
    void aDeniedRelationDeniesWhatItHolds() throws Exception {
        String within = "<entryRelationship negationInd=\"MARK\">"
                + observation("", "R", "Raskusaste", "<value code=\"A\" displayName=\"anafülaksia\"/>")
                + "</entryRelationship>";
        String xml = with(
                "X",
                "Lisa",
                "",
                observation("", "A", "Allergia", "<value code=\"P\" displayName=\"pähkel\"/>" + within));
        assertEquals(
                "Raskusaste: anafülaksia",
                render("8.0/main.xsl", xml.replace("MARK", "false")).item("Raskusaste"));
        assertEquals(
                "Raskusaste: " + WORDS,
                render("8.0/main.xsl", xml.replace("MARK", "true")).item("Raskusaste"));
    }

    /** The kind of a diagnosis counts as shown only when the page writes it before this diagnosis. */
    @Test
    void theKindOfAnotherDiagnosisIsNotThatOfThisOne() throws Exception {
        String diagnosis =
                "<observation classCode=\"OBS\" moodCode=\"EVN\"><code code=\"DGN\" codeSystem=\"1.3.6.1.4.1.28284.6.2.2.5.1\" "
                        + "displayName=\"Diagnoos\"/><value code=\"Z7\" displayName=\"Haigus 7\"/><interpretationCode code=\"X\" "
                        + "codeSystem=\"1.3.6.1.4.1.28284.6.2.1.2.1\" displayName=\"Kaebuste kirjeldus\"/></observation>";
        String xml = with("X", "Lisa", "", diagnosis).replace("Kabuste kirjeldus", "Kaebuste kirjeldus");
        assertEquals(
                "Diagnoos: Haigus 7; Hinnang: Kaebuste kirjeldus",
                render("8.0/main.xsl", xml).item("Diagnoos"));
    }

    /** A second result of an analysis is named by it. */
    @Test
    void aResultIsNamedByItsAnalysis() throws Exception {
        String result = "<observation classCode=\"OBS\" moodCode=\"EVN\"><code code=\"ANA\" displayName=\"Analüüs\"/>"
                + "<value value=\"9.1\" unit=\"mmol/L\"/></observation>";
        Page page = render(
                "8.0/main.xsl",
                with(
                        "X",
                        "Lisa",
                        "",
                        observation("", "K", "Kaalium 7", "<entryRelationship>" + result + "</entryRelationship>")));
        assertTrue(page.rest().contains("Kaalium 7: 9.1 mmol/L"), page.rest());
        assertFalse(page.rest().contains("Analüüs"), page.rest());
    }

    /** The medicines of the European summary have their name in an element of another namespace. */
    @Test
    void aDeniedMedicineOfTheEuropeanSummaryIsNamed() throws Exception {
        Page page = render(
                "6.0/main.xsl",
                changed(
                        "6.0/CDA_epSOS_PatientSummary_Friendly.xml",
                        "(<substanceAdministration classCode=\"SBADM\" moodCode=\"EVN\")(>(?:(?!</substanceAdministration>).)*?displayName=\"amoksitsiliin\")",
                        "$1 negationInd=\"true\"$2"));
        assertTrue(page.rest().contains("amoksitsiliin: " + WORDS), page.rest());
    }

    /** A period of two days that do not exist is only a dash, which stands above many values: it is no date found there. */
    @Test
    void aPeriodThatCannotBeReadIsNeverTakenForShown() throws Exception {
        String decision = "Otsus: Aeg: " + WORDS + " - " + WORDS + "; töökorralduse muutmise vajaduse kirjeldus";
        assertTrue(render("9.0/main.xsl", sample(TEXT)).rest().contains(decision));
        // With two real days the page has all of it.
        String real = sample(TEXT)
                .replace("<low value=\"20071502\"/>", "<low value=\"20070215\"/>")
                .replace("<high value=\"20071507\"/>", "<high value=\"20070715\"/>");
        assertFalse(render("9.0/main.xsl", real).rest().contains("Otsus: Aeg"));
    }

    private static String teeth(String type, String mark, String value) throws Exception {
        String within = "<entryRelationship>";
        String diagnosis =
                observation(mark, "278651003", "Mittekarioosne diagnoos", "<targetSiteCode code=\"17\"/>" + value);
        String questions = within + observation(mark, "163151002", "Intaktne hammaskond", "") + "</entryRelationship>"
                + within + observation(mark, "251333000", "Kõrge kaariese risk", "") + "</entryRelationship>";
        return with("SUM", "Kokkuvõte", "", observation(mark, "90910008", "Saneeritud", ""))
                .replaceFirst(
                        "</structuredBody>",
                        "<component><section><code code=\"43341003\"/><title>Hambad</title><entry>"
                                + observation("", "34043003", "Hambumus", questions) + "</entry><entry>"
                                + observation(
                                        "", "270479002", "Hamba staatus", within + diagnosis + "</entryRelationship>")
                                + "</entry></section></component></structuredBody>")
                .replaceFirst("<code code=\"12\"", "<code code=\"" + type + "\"")
                .replaceAll(
                        "(<templateId root=\"1\\.3\\.6\\.1\\.4\\.1\\.28284\\.6\\.1\\.1\" extension=\")[^\"]*",
                        "$1" + "1.3.6.1.4.1.28284.6.1.1.999.1");
    }

    /** No question about the teeth stands by its name alone when its answer is no, whether the page draws it or not. */
    @ParameterizedTest
    @ValueSource(
            strings = {
                "1.0/0.9",
                "1.0/0.91",
                "1.0/1.0",
                "2.0",
                "3.0",
                "4.0",
                "5.0",
                "5.1",
                "5.2",
                "6.0",
                "7.0",
                "8.0",
                "9.0"
            })
    void aDeniedAnswerAboutTheTeethIsNeverABareName(String version) throws Exception {
        for (String type : List.of("1", "22", "27", "28", "29", "32", "34"))
            for (var answer : java.util.Map.of("true", "Ei", "false", "Jah").entrySet()) {
                Page page = render(version + "/main.xsl", teeth(type, "negationInd=\"" + answer.getKey() + "\"", ""));
                for (String name :
                        List.of("Saneeritud", "Intaktne hammaskond", "Kõrge kaariese risk", "Mittekarioosne diagnoos"))
                    assertEquals(
                            1,
                            page.rest().split(name + ": " + answer.getValue(), -1).length - 1,
                            version + " " + type + " " + name + ": " + page.rest());
            }
    }

    /** The page has its own "Saneeritud: ei" for the records of dental care. */
    @Test
    void thePageSaysThatTheMouthIsNotTreated() throws Exception {
        assertTrue(render("8.0/main.xsl", teeth("29", "negationInd=\"true\"", ""))
                .page()
                .contains("Saneeritud: ei"));
        assertTrue(render("8.0/main.xsl", teeth("29", "nullFlavor=\"UNK\"", ""))
                .rest()
                .contains("Saneeritud: " + NONE));
    }

    /** A finding of a tooth with a value is a diagnosis: denied it is no fact, and it never says that the teeth are intact. */
    @ParameterizedTest
    @ValueSource(strings = {"28", "32", "34"})
    void aDiagnosisOfAToothDoesNotSayThatTheTeethAreIntact(String type) throws Exception {
        String value = "<value xsi:type=\"CD\" code=\"AH4\" displayName=\"Hamba arenguhäire\"/>";
        assertTrue(render("8.0/main.xsl", teeth(type, "negationInd=\"false\"", ""))
                .page()
                .contains("Intaktne hammaskond jah"));
        Page page = render("8.0/main.xsl", teeth(type, "negationInd=\"false\"", value));
        assertFalse(page.page().contains("Intaktne hammaskond"), page.page());
        assertTrue(page.rest().contains("Hamba arenguhäire"), page.rest());
        page = render("8.0/main.xsl", teeth(type, "negationInd=\"true\"", value));
        assertFalse(
                page.html().text().contains("Hamba arenguhäire"), page.html().text());
        assertFalse(page.page().contains("Intaktne hammaskond"), page.page());
        assertTrue(page.rest().contains("Mittekarioosne diagnoos: " + WORDS), page.rest());
    }
}
