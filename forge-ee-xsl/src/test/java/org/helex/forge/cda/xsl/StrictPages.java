package org.helex.forge.cda.xsl;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Stream;
import org.jsoup.Jsoup;

/**
 * The documents whose published page is compared, as a browser draws it, with the strict page. Each family of entries
 * lists its own in a {@code strict-pages/*.tsv}:
 *
 * <pre>
 * page      ENTRY  DOCUMENT          samples/... (forge-ee's samples) or cases/... (strict-pages/cases); the document
 *                                    is made to name ENTRY
 * missing   ENTRY  TEXT    REASON    a piece of the page's text the strict page leaves out; one ending in * is every
 *                                    piece that starts so
 * spaced    ENTRY  TEXT    WITH      a piece where the strict page puts a space between a number and its unit or
 *                                    before a footnote, or a semicolon between two values the page writes together, and
 *                                    the same with these (HTML policy rules 25, 30 and 33)
 * unreached ENTRY  RECORD  REASON    a KEEP or CONTROL site no document of the entry reaches, by its catalogue id and
 *                                    reason
 * </pre>
 *
 * Run as a program it writes every published page, scripts kept, for {@code scripts/cda/page-text-baseline.py}.
 * Arguments: the samples directory, the strict-pages directory, the output directory.
 */
public final class StrictPages {
    /** A document to compare; {@code name} is that of its baseline. */
    record Page(String name, String entry, Path document) {
        byte[] cda() throws Exception {
            return StrictEvidence.naming(Files.readAllBytes(document), entry);
        }
    }

    final List<Page> pages = new ArrayList<>();
    /** Per entry, the text its strict page leaves out, with the reason. */
    final Map<String, Map<String, String>> missing = new LinkedHashMap<>();

    /** Per entry, the text with a unit directly after its number, and the same with the space strict puts there. */
    final Map<String, Map<String, String>> spaced = new LinkedHashMap<>();

    /** Per entry, the {@code RECORD  REASON} of each site its documents do not reach. */
    final Map<String, java.util.TreeSet<String>> unreached = new java.util.TreeMap<>();

    StrictPages(Path samples, Path root) throws Exception {
        List<Path> files;
        try (Stream<Path> listed = Files.list(root)) {
            files = listed.filter(p -> p.toString().endsWith(".tsv")).sorted().toList();
        }
        for (Path file : files) {
            int number = 0;
            for (String line : Files.readAllLines(file)) {
                number++;
                if (line.isEmpty() || line.startsWith("#")) continue;
                String[] f = line.split("\t", -1);
                if (f[0].equals("page") && f.length == 3 && f[2].matches("(samples|cases)/.+\\.xml")) {
                    String relative = f[2].substring(f[2].indexOf('/') + 1);
                    Path document = f[2].startsWith("samples/") ? samples.resolve(relative) : root.resolve(f[2]);
                    String name = f[1].replace('/', '-').replace(".xsl", "") + "__"
                            + relative.replace('/', '_').replace(".xml", "");
                    pages.add(new Page(name, f[1], document));
                } else if (f[0].equals("missing") && f.length == 4 && !f[3].isBlank()) {
                    if (missing.computeIfAbsent(f[1], k -> new LinkedHashMap<>())
                                    .put(f[2], f[3])
                            != null)
                        throw new IllegalStateException(file.getFileName() + ":" + number + ": declared twice");
                } else if (f[0].equals("spaced")
                        && f.length == 4
                        && !f[2].equals(f[3])
                        && f[2].replaceAll("[ ;]", "").equals(f[3].replaceAll("[ ;]", ""))) {
                    if (spaced.computeIfAbsent(f[1], k -> new LinkedHashMap<>()).put(f[2], f[3]) != null)
                        throw new IllegalStateException(file.getFileName() + ":" + number + ": declared twice");
                } else if (f[0].equals("unreached") && f.length == 4) {
                    if (!unreached
                            .computeIfAbsent(f[1], k -> new java.util.TreeSet<>())
                            .add(f[2] + "\t" + f[3]))
                        throw new IllegalStateException(file.getFileName() + ":" + number + ": declared twice");
                } else {
                    throw new IllegalStateException(file.getFileName() + ":" + number + ": malformed line");
                }
            }
        }
    }

    static String published(byte[] cda) {
        // The renderer of the published pages does not select 1.0; the comparison needs that page all the same.
        String declared = CdaStylesheets.declaredStylesheet(cda).orElse("");
        int old = declared.indexOf(FIRST_VERSION);
        if (old >= 0)
            return CdaStylesheets.render(
                            cda,
                            CdaStylesheets.Scripts.KEEP,
                            "1.0",
                            declared.substring(old + FIRST_VERSION.length()),
                            declared)
                    .html();
        return CdaStylesheets.render(cda, CdaStylesheets.Scripts.KEEP).html();
    }

    private static final String FIRST_VERSION = "/standards2/Standards/1.0/XSL/";

    /** Identifies the page a baseline was captured from, by its text and not by how a serializer writes it. */
    static String digest(String page) {
        return StrictCatalogue.sha256(Jsoup.parse(page).text().getBytes(StandardCharsets.UTF_8));
    }

    public static void main(String[] args) throws Exception {
        Path out = Path.of(args[2]);
        Files.createDirectories(out);
        try (Stream<Path> stale = Files.list(out)) {
            for (Path file : stale.toList()) Files.delete(file);
        }
        List<Page> pages = new StrictPages(Path.of(args[0]), Path.of(args[1])).pages;
        for (Page page : pages) {
            String html = published(page.cda());
            Files.writeString(out.resolve(page.name() + ".html"), html);
            Files.writeString(out.resolve(page.name() + ".sha256"), digest(html));
        }
        System.out.println(pages.size() + " published pages written to " + out);
    }
}
