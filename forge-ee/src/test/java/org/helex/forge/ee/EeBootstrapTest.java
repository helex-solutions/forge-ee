package org.helex.forge.ee;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.ServiceLoader;
import org.helex.forge.datatype.Address;
import org.helex.forge.datatype.ReferenceRangeParser;
import org.helex.forge.ee.extension.EeAddressNoticeExtension;
import org.helex.forge.ee.extension.EeAdsAdrIdExtension;
import org.helex.forge.ee.extension.EeAdsOidExtension;
import org.helex.forge.ee.extension.EeDateAccuracyIndicatorExtension;
import org.helex.forge.ee.extension.EeEhakExtension;
import org.helex.forge.ee.extension.EePatientAgeExtension;
import org.helex.forge.registry.ForgeBootstrapContribution;
import org.helex.forge.registry.ForgeCoreBootstrap;
import org.helex.forge.registry.ForgeUrls;
import org.helex.forge.resource.Encounter;
import org.helex.forge.resource.EpisodeOfCare;
import org.helex.forge.resource.HealthcareService;
import org.helex.forge.resource.Location;
import org.helex.forge.resource.Observation;
import org.helex.forge.resource.Organization;
import org.helex.forge.resource.Patient;
import org.helex.forge.resource.Practitioner;
import org.helex.forge.resource.PractitionerRole;
import org.helex.forge.resource.RelatedPerson;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

/**
 * {@link EeBootstrap} reaches {@link ForgeCoreBootstrap#init()} through the {@link
 * ForgeBootstrapContribution} service alone: nothing here registers it by hand, so every URL this
 * test finds was registered because forge-ee is on the classpath.
 */
class EeBootstrapTest {

    @BeforeEach
    void resetAndInit() {
        ForgeCoreBootstrap.reset();
        ForgeCoreBootstrap.init();
    }

    @Test
    void theServiceDeclarationNamesEeBootstrap() {
        assertThat(ServiceLoader.load(ForgeBootstrapContribution.class)).hasExactlyElementsOfTypes(EeBootstrap.class);
    }

    @Test
    void initRegistersTheEeBaseExtensions() {
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-address-notice"))
                .contains(EeAddressNoticeExtension.class);
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-ads-adr-id"))
                .contains(EeAdsAdrIdExtension.class);
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-ads-oid"))
                .contains(EeAdsOidExtension.class);
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-date-accuracy-indicator"))
                .contains(EeDateAccuracyIndicatorExtension.class);
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-ehak"))
                .contains(EeEhakExtension.class);
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-patient-age"))
                .contains(EePatientAgeExtension.class);
        assertThat(new EeEhakExtension().getUrl()).isEqualTo("https://fhir.ee/base/StructureDefinition/ee-ehak");
    }

    @Test
    void initMapsEveryEeProfileOntoItsCoreClass() {
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-address"))
                .contains(Address.class);
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-patient"))
                .contains(Patient.class);
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-practitioner"))
                .contains(Practitioner.class);
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-practitioner-role"))
                .contains(PractitionerRole.class);
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-organization"))
                .contains(Organization.class);
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-location"))
                .contains(Location.class);
        for (String mpi : new String[] {
            "ee-mpi-patient",
            "ee-mpi-patient-newborn",
            "ee-mpi-patient-stillborn",
            "ee-mpi-patient-unknown",
            "ee-mpi-patient-verified"
        }) {
            assertThat(ForgeUrls.getClass("https://fhir.ee/mpi/StructureDefinition/" + mpi))
                    .as(mpi)
                    .contains(Patient.class);
        }
    }

    @Test
    void eeProfileUrlsResolveToBaseResource() {
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-encounter"))
                .contains(Encounter.class);
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-episode-of-care"))
                .contains(EpisodeOfCare.class);
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-healthcare-service"))
                .contains(HealthcareService.class);
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-observation"))
                .contains(Observation.class);
        assertThat(ForgeUrls.getClass("https://fhir.ee/base/StructureDefinition/ee-related-person"))
                .contains(RelatedPerson.class);
        assertThat(ForgeUrls.getClass("https://fhir.ee/mpi/StructureDefinition/ee-mpi-related-person"))
                .contains(RelatedPerson.class);
    }

    @Test
    void initRegistersTheEsterQualitativeVocabulary() {
        assertThat(ReferenceRangeParser.qualitativeVocabularies()).contains(EeBootstrap.ESTER_QUALITATIVE);
    }

    @Test
    void theContributionRunsOncePerInit() {
        int before = ForgeUrls.all().size();
        ForgeCoreBootstrap.init();
        ForgeCoreBootstrap.init();
        assertThat(ForgeUrls.all()).hasSize(before);
        assertThat(ReferenceRangeParser.qualitativeVocabularies())
                .filteredOn(v -> v.name().equals("ester"))
                .hasSize(1);
    }
}
