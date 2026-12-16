package org.helex.forge.xroad.ravimiregister;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.util.List;
import org.helex.forge.xroad.ravimiregister.atc.AtcClassifier;
import org.helex.forge.xroad.ravimiregister.atc.AtcMessages;
import org.helex.forge.xroad.ravimiregister.compensation.Compensation;
import org.helex.forge.xroad.ravimiregister.compensation.CompensationMessages;
import org.helex.forge.xroad.ravimiregister.packages.MedicationPackage;
import org.helex.forge.xroad.ravimiregister.packages.PackageMessages;
import org.helex.forge.xroad.ravimiregister.vaccine.VaccineMessages;
import org.helex.forge.xroad.xml.XRoadXml;
import org.junit.jupiter.api.Test;

/**
 * Round-trip fidelity of the ravimiregister wire records against WSDL-shaped fixtures: responses
 * bind field-by-field (structured XML, not delimited strings), and requests marshal to the
 * operation element with the producer namespace on the root only (unqualified children).
 */
class RavimiregisterWireRoundTripTest {

    private static String fixture(String name) throws Exception {
        try (var in = RavimiregisterWireRoundTripTest.class.getResourceAsStream("/ravimiregister/" + name)) {
            assertThat(in).as("fixture %s present", name).isNotNull();
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    // --- Response binding ---------------------------------------------------------------------

    @Test
    void bindsAtcDetails() throws Exception {
        AtcMessages.DetailsResponse r =
                XRoadXml.mapper().readValue(fixture("atc-details-response.xml"), AtcMessages.DetailsResponse.class);

        assertThat(r.items()).hasSize(1);
        AtcClassifier atc = r.items().get(0);
        assertThat(atc.kood()).isEqualTo("C09AA05");
        assertThat(atc.nimiEesti()).isEqualTo("ramipriil");
        assertThat(atc.nimiInglise()).isEqualTo("ramipril");
        assertThat(atc.nimiLadina()).isEqualTo("ramiprilum");
        assertThat(atc.ingredients()).hasSize(1);
        assertThat(atc.ingredients().get(0).toimeaineId()).isEqualTo(11702L);
        assertThat(atc.ingredients().get(0).jarjekorraNr()).isEqualTo(1);
    }

    @Test
    void bindsPackageDetailsIncludingV4Fields() throws Exception {
        PackageMessages.DetailsResponse r = XRoadXml.mapper()
                .readValue(fixture("package-details-response.xml"), PackageMessages.DetailsResponse.class);

        assertThat(r.items()).hasSize(2);

        MedicationPackage p = r.items().get(0);
        assertThat(p.kood()).isEqualTo("1234567");
        assertThat(p.ravimikaartId()).isEqualTo(98765L);
        assertThat(p.nimetus()).isEqualTo("Tritace 5 mg tabletid N30");
        assertThat(p.atcCodes()).extracting(MedicationPackage.AtcCode::kood).containsExactly("C09AA05");
        assertThat(p.ravimvorm().koodInglise()).isEqualTo("TAB");
        assertThat(p.valjastRetseptiga()).isTrue();
        assertThat(p.pakendiLiik()).isEqualTo("MyygiloagaRavim");
        assertThat(p.myygiloaHoidja()).isEqualTo("Sanofi-Aventis Estonia OU");
        assertThat(p.viimatiSisseToodud()).isEqualTo(LocalDate.of(2026, 5, 14)); // dateTime -> date
        assertThat(p.pohitoimeaineKogus()).isEqualByComparingTo("5");
        assertThat(p.pohitoimeaineKogusYhikEt()).isEqualTo("mg");
        // ingredient strength line
        assertThat(p.ingredients()).hasSize(1);
        MedicationPackage.Ingredient ing = p.ingredients().get(0);
        assertThat(ing.toimeaineId()).isEqualTo(11702L);
        assertThat(ing.toimeaineYhikus()).isEqualByComparingTo("5");
        assertThat(ing.toimeaineYhikusYhik()).isEqualTo("mg");
        // packaging + routes
        assertThat(p.contents()).hasSize(1);
        assertThat(p.contents().get(0).tykkideArv()).isEqualByComparingTo("30");
        assertThat(p.routes()).extracting(MedicationPackage.Route::nimiEesti).containsExactly("suukaudne");
        assertThat(p.immunisationDiseases()).isEmpty();

        // Second package carries immunisation diseases (v4 field, drives MEDS immunisation)
        MedicationPackage vaccine = r.items().get(1);
        assertThat(vaccine.atcCodes())
                .extracting(MedicationPackage.AtcCode::kood)
                .containsExactly("J07CA09");
        assertThat(vaccine.immunisationDiseases())
                .extracting(MedicationPackage.ImmunisationDisease::kood)
                .containsExactly("DIP", "TET");
    }

    @Test
    void bindsCompensationDetailsWithEmptyEndDate() throws Exception {
        CompensationMessages.DetailsResponse r = XRoadXml.mapper()
                .readValue(fixture("compensation-details-response.xml"), CompensationMessages.DetailsResponse.class);

        assertThat(r.items()).hasSize(1);
        Compensation c = r.items().get(0);
        assertThat(c.id()).isEqualTo(5001L);
        assertThat(c.pakendiKood()).isEqualTo("1234567");
        assertThat(c.protsent()).isEqualByComparingTo("75");
        assertThat(c.kehtibAlates()).isEqualTo(LocalDate.of(2026, 1, 1));
        assertThat(c.kehtibKuni()).isNull(); // 0000-00-00 -> null
        assertThat(c.haigus()).isEqualTo(4210L);
        assertThat(c.esmane()).isTrue();
        assertThat(c.specialities()).extracting(Compensation.Speciality::kood).containsExactly("E300");
    }

    @Test
    void bindsVaccineDoses() throws Exception {
        VaccineMessages.Response r =
                XRoadXml.mapper().readValue(fixture("vaccine-response.xml"), VaccineMessages.Response.class);

        assertThat(r.items()).hasSize(1);
        assertThat(r.items().get(0).kood()).isEqualTo("7654321");
        assertThat(r.items().get(0).atc()).isEqualTo("J07CA09");
        assertThat(r.items().get(0).pohitoimeaineKogus()).isEqualByComparingTo("0.5");
    }

    // --- Request marshalling ------------------------------------------------------------------

    @Test
    void marshalsChangesRequestWithDateFilter() throws Exception {
        String xml = XRoadXml.mapper().writeValueAsString(AtcMessages.ChangesRequest.since(LocalDate.of(2026, 1, 1)));
        // Root carries the producer namespace; children are unqualified (schema elementFormDefault
        // is "unqualified"), so Jackson stamps the child with xmlns="".
        assertThat(xml)
                .contains("<ATCKlassifikaatorid xmlns=\"http://ravimiregister.x-road.eu\">")
                .contains("<keha xmlns=\"\">")
                .contains("<kuupaev>2026-01-01</kuupaev>");
    }

    @Test
    void marshalsHumanPackageChangesRequest() throws Exception {
        String xml =
                XRoadXml.mapper().writeValueAsString(PackageMessages.ChangesRequest.human(LocalDate.of(2026, 1, 1)));
        assertThat(xml)
                .contains("pakendid")
                .contains("<ravimiLiik>inim</ravimiLiik>")
                .contains("<retseptinoueLiik>kxik</retseptinoueLiik>")
                .contains("<kuupaev>2026-01-01</kuupaev>");
    }

    @Test
    void marshalsByIdArrayRequestWithItemBatch() throws Exception {
        String xml = XRoadXml.mapper().writeValueAsString(PackageMessages.DetailsRequest.of(List.of("111", "222")));
        assertThat(xml)
                .contains("pakendidByIDArray")
                .contains("<Item>111</Item>")
                .contains("<Item>222</Item>");
    }
}
