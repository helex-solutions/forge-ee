package org.helex.forge.ee;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import org.helex.forge.datatype.Age;
import org.helex.forge.datatype.Coding;
import org.helex.forge.datatype.Extension;
import org.helex.forge.jackson.ForgeMapper;
import org.junit.jupiter.api.Test;

/**
 * The Estonian cases of forge-core's {@code DatatypeRoundTripTest}: a generic {@link Extension}
 * carrying an Estonian base IG value round-trips through Jackson. forge-core keeps the same shapes
 * with country-neutral URLs.
 */
class EeDatatypeRoundTripTest {

    @Test
    void extensionValueCodingRoundTrip() {
        Extension ext = new Extension("https://helex.org/fhir/StructureDefinition/demo")
                .setValueCoding(new Coding()
                        .setSystem("https://fhir.ee/CodeSystem/ehak")
                        .setCode("0784")
                        .setDisplay("Tallinn"));
        assertRoundTrip(ext, Extension.class);
    }

    @Test
    void extensionValueAgeRoundTrip() {
        Age age = new Age(new BigDecimal("42"), "a");
        age.setSystem("http://unitsofmeasure.org").setCode("a");
        Extension ext = new Extension("https://fhir.ee/base/StructureDefinition/ee-patient-age").setValueAge(age);
        assertRoundTrip(ext, Extension.class);
    }

    private static <T> void assertRoundTrip(T value, Class<T> type) {
        String json = ForgeMapper.toJson(value);
        T back = ForgeMapper.fromJson(json, type);
        assertThat(ForgeMapper.toJson(back)).isEqualTo(json);
    }
}
