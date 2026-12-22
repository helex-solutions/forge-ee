package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

/** The certificates and notices: every version of each entry against the published page of its sample documents. */
class StrictCertificatesTest {
    private static final String NOTICE = "immuniseerimiseTeatis.xsl";
    /** The published 6.0, 7.0 and 8.0 samples of the notice differ only in the version of this address. */
    private static final String NOTICE_SAMPLE = "notice/CDA_Immuniseerimise_teatis.xml";
    /** The notice of the former child health check, which the stylesheet draws with templates of its own. */
    private static final String FORMER_SAMPLE = "notice/CDA_Tervisekontroll_immuniseerimise_teatis.xml";

    private static byte[] notice(String version) throws Exception {
        return StrictEvidence.naming(StrictEvidence.read(NOTICE_SAMPLE), version + "/" + NOTICE);
    }

    private static byte[] formerNotice(String version) throws Exception {
        return StrictEvidence.naming(StrictEvidence.read(FORMER_SAMPLE), version + "/" + NOTICE);
    }

    private static Document strict(byte[] cda) {
        return Jsoup.parse(
                CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html());
    }

    /** The cells of each row of the first table under this heading. */
    private static List<List<String>> table(Document doc, String heading) {
        var h2 = doc.select("h2").stream()
                .filter(h -> h.text().equals(heading))
                .findFirst()
                .orElseThrow();
        return h2.parent().selectFirst("table").select("tr").stream()
                .map(r -> r.children().eachText())
                .toList();
    }

    @ParameterizedTest
    @ValueSource(strings = {"6.0", "7.0", "8.0", "9.0"})
    void theNoticeShowsWhatItsPublishedPageShows(String version) throws Exception {
        StrictEvidence.compare(version + "/" + NOTICE, notice(version));
        StrictEvidence.compare(version + "/" + NOTICE, formerNotice(version));
    }

    @ParameterizedTest
    @ValueSource(strings = {"6.0", "7.0", "8.0", "9.0"})
    void theNoticeShowsTheContentThePageKeepsClosed(String version) throws Exception {
        Document doc = strict(notice(version));
        String text = doc.body().text();
        assertTrue(text.contains("Immuniseerimise teatis nr 022 versioon 1."), text);
        var vaccinations = table(doc, "Immuniseerimine");
        assertEquals("Immuniseerimise kuupäev", vaccinations.get(0).get(0));
        assertTrue(vaccinations.get(1).contains("ABS32413"), "batch number");
        assertTrue(vaccinations.get(2).get(0).contains("ATC kood ja toimeaine(d):"), "opened details");
        assertTrue(vaccinations.get(2).get(0).contains("Immuniseerija: Laine Mere (D90004)"), "opened details");
        assertTrue(text.contains("Konfidentsiaalsus:"), "document data shown only in print");
        assertTrue(text.contains("Sugu: "), "print-only cell");
    }

    @ParameterizedTest
    @ValueSource(strings = {"6.0", "7.0", "8.0", "9.0"})
    void theFormerNoticeKeepsItsAgeGroupAndAge(String version) throws Exception {
        String text = strict(formerNotice(version)).body().text();
        assertTrue(text.contains("Vanusegrupp: 1 kuu"), text);
        assertTrue(text.contains("Vanus: "), text);
        assertTrue(text.contains("ABS32413"), text);
        assertTrue(text.contains("400 mg"), text);
    }

    @ParameterizedTest
    @ValueSource(strings = {"6.0", "7.0", "8.0", "9.0"})
    void theNoticeLeavesOutOnlyThePagesControls(String version) throws Exception {
        for (byte[] cda : List.of(notice(version), formerNotice(version))) {
            Document doc = strict(cda);
            assertTrue(doc.select("script,style,input,label,img,a,form,[id],[style],[onclick],[href]")
                    .isEmpty());
            String text = doc.body().text();
            for (String control : List.of("Näita kõiki andmeid", "Vaata kirjeldust", "Print", "E-TERVIS")) {
                assertFalse(text.contains(control), control);
            }
        }
    }

    /** A KEEP site no document reached would be classified by reading only, and would have to be named here. */
    @Test
    void everyKeptSiteOfTheNoticeIsReachedOrNamed() throws Exception {
        for (String version : List.of("6.0", "7.0", "8.0", "9.0")) {
            String name = version + "/" + NOTICE;
            assertEquals(
                    Set.of(), StrictEvidence.unreached(name, List.of(notice(version), formerNotice(version))), name);
        }
    }

    /**
     * The published sample of each version; that of 6.1 without the abnormal mark of its two psychiatric findings, which
     * its stylesheet cannot draw.
     */
    private static byte[] tsk(String version) throws Exception {
        return StrictEvidence.read("certificate/CDA_TSK_KM_1-" + version + ".xml");
    }

    private static int findings(String cda) {
        return cda.split("<ns:interpretationCode code=\"FINDING\"", -1).length - 1;
    }

    /**
     * 6.1 writes the text "Diagn" into the cell of an abnormal psychiatric finding before the attribute that marks it,
     * which is an error in XSLT; 7.0 repaired it. The document is refused, as the ordinary renderer refuses it.
     */
    @Test
    void anAbnormalPsychiatricFindingIsRefusedIn61() throws Exception {
        String sample = new String(tsk("6.1"), StandardCharsets.UTF_8);
        String text = "<ns:text>Psüühilise seisundi kirjeldus</ns:text>";
        assertTrue(sample.contains(text));
        // The one mark the sample was relieved of, so that nothing else tells this document from the one shown.
        byte[] cda = sample.replaceFirst(text, text + "<ns:interpretationCode code=\"FINDING\"/>")
                .getBytes(StandardCharsets.UTF_8);
        var published =
                assertThrows(CdaXmlException.class, () -> CdaStylesheets.render(cda, CdaStylesheets.Scripts.KEEP));
        var reasons = new StringBuilder();
        for (Throwable cause = published; cause != null; cause = cause.getCause())
            reasons.append(cause).append('\n');
        assertTrue(reasons.toString().contains("line 3518 of module tsk.xsl"), reasons.toString());
        var refusal =
                assertThrows(CdaXmlException.class, () -> CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS));
        assertEquals("RENDER_FAILED", refusal.getMessage());
    }

    /**
     * The page copies the marks of a free text as they are written. A browser does not know a prefixed one: it runs two
     * lines together and draws 10 to the ninth as 109. Strict refuses such a document and shows the unprefixed marks.
     */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0"})
    void aPrefixedMarkInAFreeTextIsRefused(String version) throws Exception {
        String sample = new String(tsk(version), StandardCharsets.UTF_8);
        String content = "<ns:content>Anamneesi tekst</ns:content>";
        assertTrue(sample.contains(content));
        for (String mark : List.of("esimene<%sbr/>teine", "10<%ssup>9</%ssup>")) {
            byte[] plain = sample.replace(content, "<ns:content>" + mark.replace("%s", "") + "</ns:content>")
                    .getBytes(StandardCharsets.UTF_8);
            StrictEvidence.compare(version + "/tsk.xsl", plain);
            byte[] prefixed = sample.replace(content, "<ns:content>" + mark.replace("%s", "ns:") + "</ns:content>")
                    .getBytes(StandardCharsets.UTF_8);
            var refusal = assertThrows(
                    CdaXmlException.class, () -> CdaStylesheets.renderStrict(prefixed, StrictEvidence.OPTIONS), mark);
            assertEquals("UNSAFE_FIDELITY", refusal.getMessage(), mark);
        }
    }

    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0"})
    void theStateOfHealthShowsWhatItsPublishedPageShows(String version) throws Exception {
        byte[] cda = tsk(version);
        String name = version + "/tsk.xsl";
        StrictEvidence.compare(name, cda);
        assertEquals(Set.of(), StrictEvidence.unreached(name, List.of(cda)), name);

        Document doc = strict(cda);
        String text = doc.body().text();
        assertEquals(
                findings(new String(cda, StandardCharsets.UTF_8)),
                text.split("\\(!\\)", -1).length - 1,
                "every abnormal finding keeps its mark");
        assertTrue(text.contains("Töövõimetuslehed"), "the last sections of the document");
        assertTrue(doc.select("script,style,input,label,img,form,[id],[style],[onclick],[href]")
                .isEmpty());
        for (String control : List.of(
                "Näita kõiki andmeid", "Kuva detailandmed", "Vaata kirjeldust", "Milliseid andmeid", "Väljavõte:")) {
            assertFalse(text.contains(control), control);
        }
    }

    /** The published sample of the version; 9.0 has none and takes that of 8.0. */
    private static byte[] passport(String version) throws Exception {
        String sample = version.equals("9.0") ? "8.0" : version;
        return StrictEvidence.naming(
                StrictEvidence.read("passport/CDA_Immuniseerimispass-" + sample + ".xml"),
                version + "/immuniseerimispass.xsl");
    }

    /**
     * The product owner decided to keep the table regrouped by disease and the English passport, which the published
     * page hides until a click and in an Estonian print.
     */
    @ParameterizedTest
    @ValueSource(strings = {"6.0", "7.0", "8.0", "9.0"})
    void thePassportShowsAllThreeOfItsTables(String version) throws Exception {
        String name = version + "/immuniseerimispass.xsl";
        byte[] cda = passport(version);
        StrictEvidence.compare(name, cda);
        assertEquals(Set.of(), StrictEvidence.unreached(name, List.of(cda)), name);

        Document doc = strict(cda);
        assertEquals(
                List.of("Haigus mille vastu immuniseeriti", "Haigus mille vastu immuniseeriti", "Disease targeted"),
                doc.select("table").stream()
                        .map(t -> t.selectFirst("th").text())
                        .toList());
        var tables = doc.select("table");
        var headings = doc.select("h2:containsOwn(Täiendvaade)");
        assertEquals(List.of("Täiendvaade"), headings.eachText());
        assertEquals(tables.get(1), headings.first().nextElementSibling(), "it stands before the regrouped table");
        assertTrue(tables.get(0).text().contains("Difteeria, Teetanus, Läkaköha 10.10.2015"), "one row a vaccination");
        assertTrue(tables.get(0).text().contains("Dokumendi nr: 2943"), "the source of a vaccination");
        for (String disease : List.of("Difteeria", "Läkaköha", "Teetanus", "Tuberkuloos")) {
            assertEquals(
                    1, tables.get(1).select("td:matchesOwn(^" + disease + "$)").size(), disease);
        }
        assertTrue(tables.get(2).text().contains("Diphtheria"), "the English name of a disease");
        assertTrue(tables.get(2).text().contains("Vaccination completed"), "the English next booster");
        String text = doc.body().text();
        for (String kept : List.of("Passport of Immunization", "Dokument koostatud:", "Document composed on:")) {
            assertTrue(text.contains(kept), kept);
        }
        assertTrue(doc.select("script,style,input,label,img,a,form,[id],[style],[onclick],[href]")
                .isEmpty());
        for (String control : List.of("Näita kõiki andmeid", "Vaata allikat", "Milliseid andmeid")) {
            assertFalse(text.contains(control), control);
        }
    }

    private static final String TUBERCULOSIS = "displayName=\"Tuberkuloos\"";

    /** The passport with its tuberculosis vaccination given for this disease code and name attribute. */
    private static byte[] passportFor(String version, String code, String displayName) throws Exception {
        String cda = new String(passport(version), StandardCharsets.UTF_8);
        String changed = cda.replaceAll(
                "<methodCode code=\"110\"([^>]*) " + TUBERCULOSIS + "/>",
                "<methodCode code=\"" + code + "\"$1 " + displayName + "/>");
        assertFalse(changed.equals(cda), "the sample's tuberculosis vaccination");
        return changed.getBytes(StandardCharsets.UTF_8);
    }

    /** The English table has names for the known codes only; both Estonian tables show the document's own name. */
    @ParameterizedTest
    @ValueSource(strings = {"6.0", "7.0", "8.0", "9.0"})
    void aDiseaseWithoutAnEnglishNameIsStillNamedInEstonian(String version) throws Exception {
        byte[] cda = passportFor(version, "999", "displayName=\"Uus haigus\"");
        StrictEvidence.compare(version + "/immuniseerimispass.xsl", cda);
        var tables = strict(cda).select("table");
        assertEquals(1, tables.get(0).select("td:matchesOwn(^Uus haigus$)").size());
        assertEquals(1, tables.get(1).select("td:matchesOwn(^Uus haigus$)").size());
        var english = tables.get(2).select("tr:contains(BCG VACCINE SSI)").first();
        assertEquals("", english.child(0).text(), "no English name, as on the published page");
        assertEquals("05.06.2015", english.child(1).text());
    }

    /** The passport with the first vaccination given twice and the second, against three diseases, this many times. */
    private static byte[] repeatedVaccinations(String version, int times) throws Exception {
        String cda = new String(passport(version), StandardCharsets.UTF_8);
        var entries = java.util.regex.Pattern.compile("(?s)<entry typeCode=\"COMP\">.*?</entry>")
                .matcher(cda)
                .results()
                .map(java.util.regex.MatchResult::group)
                .toList();
        String first = entries.get(0), second = entries.get(1);
        assertTrue(first.contains(TUBERCULOSIS) && second.contains("Difteeria"));
        String again = first.replace("\"20150605\"", "\"20160606\"")
                .replace("sequenceNumber value=\"1\"", "sequenceNumber value=\"2\"")
                .replace("ABS32413", "ABS2");
        var more = new StringBuilder(second);
        for (int i = 2; i <= times; i++)
            more.append(second.replace("\"20151010\"", "\"%d1010\"".formatted(2014 + i))
                    .replace("sequenceNumber value=\"2\"", "sequenceNumber value=\"%d\"".formatted(i + 1))
                    .replace("DIF00028", "DIF" + i));
        return cda.replace(first, first + again).replace(second, more).getBytes(StandardCharsets.UTF_8);
    }

    /** Each vaccination of the table by disease, as a browser lays it out: disease, date, number and batch. */
    private static List<String> byDisease(Element table) {
        var out = new ArrayList<String>();
        String disease = null;
        int left = 0;
        for (var row : table.select("tr:has(> td)")) {
            var cells = new ArrayList<>(row.select("> td").eachText());
            if (left == 0) {
                disease = cells.removeFirst();
                left = Integer.parseInt(row.child(0).attr("rowspan"));
            }
            left--;
            if (cells.size() == 1) continue;
            out.add(String.join(" ", disease, cells.get(0), cells.get(2), cells.getLast()));
        }
        assertEquals(0, left);
        return out;
    }

    /** What strict does to the table by disease: the spanned name stands in each vaccination's own cell. */
    private static final Map<StrictCatalogue.Action, StrictEvidence.SiteText> DISEASE_IN_EVERY_ROW =
            Map.of(StrictCatalogue.Action.KEEP, (site, record) -> {
                if (!site.id().equals("immunization-additional-table")) return;
                String disease = null;
                for (var row : site.select("tr.info-row")) {
                    var name = row.selectFirst("> td[rowspan]");
                    if (name != null) disease = name.text();
                    else row.prependElement("td").text(disease);
                }
            });

    /**
     * The published page names a disease once, in a cell over all its rows. The product owner decided on 2026-12-22 that
     * strict names it in every vaccination row; nothing else in the table changes.
     */
    @ParameterizedTest
    @ValueSource(strings = {"6.0", "7.0", "8.0", "9.0"})
    void theDiseaseStandsInEveryRowOfTheTableByDisease(String version) throws Exception {
        String name = version + "/immuniseerimispass.xsl";
        byte[] cda = repeatedVaccinations(version, 3);
        var expected = new ArrayList<String>();
        for (String disease : List.of("Difteeria", "Läkaköha", "Teetanus"))
            expected.addAll(List.of(
                    disease + " 10.10.2015 2 DIF00028",
                    disease + " 10.10.2016 3 DIF2",
                    disease + " 10.10.2017 4 DIF3"));
        expected.addAll(List.of("Tuberkuloos 05.06.2015 1 ABS32413", "Tuberkuloos 06.06.2016 2 ABS2"));

        var published = org.jsoup.Jsoup.parse(
                        CdaStylesheets.render(cda, CdaStylesheets.Scripts.KEEP).html())
                .getElementById("immunization-additional-table");
        assertEquals(expected, byDisease(published));
        assertEquals(4, published.select("td[rowspan]").size(), "the page names each disease once");

        var table = strict(cda).select("table").get(1);
        assertEquals(expected, byDisease(table));
        var rows = table.select("tr:has(> td)");
        assertEquals(2 * expected.size(), rows.size());
        for (int i = 0; i < expected.size(); i++) {
            var cell = rows.get(2 * i).child(0);
            assertEquals(expected.get(i).split(" ")[0], cell.text());
            assertEquals("2", cell.attr("rowspan"), "its row and the row of its source");
        }
        StrictEvidence.compare(name, cda, DISEASE_IN_EVERY_ROW);
        // One row for each disease, as in the published sample, is as it was.
        StrictEvidence.compare(name, passport(version));

        // The published cell of 51 vaccinations spans 102 rows, more than strict takes; none of ours does.
        assertEquals(
                3 * 51 + 2,
                byDisease(strict(repeatedVaccinations(version, 51))
                                .select("table")
                                .get(1))
                        .size());
    }

    /** A disease given without a name is on no part of the published page: the vaccination would show against nothing. */
    @ParameterizedTest
    @ValueSource(strings = {"6.0", "7.0", "8.0", "9.0"})
    void aDiseaseWithoutANameIsRefused(String version) throws Exception {
        for (String name : List.of("", "displayName=\" \"")) {
            byte[] cda = passportFor(version, "999", name);
            var refusal =
                    assertThrows(CdaXmlException.class, () -> CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS));
            assertEquals("UNSAFE_FIDELITY", refusal.getMessage());
        }
        // The sample's second vaccination, against three diseases, with none of them given.
        byte[] none = replaced(passport(version), "<methodCode code=\"(?:102|105|109)\"[^>]*/>", "");
        String page = CdaStylesheets.render(none, CdaStylesheets.Scripts.KEEP).html();
        assertTrue(page.contains("10.10.2015") && !page.contains("Difteeria"), "the published page names no disease");
        var refusal =
                assertThrows(CdaXmlException.class, () -> CdaStylesheets.renderStrict(none, StrictEvidence.OPTIONS));
        assertEquals("UNSAFE_FIDELITY", refusal.getMessage());
    }

    /** The heading of the regrouped table is ours and of a lower level, so the published ones still name the parts. */
    @ParameterizedTest
    @ValueSource(strings = {"6.0", "7.0", "8.0", "9.0"})
    void thePassportKeepsItsPublishedHeadings(String version) throws Exception {
        assertEquals(
                List.of("Immuniseerimispass", "Passport of Immunization"),
                strict(passport(version)).select("h1").eachText());
    }

    private static final List<String> DEATH_NOTICES =
            List.of("CDA_Surmateatis", "CDA_Surma_pohjuse_teatis", "CDA_Perinataalsurma_pohjuse_teatis");

    /** The three death notices; the published 7.0 and 8.0 samples carry the same data, and 9.0 has none. */
    private static byte[] deathNotice(String version, String sample) throws Exception {
        return StrictEvidence.naming(StrictEvidence.read("notice/" + sample + ".xml"), version + "/surmateatis.xsl");
    }

    private static byte[] replaced(byte[] cda, String pattern, String by) {
        String xml = new String(cda, StandardCharsets.UTF_8);
        String changed = xml.replaceAll(pattern, by);
        assertFalse(changed.equals(xml), pattern);
        return changed.getBytes(StandardCharsets.UTF_8);
    }

    /** The perinatal notice of a patient whose identifier is of no kind the page knows, so it shows the OID too. */
    private static byte[] unknownIdentifier(String version) throws Exception {
        return replaced(
                deathNotice(version, "CDA_Perinataalsurma_pohjuse_teatis"),
                "(?s)(<patientRole[^>]*>.*?<id root=\")[^\"]*\"",
                "$11.2.3.4\"");
    }

    /** The perinatal notice with a phone, an e-mail and a fax of the institution, which no published sample has. */
    private static byte[] institutionContacts(String version) throws Exception {
        return replaced(
                deathNotice(version, "CDA_Perinataalsurma_pohjuse_teatis"),
                "(?s)(<representedOrganization[^>]*>.*?</name>)",
                "$1<telecom value=\"tel:+3725000001\"/><telecom value=\"mailto:asutus@example.org\"/>"
                        + "<telecom value=\"fax:+3725000002\"/>");
    }

    @ParameterizedTest
    @ValueSource(strings = {"7.0", "8.0", "9.0"})
    void theDeathNoticesShowWhatTheirPublishedPagesShow(String version) throws Exception {
        String name = version + "/surmateatis.xsl";
        var documents = new ArrayList<byte[]>();
        for (String sample : DEATH_NOTICES) documents.add(deathNotice(version, sample));
        documents.add(unknownIdentifier(version));
        documents.add(institutionContacts(version));
        documents.add(placeAndInfant(version));
        for (byte[] cda : documents) {
            StrictEvidence.compare(name, cda);
            Document doc = strict(cda);
            assertTrue(doc.select("script,style,input,label,img,a,form,[id],[style],[onclick],[href]")
                    .isEmpty());
            assertFalse(doc.body().text().contains("E-TERVIS"));
        }
        assertEquals(Set.of(), StrictEvidence.unreached(name, documents), name);
        assertTrue(strict(unknownIdentifier(version)).body().text().contains("OID: 1.2.3.4"));
        String contacts = strict(institutionContacts(version)).body().text();
        for (String contact : List.of("+3725000001", "asutus@example.org", "+3725000002")) {
            assertTrue(contacts.contains(contact), contact);
        }

        String both = strict(placeAndInfant(version)).body().text();
        int at = -1;
        for (String part : List.of(
                "Surmakoht:",
                "Asutus: Sihtasutus Põhja-Eesti Regionaalhaigla (90006399)",
                "Allüksus I järelravi osakond",
                "Suremispaiga täpsustus: täpsustus",
                "Mass surma põhjuse tuvastamisel",
                "3450 g jah ajaline 2 39 nädalat")) {
            int next = both.indexOf(part, at + 1);
            assertTrue(next > at, part + " after the part before it: " + both);
            at = next;
        }
    }

    /** The perinatal notice with the place of death of the death notice; no published sample has both. */
    private static byte[] placeAndInfant(String version) throws Exception {
        String notice = new String(deathNotice(version, "CDA_Surmateatis"), StandardCharsets.UTF_8);
        int code = notice.indexOf("<code code=\"313384009\"");
        int start = notice.lastIndexOf("<entry", code);
        int end = notice.indexOf("</entry>", notice.indexOf("typeCode=\"LOC\"", code)) + "</entry>".length();
        String place = notice.substring(start, end);
        assertTrue(code > 0 && place.contains("additionalLocator"), "the place of death");
        String cda = new String(deathNotice(version, "CDA_Perinataalsurma_pohjuse_teatis"), StandardCharsets.UTF_8);
        int entry = cda.indexOf("<entry", cda.indexOf("<structuredBody"));
        return (cda.substring(0, entry) + place + cda.substring(entry)).getBytes(StandardCharsets.UTF_8);
    }

    /** The published page sets these values apart by column widths, which strict leaves out: each keeps its own cell. */
    @ParameterizedTest
    @ValueSource(strings = {"7.0", "8.0", "9.0"})
    void theInfantDetailsStayInCellsOfTheirOwn(String version) throws Exception {
        Document doc = strict(deathNotice(version, "CDA_Perinataalsurma_pohjuse_teatis"));
        var rows = doc.select("tr:has(> th:contains(Sündis matsereerunult))")
                .first()
                .parent()
                .children();
        assertEquals(
                List.of(
                        "Mass surma põhjuse tuvastamisel",
                        "Sündis matsereerunult",
                        "Vastsündinu ajalisus",
                        "Sündinud laste arv",
                        "Raseduskestus sünnihetkel"),
                rows.get(0).children().eachText());
        assertEquals(
                List.of("3450 g", "jah", "ajaline", "2", "39 nädalat"),
                rows.get(1).children().eachText());
    }

    /**
     * Infant details without a single value: the page draws their table 0% wide. It would hold nothing, but a width of
     * zero is none a reviewer can accept, so the document is refused.
     */
    @ParameterizedTest
    @ValueSource(strings = {"7.0", "8.0", "9.0"})
    void infantDetailsWithoutAnyValueAreRefused(String version) throws Exception {
        byte[] cda = infantDetailsWithoutValues(version);
        String page = CdaStylesheets.render(cda, CdaStylesheets.Scripts.KEEP).html();
        assertTrue(page.contains("style=\"width: 0%\""), "the case the test is about");
        var refusal =
                assertThrows(CdaXmlException.class, () -> CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS));
        assertEquals("UNSAFE_FIDELITY", refusal.getMessage());
    }

    /** A notice that says nothing about the infant has no such table, so the refusal above does not touch it. */
    @ParameterizedTest
    @ValueSource(strings = {"7.0", "8.0", "9.0"})
    void aNoticeWithoutInfantDetailsIsShown(String version) throws Exception {
        byte[] cda = deathNotice(version, "CDA_Perinataalsurma_pohjuse_teatis");
        for (String code : List.of("198901003", "57891003", "366323009", "246435002", "27113001")) {
            cda = replaced(cda, "code=\"" + code + "\"", "code=\"0\"");
        }
        StrictEvidence.compare(version + "/surmateatis.xsl", cda);
        assertFalse(strict(cda).body().text().contains("Imiku surma täpsustavad andmed"));
    }

    private static byte[] infantDetailsWithoutValues(String version) throws Exception {
        byte[] cda = deathNotice(version, "CDA_Perinataalsurma_pohjuse_teatis");
        cda = replaced(cda, "code=\"198901003\"", "code=\"0\"");
        for (String code : List.of("57891003", "366323009", "246435002", "27113001")) {
            cda = replaced(cda, "(?s)(<code code=\"" + code + "\"[^>]*/>)((?:\\s|<!--.*?-->)*)<value[^>]*/>", "$1$2");
        }
        return cda;
    }

    /** As StrictPilotTest.outputsMatchTheirDraftReferences, for these entries. */
    @Test
    void outputsMatchTheirDraftReferences() throws Exception {
        Path root = Path.of(System.getProperty("forge.cda.reference"));
        boolean update = Boolean.getBoolean("forge.cda.reference.update");
        var cases = new LinkedHashMap<Path, byte[]>();
        for (String version : List.of("6.0", "7.0", "8.0", "9.0")) {
            Path folder = root.resolve(version + "-immuniseerimiseTeatis");
            cases.put(folder.resolve("CDA_Immuniseerimise_teatis.html"), notice(version));
            cases.put(folder.resolve("CDA_Tervisekontroll_immuniseerimise_teatis.html"), formerNotice(version));
            cases.put(root.resolve(version + "-immuniseerimispass/CDA_Immuniseerimispass.html"), passport(version));
        }
        cases.put(root.resolve("6.1-tsk/CDA_TSK_KM_1.html"), tsk("6.1"));
        cases.put(root.resolve("7.0-tsk/CDA_TSK_KM_1.html"), tsk("7.0"));
        for (String version : List.of("7.0", "8.0", "9.0")) {
            for (String sample : DEATH_NOTICES) {
                cases.put(root.resolve(version + "-surmateatis/" + sample + ".html"), deathNotice(version, sample));
            }
        }
        for (var c : cases.entrySet()) {
            String html = CdaStylesheets.renderStrict(c.getValue(), StrictEvidence.OPTIONS)
                    .html();
            if (update) {
                Files.createDirectories(c.getKey().getParent());
                Files.writeString(c.getKey(), html, StandardCharsets.UTF_8);
            } else {
                assertTrue(Files.exists(c.getKey()), c.getKey() + " is missing; run with -Pforge.cda.reference.update");
                assertEquals(
                        Files.readString(c.getKey(), StandardCharsets.UTF_8),
                        html,
                        c.getKey().toString());
            }
        }
    }
}
