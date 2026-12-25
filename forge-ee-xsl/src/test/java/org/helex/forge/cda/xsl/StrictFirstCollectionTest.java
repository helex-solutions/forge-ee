package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.regex.Pattern;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.ValueSource;

/**
 * main.xsl of the first collection, 0.9, 0.91 and 1.0 ({@code strict/controls-main.xsl}). Each case is a published sample
 * with one change.
 */
class StrictFirstCollectionTest {
    private static final String WORDS = "[ei saa töödelda]";
    private static final String BIRTH = "CDA_Synniepikriis.xml";
    private static final String CRITICAL = "CDA_Aegkriitiliste_andmete_teatis.xml";
    private static final String AUTHORIZATION = "CDA_Patsiendi_volitus_usaldusisikule.xml";
    /** The birth weight, from the start of its observation. */
    private static final String WEIGHT =
            "(<observation classCode=\"OBS\" moodCode=\"EVN\")(>(?:(?!<observation).)*?<width value=\"3200\")";

    private static String sample(String name) throws Exception {
        return Files.readString(Path.of(StrictFirstCollectionTest.class
                        .getResource("/org/helex/forge/cda/xsl/strict-pages/cases/1.0")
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

    private static Document render(String version, String xml) {
        String entry = "1.0/" + version + "/main.xsl";
        var result = CdaStylesheets.renderStrict(
                StrictEvidence.naming(xml.getBytes(StandardCharsets.UTF_8), entry), StrictEvidence.OPTIONS);
        assertEquals(entry, result.entry());
        return Jsoup.parse(result.html());
    }

    private static String rest(Document html) {
        return html.select("div:has(> h3)").text();
    }

    private static String page(Document html) {
        Document copy = html.clone();
        copy.select("div:has(> h3)").remove();
        return copy.body().text();
    }

    @ParameterizedTest
    @CsvSource({
        "0.9, negationInd=\"true\"",
        "0.91, negationInd=\"true\"",
        "1.0, negationInd=\"true\"",
        "1.0, negationInd=\"maybe\"",
        "1.0, nullFlavor=\"UNK\""
    })
    void aDeniedOrUnknownEntryIsNoFact(String version, String mark) throws Exception {
        assertTrue(page(render(version, sample(BIRTH))).contains("Sünnikaal 3200 g"));
        Document html = render(version, changed(BIRTH, WEIGHT, "$1 " + mark + "$2"));
        assertFalse(page(html).contains("3200"), page(html));
        assertTrue(html.select("div:has(> h3)").text().contains(WORDS), html.text());
    }

    @ParameterizedTest
    @ValueSource(strings = {"cancelled", "nullified"})
    void aCancelledEntryIsNoFact(String status) throws Exception {
        Document html = render(
                "1.0",
                changed(
                        BIRTH,
                        "(<value xsi:type=\"IVL_TS\">\\s*<width value=\"3200\")",
                        "<statusCode code=\"" + status + "\"/>$1"));
        assertFalse(page(html).contains("3200"), page(html));
        assertTrue(html.select("div:has(> h3)").text().contains(WORDS), html.text());
    }

    @Test
    void aSecondValueStandsAfterThePage() throws Exception {
        Document html = render(
                "1.0",
                changed(
                        BIRTH,
                        "(<observation classCode=\"OBS\" moodCode=\"EVN\">(?:(?!<observation).)*?<width value=\")3200(\"(?:(?!</observation>).)*</observation>)",
                        "$13200$2</entry><entry typeCode=\"COMP\">$14100$2"));
        assertTrue(html.text().contains("3200 g"), html.text());
        assertTrue(html.text().contains("4100 g"), html.text());
    }

    /** A document that has no unit gets none. */
    @Test
    void aNumberWithoutAUnitStaysWithoutOne() throws Exception {
        Document html = render("1.0", changed(BIRTH, "(<width value=\"3200\") unit=\"g\"", "$1"));
        assertTrue(page(html).contains("Sünnikaal 3200 Pikkus"), page(html));
    }

    @Test
    void aDeniedRightIsNotGiven() throws Exception {
        assertTrue(page(render("1.0", sample(AUTHORIZATION))).contains("Õigus esitada isikuandmeid jah"));
        Document html = render("1.0", changed(AUTHORIZATION, "<act classCode", "<act negationInd=\"true\" classCode"));
        assertFalse(page(html).contains("jah"), page(html));
    }

    @Test
    void aDeniedVaccinationIsNotGiven() throws Exception {
        Document html = render(
                "1.0",
                changed(
                        BIRTH,
                        "(<procedure classCode=\"PROC\" moodCode=\"EVN\")(>\\s*<code code=\"IMM\")",
                        "$1 negationInd=\"true\"$2"));
        assertFalse(page(html).contains("BCG VACCINE SSI"), page(html));
        assertTrue(html.select("div:has(> h3)").text().contains(WORDS), html.text());
    }

    /** One that is planned, stopped or paused must not read as given. The published samples mark a given one as active. */
    @ParameterizedTest
    @CsvSource({"EVN, aborted", "EVN, held", "EVN, suspended", "EVN, new", "INT, active", "RQO, completed"})
    void aVaccinationThatDidNotTakePlaceIsNotGiven(String mood, String status) throws Exception {
        Document html = render("1.0", vaccination(mood, status));
        assertFalse(page(html).contains("BCG VACCINE SSI"), page(html));
        assertTrue(html.select("div:has(> h3)").text().contains(WORDS), html.text());
    }

    @ParameterizedTest
    @ValueSource(strings = {"active", "completed"})
    void aVaccinationThatTookPlaceStays(String status) throws Exception {
        assertTrue(page(render("1.0", vaccination("EVN", status))).contains("BCG VACCINE SSI"));
    }

    private static String vaccination(String mood, String status) throws Exception {
        return changed(
                BIRTH,
                "(<procedure classCode=\"PROC\" moodCode=\")EVN(\">\\s*<code code=\"IMM\"[^>]*/>)",
                "$1" + mood + "$2<statusCode code=\"" + status + "\"/>");
    }

    @Test
    void aDeniedDiagnosisIsNoDiagnosis() throws Exception {
        Document html = render(
                "1.0",
                changed(
                        BIRTH,
                        "(<observation classCode=\"OBS\" moodCode=\"EVN\")(>\\s*<code code=\"DGN\"(?:(?!<observation).)*?code=\"T81.5\")",
                        "$1 negationInd=\"true\"$2"));
        assertFalse(page(html).contains("T81.5"), page(html));
    }

    /** 20073112 is no date; the published page writes 12.31.2007. */
    @Test
    void aDateThatIsNoneIsNotCutIntoOne() throws Exception {
        Document html = render("1.0", sample(BIRTH));
        assertFalse(html.text().contains("12.31.2007"));
        assertTrue(page(html).contains(WORDS));
    }

    /** The three collections have one and the same page. */
    @ParameterizedTest
    @ValueSource(strings = {"CDA_Synniepikriis.xml", "CDA_Epikriis.xml", "CDA_Patsiendi_volitus_usaldusisikule.xml"})
    void theThreeCollectionsShowTheSame(String sample) throws Exception {
        String page = render("1.0", sample(sample)).body().html();
        assertEquals(page, render("0.9", sample(sample)).body().html());
        assertEquals(page, render("0.91", sample(sample)).body().html());
    }

    /** The published samples name an address that has not served these files since; what stood there cannot be known. */
    @Test
    void theOldAddressIsNotTakenForThisCollection() throws Exception {
        String xml = sample(BIRTH);
        assertTrue(xml.contains("href=\"http://pub.e-tervis.ee/standards/XSL/1.0/main.xsl\""));
        var refused = assertThrows(
                CdaXmlException.class,
                () -> CdaStylesheets.renderStrict(xml.getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS));
        assertEquals("UNSUPPORTED_STYLESHEET", refused.getMessage());
    }

    @Test
    void noStyleOrLinkStaysOnThePage() throws Exception {
        assertEquals(
                0, render("1.0", sample(BIRTH)).select("link, style, a, [href]").size());
    }

    /** A device that has the names of the substance and of the severity does not say that the patient is allergic. */
    @Test
    void anAllergyIsNeverLeftOutForItsWords() throws Exception {
        String text = "Allergia: penitsilliin Allergia: arahhis Raskusaste: anafülaksia";
        String xml = changed(
                CRITICAL,
                "<title>Allergia</title>",
                "<title>Allergia</title><text><list><item>Allergia: penitsilliin</item><item>Allergia: arahhis</item>"
                        + "<item>Raskusaste: anafülaksia</item></list></text>");
        assertTrue(rest(render("1.0", xml)).contains(text), xml);
        Document html =
                render("1.0", xml.replace("displayName=\"Rahutus\"", "displayName=\"penitsilliin ja anafülaksia\""));
        assertTrue(html.text().contains("penitsilliin ja anafülaksia"), html.text());
        assertTrue(rest(html).contains(text), rest(html));
    }

    /** Without the medicine an allergy does not say to what; then it is not on the page, and is named. */
    @ParameterizedTest
    @ValueSource(strings = {"negationInd=\"true\"", "nullFlavor=\"UNK\""})
    void anAllergyWithoutItsMedicineIsWithheld(String mark) throws Exception {
        assertTrue(page(render("1.0", sample(CRITICAL))).contains("Aspirin"));
        Document html = render(
                "1.0",
                changed(
                        CRITICAL,
                        "(<substanceAdministration classCode=\"SBADM\" moodCode=\"EVN\")(>(?:(?!</substanceAdministration>).)*?Aspirin)",
                        "$1 " + mark + "$2"));
        assertFalse(html.text().contains("Aspirin"), html.text());
        assertTrue(rest(html).contains("Diagnoos: " + WORDS), rest(html));
        // The other allergy is the only row left.
        assertEquals(
                1, html.select("tr:contains(Naha sügelemine):not(:has(table))").size());
    }

    /** The dose tells whether a vaccine was given, as well as the vaccination above it. */
    @ParameterizedTest
    @CsvSource({
        "moodCode=\"INT\", ",
        "moodCode=\"EVN\", aborted",
        "moodCode=\"EVN\" negationInd=\"true\", ",
        "moodCode=\"EVN\" nullFlavor=\"UNK\", "
    })
    void aDoseThatWasNotGivenIsNoVaccination(String mark, String status) throws Exception {
        assertTrue(page(render("1.0", sample(CRITICAL))).contains("BCG VACCINE SSI"));
        Document html = render(
                "1.0",
                changed(
                        CRITICAL,
                        "(<substanceAdministration classCode=\"SBADM\" )moodCode=\"EVN\"(>)(\\s*<doseQuantity value=\"400\")",
                        "$1" + mark + "$2" + (status == null ? "" : "<statusCode code=\"" + status + "\"/>") + "$3"));
        assertFalse(html.text().contains("BCG VACCINE SSI"), html.text());
        assertTrue(rest(html).contains("Immuniseerimine " + WORDS + ": " + WORDS), rest(html));
    }

    /** Each right has its own name in the list, where the page does not show its answer. */
    @Test
    void aRightInTheListHasItsName() throws Exception {
        assertEquals("", rest(render("1.0", sample(AUTHORIZATION))));
        Document html =
                render("1.0", changed(AUTHORIZATION, "jah(</value>)", "jah$1<value xsi:type=\"ED\">osaliselt</value>"));
        assertTrue(rest(html).contains("Õigus esitada isikuandmeid: "), rest(html));
        assertFalse(rest(html).contains("Volituse ulatus; "), rest(html));
    }

    /** A right that is marked as unknown is not given, whatever its value says, and neither is it in the text. */
    @ParameterizedTest
    @ValueSource(strings = {"<precondition", "<criterion", "<value xsi:type=\"ED\""})
    void aRightThatIsUnknownIsNotGiven(String element) throws Exception {
        String right = "Õigus esitada tahteavaldusi seoses tervishoiuteenuse osutamisega";
        assertTrue(page(render("1.0", sample(AUTHORIZATION))).contains(right + " jah"));
        String xml = sample(AUTHORIZATION)
                .replaceFirst(element, element + " nullFlavor=\"UNK\"")
                .replace(
                        "<title>Volituse ulatus</title>",
                        "<title>Volituse ulatus</title><text><paragraph>" + right + ": jah</paragraph></text>");
        Document html = render("1.0", xml);
        assertFalse(page(html).contains(right), page(html));
        assertTrue(page(html).contains("Õigus esitada isikuandmeid jah"), page(html));
        assertTrue(rest(html).contains(right + ": " + WORDS), rest(html));
        // It is neither denied nor cancelled, but the text gives it all the same.
        assertTrue(rest(html).contains("Tekst: Tekst on esitatud nii, nagu see on dokumendis."), rest(html));
        assertFalse(rest(html).contains("Selles jaotises on eitatud või tühistatud kanne."), rest(html));
    }

    /** A table in the text of a section is a table on the page. */
    @Test
    void aTableOfTheTextStaysATable() throws Exception {
        Document html = render(
                "1.0",
                Files.readString(Path.of(StrictFirstCollectionTest.class
                        .getResource("/org/helex/forge/cda/xsl/strict-pages/cases/synthetic/main_text_elements.xml")
                        .toURI())));
        Document copy = html.clone();
        copy.select("div:has(> h3)").remove();
        for (String cell : java.util.List.of("Näide", "vastus", "Kokku", "üks rida"))
            assertEquals(1, copy.select("table td:matchesOwn(^" + cell + "$)").size(), cell);
        assertFalse(rest(html).contains("vastus"), rest(html));
    }

    /** No published sample names the address where these files stand today: these are the addresses that they name. */
    @ParameterizedTest
    @ValueSource(
            strings = {
                "http://pub.e-tervis.ee/standards/XSL/1.0/main.xsl",
                "http://pub.e-tervis.ee/standars/XSL/0.9/main.xsl",
                "http://pub.e-tervis.ee/standars/XSL/0.91/main.xsl",
                "http://pub.e-tervis.ee/dl_meddoc/XSL/1.1/main.xsl",
                "http://pub.e-tervis.ee/standards/Schema/1.1/Schema/xsl/main.xsl",
                " ../../xsl/main.xsl"
            })
    void anAddressOfAPublishedSampleIsRefused(String address) throws Exception {
        String xml = sample(BIRTH).replaceFirst("href=\"[^\"]*\"", "href=\"" + address + "\"");
        assertTrue(xml.contains(address));
        assertThrows(
                CdaXmlException.class,
                () -> CdaStylesheets.renderStrict(xml.getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS));
    }
}
