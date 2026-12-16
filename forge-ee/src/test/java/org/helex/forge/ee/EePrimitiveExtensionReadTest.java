package org.helex.forge.ee;

import static org.assertj.core.api.Assertions.assertThat;

import org.helex.forge.datatype.Element;
import org.helex.forge.datatype.FhirDate;
import org.helex.forge.jackson.ForgeMapper;
import org.helex.forge.resource.Patient;
import org.junit.jupiter.api.Test;

/**
 * The Estonian case of forge-core's {@code PrimitiveExtensionReadTest}: the date-accuracy indicator
 * of the Estonian base IG, read from the {@code _birthDate} companion of a primitive. forge-core keeps
 * the same shape with an HL7 extension.
 */
class EePrimitiveExtensionReadTest {

    private static final String ACCURACY = "https://fhir.ee/base/StructureDefinition/ee-date-accuracy-indicator";

    @Test
    void readsTheCompanionOfAPrimitive() {
        String json = "{\"gender\":\"male\",\"birthDate\":\"1973-02-10\",\"_birthDate\":{\"extension\":[{\"url\":\""
                + ACCURACY
                + "\",\"valueCoding\":{\"system\":\"https://fhir.ee/base/CodeSystem/date-accuracy-indicator\","
                + "\"code\":\"AAA\"}}]}}";

        Patient.R5 patient = ForgeMapper.fromJson(json, Patient.R5.class);

        assertThat(patient.getBirthDate()).isEqualTo(FhirDate.parse("1973-02-10"));
        Element companion = patient.getPrimitiveElement("birthDate");
        assertThat(companion).isNotNull();
        assertThat(companion.getExtension()).singleElement().satisfies(extension -> {
            assertThat(extension.getUrl()).isEqualTo(ACCURACY);
            assertThat(extension.getValueCoding().getCode()).isEqualTo("AAA");
        });
        assertThat(patient.getPrimitiveElement("gender")).isNull();
        assertThat(EeFixtures.tree(ForgeMapper.toJson(patient))).isEqualTo(EeFixtures.tree(json));
    }
}
