package org.helex.forge.xroad.kirst.rta;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import org.helex.forge.xroad.xml.XRoadXml;
import org.junit.jupiter.api.Test;

/**
 * IXE.11 — round-trip fidelity of the KIRST patient treatment-cost history ({@code ravi_maksumus})
 * wire against a WSDL-shaped fixture, plus request marshalling with the namespace-strict
 * {@code <request>} wrapper.
 */
class RaviMaksumusRoundTripTest {

    private static String fixture(String name) throws Exception {
        try (var in = RaviMaksumusRoundTripTest.class.getResourceAsStream("/kirst/" + name)) {
            assertThat(in).as("fixture " + name + " present").isNotNull();
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    @Test
    void bindsMaksumusResponse() throws Exception {
        RaviMaksumusResponse r =
                XRoadXml.mapper().readValue(fixture("ravi-maksumus-response.xml"), RaviMaksumusResponse.class);

        assertThat(r.invoices()).hasSize(1);
        RaviMaksumusArve a = r.invoices().get(0);
        assertThat(a.arveHkId()).isEqualTo("HK-99001234");
        assertThat(a.raviarveNumber()).isEqualTo("INV-2026-000042");
        assertThat(a.arveAlustamiseKuupaev()).isEqualTo(LocalDate.of(2026, 2, 1));
        assertThat(a.arveEsitamiseKuupaev()).isEqualTo(LocalDate.of(2026, 2, 10));
        assertThat(a.arst().arstiKood()).isEqualTo("D12345");
        assertThat(a.tto().kood()).isEqualTo("10000000");
        assertThat(a.arveSumma()).isEqualByComparingTo("980.50");
        assertThat(a.eriala()).isEqualTo("E300");

        assertThat(a.diagnoses()).hasSize(1);
        assertThat(a.diagnoses().get(0).diagnoos()).isEqualTo("J06.9");
        assertThat(a.drg().drgKood()).isEqualTo("F60A");
        assertThat(a.drg().drgMaksumus()).isEqualByComparingTo("480.50");

        assertThat(a.services()).hasSize(1);
        RtaTeenusDetail t = a.services().get(0);
        assertThat(t.teenusKood()).isEqualTo("7A");
        assertThat(t.teenusMaksumus()).isEqualByComparingTo("480.50");
        assertThat(t.teenusOsutaja().arstiKood()).isEqualTo("D12345");
    }

    @Test
    void marshalsMaksumusRequestWithWrapper() throws Exception {
        RaviMaksumusRequest req =
                RaviMaksumusRequest.of("38001010000", LocalDate.of(2026, 1, 1), LocalDate.of(2026, 3, 31));

        String xml = XRoadXml.mapper().writeValueAsString(req);

        assertThat(xml).contains("<ravi_maksumus xmlns=\"http://kirst.x-road.eu\">");
        assertThat(xml).contains("<request>");
        assertThat(xml).contains("<isikukood>38001010000</isikukood>");
        assertThat(xml).contains("<arveAlustamineAlates>2026-01-01</arveAlustamineAlates>");
    }
}
