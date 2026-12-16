package org.helex.forge.xroad.tam.tvi02;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.util.List;
import org.helex.forge.xroad.tam.tvi02.Tvi02DetailResponse.Oskus;
import org.helex.forge.xroad.xml.XRoadXml;
import org.junit.jupiter.api.Test;

class Tvi02DetailRoundTripTest {

    private static String fixture() throws Exception {
        try (var in = Tvi02DetailRoundTripTest.class.getResourceAsStream("/tam/tvi02detail-response.xml")) {
            assertThat(in).as("fixture present").isNotNull();
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    @Test
    void bindsTvi02DetailResponseFromWire() throws Exception {
        Tvi02DetailResponse r = XRoadXml.mapper().readValue(fixture(), Tvi02DetailResponse.class);

        assertThat(r.tulemus().ok()).isTrue();
        assertThat(r.tulemus().arv()).isEqualTo(1L);

        var p = r.isik().pohiandmed();
        assertThat(p.eesnimi()).isEqualTo("Mari");
        assertThat(p.perenimi()).isEqualTo("Maasikas");
        assertThat(p.identifitseerimiskoodid().get(0).kood().get(0).sisu()).isEqualTo("37605030299");

        List<Oskus> oskused = r.isik().oskused().oskus();
        assertThat(oskused).hasSize(2);

        Oskus kutse = oskused.get(0);
        assertThat(kutse.isKutse()).isTrue();
        assertThat(kutse.kood()).isEqualTo("K11");
        assertThat(kutse.registrikood()).isEqualTo("D90020");
        assertThat(kutse.alates()).isEqualTo(LocalDate.of(2009, 8, 14));
        assertThat(kutse.kuni()).isNull(); // absent optional date stays null

        Oskus eriala = oskused.get(1);
        assertThat(eriala.isKutse()).isFalse();
        assertThat(eriala.kood()).isEqualTo("E420");

        var toosuhe = r.isik().tootamised().toosuhe();
        assertThat(toosuhe).hasSize(1);
        assertThat(toosuhe.get(0).registrikood()).isEqualTo("10121041");
        assertThat(toosuhe.get(0).toosuhteAlgus()).isEqualTo(LocalDate.of(2009, 11, 24));
    }
}
