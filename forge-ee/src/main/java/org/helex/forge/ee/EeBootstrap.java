package org.helex.forge.ee;

import java.util.Map;
import java.util.regex.Pattern;
import org.helex.forge.datatype.Address;
import org.helex.forge.datatype.QualitativeResultVocabulary;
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

/**
 * What {@code forge-ee} adds to {@link ForgeCoreBootstrap#init()}: the Estonian base IG
 * ({@code hl7.fhir.ee.base} 2.0.0) extensions and profile URLs, the Estonian MPI IG
 * ({@code hl7.fhir.ee.mpi} 1.5.0) profile URLs, and the qualitative-result vocabulary of the
 * Ester laboratory database for {@link ReferenceRangeParser}.
 *
 * <p>Declared in {@code META-INF/services/org.helex.forge.registry.ForgeBootstrapContribution}, so
 * a consumer that has {@code forge-ee} on its classpath and calls {@code ForgeCoreBootstrap.init()}
 * gets these without naming this class.
 *
 * <p>Profiles (constrained resource shapes in the EE IGs) map back to the base Forge class — e.g.
 * {@code ee-patient} → {@link Patient}. Callers who load a Patient with
 * {@code meta.profile = [https://fhir.ee/base/StructureDefinition/ee-patient]} still get a plain
 * {@link Patient}; runtime profile validation (required bindings, cardinality tightenings,
 * slicings) is the {@code ForgeValidator}'s job once per-IG descriptors are loaded.
 *
 * <p>Extensions live in {@link ForgeUrls} only — {@code ForgeVersionRegistry} slots are reserved
 * for resource and datatype shapes, which {@code forge-core} registers.
 */
public final class EeBootstrap implements ForgeBootstrapContribution {

    /** The Ester laboratory database's code system for a qualitative result with no SNOMED CT code. */
    public static final String ESTER_QUALITATIVE_RESULT = "https://ester.rh.ee/CodeSystem/qualitative-result";

    /**
     * The qualitative results Ester writes in its reference ranges, Estonian and abbreviated. The
     * database targets SNOMED CT, so each maps to the standard qualifier-value code.
     */
    public static final QualitativeResultVocabulary ESTER_QUALITATIVE = new QualitativeResultVocabulary(
            "ester",
            Pattern.compile("(neg|pos|norm|positiivne|negatiivne|puudub|selguseta)", Pattern.CASE_INSENSITIVE),
            Map.of(
                    "neg", "260385009",
                    "negatiivne", "260385009",
                    "norm", "17621005",
                    "normaalne", "17621005",
                    "pos", "10828004",
                    "positiivne", "10828004",
                    "puudub", "2667000",
                    "selguseta", "82334004",
                    "norgaltpositiivne", "260408008"),
            ESTER_QUALITATIVE_RESULT);

    /** For {@link java.util.ServiceLoader}; consumers do not construct it. */
    public EeBootstrap() {}

    @Override
    public void register() {
        registerBaseExtensions();
        registerBaseProfiles();
        registerMpiProfiles();
        ReferenceRangeParser.registerQualitativeVocabulary(ESTER_QUALITATIVE);
    }

    private static void registerBaseExtensions() {
        // ---- Estonian base IG extensions (hl7.fhir.ee.base 2.0.0) ----------
        ForgeUrls.register(
                "https://fhir.ee/base/StructureDefinition/ee-address-notice", EeAddressNoticeExtension.class);
        ForgeUrls.register("https://fhir.ee/base/StructureDefinition/ee-ads-adr-id", EeAdsAdrIdExtension.class);
        ForgeUrls.register("https://fhir.ee/base/StructureDefinition/ee-ads-oid", EeAdsOidExtension.class);
        ForgeUrls.register(
                "https://fhir.ee/base/StructureDefinition/ee-date-accuracy-indicator",
                EeDateAccuracyIndicatorExtension.class);
        ForgeUrls.register("https://fhir.ee/base/StructureDefinition/ee-ehak", EeEhakExtension.class);
        ForgeUrls.register("https://fhir.ee/base/StructureDefinition/ee-patient-age", EePatientAgeExtension.class);
    }

    private static void registerBaseProfiles() {
        // ---- Estonian base IG profiles — map to the base Forge resource class ----
        ForgeUrls.register("https://fhir.ee/base/StructureDefinition/ee-address", Address.class);
        ForgeUrls.register("https://fhir.ee/base/StructureDefinition/ee-patient", Patient.class);
        ForgeUrls.register("https://fhir.ee/base/StructureDefinition/ee-practitioner", Practitioner.class);
        ForgeUrls.register("https://fhir.ee/base/StructureDefinition/ee-practitioner-role", PractitionerRole.class);
        ForgeUrls.register("https://fhir.ee/base/StructureDefinition/ee-organization", Organization.class);
        ForgeUrls.register("https://fhir.ee/base/StructureDefinition/ee-location", Location.class);
        ForgeUrls.register("https://fhir.ee/base/StructureDefinition/ee-encounter", Encounter.class);
        ForgeUrls.register("https://fhir.ee/base/StructureDefinition/ee-episode-of-care", EpisodeOfCare.class);
        ForgeUrls.register("https://fhir.ee/base/StructureDefinition/ee-healthcare-service", HealthcareService.class);
        ForgeUrls.register("https://fhir.ee/base/StructureDefinition/ee-observation", Observation.class);
        ForgeUrls.register("https://fhir.ee/base/StructureDefinition/ee-related-person", RelatedPerson.class);
    }

    private static void registerMpiProfiles() {
        // ---- Estonian MPI IG profiles (hl7.fhir.ee.mpi 1.5.0) --------------
        ForgeUrls.register("https://fhir.ee/mpi/StructureDefinition/ee-mpi-patient", Patient.class);
        ForgeUrls.register("https://fhir.ee/mpi/StructureDefinition/ee-mpi-patient-newborn", Patient.class);
        ForgeUrls.register("https://fhir.ee/mpi/StructureDefinition/ee-mpi-patient-stillborn", Patient.class);
        ForgeUrls.register("https://fhir.ee/mpi/StructureDefinition/ee-mpi-patient-unknown", Patient.class);
        ForgeUrls.register("https://fhir.ee/mpi/StructureDefinition/ee-mpi-patient-verified", Patient.class);
        ForgeUrls.register("https://fhir.ee/mpi/StructureDefinition/ee-mpi-related-person", RelatedPerson.class);
        // Additional ee-mpi social-history Observation profiles land here once the IG package is
        // re-imported through forge-gen's extension / profile pipeline — their canonical URLs
        // must come from the .tgz rather than be transcribed by hand.
    }
}
