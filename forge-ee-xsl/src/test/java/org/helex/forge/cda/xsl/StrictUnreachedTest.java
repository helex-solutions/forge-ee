package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.file.Path;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeSet;
import org.junit.jupiter.api.Test;

/**
 * The sites no document of an entry reaches are exactly the {@code unreached} lines of its {@code strict-pages/*.tsv}.
 * No other test sees such a site: without this one, changing its record from KEEP to DROP would lose a pathology code
 * or a vaccine's age group and pass. A line that changes here is a record to read against the stylesheet.
 */
class StrictUnreachedTest {
    @Test
    void everySiteNoDocumentReachesIsListed() throws Exception {
        Path root = Path.of(StrictUnreachedTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
        StrictPages pages = new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root);
        Map<String, List<byte[]>> documents = new LinkedHashMap<>();
        for (StrictPages.Page page : pages.pages)
            documents.computeIfAbsent(page.entry(), k -> new ArrayList<>()).add(page.cda());
        List<String> failures = new ArrayList<>();
        for (String entry : pages.unreached.keySet())
            if (!documents.containsKey(entry)) failures.add(entry + " has no page");
        for (var entry : documents.entrySet()) {
            var found = StrictEvidence.unreached(entry.getKey(), entry.getValue());
            var listed = pages.unreached.getOrDefault(entry.getKey(), new TreeSet<>());
            for (String site : found)
                if (!listed.contains(site))
                    failures.add("reached by no document and not listed:\nunreached\t" + entry.getKey() + "\t" + site);
            for (String site : listed)
                if (!found.contains(site))
                    failures.add("listed, but reached, or no KEEP or CONTROL site with this reason:\nunreached\t"
                            + entry.getKey() + "\t" + site);
        }
        assertTrue(failures.isEmpty(), () -> "\n" + String.join("\n", failures));
    }
}
