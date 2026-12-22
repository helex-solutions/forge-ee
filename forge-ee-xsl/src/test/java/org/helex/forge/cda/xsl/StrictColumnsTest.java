package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.List;
import java.util.TreeSet;
import org.junit.jupiter.api.Test;

/**
 * Every value stands under the heading it has on the published screen, also where the document has no alternative code or
 * more than one: strict shows that column, which the screen hides (HTML policy rule 15).
 */
class StrictColumnsTest {
    private static final String TRANSLATION = "(?s)<translation\\b[^>]*?(/>|>.*?</translation>)";

    @Test
    void everyValueStandsUnderTheHeadingItHasOnTheScreen() throws Exception {
        for (StrictPages.Page page : pages()) {
            String cda = new String(page.cda(), StandardCharsets.UTF_8);
            for (String variant :
                    List.of(cda, cda.replaceAll(TRANSLATION, ""), cda.replaceAll("(" + TRANSLATION + ")", "$1$1")))
                StrictEvidence.compareColumns(page.entry(), variant.getBytes(StandardCharsets.UTF_8));
        }
    }

    /**
     * The pages of many versions give the cells of a pathology examination with neither an alternative code nor a coded
     * result a rowspan of 0, which spans every later row and pushes the next examination out of the table. Strict gives
     * the examination a row of its own (HTML policy rule 16), and its other values stand where the screen has them.
     */
    @Test
    void aPathologyExaminationWithoutCodeAndResultHasARowOfItsOwn() throws Exception {
        var withZero = new TreeSet<String>();
        for (StrictPages.Page page : pages()) {
            String cda = new String(page.cda(), StandardCharsets.UTF_8);
            if (!cda.contains("\"PAT_PROC\"")) continue;
            int start = cda.indexOf("<entry", cda.indexOf("\"PAT_PROC\""));
            int end = cda.indexOf("</section>", start);
            byte[] bare = (cda.substring(0, start)
                            + cda.substring(start, end)
                                    .replaceAll(TRANSLATION, "")
                                    .replaceAll("<value xsi:type=\"CD\"[^>]*/>", "")
                            + cda.substring(end))
                    .getBytes(StandardCharsets.UTF_8);
            StrictEvidence.compareColumns(page.entry(), bare);
            StrictEvidence.compare(page.entry(), bare);
            if (StrictPages.published(bare).contains("rowspan=\"0\"")) withZero.add(page.entry());
        }
        var listed = new TreeSet<String>();
        for (String entry : StrictCatalogue.pinned().entries().keySet())
            if (StrictCatalogue.pinned().entry(entry).records().values().stream()
                    .anyMatch(StrictCatalogue.Record::ownRow)) listed.add(entry);
        assertEquals(listed, withZero);
    }

    /**
     * From some version of the document on, these pages leave out the coded result of a pathology examination. The
     * product owner decided that strict shows it, under the heading the page has for older documents (HTML policy rule
     * 17). The examinations have 0 to 3 alternative codes and 1 to 4 results, and one has neither.
     */
    @Test
    void theCodedPathologyResultIsShownForEveryVersionOfTheDocument() throws Exception {
        String examinations = null;
        var samples = new java.util.TreeMap<String, String>();
        for (StrictPages.Page page : pages()) {
            String cda = new String(page.cda(), StandardCharsets.UTF_8);
            if (page.name().endsWith("synthetic_answer_pathology")) examinations = entries(cda);
            else if (cda.contains("\"PAT_PROC\"")) samples.putIfAbsent(page.entry(), cda);
        }
        String bare = examinations
                .substring(0, examinations.indexOf("</entry>") + 8)
                .replaceAll(TRANSLATION, "")
                .replaceAll("<value xsi:type=\"CD\"[^>]*/>", "");
        var results = java.util.regex.Pattern.compile("tulemus [0-9]\\.[0-9]")
                .matcher(examinations)
                .results()
                .map(java.util.regex.MatchResult::group)
                .toList();
        assertEquals(14, results.size());
        var changed = new TreeSet<String>();
        for (var sample : samples.entrySet()) {
            String entry = sample.getKey();
            if (StrictCatalogue.pinned().entry(entry).records().values().stream()
                    .noneMatch(r -> r.action() == StrictCatalogue.Action.ALWAYS)) continue;
            changed.add(entry);
            byte[] cda = sample.getValue()
                    .replace(entries(sample.getValue()), bare + examinations + bare)
                    .getBytes(StandardCharsets.UTF_8);
            String published = StrictPages.published(cda);
            assertEquals(false, published.contains("tulemus 1.1"), entry + ": the page shows the result itself");
            var strict = org.jsoup.Jsoup.parse(
                    CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html());
            assertEquals(
                    results,
                    StrictEvidence.pathologyResults(strict).stream()
                            .map(org.jsoup.nodes.Element::text)
                            .toList(),
                    entry);
            var table = strict.selectFirst(StrictEvidence.PATHOLOGY);
            var widths = StrictEvidence.widths(table);
            var rows = table.select("> tr, > thead > tr, > tbody > tr");
            for (int i = 1; i < rows.size(); i++)
                if (!rows.get(i).children().hasAttr("colspan"))
                    assertEquals(widths.get(0), widths.get(i), entry + ": " + rows.get(i));
            StrictEvidence.compareColumns(entry, cda);
            StrictEvidence.compare(entry, cda);
        }
        assertEquals(
                new TreeSet<>(List.of(
                        "6.0/ambulatoorne.xsl",
                        "7.0/ambulatoorne.xsl",
                        "6.0/epikriis.xsl",
                        "7.0/epikriis.xsl",
                        "6.0/vastusSaatekirjale.xsl",
                        "7.0/vastusSaatekirjale.xsl")),
                changed);
    }

    /** The examinations of the document's pathology section. */
    private static String entries(String cda) {
        int start = cda.indexOf("<entry", cda.indexOf("\"PAT_PROC\""));
        return cda.substring(start, cda.lastIndexOf("</entry>", cda.indexOf("</section>", start)) + 8);
    }

    private static List<StrictPages.Page> pages() throws Exception {
        Path root = Path.of(StrictColumnsTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
        return new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root).pages;
    }
}
