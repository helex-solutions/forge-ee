package org.helex.forge.ee.extension;

import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.datatype.Coding;
import org.helex.forge.extension.ExtensionModel;
import org.helex.forge.validation.TypeForged;

/**
 * EEBase ADS Oid extension
 *
 * <p>Canonical URL: {@code https://fhir.ee/base/StructureDefinition/ee-ads-oid}.
 */
@Getter
@Setter
@Accessors(chain = true)
@TypeForged(url = "https://fhir.ee/base/StructureDefinition/ee-ads-oid")
public class EeAdsOidExtension extends ExtensionModel {

    /** FHIR {@code valueCoding}. */
    private Coding value;
}
