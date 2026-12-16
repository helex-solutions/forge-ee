package org.helex.forge.xroad.kirst.erk;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import org.helex.forge.xroad.xml.XRoadXml;
import org.junit.jupiter.api.Test;

/** EHIC phase-4a — round-trip fidelity of the KIRST ERK card-query wire against a WSDL-shaped fixture. */
class ErkKaardiTaotlus2RoundTripTest {

    private static String fixture() throws Exception {
        try (var in =
                ErkKaardiTaotlus2RoundTripTest.class.getResourceAsStream("/kirst/erkkaardi-taotlus2-response.xml")) {
            assertThat(in).as("fixture present").isNotNull();
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    @Test
    void bindsCardQueryResultFromWire() throws Exception {
        ErkKaardiTaotlus2Response r = XRoadXml.mapper().readValue(fixture(), ErkKaardiTaotlus2Response.class);

        assertThat(r.faultCode()).isNull();
        assertThat(r.persons()).hasSize(1);

        ErkIsik person = r.persons().get(0);
        assertThat(person.isik().isikukood()).isEqualTo("38001010000");
        assertThat(person.isik().perenimi()).isEqualTo("Tamm");
        assertThat(person.onPikkKindlustatus()).isEqualTo(LocalDate.of(2020, 1, 1));
        assertThat(person.onLyhikeKindlustatus()).isEqualTo("K");
        assertThat(person.onELKindlustatus()).isTrue();

        assertThat(person.cards()).hasSize(2);

        ErkKaart valid = person.cards().get(0);
        assertThat(valid.number()).isEqualTo("EE0123456789");
        assertThat(valid.kehtivAlates()).isEqualTo(LocalDate.of(2023, 5, 1));
        assertThat(valid.kehtivKuni()).isEqualTo(LocalDate.of(2028, 4, 30));
        assertThat(valid.staatus()).isEqualTo("E0018"); // Kehtiv
        assertThat(valid.kuhuSaadetud()).isEqualTo("kiri");
        assertThat(valid.kuhuAadress().indeks()).isEqualTo("10141");
        assertThat(valid.kuhuAadress().tanav()).isEqualTo("Pärnu mnt");
        assertThat(valid.saatmiseAeg()).isEqualTo(LocalDate.of(2023, 4, 20));

        ErkKaart revoked = person.cards().get(1);
        assertThat(revoked.number()).isEqualTo("EE0111111111");
        assertThat(revoked.staatus()).isEqualTo("E0017"); // Kehtetu
        assertThat(revoked.kuhuSaadetud()).isEqualTo("byroo");

        assertThat(r.response().teade()).isEqualTo("ERK kaardid leitud");
        assertThat(r.response().tohibTeiseleTaotleda()).isEqualTo(LocalDate.of(2026, 1, 1));
    }

    @Test
    void marshalsCardQueryRequestWithWrapperAndKinnita() throws Exception {
        String xml = XRoadXml.mapper().writeValueAsString(ErkKaardiTaotlus2Request.of("38001010000"));

        assertThat(xml)
                .contains("erkkaardi_taotlus2")
                .contains("http://kirst.x-road.eu")
                .contains("<request>")
                .contains("<omanik>")
                .contains("<isikukood>38001010000</isikukood>")
                .contains("<kinnita>0</kinnita>");
    }
}
