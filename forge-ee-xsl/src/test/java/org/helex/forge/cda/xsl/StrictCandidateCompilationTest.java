package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertNotNull;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.stream.Stream;
import org.junit.jupiter.api.DynamicTest;
import org.junit.jupiter.api.TestFactory;

/** Compile-time research evidence, not an approved runtime or clinical catalogue. */
class StrictCandidateCompilationTest {
    @TestFactory
    Stream<DynamicTest> compileVendoredCandidatesFromPinnedLocalInputs() throws Exception {
        Map<String, Map<String, String>> candidates = new LinkedHashMap<>();
        try (var input = getClass().getResourceAsStream("strict-candidate-closure.tsv")) {
            assertNotNull(input);
            try (var reader = new BufferedReader(new InputStreamReader(input, StandardCharsets.UTF_8))) {
                for (String line; (line = reader.readLine()) != null; ) {
                    if (line.startsWith("#")) continue;
                    String[] fields = line.split("\\t", -1);
                    if (fields.length != 3
                            || candidates
                                            .computeIfAbsent(fields[0], k -> new LinkedHashMap<>())
                                            .putIfAbsent(fields[1], fields[2])
                                    != null) {
                        throw new IllegalStateException("malformed candidate inventory");
                    }
                }
            }
        }
        if (candidates.size() != 97) throw new IllegalStateException("unexpected candidate count");
        return candidates.entrySet().stream()
                .map(entry -> DynamicTest.dynamicTest(entry.getKey(), () -> {
                    var resolver = new StrictResourceResolver(
                            entry.getValue(),
                            path -> CdaStylesheets.class.getResourceAsStream(CdaStylesheets.XSL_ROOT + path));
                    var factory = StrictSaxonFactory.create(resolver);
                    int slash = entry.getKey().lastIndexOf('/');
                    String base = "forge-strict:/" + entry.getKey().substring(0, slash + 1) + "__entry__.xsl";
                    assertNotNull(
                            factory.newTemplates(resolver.resolve(entry.getKey().substring(slash + 1), base)));
                }));
    }
}
