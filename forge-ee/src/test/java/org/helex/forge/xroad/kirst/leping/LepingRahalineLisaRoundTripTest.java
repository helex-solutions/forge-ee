package org.helex.forge.xroad.kirst.leping;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;
import org.helex.forge.xroad.xml.XRoadXml;
import org.junit.jupiter.api.Test;

/** ACC.12 phase-3 — round-trip fidelity of the KIRST contract-annex wire against a WSDL-shaped fixture. */
class LepingRahalineLisaRoundTripTest {

    private static String fixture() throws Exception {
        try (var in =
                LepingRahalineLisaRoundTripTest.class.getResourceAsStream("/kirst/leping-rahaline-lisa-response.xml")) {
            assertThat(in).as("fixture present").isNotNull();
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    @Test
    void bindsAnnexDetailFromWire() throws Exception {
        RahalineLisaDetailResponse r = XRoadXml.mapper().readValue(fixture(), RahalineLisaDetailResponse.class);

        assertThat(r.rows()).hasSize(2);

        RahalineLisaRida row = r.rows().get(0);
        assertThat(row.reaId()).isEqualTo("1001");
        assertThat(row.ylemineId()).isEqualTo("0");
        assertThat(row.eriala().kood()).isEqualTo("E300");
        assertThat(row.eriala().nimi()).isEqualTo("Sisehaigused");
        assertThat(row.teenusKoht().kood()).isEqualTo("0784");
        assertThat(row.rjArv()).isEqualTo(120);
        assertThat(row.summa()).isEqualByComparingTo("84000.00");
        assertThat(row.rjkm()).isEqualByComparingTo("700.00");
        assertThat(row.rjProtsent1Pa()).isEqualByComparingTo("50.0");
        assertThat(row.valuuta()).isEqualTo("EUR");
        assertThat(row.tegelik().rjArv()).isEqualTo(58);
        assertThat(row.tegelik().summa()).isEqualByComparingTo("40600.00");
        assertThat(row.tegelikAasta().rjArv()).isEqualTo(115);

        // child row references its parent via ylemineId; its optional tegelikAasta is absent
        RahalineLisaRida child = r.rows().get(1);
        assertThat(child.reaId()).isEqualTo("1002");
        assertThat(child.ylemineId()).isEqualTo("1001");
        assertThat(child.tegelikAasta()).isNull();

        assertThat(r.response().vead().hasError()).isFalse(); // only an info message
    }

    @Test
    void marshalsAnnexDetailRequestWithWrapper() throws Exception {
        String xml = XRoadXml.mapper().writeValueAsString(RahalineLisaDetailRequest.of("3", 2026, "1", "L01"));

        assertThat(xml)
                .contains("leping_rahaline_lisa")
                .contains("<request>")
                .contains("<lepinguLiik>3</lepinguLiik>")
                .contains("<aasta>2026</aasta>")
                .contains("<poolaasta>1</poolaasta>")
                .contains("<versioon>L01</versioon>");
    }

    @Test
    void marshalsContractQueryRequestWithWrapper() throws Exception {
        String xml = XRoadXml.mapper().writeValueAsString(LepingudRequest.of(2026, "L-42", "L01"));

        assertThat(xml)
                .contains("leping")
                .contains("<request>")
                .contains("<aasta>2026</aasta>")
                .contains("<lepinguNr>L-42</lepinguNr>")
                .contains("<versioon>L01</versioon>");
    }
}
