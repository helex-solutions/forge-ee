package org.helex.forge.xroad.kirst.rta;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.util.List;
import org.helex.forge.xroad.xml.XRoadXml;
import org.junit.jupiter.api.Test;

/** IXE.11 BT-06 — round-trip fidelity of the KIRST RTA submission wire against a WSDL-shaped fixture. */
class RtaSaatmineRoundTripTest {

    private static String fixture() throws Exception {
        try (var in = RtaSaatmineRoundTripTest.class.getResourceAsStream("/kirst/rta-saatmine-response.xml")) {
            assertThat(in).as("fixture present").isNotNull();
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    @Test
    void bindsPricedResponseFromWire() throws Exception {
        RtaSaatmineResponse r = XRoadXml.mapper().readValue(fixture(), RtaSaatmineResponse.class);

        assertThat(r.results()).hasSize(1);
        RtaDokVastus dok = r.results().get(0);
        assertThat(dok.arveJrk()).isEqualTo(1);
        assertThat(dok.arveHkId()).isEqualTo("HK-99001234");
        assertThat(dok.arveStaatus()).isEqualTo("00");
        assertThat(dok.accepted()).isTrue(); // only an info message

        RtaVastus v = dok.raviarveVastus();
        assertThat(v.drg().drgKood()).isEqualTo("F60A");
        assertThat(v.drg().drgErand()).isEqualTo("JA");
        assertThat(v.drg().drgOsakaal()).isEqualByComparingTo("0.8421");
        assertThat(v.arveSummad().arveSumma()).isEqualByComparingTo("980.50"); // accepted amount
        assertThat(v.arveSummad().ylikallis()).isFalse();
        assertThat(v.arveTeenused().item()).hasSize(1);
        assertThat(v.arveTeenused().item().get(0).teenusMaksumus()).isEqualByComparingTo("480.50");
    }

    @Test
    void marshalsSubmissionRequestWithWrapper() throws Exception {
        Rta invoice = new Rta(
                1,
                "INV-1",
                "RA",
                "1",
                null,
                null,
                null,
                "E300",
                "0784",
                LocalDate.of(2026, 2, 1),
                LocalDate.of(2026, 2, 3),
                null,
                "3",
                "1",
                new RtaArst("D12345", null, "E300", null, null, null),
                null,
                null,
                null,
                null,
                new RtaPatsient("38001010000", null, null, null, "M", null),
                new Rta.Diagnoosid(List.of(new RtaDiagnoos("P", "J06.9", null))),
                new Rta.Teenused(List.of(new RtaTeenus(
                        1,
                        "7A",
                        LocalDate.of(2026, 2, 2),
                        null,
                        new BigDecimal("1.0"),
                        null,
                        new BigDecimal("1.0"),
                        new RtaTeenus.Osutaja("D12345"),
                        null))),
                null);
        String xml = XRoadXml.mapper().writeValueAsString(RtaSaatmineRequest.of(true, List.of(invoice)));

        assertThat(xml).contains("rta_saatmine").contains("<request>").contains("<testimine>true</testimine>");
        assertThat(xml).contains("<arveNumber>INV-1</arveNumber>").contains("<diagnoos>J06.9</diagnoos>");
        assertThat(xml).contains("<teenusKogus>1.0</teenusKogus>"); // required service-line quantity
        assertThat(xml).contains("<arstiKood>D12345</arstiKood>"); // teenusOsutaja nested code
    }
}
