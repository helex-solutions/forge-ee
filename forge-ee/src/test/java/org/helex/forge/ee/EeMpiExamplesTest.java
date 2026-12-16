package org.helex.forge.ee;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.OffsetDateTime;
import org.helex.forge.datatype.DatePrecision;
import org.helex.forge.datatype.FhirDate;
import org.helex.forge.datatype.Identifier;
import org.helex.forge.jackson.ForgeMapper;
import org.helex.forge.resource.Bundle;
import org.helex.forge.resource.Observation;
import org.helex.forge.resource.OperationOutcome;
import org.helex.forge.resource.Organization;
import org.helex.forge.resource.Parameters;
import org.helex.forge.resource.Patient;
import org.helex.forge.resource.RelatedPerson;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.node.ArrayNode;
import tools.jackson.databind.node.JsonNodeFactory;
import tools.jackson.databind.node.ObjectNode;

/**
 * The Estonian MPI implementation guide's own examples (around {@code ee.fhir.mpi} 1.5.0) read
 * with {@code ForgeMapper.readResource}, written with {@code ForgeMapper.writeResource} and compared
 * with the input — what an adapter reading the national patient index does with its answers.
 *
 * <p>Between them the examples carry what Forge could not read before 0.31.0 — a day-only {@code
 * dateTime}, {@code contained} resources, a resource inside {@code Parameters.parameter}, the coded
 * {@code OperationOutcome.issue} — and what it dropped before 0.32.0: a primitive extension ({@code
 * _birthDate}), {@code Patient.communication}, and an Observation's {@code effective[x]} and {@code
 * value[x]}.
 *
 * <p>Every example now comes back whole: no test has to name an element Forge has no field for.
 * Should one be needed again, {@code EeFixtures.assertWireRoundTrip} takes it by name, and anything
 * else that went missing fails the comparison.
 */
class EeMpiExamplesTest {

    private static final String PATIENT = "ee-mpi/Patient-pat1.json";
    private static final String RELATED_PERSON = "ee-mpi/RelatedPerson-relpat11.json";
    private static final String DECEASED_WARNING = "ee-mpi/OperationOutcome-DeceasedWarning.json";
    private static final String RESOLVE_REFERENCE = "ee-mpi/Parameters-patient-resolve-reference-example.json";
    private static final String GUARDIAN_STATUS = "ee-mpi/Observation-LegalGuardianStatus.json";
    private static final String PATIENT_UNKNOWN = "ee-mpi/Patient-pat-unk.json";
    private static final String PATIENT_NEWBORN = "ee-mpi/Patient-pat-newborn.json";
    private static final String SPOUSE = "ee-mpi/RelatedPerson-relpat12.json";

    @Test
    void patientKeepsItsDayOnlyIdentifierPeriod() {
        Patient.R5 patient = (Patient.R5) EeFixtures.assertWireRoundTrip(PATIENT);

        assertThat(patient.getId()).isEqualTo("pat1");
        assertThat(patient.getMeta().getProfile())
                .containsExactly("https://fhir.ee/mpi/StructureDefinition/ee-mpi-patient-verified");
        assertThat(patient.getText().getStatus()).isEqualTo("generated");
        assertThat(patient.getIdentifier())
                .extracting(Identifier::getSystem)
                .containsExactly(
                        "https://fhir.ee/sid/pid/est/ni",
                        "https://fhir.ee/sid/pid/fin/ni",
                        "https://fhir.ee/sid/pid/est/ppn",
                        "https://fhir.ee/sid/pid/est/mr",
                        "https://fhir.ee/sid/pid/est/prn/90006399");
        // "end": "2023-12-28" — read as that day's first instant at UTC, written back as the day.
        Identifier passport = patient.getIdentifier().get(2);
        assertThat(passport.getPeriod().getEnd()).isEqualTo(OffsetDateTime.parse("2023-12-28T00:00:00Z"));
        assertThat(ForgeMapper.writeResource(patient)).contains("\"period\":{\"end\":\"2023-12-28\"}");
        assertThat(patient.getBirthDate()).isEqualTo(FhirDate.parse("1973-02-10"));
        assertThat(patient.getAddress().get(0).getExtension())
                .extracting(e -> e.getValueCoding().getCode())
                .containsExactly("2280361", "ME03379409");
        assertThat(patient.getCommunication())
                .isNotEmpty()
                .allSatisfy(communication ->
                        assertThat(communication.getLanguage().getCoding()).isNotEmpty());
    }

    @Test
    void unknownPatientKeepsTheAccuracyOfItsBirthDate() {
        // "birthDate": "1973-02-10" with "_birthDate" saying how much of it is known — the Estonian
        // date-accuracy indicator. Dropped on read before 0.32.0.
        Patient.R5 patient = (Patient.R5) EeFixtures.assertWireRoundTrip(PATIENT_UNKNOWN);

        assertThat(patient.getBirthDate()).isEqualTo(FhirDate.parse("1973-02-10"));
        assertThat(patient.getPrimitiveElement("birthDate").getExtension())
                .singleElement()
                .satisfies(extension -> {
                    assertThat(extension.getUrl())
                            .isEqualTo("https://fhir.ee/base/StructureDefinition/ee-date-accuracy-indicator");
                    assertThat(extension.getValueCoding().getSystem())
                            .isEqualTo("https://fhir.ee/base/CodeSystem/date-accuracy-indicator");
                    assertThat(extension.getValueCoding().getCode()).isEqualTo("AAA");
                });
        assertThat(patient.getName().get(0).getUse()).isEqualTo("nickname");
    }

    @Test
    void newbornKeepsItsBirthOrder() {
        Patient.R5 patient = (Patient.R5) EeFixtures.assertWireRoundTrip(PATIENT_NEWBORN);

        assertThat(patient.getBirthDate()).isEqualTo(FhirDate.parse("2007-12-12"));
        assertThat(patient.getMultipleBirthInteger()).isEqualTo(1);
    }

    @Test
    void aBirthDateKnownOnlyToTheYearNoLongerFailsTheWholeAnswer() {
        // One patient whose birth year is all the index knows used to fail the read of every
        // patient in the Bundle. The example, with its date cut down to what such a record holds.
        ObjectNode partial = (ObjectNode) EeFixtures.tree(EeFixtures.read(PATIENT_UNKNOWN));
        partial.put("birthDate", "1973");
        ObjectNode bundle = JsonNodeFactory.instance.objectNode();
        bundle.put("resourceType", "Bundle");
        bundle.put("type", "searchset");
        ArrayNode entries = bundle.putArray("entry");
        entries.addObject().set("resource", partial);
        entries.addObject().set("resource", EeFixtures.tree(EeFixtures.read(PATIENT)));

        Bundle.R5 read = (Bundle.R5) EeFixtures.assertWireRoundTripOf("partial birth date", bundle.toString());

        Patient.R5 unknown = (Patient.R5) read.getEntry().get(0).getResource();
        assertThat(unknown.getBirthDate().getPrecision()).isEqualTo(DatePrecision.YEAR);
        assertThat(unknown.getBirthDate().toLocalDate()).hasToString("1973-01-01");
        assertThat(unknown.getPrimitiveElement("birthDate")).isNotNull();
        assertThat(((Patient.R5) read.getEntry().get(1).getResource())
                        .getBirthDate()
                        .isComplete())
                .isTrue();
    }

    @Test
    void relatedPersonKeepsItsDayOnlyPeriod() {
        RelatedPerson.R5 person = (RelatedPerson.R5) EeFixtures.assertWireRoundTrip(RELATED_PERSON);

        assertThat(person.getPatient().getReference()).isEqualTo("Patient/pat1");
        assertThat(person.getRelationship().get(0).getCoding().get(0).getCode()).isEqualTo("67822003");
        assertThat(person.getPeriod().getStart()).isEqualTo(OffsetDateTime.parse("1995-10-21T00:00:00Z"));
        assertThat(ForgeMapper.writeResource(person)).contains("\"period\":{\"start\":\"1995-10-21\"}");
    }

    @Test
    void spouseKeepsBothRelationships() {
        RelatedPerson.R5 spouse = (RelatedPerson.R5) EeFixtures.assertWireRoundTrip(SPOUSE);

        assertThat(spouse.getActive()).isTrue();
        assertThat(spouse.getRelationship())
                .extracting(r -> r.getCoding().get(0).getCode())
                .containsExactly("127848009", "CON");
        assertThat(spouse.getPeriod().getStart()).isEqualTo(OffsetDateTime.parse("1995-06-22T00:00:00Z"));
    }

    @Test
    void operationOutcomeKeepsItsCodedIssue() {
        OperationOutcome.R5 outcome = (OperationOutcome.R5) EeFixtures.assertWireRoundTrip(DECEASED_WARNING);

        assertThat(outcome.getIssue()).hasSize(1);
        OperationOutcome.R5.Issue issue = outcome.getIssue().get(0);
        assertThat(issue.getSeverity()).isEqualTo("warning");
        assertThat(issue.getCode()).isEqualTo("informational");
        assertThat(issue.getDetails().getCoding().get(0).getSystem()).isEqualTo("https://mpi.tehik.ee");
        assertThat(issue.getDetails().getCoding().get(0).getCode()).isEqualTo("MPI-101");
        assertThat(issue.getDetails().getText()).isEqualTo("Patsient on surnud");
    }

    @Test
    void parametersKeepTheirPartsAndTheOutcomesInsideThem() {
        Parameters.R5 parameters = (Parameters.R5) EeFixtures.assertWireRoundTrip(RESOLVE_REFERENCE);

        assertThat(parameters.getParameter()).hasSize(5).allSatisfy(match -> {
            assertThat(match.getName()).isEqualTo("match");
            assertThat(match.getPart()).hasSize(2);
            assertThat(match.getPart().get(0).getName()).isEqualTo("identifier");
        });
        Parameters.R5.Parameter found = parameters.getParameter().get(0);
        assertThat(found.getPart().get(0).getValueIdentifier().getValue()).isEqualTo("37302102711");
        assertThat(found.getPart().get(1).getValueReference().getReference()).isEqualTo("Patient/pat1");

        Parameters.R5.Parameter notFound =
                parameters.getParameter().get(3).getPart().get(1);
        assertThat(notFound.getName()).isEqualTo("issue");
        assertThat(notFound.getResource()).isExactlyInstanceOf(OperationOutcome.R5.class);
        OperationOutcome.R5.Issue issue =
                ((OperationOutcome.R5) notFound.getResource()).getIssue().get(0);
        assertThat(issue.getCode()).isEqualTo("not-found");
        assertThat(issue.getDetails().getCoding().get(0).getCode()).isEqualTo("MPI-021");
        assertThat(issue.getDetails().getText()).isEqualTo("Patsienti ei leitud");
    }

    @Test
    void observationKeepsItsContainedResourcesItsPeriodAndItsValue() {
        Observation.R5 observation = (Observation.R5) EeFixtures.assertWireRoundTrip(GUARDIAN_STATUS);

        // "effectivePeriod": {"start": "2021-11-23"} and the coded value: both choice elements,
        // which the generated Observation did not have before 0.32.0.
        assertThat(observation.getEffectivePeriod().getStart()).isEqualTo(OffsetDateTime.parse("2021-11-23T00:00:00Z"));
        assertThat(ForgeMapper.writeResource(observation)).contains("\"effectivePeriod\":{\"start\":\"2021-11-23\"}");
        assertThat(observation.getValueCodeableConcept().getCoding())
                .singleElement()
                .satisfies(coding -> {
                    assertThat(coding.getSystem()).isEqualTo("http://snomed.info/sct");
                    assertThat(coding.getCode()).isEqualTo("58626002");
                    assertThat(coding.getDisplay()).isEqualTo("Legal guardian");
                });

        assertThat(observation.getContained()).hasSize(2);
        assertThat(observation.getContained().get(0)).isExactlyInstanceOf(RelatedPerson.R5.class);
        RelatedPerson.R5 guardian =
                (RelatedPerson.R5) observation.getContained().get(0);
        assertThat(guardian.getId()).isEqualTo("eeskostja");
        assertThat(guardian.getIdentifier().get(0).getValue()).isEqualTo("48501212711");
        assertThat(observation.getContained().get(1)).isExactlyInstanceOf(Organization.R5.class);
        Organization.R5 municipality =
                (Organization.R5) observation.getContained().get(1);
        assertThat(municipality.getId()).isEqualTo("kov");
        assertThat(municipality.getName()).isEqualTo("Anija Vallavalitsus");
        assertThat(observation.getPerformer()).extracting(r -> r.getReference()).containsExactly("#kov", "#eeskostja");
    }

    /**
     * A search answer as the index sends it: the matches, a resource included with them, and an
     * {@code OperationOutcome} entry carrying a warning. Assembled here from those examples
     * rather than kept as a sixth file that could drift from them.
     */
    @Test
    void searchBundleKeepsEveryEntryAndTheOutcomeAmongThem() {
        ObjectNode bundle = JsonNodeFactory.instance.objectNode();
        bundle.put("resourceType", "Bundle");
        bundle.put("id", "search-pat1");
        bundle.putObject("meta").put("lastUpdated", "2026-10-02T08:15:30Z");
        bundle.put("type", "searchset");
        bundle.put("timestamp", "2026-10-02T08:15:30Z");
        bundle.put("total", 1);
        ObjectNode self = bundle.putArray("link").addObject();
        self.put("relation", "self");
        self.put("url", "https://mpi.example/fhir/Patient?identifier=https://fhir.ee/sid/pid/est/ni|37302102711");
        ArrayNode entries = bundle.putArray("entry");
        entry(entries, "https://mpi.example/fhir/Patient/pat1", PATIENT, "match");
        entry(entries, "https://mpi.example/fhir/RelatedPerson/relpat11", RELATED_PERSON, "include");
        entry(entries, null, DECEASED_WARNING, "outcome");

        Bundle.R5 read = (Bundle.R5) EeFixtures.assertWireRoundTripOf("search Bundle", bundle.toString());

        assertThat(read.getType()).isEqualTo("searchset");
        assertThat(read.getTotal()).isEqualTo(1);
        assertThat(read.getTimestamp()).isEqualTo(OffsetDateTime.parse("2026-10-02T08:15:30Z"));
        assertThat(read.getLink()).singleElement().satisfies(link -> {
            assertThat(link.getRelation()).isEqualTo("self");
            assertThat(link.getUrl()).endsWith("ni|37302102711");
        });
        assertThat(read.getEntry())
                .extracting(e -> e.getSearch().getMode())
                .containsExactly("match", "include", "outcome");
        assertThat(read.getEntry())
                .extracting(e -> ForgeMapper.resourceTypeOf(e.getResource()))
                .containsExactly("Patient", "RelatedPerson", "OperationOutcome");
        assertThat(read.getEntry().get(0).getFullUrl()).isEqualTo("https://mpi.example/fhir/Patient/pat1");

        Patient.R5 patient = (Patient.R5) read.getEntry().get(0).getResource();
        assertThat(patient.getIdentifier().get(2).getPeriod().getEnd())
                .isEqualTo(OffsetDateTime.parse("2023-12-28T00:00:00Z"));
        OperationOutcome.R5 outcome =
                (OperationOutcome.R5) read.getEntry().get(2).getResource();
        assertThat(outcome.getIssue().get(0).getDetails().getCoding().get(0).getCode())
                .isEqualTo("MPI-101");
        // The day-only values leave as they arrived, inside the Bundle too.
        assertThat(ForgeMapper.writeResource(read))
                .contains("\"period\":{\"end\":\"2023-12-28\"}")
                .contains("\"period\":{\"start\":\"1995-10-21\"}");
    }

    private static void entry(ArrayNode entries, String fullUrl, String fixture, String searchMode) {
        ObjectNode entry = entries.addObject();
        if (fullUrl != null) {
            entry.put("fullUrl", fullUrl);
        }
        entry.set("resource", EeFixtures.tree(EeFixtures.read(fixture)));
        entry.putObject("search").put("mode", searchMode);
    }
}
