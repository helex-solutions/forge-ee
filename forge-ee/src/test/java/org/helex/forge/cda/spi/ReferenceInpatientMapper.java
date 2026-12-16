package org.helex.forge.cda.spi;

import static org.helex.forge.cda.CdaTypes.cd;
import static org.helex.forge.cda.CdaTypes.ce;
import static org.helex.forge.cda.CdaTypes.cs;
import static org.helex.forge.cda.CdaTypes.ii;
import static org.helex.forge.cda.CdaTypes.ivlTs;
import static org.helex.forge.cda.CdaTypes.timestamp;
import static org.helex.forge.cda.CdaTypes.ts;

import java.time.ZoneId;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import org.helex.forge.cda.CdaExtTypes;
import org.helex.forge.cda.CdaTemplate;
import org.helex.forge.cda.CdaTypes;
import org.helex.forge.cda.ext.AsLicencedEntity;
import org.helex.forge.cda.ext.COCTMT010000UV01Subject1;
import org.helex.forge.cda.ext.COCTMT030000UV04Person;
import org.helex.forge.cda.ext.COCTMT050000UV01Patient;
import org.helex.forge.cda.ext.Encounter;
import org.helex.forge.cda.v3.CR;
import org.helex.forge.cda.v3.EnFamily;
import org.helex.forge.cda.v3.EnGiven;
import org.helex.forge.cda.v3.ON;
import org.helex.forge.cda.v3.ObjectFactory;
import org.helex.forge.cda.v3.PN;
import org.helex.forge.cda.v3.POCDMT000040AssignedAuthor;
import org.helex.forge.cda.v3.POCDMT000040AssignedCustodian;
import org.helex.forge.cda.v3.POCDMT000040AssignedEntity;
import org.helex.forge.cda.v3.POCDMT000040Author;
import org.helex.forge.cda.v3.POCDMT000040ClinicalDocument;
import org.helex.forge.cda.v3.POCDMT000040Component1;
import org.helex.forge.cda.v3.POCDMT000040Custodian;
import org.helex.forge.cda.v3.POCDMT000040CustodianOrganization;
import org.helex.forge.cda.v3.POCDMT000040EncompassingEncounter;
import org.helex.forge.cda.v3.POCDMT000040Entry;
import org.helex.forge.cda.v3.POCDMT000040Observation;
import org.helex.forge.cda.v3.POCDMT000040Organization;
import org.helex.forge.cda.v3.POCDMT000040Patient;
import org.helex.forge.cda.v3.POCDMT000040PatientRole;
import org.helex.forge.cda.v3.POCDMT000040Performer2;
import org.helex.forge.cda.v3.POCDMT000040Person;
import org.helex.forge.cda.v3.POCDMT000040RecordTarget;
import org.helex.forge.cda.v3.POCDMT000040Section;
import org.helex.forge.cda.v3.XDocumentEncounterMood;
import org.helex.forge.datatype.CodeableConcept;
import org.helex.forge.datatype.Coding;
import org.helex.forge.datatype.Extension;
import org.helex.forge.datatype.HumanName;
import org.helex.forge.datatype.Identifier;
import org.helex.forge.datatype.Period;
import org.helex.forge.resource.Composition;
import org.helex.forge.resource.Condition;
import org.helex.forge.resource.DomainResource;
import org.helex.forge.resource.Organization;
import org.helex.forge.resource.Patient;
import org.helex.forge.resource.Practitioner;

/**
 * The SPI's reference implementation: a minimal inpatient epicrisis (template v10) with the header
 * and the sections HOSP, DGN, ANAM, SUM and STATE — enough to show every extension point and to be
 * held against the published inpatient Schematron.
 *
 * <p>It is a reference, not the national mapping: the national adapter owns the real header
 * rules, the concept maps and the code-list versions. Here every coded value is already in its
 * national code system, carried as an {@code urn:oid:} FHIR system, and the header values the
 * Composition carries as extensions use the {@code urn:forge-cda:reference:*} URLs below.
 */
final class ReferenceInpatientMapper {

    static final CdaTemplate TEMPLATE = CdaTemplate.EPICRISIS_INPATIENT_V10;

    static final String WAY_OF_ARRIVAL = "urn:forge-cda:reference:way-of-arrival";
    static final String DISCHARGE_REASON = "urn:forge-cda:reference:discharge-reason";
    static final String CONDITION_AT_DISCHARGE = "urn:forge-cda:reference:condition-at-discharge";
    static final String TREATMENT_TYPE = "urn:forge-cda:reference:treatment-type";
    static final String TREATMENT_GOAL = "urn:forge-cda:reference:treatment-goal";

    static final String PATIENT_ID_OID = "1.3.6.1.4.1.28284.6.2.2.1";
    static final String PRACTITIONER_ID_OID = "1.3.6.1.4.1.28284.6.2.4.9";
    static final String BUSINESS_REGISTER_OID = "1.3.6.1.4.1.28284.4";
    static final String SPECIALITY_OID = "1.3.6.1.4.1.28284.6.2.1.4.2";
    static final String SECTION_LIST_OID = "1.3.6.1.4.1.28284.6.2.2.11.2";
    static final String DIAGNOSIS_KIND_OID = "1.3.6.1.4.1.28284.6.2.1.2.1";
    static final String STATISTICAL_KIND_OID = "1.3.6.1.4.1.28284.6.2.1.1.2";
    static final String CASE_STATUS_STAY = "1.3.6.1.4.1.28284.6.2.2.3.1";
    static final String OBSERVATION_KIND_OID = "1.3.6.1.4.1.28284.6.2.2.5.1";

    private static final ObjectFactory V3 = new ObjectFactory();

    private ReferenceInpatientMapper() {}

    static CdaDocumentMapper create(ZoneId zone) {
        return TemplateDocumentMapper.builder(TEMPLATE)
                .header(new Header(zone))
                .section(CdaSectionBuilder.text("HOSP", SECTION_LIST_OID, "Haiglas viibimine"))
                .section(CdaSectionBuilder.text("DGN", SECTION_LIST_OID, "Lõplik kliiniline diagnoos"))
                .section(CdaSectionBuilder.text(
                        "ANAM", SECTION_LIST_OID, "Anamnees, diagnoosi põhjendus ja haiguse kulg"))
                .section(new Summary())
                .section(new DischargeState())
                .entry(new DepartmentStay(zone))
                .entry(new Diagnosis())
                .build();
    }

    /** {@code urn:oid:1.2.3} → {@code 1.2.3}; anything else unchanged. */
    static String oid(String system) {
        return system != null && system.startsWith("urn:oid:") ? system.substring("urn:oid:".length()) : system;
    }

    static Optional<Coding> coding(DomainResource resource, String url) {
        return resource.getExtension(url).map(Extension::getValueCoding);
    }

    static Optional<Coding> coding(CodeableConcept concept, String oid) {
        if (concept == null || concept.getCoding() == null) {
            return Optional.empty();
        }
        return concept.getCoding().stream()
                .filter(c -> oid.equals(oid(c.getSystem())))
                .findFirst();
    }

    static Identifier identifier(List<Identifier> ids, String oid, String what) {
        return ids == null
                ? missing(what)
                : ids.stream()
                        .filter(i -> oid.equals(oid(i.getSystem())))
                        .findFirst()
                        .orElseGet(() -> missing(what));
    }

    private static <T> T missing(String what) {
        throw new CdaMappingException("no " + what);
    }

    static PN name(HumanName source) {
        PN pn = new PN();
        for (String given : source.getGiven()) {
            EnGiven g = new EnGiven();
            g.getContent().add(given);
            pn.getContent().add(V3.createENGiven(g));
        }
        EnFamily f = new EnFamily();
        f.getContent().add(source.getFamily());
        pn.getContent().add(V3.createENFamily(f));
        return pn;
    }

    static ON organizationName(String name) {
        ON on = new ON();
        on.getContent().add(name);
        return on;
    }

    /** Patient, author, custodian, the case and its national encounter extension. */
    private record Header(ZoneId zone) implements CdaHeaderBuilder {

        @Override
        public void build(Composition.R5 c, POCDMT000040ClinicalDocument doc, CdaMappingContext ctx) {
            Identifier documentId = c.getIdentifier().getFirst();
            Identifier caseId = c.getIdentifier().get(1);
            Patient.R5 patient = ctx.require(c.getSubject().getFirst(), Patient.R5.class, null);
            Practitioner.R5 author = ctx.require(c.getAuthor().getFirst(), Practitioner.R5.class, null);
            Organization.R5 provider = ctx.require(c.getCustodian(), Organization.R5.class, null);
            org.helex.forge.resource.Encounter.R5 stay =
                    ctx.require(c.getEncounter(), org.helex.forge.resource.Encounter.R5.class, null);
            Period period = c.getEvent().getFirst().getPeriod();

            doc.setId(ii(oid(documentId.getSystem()), documentId.getValue()));
            doc.setEffectiveTime(ts(c.getDate(), zone));
            doc.setConfidentialityCode(ce("N", "2.16.840.1.113883.5.25", "Konfidentsiaalsus", "avatud"));
            doc.setLanguageCode(cs("EST"));
            doc.setSetId(ii(oid(caseId.getSystem()), caseId.getValue()));
            doc.setVersionNumber(CdaTypes.intValue(1));

            doc.getRecordTarget().add(recordTarget(patient));
            doc.getAuthor().add(author(c, author, provider));
            doc.setCustodian(custodian(provider));
            doc.setComponentOf(encounter(c, caseId, patient, stay, period));
        }

        private POCDMT000040RecordTarget recordTarget(Patient.R5 source) {
            Identifier id = identifier(source.getIdentifier(), PATIENT_ID_OID, "patient personal code");
            POCDMT000040Patient patient = new POCDMT000040Patient();
            patient.getName().add(name(source.getName().getFirst()));
            patient.setAdministrativeGenderCode(gender(source.getGender()));
            patient.setBirthTime(ts(source.getBirthDate().toLocalDate()));
            POCDMT000040PatientRole role = new POCDMT000040PatientRole();
            role.getId().add(ii(PATIENT_ID_OID, id.getValue()));
            role.setPatient(patient);
            POCDMT000040RecordTarget target = new POCDMT000040RecordTarget();
            target.setPatientRole(role);
            return target;
        }

        private static org.helex.forge.cda.v3.CE gender(String fhir) {
            return switch (fhir) {
                case "male" -> ce("M", "1.3.6.1.4.1.28284.6.2.3.16.1", "Sugu", "mees");
                case "female" -> ce("N", "1.3.6.1.4.1.28284.6.2.3.16.1", "Sugu", "naine");
                default -> ce("O", "1.3.6.1.4.1.28284.6.2.3.16.1", "Sugu", "määramata");
            };
        }

        private POCDMT000040Author author(Composition.R5 c, Practitioner.R5 source, Organization.R5 provider) {
            Identifier code = identifier(source.getIdentifier(), PRACTITIONER_ID_OID, "author registry code");
            POCDMT000040AssignedAuthor assigned = new POCDMT000040AssignedAuthor();
            assigned.getId().add(ii(PRACTITIONER_ID_OID, code.getValue()));
            // The national extension point inside assignedAuthor: the author's speciality.
            source.getQualification().stream()
                    .map(q -> coding(q.getCode(), SPECIALITY_OID))
                    .flatMap(Optional::stream)
                    .findFirst()
                    .ifPresent(speciality -> assigned.getAny().add(licencedEntity(speciality)));
            assigned.setCode(ce("DOCTOR", "1.3.6.1.4.1.28284.6.2.2.15.1", "Tervishoiutöötajate tüüp", "arst"));
            POCDMT000040Person person = new POCDMT000040Person();
            person.getName().add(name(source.getName().getFirst()));
            assigned.setAssignedPerson(person);
            assigned.setRepresentedOrganization(organization(provider));
            POCDMT000040Author author = new POCDMT000040Author();
            author.setTime(ts(c.getDate(), zone));
            author.setAssignedAuthor(assigned);
            return author;
        }

        private static AsLicencedEntity licencedEntity(Coding speciality) {
            AsLicencedEntity licence = new AsLicencedEntity();
            licence.setHL7ClassName("LIC");
            licence.setHL7Domain("PRPM_RM000000");
            licence.setRealmCodeAttribute("EE");
            org.helex.forge.cda.ext.II id = CdaExtTypes.ii(SPECIALITY_OID, speciality.getCode());
            id.setAssigningAuthorityName(speciality.getDisplay());
            licence.getId().add(id);
            return licence;
        }

        private static POCDMT000040Organization organization(Organization.R5 source) {
            Identifier code =
                    identifier(source.getIdentifier(), BUSINESS_REGISTER_OID, "provider business-register code");
            POCDMT000040Organization org = new POCDMT000040Organization();
            org.getId().add(ii(BUSINESS_REGISTER_OID, code.getValue()));
            org.getName().add(organizationName(source.getName()));
            return org;
        }

        private static POCDMT000040Custodian custodian(Organization.R5 source) {
            Identifier code =
                    identifier(source.getIdentifier(), BUSINESS_REGISTER_OID, "provider business-register code");
            POCDMT000040CustodianOrganization org = new POCDMT000040CustodianOrganization();
            org.getId().add(ii(BUSINESS_REGISTER_OID, code.getValue()));
            org.setName(organizationName(source.getName()));
            POCDMT000040AssignedCustodian assigned = new POCDMT000040AssignedCustodian();
            assigned.setRepresentedCustodianOrganization(org);
            POCDMT000040Custodian custodian = new POCDMT000040Custodian();
            custodian.setAssignedCustodian(assigned);
            return custodian;
        }

        private POCDMT000040Component1 encounter(
                Composition.R5 c,
                Identifier caseId,
                Patient.R5 patient,
                org.helex.forge.resource.Encounter.R5 stay,
                Period period) {
            CdaTemplate t = TEMPLATE;
            POCDMT000040EncompassingEncounter enc = new POCDMT000040EncompassingEncounter();
            enc.getId().add(ii(oid(caseId.getSystem()), caseId.getValue()));
            enc.setCode(ce(t.caseTypeCode(), t.caseTypeCodeSystem(), "Haigusjuhtumi tüüp", "Statsionaarne haigusjuht"));
            enc.setEffectiveTime(ivlTs(timestamp(period.getStart(), zone), timestamp(period.getEnd(), zone)));
            enc.getAny().add(nationalEncounter(c, caseId, patient, stay));
            coding(c, DISCHARGE_REASON)
                    .ifPresent(r -> enc.setDischargeDispositionCode(
                            ce(r.getCode(), oid(r.getSystem()), "Haiglast lahkumine", r.getDisplay())));
            POCDMT000040Component1 componentOf = new POCDMT000040Component1();
            componentOf.setEncompassingEncounter(enc);
            return componentOf;
        }

        /** {@code ext:encounter}: case id and type, status, urgency, way of arrival, bed-days, patient. */
        private static Encounter nationalEncounter(
                Composition.R5 c, Identifier caseId, Patient.R5 patient, org.helex.forge.resource.Encounter.R5 stay) {
            CdaTemplate t = TEMPLATE;
            Encounter ext = new Encounter();
            ext.setHL7ClassName("ENC");
            ext.setHL7Domain("PRPA_RM000000");
            ext.setRealmCodeAttribute("EE");
            ext.getId().add(CdaExtTypes.ii(oid(caseId.getSystem()), caseId.getValue()));
            ext.setCode(CdaExtTypes.cd(
                    t.caseTypeCode(), t.caseTypeCodeSystem(), "Haigusjuhtumi tüüp", "Statsionaarne haigusjuht"));
            ext.setStatusCode(CdaExtTypes.cs("completed"));
            Coding urgency = stay.getPriority().getCoding().getFirst();
            ext.getPriorityCode()
                    .add(CdaExtTypes.ce(
                            urgency.getCode(),
                            oid(urgency.getSystem()),
                            "Pöördumise erakorralisus",
                            urgency.getDisplay()));
            coding(c, WAY_OF_ARRIVAL)
                    .ifPresent(w -> ext.setAdmissionReferralSourceCode(CdaExtTypes.ce(
                            w.getCode(), oid(w.getSystem()), "Patsiendi pöördumise viis", w.getDisplay())));
            ext.setLengthOfStayQuantity(
                    CdaExtTypes.pq(stay.getLength().getValue().intValue()));

            COCTMT030000UV04Person person = new COCTMT030000UV04Person();
            HumanName name = patient.getName().getFirst();
            org.helex.forge.cda.ext.EN en = new org.helex.forge.cda.ext.EN();
            org.helex.forge.cda.ext.ObjectFactory extFactory = new org.helex.forge.cda.ext.ObjectFactory();
            for (String given : name.getGiven()) {
                org.helex.forge.cda.ext.EnGiven g = new org.helex.forge.cda.ext.EnGiven();
                g.getContent().add(given);
                en.getContent().add(extFactory.createENGiven(g));
            }
            org.helex.forge.cda.ext.EnFamily f = new org.helex.forge.cda.ext.EnFamily();
            f.getContent().add(name.getFamily());
            en.getContent().add(extFactory.createENFamily(f));
            person.getName().add(en);

            COCTMT050000UV01Patient subjectPatient = new COCTMT050000UV01Patient();
            Identifier id = identifier(patient.getIdentifier(), PATIENT_ID_OID, "patient personal code");
            subjectPatient.getId().add(CdaExtTypes.ii(PATIENT_ID_OID, id.getValue()));
            subjectPatient.setStatusCode(CdaExtTypes.cs("active"));
            subjectPatient.setPatientPerson(extFactory.createCOCTMT050000UV01PatientPatientPerson(person));
            COCTMT010000UV01Subject1 subject = new COCTMT010000UV01Subject1();
            subject.setPatient(subjectPatient);
            ext.setSubject(subject);
            return ext;
        }
    }

    /** HOSP: one {@code encounter} per department stay (an {@code Encounter} the section references). */
    private record DepartmentStay(ZoneId zone) implements CdaEntryBuilder<org.helex.forge.resource.Encounter.R5> {

        @Override
        public Class<org.helex.forge.resource.Encounter.R5> resourceType() {
            return org.helex.forge.resource.Encounter.R5.class;
        }

        @Override
        public Set<String> sectionCodes() {
            return Set.of("HOSP");
        }

        @Override
        public List<POCDMT000040Entry> build(
                org.helex.forge.resource.Encounter.R5 stay, String sectionCode, CdaMappingContext ctx) {
            org.helex.forge.cda.v3.POCDMT000040Encounter enc = new org.helex.forge.cda.v3.POCDMT000040Encounter();
            enc.getClassCode().add("ENC");
            enc.setMoodCode(XDocumentEncounterMood.EVN);
            enc.setCode(cd("STAT", CASE_STATUS_STAY, "Ravil viibimine", "käesolev statsionaarne haigusjuht"));
            enc.setEffectiveTime(ivlTs(
                    timestamp(stay.getActualPeriod().getStart(), zone),
                    timestamp(stay.getActualPeriod().getEnd(), zone)));
            Organization.R5 department = ctx.require(stay.getServiceProvider(), Organization.R5.class, sectionCode);
            POCDMT000040AssignedEntity entity = new POCDMT000040AssignedEntity();
            entity.getId()
                    .add(ii(
                            BUSINESS_REGISTER_OID,
                            ctx.require(ctx.composition().getCustodian(), Organization.class, sectionCode)
                                    .getIdentifier()
                                    .getFirst()
                                    .getValue()));
            POCDMT000040Organization org = new POCDMT000040Organization();
            org.getName().add(organizationName(department.getName()));
            entity.setRepresentedOrganization(org);
            POCDMT000040Performer2 performer = new POCDMT000040Performer2();
            performer.setModeCode(ce(
                    "TRE", "1.3.6.1.4.1.28284.6.2.2.14.1", "Tervishoiutöötaja roll", "ravi teostav asutus/allüksus"));
            performer.setAssignedEntity(entity);
            enc.getPerformer().add(performer);
            POCDMT000040Entry entry = new POCDMT000040Entry();
            entry.setEncounter(enc);
            return List.of(entry);
        }
    }

    /** DGN: one diagnosis {@code observation} per {@code Condition}. */
    private static final class Diagnosis implements CdaEntryBuilder<Condition.R5> {

        @Override
        public Class<Condition.R5> resourceType() {
            return Condition.R5.class;
        }

        @Override
        public Set<String> sectionCodes() {
            return Set.of("DGN");
        }

        @Override
        public List<POCDMT000040Entry> build(Condition.R5 condition, String sectionCode, CdaMappingContext ctx) {
            Coding icd = condition.getCode().getCoding().getFirst();
            Coding kind = condition.getCategory().stream()
                    .map(c -> coding(c, DIAGNOSIS_KIND_OID))
                    .flatMap(Optional::stream)
                    .findFirst()
                    .orElseThrow(() -> new CdaMappingException(sectionCode, "diagnosis without a diagnosis kind"));
            Coding statistical = condition.getCategory().stream()
                    .map(c -> coding(c, STATISTICAL_KIND_OID))
                    .flatMap(Optional::stream)
                    .findFirst()
                    .orElseThrow(() -> new CdaMappingException(sectionCode, "diagnosis without a statistical kind"));

            org.helex.forge.cda.v3.CD value = cd(icd.getCode(), oid(icd.getSystem()), "RHK-10", icd.getDisplay());
            value.setOriginalText(CdaTypes.ed(condition.getNote().getFirst().getText()));
            CR qualifier = new CR();
            qualifier.setValue(cd(
                    statistical.getCode(),
                    oid(statistical.getSystem()),
                    "Diagnoosi statistiline liik",
                    statistical.getDisplay()));
            value.getQualifier().add(qualifier);

            POCDMT000040Observation obs = observation(cd("DGN", OBSERVATION_KIND_OID, "Observation liik", "Diagnoos"));
            obs.setStatusCode(cs("completed"));
            obs.getValue().add(value);
            obs.getInterpretationCode()
                    .add(ce(kind.getCode(), oid(kind.getSystem()), "Diagnoosi liik", kind.getDisplay()));
            return List.of(entry(obs));
        }
    }

    /** SUM: the narrative plus the treatment decision (type, goal) the Composition carries. */
    private static final class Summary implements CdaSectionBuilder {

        @Override
        public String sectionCode() {
            return "SUM";
        }

        @Override
        public POCDMT000040Section build(Composition.R5.Section source, CdaMappingContext ctx) {
            POCDMT000040Section section =
                    CdaSectionBuilder.newSection("SUM", SECTION_LIST_OID, "Kokkuvõte patsiendi ravist", source);
            Optional<Coding> type = coding(ctx.composition(), TREATMENT_TYPE);
            Optional<Coding> goal = coding(ctx.composition(), TREATMENT_GOAL);
            if (type.isPresent() || goal.isPresent()) {
                POCDMT000040Observation decision = observation(decisionCode());
                type.ifPresent(
                        t -> decision.getValue().add(cd(t.getCode(), oid(t.getSystem()), "Ravi liik", t.getDisplay())));
                goal.ifPresent(g ->
                        decision.getValue().add(cd(g.getCode(), oid(g.getSystem()), "Ravi eesmärk", g.getDisplay())));
                section.getEntry().add(entry(decision));
            }
            return section;
        }
    }

    /** STATE: the narrative plus the condition at discharge. */
    private static final class DischargeState implements CdaSectionBuilder {

        @Override
        public String sectionCode() {
            return "STATE";
        }

        @Override
        public POCDMT000040Section build(Composition.R5.Section source, CdaMappingContext ctx) {
            POCDMT000040Section section =
                    CdaSectionBuilder.newSection("STATE", SECTION_LIST_OID, "Seisund väljakirjutamisel", source);
            Coding state = coding(ctx.composition(), CONDITION_AT_DISCHARGE)
                    .orElseThrow(() -> new CdaMappingException("STATE", "no condition at discharge"));
            POCDMT000040Observation decision = observation(decisionCode());
            decision.getValue()
                    .add(cd(
                            state.getCode(),
                            oid(state.getSystem()),
                            "Patsiendi seisund väljakirjutamisel",
                            state.getDisplay()));
            decision.getInterpretationCode()
                    .add(ce("DEC", "1.3.6.1.4.1.28284.6.2.2.8.1", "Otsuse tüüp", "Staatus väljakirjutamisel"));
            section.getEntry().add(entry(decision));
            return section;
        }
    }

    private static org.helex.forge.cda.v3.CD decisionCode() {
        return cd("DEC", OBSERVATION_KIND_OID, "Observation liik", "otsus");
    }

    private static POCDMT000040Observation observation(org.helex.forge.cda.v3.CD code) {
        POCDMT000040Observation obs = new POCDMT000040Observation();
        obs.getClassCode().add("OBS");
        obs.setMoodCode(org.helex.forge.cda.v3.XActMoodDocumentObservation.EVN);
        obs.setCode(code);
        return obs;
    }

    private static POCDMT000040Entry entry(POCDMT000040Observation obs) {
        POCDMT000040Entry entry = new POCDMT000040Entry();
        entry.setObservation(obs);
        return entry;
    }
}
