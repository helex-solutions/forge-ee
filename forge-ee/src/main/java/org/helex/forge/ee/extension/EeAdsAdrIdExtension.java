package org.helex.forge.ee.extension;

import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.datatype.Coding;
import org.helex.forge.extension.ExtensionModel;
import org.helex.forge.validation.TypeForged;

/**
 * EEBase ADS AdrId extension
 *
 * <p>Canonical URL: {@code https://fhir.ee/base/StructureDefinition/ee-ads-adr-id}.
 */
@Getter
@Setter
@Accessors(chain = true)
@TypeForged(url = "https://fhir.ee/base/StructureDefinition/ee-ads-adr-id")
public class EeAdsAdrIdExtension extends ExtensionModel {

    /** FHIR {@code valueCoding}. */
    private Coding value;
}
