package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.jsoup.Jsoup;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import tools.jackson.databind.ObjectMapper;

/**
 * Every kind of reference of a result one level deeper against every kind of its analysis: none, empty, null, a text
 * beside it, a text or a code as its value, one bound and two. {@code make-lab-view-cases.py} writes them into one
 * document for each level, whose published page has a baseline; here each is read alone, since one that is refused
 * would take the others with it. Three rounds of corrections to these rules each lost a mark in a corner of this
 * table, so it is checked whole.
 */
class LabViewMatrixTest {
    @BeforeAll
    static void load() throws Exception {
        LabViewEquivalenceTest.load();
    }

    private static final Set<String> BOUNDS = Set.of("one", "two");
    private static final Set<String> SAY = Set.of("ed", "coded", "one", "two");
    private static final Set<String> NUMBERS = Set.of("147", "140", "interval");

    /**
     * Each result beside each reference that nothing can compare it with (product owner, 2026-12-24): a number or bounds
     * beside words, and a word or a code beside bounds. The page marks them, strict writes these words instead. The
     * code is {@code positiivne}.
     */
    private static final Set<String> UNCOMPARED = Set.of(
            "147 beside ed",
            "147 beside coded",
            "140 beside ed",
            "140 beside coded",
            "interval beside ed",
            "interval beside coded",
            "text beside one",
            "text beside two",
            "code beside one",
            "code beside two");

    private static final String NOT_COMPARED = " [võrdlemata]";

    @ParameterizedTest
    @ValueSource(ints = {1, 2, 3})
    void noMarkOrReferenceIsLostUnlessTheResultHasItsOwn(int level) throws Exception {
        String root = "/org/helex/forge/cda/xsl/strict-labs/";
        String document = Files.readString(Path.of(LabViewMatrixTest.class
                .getResource(root + "cases/matrix-" + level + ".xml")
                .toURI()));
        Map<String, LabTable.Row> page = rows(LabTable.fromBaseline(new ObjectMapper()
                .readTree(LabViewMatrixTest.class.getResourceAsStream(
                        root + "baseline/case__matrix-" + level + ".json"))));
        int start = document.indexOf("<entry "), end = document.lastIndexOf("</entry>") + "</entry>".length();
        Map<String, String> entries = new HashMap<>();
        for (String entry : document.substring(start, end).split("(?<=</entry>)\\s*(?=<entry )")) {
            var name = java.util.regex.Pattern.compile("displayName=\"([a-z]+/[a-z]+/[a-z0-9]+)\"")
                    .matcher(entry);
            assertTrue(name.find(), entry);
            entries.put(name.group(1), entry);
        }
        assertEquals(8 * 8 * 5, entries.size());
        List<String> failures = new ArrayList<>();
        Map<String, Integer> seen = new java.util.TreeMap<>();
        for (var one : entries.entrySet()) {
            String[] id = one.getKey().split("/");
            boolean number = NUMBERS.contains(id[2]);
            // The reference that decides: the first with something for this result, that of the result before that of
            // the analysis; for a number, one with a bound before any other.
            String decides = number && BOUNDS.contains(id[0])
                    ? id[0]
                    : number && BOUNDS.contains(id[1])
                            ? id[1]
                            : SAY.contains(id[0])
                                    ? id[0]
                                    : SAY.contains(id[1])
                                            ? id[1]
                                            : id[0].equals("null") || id[1].equals("null") ? "null" : "none";
            var strict = read(document.substring(0, start) + one.getValue() + document.substring(end), one.getKey());
            // The same result with that reference alone, in the analysis itself: a document as the page reads it.
            String plain = "none/" + decides + "/" + id[2];
            var flat = read(document.substring(0, start) + entries.get(plain) + document.substring(end), plain);
            assertNotNull(page.get(one.getKey()), one.getKey());
            boolean marked = page.get(one.getKey()).results().get(0).abnormal();
            if (strict == null || flat == null) {
                if (strict != flat) failures.add(one.getKey() + ": only one of the two is refused, with " + decides);
                seen.merge("refused", 1, Integer::sum);
                continue;
            }
            boolean abnormal = strict.results().get(0).abnormal();
            if (abnormal != flat.results().get(0).abnormal()
                    || !strict.results()
                            .get(0)
                            .value()
                            .equals(flat.results().get(0).value()))
                failures.add(one.getKey() + ": reads " + strict + ", with " + decides + " alone " + flat);
            if (!text(strict).startsWith(text(flat))
                    || SAY.contains(decides) && text(strict).isEmpty())
                failures.add(one.getKey() + ": shows the reference '" + text(strict) + "', not '" + text(flat) + "'");
            boolean uncompared = UNCOMPARED.contains(id[2] + " beside " + decides);
            String said = strict.results().get(0).value();
            if (uncompared && (abnormal || !said.endsWith(NOT_COMPARED)))
                failures.add(one.getKey() + ": does not say that it was not compared: " + strict);
            if (!uncompared && said.contains("["))
                failures.add(one.getKey() + ": says that it was not compared: " + strict);
            if (marked && !abnormal) {
                // Declared, row 14: the page marks by another reference than the one that decides, or 140, which is
                // inside the bounds, by a text. A reference that says nothing is none (decided 2026-12-23, HTML policy
                // rule 28). And the pairs above, whose cell must have the words.
                boolean declared = SAY.contains(id[0]) && decides.equals(id[0])
                        || id[2].equals("140") && BOUNDS.contains(decides)
                        || decides.equals("null")
                        || uncompared;
                if (!declared) failures.add(one.getKey() + ": lost the mark of the page");
                seen.merge("mark of the page gone, " + id[2] + " by " + decides, 1, Integer::sum);
            } else seen.merge(abnormal == marked ? "marked as the page" : "marked, the page does not", 1, Integer::sum);
        }
        System.out.println("lab matrix, level " + level + ": " + seen);
        assertTrue(failures.isEmpty(), failures.size() + " differ:\n" + String.join("\n", failures));
    }

    private static String text(LabTable.Row row) {
        return row.reference() == null ? "" : row.reference();
    }

    private static LabTable.Row read(String cda, String name) throws Exception {
        var outcome = LabViewEquivalenceTest.run(cda.getBytes(StandardCharsets.UTF_8));
        if (outcome.refusal() != null) return null;
        var row = rows(LabTable.fromStrict(Jsoup.parse(outcome.html()).body(), List.of()))
                .get(name);
        assertNotNull(row, name);
        return row;
    }

    private static Map<String, LabTable.Row> rows(List<LabTable.Block> blocks) {
        Map<String, LabTable.Row> out = new HashMap<>();
        for (var block : blocks)
            for (var group : block.groups())
                for (var row : group.rows()) if (row.shape() != 0) out.putIfAbsent(row.name(), row);
        return out;
    }
}
