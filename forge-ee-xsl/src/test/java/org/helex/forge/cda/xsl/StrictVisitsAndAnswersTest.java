package org.helex.forge.cda.xsl;

import static org.helex.forge.cda.xsl.StrictEvidence.OPTIONS;
import static org.helex.forge.cda.xsl.StrictEvidence.compare;
import static org.helex.forge.cda.xsl.StrictEvidence.compareMarks;
import static org.helex.forge.cda.xsl.StrictEvidence.compareReference;
import static org.helex.forge.cda.xsl.StrictEvidence.naming;
import static org.helex.forge.cda.xsl.StrictEvidence.read;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.List;
import org.jsoup.Jsoup;
import org.junit.jupiter.api.Test;

/**
 * The outpatient, day care and nursing epicrises and the older referral answers against their published pages. Each
 * document is one the national standard publishes for that version; for 9.0, which has none, it is the 8.x one made to
 * name it, which is no evidence about real 9.0 documents.
 */
class StrictVisitsAndAnswersTest {
    private static final List<String> FAMILIES =
            List.of("ambulatoorne.xsl", "paevaravi.xsl", "oendusepikriis.xsl", "vastusSaatekirjale.xsl");

    /** What {@code strict-pages/*.tsv} lists for these entries; {@link StrictPageTextTest} compares the same documents. */
    private static List<StrictPages.Page> pages() throws Exception {
        Path root = Path.of(StrictVisitsAndAnswersTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
        return new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root)
                .pages.stream()
                        .filter(page -> FAMILIES.contains(
                                page.entry().substring(page.entry().indexOf('/') + 1)))
                        .toList();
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

    /** The oldest answers mark an abnormal lab result by a computed class alone. */
    @Test
    void anAbnormalResultOfAnOldAnswerIsMarkedInText() throws Exception {
        int entries = 0;
        for (StrictPages.Page page : pages()) {
            if (!page.entry().matches("5\\..*/vastusSaatekirjale\\.xsl")) continue;
            assertTrue(compareMarks(page.entry(), page.cda(), ".abnormal_analysis_value") > 0, page.name());
            entries++;
        }
        assertEquals(3, entries);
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
        int shown = 0;
        for (StrictPages.Page page : pages()) {
            if (!page.entry().endsWith("/oendusepikriis.xsl")) continue;
            String text = strict(page.cda()).body().text().replaceAll("[\\s\\p{Z}]+", " ");
            assertEquals(
                    2,
                    text.split("Saatekiri: Saatekiri õendusabiteenusele nr SaatekirjaNumber", -1).length,
                    page.name());
            shown++;
        }
        assertEquals(4, shown);
    }

    private static org.jsoup.nodes.Document strict(byte[] cda) {
        return Jsoup.parse(CdaStylesheets.renderStrict(cda, OPTIONS).html());
    }
}
