package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.TreeSet;
import org.helex.forge.cda.CdaXmlException;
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
     * The pages of these entries give the cells of a pathology examination with neither an alternative code nor a coded
     * result a rowspan of 0, which HTML policy rule 2 refuses. Their catalogue notes say so.
     */
    @Test
    void aPathologyExaminationWithoutCodeAndResultIsRefusedWhereTheNoteSaysSo() throws Exception {
        var refused = new TreeSet<String>();
        var seen = new TreeSet<String>();
        for (StrictPages.Page page : pages()) {
            String cda = new String(page.cda(), StandardCharsets.UTF_8);
            int start = cda.indexOf("<entry", Math.max(cda.indexOf("\"PAT_PROC\""), 0));
            if (!cda.contains("\"PAT_PROC\"")) continue;
            int end = cda.indexOf("</section>", start);
            String bare = cda.substring(0, start)
                    + cda.substring(start, end)
                            .replaceAll(TRANSLATION, "")
                            .replaceAll("<value xsi:type=\"CD\"[^>]*/>", "")
                    + cda.substring(end);
            seen.add(page.entry());
            try {
                CdaStylesheets.renderStrict(bare.getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS);
            } catch (CdaXmlException e) {
                assertEquals("UNSAFE_FIDELITY", e.getMessage(), page.name());
                refused.add(page.entry());
            }
        }
        var noted = new TreeSet<String>();
        Path sources = Path.of(System.getProperty("forge.cda.reference")).resolveSibling("catalogue");
        try (var files = Files.list(sources)) {
            for (Path file : files.toList())
                for (String line : Files.readAllLines(file))
                    if (line.startsWith("entry\t") && line.contains("rowspan 0")) noted.add(line.split("\t")[1]);
        }
        assertEquals(noted, refused);
        assertTrue(seen.size() > refused.size(), "a version that renders it");
    }

    private static List<StrictPages.Page> pages() throws Exception {
        Path root = Path.of(StrictColumnsTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
        return new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root).pages;
    }
}
