package org.helex.forge.cda.spi;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import org.helex.forge.cda.CdaTemplate;
import org.helex.forge.cda.v3.POCDMT000040ClinicalDocument;
import org.helex.forge.datatype.Reference;
import org.helex.forge.jackson.ForgeMapper;
import org.helex.forge.resource.Bundle;
import org.helex.forge.resource.Composition;
import org.helex.forge.resource.Resource;

/**
 * What a builder needs while one document is mapped: the source Bundle, its Composition, the
 * target template, reference resolution inside the Bundle, and the trace / warnings that go out
 * with the result. One context per {@link CdaDocumentMapper#map} call; not thread-safe.
 */
public final class CdaMappingContext {

    private final Bundle.R5 bundle;
    private final CdaTemplate template;
    private final Composition.R5 composition;
    private final Map<String, String> trace = new LinkedHashMap<>();
    private final List<String> warnings = new ArrayList<>();

    private CdaMappingContext(Bundle.R5 bundle, CdaTemplate template, Composition.R5 composition) {
        this.bundle = bundle;
        this.template = template;
        this.composition = composition;
    }

    /**
     * A context for one mapping run.
     *
     * @throws CdaMappingException when the Bundle's first entry is not a {@code Composition}
     */
    public static CdaMappingContext of(Bundle.R5 bundle, CdaTemplate template) {
        Objects.requireNonNull(bundle, "bundle");
        Objects.requireNonNull(template, "template");
        List<Bundle.Entry> entries = bundle.getEntry() == null ? List.of() : bundle.getEntry();
        if (entries.isEmpty() || !(entries.getFirst().getResource() instanceof Composition.R5 composition)) {
            throw new CdaMappingException("a document Bundle starts with its Composition");
        }
        return new CdaMappingContext(bundle, template, composition);
    }

    public Bundle.R5 bundle() {
        return bundle;
    }

    public CdaTemplate template() {
        return template;
    }

    public Composition.R5 composition() {
        return composition;
    }

    /**
     * The Bundle entry a reference points at: by {@code fullUrl}, or by {@code Type/id} against
     * the resource's type and id.
     */
    public Optional<Resource> resolve(Reference reference) {
        if (reference == null || reference.getReference() == null || bundle.getEntry() == null) {
            return Optional.empty();
        }
        String ref = reference.getReference();
        for (Bundle.Entry entry : bundle.getEntry()) {
            Resource r = entry.getResource();
            if (r == null) {
                continue;
            }
            String typeAndId = ForgeMapper.resourceTypeOf(r) + "/" + r.getId();
            if (ref.equals(entry.getFullUrl()) || ref.equals(typeAndId) || ref.endsWith("/" + typeAndId)) {
                return Optional.of(r);
            }
        }
        return Optional.empty();
    }

    /** {@link #resolve(Reference)}, kept only when it is a {@code type}. */
    public <R extends Resource> Optional<R> resolve(Reference reference, Class<R> type) {
        return resolve(reference).filter(type::isInstance).map(type::cast);
    }

    /**
     * {@link #resolve(Reference, Class)} for a reference the document cannot do without.
     *
     * @param sectionCode where the failure belongs, or {@code null} for the header
     */
    public <R extends Resource> R require(Reference reference, Class<R> type, String sectionCode) {
        return resolve(reference, type)
                .orElseThrow(() -> new CdaMappingException(
                        sectionCode,
                        "no " + type.getSimpleName() + " for reference "
                                + (reference == null ? "(none)" : reference.getReference())));
    }

    /** Records that the element at {@code path} was built from the national section {@code sectionCode}. */
    public void trace(String path, String sectionCode) {
        trace.put(path, sectionCode);
    }

    /** Records something the mapping deliberately left out. */
    public void warn(String warning) {
        warnings.add(warning);
    }

    public CdaMappingResult result(POCDMT000040ClinicalDocument document) {
        return new CdaMappingResult(document, trace, warnings);
    }
}
