package org.helex.forge.xroad.kirst.rta;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import org.helex.forge.xroad.xml.XRoadXml;
import org.junit.jupiter.api.Test;

/**
 * IXE.11 — round-trip fidelity of the KIRST service price-list query ({@code rta_teenused}) wire
 * against a WSDL-shaped fixture, plus request marshalling with the namespace-strict
 * {@code <request>} wrapper.
 */
class RtaTeenusedRoundTripTest {

    private static String fixture(String name) throws Exception {
        try (var in = RtaTeenusedRoundTripTest.class.getResourceAsStream("/kirst/" + name)) {
            assertThat(in).as("fixture " + name + " present").isNotNull();
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    @Test
    void bindsTeenusedResponse() throws Exception {
        RtaTeenusedResponse r =
                XRoadXml.mapper().readValue(fixture("rta-teenused-response.xml"), RtaTeenusedResponse.class);

        assertThat(r.teenused()).hasSize(1);
        RtaTeenus2 t = r.teenused().get(0);
        assertThat(t.teenusKood()).isEqualTo("7A");
        assertThat(t.teenusKoodNimi()).isEqualTo("Üldarsti vastuvõtt");
        assertThat(t.teenusGrupp()).isEqualTo("TTL");
        assertThat(t.teenusHind()).isEqualByComparingTo("24.35");
        assertThat(t.teenusHindValuuta()).isEqualTo("EUR");
        assertThat(t.teenusHulk()).isEqualTo(1);
        assertThat(t.drg().drgKaal()).isEqualByComparingTo("1.0500");
        assertThat(t.drg().drgYlempiir()).isEqualByComparingTo("120.00");

        assertThat(t.hospitalTypes()).hasSize(1);
        assertThat(t.hospitalTypes().get(0).haiglaliik()).isEqualTo("KH");

        assertThat(t.conditions()).hasSize(1);
        RtaTeenusTingimus c = t.conditions().get(0);
        assertThat(c.tunnus()).isEqualTo("MAX");
        assertThat(c.arvePiires()).isTrue();
        assertThat(c.kogus()).isEqualByComparingTo("2.000");
        assertThat(c.paevad()).isEqualTo(30);
        assertThat(c.diagnoosid()).isEqualTo("J06.9");
    }

    @Test
    void marshalsTeenusedRequestWithWrapper() throws Exception {
        RtaTeenusedRequest req = RtaTeenusedRequest.ofCode("7A", LocalDate.of(2026, 2, 1));

        String xml = XRoadXml.mapper().writeValueAsString(req);

        assertThat(xml).contains("<rta_teenused xmlns=\"http://kirst.x-road.eu\">");
        assertThat(xml).contains("<request>");
        assertThat(xml).contains("<teenusKood>7A</teenusKood>");
        assertThat(xml).contains("<kehtivusKp>2026-02-01</kehtivusKp>");
    }
}
