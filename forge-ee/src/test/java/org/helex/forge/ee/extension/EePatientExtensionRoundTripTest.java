package org.helex.forge.ee.extension;

import static org.assertj.core.api.Assertions.assertThat;

import org.helex.forge.jackson.ForgeMapper;
import org.helex.forge.registry.ForgeCoreBootstrap;
import org.helex.forge.registry.ForgeUrls;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

/**
 * Jackson round-trip + {@link ForgeUrls} registration tests for the Estonian base IG Patient
 * extensions — split out of forge-core's {@code PatientExtensionRoundTripTest}, which keeps the
 * HelexEMR ones. The registration comes from {@code EeBootstrap} through the bootstrap's
 * contribution service.
 */
@DisplayName("EE Patient extensions — round-trip + registration")
class EePatientExtensionRoundTripTest {

    @BeforeAll
    static void bootstrap() {
        ForgeCoreBootstrap.init();
    }

    @Test
    @DisplayName("EE Patient extensions are registered in ForgeUrls")
    void registration() {
        assertThat(ForgeUrls.getUrl(EeDateAccuracyIndicatorExtension.class))
                .contains("https://fhir.ee/base/StructureDefinition/ee-date-accuracy-indicator");
        assertThat(ForgeUrls.getUrl(EeAdsAdrIdExtension.class))
                .contains("https://fhir.ee/base/StructureDefinition/ee-ads-adr-id");
        assertThat(ForgeUrls.getUrl(EeEhakExtension.class))
                .contains("https://fhir.ee/base/StructureDefinition/ee-ehak");
        assertThat(ForgeUrls.getUrl(EeAddressNoticeExtension.class))
                .contains("https://fhir.ee/base/StructureDefinition/ee-address-notice");
        // EE Base + MPI profile URLs resolve to the base Forge resource class.
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-patient"))
                .contains(org.helex.forge.resource.Patient.class);
        assertThat(ForgeUrls.getClass("https://fhir.ee/mpi/StructureDefinition/ee-mpi-patient-verified"))
                .contains(org.helex.forge.resource.Patient.class);
    }

    @Test
    @DisplayName("EeDateAccuracyIndicatorExtension — Coding (per ee-base 2.0.0 profile)")
    void dateAccuracyRoundTrip() {
        EeDateAccuracyIndicatorExtension ext = new EeDateAccuracyIndicatorExtension()
                .setValue(new org.helex.forge.datatype.Coding()
                        .setSystem("https://fhir.ee/base/CodeSystem/date-accuracy-indicator")
                        .setCode("year"));
        assertRoundTrip(ext, EeDateAccuracyIndicatorExtension.class);
    }

    @Test
    @DisplayName("EeAdsAdrIdExtension — ADS canonical address id as Coding")
    void eeAdsAdrIdRoundTrip() {
        EeAdsAdrIdExtension ext = new EeAdsAdrIdExtension()
                .setValue(new org.helex.forge.datatype.Coding()
                        .setSystem("https://fhir.ee/base/CodeSystem/ads-adr-id")
                        .setCode("EE0000001234"));
        assertRoundTrip(ext, EeAdsAdrIdExtension.class);
    }

    @Test
    @DisplayName("EeEhakExtension — administrative territory code as Coding")
    void eeEhakRoundTrip() {
        EeEhakExtension ext = new EeEhakExtension()
                .setValue(new org.helex.forge.datatype.Coding()
                        .setSystem("https://fhir.ee/base/CodeSystem/ehak")
                        .setCode("0784"));
        assertRoundTrip(ext, EeEhakExtension.class);
    }

    @Test
    @DisplayName("EeAddressNoticeExtension — Coding value (cardinality 0..*)")
    void eeAddressNoticeRoundTrip() {
        EeAddressNoticeExtension ext = new EeAddressNoticeExtension()
                .setValue(new org.helex.forge.datatype.Coding()
                        .setSystem("https://fhir.ee/CodeSystem/address-notice")
                        .setCode("warning-demolished"));
        assertRoundTrip(ext, EeAddressNoticeExtension.class);
    }

    private static <T> void assertRoundTrip(T value, Class<T> type) {
        String json = ForgeMapper.toJson(value);
        T back = ForgeMapper.fromJson(json, type);
        String json2 = ForgeMapper.toJson(back);
        assertThat(json2).isEqualTo(json);
    }
}
