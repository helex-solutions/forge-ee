package org.helex.forge.cda.xsl;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Stream;

/**
 * Writes the published page (scripts kept) of every lab-view document: forge-ee's samples whose page draws the
 * script lab table, and the synthetic cases under {@code strict-labs/cases}. {@code scripts/cda/lab-view-baseline.py}
 * opens them in headless Chrome to record what the script draws.
 *
 * <p>Arguments: the samples directory, the cases directory, the output directory.
 */
public final class LabViewPages {
    private LabViewPages() {}

    /**
     * The published page (scripts kept) of a document whose page draws the script lab table, or null: the one rule for
     * which documents need a Chrome baseline, shared by this writer and {@code LabViewEquivalenceTest}. A document the
     * legacy renderer cannot render throws: it is not a document without a lab table.
     */
    static String labPage(byte[] cda) {
        String html = CdaStylesheets.render(cda, CdaStylesheets.Scripts.KEEP).html();
        return html.contains("class=\"analyseList\"") ? html : null;
    }

    public static void main(String[] args) throws Exception {
        Path out = Path.of(args[2]);
        Files.createDirectories(out);
        try (Stream<Path> stale = Files.list(out)) {
            for (Path page : stale.filter(p -> p.toString().endsWith(".html")).toList()) Files.delete(page);
        }
        List<Path> documents = new ArrayList<>();
        for (Path root : new Path[] {Path.of(args[0]), Path.of(args[1])}) {
            try (Stream<Path> files = Files.walk(root)) {
                files.filter(p -> p.toString().endsWith(".xml")).sorted().forEach(documents::add);
            }
        }
        int written = 0;
        for (Path document : documents) {
            String html;
            try {
                html = labPage(Files.readAllBytes(document));
            } catch (RuntimeException ex) {
                // The coverage test names it; the writer still writes every page it can.
                System.err.println("not rendered: " + document + ": " + ex.getMessage());
                continue;
            }
            if (html == null) continue;
            Files.writeString(
                    out.resolve(LabView.caseName(Path.of(args[0]), Path.of(args[1]), document) + ".html"), html);
            written++;
        }
        System.out.println(written + " lab-view pages written to " + out);
    }
}
