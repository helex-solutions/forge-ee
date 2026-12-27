package org.helex.forge.cda.xsl;

import static org.helex.forge.cda.xsl.StrictEvidence.OPTIONS;
import static org.helex.forge.cda.xsl.StrictEvidence.compare;
import static org.helex.forge.cda.xsl.StrictEvidence.compareMarks;
import static org.helex.forge.cda.xsl.StrictEvidence.naming;
import static org.helex.forge.cda.xsl.StrictEvidence.read;
import static org.helex.forge.cda.xsl.StrictEvidence.renamed;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import javax.xml.XMLConstants;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.transform.OutputKeys;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.dom.DOMSource;
import javax.xml.transform.stream.StreamResult;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.Jsoup;
import org.junit.jupiter.api.Test;
import org.w3c.dom.Element;

/**
 * The pilot entries, 8.1/epikriis.xsl and 9.0/saatekiri.xsl, against forge-ee's sample documents. The comparison is
 * the evidence the catalogue changes only what it says it changes: the instrumented stylesheet shows a reader exactly
 * what the published one shows, and the strict output is that text without the DROP sites.
 */
class StrictPilotTest {
    private static final String ENTRY = "8.1/epikriis.xsl";
    private static final String REFERRAL = "9.0/saatekiri.xsl";
    private static final String[] REFERRALS = {
        "saatekiri_analuusile.xml", "saatekiri_protseduurile.xml", "saatekiri_uuringule.xml"
    };

    private static byte[] sample() throws Exception {
        return Files.readAllBytes(Path.of(System.getProperty("forge.cda.samples"), "CDA_Epikriis.xml"));
    }

    /** A synthetic lab case (scripts/cda/make-lab-view-cases.py), in an 8.1 epikriis or 9.0 saatekiri frame. */
    static byte[] labCase(String name) throws Exception {
        try (InputStream in = StrictPilotTest.class.getResourceAsStream(
                "/org/helex/forge/cda/xsl/strict-labs/cases/" + name + ".xml")) {
            return in.readAllBytes();
        }
    }

    private static byte[] referral(String name) throws Exception {
        return Files.readAllBytes(Path.of(System.getProperty("forge.cda.samples"), "referral", name));
    }

    /** The sample without its lab section, the part of 8.1 epikriis the published page fills in by script. */
    private static byte[] withoutLabs() throws Exception {
        DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
        factory.setNamespaceAware(true);
        factory.setFeature(XMLConstants.FEATURE_SECURE_PROCESSING, true);
        factory.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
        var doc = factory.newDocumentBuilder().parse(new ByteArrayInputStream(sample()));
        var codes = doc.getElementsByTagNameNS("urn:hl7-org:v3", "code");
        int removed = 0;
        for (int i = codes.getLength() - 1; i >= 0; i--) {
            Element code = (Element) codes.item(i);
            Element section = (Element) code.getParentNode();
            if ("ANA".equals(code.getAttribute("code"))
                    && "section".equals(section.getLocalName())
                    && "component".equals(section.getParentNode().getLocalName())
                    && "structuredBody"
                            .equals(section.getParentNode().getParentNode().getLocalName())) {
                section.getParentNode().getParentNode().removeChild(section.getParentNode());
                removed++;
            }
        }
        assertEquals(1, removed);
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        var identity = TransformerFactory.newDefaultInstance().newTransformer();
        identity.setOutputProperty(OutputKeys.ENCODING, "UTF-8");
        identity.transform(new DOMSource(doc), new StreamResult(out));
        return out.toByteArray();
    }

    @Test
    void theSampleWithLabResultsRendersTheServerSideLabTable() throws Exception {
        var result = CdaStylesheets.renderStrict(sample(), OPTIONS);
        var doc = Jsoup.parse(result.html());
        assertTrue(doc.select("script,style,input,label,img,a,form,[id],[style],[onclick],[href]")
                .isEmpty());
        var tables = LabTable.fromStrict(doc.body(), java.util.List.of());
        assertEquals(1, tables.size());
        assertTrue(tables.get(0).groups().size() > 1, "the sample's lab groups");
        // The table itself is compared with what the published script draws in LabViewEquivalenceTest.
        assertFalse(result.html().contains("{analyse"), "no unfilled placeholder");
    }

    /**
     * A lab result that nobody can compare with its reference: a result without a mark reads as normal, so the words
     * stand in its cell and the reference beside it as published. Beside several references the number itself is not in
     * doubt: it stands with the word that it was not compared.
     */
    @Test
    void aLabResultThatCannotBeComparedGivesWay() throws Exception {
        String words = StrictParts.Words.EST.part;
        for (var row : java.util.Map.of(
                        "defect-two-ranges", "Hemoglobiin 125 [võrdlemata] g/L " + words,
                        "defect-bound-not-number", "interval against an exponent bound " + words + " 1 - 2e1",
                        "defect-ratio-opposite", ">=1:80 " + words + " <=1:40")
                .entrySet()) {
            var page = CdaStylesheets.renderStrict(labCase(row.getKey()), OPTIONS);
            var doc = Jsoup.parse(page.html());
            assertTrue(doc.select("tr").eachText().contains(row.getValue() + " 16.05.2014 10:30"), row.getKey());
            assertEquals(1, page.unprocessedParts(), row.getKey());
        }
        assertEquals(
                0,
                CdaStylesheets.renderStrict(labCase("twin-two-ranges"), OPTIONS).unprocessedParts());
    }

    /** The official lab answer, its v8 statuses at levels 1 and 2, in both pilot entries: the status text is shown. */
    @Test
    void anOfficialLabAnswerShowsItsStatuses() throws Exception {
        for (String name : new String[] {"answer-in-epikriis", "answer-in-referral"}) {
            var doc = Jsoup.parse(
                    CdaStylesheets.renderStrict(labCase(name), OPTIONS).html());
            for (String analysis : new String[] {"MCH", "MCHC", "Pct"}) {
                var row = doc.select("tr:has(> td:matchesOwn(^\\s*" + analysis + "$))")
                        .first();
                assertNotNull(row, name + " " + analysis);
                assertEquals("tühistatud", row.child(1).text(), name + " " + analysis);
            }
            var kaalium = doc.select("tr:has(> td:matchesOwn(^\\s*Kaalium$))").first();
            assertNotNull(kaalium, name);
            assertEquals("katkestatud", kaalium.child(1).text(), name);
            assertFalse(doc.text().contains("undefined"), name);
        }
    }

    @Test
    void aDocumentWithoutLabsRendersWithItsIdentities() throws Exception {
        var result = CdaStylesheets.renderStrict(withoutLabs(), OPTIONS);
        assertEquals(ENTRY, result.entry());
        assertEquals("8.1", result.version());
        assertEquals("http://pub.e-tervis.ee/standards2/Standards/8.1/XSL/epikriis.xsl", result.declared());
        try (InputStream in = CdaStylesheets.class.getResourceAsStream(StrictCatalogue.RESOURCE)) {
            assertEquals(StrictCatalogue.sha256(in.readAllBytes()), result.resourceManifestSha256());
        }
        assertEquals(StrictRender.rendererVersion(), result.rendererVersion());
        String html = result.html();
        assertTrue(html.startsWith("<!DOCTYPE html>"));
        var doc = Jsoup.parse(html);
        assertTrue(doc.select("script,style,input,label,img,a,form,[id],[style],[onclick],[href]")
                .isEmpty());
        String text = doc.body().text();
        // KEEP: print-only and click-to-show clinical content is shown.
        assertTrue(text.contains("Digiloo haigusjuhtumi nr"), "document identifiers from the print header");
        assertTrue(text.contains("Haiglast lahkumise viis"), "discharge disposition shown only in print");
        // DROP: UI chrome is gone.
        assertFalse(text.contains("Kuva osakondades viibimine"), "the stays toggle link");
        assertFalse(text.contains("Väljavõte statsionaarsest epikriisist"), "the partial-print header");
        assertFalse(html.contains("showPrintOptions"));
    }

    @Test
    void instrumentationChangesNothingAReaderSeesAndStrictTextIsThatMinusDropSites() throws Exception {
        compare(ENTRY, withoutLabs());
        compare(ENTRY, sample());
        for (String name : REFERRALS) compare(REFERRAL, referral(name));
        compare(REFERRAL, labCase("9.0-levels"));
    }

    /** Every other entry's own samples, by document: what the published page shows, the strict page shows. */
    @Test
    void everySampleOfTheOtherVersionsShowsWhatItsPublishedPageShows() throws Exception {
        for (var sample : OWN_SAMPLES.entrySet()) compare(sample.getValue(), read(sample.getKey()));
    }

    private static final java.util.Map<String, String> OWN_SAMPLES = java.util.Map.ofEntries(
            java.util.Map.entry("readable/EPICRISIS_INPATIENT_V8.xml", "7.0/epikriis.xsl"),
            java.util.Map.entry("readable/EPICRISIS_INPATIENT_V9.xml", "8.0/epikriis.xsl"),
            java.util.Map.entry("readable/REFERRAL_INPATIENT_V2.xml", "7.0/saatekiri.xsl"),
            java.util.Map.entry("readable/REFERRAL_NURSING_V2.xml", "7.0/saatekiri.xsl"),
            java.util.Map.entry("readable/REFERRAL_OUTPATIENT_V3.xml", "7.0/saatekiri.xsl"),
            java.util.Map.entry("readable/REFERRAL_EXAMINATION_V2.xml", "8.0/saatekiri.xsl"),
            java.util.Map.entry("readable/REFERRAL_E_CONSULTATION_V4.xml", "8.0/saatekiri.xsl"),
            java.util.Map.entry("readable/REFERRAL_INPATIENT_V3.xml", "8.0/saatekiri.xsl"),
            java.util.Map.entry("readable/REFERRAL_NURSING_V3.xml", "8.0/saatekiri.xsl"),
            java.util.Map.entry("readable/REFERRAL_OUTPATIENT_V4.xml", "8.0/saatekiri.xsl"),
            java.util.Map.entry("readable/REFERRAL_E_CONSULTATION_V5.xml", "8.1/saatekiri.xsl"),
            java.util.Map.entry("referral/Saatekiri_ambulatoorsele_vastuvotule.xml", "8.1/saatekiri.xsl"),
            java.util.Map.entry("referral/Saatekiri_haiglaravile.xml", "8.1/saatekiri.xsl"),
            java.util.Map.entry("referral/Saatekiri_e-konsultatsioonile.xml", "8.2/saatekiri.xsl"),
            java.util.Map.entry("referral/Saatekiri_oendusabiteenusele.xml", "8.2/saatekiri.xsl"));

    /**
     * Two 8.0 samples name a relative path, with the published 8.0 address commented out: refused as they are, and
     * shown like their page once they name the published stylesheet.
     */
    @Test
    void aRelativeStylesheetIsRefusedAndThePublishedOneShowsWhatItsPageShows() throws Exception {
        for (String name : new String[] {"REFERRAL_ANALYSIS_V2", "REFERRAL_PROCEDURE_V2"}) {
            byte[] cda = read("readable/" + name + ".xml");
            assertEquals(
                    "UNSUPPORTED_STYLESHEET",
                    assertThrows(
                                    org.helex.forge.cda.CdaXmlException.class,
                                    () -> CdaStylesheets.renderStrict(cda, OPTIONS))
                            .getMessage());
            String xml = new String(cda, StandardCharsets.UTF_8);
            String live = "<?xml-stylesheet type=\"text/xsl\" href=\"../../Schema/XSL/saatekiri.xsl\"?>";
            assertTrue(xml.contains(live), name);
            compare(
                    "8.0/saatekiri.xsl",
                    xml.replace(
                                    live,
                                    "<?xml-stylesheet type=\"text/xsl\" href=\"http://pub.e-tervis.ee/standards2/Standards/8.0/XSL/saatekiri.xsl\"?>")
                            .getBytes(StandardCharsets.UTF_8));
        }
    }

    /**
     * The versions no sample names (epikriis 4.0 to 6.0 and 9.0, saatekiri 6.0 and 6.1), on samples of a neighbouring
     * version made to name them. That shows the classification loses nothing of what these pages draw for such a
     * document; it is no evidence about real documents of these versions.
     */
    @Test
    void versionsWithoutASampleShowWhatTheirPageShowsForANeighboursSample() throws Exception {
        for (String version : new String[] {"4.0", "5.0", "5.1", "5.2", "6.0"}) {
            String entry = version + "/epikriis.xsl";
            compare(entry, renamed(read("readable/EPICRISIS_INPATIENT_V8.xml"), "7.0/epikriis.xsl", entry));
        }
        compare("9.0/epikriis.xsl", renamed(withoutLabs(), ENTRY, "9.0/epikriis.xsl"));
        compare("9.0/epikriis.xsl", renamed(sample(), ENTRY, "9.0/epikriis.xsl"));
        for (String version : new String[] {"6.0", "6.1"}) {
            String entry = version + "/saatekiri.xsl";
            for (String name : new String[] {"REFERRAL_INPATIENT_V2", "REFERRAL_NURSING_V2", "REFERRAL_OUTPATIENT_V3"})
                compare(entry, renamed(read("readable/" + name + ".xml"), "7.0/saatekiri.xsl", entry));
        }
    }

    /**
     * The older epicrises mark an abnormal lab result only by the colour of a class their stylesheet computes. That of
     * 4.0 leaves out a result given as bounds, {@code >500} beside {@code <41}, which is certainly outside (rule 24).
     */
    @Test
    void anAbnormalLabResultOfAnOlderEpicrisisIsMarkedInText() throws Exception {
        byte[] sample = read("readable/EPICRISIS_INPATIENT_V8.xml");
        for (String version : new String[] {"4.0", "5.0", "5.1", "5.2"}) {
            String entry = version + "/epikriis.xsl";
            int marked = compareMarks(
                    entry,
                    naming(sample, entry),
                    ".abnormal-analysis-value, .abnormal_analysis_value",
                    version.equals("4.0") ? new String[] {">500"} : new String[0]);
            assertEquals(version.equals("4.0") ? 3 : 5, marked, entry);
        }
    }

    /** An abnormal finding carries the text marker, one that is not carries none (HTML policy rule 12). */
    @Test
    void anAbnormalObjectiveFindingIsMarkedInText() throws Exception {
        for (String[] c : new String[][] {
            {"referral/Saatekiri_haiglaravile.xml", "8.1"}, {"readable/REFERRAL_OUTPATIENT_V3.xml", "7.0"}
        }) {
            String xml = new String(read(c[0]), StandardCharsets.UTF_8);
            var finding = java.util.regex.Pattern.compile("(<interpretationCode[^>]*code=\")FINDING(\")");
            int published = Jsoup.parse(
                            CdaStylesheets.render(xml.getBytes(StandardCharsets.UTF_8), CdaStylesheets.Scripts.KEEP)
                                    .html())
                    .select("td.red-left-border")
                    .size();
            assertTrue(published > 0, c[0] + " has an abnormal finding");
            assertEquals(published, markedFindings(xml), c[0]);
            String none = finding.matcher(xml).replaceAll("$1NOFINDING$2");
            assertFalse(none.equals(xml));
            assertEquals(0, markedFindings(none), c[0]);
        }
    }

    private static int markedFindings(String xml) {
        var doc = Jsoup.parse(CdaStylesheets.renderStrict(xml.getBytes(StandardCharsets.UTF_8), OPTIONS)
                .html());
        var heading = doc.select("h2:containsOwn(Objektiivne leid)").first();
        assertNotNull(heading);
        int marked = 0;
        for (var cell : heading.parent().select("td"))
            if (cell.wholeText().endsWith(StrictHtmlReconstructor.ABNORMAL_MARKER)) marked++;
        return marked;
    }

    /**
     * The published files a lab module stands for, by their path under the version's folder: the lab script and its
     * template, or the entry itself where the page holds both. A new module, or a module that serves another script,
     * adds a line.
     */
    private record LabPin(String module, java.util.Map<String, String> files) {
        boolean isPinnedBy(StrictCatalogue.Entry entry) {
            String version = entry.name().substring(0, entry.name().indexOf('/') + 1);
            return entry.modules().contains(module)
                    && files.entrySet().stream()
                            .allMatch(file ->
                                    file.getValue().equals(entry.resources().get(version + file.getKey())));
        }
    }

    private static final String TSK_80 = "fe37f0679694254e7901393f7f6849579867e31697a7cfe7504a2b0b4da64086";
    /** 8.1, 8.2 and 9.0 are one file. */
    private static final String TSK_81 = "e92b53e98ab40a305b301e60b732cfc3a8f3c3d7caea42be720b1623484b845f";

    private static final String TSK_T_80 = "75f04952d71faadc6fc0575cfab5bdedbbf9588dfdb48163636eeed088fe96b0";
    private static final String TSK_T_81 = "5562f40161dc6ce0c1c81d91fbba24e9f7f5590929fbca0cc9595a9106d4f585";

    private static final java.util.List<LabPin> LAB_PINS = java.util.List.of(
            new LabPin(
                    "strict/labs.xsl",
                    java.util.Map.of(
                            "common/js/analysis.js.xsl",
                            "5901bfd47828e1d5a74ac2dba12708ed22fcb3a640a10498d6d44b0ab5c112dd",
                            "common/templates/analysis-template.xsl",
                            "0ec10fd1da1667b083ee68cb4987f098310dbc076aae92e71b91b72ced92d57a")),
            new LabPin(
                    "strict/labs-8.0.xsl",
                    java.util.Map.of(
                            "common/js/analysis.js.xsl",
                            "5fb618dec35ed4728ca387193046830e8482ed90449e282ab8a3e84cf9b81dfd",
                            "common/templates/analysis-template.xsl",
                            "ad9b219e8892d41d1631ab2a39e8e52f675559cfee05c557f3c9f9a7d3d4da53")),
            new LabPin(
                    "strict/labs-birth.xsl",
                    java.util.Map.of(
                            "common/js/generic-analysis.js.xsl",
                            "d78a1db91667ef1e187a9d8833343e2dc0f248de721d9c3afda2a6ed4d40048e",
                            "common/templates/generic-analysis-template.xsl",
                            "e767f356cadc08707c06f3e313a7897b5fbb9cf0ceae087207232df891593f06")),
            new LabPin(
                    "strict/labs-answer.xsl",
                    java.util.Map.of(
                            "vastusSaatekirjale.xsl",
                            "028ce16541dac5f4dfa2f1c38ed323913630df729b4f34dfe0ee3176c569ff8e")),
            new LabPin(
                    "strict/labs-answer.xsl",
                    java.util.Map.of(
                            "vastusSaatekirjale.xsl",
                            "0d7e9d6e32e8b0ad645f26cbb4cc46889f2a1f4489dfc8ff284ee2735d9b27e2")),
            // tsk.xsl holds its lab script and its lab template itself.
            new LabPin("strict/labs-tsk.xsl", java.util.Map.of("tsk.xsl", TSK_80)),
            new LabPin("strict/labs-tsk-8.0.xsl", java.util.Map.of("tsk.xsl", TSK_80)),
            new LabPin("strict/labs-tsk.xsl", java.util.Map.of("tsk.xsl", TSK_81)),
            // So does tsk_t.xsl; StrictTskTTest compares its table with the one it draws.
            new LabPin("strict/labs-tsk.xsl", java.util.Map.of("tsk_t.xsl", TSK_T_80)),
            new LabPin("strict/labs-tsk-8.0.xsl", java.util.Map.of("tsk_t.xsl", TSK_T_80)),
            new LabPin("strict/labs-tsk.xsl", java.util.Map.of("tsk_t.xsl", TSK_T_81)));

    /** A lab module stands for one lab script and template: an entry that uses it must pin exactly those bytes. */
    @Test
    void everyEntryPinsTheLabScriptAndTemplateItsModulePorts() {
        var used = new java.util.HashSet<LabPin>();
        for (var entry : StrictCatalogue.pinned().entries().values()) {
            for (String module : entry.modules()) {
                if (!module.startsWith("strict/labs")) continue;
                var pins = LAB_PINS.stream()
                        .filter(pin -> pin.module().equals(module) && pin.isPinnedBy(entry))
                        .toList();
                assertEquals(1, pins.size(), entry.name() + " uses " + module + " for a script it does not port");
                used.addAll(pins);
            }
            // The published lab scripts, whatever their digest: without a module the page's table would be missing.
            for (String file : entry.resources().keySet()) {
                if (!file.endsWith("/analysis.js.xsl") && !file.endsWith("/generic-analysis.js.xsl")) continue;
                assertTrue(
                        entry.modules().stream().anyMatch(m -> m.startsWith("strict/labs")),
                        entry.name() + " has the lab script " + file + " and no lab module");
            }
        }
        assertEquals(new java.util.HashSet<>(LAB_PINS), used, "a line no entry uses is stale");
    }

    /**
     * The draft reference outputs: the strict HTML of every rendering pilot document, byte for byte. They prove the
     * output is stable and give the clinical review (AC3) a file to open; they are not approved as correct. After a
     * reviewed change, rewrite them with {@code ./gradlew :forge-ee-xsl:test -Pforge.cda.reference.update}.
     */
    @Test
    void outputsMatchTheirDraftReferences() throws Exception {
        Path root = Path.of(System.getProperty("forge.cda.reference"));
        boolean update = Boolean.getBoolean("forge.cda.reference.update");
        var cases = new java.util.LinkedHashMap<Path, byte[]>();
        cases.put(root.resolve("8.1-epikriis/CDA_Epikriis-without-ANA.html"), withoutLabs());
        cases.put(root.resolve("8.1-epikriis/CDA_Epikriis.html"), sample());
        cases.put(root.resolve("8.1-epikriis/lab-levels.html"), labCase("levels"));
        cases.put(root.resolve("9.0-saatekiri/lab-levels.html"), labCase("9.0-levels"));
        // The status correction (owner decision 2026-12-16), as a reader sees it.
        cases.put(root.resolve("8.1-epikriis/lab-statuses.html"), labCase("defect-status-flags"));
        cases.put(root.resolve("8.1-epikriis/lab-answer.html"), labCase("answer-in-epikriis"));
        for (var own : OWN_SAMPLES.entrySet()) {
            String file = own.getKey().substring(own.getKey().lastIndexOf('/') + 1);
            cases.put(
                    root.resolve(own.getValue().replace('/', '-').replace(".xsl", "/") + file.replace(".xml", ".html")),
                    read(own.getKey()));
        }
        for (String name : REFERRALS) {
            cases.put(root.resolve("9.0-saatekiri/" + name.replace(".xml", ".html")), referral(name));
        }
        // No published 9.0 referral has a pathology section (HTML policy rules 17 to 19).
        try (var in = StrictPilotTest.class.getResourceAsStream(
                "/org/helex/forge/cda/xsl/strict-pages/cases/synthetic/referral_pathology.xml")) {
            cases.put(root.resolve("9.0-saatekiri/referral_pathology.html"), in.readAllBytes());
        }
        for (var c : cases.entrySet()) {
            byte[] html =
                    CdaStylesheets.renderStrict(c.getValue(), OPTIONS).html().getBytes(StandardCharsets.UTF_8);
            if (update) {
                Files.createDirectories(c.getKey().getParent());
                Files.write(c.getKey(), html);
            } else {
                assertTrue(Files.exists(c.getKey()), c.getKey() + " is missing; run with -Pforge.cda.reference.update");
                assertEquals(
                        Files.readString(c.getKey(), StandardCharsets.UTF_8),
                        new String(html, StandardCharsets.UTF_8),
                        c.getKey().toString());
            }
        }
    }

    @Test
    void realReferralSamplesRenderTheirServerSideLabTable() throws Exception {
        var result = CdaStylesheets.renderStrict(referral("saatekiri_analuusile.xml"), OPTIONS);
        assertEquals("9.0", result.version());
        assertEquals("http://pub.e-tervis.ee/standards2/Standards/9.0/XSL/saatekiri.xsl", result.declared());
        var doc = Jsoup.parse(result.html());
        assertTrue(doc.select("script,style,input,label,img,a,form,[id],[style],[onclick],[href]")
                .isEmpty());
        String text = doc.body().text();
        assertTrue(text.contains("Saatekiri analüüsile nr 12345 versioon 1"), "identifiers from the print header");
        assertTrue(text.contains("Vastus (01.05.06)"), "lab table header");
        assertTrue(text.contains("12:31 - 21.0"), "lab value");
        assertEquals("3", doc.select("td:containsOwn(Vere hapniku staatus)").attr("rowspan"));
        assertFalse(text.contains("Väljavõte:"), "the partial-print header");
        assertFalse(text.contains("Print"), "the side bar print menu");
    }

    @Test
    void reportsNothingOnStandardError() throws Exception {
        // Saxon warns about these stylesheets at run time (ambiguous rules, suspicious paths), naming document
        // locations; the strict path must say nothing anywhere.
        byte[] parts = labCase("defect-two-ranges");
        byte[] failing = (new String(sample(), StandardCharsets.UTF_8) + "<?x a --?>").getBytes(StandardCharsets.UTF_8);
        byte[] rendering = sample();
        var captured = new ByteArrayOutputStream();
        var original = System.err;
        System.setErr(new java.io.PrintStream(captured, true, java.nio.charset.StandardCharsets.UTF_8));
        try {
            assertThrows(CdaXmlException.class, () -> CdaStylesheets.renderStrict(failing, OPTIONS));
            CdaStylesheets.renderStrict(parts, OPTIONS);
            CdaStylesheets.renderStrict(rendering, OPTIONS);
        } finally {
            System.setErr(original);
        }
        assertEquals("", captured.toString(java.nio.charset.StandardCharsets.UTF_8));
    }

    @Test
    void everyPilotRecordStillNamesItsSite() throws Exception {
        StrictCatalogue catalogue = StrictCatalogue.pinned();
        for (var entry : catalogue.entries().values()) {
            if (!entry.renders()) continue;
            int applied = 0;
            for (var resource : entry.resources().entrySet()) {
                byte[] bytes;
                try (InputStream in =
                        CdaStylesheets.class.getResourceAsStream(CdaStylesheets.XSL_ROOT + resource.getKey())) {
                    bytes = in.readAllBytes();
                }
                assertEquals(resource.getValue(), StrictCatalogue.sha256(bytes), resource.getKey());
                // A vocabulary that the page looks up is no stylesheet.
                if (resource.getKey().endsWith(".xml")) continue;
                var records = entry.recordsFor(resource.getKey());
                StrictInstrumenter.instrument(
                        CdaStylesheets.dialect(bytes, resource.getKey()),
                        records,
                        resource.getKey().equals(entry.name()),
                        true);
                applied += records.size();
            }
            assertEquals(entry.records().size(), applied, entry.name());
        }
    }

    /** The analysis referral with its reason replaced: the stylesheet copies the content element with its attributes. */
    private static byte[] referralReason(String content) throws Exception {
        String xml = new String(referral(REFERRALS[0]), StandardCharsets.UTF_8);
        java.util.regex.Matcher m = java.util.regex.Pattern.compile(
                        "<content ID=\"REFCAUSE\">.*?</content>", java.util.regex.Pattern.DOTALL)
                .matcher(xml);
        assertTrue(m.find());
        return (xml.substring(0, m.start()) + content + xml.substring(m.end())).getBytes(StandardCharsets.UTF_8);
    }

    /** How many parts gave way. Nothing of them is on the page, and the page says so at the top. */
    private static int givesWay(byte[] cda) {
        var page = CdaStylesheets.renderStrict(cda, OPTIONS);
        String text = Jsoup.parse(page.html()).body().text();
        for (String gone : new String[] {"MITTE", "kiireloomuline", "1 mmol"})
            assertFalse(page.html().contains(gone), gone);
        assertTrue(text.startsWith(StrictParts.Words.EST.topLine), text);
        return page.unprocessedParts();
    }

    private static String strictFailure(byte[] cda) {
        return assertThrows(CdaXmlException.class, () -> CdaStylesheets.renderStrict(cda, OPTIONS))
                .getMessage();
    }

    @Test
    void aPartWithAStyleOutsideTheAllowlistGivesWayAndABareStyleCodeRenders() throws Exception {
        // 9.0 saatekiri.xsl writes the list's styleCode into each item's style; copy-of keeps a content's own style.
        for (String hostile : new String[] {
            "font-size:0",
            "opacity:0",
            "color:transparent",
            "display:list-item",
            "unicode-bidi:bidi-override;direction:rtl",
            "display:block!important"
        }) {
            assertEquals(
                    1,
                    givesWay(referralReason("<content ID=\"REFCAUSE\"><footnote>" + "<list styleCode=\"" + hostile
                            + "\"><item>MITTE kiireloomuline</item></list></footnote></content>")),
                    hostile);
            assertEquals(
                    1,
                    givesWay(referralReason("<content ID=\"REFCAUSE\"><footnote><list>"
                            + "<item><content style=\"" + hostile
                            + "\">MITTE</content> kiireloomuline</item></list></footnote>"
                            + "</content>")),
                    hostile);
        }
        String text = Jsoup.parse(CdaStylesheets.renderStrict(
                                referralReason(
                                        "<content ID=\"REFCAUSE\"><footnote>"
                                                + "<list styleCode=\"Bold\"><item>MITTE kiireloomuline</item></list></footnote></content>"),
                                OPTIONS)
                        .html())
                .body()
                .text();
        assertTrue(text.contains("MITTE kiireloomuline"), text);
    }

    /**
     * HTML policy rule 20, from the document to the page: the words stand in the place of the part, in the language of
     * the document, with one line at the top. Everything else is, to the byte, the page of the document without the
     * problem, so every other value keeps its row and its heading.
     */
    @Test
    void onlyThePartWithTheProblemDiffersFromThePageWithoutIt() throws Exception {
        String table = "<content ID=\"REFCAUSE\"><footnote><table><tbody><tr><td rowspan=\"2\">Aa1</td><td>Aa2</td>"
                + "<td>Aa3</td></tr><tr><td colspan=\"2\">Aa4</td></tr></tbody></table>"
                + "<list><item>Aa5</item><item>enne Aa6 pärast</item></list></footnote></content>";
        String sample = new String(referralReason(table), StandardCharsets.UTF_8);
        var parts = java.util.Map.of("Aa6", "enne Aa6 pärast");
        for (var bad : java.util.List.of(
                java.util.List.<String>of(),
                java.util.List.of("Aa1"),
                java.util.List.of("Aa2"),
                java.util.List.of("Aa4"),
                java.util.List.of("Aa5"),
                java.util.List.of("Aa6"),
                java.util.List.of("Aa3", "Aa5"))) {
            for (var language : java.util.List.of(
                    java.util.Map.entry("EST", StrictParts.Words.EST),
                    java.util.Map.entry("RUS", StrictParts.Words.RUS),
                    java.util.Map.entry("ENG", StrictParts.Words.ENG),
                    java.util.Map.entry("FIN", StrictParts.Words.EST),
                    java.util.Map.entry("", StrictParts.Words.EST))) {
                var element = java.util.regex.Pattern.compile("<languageCode[^>]*/>");
                assertTrue(element.matcher(sample).find());
                String xml = element.matcher(sample)
                        .replaceFirst(
                                language.getKey().isEmpty()
                                        ? ""
                                        : "<languageCode code=\"" + language.getKey() + "\"/>");
                var words = language.getValue();
                String expected = CdaStylesheets.renderStrict(xml.getBytes(StandardCharsets.UTF_8), OPTIONS)
                        .html();
                String broken = xml;
                for (String value : bad) {
                    String part = parts.getOrDefault(value, value);
                    assertEquals(2, expected.split(part, -1).length, part + " stands once on the page");
                    expected = expected.replace(part, words.part);
                    broken = broken.replace(value, "<content style=\"font-size:0\">MITTE</content> " + value);
                }
                var page = CdaStylesheets.renderStrict(broken.getBytes(StandardCharsets.UTF_8), OPTIONS);
                String where = bad + " " + language.getKey();
                assertEquals(bad.size(), page.unprocessedParts(), where);
                String html = page.html();
                if (!bad.isEmpty()) {
                    int top = html.indexOf(words.topLine);
                    assertTrue(top > 0 && html.indexOf(words.topLine, top + 1) < 0, where);
                    int start = html.lastIndexOf("<p", top);
                    html = html.substring(0, start) + html.substring(html.indexOf("</p>", top) + 4);
                }
                assertEquals(expected, html, where);
            }
        }
    }

    /** A host built against the release before this one compiles and reads the result unchanged. */
    @Test
    void theOldConstructorOfTheResultSaysThatNoPartGaveWay() {
        var constructors = CdaStylesheets.StrictRendered.class.getConstructors();
        assertEquals(2, constructors.length);
        assertEquals(0, new CdaStylesheets.StrictRendered("", "", "", "", "", "").unprocessedParts());
    }

    @Test
    void aCopiedDisplayBlockKeepsItsLine() throws Exception {
        var doc = Jsoup.parse(CdaStylesheets.renderStrict(
                        referralReason("<content ID=\"REFCAUSE\"><footnote><list>"
                                + "<item><content style=\"display:block\">Qx1</content><content style=\"display: Block;\">Zy0</content>"
                                + "</item></list></footnote></content>"),
                        OPTIONS)
                .html());
        assertFalse(doc.body().text().contains("Qx1Zy0"));
        assertTrue(doc.body().select("div").eachText().containsAll(java.util.List.of("Qx1", "Zy0")));
    }

    @Test
    void aPartWithAClassOrAnIdThePageActsOnGivesWay() throws Exception {
        // The page's CSS shows, hides or floats by class and by id (#analysis-table hides its fourth column), and its
        // scripts toggle div-uuring-N: carried, either would change what the page shows from what strict shows.
        for (String content : new String[] {
            "<content ID=\"REFCAUSE\" class=\"show-block\">x</content>",
            "<content ID=\"REFCAUSE\"><content CLASS=\"right\">x</content></content>",
            "<content ID=\"REFCAUSE\"><content ID=\"analysis-table\">x</content></content>",
            "<content ID=\"REFCAUSE\"><content ID=\"Analysis-Table\">x</content></content>",
            "<content ID=\"REFCAUSE\"><content id=\"div-uuring-1\">x</content></content>",
            "<content ID=\"REFCAUSE\"><content ID=\"print-select\">x</content></content>"
        }) {
            assertEquals(1, givesWay(referralReason(content)), content);
        }
        // The page finds the reason by its ID at one place of the text. An element round it hides it there, with an
        // attribute or without: strict shows no more and no less than the page.
        for (String around : new String[] {"<content>", "<content class=\"right\">", "<content ID=\"print-select\">"}) {
            byte[] wrapped =
                    referralReason(around + "<content ID=\"REFCAUSE\">MITTE <content>x</content></content></content>");
            assertFalse(CdaStylesheets.render(wrapped).html().contains("MITTE"), around);
            var page = CdaStylesheets.renderStrict(wrapped, OPTIONS);
            assertFalse(page.html().contains("MITTE"), around);
            assertEquals(0, page.unprocessedParts(), around);
        }
        // On the paragraph round it, the attribute takes the reason with a sign: the page still finds it by its ID.
        String paragraph = new String(
                        referralReason("<content ID=\"REFCAUSE\">MITTE <content>kiireloomuline</content></content>"),
                        StandardCharsets.UTF_8)
                .replaceFirst("<paragraph([^>]*>\\s*<content ID=\"REFCAUSE\")", "<paragraph class=\"right\"$1");
        assertTrue(paragraph.contains("<paragraph class=\"right\""));
        assertEquals(1, givesWay(paragraph.getBytes(StandardCharsets.UTF_8)));
        // On a table or a list it is the whole table or list, however many cells the page draws of it.
        for (String group : new String[] {
            "<table class=\"right\"><tbody><tr><td>MITTE</td><td>1</td></tr><tr><td>2</td><td/></tr></tbody></table>",
            "<table><tbody><tr class=\"right\"><td>MITTE</td><td>1</td></tr><tr><td>2</td><td/></tr></tbody></table>",
            "<table><colgroup><col class=\"right\"/></colgroup><tbody><tr><td>MITTE</td></tr></tbody></table>",
        }) {
            assertEquals(
                    1,
                    givesWay(
                            referralReason("<content ID=\"REFCAUSE\"><footnote><list><item>a</item><item><table><tbody>"
                                    + "<tr><td><paragraph>b</paragraph>" + group
                                    + "</td></tr></tbody></table></item></list>"
                                    + "</footnote></content>")),
                    group);
        }
        // In a coded entry or the header no place on the page is known: no page.
        String header = new String(referral(REFERRALS[0]), StandardCharsets.UTF_8)
                .replaceFirst("<recordTarget", "<recordTarget class=\"right\"");
        assertEquals(
                "UNSAFE_FIDELITY",
                assertThrows(
                                CdaXmlException.class,
                                () -> CdaStylesheets.renderStrict(header.getBytes(StandardCharsets.UTF_8), OPTIONS))
                        .getMessage());
        // An ID the page does not act on, as every real document carries, renders; so does a namespaced class.
        String text = Jsoup.parse(CdaStylesheets.renderStrict(
                                referralReason(
                                        "<content ID=\"REFCAUSE\">"
                                                + "<content ID=\"cause-2\" xmlns:x=\"urn:x\" x:class=\"right\">põhjus</content></content>"),
                                OPTIONS)
                        .html())
                .body()
                .text();
        assertTrue(text.contains("põhjus"), text);
    }

    @Test
    void aPartWithAPresentationalAttributeGivesWay() throws Exception {
        // Copied into the page, white text on white, a black cell under black text or a symbol font hides the value
        // (probed in Chrome); the strict page would show it plainly.
        for (String item : new String[] {
            "<font xmlns=\"\" color=\"#ffffff\">MITTE</font> kiireloomuline",
            "<font xmlns=\"\" COLOR=\"white\">MITTE</font> kiireloomuline",
            "<table xmlns=\"\"><tr><td bgcolor=\"#000\"><font color=\"#000\">MITTE</font></td></tr></table>",
            "<font xmlns=\"\" face=\"Wingdings\">MITTE</font> kiireloomuline",
            "<table xmlns=\"\" background=\"x.png\"><tr><td>MITTE</td></tr></table>"
        }) {
            assertEquals(
                    1,
                    givesWay(referralReason("<content ID=\"REFCAUSE\"><footnote><list>" + "<item>" + item
                            + "</item></list></footnote></content>")),
                    item);
        }
        // The same item without them renders.
        String text = Jsoup.parse(CdaStylesheets.renderStrict(
                                referralReason(
                                        "<content ID=\"REFCAUSE\"><footnote><list>"
                                                + "<item><font xmlns=\"\" size=\"2\">MITTE</font> kiireloomuline</item></list></footnote></content>"),
                                OPTIONS)
                        .html())
                .body()
                .text();
        assertTrue(text.contains("MITTE kiireloomuline"), text);
    }

    @Test
    void aPartWithALinkOrEmbedGivesWay() throws Exception {
        // Copied into the page, a link loads the document's own CSS (hiding what strict shows) and an embed draws.
        for (String item : new String[] {
            "<link xmlns=\"\" rel=\"stylesheet\" href=\"data:text/css,li{display:none}\"/>MITTE kiireloomuline",
            "<link rel=\"stylesheet\" href=\"data:text/css,li{display:none}\"/>MITTE kiireloomuline",
            "<embed xmlns=\"\" src=\"data:text/plain,x\"/>MITTE kiireloomuline"
        }) {
            assertEquals(
                    1,
                    givesWay(referralReason("<content ID=\"REFCAUSE\"><footnote><list><item>" + item
                            + "</item></list></footnote></content>")),
                    item);
        }
    }

    @Test
    void aPartABrowserDrawsWithoutItsContentGivesWay() throws Exception {
        // On the page "Kaalium MITTE usaldusväärne" would read "Kaalium usaldusväärne" (Chrome 159).
        for (String tag : new String[] {"fencedframe", "geolocation", "usermedia", "install"}) {
            assertEquals(
                    1,
                    givesWay(referralReason("<content ID=\"REFCAUSE\">x<footnote><list><item>Kaalium <" + tag
                            + ">MITTE </" + tag + ">usaldusväärne</item></list></footnote></content>")),
                    tag);
        }
    }

    @Test
    void aPartWithAFormNameOrATableOrCaptionAlignGivesWay() throws Exception {
        // A form's name replaces the document method the page's scripts call; align floats a table or moves its
        // caption below it.
        for (String item : new String[] {
            "Kaalium <form xmlns=\"\" name=\"createElement\">1</form> mmol",
            "Kaalium <FORM xmlns=\"\" NAME=\"getElementById\">1</FORM> mmol",
            "<table xmlns=\"\" align=\"right\"><tr><td>MITTE</td></tr></table>",
            "<table xmlns=\"\"><caption ALIGN=\"bottom\">MITTE</caption><tr><td>1</td></tr></table>",
            "<table><caption align=\"bottom\">MITTE</caption><tr><td>1</td></tr></table>"
        }) {
            assertEquals(
                    1,
                    givesWay(referralReason("<content ID=\"REFCAUSE\"><footnote><list><item>" + item
                            + "</item></list></footnote></content>")),
                    item);
        }
        // align on a cell moves text within it only, and a form without a name has nothing to replace.
        CdaStylesheets.renderStrict(
                referralReason("<content ID=\"REFCAUSE\"><footnote><list><item><table><tr><td align=\"right\">1"
                        + "</td></tr></table><form xmlns=\"\">2</form></item></list></footnote></content>"),
                OPTIONS);
    }

    @Test
    void aCopiedBlockInsideABdoReadsAsThePageOrItsParagraphGivesWay() throws Exception {
        var html = CdaStylesheets.renderStrict(
                        referralReason("<content ID=\"REFCAUSE\">Kaalium <bdo xmlns=\"\" dir=\"rtl\">1Qx2<span "
                                + "style=\"display:block\">0</span>Zy4"
                                + "</bdo> mmol</content>"),
                        OPTIONS)
                .html();
        // The reason sits in a span: the line is a div inside the bdo, a block as on the page, and the bdo stays open.
        var bdo = Jsoup.parse(html).selectFirst("bdo:contains(Qx2)");
        assertTrue(bdo != null && bdo.text().contains("Zy4") && bdo.selectFirst("div") != null, html);
        // The 8.1 epicrisis copies this narrative into its own p. On the page the line is a block, which the bdo does
        // not reverse (56); drawn between breaks inside the bdo it would read 65, so the paragraph gives way.
        String xml = new String(sample(), StandardCharsets.UTF_8);
        String site = "koos koormus- ja rahuoleku";
        int at = xml.indexOf(site, xml.indexOf(site) + 1);
        assertTrue(at > 0);
        for (String line : new String[] {"<span style=\"display:block\">56</span>", "<legend>56</legend>"}) {
            String changed = xml.substring(0, at) + "Kaalium <bdo xmlns=\"\" dir=\"rtl\">12" + line + "34</bdo> 1 mmol"
                    + xml.substring(at + site.length());
            assertEquals(1, givesWay(changed.getBytes(StandardCharsets.UTF_8)), line);
        }
    }

    @Test
    void aProcessingInstructionInsideTheDocumentFails() throws Exception {
        // The lab pages copy the document into an HTML comment; <?x a --?> is written as <?x a -->, which ends it, so
        // the page's lab script draws no table while strict, which replaces that copy, would draw it.
        String pi = "<?x a --?>";
        for (byte[] cda : new byte[][] {sample(), labCase("9.0-values"), labCase("answer-in-referral")}) {
            String xml = new String(cda, StandardCharsets.UTF_8);
            int at = xml.indexOf("<entry typeCode=\"COMP\">");
            assertTrue(at > 0);
            CdaStylesheets.renderStrict(cda, OPTIONS);
            for (String instruction : new String[] {pi, "<?x plain?>"}) {
                byte[] changed =
                        (xml.substring(0, at) + instruction + xml.substring(at)).getBytes(StandardCharsets.UTF_8);
                assertEquals("UNSAFE_FIDELITY", strictFailure(changed), instruction);
            }
        }
        // After the root element too.
        String xml = new String(sample(), StandardCharsets.UTF_8);
        assertEquals("UNSAFE_FIDELITY", strictFailure((xml.stripTrailing() + pi).getBytes(StandardCharsets.UTF_8)));
    }
}
