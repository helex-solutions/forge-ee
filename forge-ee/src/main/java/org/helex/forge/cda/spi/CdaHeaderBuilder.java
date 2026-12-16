package org.helex.forge.cda.spi;

import org.helex.forge.cda.v3.POCDMT000040ClinicalDocument;
import org.helex.forge.resource.Composition;

/**
 * Fills the document header from the {@code Composition}: {@code id}, {@code effectiveTime},
 * {@code confidentialityCode}, {@code setId} / {@code versionNumber}, {@code recordTarget},
 * {@code author}, {@code custodian}, {@code participant}s and {@code componentOf /
 * encompassingEncounter} with the national {@code ext:encounter}.
 *
 * <p>The mapper has already set {@code typeId}, {@code templateId}, {@code code} and {@code
 * title} from the {@link org.helex.forge.cda.CdaTemplate} before this runs; the body is built
 * after it.
 */
@FunctionalInterface
public interface CdaHeaderBuilder {

    void build(Composition.R5 composition, POCDMT000040ClinicalDocument document, CdaMappingContext context);
}
