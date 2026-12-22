package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Set;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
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
        byte[] cda = StrictEvidence.naming(tsk("7.0"), "6.1/tsk.xsl");
        assertThrows(CdaXmlException.class, () -> CdaStylesheets.render(cda, CdaStylesheets.Scripts.KEEP));
        var refusal =
                assertThrows(CdaXmlException.class, () -> CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS));
        assertEquals("RENDER_FAILED", refusal.getMessage());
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
        for (String control : List.of("Näita kõiki andmeid", "Täiendvaade", "Vaata allikat", "Milliseid andmeid")) {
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
    }

    /** The regrouped table has no heading on the published page either, only the link that opens it. */
    @ParameterizedTest
    @ValueSource(strings = {"6.0", "7.0", "8.0", "9.0"})
    void thePassportKeepsItsPublishedHeadings(String version) throws Exception {
        assertEquals(
                List.of("Immuniseerimispass", "Passport of Immunization"),
                strict(passport(version)).select("h1").eachText());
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
