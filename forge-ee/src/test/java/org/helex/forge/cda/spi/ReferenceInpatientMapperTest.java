package org.helex.forge.cda.spi;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.List;
import org.helex.forge.cda.CdaTemplate;
import org.helex.forge.cda.CdaXml;
import org.helex.forge.cda.SchematronRunner;
import org.helex.forge.cda.v3.POCDMT000040ClinicalDocument;
import org.helex.forge.cda.v3.POCDMT000040Component3;
import org.helex.forge.datatype.Annotation;
import org.helex.forge.datatype.CodeableConcept;
import org.helex.forge.datatype.Coding;
import org.helex.forge.datatype.Duration;
import org.helex.forge.datatype.Extension;
import org.helex.forge.datatype.FhirDate;
import org.helex.forge.datatype.HumanName;
import org.helex.forge.datatype.Identifier;
import org.helex.forge.datatype.Narrative;
import org.helex.forge.datatype.Period;
import org.helex.forge.datatype.Reference;
import org.helex.forge.resource.Bundle;
import org.helex.forge.resource.Composition;
import org.helex.forge.resource.Condition;
import org.helex.forge.resource.Encounter;
import org.helex.forge.resource.OperationOutcome;
import org.helex.forge.resource.Organization;
import org.helex.forge.resource.Patient;
import org.helex.forge.resource.Practitioner;
import org.junit.jupiter.api.Test;

/**
 * The mapping SPI's reference implementation builds a minimal inpatient epicrisis — header +
 * HOSP + DGN + ANAM + SUM + STATE — from a FHIR document Bundle, and the result passes the first
 * two of the national validation stages: the national CDA schema, and the published inpatient
 * Schematron rule set ({@code AK_Kontrollid_STE_K_v6.sch}, every rule, critical and important).
 */
class ReferenceInpatientMapperTest {

    private static final ZoneId TALLINN = ZoneId.of("Europe/Tallinn");
    private static final String DOCUMENT_ID_ROOT = "urn:oid:2.25.159190455330307347339838812052779812731";
    private static final String CASE_ID_ROOT = "urn:oid:2.25.299186282296451829880853211612519383650";

    private final CdaDocumentMapper mapper = ReferenceInpatientMapper.create(TALLINN);

    @Test
    void buildsTheHeaderAndTheSectionsInCompositionOrderAgainstTemplateV10() {
        CdaMappingResult result = mapper.map(bundle());
        POCDMT000040ClinicalDocument doc = result.document();

        assertThat(CdaTemplate.declaredBy(doc)).contains(CdaTemplate.EPICRISIS_INPATIENT_V10);
        assertThat(doc.getTemplateId().getFirst().getExtension()).isEqualTo("1.3.6.1.4.1.28284.6.1.1.1.10");
        assertThat(doc.getCode().getCode()).isEqualTo("1");
        assertThat(doc.getComponent().getStructuredBody().getComponent())
                .extracting(POCDMT000040Component3::getSection)
                .extracting(s -> s.getCode().getCode())
                .containsExactly("HOSP", "DGN", "ANAM", "SUM", "STATE");
        assertThat(result.trace())
                .containsEntry("/ClinicalDocument/component/structuredBody/component[2]/section", "DGN");
        assertThat(result.sectionOf("/ClinicalDocument/component/structuredBody/component[2]/section/entry[1]"))
                .contains("DGN");
        assertThat(result.warnings()).isEmpty();
    }

    @Test
    void passesTheNationalSchema() {
        byte[] xml = CdaXml.toBytes(mapper.map(bundle()).document());

        assertThat(CdaXml.validate(xml)).isEmpty();
    }

    @Test
    void passesThePublishedInpatientSchematron() {
        byte[] xml = CdaXml.toBytes(mapper.map(bundle()).document());

        assertThat(SchematronRunner.inpatientV6().validate(xml)).isEmpty();
    }

    @Test
    void theSchematronIsLive() {
        // Control: the same document without its main diagnosis and its anamnesis section must
        // be caught, or the empty result above proves nothing.
        Bundle.R5 bundle = bundle();
        Composition.R5 composition =
                (Composition.R5) bundle.getEntry().getFirst().getResource();
        composition.setSection(composition.getSection().stream()
                .filter(s -> !s.getCode().getCoding().get(1).getCode().matches("ANAM|DGN"))
                .toList());
        byte[] xml = CdaXml.toBytes(mapper.map(bundle).document());

        assertThat(SchematronRunner.inpatientV6().validate(xml))
                .extracting(f -> f.id())
                .contains("STE.EY.13-1");
    }

    @Test
    void aSuppressedEntryKeepsTheSectionAndIsReported() {
        Bundle.R5 bundle = bundle();
        bundle.getEntry().stream()
                .filter(e -> e.getResource() instanceof Condition)
                .findFirst()
                .orElseThrow()
                .setResource(new OperationOutcome.R5().setId("cond-1"))
                .setFullUrl("urn:uuid:cond-1");

        CdaMappingResult result = mapper.map(bundle);

        assertThat(result.document()
                        .getComponent()
                        .getStructuredBody()
                        .getComponent()
                        .get(1)
                        .getSection())
                .satisfies(dgn -> {
                    assertThat(dgn.getCode().getCode()).isEqualTo("DGN");
                    assertThat(dgn.getEntry()).isEmpty();
                    assertThat(dgn.getText()).isNotNull();
                });
        assertThat(result.warnings()).singleElement().asString().contains("DGN", "suppressed");
    }

    @Test
    void aSectionTheTemplateDoesNotMapFailsTheMapping() {
        Bundle.R5 bundle = bundle();
        Composition.R5 composition =
                (Composition.R5) bundle.getEntry().getFirst().getResource();
        composition.getSection().add(section("XYZ", "Tundmatu", "<div xmlns=\"http://www.w3.org/1999/xhtml\">?</div>"));

        assertThatThrownBy(() -> mapper.map(bundle))
                .isInstanceOf(CdaMappingException.class)
                .hasMessageContaining("no national section code");
    }

    @Test
    void anEntryOfATypeNobodyMapsFailsTheMappingOnItsSection() {
        Bundle.R5 bundle = bundle();
        Composition.R5 composition =
                (Composition.R5) bundle.getEntry().getFirst().getResource();
        composition.getSection().get(2).getEntry().add(new Reference("Patient/pat-1"));

        assertThatThrownBy(() -> mapper.map(bundle))
                .isInstanceOf(CdaMappingException.class)
                .satisfies(ex ->
                        assertThat(((CdaMappingException) ex).sectionCode()).isEqualTo("ANAM"));
    }

    // ------------------------------------------------------------------ fixture

    static Bundle.R5 bundle() {
        Patient.R5 patient = new Patient.R5();
        patient.setId("pat-1");
        patient.setIdentifier(List.of(new Identifier("urn:oid:1.3.6.1.4.1.28284.6.2.2.1", "49001010001")));
        patient.setName(List.of(new HumanName().setFamily("Tamm").addGiven("Mari")));
        patient.setGender("female");
        patient.setBirthDate(FhirDate.of(LocalDate.of(1990, 1, 1)));

        Practitioner.R5 author = new Practitioner.R5();
        author.setId("prac-1");
        author.setIdentifier(List.of(new Identifier("urn:oid:1.3.6.1.4.1.28284.6.2.4.9", "D12345")));
        author.setName(List.of(new HumanName().setFamily("Mänd").addGiven("Kati")));
        author.setQualification(List.of(new Practitioner.R5.Qualification()
                .setCode(CodeableConcept.of(Coding.of("urn:oid:1.3.6.1.4.1.28284.6.2.1.4.2", "E260", "ortopeedia")))));

        Organization.R5 provider = new Organization.R5();
        provider.setId("org-1");
        provider.setIdentifier(List.of(new Identifier("urn:oid:1.3.6.1.4.1.28284.4", "12345678")));
        provider.setName("Näidishaigla AS");

        Organization.R5 department = new Organization.R5();
        department.setId("org-2");
        department.setName("Kirurgiaosakond");

        OffsetDateTime caseStart = OffsetDateTime.parse("2026-09-25T10:15:00+03:00");
        OffsetDateTime caseEnd = OffsetDateTime.parse("2026-10-01T12:00:00+03:00");

        Encounter.R5 stay = new Encounter.R5();
        stay.setId("enc-1");
        stay.setStatus("completed");
        stay.setPriority(CodeableConcept.of(Coding.of("urn:oid:1.3.6.1.4.1.28284.6.2.1.65.1", "1", "plaaniline")));
        stay.setActualPeriod(new Period(caseStart, caseEnd));
        stay.setLength(new Duration(BigDecimal.valueOf(6), "d"));
        stay.setServiceProvider(new Reference("Organization/org-2"));

        Condition.R5 diagnosis = new Condition.R5();
        diagnosis.setId("cond-1");
        diagnosis.setCode(CodeableConcept.of(
                Coding.of("urn:oid:1.3.6.1.4.1.28284.6.2.1.13.3", "K35.8", "Äge apenditsiit, muu ja täpsustamata")));
        diagnosis.setCategory(List.of(
                CodeableConcept.of(Coding.of("urn:oid:1.3.6.1.4.1.28284.6.2.1.2.1", "MAIN", "Põhihaigus")),
                CodeableConcept.of(Coding.of("urn:oid:1.3.6.1.4.1.28284.6.2.1.1.2", "1", "+"))));
        diagnosis.setNote(List.of(new Annotation().setText("Äge pimesoolepõletik")));
        diagnosis.setSubject(new Reference("Patient/pat-1"));

        Composition.R5 composition = new Composition.R5();
        composition.setId("cmp-1");
        composition.setStatus("final");
        composition.setIdentifier(List.of(
                new Identifier(DOCUMENT_ID_ROOT, "EPI-2026-0001"), new Identifier(CASE_ID_ROOT, "CASE-2026-0042")));
        composition.setType(CodeableConcept.of(Coding.of("urn:oid:1.3.6.1.4.1.28284.6.2.1.3.1", "1")));
        composition.setDate(OffsetDateTime.parse("2026-10-01T14:30:00+03:00"));
        composition.setSubject(List.of(new Reference("Patient/pat-1")));
        composition.setAuthor(List.of(new Reference("Practitioner/prac-1")));
        composition.setCustodian(new Reference("Organization/org-1"));
        composition.setEncounter(new Reference("Encounter/enc-1"));
        composition.setEvent(List.of(new Composition.R5.Event().setPeriod(new Period(caseStart, caseEnd))));
        composition.addExtension(coded(
                ReferenceInpatientMapper.WAY_OF_ARRIVAL, "urn:oid:1.3.6.1.4.1.28284.6.2.1.10.2", "2", "tuli ise"));
        composition.addExtension(coded(
                ReferenceInpatientMapper.DISCHARGE_REASON, "urn:oid:1.3.6.1.4.1.28284.6.2.1.33.1", "1", "kodune ravi"));
        composition.addExtension(coded(
                ReferenceInpatientMapper.CONDITION_AT_DISCHARGE,
                "urn:oid:1.3.6.1.4.1.28284.6.2.1.11.2",
                "1",
                "paranenud"));
        composition.addExtension(coded(
                ReferenceInpatientMapper.TREATMENT_TYPE,
                "urn:oid:1.3.6.1.4.1.28284.6.2.1.361.1",
                "387713003",
                "operatsioon"));
        composition.addExtension(coded(
                ReferenceInpatientMapper.TREATMENT_GOAL, "urn:oid:1.3.6.1.4.1.28284.6.2.1.362.1", "373808002", "ravi"));

        Composition.R5.Section hosp = section(
                "HOSP",
                "Haiglas viibimine",
                "<div xmlns=\"http://www.w3.org/1999/xhtml\"><p>Kirurgiaosakond 25.09.2026 10:15 – 01.10.2026 12:00,"
                        + " 6 voodipäeva.</p></div>");
        hosp.setEntry(new ArrayList<>(List.of(new Reference("Encounter/enc-1"))));
        Composition.R5.Section dgn = section(
                "DGN",
                "Lõplik kliiniline diagnoos",
                "<div xmlns=\"http://www.w3.org/1999/xhtml\"><p><b>Põhihaigus:</b> K35.8 Äge apenditsiit</p></div>");
        dgn.setEntry(new ArrayList<>(List.of(new Reference("urn:uuid:cond-1"))));
        Composition.R5.Section anam = section(
                "ANAM",
                "Anamnees, diagnoosi põhjendus ja haiguse kulg",
                "<div xmlns=\"http://www.w3.org/1999/xhtml\"><p>Kõhuvalu kaks päeva.</p>"
                        + "<ul><li>Palavik 38,2</li><li>Leukotsütoos</li></ul></div>");
        Composition.R5.Section sum = section(
                "SUM",
                "Kokkuvõte patsiendi ravist",
                "<div xmlns=\"http://www.w3.org/1999/xhtml\"><p>Laparoskoopiline apendektoomia, paranemine"
                        + " tüsistusteta.</p></div>");
        Composition.R5.Section state = section(
                "STATE",
                "Seisund väljakirjutamisel",
                "<div xmlns=\"http://www.w3.org/1999/xhtml\"><p>Rahuldav, kodusele ravile.</p></div>");
        composition.setSection(new ArrayList<>(List.of(hosp, dgn, anam, sum, state)));

        Bundle.R5 bundle = new Bundle.R5();
        bundle.setType("document");
        bundle.addEntry(new Bundle.Entry().setFullUrl("urn:uuid:cmp-1").setResource(composition));
        bundle.addEntry(new Bundle.Entry().setFullUrl("urn:uuid:pat-1").setResource(patient));
        bundle.addEntry(new Bundle.Entry().setFullUrl("urn:uuid:prac-1").setResource(author));
        bundle.addEntry(new Bundle.Entry().setFullUrl("urn:uuid:org-1").setResource(provider));
        bundle.addEntry(new Bundle.Entry().setFullUrl("urn:uuid:org-2").setResource(department));
        bundle.addEntry(new Bundle.Entry().setFullUrl("urn:uuid:enc-1").setResource(stay));
        bundle.addEntry(new Bundle.Entry().setFullUrl("urn:uuid:cond-1").setResource(diagnosis));
        return bundle;
    }

    private static Composition.R5.Section section(String code, String title, String div) {
        Composition.R5.Section section = new Composition.R5.Section();
        section.setTitle(title);
        section.setCode(CodeableConcept.of(
                Coding.of("https://helex.org/fhir/CodeSystem/discharge-summary-section", code.toLowerCase()),
                Coding.of("urn:oid:1.3.6.1.4.1.28284.6.2.2.11.2", code)));
        section.setText(new Narrative().setStatus("generated").setDiv(div));
        section.setEntry(new ArrayList<>());
        return section;
    }

    private static Extension coded(String url, String system, String code, String display) {
        Extension ext = new Extension(url);
        ext.setValueCoding(Coding.of(system, code, display));
        return ext;
    }
}
