package org.helex.forge.cda.spi;

import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import org.helex.forge.cda.v3.POCDMT000040ClinicalDocument;

/**
 * A built document and what is needed to explain it.
 *
 * @param document the national document
 * @param trace path of each built section → its national section code, so an error the national
 *     validation reports against a path can be shown on the section it came from
 * @param warnings what the mapping chose to leave out (a consent-suppressed entry, ...) — not
 *     failures
 */
public record CdaMappingResult(
        POCDMT000040ClinicalDocument document, Map<String, String> trace, List<String> warnings) {

    public CdaMappingResult {
        trace = Map.copyOf(trace);
        warnings = List.copyOf(warnings);
    }

    /** The section code of the deepest traced path {@code path} starts with, if any. */
    public Optional<String> sectionOf(String path) {
        return trace.entrySet().stream()
                .filter(e -> path.startsWith(e.getKey()))
                .max(Comparator.comparingInt(e -> e.getKey().length()))
                .map(Map.Entry::getValue);
    }
}
