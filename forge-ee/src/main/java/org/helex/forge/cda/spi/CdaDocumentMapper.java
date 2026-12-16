package org.helex.forge.cda.spi;

import org.helex.forge.cda.CdaTemplate;
import org.helex.forge.resource.Bundle;

/**
 * Bundle → CDA: builds the national document of one template version from a FHIR document
 * {@code Bundle} (a {@code Composition} first, the resources it references after it).
 *
 * <p>Implemented per document type and template version — the epicrisis adapter implements it
 * for the three epicrisis templates; later document types (visit records, referral notes) reuse
 * the same contract. {@link TemplateDocumentMapper} is the ready composition of the parts: one
 * {@link CdaHeaderBuilder}, a {@link CdaSectionBuilder} per national section code and a {@link
 * CdaEntryBuilder} per FHIR resource type and section.
 */
public interface CdaDocumentMapper {

    /** The one template version this mapper builds; the document is stamped with exactly it. */
    CdaTemplate template();

    /**
     * Maps the document Bundle.
     *
     * @throws CdaMappingException when the Bundle cannot be expressed in this template — never a
     *     partial document
     */
    CdaMappingResult map(Bundle.R5 document);
}
