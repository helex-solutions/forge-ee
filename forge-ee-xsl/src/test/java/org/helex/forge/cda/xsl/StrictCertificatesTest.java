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
import org.junit.jupiter.params.provider.CsvSource;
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
     * The published sample of each version; that of 6.1 without the abnormal mark of its two psychiatric findings, on
     * which its published page stops. {@link #marked61} has them. 8.1 and 9.0 have no sample and take that of 8.2.
     */
    private static byte[] tsk(String version) throws Exception {
        if (version.compareTo("8") > 0) {
            String folder = version.equals("8.0") ? version : "8.2";
            return StrictEvidence.naming(pageCase(folder + "/CDA_TSK_KM_1"), version + "/tsk.xsl");
        }
        return StrictEvidence.read("certificate/CDA_TSK_KM_1-" + version + ".xml");
    }

    private static byte[] pageCase(String name) throws Exception {
        try (var in = StrictCertificatesTest.class.getResourceAsStream("strict-pages/cases/" + name + ".xml")) {
            return in.readAllBytes();
        }
    }

    private static byte[] marked61(String sample) throws Exception {
        return pageCase("6.1/" + sample);
    }

    /**
     * From 8.0 on a script draws the laboratory table, so the page without its script has none to compare. {@link
     * LabTskViewTest} compares the table and its place; here the document has no laboratory section.
     */
    private static byte[] tskWithoutLabs(String version) throws Exception {
        byte[] cda = tsk(version);
        if (version.compareTo("8") < 0) return cda;
        String xml = new String(cda, StandardCharsets.UTF_8);
        int code = xml.indexOf("code=\"ANA\" codeSystem=\"1.3.6.1.4.1.28284.6.2.2.11.");
        int start = xml.lastIndexOf("<ns:component ", code);
        String end = "</ns:component>";
        assertTrue(start > 0 && code > start, "a laboratory section");
        return (xml.substring(0, start) + xml.substring(xml.indexOf(end, code) + end.length()))
                .getBytes(StandardCharsets.UTF_8);
    }

    /** The repaired template of 6.1 leaves out the word that the published one writes before a psychiatric finding. */
    private static final Map<StrictCatalogue.Action, StrictEvidence.SiteText> REPAIRED =
            Map.of(StrictCatalogue.Action.UNSUPPORTED, (site, record) -> {
                var word = (org.jsoup.nodes.TextNode) site.childNode(0);
                assertTrue(word.text().strip().startsWith("Diagn "), word.text());
                word.text(word.text().replaceFirst("Diagn ", ""));
            });

    /** What strict corrects in the published text of this entry. */
    static Map<StrictCatalogue.Action, StrictEvidence.SiteText> corrections(String entry) {
        return entry.equals("6.1/tsk.xsl") ? REPAIRED : Map.of();
    }

    private static void compareTsk(String version, byte[] cda) throws Exception {
        String entry = version + "/tsk.xsl";
        StrictEvidence.compare(entry, cda, corrections(entry));
    }

    private static int findings(String cda) {
        return cda.split("<ns:interpretationCode code=\"FINDING\"", -1).length - 1;
    }

    /**
     * 6.1 writes the text "Diagn" into the cell of an abnormal psychiatric finding before the attribute that marks it,
     * which is an error in XSLT, so the published page stops. The product owner decided on 2026-12-22 to draw it with the
     * template as corrected in the published 7.0. There is no page of 6.1 to compare with, so that of 7.0 stands for it.
     */
    @ParameterizedTest
    @ValueSource(strings = {"CDA_TSK_KM_1", "CDA_TSK_KM_3"})
    void anAbnormalPsychiatricFindingIsDrawnIn61(String sample) throws Exception {
        byte[] cda = marked61(sample);
        var published =
                assertThrows(CdaXmlException.class, () -> CdaStylesheets.render(cda, CdaStylesheets.Scripts.KEEP));
        var reasons = new StringBuilder();
        for (Throwable cause = published; cause != null; cause = cause.getCause())
            reasons.append(cause).append('\n');
        assertTrue(reasons.toString().contains("line 3518 of module tsk.xsl"), reasons.toString());

        Document doc = strict(cda);
        String text = doc.body().text();
        assertEquals(24, findings(new String(cda, StandardCharsets.UTF_8)), "two of them psychiatric");
        assertEquals(24, text.split("\\(!\\)", -1).length - 1, "every abnormal finding keeps its mark");
        byte[] later = StrictEvidence.naming(cda, "7.0/tsk.xsl");
        StrictEvidence.compare("7.0/tsk.xsl", later);
        assertEquals(strict(later).body().text(), text);

        // The two marks are all that the document without them lacks.
        String unmarked = strict(tsk("6.1")).body().text();
        assertEquals(22, unmarked.split("\\(!\\)", -1).length - 1);
        if (sample.endsWith("1")) assertEquals(unmarked.replace(" (!)", ""), text.replace(" (!)", ""));
    }

    /** The repair is the published template of 7.0, which differs from that of 6.1 in one word. */
    @Test
    void theRepairIsTheTemplateOf70() throws Exception {
        String name = "<xsl:template name=\"ObjektiivneLeidPsyh\">";
        var texts = new ArrayList<String>();
        for (String file : List.of("strict/repair-tsk-6.1.xsl", "7.0/tsk.xsl", "6.1/tsk.xsl")) {
            try (var in = CdaStylesheets.class.getResourceAsStream(file)) {
                String xsl = new String(in.readAllBytes(), StandardCharsets.UTF_8);
                int start = xsl.indexOf(name);
                texts.add(xsl.substring(start, xsl.indexOf("</xsl:template>", start))
                        .replaceAll("\\s*\\R\\s*", "\n"));
                assertEquals(
                        1,
                        xsl.split("<xsl:stylesheet[^>]* version=\"1.0\"|<xsl:stylesheet version=\"1.0\"", -1).length
                                - 1,
                        file);
            }
        }
        assertEquals(texts.get(1), texts.get(0));
        assertEquals(texts.get(2).replace("<td>Diagn <xsl:if", "<td><xsl:if"), texts.get(0));
    }

    /**
     * The page copies the marks of a free text as they are written. A browser does not know a prefixed one: it runs two
     * lines together and draws 10 to the ninth as 109. In strict such a text gives way; unprefixed marks are shown.
     */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "8.1", "8.2", "9.0"})
    void aFreeTextWithAPrefixedMarkGivesWay(String version) throws Exception {
        String sample = new String(tskWithoutLabs(version), StandardCharsets.UTF_8);
        String content = "<ns:content>Anamneesi tekst</ns:content>";
        assertTrue(sample.contains(content));
        for (String mark : List.of("esimene<%sbr/>teine", "10<%ssup>9</%ssup>")) {
            byte[] plain = sample.replace(content, "<ns:content>" + mark.replace("%s", "") + "</ns:content>")
                    .getBytes(StandardCharsets.UTF_8);
            compareTsk(version, plain);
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
    @ValueSource(strings = {"6.1", "7.0", "8.0", "8.1", "8.2", "9.0"})
    void theStateOfHealthShowsWhatItsPublishedPageShows(String version) throws Exception {
        byte[] cda = tskWithoutLabs(version);
        String name = version + "/tsk.xsl";
        compareTsk(version, cda);
        // The page read here is the published one, without the cell that the repair of 6.1 draws.
        assertEquals(
                version.equals("6.1") ? 1 : 0,
                StrictEvidence.unreached(name, List.of(cda)).size(),
                name);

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
                "Selles dokumendi versioonis ei ole normist kõrvalekalduvad analüüside tulemused esile tõstetud.",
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
        compareTsk(version, cda);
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
        assertEquals(
                published(cda).select("tr").get(1).select("td").last().text(),
                bare.get(6).text(),
                "the link to the document");
        assertEquals("01.06.2016", rows.get(2).select("td").get(0).text(), "the next analysis starts a row");
    }

    private static final String UNITS = "strict-pages/cases/synthetic/state_of_health_units.xml";

    /** The synthetic laboratory section, with these of its analyses alone, or with all of them. */
    private static byte[] units(String version, String... analyses) throws Exception {
        String cda;
        try (var in = StrictCertificatesTest.class.getResourceAsStream(UNITS)) {
            cda = new String(in.readAllBytes(), StandardCharsets.UTF_8);
        }
        if (analyses.length > 0) {
            var kept = new StringBuilder();
            for (String name : analyses) {
                int start = cda.indexOf(
                        "<entry typeCode=\"COMP\"><procedure classCode=\"PROC\" moodCode=\"EVN\"><code code=\"" + name
                                + "\"");
                assertTrue(start > 0, name);
                kept.append(cda, start, cda.indexOf("</entry>", start) + "</entry>".length());
            }
            int first = cda.indexOf("<entry typeCode=\"COMP\">");
            cda = cda.substring(0, first) + kept + cda.substring(cda.lastIndexOf("</entry>") + "</entry>".length());
        }
        return StrictEvidence.naming(cda.getBytes(StandardCharsets.UTF_8), version + "/tsk.xsl");
    }

    private static org.jsoup.nodes.Element labTable(Document doc) {
        return doc.selectFirst("h2:containsOwn(Laboratoorsed uuringud) ~ table");
    }

    private static org.jsoup.nodes.Element published(byte[] cda) throws Exception {
        return labTable(Jsoup.parse(StrictPages.published(cda)));
    }

    private static List<List<String>> cells(org.jsoup.nodes.Element table) {
        return table.select("tr").stream()
                .map(row ->
                        row.children().stream().map(cell -> cell.text().strip()).toList())
                .toList();
    }

    /**
     * The page writes the first unit of an analysis into its first row. Strict shows the unit of the result itself, or
     * none (product owner, 2026-12-22), and every other cell is that of the page.
     */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0"})
    void noLaboratoryResultTakesTheUnitOfAnother(String version) throws Exception {
        byte[] cda =
                units(version, "esimene", "keskmine", "viimane", "otse", "segamini", "tulemuseta", "tekstina", "ilma");
        var page = cells(published(cda));
        var strict = cells(labTable(strict(cda)));
        assertEquals(page.size(), strict.size());
        var differences = new ArrayList<String>();
        var shown = new ArrayList<String>();
        for (int i = 1; i < page.size(); i++) {
            var row = strict.get(i);
            // The first row of an analysis begins with its date and its name, and ends with the link.
            int unit = row.size() == 7 ? 5 : 3;
            assertTrue(row.size() == 7 || row.size() == 4, row.toString());
            shown.add((row.get(unit - 1) + " " + row.get(unit)).strip());
            for (int cell = 0; cell < row.size(); cell++) {
                if (page.get(i).get(cell).equals(row.get(cell))) continue;
                assertEquals(unit, cell, row.toString());
                differences.add(row.get(unit - 1) + ": " + page.get(i).get(cell) + " -> " + row.get(cell));
            }
        }
        assertEquals(
                List.of(
                        "11",
                        "12 mkat/L",
                        "13 g/L",
                        "21 mkat/L",
                        "22",
                        "23 g/L",
                        "31 mkat/L",
                        "32 g/L",
                        "33",
                        "41",
                        "42 mkat/L",
                        "51 g/L",
                        "52 mkat/L",
                        "",
                        "62 mkat/L",
                        "71 %",
                        "72 mkat/L",
                        "81",
                        "82"),
                shown);
        assertEquals(List.of("11: mkat/L -> ", "41: mkat/L -> ", "51: mkat/Lg/L -> g/L", ": mkat/L -> "), differences);
    }

    private static String value(String number, String unit) {
        return "<value xsi:type=\"PQ\" value=\"" + number + "\"" + (unit.isEmpty() ? "" : " unit=\"" + unit + "\"")
                + "/>";
    }

    private static String range(String low, String high) {
        return "<referenceRange><observationRange><value xsi:type=\"IVL_PQ\"><low value=\"" + low + "\"/><high value=\""
                + high + "\"/></value></observationRange></referenceRange>";
    }

    private static String deeper(String content) {
        return "<entryRelationship typeCode=\"REFR\"><observation classCode=\"OBS\" moodCode=\"EVN\">"
                + "<code code=\"ANA\"/>" + content + "</observation></entryRelationship>";
    }

    /** Three analyses; the parameter of the middle one that has this place holds this content alone. */
    private static byte[] parameterWith(String version, String place, String content) throws Exception {
        String cda = new String(units(version, "viimane", "keskmine", "otse"), StandardCharsets.UTF_8);
        int code = cda.indexOf("<code code=\"" + place + "\"");
        int start = cda.indexOf("/>", code) + 2;
        String end = "</observation></entryRelationship>";
        // The one deeper result of the parameter ends first, then the parameter.
        int stop = cda.indexOf(end, cda.indexOf(end, start) + end.length());
        assertTrue(code > 0 && stop > start);
        return (cda.substring(0, start) + content + cda.substring(stop)).getBytes(StandardCharsets.UTF_8);
    }

    /**
     * Several results of one parameter, which the page writes as one number, have a row each with the name of the
     * parameter, their own reference and their own unit (product owner, 2026-12-22). The analyses round them keep theirs.
     */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0"})
    void severalResultsOfOneParameterHaveARowEach(String version) throws Exception {
        var shapes = new LinkedHashMap<String, List<List<String>>>();
        shapes.put(
                deeper(value("5", "")) + deeper(value("72", "mmol/L")),
                List.of(List.of("", "5", ""), List.of("", "72", "mmol/L")));
        shapes.put(
                deeper(value("5", "g/L")) + deeper(value("6", "")) + deeper(value("7", "mmol/L")),
                List.of(List.of("", "5", "g/L"), List.of("", "6", ""), List.of("", "7", "mmol/L")));
        shapes.put(
                deeper(value("5", "g/L") + value("72", "")), List.of(List.of("", "5", "g/L"), List.of("", "72", "")));
        shapes.put(value("5", "") + value("72", "mmol/L"), List.of(List.of("", "5", ""), List.of("", "72", "mmol/L")));
        shapes.put(
                value("5", "") + deeper(value("72", "mmol/L")),
                List.of(List.of("", "5", ""), List.of("", "72", "mmol/L")));
        shapes.put(
                deeper(value("5", "g/L")) + deeper(value("5", "g/L")),
                List.of(List.of("", "5", "g/L"), List.of("", "5", "g/L")));
        // A reference of the parameter is that of each result without one of its own.
        shapes.put(
                range("4", "6") + deeper(value("5", "g/L")) + deeper(value("72", "") + range("70", "80")),
                List.of(List.of("4 - 6", "5", "g/L"), List.of("70 - 80", "72", "")));
        for (String place : List.of("B1", "B2", "B3")) {
            for (var shape : shapes.entrySet()) {
                byte[] cda = parameterWith(version, place, shape.getKey());
                var table = labTable(strict(cda));
                String where = place + " " + shape.getKey();
                var expected = new ArrayList<List<String>>();
                for (String name : List.of("B1", "B2", "B3")) {
                    if (name.equals(place)) {
                        for (var row : shape.getValue()) {
                            var cells = new ArrayList<>(List.of(name + " - " + name));
                            cells.addAll(row);
                            expected.add(cells);
                        }
                    } else {
                        int number = 20 + name.charAt(1) - '0';
                        String unit = List.of("mkat/L", "", "g/L").get(number - 21);
                        expected.add(List.of(name + " - " + name, "", "" + number, unit));
                    }
                }
                int rows = expected.size();
                var all = table.select("tr");
                assertEquals(1 + 3 + rows + 2, all.size(), where);
                var found = cells(table).subList(4, 4 + rows);
                assertEquals("02.06.2016", found.get(0).get(0), where);
                assertTrue(found.get(0).get(1).endsWith("keskmine"), where);
                assertEquals(
                        "Ambulatoorne epikriis nr keskmine-allikas",
                        found.get(0).get(6),
                        where);
                for (int i = 0; i < rows; i++)
                    assertEquals(expected.get(i), i == 0 ? found.get(0).subList(2, 6) : found.get(i), where);
                for (int first : List.of(1, 4, 4 + rows)) {
                    var spanning = all.get(first).children().stream()
                            .filter(cell -> cell.hasAttr("rowspan"))
                            .map(cell -> cell.attr("rowspan"))
                            .toList();
                    String span = "" + (first == 1 ? 3 : first == 4 ? rows : 2);
                    assertEquals(List.of(span, span, span), spanning, where);
                }
                assertEquals("03.06.2016", cells(table).get(1).get(0), where);
                assertEquals("04.06.2016", cells(table).get(4 + rows).get(0), where);
            }
        }
    }

    /** Half a ratio is no reference to read: its cell says so, and the result beside it stands. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0"})
    void aReferenceThatIsHalfARatioSaysSoBesideItsResult(String version) throws Exception {
        for (String place : List.of("B1", "B3"))
            for (String half : List.of(
                    "<numerator><low value=\"1\"/></numerator>",
                    "<numerator><low value=\"1\"/></numerator><denominator><low nullFlavor=\"UNK\"/></denominator>",
                    "<denominator><high value=\"17\" inclusive=\"true\"/></denominator>")) {
                byte[] cda = parameterWith(
                        version, place, deeper(value("5", "") + range("4", "6").replaceAll("<low.*/>", half)));
                var row = cells(labTable(strict(cda))).stream()
                        .filter(cells -> cells.contains(place + " - " + place))
                        .findFirst()
                        .orElseThrow();
                int name = row.indexOf(place + " - " + place);
                assertEquals(
                        List.of("[ei saa töödelda]", "5", ""), row.subList(name + 1, name + 4), place + " " + half);
            }
    }

    /**
     * What the table has no right place for, in the first row and in a later one: the words stand in the cell that cannot
     * be told, a result that no row can have has a line with its names as well, and every other row stays as it is.
     */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0"})
    void aLaboratoryResultWithoutARightRowHasTheWordsThere(String version) throws Exception {
        String unitAlone = "<value xsi:type=\"PQ\" unit=\"g/L\"/>", words = "[ei saa töödelda]";
        String two = value("5", "") + value("72", "");
        for (String place : List.of("B1", "B3")) {
            String name = place + " - " + place;
            // Each content with the cells of its rows (name, reference, result and unit), and what its line adds to the
            // names.
            var shapes = new LinkedHashMap<String, List<List<String>>>();
            var lines = new java.util.HashMap<String, String>();
            shapes.put(deeper(two + unitAlone), List.of(List.of(name, "", "5", words), List.of(name, "", "72", words)));
            shapes.put(unitAlone + deeper(value("5", "")), List.of(List.of(name, "", "5", words)));
            shapes.put(deeper(value("5", "mmol/L") + unitAlone), List.of(List.of(name, "", "5", words)));
            shapes.put(
                    deeper(value("5", "")).replace("code=\"ANA\"", "code=\"X\" displayName=\"X\""),
                    List.of(List.of(name, "", words, "")));
            lines.put(deeper(value("5", "")).replace("code=\"ANA\"", "code=\"X\" displayName=\"X\""), "X: ");
            shapes.put(
                    range("4", "6") + deeper(value("5", "") + range("1", "2")),
                    List.of(List.of(name, "1 - 2 " + words, "5", "")));
            shapes.put(deeper(range("1", "2")), List.of(List.of(name, "1 - 2", "", "")));
            shapes.put(deeper(deeper(value("5", ""))), List.of(List.of(name, "", words, "")));
            lines.put(deeper(deeper(value("5", ""))), "");
            shapes.put(
                    deeper("<value xsi:type=\"IVL_PQ\"><center value=\"5\"/></value>"),
                    List.of(List.of(name, "", words, "")));
            shapes.put(deeper("<value xsi:type=\"PQ\" value=\"\">viis</value>"), List.of(List.of(name, "", words, "")));
            shapes.put(
                    deeper(value("5", "") + range("4", "6").replaceAll("<low.*/>", "<center value=\"5\"/>")),
                    List.of(List.of(name, words, "5", "")));
            shapes.put(
                    deeper(
                            value("5", "")
                                    + "<referenceRange><observationRange><value xsi:type=\"PQ\" value=\"5\"/></observationRange></referenceRange>"),
                    List.of(List.of(name, "5", "5", "")));
            shapes.put(
                    deeper(
                            value("5", "")
                                    + "<referenceRange><observationRange><value xsi:type=\"CD\" code=\"N\"/></observationRange></referenceRange>"),
                    List.of(List.of(name, words, "5", "")));
            shapes.put(
                    deeper(
                            "<value xsi:type=\"IVL_PQ\"><low value=\"4\" unit=\"g/L\"/><high value=\"6\" unit=\"mg/L\"/></value>"),
                    List.of(List.of(name, "", "<6 >4", words)));
            shapes.put(
                    deeper(
                            "<value xsi:type=\"RTO\"><numerator value=\"5\" unit=\"mg\"/><denominator value=\"1\" unit=\"L\"/></value>"),
                    List.of(List.of(name, "", "5:1", words)));
            shapes.put(
                    deeper(value("5", "g/L")
                            + range("4", "6")
                                    .replace("low value=\"4\"", "low value=\"4\" unit=\"mg/L\"")
                                    .replace("high value=\"6\"", "high value=\"6\" unit=\"g/L\"")),
                    List.of(List.of(name, words, "5", "g/L")));
            shapes.put(
                    "<code code=\"Y\" displayName=\"Y\"/>" + deeper(value("5", "")),
                    List.of(List.of(words, "", "5", "")));
            for (var shape : shapes.entrySet()) {
                var page = strict(parameterWith(version, place, shape.getKey()));
                String where = place + " " + shape.getKey();
                var rows = cells(labTable(page)).stream()
                        .map(row -> row.size() == 7 ? row.subList(2, 6) : row)
                        .toList();
                var before = cells(labTable(strict(units(version, "viimane", "keskmine", "otse")))).stream()
                        .map(row -> row.size() == 7 ? row.subList(2, 6) : row)
                        .toList();
                var expected = new ArrayList<List<String>>();
                for (var row : before) {
                    if (row.getFirst().equals(name)) expected.addAll(shape.getValue());
                    else expected.add(row);
                }
                assertEquals(expected, rows, where);
                String line = lines.get(shape.getKey());
                assertEquals(
                        line == null ? List.of() : List.of("keskmine: " + place + ": " + line + words),
                        labTable(page)
                                .parent()
                                .select("> p:contains(" + words.substring(1, 16) + ")")
                                .eachText(),
                        where);
            }
        }
    }

    /** Where the page leaves a unit out: that of a range, and that of a reference which is not the result's. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0"})
    void aUnitThatThePageLeavesOutIsShown(String version) throws Exception {
        var shapes = new LinkedHashMap<String, List<String>>();
        String four = "<value xsi:type=\"IVL_PQ\"><high value=\"4\" unit=\"g/L\"/></value>";
        shapes.put(deeper(four), List.of("", "<4", "g/L"));
        shapes.put(
                deeper(value("5", "g/L") + range("4", "6").replace("\"/>", "\" unit=\"mg/L\"/>")),
                List.of("4 - 6 mg/L", "5", "g/L"));
        shapes.put(
                deeper(value("5", "10*9/L") + range("4", "6").replace("\"/>", "\" unit=\"10^9/L\"/>")),
                List.of("4 - 6", "5", "10*9/L"));
        shapes.put(
                deeper(value("5", "") + range("4", "6").replace("\"/>", "\" unit=\"g/L\"/>")),
                List.of("4 - 6 g/L", "5", ""));
        // A parameter without a result keeps the unit that it has, and its reference its own.
        shapes.put(range("4", "6").replace("\"/>", "\" unit=\"mg/L\"/>"), List.of("4 - 6 mg/L", "", ""));
        shapes.put(deeper("<value xsi:type=\"PQ\" unit=\"g/L\"/>"), List.of("", "[ei ole märgitud]", "g/L"));
        for (var shape : shapes.entrySet())
            assertEquals(
                    shape.getValue(),
                    cells(labTable(strict(parameterWith(version, "B2", shape.getKey()))))
                            .get(5)
                            .subList(1, 4),
                    shape.getKey());
    }

    /** Each source document of an analysis or a colonoscopy has a line of its own, with its own number. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "8.1", "8.2", "9.0"})
    void severalSourceDocumentsHaveALineEach(String version) throws Exception {
        // From 8.0 on a lab module draws the analyses.
        var names = version.compareTo("8") < 0 ? List.of("keskmine", "skoopia2") : List.of("skoopia2");
        String cda = new String(units(version), StandardCharsets.UTF_8);
        for (String name : names) {
            int at = cda.indexOf("extension=\"" + name + "-allikas\"");
            int start = cda.lastIndexOf("<reference", at);
            int end = cda.indexOf("</reference>", at) + "</reference>".length();
            String other = cda.substring(start, end)
                    .replace(name + "-allikas", "teine")
                    .replace("Ambulatoorne", "Statsionaarne");
            cda = cda.substring(0, end) + other + cda.substring(end);
        }
        Document doc = strict(cda.getBytes(StandardCharsets.UTF_8));
        for (String name : names) {
            var cell = doc.selectFirst("td:contains(nr " + name + "-allikas)");
            assertEquals("Ambulatoorne epikriis nr " + name + "-allikas Statsionaarne epikriis nr teine", cell.text());
            assertEquals(1, cell.select("br").size(), name);
        }
    }

    /** The page has one date for all results of an analysis, that of its first sample; each has its own. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0"})
    void eachResultHasItsOwnDateWhereTheAnalysisHasNone(String version) throws Exception {
        String first = deeper("<effectiveTime value=\"20160701\"/>" + value("5", ""));
        String second = deeper("<effectiveTime value=\"20160702\"/>" + value("72", ""));
        for (String place : List.of("B1", "B3")) {
            byte[] dated = parameterWith(version, place, first + second);
            // The time of the analysis is that of a result without one.
            assertEquals(
                    place.equals("B1")
                            ? List.of("01.07.2016", "02.07.2016", "02.06.2016", "02.06.2016")
                            : List.of("02.06.2016", "02.06.2016", "01.07.2016", "02.07.2016"),
                    dates(strict(dated)),
                    place);
            // B1, B2 and B3 are the parameters. An empty date below another would read as that one.
            assertEquals(
                    place.equals("B1")
                            ? List.of("01.07.2016", "02.07.2016", NONE, NONE)
                            : List.of(NONE, NONE, "01.07.2016", "02.07.2016"),
                    dates(strict(without(dated))),
                    place);
            byte[] all = new String(without(dated), StandardCharsets.UTF_8)
                    .replaceAll("(<code code=\"B[123]\"[^>]*/>)", "$1<effectiveTime value=\"20160703\"/>")
                    .getBytes(StandardCharsets.UTF_8);
            var table = labTable(strict(all));
            var rows = cells(table).subList(4, 8);
            assertEquals(List.of(7, 5, 5, 5), rows.stream().map(List::size).toList(), place);
            // The time of a result stands before that of its parameter.
            assertEquals(
                    place.equals("B1")
                            ? List.of("01.07.2016", "02.07.2016", "03.07.2016", "03.07.2016")
                            : List.of("03.07.2016", "03.07.2016", "01.07.2016", "02.07.2016"),
                    rows.stream().map(row -> row.get(0)).toList(),
                    place);
            assertEquals(
                    place.equals("B1") ? List.of("5", "72", "22", "23") : List.of("21", "22", "5", "72"),
                    rows.stream().map(row -> row.get(row.size() == 7 ? 4 : 3)).toList(),
                    place);
            assertEquals("03.06.2016", cells(table).get(1).get(0), place);
            assertEquals("04.06.2016", cells(table).get(8).get(0), place);
        }
        // Results of one date, or of none, keep the one cell the page has.
        for (String time : List.of("20160701", "")) {
            String cda = new String(
                    without(parameterWith(version, "B1", deeper(value("5", "")) + deeper(value("72", "")))),
                    StandardCharsets.UTF_8);
            var same = cells(labTable(
                    strict(cda.replaceAll("(<code code=\"B[123]\"[^>]*/>)", "$1<effectiveTime value=\"" + time + "\"/>")
                            .getBytes(StandardCharsets.UTF_8))));
            assertEquals(
                    List.of(7, 4, 4, 4),
                    same.subList(4, 8).stream().map(List::size).toList());
            assertEquals(time.isEmpty() ? NONE : "01.07.2016", same.get(4).get(0));
        }
        // A time given as a range is not in the column of the page.
        String span = "<effectiveTime><low value=\"20160701\"/><high value=\"20160702\"/></effectiveTime>";
        String words = "[ei saa töödelda]", own = deeper(span + value("5", "")) + deeper(value("72", ""));
        // It is not passed over for the time of the analysis.
        assertEquals(
                List.of(words, "02.06.2016", "02.06.2016", "02.06.2016"),
                dates(strict(parameterWith(version, "B1", own))));
        // Nor is that of the analysis missing.
        String whole = new String(units(version, "viimane", "keskmine", "otse"), StandardCharsets.UTF_8);
        for (String range : List.of(
                span,
                "<effectiveTime><low value=\"20160701\"/></effectiveTime>",
                "<effectiveTime><high value=\"20160701\"/></effectiveTime>",
                "<effectiveTime><center value=\"20160701\"/></effectiveTime>",
                // No day of the calendar, alone or as both ends.
                "<effectiveTime value=\"20149999\"/>",
                "<effectiveTime value=\"201402290800\"/>",
                "<effectiveTime><low value=\"20149999\"/><high value=\"20149999\"/></effectiveTime>")) {
            String ranged = whole.replace("<effectiveTime value=\"20160602\"/>", range);
            assertEquals(words, cells(labTable(strict(utf8(ranged)))).get(4).get(0), range);
        }
        // One within a day is that day.
        String within = "<effectiveTime><low value=\"201607010800\"/><high value=\"201607011000\"/></effectiveTime>";
        assertEquals(
                "01.07.2016",
                cells(labTable(strict(utf8(whole.replace("<effectiveTime value=\"20160602\"/>", within)))))
                        .get(4)
                        .get(0));
        assertEquals(
                List.of("01.07.2016", "02.06.2016", "02.06.2016", "02.06.2016"),
                dates(strict(parameterWith(version, "B1", deeper(within + value("5", "")) + deeper(value("72", ""))))));
        String unknown = "<effectiveTime><low nullFlavor=\"UNK\"/></effectiveTime>";
        assertEquals(
                NONE,
                cells(labTable(strict(utf8(whole.replace("<effectiveTime value=\"20160602\"/>", unknown)))))
                        .get(4)
                        .get(0));
        // Between parameters: the time of the parameter where the result has none.
        String parameters = new String(
                without(parameterWith(version, "B1", "<effectiveTime value=\"20160301\"/>" + deeper(value("5", "")))),
                StandardCharsets.UTF_8);
        byte[] each = parameters
                .replaceFirst("(<code code=\"B2\"[^>]*/>)", "$1<effectiveTime value=\"20160415\"/>")
                .replaceFirst("(<code code=\"B3\"[^>]*/>)", "$1<effectiveTime value=\"20160416\"/>")
                .getBytes(StandardCharsets.UTF_8);
        assertEquals(
                List.of("01.03.2016", "15.04.2016", "16.04.2016"),
                cells(labTable(strict(each))).subList(4, 7).stream()
                        .map(row -> row.get(0))
                        .toList());
        assertEquals(
                List.of("01.03.2016", NONE, NONE),
                cells(labTable(strict(utf8(parameters)))).subList(4, 7).stream()
                        .map(row -> row.get(0))
                        .toList());
        // Beside a range the time of the others is not missing: nobody can tell which it is.
        String beside = new String(without(parameterWith(version, "B1", own)), StandardCharsets.UTF_8)
                .replaceFirst("(<code code=\"B2\"[^>]*/>)", "$1<effectiveTime value=\"20160415\"/>");
        assertEquals(List.of(words, words, "15.04.2016", words), dates(strict(utf8(beside))));
        for (var word : Map.of("ENG", "[not recorded]", "rus", "[не указано]").entrySet())
            assertEquals(
                    word.getValue(),
                    dates(strict(utf8(new String(
                                            without(parameterWith(version, "B1", first + second)),
                                            StandardCharsets.UTF_8)
                                    .replaceFirst(
                                            "languageCode code=\"[^\"]*\"",
                                            "languageCode code=\"" + word.getKey() + "\""))))
                            .get(3));
    }

    private static final String NONE = "[ei ole märgitud]";

    /** The dates of the four rows of the middle analysis. */
    private static List<String> dates(Document page) {
        return cells(labTable(page)).subList(4, 8).stream()
                .map(row -> row.get(0))
                .toList();
    }

    /** A result without a time of its own has that of its sample, and the words where nobody can say which one that is. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0"})
    void aResultHasTheDateOfItsOwnSampleOrTheWords(String version) throws Exception {
        String own = deeper("<effectiveTime value=\"20160701\"/>" + value("5", "")) + deeper(value("72", ""));
        String cda = new String(parameterWith(version, "B1", own), StandardCharsets.UTF_8);
        String time = "<effectiveTime value=\"20160602\"/>";
        assertTrue(cda.contains(time));
        String first = sampled("20160401"), third = sampled("20160403"), words = "[ei saa töödelda]";
        assertEquals(
                List.of("01.07.2016", "01.04.2016", "01.04.2016", "01.04.2016"),
                dates(strict(utf8(cda.replace(time, time + first)))));
        for (String both : List.of(first + third, third + first)) {
            Document page = strict(utf8(cda.replace(time, time + both)));
            assertEquals(List.of("01.07.2016", words, words, words), dates(page));
            assertTrue(
                    page.body().text().startsWith("Osa sellest dokumendist"),
                    page.body().text());
            // The words take nothing from the row: name, reference, result and unit are those beside one date.
            var one = cells(labTable(strict(utf8(cda.replace(time, time + first)))));
            var many = cells(labTable(page));
            for (int i = 4; i < 8; i++)
                assertEquals(
                        one.get(i).subList(1, one.get(i).size()),
                        many.get(i).subList(1, many.get(i).size()));
            // The sample of a parameter is that of its results.
            page = strict(
                    utf8(cda.replace(time, time + both).replaceFirst("(<code code=\"B2\"[^>]*/>)", "$1" + first)));
            assertEquals(List.of("01.07.2016", words, "01.04.2016", words), dates(page));
        }
        // The column has the hour, so two samples of one day are two times.
        Document page = strict(utf8(cda.replace(time, sampled("201604010800") + sampled("201604011200"))));
        assertEquals(List.of("01.07.2016", words, words, words), dates(page));
        page = strict(utf8(cda.replace(time, sampled("201604010800") + sampled("20160401080000"))));
        assertFalse(page.body().text().contains(words), dates(page).toString());
        // A sample with a range says no day, alone and beside another, and the analysis does not stand in for it.
        String span = sampled("x").replace(" value=\"x\"/>", "><ext:low value=\"20160401\"/></ext:effectiveTime>");
        for (String samples : List.of(span, span + third, third + span)) {
            page = strict(utf8(cda.replace(time, time + samples)));
            assertEquals(List.of("01.07.2016", words, words, words), dates(page));
        }
        String day = span.replace(
                "<ext:low value=\"20160401\"/>", "<ext:low value=\"201604010800\"/><ext:high value=\"201604011000\"/>");
        page = strict(utf8(cda.replace(time, time + day)));
        assertEquals(List.of("01.07.2016", "01.04.2016", "01.04.2016", "01.04.2016"), dates(page));
        page = strict(utf8(cda.replaceFirst("(<code code=\"B2\"[^>]*/>)", "$1" + span)));
        assertEquals(List.of("01.07.2016", "02.06.2016", words, "02.06.2016"), dates(page));
        // One that is written twice is one, and the time of an observation is that of the result deeper in it.
        page = strict(utf8(cda.replace(time, first + first)
                .replaceFirst("(<code code=\"B1\"[^>]*/>)", "$1<effectiveTime value=\"20160702\"/>")));
        assertEquals(List.of("01.07.2016", "02.07.2016", "01.04.2016", "01.04.2016"), dates(page));
        // All results without a date have one cell with the words.
        String none = new String(
                parameterWith(version, "B1", deeper(value("5", "")) + deeper(value("72", ""))), StandardCharsets.UTF_8);
        var rows = cells(labTable(strict(utf8(none.replace(time, time + first + third)))));
        assertEquals(words, rows.get(4).get(0));
        assertEquals(
                List.of(7, 4, 4, 4), rows.subList(4, 8).stream().map(List::size).toList());
    }

    private static String sampled(String time) {
        return "<ext:specimen xmlns:ext=\"urn:hl7-EE-DL-Ext:v1\"><ext:productOf><ext:process><ext:effectiveTime value=\""
                + time + "\"/></ext:process></ext:productOf></ext:specimen>";
    }

    private static byte[] utf8(String cda) {
        return cda.getBytes(StandardCharsets.UTF_8);
    }

    private static void assertRefused(byte[] cda, String what) {
        var refusal = assertThrows(
                CdaXmlException.class, () -> CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS), what);
        assertEquals("UNSAFE_FIDELITY", refusal.getMessage(), what);
    }

    /** The middle analysis without its own date. */
    private static byte[] without(byte[] cda) {
        return new String(cda, StandardCharsets.UTF_8)
                .replace("<effectiveTime value=\"20160602\"/>", "")
                .getBytes(StandardCharsets.UTF_8);
    }

    /** The page looks for results in the analyses of the section alone, and says nothing of another one. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0"})
    void aResultInNoAnalysisIsNamedBelowTheTable(String version) throws Exception {
        String words = "[ei saa töödelda]";
        String cda = new String(units(version, "viimane"), StandardCharsets.UTF_8);
        int end = cda.lastIndexOf("</entry>") + "</entry>".length();
        String loose = "<entry><observation><code code=\"K\" displayName=\"Kaalium\"/>" + value("4", "mmol/L")
                + "</observation></entry><entry><organizer><component><observation>" + value("5", "")
                + "</observation></component></organizer></entry>"
                + "<entry><observation><code code=\"N\" displayName=\"Naatrium\"/></observation></entry>";
        Document before = strict(utf8(cda)), page = strict(utf8(cda.substring(0, end) + loose + cda.substring(end)));
        assertEquals(cells(labTable(before)), cells(labTable(page)));
        assertFalse(before.text().contains(words));
        String text = page.selectFirst("h2:containsOwn(Laboratoorsed uuringud)")
                .parent()
                .text();
        assertTrue(text.endsWith(" Kaalium: " + words + " " + words), text);
        // Nor does it look into a section inside this one, not even for an analysis.
        String inside =
                "<component><section><code code=\"ANA\"/><entry><procedure><code code=\"P\" displayName=\"Paneel\"/>"
                        + "<entryRelationship><observation><code code=\"K\" displayName=\"Kaalium\"/>"
                        + value("4", "mmol/L")
                        + "</observation></entryRelationship></procedure></entry><entry><observation><code code=\"N\" displayName=\"Naatrium\"/>"
                        + value("5", "mmol/L") + "</observation></entry></section></component>";
        page = strict(utf8(cda.substring(0, end) + inside + cda.substring(end)));
        assertEquals(cells(labTable(before)), cells(labTable(page)));
        text = page.selectFirst("h2:containsOwn(Laboratoorsed uuringud)")
                .parent()
                .text();
        assertTrue(text.endsWith(" Paneel: Kaalium: " + words + " Naatrium: " + words), text);
    }

    /** The page writes a pulse of 65 with the unit 1/min as 651/min, on the published sample itself. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "8.1", "8.2", "9.0"})
    void aSpaceStandsBetweenAPulseOrBloodPressureAndItsUnit(String version) throws Exception {
        String page = Jsoup.parse(StrictPages.published(tsk(version))).text();
        String text = strict(tsk(version)).text();
        assertTrue(page.contains("Pulss ehk löögisagedus: 651/min"));
        assertTrue(text.contains("Pulss ehk löögisagedus: 65 1/min"));
        assertFalse(text.contains("651/min"));
        assertTrue(java.util.regex.Pattern.compile("\\d+mmHg").matcher(page).find());
        assertFalse(java.util.regex.Pattern.compile("\\d+mmHg").matcher(text).find());
        assertTrue(java.util.regex.Pattern.compile("\\d+ mmHg").matcher(text).find());
    }

    /** The repair is the published template of each version but for the two spaces. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "8.1", "8.2", "9.0"})
    void theRepairOfThePulseChangesNothingElse(String version) throws Exception {
        String space = "<xsl:text> </xsl:text>";
        String repaired = template("strict/repair-tsk-pulse.xsl");
        assertEquals(3, repaired.split(space, -1).length, "two spaces");
        assertEquals(
                template(version + "/tsk.xsl").replaceAll("\\s+", ""),
                repaired.replace(space, "").replaceAll("\\s+", ""));
    }

    private static String template(String file) throws Exception {
        try (var in = CdaStylesheets.class.getResourceAsStream("/org/helex/forge/cda/xsl/" + file)) {
            String xsl = new String(in.readAllBytes(), StandardCharsets.UTF_8);
            int start = xsl.indexOf("<xsl:template name=\"ObjektiivneLeidSyda\"");
            return xsl.substring(start, xsl.indexOf("</xsl:template>", start));
        }
    }

    /** Of several numbers in one finding the page writes the first, beside the first unit it finds. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "8.1", "8.2", "9.0"})
    void anObjectiveFindingWithSeveralNumbersIsRefused(String version) throws Exception {
        String body = "<section><code code=\"OBJFIND\"/><entry><observation classCode=\"OBS\" moodCode=\"EVN\">"
                + "<code code=\"%s\"/><effectiveTime value=\"20160601\"/>%s</observation></entry></section>";
        String cda = new String(units(version), StandardCharsets.UTF_8);
        String unitless = value("80", "");
        String index =
                "<value xsi:type=\"RTO\"><numerator value=\"80\" unit=\"kg\"/><denominator value=\"3\" unit=\"m2\"/></value>";
        for (String code : List.of("363809009", "50373000", "276361009", "420236003", "60621009", "364075005")) {
            for (String values : List.of(
                    unitless + value("176", "cm"),
                    value("80", "kg") + value("81", "kg"),
                    index + index,
                    // A number written as text, whose unit alone the page would show: "Pulss: 1/min".
                    "<value xsi:type=\"ED\">65</value><value xsi:type=\"PQ\" unit=\"1/min\"/>",
                    "<value xsi:type=\"ED\">kaalub 97</value>" + value("45", "kg"),
                    "<value xsi:type=\"PQ\" unit=\"1/min\"/>",
                    "<value xsi:type=\"PQ\" unit=\"1/min\">65</value>")) {
                byte[] several = cda.replaceFirst(
                                "<component><section>",
                                "<component>" + body.formatted(code, values) + "</component><component><section>")
                        .getBytes(StandardCharsets.UTF_8);
                var refusal = assertThrows(
                        CdaXmlException.class,
                        () -> CdaStylesheets.renderStrict(several, StrictEvidence.OPTIONS),
                        code + values);
                assertEquals("UNSAFE_FIDELITY", refusal.getMessage(), code);
            }
            byte[] one = cda.replaceFirst(
                            "<component><section>",
                            "<component>" + body.formatted(code, code.equals("60621009") ? index : unitless)
                                    + "</component><component><section>")
                    .getBytes(StandardCharsets.UTF_8);
            strict(one);
        }
        // The fault itself, on the published sample: the first number beside the unit of the second.
        String sample = new String(tsk(version), StandardCharsets.UTF_8);
        String weight = "<ns:value xsi:type=\"PQ\" value=\"45\" unit=\"kg\"/>";
        assertTrue(sample.contains(weight));
        String mixed = sample.replace(
                weight,
                "<ns:value xsi:type=\"PQ\" value=\"80\"/><ns:value xsi:type=\"PQ\" value=\"176\" unit=\"cm\"/>");
        String page = Jsoup.parse(StrictPages.published(mixed.getBytes(StandardCharsets.UTF_8)))
                .text()
                .replaceAll("[\\s\\u00a0]+", " ");
        assertTrue(page.contains("Kehakaal 80 cm"), version);
        assertThrows(
                CdaXmlException.class,
                () -> CdaStylesheets.renderStrict(mixed.getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS));
    }

    /** Every kind of value at every measurement of the page: a number is drawn, anything else refuses the document. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "8.1", "8.2", "9.0"})
    void aMeasurementThatIsNoNumberIsRefused(String version) throws Exception {
        String sample = new String(tsk(version), StandardCharsets.UTF_8);
        String type = "<ns:value xsi:type=\"";
        var lost = List.of(
                type + "ST\">65</ns:value>",
                type + "ED\">65 korda</ns:value>",
                type + "PQ\">65</ns:value>",
                type + "PQ\" unit=\"cm\">65</ns:value>",
                type + "PQ\" unit=\"cm\"/>",
                type + "PQ\" value=\" \">65</ns:value>",
                type + "ED\"><ns:reference value=\"#a\"/></ns:value>",
                type + "IVL_PQ\"><ns:low value=\"60\" unit=\"cm\"/><ns:high value=\"70\" unit=\"cm\"/></ns:value>",
                type + "IVL_PQ\"><ns:high value=\"70\"/></ns:value>",
                type + "IVL_PQ\"><ns:center value=\"65\"/></ns:value>",
                type + "CD\" code=\"N\"/>",
                type + "CD\" displayName=\"normis\"/>",
                type + "CD\" nullFlavor=\"OTH\"><ns:originalText>65</ns:originalText></ns:value>",
                type + "PQ\" nullFlavor=\"OTH\"><ns:translation value=\"65\"/></ns:value>",
                type + "PQ\" value=\"65\"/>" + type + "PQ\" value=\"66\"/>");
        String ratio = type + "RTO_PQ_PQ\">%s</ns:value>";
        String mass = "<ns:numerator value=\"45\" unit=\"kg\"/>";
        for (String code : List.of(
                "363809009",
                "50373000",
                "276361009",
                "420236003",
                "364075005",
                "271649006",
                "271650006",
                "386709002",
                "386708005",
                "420050001",
                "397535006",
                "397534005",
                "397536007")) {
            for (String value : lost) assertRefused(measured(sample, code, value), code + " " + value);
            assertRefused(
                    measured(sample, code, ratio.formatted(mass + "<ns:denominator value=\"2\"/>")), code + " ratio");
            for (String unit : List.of("", " unit=\"cm\""))
                assertTrue(
                        strict(measured(sample, code, type + "PQ\" value=\"77.31\"" + unit + "/>"))
                                .text()
                                .contains("77.31"),
                        code);
            // Where the document has no value itself, the place stays empty.
            for (String none : List.of("", type + "PQ\" nullFlavor=\"UNK\"/>"))
                assertFalse(strict(measured(sample, code, none)).text().contains("77.31"), code);
        }
        String index = "60621009";
        for (String value : lost) assertRefused(measured(sample, index, value), index + " " + value);
        for (String value : List.of(
                "",
                type + "RTO_PQ_PQ\" nullFlavor=\"UNK\"/>",
                type + "PQ\" value=\"19.7\" unit=\"kg/m2\"/>",
                ratio.formatted(mass),
                ratio.formatted("<ns:denominator value=\"2\" unit=\"m2\"/>"),
                ratio.formatted("<ns:numerator unit=\"kg\"/><ns:denominator value=\"2\" unit=\"m2\"/>"),
                ratio.formatted(mass + "<ns:denominator value=\"0\" unit=\"m2\"/>"),
                ratio.formatted(mass + "<ns:denominator value=\"2,28\" unit=\"m2\"/>"),
                ratio.formatted(mass + "<ns:denominator value=\"22801\" unit=\"cm2\"/>"),
                ratio.formatted(mass + "<ns:denominator value=\"22801\"/>"),
                ratio.formatted(mass + "<ns:denominator value=\"2.25\"/>"),
                // The height itself: the page writes 30.00 kg/m2 where 20.00 is right.
                ratio.formatted(mass + "<ns:denominator value=\"1.5\" unit=\"m\"/>")))
            assertRefused(measured(sample, index, value), index + " " + value);
        for (String unit : List.of("m2", " m2 ", "m^2", "m\u00b2")) {
            String drawn = strict(measured(
                            sample,
                            index,
                            ratio.formatted(mass + "<ns:denominator value=\"2.25\" unit=\"" + unit + "\"/>")))
                    .text();
            assertTrue(drawn.contains("20.00"), version + unit);
        }
    }

    /** The sample with another value of the first measurement of the code. */
    private static byte[] measured(String sample, String code, String value) {
        var place = java.util.regex.Pattern.compile(
                        "(<ns:code code=\"" + code
                                + "\"(?:<ns:qualifier>.*?</ns:qualifier>|(?!</ns:observation>|<ns:value).)*)"
                                + "(?:<ns:value[^>]*/>|<ns:value[^>]*>.*?</ns:value>)",
                        java.util.regex.Pattern.DOTALL)
                .matcher(sample);
        assertTrue(place.find(), code);
        return (sample.substring(0, place.start()) + place.group(1) + value + sample.substring(place.end()))
                .getBytes(StandardCharsets.UTF_8);
    }

    /**
     * The date of an analysis spans a row for each parameter, and strict takes a span of up to 100. With more the
     * words stand in place of the whole table of the section, the other analyses in it included. From 8.0 on the lab module draws every result.
     */
    @ParameterizedTest
    @CsvSource({"6.1,100", "6.1,101", "7.0,100", "7.0,101", "8.0,101", "9.0,101"})
    void anAnalysisWithMoreThanAHundredParametersTakesItsTableWithIt(String version, int parameters) throws Exception {
        String xml = new String(tskWithoutLabs(version), StandardCharsets.UTF_8);
        String analysis =
                "<entry><procedure><code code=\"%1$s\" displayName=\"%1$s\"/><effectiveTime value=\"20160601\"/>"
                        + "%2$s</procedure></entry>";
        String result = "<entryRelationship><observation><code code=\"P%1$d\" displayName=\"P%1$d\"/>"
                + "<effectiveTime value=\"20160601\"/><value xsi:type=\"PQ\" value=\"%1$d\" unit=\"g\"/></observation>"
                + "</entryRelationship>";
        StringBuilder results = new StringBuilder();
        for (int i = 0; i < parameters; i++) results.append(result.formatted(70000 + i));
        String section = "<component xmlns=\"urn:hl7-org:v3\"><section><code code=\"ANA\"/>"
                + analysis.formatted("Suur", results) + analysis.formatted("Teine", result.formatted(80000))
                + "</section></component>";
        String changed =
                xml.replaceFirst("</(ns:)?structuredBody>", java.util.regex.Matcher.quoteReplacement(section) + "$0");
        var page = CdaStylesheets.renderStrict(changed.getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS);
        String text = Jsoup.parse(page.html()).body().text();
        boolean whole = parameters <= 100 || !version.matches("6.1|7.0");
        assertEquals(whole ? 0 : 1, page.unprocessedParts());
        for (int i = 0; i < parameters; i++) assertEquals(whole, text.contains("" + (70000 + i)), text);
        assertEquals(whole, text.contains("80000"), text);
        assertEquals(whole, !text.contains("Laboratoorsed uuringud " + WORDS), text);
    }

    /** Each finding of a colonoscopy has a row, beside its own site and detail; the page writes the names as one word. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "8.1", "8.2", "9.0"})
    void eachFindingOfAColonoscopyHasARow(String version) throws Exception {
        byte[] cda = units(version);
        String heading = "h2:containsOwn(Koloskoopia uuringud) + table";
        assertTrue(Jsoup.parse(StrictPages.published(cda))
                .selectFirst(heading)
                .text()
                .contains("leid2leid3leid4"));
        var table = strict(cda).selectFirst(heading);
        var rows = cells(table);
        assertEquals(6, rows.size());
        assertEquals(
                List.of(
                        "11.06.2016",
                        "skoopia1 - skoopia1",
                        "leid1",
                        "paik1,",
                        "täpsustus1",
                        "Ambulatoorne epikriis nr skoopia1-allikas"),
                rows.get(1));
        assertEquals(
                List.of(
                        "12.06.2016",
                        "skoopia2 - skoopia2",
                        "leid2",
                        "paik2,",
                        "täpsustus2",
                        "Ambulatoorne epikriis nr skoopia2-allikas"),
                rows.get(2));
        assertEquals(List.of("leid3", "", ""), rows.get(3));
        assertEquals(List.of("leid4", "paik4,", "täpsustus4"), rows.get(4));
        assertEquals(
                List.of("13.06.2016", "skoopia3 - skoopia3", "", "", "", "Ambulatoorne epikriis nr skoopia3-allikas"),
                rows.get(5));
        assertEquals(
                List.of("3", "3", "3"),
                table.select("td[rowspan]").stream()
                        .map(td -> td.attr("rowspan"))
                        .toList());
    }

    /**
     * Why a colonoscopy was not done or was broken off is no finding, as which the page writes it. One that was not done stays
     * for its reason alone.
     */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "8.1", "8.2", "9.0"})
    void theReasonOfAMissingColonoscopyIsNoFinding(String version) throws Exception {
        String xml = new String(units(version), StandardCharsets.UTF_8);
        var matcher = java.util.regex.Pattern.compile(
                        "(?s)<procedure\\b(?:(?!</procedure>).)*skoopia1(?:(?!</procedure>).)*</procedure>")
                .matcher(xml);
        assertTrue(matcher.find());
        String done = matcher.group(), denied = done.replaceFirst("<procedure\\b", "<procedure negationInd=\"true\"");
        String reason = "<entryRelationship><observation%s><code code=\"%s\"/>"
                + "<value xsi:type=\"CD\" code=\"1\" displayName=\"soolesulgus\"/></observation></entryRelationship>";
        String heading = "Uuringu ärajäämise või katkestamise põhjus: soolesulgus";
        for (String[] shape : new String[][] {
            {denied, "", "416237000", heading},
            {done, "", "416237000", heading},
            {done, "", "394908001", heading},
            {denied, " negationInd=\"true\"", "416237000", WORDS},
            {denied, " nullFlavor=\"UNK\"", "416237000", WORDS},
            {denied.replaceFirst("(<procedure [^>]*>)", "$1<statusCode code=\"cancelled\"/>"), "", "416237000", WORDS},
            {denied, "", "999", WORDS}
        }) {
            String changed = shape[0].replaceAll("(?s)<entryRelationship\\b.*</entryRelationship>", "")
                    .replace("</procedure>", reason.formatted(shape[1], shape[2]) + "</procedure>");
            var row = cells(strict(xml.replace(done, changed).getBytes(StandardCharsets.UTF_8))
                            .selectFirst("h2:containsOwn(Koloskoopia uuringud) + table"))
                    .get(1);
            String what = version + " " + shape[1] + shape[2] + " " + row;
            assertEquals("11.06.2016", row.get(0), what);
            assertEquals(shape[3], row.get(2), what);
            assertEquals(shape[3].equals(heading) ? "skoopia1 - skoopia1" : WORDS, row.get(1), what);
        }
    }

    /**
     * A reason without a name is not recorded; the heading alone would say nothing. What was found in an examination that was
     * not done cannot hold as well, and has the words beside the reason.
     */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "8.1", "8.2", "9.0"})
    void anExaminationThatWasNotDoneHasItsReasonAlone(String version) throws Exception {
        String xml = new String(units(version), StandardCharsets.UTF_8);
        var matcher = java.util.regex.Pattern.compile(
                        "(?s)<procedure\\b(?:(?!</procedure>).)*skoopia1(?:(?!</procedure>).)*</procedure>")
                .matcher(xml);
        assertTrue(matcher.find());
        String done = matcher.group(), denied = done.replaceFirst("<procedure\\b", "<procedure negationInd=\"true\"");
        String reason =
                "<entryRelationship><observation><code code=\"416237000\"/><value xsi:type=\"CD\" %s/></observation>"
                        + "</entryRelationship>";
        String heading = "Uuringu ärajäämise või katkestamise põhjus:";
        for (String unnamed : List.of("code=\"1\"", "nullFlavor=\"UNK\"")) {
            String changed = done.replaceAll("(?s)<entryRelationship\\b.*</entryRelationship>", "")
                    .replace("</procedure>", reason.formatted(unnamed) + "</procedure>");
            for (String shape :
                    List.of(changed, changed.replaceFirst("<procedure\\b", "<procedure negationInd=\"true\""))) {
                var table = strict(xml.replace(done, shape).getBytes(StandardCharsets.UTF_8))
                        .selectFirst("h2:containsOwn(Koloskoopia uuringud) + table");
                assertFalse(table.text().contains(heading), version + table.text());
                assertEquals("[ei ole märgitud]", cells(table).get(1).get(2), version + unnamed + table.text());
            }
        }
        String both = denied.replace(
                "</procedure>", reason.formatted("code=\"1\" displayName=\"soolesulgus\"") + "</procedure>");
        var rows = cells(strict(xml.replace(done, both).getBytes(StandardCharsets.UTF_8))
                .selectFirst("h2:containsOwn(Koloskoopia uuringud) + table"));
        assertEquals(List.of(WORDS, "", ""), rows.get(1).subList(2, 5), version + rows);
        assertEquals(heading + " soolesulgus", rows.get(2).get(0), version + rows);
        // In one that was done, and then broken off, what was found holds.
        String broken = done.replace(
                "</procedure>", reason.formatted("code=\"1\" displayName=\"soolesulgus\"") + "</procedure>");
        rows = cells(strict(xml.replace(done, broken).getBytes(StandardCharsets.UTF_8))
                .selectFirst("h2:containsOwn(Koloskoopia uuringud) + table"));
        assertEquals(List.of("leid1", "paik1,", "täpsustus1"), rows.get(1).subList(2, 5), version + rows);
    }

    /** With its only dose denied a vaccination does not hold, and no table of the passport has the date of the next one. */
    @ParameterizedTest
    @ValueSource(strings = {"6.0", "7.0", "8.0", "9.0"})
    void theNextVaccinationGivesWayInEveryTable(String version) throws Exception {
        String xml = new String(passport(version), StandardCharsets.UTF_8);
        assertEquals(3, strict(passport(version)).body().text().split("20\\.05\\.2025", -1).length - 1);
        String denied =
                xml.replaceFirst("<substanceAdministration\\b", "<substanceAdministration negationInd=\"true\"");
        assertFalse(denied.equals(xml));
        String page = strict(denied.getBytes(StandardCharsets.UTF_8)).body().text();
        assertFalse(page.contains("20.05.2025"), page);
        assertTrue(page.contains("10.10.2015 Infanrix-IPV+Hib"), page);
    }

    /** An operation has its side and its other further codes on lines below its name; the page writes the name alone. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "8.1", "8.2", "9.0"})
    void anOperationHasItsSide(String version) throws Exception {
        String heading = "h2:containsOwn(Operatsioonid) + table";
        byte[] cda = operation(version, "");
        assertFalse(Jsoup.parse(StrictPages.published(cda)).body().text().contains("Parem pool"));
        List<String> row = cells(strict(cda).selectFirst(heading)).get(1);
        assertEquals("Konhoplastika Parem pool Kuumuse kasutamine", row.get(1));
        assertEquals("Operatsiooni kirjeldus", row.get(2));
        assertEquals("Statsionaarne epikriis nr 1110", row.get(3));
        assertEquals(
                2,
                strict(cda)
                        .selectFirst(heading)
                        .select("tr")
                        .get(1)
                        .select("br")
                        .size());

        // Everything but the further codes is as on the published page.
        List<String> published = cells(Jsoup.parse(StrictPages.published(cda)).selectFirst(heading))
                .get(1);
        assertEquals("Konhoplastika", published.get(1));
        assertEquals(published.get(0), row.get(0));
        assertEquals(published.subList(2, 4), row.subList(2, 4));

        // The site of the body, with a side of its own; a code without a name; a side that is not known.
        for (var one : java.util.Map.of(
                        "<ns:targetSiteCode code=\"K1\" displayName=\"põlv\"><ns:qualifier><ns:value code=\"V\""
                                + " displayName=\"vasak\"/></ns:qualifier></ns:targetSiteCode>",
                        "põlv vasak",
                        "<ns:approachSiteCode code=\"K2\"/>",
                        "K2",
                        "<ns:targetSiteCode><ns:originalText>parem silm</ns:originalText></ns:targetSiteCode>",
                        "parem silm",
                        "<ns:targetSiteCode nullFlavor=\"UNK\"/>",
                        "[ei ole märgitud]",
                        "<ns:targetSiteCode/>",
                        "")
                .entrySet())
            assertEquals(
                    ("Konhoplastika Parem pool Kuumuse kasutamine " + one.getValue()).strip(),
                    cells(strict(operation(version, one.getKey())).selectFirst(heading))
                            .get(1)
                            .get(1),
                    one.getKey());
    }

    /** An operation whose code says nothing has the sign, not an empty name. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "8.1", "8.2", "9.0"})
    void anOperationWithAnEmptyCodeHasTheSign(String version) throws Exception {
        String cda = new String(operation(version, ""), StandardCharsets.UTF_8);
        String empty = cda.replaceFirst("(?s)<ns:code\\b[^>]*displayName=\"Konhoplastika\".*?</ns:code>", "<ns:code/>");
        assertFalse(cda.equals(empty));
        assertEquals(
                NONE,
                cells(strict(utf8(empty)).selectFirst("h2:containsOwn(Operatsioonid) + table"))
                        .get(1)
                        .get(1));
    }

    /** Of three operations each has its own side, and the one without a side has none. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "8.1", "8.2", "9.0"})
    void noOperationHasTheSideOfAnother(String version) throws Exception {
        String cda = new String(tsk(version), StandardCharsets.UTF_8);
        int name = cda.indexOf("displayName=\"Konhoplastika\""),
                start = cda.lastIndexOf("<ns:entry", name),
                end = cda.indexOf("</ns:entry>", name) + "</ns:entry>".length();
        String entry = cda.substring(start, end),
                code = "(?s)(<ns:code [^>]*displayName=\")Konhoplastika(\"[^>]*>).*?</ns:code>";
        String[][] operations = {
            {"Parem op", side("Parem pool")},
            {"Ilma", ""},
            {"Vasak op", side("Vasak pool")},
            // The price list code and an unknown or an empty side; a side is not taken from a translation.
            {"Hinnakiri", side("Parem pool") + "<ns:translation code=\"P\">" + side("Vasak pool") + "</ns:translation>"
            },
            {"Tühi", "<ns:qualifier><ns:value/></ns:qualifier>"}
        };
        for (boolean turned : List.of(false, true)) {
            var entries = new ArrayList<String>();
            for (String[] one : operations) {
                String changed = entry.replaceFirst(code, "$1" + one[0] + "$2" + one[1] + "</ns:code>");
                assertFalse(changed.equals(entry));
                entries.add(changed);
            }
            var expected = new ArrayList<>(List.of(
                    "Parem op Parem pool", "Ilma", "Vasak op Vasak pool", "Hinnakiri Parem pool", "Tühi " + NONE));
            if (turned) {
                java.util.Collections.reverse(entries);
                java.util.Collections.reverse(expected);
            }
            Document page = strict(utf8(cda.substring(0, start) + String.join("", entries) + cda.substring(end)));
            List<String> names = cells(page.selectFirst("h2:containsOwn(Operatsioonid) + table")).stream()
                    .skip(1)
                    .map(row -> row.get(1))
                    .toList();
            assertEquals(expected, names.subList(0, 5));
        }
    }

    private static String side(String name) {
        return "<ns:qualifier><ns:value code=\"Z\" displayName=\"" + name + "\"/></ns:qualifier>";
    }

    /** The published sample as this version, with a site beside the first operation. */
    private static byte[] operation(String version, String site) throws Exception {
        String sample = new String(tsk(version), StandardCharsets.UTF_8);
        int operation = sample.indexOf("displayName=\"Konhoplastika\"");
        int end = sample.indexOf("</ns:procedure>", operation);
        int before = sample.indexOf("<ns:author>", operation);
        assertTrue(operation > 0 && before < end, "the operation of the sample");
        return (sample.substring(0, before) + site + sample.substring(before)).getBytes(StandardCharsets.UTF_8);
    }

    /** Two references of one result stand on a line each, every text beside its own values. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0"})
    void severalReferencesOfOneResultDoNotRunTogether(String version) throws Exception {
        String men = range("4", "6").replace("<observationRange>", "<observationRange><text>mehed</text>");
        String women = range("3", "5").replace("<observationRange>", "<observationRange><text>naised</text>");
        for (String place : List.of("B1", "B3")) {
            byte[] cda = parameterWith(version, place, men + women + deeper(value("5", "g/L")));
            assertTrue(published(cda).text().contains("mehed naised 4 - 6 3 - 5"), "the page parts text and values");
            var cell = labTable(strict(cda))
                    .select("tr")
                    .get(place.equals("B1") ? 4 : 6)
                    .select("td")
                    .get(place.equals("B1") ? 3 : 1);
            assertEquals(1, cell.select("br").size());
            assertEquals("mehed 4 - 6 naised 3 - 5", cell.text().strip());
        }
    }

    /** The note stands wherever one result does: in the first row of an analysis alone, or in a later one alone. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0"})
    void oneLaboratoryResultIsEnoughForTheNote(String version) throws Exception {
        String later = new String(units(version, "tulemuseta"), StandardCharsets.UTF_8);
        String first = new String(units(version, "otse"), StandardCharsets.UTF_8)
                .replaceAll("<value xsi:type=\"PQ\" value=\"42\"[^>]*/>", "");
        String none = later.replaceAll("<value xsi:type=\"PQ\"[^>]*/>", "");
        var notes = new ArrayList<Boolean>();
        for (String cda : List.of(first, later, none)) {
            var before = labTable(strict(cda.getBytes(StandardCharsets.UTF_8))).previousElementSibling();
            notes.add(
                    before != null
                            && before.text()
                                    .equals(
                                            "Selles dokumendi versioonis ei ole normist kõrvalekalduvad analüüside tulemused esile tõstetud."));
        }
        assertEquals(List.of(true, true, false), notes);
    }

    /** An analysis without a result between two others keeps its row, its date and its link, and they keep theirs. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0"})
    void anAnalysisWithoutAResultStandsBetweenItsNeighbours(String version) throws Exception {
        String cda = new String(units(version, "keskmine", "otse", "viimane"), StandardCharsets.UTF_8);
        int start = cda.indexOf("<entryRelationship", cda.indexOf("<code code=\"otse\""));
        int end = cda.indexOf("<reference", start);
        byte[] bare = (cda.substring(0, start) + cda.substring(end)).getBytes(StandardCharsets.UTF_8);
        assertTrue(StrictPages.published(bare).contains("rowspan=\"0\""));
        var rows = cells(labTable(strict(bare)));
        assertEquals(8, rows.size());
        assertEquals("02.06.2016", rows.get(1).get(0));
        assertEquals("23", rows.get(3).get(2));
        assertEquals(7, rows.get(4).size());
        assertEquals("04.06.2016", rows.get(4).get(0));
        assertTrue(rows.get(4).get(1).endsWith("otse"), rows.get(4).toString());
        assertEquals(List.of("", "", "", ""), rows.get(4).subList(2, 6));
        assertEquals("Ambulatoorne epikriis nr otse-allikas", rows.get(4).get(6));
        assertEquals("03.06.2016", rows.get(5).get(0));
        assertEquals("Ambulatoorne epikriis nr viimane-allikas", rows.get(5).get(6));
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
        cases.put(root.resolve("6.1-tsk/CDA_TSK_KM_1.html"), marked61("CDA_TSK_KM_1"));
        cases.put(root.resolve("6.1-tsk/CDA_TSK_KM_3.html"), marked61("CDA_TSK_KM_3"));
        for (String version : List.of("7.0", "8.0", "8.1", "8.2", "9.0"))
            cases.put(root.resolve(version + "-tsk/CDA_TSK_KM_1.html"), tsk(version));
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
