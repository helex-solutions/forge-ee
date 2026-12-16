package org.helex.forge.exchange.notice;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.OffsetDateTime;
import java.util.List;
import org.helex.forge.datatype.CodeableConcept;
import org.helex.forge.datatype.Coding;
import org.helex.forge.datatype.Reference;
import org.helex.forge.exchange.IxeMessage;
import org.helex.forge.jackson.ForgeMapper;
import org.helex.forge.resource.Bundle;
import org.junit.jupiter.api.Test;

/**
 * The two TIS death notice payloads (IXE.28.1 § Ledger contracts) travel as entries of an IXE.17
 * request message and read back into their own class, nested parts included.
 */
class DeathNoticeMessageTest {

    private static final String ESTONIAN_ROOT = "1.3.6.1.4.1.28284.6.2.2.1";

    @Test
    void aDeathNoticeRoundTripsThroughARequestMessage() {
        DeathNotice notice = new DeathNotice()
                .setCaseId("c-1")
                .setRecordId("dn-7")
                .setDocumentId("d-3")
                .setPatient(new Reference().setReference("Patient/1"))
                .setIdentifier(new DeathNotice.Identifier()
                        .setKind("estonian")
                        .setRoot(ESTONIAN_ROOT)
                        .setValue("38001010000"))
                .setDeathTime(OffsetDateTime.parse("2026-12-09T22:40:00+02:00"))
                .setPlace(new DeathNotice.Place()
                        .setCode(new Coding().setCode("01").setDisplay("Haigla"))
                        .setAddress(new DeathNotice.Place.Address()
                                .setCountyCode("0037")
                                .setMunicipalityCode("0784"))
                        .setOrganisation(new DeathNotice.Place.Organisation()
                                .setReference(new Reference().setReference("Organization/9"))
                                .setUnit("ICU")))
                .setEstablisher(new Reference().setReference("Practitioner/5"))
                .setEstablisherRole("doctor")
                .setSigningMethod("e-seal")
                .setVersion(1);

        Bundle.R5 message = IxeMessage.request("death-notice", "submit")
                .key("k-dn")
                .subject("DeathNotice/dn-7")
                .entry(notice)
                .build();
        String json = ForgeMapper.writeResource(message);
        assertThat(json).contains("\"resourceType\":\"DeathNotice\"");

        IxeMessage.Request read = IxeMessage.read((Bundle.R5) ForgeMapper.readResource(json));
        assertThat(read.event()).isEqualTo("death-notice");
        assertThat(read.operation()).isEqualTo("submit");
        DeathNotice back = read.entry(DeathNotice.class).orElseThrow();
        assertThat(back.getRecordId()).isEqualTo("dn-7");
        assertThat(back.getIdentifier().getRoot()).isEqualTo(ESTONIAN_ROOT);
        assertThat(back.getIdentifier().getValue()).isEqualTo("38001010000");
        assertThat(back.getPlace().getAddress().getMunicipalityCode()).isEqualTo("0784");
        assertThat(back.getPlace().getOrganisation().getUnit()).isEqualTo("ICU");
        assertThat(back.getEstablisherRole()).isEqualTo("doctor");
        assertThat(back.getVersion()).isEqualTo(1);
        assertThat(back.getCancel()).isNull();
    }

    @Test
    void aDeathNoticeCancelCarriesTheReasonAndTheApplication() {
        DeathNotice cancel = new DeathNotice()
                .setCaseId("c-1")
                .setRecordId("dn-7")
                .setPatient(new Reference().setReference("Patient/1"))
                .setEstablisher(new Reference().setReference("Practitioner/5"))
                .setNationalDocumentId("N-89-1")
                .setVersion(2)
                .setCancel(new DeathNotice.Cancel()
                        .setGround("person-alive")
                        .setReason("The person appeared in person.")
                        .setRemovesDeathFact(true)
                        .setApplication(new DeathNotice.Cancel.Application()
                                .setReceivedAt(OffsetDateTime.parse("2026-12-10T09:00:00+02:00"))
                                .setIdentityDocumentChecked(true)));

        DeathNotice back = roundTrip("death-notice", "cancel", cancel, DeathNotice.class);
        assertThat(back.getCancel().getGround()).isEqualTo("person-alive");
        assertThat(back.getCancel().getRemovesDeathFact()).isTrue();
        assertThat(back.getCancel().getApplication().getIdentityDocumentChecked())
                .isTrue();
        assertThat(back.getNationalDocumentId()).isEqualTo("N-89-1");
    }

    @Test
    void aPerinatalCauseOfDeathNoticeRoundTripsThroughARequestMessage() {
        CauseOfDeathNotice notice = new CauseOfDeathNotice()
                .setCaseId("c-1")
                .setRecordId("cdn-2")
                .setPatient(new Reference().setReference("Patient/2"))
                .setIdentifier(new CauseOfDeathNotice.Identifier()
                        .setKind("stillborn")
                        .setRoot("1.3.6.1.4.1.28284.6.2.2.75")
                        .setValue("59912090001"))
                .setPerinatal(true)
                .setManner(new CodeableConcept()
                        .setCoding(List.of(new Coding().setCode("01").setDisplay("haigus"))))
                .setDeterminationMethod(new Coding().setCode("01").setDisplay("lahang"))
                .setCauseAuthor(new Coding().setCode("02").setDisplay("patoloog"))
                .setCauses(List.of(
                        new CauseOfDeathNotice.Causes()
                                .setLine("a")
                                .setCode(new Coding().setCode("P20.9"))
                                .setInterval(new CauseOfDeathNotice.Causes.Interval().setStart("P2D")),
                        new CauseOfDeathNotice.Causes().setLine("c").setText("Platsenta puudulikkus")))
                .setAutopsy("performed")
                .setPerinatalData(new CauseOfDeathNotice.PerinatalData()
                        .setMother(new CauseOfDeathNotice.PerinatalData.Mother()
                                .setIdentifier("49001010000")
                                .setIdentifierRoot(ESTONIAN_ROOT))
                        .setMacerated(false)
                        .setGestationWeeks(34)
                        .setWeightGrams(2100))
                .setCertifier(new Reference().setReference("Practitioner/6"))
                .setDeathEstablishedElsewhere(new CauseOfDeathNotice.DeathEstablishedElsewhere()
                        .setDocument(new CauseOfDeathNotice.DeathEstablishedElsewhere.Document()
                                .setKind("ambulance-card")
                                .setInstitution("90001234"))
                        .setPersonCode("59912090001"))
                .setSigningMethod("smart-id")
                .setSignedContainer("IxeSigning/44")
                .setVersion(1);

        CauseOfDeathNotice back = roundTrip("cause-of-death-notice", "submit", notice, CauseOfDeathNotice.class);
        assertThat(back.getPerinatal()).isTrue();
        assertThat(back.getIdentifier().getKind()).isEqualTo("stillborn");
        assertThat(back.getCauses())
                .extracting(CauseOfDeathNotice.Causes::getLine)
                .containsExactly("a", "c");
        assertThat(back.getCauses().get(0).getInterval().getStart()).isEqualTo("P2D");
        assertThat(back.getCauses().get(1).getText()).isEqualTo("Platsenta puudulikkus");
        assertThat(back.getManner().getCoding().get(0).getCode()).isEqualTo("01");
        assertThat(back.getPerinatalData().getMother().getIdentifierRoot()).isEqualTo(ESTONIAN_ROOT);
        assertThat(back.getPerinatalData().getWeightGrams()).isEqualTo(2100);
        assertThat(back.getDeathEstablishedElsewhere().getDocument().getKind()).isEqualTo("ambulance-card");
        assertThat(back.getSignedContainer()).isEqualTo("IxeSigning/44");
    }

    private static <T extends org.helex.forge.exchange.ExchangeResource> T roundTrip(
            String event, String operation, T payload, Class<T> type) {
        Bundle.R5 message = IxeMessage.request(event, operation)
                .key("k-" + event)
                .subject("X/1")
                .entry(payload)
                .build();
        IxeMessage.Request read =
                IxeMessage.read((Bundle.R5) ForgeMapper.readResource(ForgeMapper.writeResource(message)));
        assertThat(read.operation()).isEqualTo(operation);
        return read.entry(type).orElseThrow();
    }
}
