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
     * lines together and draws 10 to the ninth as 109. In strict such a text gives way; unprefixed marks are shown.
     */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0"})
    void aFreeTextWithAPrefixedMarkGivesWay(String version) throws Exception {
        String sample = new String(tsk(version), StandardCharsets.UTF_8);
        String content = "<ns:content>Anamneesi tekst</ns:content>";
        assertTrue(sample.contains(content));
        for (String mark : List.of("esimene<%sbr/>teine", "10<%ssup>9</%ssup>")) {
            byte[] plain = sample.replace(content, "<ns:content>" + mark.replace("%s", "") + "</ns:content>")
                    .getBytes(StandardCharsets.UTF_8);
            StrictEvidence.compare(version + "/tsk.xsl", plain);
            byte[] prefixed = sample.replace(content, "<ns:content>" + mark.replace("%s", "ns:") + "</ns:content>")
                    .getBytes(StandardCharsets.UTF_8);
            var page = CdaStylesheets.renderStrict(prefixed, StrictEvidence.OPTIONS);
            assertEquals(sample.split(content, -1).length - 1, page.unprocessedParts(), mark);
            // The page without the change, with the words where the text stood: the paragraph holds its label too.
            var whole = Jsoup.parse(
                    CdaStylesheets.renderStrict(sample.getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS)
                            .html());
            var shown = Jsoup.parse(page.html()).body();
            shown.child(0).remove();
            assertEquals(
                    whole.body().text().replace("Anamnees Anamneesi tekst", StrictParts.Words.EST.part),
                    shown.text(),
                    mark);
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

    /** The page marks no abnormal lab result, while other findings have their mark; a note before the table says so. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0"})
    void theLabTableOfTheStateOfHealthSaysThatItMarksNoResult(String version) throws Exception {
        Document doc = strict(tsk(version));
        var table = doc.selectFirst("h2:containsOwn(Laboratoorsed uuringud) ~ table");
        assertEquals(
                "Selles dokumendis ei ole normist erinevad tulemused märgistatud.",
                table.previousElementSibling().text());
        var row = table.selectFirst("tr:has(td:contains(B-HGB))");
        assertTrue(row.text().contains("75") && row.text().contains("130"), row.text());
        assertFalse(table.text().contains("(!)"), "a mark would contradict the note");
    }

    /**
     * An analysis without a parameter, and so without a result, gets rowspan 0 from the page, which a browser reads as
     * "to the end of the table". Strict gives it a row of its own, and the next analysis stands under its headings.
     */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0"})
    void anAnalysisWithoutAResultHasARowOfItsOwn(String version) throws Exception {
        String sample = new String(tsk(version), StandardCharsets.UTF_8);
        int start = sample.indexOf("<ns:procedure", sample.indexOf("<ns:title>Laboratoorsed uuringud"));
        int first = sample.indexOf("<ns:entryRelationship", start);
        int end = sample.indexOf("</ns:procedure>", start);
        int last = sample.lastIndexOf("</ns:entryRelationship>", end) + "</ns:entryRelationship>".length();
        assertTrue(start > 0 && first > start && last > first);
        byte[] cda = (sample.substring(0, first) + sample.substring(last)).getBytes(StandardCharsets.UTF_8);
        assertTrue(StrictPages.published(cda).contains("rowspan=\"0\""));
        StrictEvidence.compare(version + "/tsk.xsl", cda);
        StrictEvidence.compareColumns(version + "/tsk.xsl", cda);

        Document doc = strict(cda);
        assertEquals(0, doc.select("[rowspan=0]").size());
        var rows = doc.selectFirst("h2:containsOwn(Laboratoorsed uuringud) ~ table")
                .select("tr");
        var bare = rows.get(1).select("td");
        assertEquals("01.06.2016", bare.get(0).text());
        assertTrue(bare.get(1).text().endsWith("B-CBC"), bare.get(1).text());
        assertEquals(
                List.of("", "", "", ""),
                bare.subList(2, 6).stream().map(td -> td.text().strip()).toList());
        assertEquals("01.06.2016", rows.get(2).select("td").get(0).text(), "the next analysis starts a row");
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

    private static final String WORDS = "[ei saa töödelda]";
    private static final String TOP_LINE = "Osa sellest dokumendist ei saanud töödelda.";

    /** The page of a document of which this many parts give way: the words as often, and the line at the top. */
    private static Document marked(byte[] cda, int parts, String why) {
        var rendered = CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS);
        Document doc = Jsoup.parse(rendered.html());
        String text = doc.body().text();
        assertEquals(parts, rendered.unprocessedParts(), why + ": " + text);
        assertTrue(text.startsWith(TOP_LINE), why + ": " + text);
        assertEquals(parts + 1, text.split(java.util.regex.Pattern.quote(WORDS), -1).length - 1, why + ": " + text);
        return doc;
    }

    /** The text of each cell of each row of each table, cells and tables apart. */
    private static List<List<List<String>>> cells(Document doc) {
        return doc.select("table").stream()
                .map(table -> table.select("tr").stream()
                        .map(tr -> tr.children().stream()
                                .map(td -> td.text().strip())
                                .toList())
                        .toList())
                .toList();
    }

    /** A disease given without a name is on no part of the published page: the vaccination would show against nothing. */
    @ParameterizedTest
    @ValueSource(strings = {"6.0", "7.0", "8.0", "9.0"})
    void aDiseaseWithoutANameHasTheWordsInItsPlace(String version) throws Exception {
        for (String name : List.of("", "displayName=\" \"")) {
            Document doc = marked(passportFor(version, "110", name), 2, version);
            for (int table : List.of(0, 1)) {
                var row = doc.select("table").get(table).select("tr:contains(BCG VACCINE SSI)");
                assertEquals(WORDS, row.first().child(0).text(), version);
                assertEquals("05.06.2015", row.first().child(1).text(), version);
            }
            assertEquals(
                    "Tuberculosis",
                    doc.select("table")
                            .get(2)
                            .select("tr:contains(BCG VACCINE SSI)")
                            .first()
                            .child(0)
                            .text());
        }
        // The sample's second vaccination, against three diseases, with none of them given.
        byte[] none = replaced(passport(version), "<methodCode code=\"(?:102|105|109)\"[^>]*/>", "");
        String page = CdaStylesheets.render(none, CdaStylesheets.Scripts.KEEP).html();
        assertTrue(page.contains("10.10.2015") && !page.contains("Difteeria"), "the published page names no disease");
        Document doc = marked(none, 2, version);
        for (int table : List.of(0, 1))
            assertEquals(
                    WORDS,
                    doc.select("table")
                            .get(table)
                            .select("tr:contains(10.10.2015)")
                            .first()
                            .child(0)
                            .text());
    }

    /**
     * The passport with the parts of its first vaccination, against tuberculosis, in this order: v its vaccine, n its next
     * vaccination, o something else with a number of its own.
     */
    private static byte[] parts(String version, String order) throws Exception {
        String xml = new String(passport(version), StandardCharsets.UTF_8).replaceAll("(?s)<!--.*?-->", "");
        var part = java.util.regex.Pattern.compile("(?s)<entryRelationship\\b.*?</entryRelationship>\\s*")
                .matcher(xml);
        assertTrue(part.find());
        String vaccine = part.group();
        int start = part.start();
        assertTrue(part.find());
        String next = part.group();
        assertTrue(vaccine.contains("<substanceAdministration") && next.contains("<procedure"));
        var parts = new StringBuilder();
        for (char c : order.toCharArray())
            parts.append(
                    c == 'v'
                            ? vaccine
                            : c == 'n'
                                    ? next
                                    : "<entryRelationship typeCode=\"REFR\"><sequenceNumber value=\"7\"/></entryRelationship>");
        return (xml.substring(0, start) + parts + xml.substring(part.end())).getBytes(StandardCharsets.UTF_8);
    }

    /** BT-57: the words in the cells of the part that the page does not find, and no value of the other part. */
    @ParameterizedTest
    @ValueSource(strings = {"6.0", "7.0", "8.0", "9.0"})
    void aPartOfAVaccinationThatStandsElsewhereGivesWay(String version) throws Exception {
        var published = cells(strict(parts(version, "vn")));
        assertEquals(cells(strict(passport(version))), published);
        // The cells of the vaccine, and that of the next vaccination, in each table; the second has no dose.
        var vaccine = List.of(List.of(2, 3, 4, 5), List.of(2, 3, 7), List.of(2, 3, 4, 5));
        var next = List.of(6, 4, 6);
        for (String order : List.of("nv", "n", "ov", "ovn", "on", "von", "v", "o", "", "vv", "nn", "vnn")) {
            boolean lostVaccine = order.lastIndexOf('v') > 0;
            boolean lostNext = order.startsWith("n") || order.lastIndexOf('n') > 1;
            boolean noVaccine = !order.contains("v");
            boolean noNext = !order.contains("n");
            byte[] cda = parts(version, order);
            String what = version + " " + order;
            int words = (lostVaccine ? 11 : 0) + (lostNext ? 3 : 0);
            Document doc = words == 0 ? strict(cda) : marked(cda, words, what);
            var expected = new ArrayList<List<List<String>>>();
            for (int table = 0; table < 3; table++) {
                var rows = new ArrayList<List<String>>();
                for (var row : published.get(table)) {
                    var cells = new ArrayList<>(row);
                    if (row.contains("BCG VACCINE SSI")) {
                        for (int cell : vaccine.get(table))
                            if (lostVaccine || noVaccine) cells.set(cell, lostVaccine ? WORDS : "");
                        if (lostNext || noNext) cells.set(next.get(table), lostNext ? WORDS : "");
                    }
                    rows.add(cells);
                }
                expected.add(rows);
            }
            assertEquals(expected, cells(doc), what);
        }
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

    /** BT-58: the words once for each cause that the page leaves out, after its last table of causes. */
    @ParameterizedTest
    @ValueSource(strings = {"7.0", "8.0", "9.0"})
    void aCauseOfDeathThatThePageLeavesOutHasTheWords(String version) throws Exception {
        String cause = "<observation classCode=\"OBS\" moodCode=\"EVN\"><code code=\"x\"/>"
                + "<value xsi:type=\"CD\" code=\"I99\" displayName=\"kadunud\"/>%s</observation>";
        String kind = "<interpretationCode code=\"%s\"/>";
        String organizer =
                "<entry><organizer classCode=\"CLUSTER\" moodCode=\"EVN\"><component>%s</component></organizer></entry>";
        for (String sample : DEATH_NOTICES) {
            byte[] cda = deathNotice(version, sample);
            assertFalse(strict(cda).body().text().contains(WORDS), sample);
            if (sample.equals("CDA_Surmateatis")) continue;
            String unknown = cause.formatted(kind.formatted("UUS"));
            String lost = "<entry>" + unknown + "</entry><entry>" + cause.formatted("") + "</entry>"
                    + organizer.formatted(unknown);
            // Known, but in a place where the page does not look for that kind.
            String misplaced = "<entry>" + cause.formatted(kind.formatted("DEATH_OTHER_COND")) + "</entry>"
                    + organizer.formatted(cause.formatted(kind.formatted("DEATH_DIR_CAUSE")));
            String known = "<entry>" + cause.formatted(kind.formatted("DEATH_DIR_CAUSE")) + "</entry>"
                    + organizer.formatted(cause.formatted(kind.formatted("DEATH_OTHER_COND")));
            String at = "(?s)(<code code=\"P?_?DEATH_CAUSE\".*?)(</section>)";
            assertFalse(
                    strict(replaced(cda, at, "$1" + known + "$2")).body().text().contains(WORDS), sample);
            for (var added : List.of(java.util.Map.entry(lost, 3), java.util.Map.entry(misplaced, 2))) {
                String what = version + " " + sample + " " + added.getValue();
                byte[] with = replaced(cda, at, "$1" + added.getKey() + "$2");
                Document doc = marked(with, added.getValue(), what);
                assertFalse(doc.body().text().contains("kadunud"), what);
                var block = doc.select("h2:containsOwn(Surma põhjuse andmed)")
                        .first()
                        .parent();
                int parts = added.getValue();
                var last = block.children().subList(block.childrenSize() - parts, block.childrenSize());
                for (var paragraph : last) {
                    assertEquals("p", paragraph.normalName(), what);
                    assertEquals(WORDS, paragraph.text(), what);
                }
                last.forEach(org.jsoup.nodes.Node::remove);
                String page = doc.body().text();
                assertEquals(
                        strict(cda).body().text(),
                        page.substring(page.indexOf(WORDS + ".") + WORDS.length() + 1)
                                .strip(),
                        what);
            }
        }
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
     * zero is none a reviewer can accept, so the table gives way and its heading stays.
     */
    @ParameterizedTest
    @ValueSource(strings = {"7.0", "8.0", "9.0"})
    void infantDetailsWithoutAnyValueGiveWay(String version) throws Exception {
        byte[] cda = infantDetailsWithoutValues(version);
        String page = CdaStylesheets.render(cda, CdaStylesheets.Scripts.KEEP).html();
        assertTrue(page.contains("style=\"width: 0%\""), "the case the test is about");
        var strict = CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS);
        assertEquals(1, strict.unprocessedParts());
        // The page of the notice with its values, but for the words where their table stood under its heading.
        var whole = strict(deathNotice(version, "CDA_Perinataalsurma_pohjuse_teatis"));
        var table = whole.select("table").stream()
                .filter(t -> t.text().contains("Sündinud laste arv")
                        && t.select("table").size() == 1)
                .findFirst()
                .orElseThrow();
        table.replaceWith(new org.jsoup.nodes.Element("div").text(StrictParts.Words.EST.part));
        var shown = Jsoup.parse(strict.html()).body();
        assertEquals(StrictParts.Words.EST.topLine, shown.child(0).text());
        shown.child(0).remove();
        assertEquals(whole.body().text(), shown.text());
        assertTrue(shown.text().contains("Imiku surma täpsustavad andmed " + StrictParts.Words.EST.part));
    }

    /** A notice that says nothing about the infant has no such table, so nothing gives way in it. */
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
