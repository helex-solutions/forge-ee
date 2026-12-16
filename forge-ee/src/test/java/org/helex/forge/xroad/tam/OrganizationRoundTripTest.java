package org.helex.forge.xroad.tam;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import org.helex.forge.xroad.tam.tto16.Tto16KehtivusResponse;
import org.helex.forge.xroad.tam.tto17.Tto17LoamuudatusRequest;
import org.helex.forge.xroad.tam.tto17.Tto17LoamuudatusResponse;
import org.helex.forge.xroad.xml.XRoadXml;
import org.junit.jupiter.api.Test;

class OrganizationRoundTripTest {

    private static String fixture() throws Exception {
        try (var in = OrganizationRoundTripTest.class.getResourceAsStream("/tam/tto16kehtivus-response.xml")) {
            assertThat(in).as("fixture present").isNotNull();
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    @Test
    void bindsTto16KehtivusResponseFromWire() throws Exception {
        Tto16KehtivusResponse r = XRoadXml.mapper().readValue(fixture(), Tto16KehtivusResponse.class);

        assertThat(r.kood()).isEqualTo("10121041");
        assertThat(r.nimi()).isEqualTo("AS Test Medical");
        assertThat(r.ariregistrisAktiivne()).isTrue();
        assertThat(r.tto()).isTrue();
        assertThat(r.ttoEriarstiabi()).isTrue();
        assertThat(r.ttoOendusabi()).isFalse();
        assertThat(r.ttoYldarstiabi()).isTrue();
        assertThat(r.haiglaLiik()).isEqualTo("kesk");
        assertThat(r.kohad().koht()).hasSize(2);
        assertThat(r.kohad().koht().get(0).tekst()).isEqualTo("Tartu, Riia 1");
        assertThat(r.kohad().koht().get(1).kood()).isEqualTo("P002");
    }

    @Test
    void bindsTto17LoamuudatusResponseFromWire() throws Exception {
        String xml = """
                <tto17loamuudatusResponse xmlns="http://tam.x-road.eu/">
                  <asutused>
                    <item>10121041</item>
                    <item>10334455</item>
                  </asutused>
                </tto17loamuudatusResponse>
                """;
        Tto17LoamuudatusResponse r = XRoadXml.mapper().readValue(xml, Tto17LoamuudatusResponse.class);
        assertThat(r.asutused().item()).containsExactly("10121041", "10334455");
    }

    @Test
    void serialisesTto17RequestPeriod() throws Exception {
        String xml = XRoadXml.mapper()
                .writeValueAsString(
                        Tto17LoamuudatusRequest.forPeriod(LocalDate.of(2026, 1, 1), LocalDate.of(2026, 6, 30)));
        assertThat(xml).contains("2026-01-01").contains("2026-06-30").contains("tto17loamuudatus");
    }
}
