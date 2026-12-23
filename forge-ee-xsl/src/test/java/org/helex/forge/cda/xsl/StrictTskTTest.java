package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.TreeSet;
import java.util.regex.Pattern;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.ValueSource;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

/**
 * The state of health description for a health professional, 8.0 to 9.0 ({@code strict/controls-tsk-t.xsl}), line by line
 * against what the published page's script draws in Chrome ({@code strict-tsk-t/baseline} and {@code lab-baseline}, by
 * {@code scripts/cda/tsk-t-baseline.py}). Every line that differs stands in {@code strict-tsk-t/differences} under its
 * reason: {@code -} is the page's, {@code +} ours. The 9.0 cases stand for 8.1 and 8.2, whose file is the same.
 */
class StrictTskTTest {
    private static final List<String> VERSIONS = List.of("8.0", "9.0");
    private static final String SAMPLE = "CDA_TSK_Tervishoiutootajale";
    private static final String LAB = "== lab";
    /** The heading of a partial print and the link that opens every section: once on every page that is drawn. */
    private static final List<String> FURNITURE =
            List.of("(Haigusjuhtumi nr \\S+ )?Väljavõte: TSK .*", "Näita kõiki andmeid");

    private static Path path(String name) throws Exception {
        return Path.of(StrictTskTTest.class
                        .getResource("/org/helex/forge/cda/xsl/strict-tsk-t")
                        .toURI())
                .resolve(name);
    }

    private static List<String> published(String name) throws Exception {
        List<String> out = new ArrayList<>();
        for (JsonNode line : new ObjectMapper()
                .readTree(path("baseline/" + name + ".json").toFile())
                .get("lines")) out.add(line.asString());
        if (out.equals(List.of("not drawn"))) return out;
        for (String text : FURNITURE) {
            int before = out.size();
            out.removeIf(line -> line.matches(text));
            assertEquals(before - 1, out.size(), name + ": " + text);
        }
        return out;
    }

    private static List<String> publishedLabs(String name) throws Exception {
        return LabTskTable.lines(LabTskTable.published(new ObjectMapper()
                .readTree(path("lab-baseline/" + name + ".json").toFile())));
    }

    private static Document page(byte[] cda) {
        return Jsoup.parse(
                CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html());
    }

    private static byte[] document(String version, String name) throws Exception {
        return Files.readAllBytes(path("cases/" + version + "/" + name + ".xml"));
    }

    private static byte[] sample(String sample, String version) throws Exception {
        Path file =
                path("../strict-pages/cases/" + sample + "/" + SAMPLE + ".xml").normalize();
        return StrictEvidence.naming(Files.readAllBytes(file), version + "/tsk_t.xsl");
    }

    private static List<String> difference(String baseline, Document strict) throws Exception {
        List<String> out = TskTPage.difference(published(baseline), TskTPage.lines(strict));
        out.add(LAB);
        out.addAll(TskTPage.difference(publishedLabs(baseline), LabTskTable.lines(LabTskTable.strict(strict))));
        return out;
    }

    /** The recorded difference of a case: 8.0 has a file of its own where its page differs from the later one. */
    private static Path recorded(String version, String name) throws Exception {
        Path own = path("differences/" + name + "-8.0.txt");
        return version.equals("8.0") && Files.exists(own) ? own : path("differences/" + name + ".txt");
    }

    private static List<String> expected(Path file) throws Exception {
        List<String> lines = Files.readAllLines(file);
        assertTrue(lines.getFirst().startsWith("# "), file + " gives no reason");
        return lines.stream().filter(line -> !line.startsWith("# ")).toList();
    }

    private static void assertSame(List<String> expected, List<String> actual, String name) {
        assertEquals(String.join("\n", expected), String.join("\n", actual), name);
    }

    @ParameterizedTest
    @CsvSource({"8.0,8.0", "8.2,8.1", "8.2,8.2", "8.2,9.0"})
    void thePublishedSampleDiffersOnlyAsRecorded(String sample, String version) throws Exception {
        assertSame(
                expected(path("differences/sample-" + sample + ".txt")),
                difference("sample__" + sample + "_" + SAMPLE, page(sample(sample, version))),
                version);
    }

    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void everyCaseDiffersOnlyAsRecorded(String version) throws Exception {
        for (String name : cases(version)) {
            assertSame(
                    expected(recorded(version, name)),
                    difference("case__" + version + "_" + name, page(document(version, name))),
                    version + " " + name);
        }
    }

    /** No line of a baseline can change without the comparison noticing. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "8.2"})
    void aChangedLineOfTheBaselineIsNoticed(String sample) throws Exception {
        String baseline = "sample__" + sample + "_" + SAMPLE;
        Document strict = page(sample(sample, sample));
        assertNoticed(published(baseline), TskTPage.lines(strict));
        assertNoticed(publishedLabs(baseline), LabTskTable.lines(LabTskTable.strict(strict)));
    }

    private static void assertNoticed(List<String> published, List<String> strict) {
        List<String> recorded = TskTPage.difference(published, strict);
        for (int i = 0; i < published.size(); i++) {
            List<String> changed = new ArrayList<>(published);
            changed.set(i, changed.get(i) + "0");
            assertNotEquals(recorded, TskTPage.difference(changed, strict), published.get(i));
        }
    }

    /** The two pages have one laboratory table, and so have ours: what holds for tsk.xsl holds here. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void theLaboratoryTableIsThatOfTheOtherDescription(String version) throws Exception {
        int drawn = 0;
        try (var files = Files.list(path("../strict-labs-tsk/cases/" + version).normalize())) {
            for (Path file : files.sorted().toList()) {
                byte[] cda = Files.readAllBytes(file), other = StrictEvidence.naming(cda, version + "/tsk_t.xsl");
                if (file.getFileName().toString().equals("refused-two-specimens.xml")) {
                    var refusal = assertThrows(
                            CdaXmlException.class,
                            () -> CdaStylesheets.renderStrict(other, StrictEvidence.OPTIONS),
                            file.toString());
                    assertEquals("UNSAFE_FIDELITY", refusal.getMessage(), file.toString());
                    continue;
                }
                List<String> wanted = LabTskTable.lines(LabTskTable.strict(page(cda)));
                // Without a readable day the words stand for the table.
                assertEquals(
                        !file.getFileName().toString().equals("refused-short-date.xml"),
                        wanted.size() > 1,
                        file.toString());
                assertSame(wanted, LabTskTable.lines(LabTskTable.strict(page(other))), file.toString());
                drawn++;
            }
        }
        assertTrue(drawn > 10, "cases drawn: " + drawn);
    }

    /** A power stays above the line: read as plain text, 10 to the ninth is 109. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void aPowerStaysAboveTheLine(String version) throws Exception {
        assertEquals(
                List.of("9"), page(document(version, "texts")).select("sup").eachText());
        assertEquals(
                List.of("9"), page(document(version, "studies")).select("sup").eachText());
    }

    /** The words of this module and those of the lab table are counted together, under one line at the top. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void theWordsOfBothModulesAreCountedUnderOneLine(String version) throws Exception {
        for (String name : cases(version)) assertCounted(document(version, name), name);

        String sample = new String(sample("8.2", version), StandardCharsets.UTF_8);
        String given = "<ns:substanceAdministration classCode=\"SBADM\" moodCode=\"EVN\"";
        String result = "<ns:value xsi:type=\"ED\">";
        assertTrue(sample.contains(given) && sample.contains(result), "the sample has a medicine and a result");
        String denied = sample.replace(given, given + " negationInd=\"true\"");
        String broken = result + "<ns:br/>7";
        int own = assertCounted(denied.getBytes(StandardCharsets.UTF_8), "ours");
        int labs = assertCounted(sample.replace(result, broken).getBytes(StandardCharsets.UTF_8), "labs");
        assertTrue(own > 0 && labs > 0, own + " and " + labs);
        assertEquals(
                own + labs, assertCounted(denied.replace(result, broken).getBytes(StandardCharsets.UTF_8), "both"));
    }

    private static int assertCounted(byte[] cda, String name) {
        var rendered = CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS);
        String text = Jsoup.parse(rendered.html()).body().text();
        int lines = 0;
        for (var words : StrictParts.Words.values()) {
            if (!text.contains(words.topLine)) continue;
            lines++;
            assertTrue(text.startsWith(words.topLine), name);
            text = text.substring(words.topLine.length());
            assertEquals(rendered.unprocessedParts(), text.split(Pattern.quote(words.part), -1).length - 1, name);
            assertFalse(text.contains(words.topLine), name);
        }
        assertEquals(rendered.unprocessedParts() > 0 ? 1 : 0, lines, name);
        return rendered.unprocessedParts();
    }

    @Test
    void everyCaseHasItsBaselinesAndARecordedDifference() throws Exception {
        Set<String> baselines = new TreeSet<>(), differences = new TreeSet<>();
        for (String sample : List.of("8.0", "8.2")) {
            baselines.add("sample__" + sample + "_" + SAMPLE);
            differences.add("sample-" + sample);
        }
        assertEquals(cases("8.0"), cases("9.0"));
        for (String version : VERSIONS) {
            for (String name : cases(version)) {
                baselines.add("case__" + version + "_" + name);
                differences.add(recorded(version, name).getFileName().toString().replace(".txt", ""));
            }
        }
        assertEquals(baselines, names("baseline"));
        assertEquals(baselines, names("lab-baseline"));
        assertEquals(differences, names("differences"));
    }

    private static Set<String> cases(String version) throws Exception {
        return names("cases/" + version);
    }

    private static Set<String> names(String directory) throws Exception {
        Set<String> out = new TreeSet<>();
        try (var files = Files.list(path(directory))) {
            files.forEach(f -> out.add(f.getFileName().toString().replaceFirst("\\.(xml|json|txt)$", "")));
        }
        return out;
    }
}
