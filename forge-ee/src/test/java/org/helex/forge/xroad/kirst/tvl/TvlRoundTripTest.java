package org.helex.forge.xroad.kirst.tvl;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import org.helex.forge.xroad.kirst.common.IsikLiht;
import org.helex.forge.xroad.kirst.common.JurIsikLiht;
import org.helex.forge.xroad.xml.XRoadXml;
import org.junit.jupiter.api.Test;

/**
 * Round-trip fidelity of the generated KIRST incapacity-certificate wire.
 *
 * <p>Order is asserted with {@code indexOf}, not {@code contains}. {@code tvlArstilt2Type} is an
 * {@code xsd:sequence}: the register rejects a reordered body, and a {@code contains} assertion is
 * satisfied by a document in any order at all — so it would pass on exactly the document KIRST
 * refuses. The sibling rta/leping tests assert presence only and cannot catch a reordering.
 *
 * <p>These records are generated from the ixe IG's logical models rather than hand-written, so the
 * test is also what holds the generated shape to the schema. Three of the elements it reads —
 * {@code leheLopetamiseOtsus}, {@code tooOnnetuseAeg} and {@code synnituseAeg} — are declared by
 * {@code tvlArst2Type} and have never been read by the hand-written parser in ixe.
 */
class TvlRoundTripTest {

    private static String fixture() throws Exception {
        try (var in = TvlRoundTripTest.class.getResourceAsStream("/kirst/tvl-loetelu-arst2-response.xml")) {
            assertThat(in).as("fixture present").isNotNull();
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    @Test
    void bindsTheDoctorsCertificateViewFromWire() throws Exception {
        TvlLoeteluArst2Response r = XRoadXml.mapper().readValue(fixture(), TvlLoeteluArst2Response.class);

        assertThat(r.request().idCode()).isEqualTo("38001010000");
        assertThat(r.response().tvlid().item()).hasSize(1);

        TvlArst2 tvl = r.response().tvlid().item().get(0);
        assertThat(tvl.tvlId()).isEqualTo("900123");
        assertThat(tvl.tvlNumber()).isEqualTo("TVL-2026-0001");
        assertThat(tvl.tvPeriood().alates()).isEqualTo(LocalDate.of(2026, 2, 2));
        assertThat(tvl.tvPeriood().kuni()).isEqualTo(LocalDate.of(2026, 2, 13));
        assertThat(tvl.diagnoos()).isEqualTo("J06.9");

        // Routed onto the hand-written common types rather than duplicated into tvl/.
        IsikLiht person = tvl.tvlIsik();
        assertThat(person.isikukood()).isEqualTo("38001010000");
        assertThat(person.perenimi()).isEqualTo("Tamm");
        JurIsikLiht employer = tvl.tto();
        assertThat(employer.kood()).isEqualTo("10000001");
        assertThat(employer.nimi()).isEqualTo("Tallinna Perearstikeskus");

        // Elements the hand-written ixe parser does not read.
        assertThat(tvl.leheLopetamiseOtsus().otsusKood()).isEqualTo("1");
        assertThat(tvl.tooOnnetuseAeg()).isEqualTo(LocalDate.of(2026, 2, 1));
        assertThat(tvl.synnituseAeg()).isEqualTo(LocalDate.of(2026, 2, 1));

        // tvlKergemTooArst2Type — the only kergemToo variant in the schema carrying a day count.
        assertThat(tvl.kergemToo().tingimused()).isEqualTo("Kergem too neli tundi paevas");
        assertThat(tvl.kergemToo().paevadeArv()).isEqualTo(10);

        assertThat(tvl.raviEiramine().aeg()).isEqualTo(LocalDate.of(2026, 2, 10));
    }

    /** A registration the doctor sends: every element present, in the schema's sequence. */
    private static TvlRegistreerimineRequest registration() {
        TvlArstilt2 tvl = new TvlArstilt2(
                "TVL-2026-0001",
                new TvlArstilt2.Arst("D12345", "+3725000000", "E300"),
                "H",
                "1",
                "900100",
                new TvlArstilt2.TvPeriood(LocalDate.of(2026, 2, 2), LocalDate.of(2026, 2, 13)),
                new TvlArstilt2.TvlIsik("38001010000"),
                new HooldatavIsikLiht("61202020000", "Tamm", "Liis", LocalDate.of(2012, 2, 2)),
                "J06.9",
                new TvlRaviEiramine2(LocalDate.of(2026, 2, 10), "Ravirezhiimi eiramine"),
                new TvlKergemTooArst("Kergem too neli tundi paevas"),
                Boolean.TRUE);
        return new TvlRegistreerimineRequest(new TvlRegistreerimineRequest.Request(Boolean.FALSE, tvl));
    }

    @Test
    void marshalsARegistrationInSchemaElementOrder() throws Exception {
        String xml = XRoadXml.mapper().writeValueAsString(registration());

        assertThat(xml).contains("tvl_registreerimine");
        assertThat(xml).contains("38001010000").contains("J06.9");

        // tvlArstilt2Type's xsd:sequence, in order. Each element must appear after the one before
        // it; an element missing from the document gives indexOf -1 and fails the same comparison.
        int[] positions = {
            xml.indexOf("<tvlNumber>"),
            xml.indexOf("<arst>"),
            xml.indexOf("<tvlLiik>"),
            xml.indexOf("<tvPohjus>"),
            xml.indexOf("<esmaseTvlId>"),
            xml.indexOf("<tvPeriood>"),
            xml.indexOf("<tvlIsik>"),
            xml.indexOf("<hooldatavIsik>"),
            xml.indexOf("<diagnoos>"),
            xml.indexOf("<raviEiramine>"),
            xml.indexOf("<kergemToo>"),
            xml.indexOf("<lehtLopetatud>"),
        };
        assertThat(positions[0]).as("first element of the sequence is present").isGreaterThan(0);
        for (int i = 1; i < positions.length; i++) {
            assertThat(positions[i])
                    .as("element %d of tvlArstilt2Type's sequence follows element %d", i, i - 1)
                    .isGreaterThan(positions[i - 1]);
        }
    }

    /** The nested sequence too: a reordered tvPeriood is as invalid as a reordered body. */
    @Test
    void marshalsNestedSequencesInOrder() throws Exception {
        String xml = XRoadXml.mapper().writeValueAsString(registration());
        assertThat(xml.indexOf("<alates>")).isGreaterThan(0);
        assertThat(xml.indexOf("<kuni>")).isGreaterThan(xml.indexOf("<alates>"));
        assertThat(xml.indexOf("<perenimi>")).isGreaterThan(0);
        assertThat(xml.indexOf("<eesnimi>")).isGreaterThan(xml.indexOf("<perenimi>"));
    }
}
