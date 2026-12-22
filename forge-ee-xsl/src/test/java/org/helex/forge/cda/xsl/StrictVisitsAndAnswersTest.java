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
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.List;
import org.helex.forge.cda.CdaXmlException;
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

    /**
     * These versions mark no abnormal lab result, and say so where there is one to look at. Each draws an older
     * document's results by another template, chosen by the last digit of the document's own version.
     */
    @Test
    void aPageThatMarksNoLabResultSaysSo() throws Exception {
        String note = StrictCatalogue.NOTES.iterator().next();
        String before = "p:containsOwn(" + note + ") + table";
        var shown = new java.util.TreeSet<String>();
        for (StrictPages.Page page : allPages()) {
            // A birth summary has the mother's results and the newborn's; its test is below.
            if (page.entry().endsWith("/synniepikriis.xsl")) continue;
            if (!page.entry()
                    .matches("([67]\\.0/(ambulatoorne|epikriis|saatekiri|vastusSaatekirjale)|6\\.1/saatekiri"
                            + "|(8\\.[01]|9\\.0)/vastusSaatekirjale)\\.xsl")) {
                assertFalse(strict(page.cda()).text().contains(note), page.name());
                continue;
            }
            String sample = new String(page.cda(), StandardCharsets.UTF_8);
            for (String version : List.of("2", "9")) {
                String cda =
                        sample.replaceFirst("(<templateId [^>]*extension=\"[0-9.]*)[0-9]\"", "$1" + version + "\"");
                int start = cda.indexOf("<code code=\"ANA\"");
                // From 8.0 the newer template is filled by the page's script, which marks them.
                if (version.equals("9") && page.entry().matches("[89]\\..*")) start = -1;
                int notes = strict(cda.getBytes(StandardCharsets.UTF_8))
                        .select(before)
                        .size();
                assertEquals(start < 0 ? 0 : 1, notes, page.name() + ", version " + version);
                if (start < 0) continue;
                shown.add(page.entry() + " " + version);
                int end = cda.indexOf("</section>", start);
                String none = cda.substring(0, start)
                        + cda.substring(start, end)
                                .replaceAll("(?s)<entry[ >].*</entry>", "")
                                .replaceAll("(?s)<tbody[ >].*</tbody>", "")
                        + cda.substring(end);
                String text = strict(none.getBytes(StandardCharsets.UTF_8)).text();
                assertTrue(text.contains("Analüüsid") || text.contains("Laboratoorsed uuringud"), page.name());
                assertFalse(text.contains(note), page.name() + ", version " + version + ", without a result");
            }
        }
        assertEquals(21, shown.size(), shown.toString());
    }

    /** Below template version 4 a birth summary marks no abnormal result, neither the mother's nor the newborn's. */
    @Test
    void anOldBirthSummarySaysThatItMarksNoLabResult() throws Exception {
        String note = StrictCatalogue.NOTES.iterator().next();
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

    /** The oldest answers mark an abnormal lab result by a computed class alone. */
    @Test
    void anAbnormalResultOfAnOldAnswerIsMarkedInText() throws Exception {
        var entries = new java.util.TreeSet<String>();
        for (StrictPages.Page page : pages()) {
            if (!page.entry().matches("5\\..*/vastusSaatekirjale\\.xsl")) continue;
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
    void boldTextUnderAPrefixIsShownAndALineBreakUnderOneIsRefused() throws Exception {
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
        assertEquals(
                "UNSAFE_FIDELITY",
                assertThrows(CdaXmlException.class, () -> strict(broken)).getMessage());
    }

    private static org.jsoup.nodes.Document strict(byte[] cda) {
        return Jsoup.parse(CdaStylesheets.renderStrict(cda, OPTIONS).html());
    }
}
