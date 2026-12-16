package org.helex.forge.cda.spi;

import java.util.List;
import java.util.Set;
import org.helex.forge.cda.v3.POCDMT000040Entry;
import org.helex.forge.resource.Resource;

/**
 * FHIR resource → CDA entry: builds the {@code entry} elements (observation, encounter, procedure,
 * substance administration, act, ...) for one resource a section references.
 *
 * <p>Chosen by the section the reference sits in and the resource's type, so the same {@code
 * Condition} can become a diagnosis observation in {@code DGN} and something else elsewhere.
 * Returning an empty list leaves the resource out of the structured entries (the section text
 * still carries it).
 *
 * @param <R> the resource type handled
 */
public interface CdaEntryBuilder<R extends Resource> {

    Class<R> resourceType();

    /** The national section codes whose references this builder maps. */
    Set<String> sectionCodes();

    List<POCDMT000040Entry> build(R resource, String sectionCode, CdaMappingContext context);
}
