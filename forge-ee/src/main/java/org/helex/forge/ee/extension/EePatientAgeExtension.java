package org.helex.forge.ee.extension;

import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.datatype.Age;
import org.helex.forge.extension.ExtensionModel;
import org.helex.forge.validation.TypeForged;

/**
 * Patient age measure and unit
 *
 * <p>Canonical URL: {@code https://fhir.ee/base/StructureDefinition/ee-patient-age}.
 */
@Getter
@Setter
@Accessors(chain = true)
@TypeForged(url = "https://fhir.ee/base/StructureDefinition/ee-patient-age")
public class EePatientAgeExtension extends ExtensionModel {

    /** FHIR {@code valueAge}. */
    private Age value;
}
