package org.helex.forge.cda.xsl;

import static org.helex.forge.cda.xsl.StrictEvidence.OPTIONS;
import static org.helex.forge.cda.xsl.StrictEvidence.compare;
import static org.helex.forge.cda.xsl.StrictEvidence.compareMarks;
import static org.helex.forge.cda.xsl.StrictEvidence.compareReference;
import static org.helex.forge.cda.xsl.StrictEvidence.naming;
import static org.helex.forge.cda.xsl.StrictEvidence.read;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.List;
import org.jsoup.Jsoup;
import org.junit.jupiter.api.Test;

/**
 * The outpatient, day care, nursing and birth epicrises and the referral answers against their published pages. Each
 * document is one the national standard publishes for that version; for 9.0, which has none, it is the 8.x one made to
 * name it, which is no evidence about real 9.0 documents.
 */
class StrictVisitsAndAnswersTest {
    private static final List<String> FAMILIES = List.of(
            "ambulatoorne.xsl", "paevaravi.xsl", "oendusepikriis.xsl", "synniepikriis.xsl", "vastusSaatekirjale.xsl");

    /** What the 5.x page marks by a red border or a computed class. */
    private static final String MARKED = "td.red-left-border, .abnormal-analysis-value";

    /** What {@code strict-pages/*.tsv} lists for these entries; {@link StrictPageTextTest} compares the same documents. */
    private static List<StrictPages.Page> pages() throws Exception {
        return allPages().stream()
                .filter(page ->
                        FAMILIES.contains(page.entry().substring(page.entry().indexOf('/') + 1)))
                .toList();
    }

    private static List<StrictPages.Page> allPages() throws Exception {
        Path root = Path.of(StrictVisitsAndAnswersTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
        return new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root).pages;
    }

    @Test
    void everyEntryShowsWhatItsPublishedPageShows() throws Exception {
        for (StrictPages.Page page : pages()) compare(page.entry(), page.cda());
    }

    @Test
    void outputsMatchTheirDraftReferences() throws Exception {
        for (StrictPages.Page page : pages()) {
            // As for the first entries: a version shown another one's document has no reference.
            if (page.entry().startsWith("9.0/")) continue;
            String document = page.document().getFileName().toString().replace(".xml", ".html");
            compareReference(page.entry().replace('/', '-').replace(".xsl", "/") + document, page.cda());
        }
    }

    /** The page marks these by a red border or by a computed class drawn in red, and in no other way. */
    @Test
    void everyAbnormalFindingAndResultIsMarkedInText() throws Exception {
        for (StrictPages.Page page : pages()) {
            if (!page.entry().endsWith("/ambulatoorne.xsl") || page.name().contains("active")) continue;
            boolean old = page.entry().startsWith("5.");
            int findings = compareMarks(
                    page.entry(), page.cda(), "td.red-left-border" + (old ? ", .abnormal-analysis-value" : ""));
            int results = old
                    ? Jsoup.parse(StrictPages.published(page.cda()))
                            .select(".abnormal-analysis-value")
                            .size()
                    : 0;
            assertTrue(findings - results > 0, page.name() + " has an abnormal finding");
            assertTrue(!old || results > 0, page.name() + " has an abnormal lab result");
        }
    }

    /**
     * A result not given "differs" from a reference in words, so the 5.x page gives it its red class and shows nothing;
     * strict must not call it abnormal. The red border of a finding shows without text, so there the mark stays.
     */
    @Test
    void aMissingResultIsNotCalledAbnormal() throws Exception {
        for (String version : List.of("5.1", "5.2")) {
            String entry = version + "/ambulatoorne.xsl";
            String sample = null;
            for (StrictPages.Page page : pages())
                if (page.entry().equals(entry)) sample = new String(page.cda(), StandardCharsets.UTF_8);
            int before = compareMarks(entry, sample.getBytes(StandardCharsets.UTF_8), MARKED);
            String missing = sample.replaceFirst(
                    "(?s)<value xsi:type=\"PQ\" value=\"7.95\" unit=\"[^\"]*\"/>(.*?<referenceRange.*?)"
                            + "<value xsi:type=\"IVL_PQ\".*?</value>",
                    "<value xsi:type=\"PQ\" nullFlavor=\"NI\"/>$1<value xsi:type=\"ST\">negatiivne</value>");
            assertNotEquals(sample, missing);
            byte[] cda = missing.getBytes(StandardCharsets.UTF_8);
            var published = Jsoup.parse(StrictPages.published(cda)).select(".abnormal-analysis-value");
            assertEquals(1, published.stream().filter(e -> e.text().isBlank()).count(), "the page's empty red result");
            compare(entry, cda);
            assertTrue(compareMarks(entry, cda, MARKED) <= before, entry);
            assertEquals(
                    0,
                    strict(cda)
                            .select("span:matchesWholeOwnText(^\\s*\\(!\\)$)")
                            .size(),
                    entry);

            String unnamed = sample.replaceFirst(
                    "(<code [^>]*displayName=\")[^\"]*(\"/>(?:(?!</observation>)(?s:.))*?<interpretationCode code=\"FINDING\")",
                    "$1$2");
            assertNotEquals(sample, unnamed);
            cda = unnamed.getBytes(StandardCharsets.UTF_8);
            compare(entry, cda);
            assertEquals(before, compareMarks(entry, cda, MARKED), entry);
            assertEquals(
                    1,
                    strict(cda).select("td:matchesWholeOwnText(^\\s*\\(!\\)$)").size(),
                    entry);
        }
    }

    /** As above for a table the page's script fills: our lab module draws it, and marked such a result until now. */
    @Test
    void aMissingResultInAScriptFilledTableIsNotCalledAbnormal() throws Exception {
        for (String entry : List.of("8.0/ambulatoorne.xsl", "8.1/paevaravi.xsl", "9.0/ambulatoorne.xsl")) {
            String sample = new String(
                    naming(read(entry.contains("paeva") ? "CDA_Paevaravi.xml" : "CDA_Ambulatoorne.xml"), entry),
                    StandardCharsets.UTF_8);
            String missing = sample.replaceAll(
                    "(<value xsi:type=\"PQ\" )value=\"[^\"]*\"(?=[^>]*>(?:(?!</organizer>)(?s:.)){0,1500}?<referenceRange)",
                    "$1nullFlavor=\"NI\"");
            int before = labMarks(sample);
            int after = labMarks(missing);
            assertTrue(0 < after && after < before, entry + ": " + before + " marks, then " + after);
            assertEquals(
                    0,
                    strict(missing.getBytes(StandardCharsets.UTF_8))
                            .select("td:matchesWholeText(^[\\s\\p{Z}]*\\(!\\)$)")
                            .size(),
                    entry);
        }
    }

    private static int labMarks(String cda) {
        return strict(cda.getBytes(StandardCharsets.UTF_8))
                .select("strong + *, td:has(strong):contains((!))")
                .size();
    }

    /**
     * 8.1 gives a pathology row with neither a value nor a translated code a row span of 0, which a browser stretches
     * over the rest of the table; 9.0 writes 1. Strict draws the row of 8.1 as that of 9.0 (HTML policy rule 16).
     */
    @Test
    void aPathologyRowWithoutValueOrTranslationIsNotStretchedOverTheTable() throws Exception {
        String sample = new String(read("CDA_Paevaravi.xml"), StandardCharsets.UTF_8);
        int start = sample.indexOf("<code code=\"PAT_PROC\"");
        int end = sample.indexOf("</section>", start);
        String bare = sample.substring(0, start)
                + sample.substring(start, end)
                        .replaceAll("(?s)<!--.*?-->", "")
                        .replaceAll("<translation [^>]*/>", "")
                        .replaceAll("(?s)<value [^>]*(/>|>.*?</value>)", "")
                + sample.substring(end);
        byte[] cda = bare.getBytes(StandardCharsets.UTF_8);
        String table = "h2:containsOwn(Patoloogia uuringud) ~ table";
        String corrected =
                strict(naming(cda, "9.0/paevaravi.xsl")).select(table).outerHtml();
        assertTrue(corrected.contains("<td"), corrected);
        assertEquals(
                corrected.replace(" rowspan=\"1\"", ""),
                strict(cda).select(table).outerHtml());
    }

    /**
     * When both bounds of a titre are above the reference, a 5.x stylesheet writes its class twice without a space, and
     * no CSS rule colours the value. The product owner decided on 2026-12-22 that strict marks it, once.
     */
    @Test
    void aResultJudgedAbnormalTwiceIsMarkedOnce() throws Exception {
        for (var family : java.util.Map.of(
                        "CDA_Ambulatoorne.xml",
                        List.of(
                                "5.1/ambulatoorne.xsl",
                                "5.2/ambulatoorne.xsl",
                                "5.0/epikriis.xsl",
                                "5.1/epikriis.xsl",
                                "5.2/epikriis.xsl"),
                        "Vastus_saatekirjale.xml",
                        List.of(
                                "5.0/vastusSaatekirjale.xsl",
                                "5.1/vastusSaatekirjale.xsl",
                                "5.2/vastusSaatekirjale.xsl"))
                .entrySet()) {
            String sample = java.nio.file.Files.readString(Path.of(StrictVisitsAndAnswersTest.class
                    .getResource("/org/helex/forge/cda/xsl/strict-pages/cases/5.1/" + family.getKey())
                    .toURI()));
            String both = sample.replaceFirst(
                    "<numerator value=\"1\"/>\\s*<denominator value=\"1000\"/>",
                    "<numerator xsi:type=\"IVL_PQ\"><high value=\"1\"/></numerator><denominator xsi:type=\"IVL_PQ\">"
                            + "<low value=\"1000\"/><high value=\"2000\"/></denominator>");
            assertNotEquals(sample, both);
            for (String entry : family.getValue()) {
                byte[] cda = naming(both.getBytes(StandardCharsets.UTF_8), entry);
                String twice = "[class~=^(abnormal[-_]analysis[-_]value){2}$]";
                var published = Jsoup.parse(StrictPages.published(cda)).select(twice);
                assertEquals(1, published.size(), entry);
                compare(entry, cda);
                String value = published.first().text();
                assertTrue(value.contains("2000"), entry + ": " + value);
                String text = strict(cda).body().text();
                assertTrue(text.contains(value + " (!)"), entry);
                assertFalse(text.contains("(!) (!)"), entry);
            }
        }
    }

    private static final String LAB_NOTE =
            "Selles dokumendi versioonis ei ole normist kõrvalekalduvad analüüside tulemused esile tõstetud.";

    private static final String LAB_HEADING = "h2:matchesOwn(^(Analüüsid|Laboratoorsed uuringud)$)";

    /**
     * Which lab table a page draws depends on the version of the document, and not all of them mark an abnormal result.
     * Every entry with lab results is drawn for every version, each result far above its reference: a table marks them
     * or stands under the note, never neither and never both.
     */
    @Test
    void aLabTableMarksItsAbnormalResultsOrSaysThatItDoesNot() throws Exception {
        var noted = new java.util.TreeMap<String, java.util.TreeSet<Integer>>();
        var marked = new java.util.TreeMap<String, java.util.TreeSet<Integer>>();
        for (StrictPages.Page page : allPages()) {
            // A birth summary has the mother's results and the newborn's; its test is below.
            if (page.entry().endsWith("/synniepikriis.xsl")) continue;
            var document = withoutPrefix(page.cda());
            if (!hasLabResults(page, document, true)) continue;
            String labNote = LAB_NOTE;
            for (String type : types(page.entry(), document)) {
                if (!type.isEmpty())
                    document.selectFirst("ClinicalDocument > code").attr("code", type);
                for (int version = 1; version <= 10; version++) {
                    String where = page.name() + " " + type + ", version " + version;
                    var html = strict(versioned(whereItIsRead(document, page.entry(), version), page.entry(), version));
                    for (var table :
                            new java.util.LinkedHashSet<>(html.select("td:contains(99999):not(:has(table))").stream()
                                    .map(cell -> labTable(page.entry(), cell))
                                    .toList())) {
                        var before = table.previousElementSibling();
                        boolean note = before != null
                                && before.normalName().equals("p")
                                && before.text().equals(labNote);
                        assertEquals(!note, table.text().contains("(!)"), where);
                        (note ? noted : marked)
                                .computeIfAbsent(
                                        page.entry().replace(".xsl", "") + (type.isEmpty() ? "" : " " + type),
                                        k -> new java.util.TreeSet<>())
                                .add(version);
                    }
                    assertEquals(
                            html.select("p:containsOwn(" + labNote + ") + table")
                                    .size(),
                            html.select("p:containsOwn(" + labNote + ")").size(),
                            where);
                }
            }
        }
        assertEquals(
                """
                1.0/0.9/main [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                1.0/0.91/main [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                1.0/1.0/main [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                2.0/main [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                3.0/main [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                4.0/epikriis [1, 2, 3]
                4.0/main [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                5.0/epikriis [1, 2, 3]
                5.0/main [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                5.0/vastusSaatekirjale [1, 2]
                5.1/ambulatoorne [1, 2, 3, 4]
                5.1/epikriis [1, 2, 3]
                5.1/main [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                5.1/vastusSaatekirjale [1, 2]
                5.2/ambulatoorne [1, 2, 3, 4]
                5.2/epikriis [1, 2, 3]
                5.2/main [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                5.2/vastusSaatekirjale [1, 2]
                6.0/ambulatoorne [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                6.0/epikriis [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                6.0/main [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                6.0/saatekiri [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                6.0/vastusSaatekirjale [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                6.1/saatekiri [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                6.1/tsk [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                7.0/ambulatoorne [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                7.0/epikriis [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                7.0/main [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                7.0/saatekiri [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                7.0/tsk [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                7.0/vastusSaatekirjale [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                8.0/main [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                8.0/saatekiri [1, 2, 10]
                8.0/vastusSaatekirjale [1, 2]
                8.1/paevaravi [1, 2, 3, 10]
                8.1/saatekiri [1, 2, 10]
                8.1/vastusSaatekirjale [1, 2]
                8.2/saatekiri [1, 2, 10]
                9.0/main [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                9.0/paevaravi [1, 2, 3, 10]
                9.0/saatekiri 63.5 [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                9.0/saatekiri 63.6 [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                9.0/saatekiri 63.7 [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                9.0/vastusSaatekirjale [1, 2]
                """,
                noted.entrySet().stream()
                        .map(e -> e.getKey() + " " + e.getValue() + "\n")
                        .collect(java.util.stream.Collectors.joining()));
        assertTrue(marked.containsKey("9.0/saatekiri 63.1"), marked.toString());
    }

    /** Analyses may be listed without a result; then no mark is missing, and the page has no note. */
    @Test
    void aLabTableWithoutAResultHasNoNote() throws Exception {
        int listed = 0;
        for (StrictPages.Page page : allPages()) {
            if (!page.entry().matches("[4-7].*")) continue;
            var document = withoutPrefix(page.cda());
            if (!hasLabResults(page, document, false)) continue;
            for (int version : List.of(1, 2, 9)) {
                var html = strict(versioned(document, page.entry(), version));
                // The dispatchers write their headings in cells.
                String heading = page.entry().endsWith("/main.xsl") ? LAB_HEADING.replace("h2:", "td:") : LAB_HEADING;
                assertEquals(1, html.select(heading).size(), page.name());
                if (html.select(LAB_HEADING + " ~ * td").stream()
                        .anyMatch(cell -> !cell.text().isBlank())) listed++;
                assertFalse(html.text().contains(LAB_NOTE), page.name() + ", version " + version);
            }
        }
        assertTrue(listed > 20, "pages that list analyses: " + listed);
    }

    /** The table of a result. The first collection has a table of dates and results of its own in a cell of the lab table. */
    private static org.jsoup.nodes.Element labTable(String entry, org.jsoup.nodes.Element cell) {
        var table = cell.closest("table");
        if (!entry.startsWith("1.0/") || !table.select("td").first().text().equals("Kuupäev")) return table;
        return table.parent().closest("table");
    }

    /** From 9.0 the referral chooses its lab table by the type of the document as well. */
    private static List<String> types(String entry, org.jsoup.nodes.Document document) {
        return entry.equals("9.0/saatekiri.xsl") ? List.of("63.1", "63.5", "63.6", "63.7") : List.of("");
    }

    /** The document as one of this version of its type; the 5.x answers know their first versions as 1.1 and 1.2. */
    static byte[] versioned(org.jsoup.nodes.Document document, String entry, int version) {
        var copy = document.clone();
        copy.outputSettings().prettyPrint(false);
        var template = copy.selectFirst("ClinicalDocument > templateId");
        String id = template.attr("extension");
        String type =
                entry.endsWith("/epikriis.xsl") ? "1.3.6.1.4.1.28284.6.1.1.1" : id.substring(0, id.lastIndexOf('.'));
        template.attr("extension", type + (entry.matches("5.*/vastus.*") && version < 3 ? ".1." : ".") + version);
        return copy.outerHtml().getBytes(StandardCharsets.UTF_8);
    }

    /** The older tables show a result at one level alone, and are refused for one at the other (HTML policy rule 26). */
    private static org.jsoup.nodes.Document whereItIsRead(
            org.jsoup.nodes.Document document, String entry, int version) {
        boolean oldAnswer = entry.matches("[89].*/vastusSaatekirjale\\.xsl") && version < 3;
        if (!oldAnswer && !entry.matches("[4-7].*") || entry.matches(".*/(tsk|main)\\.xsl")) return document;
        var copy = document.clone();
        boolean first = oldAnswer || entry.matches("[67].*/vastusSaatekirjale\\.xsl") && version % 10 < 3;
        for (var analysis :
                copy.select("section:has(> code[code=ANA]) > entry > procedure > entryRelationship > observation")) {
            if (!first) analysis.select("> value").remove();
            else if (!analysis.select("observation observation > value").isEmpty()) {
                analysis.selectFirst("> code")
                        .after(analysis.selectFirst("observation observation > value")
                                .clone());
                analysis.select("observation observation > value").remove();
            }
        }
        return copy;
    }

    /** The document with the elements of the clinical namespace written without a prefix, as most documents have them. */
    private static org.jsoup.nodes.Document withoutPrefix(byte[] cda) {
        String text = new String(cda, StandardCharsets.UTF_8);
        var root = java.util.regex.Pattern.compile("<([\\w.-]+):ClinicalDocument\\b[^>]*>")
                .matcher(text);
        if (root.find()) {
            assertTrue(root.group().contains(" xmlns=\"urn:hl7-org:v3\""), root.group());
            text = text.replaceAll("<(/?)" + java.util.regex.Pattern.quote(root.group(1)) + ":", "<$1");
        }
        return Jsoup.parse(text, "", org.jsoup.parser.Parser.xmlParser());
    }

    /** A document whose lab section these tests cannot fill must draw no lab table, or it would pass them unseen. */
    private static boolean hasLabResults(StrictPages.Page page, org.jsoup.nodes.Document document, boolean results)
            throws Exception {
        if (prepareLabResults(document, results)) {
            // The health certificate has one date for the results of a parameter, so there the deeper one stands alone.
            if (page.entry().endsWith("/tsk.xsl"))
                document.select("section:has(> code[code=ANA]) observation:has(observation) > value")
                        .remove();
            return true;
        }
        // The table of the oldest documents stands there empty when the document has no such section.
        assertEquals(
                "", strict(page.cda()).select(LAB_HEADING + " ~ * td").text().strip(), page.name());
        return false;
    }

    /** Below template version 4 a birth summary marks no abnormal result, neither the mother's nor the newborn's. */
    @Test
    void anOldBirthSummarySaysThatItMarksNoLabResult() throws Exception {
        String note = LAB_NOTE;
        int old = 0;
        for (StrictPages.Page page : pages()) {
            if (!page.entry().endsWith("/synniepikriis.xsl")) continue;
            String cda = new String(page.cda(), StandardCharsets.UTF_8);
            if (!page.name().contains("birth_old")) {
                assertFalse(strict(page.cda()).text().contains(note), page.name());
                continue;
            }
            var tables = strict(page.cda()).select("p:containsOwn(" + note + ") + table");
            assertEquals(2, tables.size(), page.name());
            assertTrue(
                    tables.get(0).text().contains("75") && tables.get(1).text().contains("260"), page.name());
            String none = cda.replaceAll("(?s)(<code code=\"[MB]ANA\".*?)<entry[ >].*?(</section>)", "$1$2");
            assertFalse(strict(none.getBytes(StandardCharsets.UTF_8)).text().contains(note), page.name());
            old++;
        }
        assertEquals(2, old);
    }

    /**
     * Gives the lab section results where any version of the page looks for them, as the entries and as the text of the
     * section, all 99999 against a reference of 4 to 6; or takes every result out. Whether the document has such a
     * section.
     */
    private static boolean prepareLabResults(org.jsoup.nodes.Document document, boolean results) {
        boolean found = false;
        for (var section : document.select("section:has(> code[code=ANA])")) {
            found = true;
            for (var observation : section.select("observation")) {
                observation.select("> value").remove();
                if (!results) continue;
                // One result for each analysis: with a second the older tables are refused (HTML policy rule 22).
                var analysis = observation.parent().closest("observation");
                if (observation.select("observation").size() > 1
                        || analysis != null && analysis.selectFirst("value[value=99999]") != null) continue;
                // The table of 4.0 is refused when only some results of an analysis have a reference (rule 28).
                if (analysis != null && analysis.selectFirst("> referenceRange") == null)
                    analysis.append("<referenceRange><observationRange></observationRange></referenceRange>");
                if (observation.selectFirst("> effectiveTime") == null)
                    observation.selectFirst("> code").after("<effectiveTime value=\"201401010101\"/>");
                observation
                        .selectFirst("> effectiveTime")
                        .after("<value xsi:type=\"PQ\" value=\"99999\" unit=\"g/L\">99999</value>");
            }
            if (results)
                for (var range : section.select("observationRange"))
                    // The first collection draws the reference from its text, all others from its value.
                    range.html((range.selectFirst("> text") == null ? "" : "<text>4 - 6</text>")
                            + "<value xsi:type=\"IVL_PQ\" unit=\"g/L\"><low value=\"4\" inclusive=\"true\"/>"
                            + "<high value=\"6\" inclusive=\"true\"/></value>");
            // The first collection leaves the text out.
            if (section.selectFirst("> text") == null)
                section.selectFirst("> code").after("<text/>");
            section.selectFirst("> text")
                    .html("<table><thead><tr><th>Analüüs</th><th>Parameeter</th><th>Referents</th><th>01.01.14</th>"
                            + "<th>ühik</th></tr></thead><tbody>"
                            + (results
                                    ? "<tr><td rowspan=\"1\">B-CBC</td><td>B-WBC</td><td>4 - 6</td><td>99999</td><td>g/L</td></tr>"
                                    : "")
                            + "</tbody></table>");
        }
        return found;
    }

    /** The oldest answers mark an abnormal lab result by a computed class alone. */
    @Test
    void anAbnormalResultOfAnOldAnswerIsMarkedInText() throws Exception {
        var entries = new java.util.TreeSet<String>();
        for (StrictPages.Page page : pages()) {
            if (!page.entry().matches("5\\..*/vastusSaatekirjale\\.xsl")
                    || page.name().endsWith("pathology")) continue;
            assertTrue(compareMarks(page.entry(), page.cda(), ".abnormal_analysis_value") > 0, page.name());
            entries.add(page.entry());
        }
        assertEquals(3, entries.size());
    }

    /** An open case says so on the page, in brown; a finished one does not. */
    @Test
    void anOpenCaseSaysThatItIsNotFinished() throws Exception {
        String warning = "Haigusjuhtum ei ole veel lõpetatud. Ravi jätkub!";
        String sample = new String(read("CDA_Ambulatoorne.xml"), StandardCharsets.UTF_8);
        assertEquals(
                0,
                strict(sample.getBytes(StandardCharsets.UTF_8))
                        .select("b:containsOwn(" + warning + ")")
                        .size());
        int shown = 0;
        for (StrictPages.Page page : pages()) {
            if (!page.name().contains("active")) continue;
            for (String entry : List.of("8.0/ambulatoorne.xsl", "8.1/ambulatoorne.xsl", "9.0/ambulatoorne.xsl")) {
                var warnings = strict(naming(page.cda(), entry)).select("b:containsOwn(" + warning + ")");
                assertEquals(1, warnings.size(), entry);
                shown++;
            }
        }
        assertEquals(3, shown);
    }

    /**
     * The nursing page prints this line in two headers, one of them for a partial print. strict-pages/nursing.tsv leaves
     * that one out, which would also excuse losing the other.
     */
    @Test
    void theNursingPageNamesItsReferral() throws Exception {
        var shown = new java.util.TreeSet<String>();
        for (StrictPages.Page page : pages()) {
            if (!page.entry().endsWith("/oendusepikriis.xsl")) continue;
            String text = strict(page.cda()).body().text().replaceAll("[\\s\\p{Z}]+", " ");
            assertEquals(
                    2,
                    text.split("Saatekiri: Saatekiri õendusabiteenusele nr SaatekirjaNumber", -1).length,
                    page.name());
            shown.add(page.entry());
        }
        assertEquals(4, shown.size());
    }

    /** A document written under a prefix has it in its narrative too, which this page copies as it is. */
    @Test
    void boldTextUnderAPrefixIsShownAndALineBreakUnderOneGivesWay() throws Exception {
        String sample = null;
        for (StrictPages.Page page : pages())
            if (page.entry().equals("5.1/ambulatoorne.xsl")) sample = new String(page.cda(), StandardCharsets.UTF_8);
        String prefixed = sample.replace("<ClinicalDocument ", "<ClinicalDocument xmlns:ns=\"urn:hl7-org:v3\" ");
        String bold = prefixed.replace(
                "<content>Anamneesi tekst </content>",
                "<content>Anamneesi <ns:content styleCode=\"Bold\">oluline</ns:content> tekst</content>");
        assertNotEquals(prefixed, bold);
        assertTrue(strict(bold.getBytes(StandardCharsets.UTF_8))
                .select("p")
                .eachText()
                .contains("Anamneesi oluline tekst"));
        byte[] broken = prefixed.replace("Anamneesi tekst ", "1<ns:br/>0").getBytes(StandardCharsets.UTF_8);
        var page = CdaStylesheets.renderStrict(broken, OPTIONS);
        assertEquals(1, page.unprocessedParts());
        assertFalse(
                Jsoup.parse(page.html()).select("p").eachText().contains("10"), "the page would read 1 and 0 as 10");
    }

    private static org.jsoup.nodes.Document strict(byte[] cda) {
        return Jsoup.parse(CdaStylesheets.renderStrict(cda, OPTIONS).html());
    }
}
