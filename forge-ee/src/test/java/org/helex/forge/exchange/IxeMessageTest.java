package org.helex.forge.exchange;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.List;
import org.helex.forge.exchange.restraint.RestraintNotice;
import org.helex.forge.jackson.ForgeMapper;
import org.helex.forge.resource.Bundle;
import org.helex.forge.resource.Parameters;
import org.helex.forge.resource.RelatedPerson;
import org.junit.jupiter.api.Test;

class IxeMessageTest {

    @Test
    void aRequestRoundTripsWithAnExchangeModelAndAFhirResource() {
        RestraintNotice notice =
                new RestraintNotice().setRestraintId("41").setProvider("P1").setReportedBy("u-1");
        RelatedPerson.R5 before = new RelatedPerson.R5();
        Bundle.R5 message = IxeMessage.request("restraint-notice", "submit")
                .key("k-1")
                .subject("RestraintRecord/41")
                .subjectVersion(3)
                .author("u-1")
                .tenant("t1")
                .focus("Patient/7")
                .entry(notice)
                .entry(before, "before")
                .build();

        String json = ForgeMapper.writeResource(message);
        assertThat(json)
                .contains("\"resourceType\":\"RestraintNotice\"")
                .contains("\"resourceType\":\"MessageHeader\"");

        IxeMessage.Request read = IxeMessage.read((Bundle.R5) ForgeMapper.readResource(json));
        assertThat(read.event()).isEqualTo("restraint-notice");
        assertThat(read.operation()).isEqualTo("submit");
        assertThat(read.idempotencyKey()).isEqualTo("k-1");
        assertThat(read.subject()).isEqualTo("RestraintRecord/41");
        assertThat(read.subjectVersion()).isEqualTo(3);
        assertThat(read.author()).isEqualTo("u-1");
        assertThat(read.tenant()).isEqualTo("t1");
        assertThat(read.focus()).extracting(r -> r.getReference()).containsExactly("Patient/7");
        assertThat(read.entry(RestraintNotice.class))
                .get()
                .extracting(RestraintNotice::getRestraintId)
                .isEqualTo("41");
        assertThat(read.entry(RelatedPerson.class)).isEmpty();
        assertThat(read.entry(RelatedPerson.class, "before")).isPresent();
        assertThat(read.isWithheld()).isFalse();
    }

    @Test
    void anOutcomeCarriesStatusReasonIssuesResultAndCurrent() {
        Bundle.R5 outcome = IxeMessage.outcome("patient-index", "upsert-related-person", "k-2")
                .status(IxeMessage.Status.FAILED)
                .reason("no-national-identifier")
                .issue("E", "MPI-026", "identifier", "verbatim")
                .requestId(987L)
                .current(false)
                .subject("Patient/1/related-person/2")
                .author("u-2")
                .result(new Parameters.R5()
                        .addParameter(new Parameters.R5.Parameter("outcome").setValueString("written")))
                .build();

        IxeMessage.Outcome read =
                IxeMessage.readOutcome((Bundle.R5) ForgeMapper.readResource(ForgeMapper.writeResource(outcome)));
        assertThat(read.status()).isEqualTo(IxeMessage.Status.FAILED);
        assertThat(read.reason()).isEqualTo("no-national-identifier");
        assertThat(read.idempotencyKey()).isEqualTo("k-2");
        assertThat(read.requestId()).isEqualTo(987L);
        assertThat(read.isCurrent()).isFalse();
        assertThat(read.errors()).hasSize(1);
        assertThat(IxeMessage.codeOf(read.errors().get(0))).isEqualTo("MPI-026");
        assertThat(read.errors().get(0).getExpression()).isEqualTo(List.of("identifier"));
        assertThat(read.result(Parameters.class)).isPresent();
    }

    @Test
    void aWithheldChangeSaysWhy() {
        Bundle.R5 m = IxeMessage.request("patient-index", "upsert-related-person")
                .subject("Patient/1/related-person/2")
                .withheld("contact-person-limit")
                .build();
        assertThat(IxeMessage.read(m).withheldReason()).isEqualTo("contact-person-limit");
        assertThat(IxeMessage.isMessage(m)).isTrue();
    }

    @Test
    void aPayloadMapBecomesItsModelWithReferenceStrings() {
        var notice = IxeMessage.model(
                org.helex.forge.exchange.restraint.RestraintNotice.class,
                java.util.Map.of("restraintId", "41", "provider", "P1", "unknownKey", "dropped"));
        assertThat(notice.getRestraintId()).isEqualTo("41");
    }

    @Test
    void aResultMapRoundTripsThroughParameters() {
        var map = new java.util.LinkedHashMap<String, Object>();
        map.put("nationalDocumentId", "N-1");
        map.put("versionNumber", 2);
        map.put("document", java.util.Map.of("id", "d1"));
        map.put("rejectedLineIds", List.of("7", "8"));
        var back = IxeMessage.map(IxeMessage.parameters(map));
        assertThat(back).containsEntry("nationalDocumentId", "N-1").containsEntry("versionNumber", 2);
        assertThat(back.get("document")).isEqualTo(java.util.Map.of("id", "d1"));
        assertThat(back.get("rejectedLineIds")).isEqualTo(List.of("7", "8"));
    }

    @Test
    void aNursingSummaryPayloadConvertsToTheDocumentSubmission() {
        var header = new java.util.LinkedHashMap<String, Object>();
        header.put("author", "PractitionerRole/7");
        header.put(
                "authorParty",
                java.util.Map.of(
                        "code", "N1",
                        "speciality", java.util.Map.of("code", "E2", "display", "Nurse"),
                        "given", "Mari",
                        "family", "Tamm"));
        header.put("mainDiagnosis", java.util.Map.of("code", "I21", "condition", "Condition/3"));
        header.put("riskFactors", java.util.Map.of("mrsa", "yes", "esbl", "unknown"));
        header.put(
                "patientParty", java.util.Map.of("personalCode", "1", "birthDate", "1980", "languages", List.of("et")));
        header.put(
                "findings",
                java.util.Map.of(
                        "vitals",
                        java.util.Map.of(
                                "pulse",
                                java.util.Map.of("value", "72", "unit", "/min", "at", "2026-11-20T10:00:00+02:00")),
                        "braden",
                        14,
                        "wounds",
                        List.of(java.util.Map.of("pressureUlcer", true, "stage", 2))));
        header.put("activities", List.of(java.util.Map.of("code", "A1", "every", 2, "unit", "d")));
        var submission = IxeMessage.model(
                org.helex.forge.exchange.document.DocumentSubmission.class,
                java.util.Map.of("summaryId", 9L, "header", header));
        var h = submission.getHeader();
        assertThat(h.getAuthor().getReference()).isEqualTo("PractitionerRole/7");
        assertThat(h.getAuthorParty().getSpeciality().getDisplay()).isEqualTo("Nurse");
        assertThat(h.getMainDiagnosis().getCondition().getReference()).isEqualTo("Condition/3");
        assertThat(h.getRiskFactors().getEsbl()).isEqualTo("unknown");
        assertThat(h.getPatientParty().getBirthDate()).isEqualTo("1980");
        assertThat(h.getFindings().getVitals().getPulse().getValue()).isEqualByComparingTo("72");
        assertThat(h.getFindings().getWounds().get(0).getStage()).isEqualTo(2);
        assertThat(h.getActivities().get(0).getEvery()).isEqualTo(2);
    }

    @Test
    void aOneElementListRoundTripsAsAList() {
        var map = new java.util.LinkedHashMap<String, Object>();
        map.put("rejectedLineIds", List.of("7"));
        map.put("warnings", List.of(java.util.Map.of("code", "W-1")));
        map.put("document", java.util.Map.of("ids", List.of("d1")));
        map.put("single", "s");
        var params = IxeMessage.parameters(map);
        assertThat(params.getParameter().get(0).getExtension(IxeMessage.EXT_LIST))
                .hasValueSatisfying(e -> assertThat(e.getValueBoolean()).isTrue());
        var back = IxeMessage.map(params);
        assertThat(back.get("rejectedLineIds")).isEqualTo(List.of("7"));
        assertThat(back.get("warnings")).isEqualTo(List.of(java.util.Map.of("code", "W-1")));
        assertThat(back.get("document")).isEqualTo(java.util.Map.of("ids", List.of("d1")));
        assertThat(back.get("single")).isEqualTo("s");
    }

    @Test
    void anOutcomeReadsInTheLegacyShape() {
        Bundle.R5 outcome = IxeMessage.outcome("meal-census", "submit", "k")
                .status(IxeMessage.Status.REJECTED)
                .reason("upstream-rejected")
                .issue("E", "X-1", "lines", "no")
                .requestId(5L)
                .subject("MealCensus/1/2026-11-22/lunch")
                .result(IxeMessage.parameters(java.util.Map.of("externalId", "E1")))
                .build();
        var legacy = IxeMessage.readOutcome((Bundle.R5) ForgeMapper.readResource(ForgeMapper.writeResource(outcome)))
                .legacy();
        assertThat(legacy)
                .containsEntry("status", "rejected")
                .containsEntry("reason", "upstream-rejected")
                .containsEntry("id", 5L);
        assertThat(((java.util.Map<?, ?>) legacy.get("result")).get("externalId"))
                .isEqualTo("E1");
        assertThat(((List<?>) legacy.get("errors"))).hasSize(1);
    }
}
