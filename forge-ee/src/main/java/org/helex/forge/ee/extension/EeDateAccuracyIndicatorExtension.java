package org.helex.forge.ee.extension;

import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.datatype.Coding;
import org.helex.forge.extension.ExtensionModel;
import org.helex.forge.validation.TypeForged;

/**
 * This extension applies to the [date](http://hl7.org/fhir/datatypes.html#date) and [dateTime](http://hl7.org/fhir/datatypes.html#dateTime) data types and is used to represent the accuracy of the associated date.
 *
 * <p>Canonical URL: {@code https://fhir.ee/base/StructureDefinition/ee-date-accuracy-indicator}.
 */
@Getter
@Setter
@Accessors(chain = true)
@TypeForged(url = "https://fhir.ee/base/StructureDefinition/ee-date-accuracy-indicator")
public class EeDateAccuracyIndicatorExtension extends ExtensionModel {

    /** FHIR {@code valueCoding}. */
    private Coding value;
}
