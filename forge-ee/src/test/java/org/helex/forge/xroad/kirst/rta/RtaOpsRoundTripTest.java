package org.helex.forge.xroad.kirst.rta;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.util.List;
import org.helex.forge.xroad.xml.XRoadXml;
import org.junit.jupiter.api.Test;

/**
 * IXE.11 — round-trip fidelity of the KIRST RTA cancel ({@code rta_tyhistus}) and koondarve
 * ({@code rta_koond_arve_info}) wire against WSDL-shaped fixtures, plus request marshalling with the
 * namespace-strict {@code <request>} wrapper.
 */
class RtaOpsRoundTripTest {

    private static String fixture(String name) throws Exception {
        try (var in = RtaOpsRoundTripTest.class.getResourceAsStream("/kirst/" + name)) {
            assertThat(in).as("fixture " + name + " present").isNotNull();
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    @Test
    void bindsCancellationResponse() throws Exception {
        RtaTyhistusResponse r =
                XRoadXml.mapper().readValue(fixture("rta-tyhistus-response.xml"), RtaTyhistusResponse.class);

        assertThat(r.results()).hasSize(1);
        RtaTyhistusVastus v = r.results().get(0);
        assertThat(v.arveHkId()).isEqualTo("HK-99001234");
        assertThat(v.arveNumber()).isEqualTo("INV-2026-000042");
        assertThat(v.arveStaatus()).isEqualTo("99");
        assertThat(v.cancelled()).isTrue(); // only an info message
    }

    @Test
    void marshalsCancellationRequestWithWrapper() throws Exception {
        RtaTyhistusRequest req = RtaTyhistusRequest.of(List.of(new RtaTyhistus("HK-99001234", "TP005")));

        String xml = XRoadXml.mapper().writeValueAsString(req);

        assertThat(xml).contains("<rta_tyhistus xmlns=\"http://kirst.x-road.eu\">");
        assertThat(xml).contains("<request>");
        assertThat(xml).contains("<raviarveTyhistused>"); // WSDL request wrapper element
        assertThat(xml).contains("<arveHkId>HK-99001234</arveHkId>");
        assertThat(xml).contains("<tyhistatudPohjus>TP005</tyhistatudPohjus>");
    }

    @Test
    void bindsKoondarveInfoResponse() throws Exception {
        RtaKoondArveInfoResponse r = XRoadXml.mapper()
                .readValue(fixture("rta-koond-arve-info-response.xml"), RtaKoondArveInfoResponse.class);

        assertThat(r.koondarve()).hasSize(1);
        RtaKoondarve k = r.koondarve().get(0);
        assertThat(k.arveHkId()).isEqualTo("HK-99001234");
        assertThat(k.arveNumber()).isEqualTo("INV-2026-000042");
        assertThat(k.lepingupartner()).isEqualTo("74000091");
        assertThat(k.arveSumma()).isEqualByComparingTo("980.50");
        assertThat(k.settlements()).hasSize(2);
        assertThat(k.settlements().get(0).kaTyyp()).isEqualTo("RE");
        assertThat(k.settlements().get(0).kaNumber()).isEqualTo("RE-1001");
        assertThat(k.settlements().get(1).kaNumber()).isEqualTo("RE-1002");
    }

    @Test
    void marshalsKoondarveInfoRequestWithWrapper() throws Exception {
        RtaKoondArveInfoRequest req = RtaKoondArveInfoRequest.of(LocalDate.of(2026, 2, 1), LocalDate.of(2026, 2, 28));

        String xml = XRoadXml.mapper().writeValueAsString(req);

        assertThat(xml).contains("<rta_koond_arve_info xmlns=\"http://kirst.x-road.eu\">");
        assertThat(xml).contains("<kaAlates>2026-02-01</kaAlates>");
        assertThat(xml).contains("<kaKuni>2026-02-28</kaKuni>");
    }

    @Test
    void bindsDetailResponse() throws Exception {
        RtaDetailResponse r = XRoadXml.mapper().readValue(fixture("rta-detail-response.xml"), RtaDetailResponse.class);

        RtaDetail d = r.detail();
        assertThat(d).isNotNull();
        assertThat(d.arveHkId()).isEqualTo("HK-99001234");
        assertThat(d.arveNumber()).isEqualTo("INV-2026-000042");
        assertThat(d.arveStaatus()).isEqualTo("00");
        assertThat(d.ttoRegKood()).isEqualTo("10000000");
        assertThat(d.arveSummad().arveSumma()).isEqualByComparingTo("980.50");
        assertThat(d.lepinguKoefitsiendid().item()).hasSize(1);
        assertThat(d.lepinguKoefitsiendid().item().get(0).koefitsiendiVaartus()).isEqualByComparingTo("1.0500");
        assertThat(d.drg().drgKood()).isEqualTo("F60A");

        assertThat(d.arveDiagnoosid().item()).hasSize(1);
        RtaDiagnoosDetail dg = d.arveDiagnoosid().item().get(0);
        assertThat(dg.diagnoos()).isEqualTo("J06.9");
        assertThat(dg.diagnoosNimi()).isNotBlank();

        assertThat(d.arveTeenused().item()).hasSize(1);
        RtaTeenusDetail t = d.arveTeenused().item().get(0);
        assertThat(t.teenusTunnus()).isEqualTo("TEEN");
        assertThat(t.teenusKood()).isEqualTo("7A");
        assertThat(t.teenusKogus()).isEqualByComparingTo("1.000");
        assertThat(t.teenusMaksumus()).isEqualByComparingTo("480.50");
        assertThat(t.teenusOsutaja().arstiKood()).isEqualTo("D12345");

        assertThat(d.settlements()).hasSize(1);
        assertThat(d.settlements().get(0).kaNumber()).isEqualTo("RE-1001");
    }
}
