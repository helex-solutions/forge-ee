package org.helex.forge.xroad.rr.guardianship;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import org.helex.forge.xroad.xml.XRoadXml;
import org.junit.jupiter.api.Test;

class GuardianshipRoundTripTest {

    private static String fixture() throws Exception {
        try (var in = GuardianshipRoundTripTest.class.getResourceAsStream("/rr/guardianship-response.xml")) {
            assertThat(in).as("fixture present").isNotNull();
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    @Test
    void bindsGuardianshipResponseFromWire() throws Exception {
        GuardianshipResponse r = XRoadXml.mapper().readValue(fixture(), GuardianshipResponse.class);

        assertThat(r.response().ok()).isTrue();
        assertThat(r.response().seosed()).hasSize(2);

        GuardianshipResponse.Seos parent = r.response().seosed().get(0);
        assertThat(parent.isikukood()).isEqualTo("47102030045");
        assertThat(parent.roll()).isEqualTo("vanem");
        assertThat(parent.suund()).isEqualTo("isikWard");
        assertThat(parent.kehtivAlates()).isEqualTo(LocalDate.of(2015, 6, 15));
        // 0000-00-00 (open-ended) → null
        assertThat(parent.kehtivKuni()).isNull();

        GuardianshipResponse.Seos guardian = r.response().seosed().get(1);
        assertThat(guardian.roll()).isEqualTo("eestkostja");
        assertThat(guardian.kehtivKuni()).isEqualTo(LocalDate.of(2030, 12, 31));
    }

    @Test
    void serialisesRequestWithWrapperAndPrefixedFields() throws Exception {
        String xml =
                XRoadXml.mapper().writeValueAsString(GuardianshipRequest.of("30001010004", LocalDate.of(2026, 6, 20)));
        assertThat(xml).contains("RRsicSeosed").contains("<request");
        assertThat(xml).contains("<cisikukood>30001010004</cisikukood>");
        assertThat(xml).contains("<ckuupaev>2026-06-20</ckuupaev>");
    }
}
