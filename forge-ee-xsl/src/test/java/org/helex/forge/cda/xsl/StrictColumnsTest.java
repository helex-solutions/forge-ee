package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.List;
import java.util.TreeSet;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.junit.jupiter.api.Test;

/**
 * Every value stands under the heading it has on the published screen, also where the document has no alternative code or
 * more than one: strict shows that column, which the screen hides (HTML policy rule 15).
 */
class StrictColumnsTest {
    /** The start of an element name; some documents write a prefix before every name. */
    private static final String PREFIX = "(?:[\\w.-]+:)?";

    private static final String TRANSLATION =
            "(?s)<" + PREFIX + "translation\\b[^>]*?(/>|>.*?</" + PREFIX + "translation>)";
    private static final Pattern EXAMINATIONS =
            Pattern.compile("(?s)\"PAT_PROC\".*?(<" + PREFIX + "entry\\b.*?)</" + PREFIX + "section>");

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
            Matcher section = EXAMINATIONS.matcher(cda);
            assertTrue(section.find(), page.name());
            int start = section.start(1);
            int end = section.end(1);
            byte[] bare = (cda.substring(0, start)
                            + cda.substring(start, end)
                                    .replaceAll(TRANSLATION, "")
                                    .replaceAll("<" + PREFIX + "value xsi:type=\"CD\"[^>]*/>", "")
                            + cda.substring(end))
                    .getBytes(StandardCharsets.UTF_8);
            StrictEvidence.compareColumns(page.entry(), bare);
            StrictEvidence.compare(page.entry(), bare, StrictCertificatesTest.corrections(page.entry()));
            if (StrictPages.published(bare).contains("rowspan=\"0\"")) withZero.add(page.entry());
        }
        var listed = new TreeSet<String>();
        for (String entry : StrictCatalogue.pinned().entries().keySet())
            if (StrictCatalogue.pinned().entry(entry).records().values().stream()
                    .anyMatch(StrictCatalogue.Record::ownRow)) listed.add(entry);
        assertEquals(listed, withZero);
    }

    private static List<StrictPages.Page> pages() throws Exception {
        Path root = Path.of(StrictColumnsTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
        // Before its script runs, tsk_t.xsl holds templates and no value: StrictTskTTest has the drawn page.
        return new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root)
                .pages.stream()
                        .filter(page -> !page.entry().endsWith("/tsk_t.xsl"))
                        .toList();
    }
}
