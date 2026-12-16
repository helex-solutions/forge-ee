package org.helex.forge.xroad.tam;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.util.List;
import org.helex.forge.xroad.tam.tht.TervishoiutootajamuudatusRequest;
import org.helex.forge.xroad.tam.tht.TervishoiutootajamuudatusResponse;
import org.helex.forge.xroad.tam.tto18.Tto18TeenusepakkujadRequest;
import org.helex.forge.xroad.tam.tto18.Tto18TeenusepakkujadResponse;
import org.helex.forge.xroad.tam.tvi01.Tvi01KoodiloendRequest;
import org.helex.forge.xroad.tam.tvi01.Tvi01KoodiloendResponse;
import org.helex.forge.xroad.tam.tvi02.Tvi02DetailRequest;
import org.helex.forge.xroad.xml.XRoadXml;
import org.junit.jupiter.api.Test;

/**
 * The request bodies the live {@code ee-test/GOV/70008799/tam} answered (2026-12-03), and its answers
 * reduced to invented values. The WSDL leaves {@code elementFormDefault} unset, so child elements are
 * unqualified: TAM silently ignores a namespace-qualified child (tto16 then answers an empty record).
 */
class TamWireShapeTest {

    private static final LocalDate FROM = LocalDate.of(2026, 11, 26);
    private static final LocalDate TO = LocalDate.of(2026, 12, 2);

    private static String xml(Object request) throws Exception {
        return XRoadXml.mapper().writeValueAsString(request);
    }

    @Test
    void tvi02FillsAutoriteet() throws Exception {
        assertThat(xml(Tvi02DetailRequest.byIsikukood("38001085718")))
                .isEqualTo("<tvi02detail xmlns=\"http://tam.x-road.eu/\"><kood xmlns=\"\"><liik>isikukood</liik>"
                        + "<autoriteet>EE</autoriteet><sisu>38001085718</sisu></kood><valjundisoov xmlns=\"\">"
                        + "<omadus><tunnus>komplekt</tunnus><vaartus>tis</vaartus></omadus><omadus>"
                        + "<tunnus>ajaloo-pikkus</tunnus><vaartus>0</vaartus></omadus></valjundisoov></tvi02detail>");
    }

    @Test
    void tvi01WritesGroupsAndChangeWindow() throws Exception {
        assertThat(xml(Tvi01KoodiloendRequest.inGroups(List.of("K11", "K12"), FROM, TO)))
                .isEqualTo("<tvi01koodiloend xmlns=\"http://tam.x-road.eu/\"><isikKuulubOskusgruppidesse xmlns=\"\">"
                        + "<IsikKuulubGruppi><oskusGrupid><oskusGrupp>K11</oskusGrupp><oskusGrupp>K12</oskusGrupp>"
                        + "</oskusGrupid></IsikKuulubGruppi></isikKuulubOskusgruppidesse><isikOmabMuudatust xmlns=\"\">"
                        + "<muudatusedAlates>2026-11-26</muudatusedAlates><muudatusedKuni>2026-12-02</muudatusedKuni>"
                        + "</isikOmabMuudatust></tvi01koodiloend>");
    }

    @Test
    void tvi01LeavesOutAbsentParts() throws Exception {
        assertThat(xml(Tvi01KoodiloendRequest.inGroups(List.of("K11"), null, null)))
                .isEqualTo("<tvi01koodiloend xmlns=\"http://tam.x-road.eu/\"><isikKuulubOskusgruppidesse xmlns=\"\">"
                        + "<IsikKuulubGruppi><oskusGrupid><oskusGrupp>K11</oskusGrupp></oskusGrupid></IsikKuulubGruppi>"
                        + "</isikKuulubOskusgruppidesse></tvi01koodiloend>");
    }

    @Test
    void tto18WritesPeriodAndProvider() throws Exception {
        assertThat(xml(Tto18TeenusepakkujadRequest.forProvider("90006399", FROM, TO)))
                .isEqualTo(
                        "<tto18teenusepakkujad xmlns=\"http://tam.x-road.eu/\"><alates xmlns=\"\">2026-11-26</alates>"
                                + "<kuni xmlns=\"\">2026-12-02</kuni><tto xmlns=\"\">90006399</tto></tto18teenusepakkujad>");
        assertThat(xml(Tto18TeenusepakkujadRequest.forProvider(null, FROM, TO))).doesNotContain("<tto xmlns");
    }

    @Test
    void changeFeedWritesPeriodOnly() throws Exception {
        assertThat(xml(TervishoiutootajamuudatusRequest.forPeriod(FROM, TO)))
                .isEqualTo("<tervishoiutootajamuudatus xmlns=\"http://tam.x-road.eu/\">"
                        + "<muudatused_alates xmlns=\"\">2026-11-26</muudatused_alates>"
                        + "<muudatused_kuni xmlns=\"\">2026-12-02</muudatused_kuni></tervishoiutootajamuudatus>");
    }

    @Test
    void bindsTvi01Answer() throws Exception {
        String wire = "<ns3:tvi01koodiloendResponse xmlns:ns3=\"http://tam.x-road.eu/\"><tulemus><veakood>0</veakood>"
                + "<veatekst>Korras</veatekst><arv>2</arv></tulemus><koodid><kood><liik>isikukood.evs585</liik>"
                + "<autoriteet>EE</autoriteet><sisu>37605030299</sisu></kood><kood><liik>isikukood.evs585</liik>"
                + "<autoriteet>EE</autoriteet><sisu>48001010000</sisu></kood></koodid></ns3:tvi01koodiloendResponse>";
        Tvi01KoodiloendResponse r = XRoadXml.mapper().readValue(wire, Tvi01KoodiloendResponse.class);
        assertThat(r.tulemus().ok()).isTrue();
        assertThat(r.koodid().kood()).extracting(k -> k.sisu()).containsExactly("37605030299", "48001010000");
    }

    @Test
    void bindsTto18Answer() throws Exception {
        String wire = "<ns3:tto18teenusepakkujadResponse xmlns:ns3=\"http://tam.x-road.eu/\"><teenusepakkujad>"
                + "<teenusepakkuja><teenus_nimi>Statsionaarsed kirurgiateenused</teenus_nimi><teenus_kood>T0044</teenus_kood>"
                + "<asutus_nimi>AS Test Medical</asutus_nimi><asutus_kood>10121041</asutus_kood><luba_kood>L00001</luba_kood>"
                + "<luba_alates>2013-12-03</luba_alates><luba_kuni xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\""
                + " xsi:nil=\"true\"></luba_kuni><loaliik_nimi>Eriarstiabi teenus</loaliik_nimi><loaliik_kood>1</loaliik_kood>"
                + "<haiglaliik_nimi>Keskhaigla</haiglaliik_nimi><aadress_tekst>Tartu, Riia 1</aadress_tekst>"
                + "<aadress_id>2258308</aadress_id><aadress_kood>P001</aadress_kood><aadress_kov>0793</aadress_kov>"
                + "<teenus_alates>2014-01-01</teenus_alates></teenusepakkuja></teenusepakkujad>"
                + "</ns3:tto18teenusepakkujadResponse>";
        var rows = XRoadXml.mapper()
                .readValue(wire, Tto18TeenusepakkujadResponse.class)
                .teenusepakkujad()
                .teenusepakkuja();
        assertThat(rows).hasSize(1);
        var row = rows.get(0);
        assertThat(row.teenusKood()).isEqualTo("T0044");
        assertThat(row.asutusKood()).isEqualTo("10121041");
        assertThat(row.lubaAlates()).isEqualTo(LocalDate.of(2013, 12, 3));
        assertThat(row.lubaKuni()).isNull();
        assertThat(row.loaliikKood()).isEqualTo("1");
        assertThat(row.aadressKov()).isEqualTo("0793");
        assertThat(row.teenusKuni()).isNull();
    }

    @Test
    void bindsChangeFeedAnswer() throws Exception {
        String wire =
                "<ns3:tervishoiutootajamuudatusResponse xmlns:ns3=\"http://tam.x-road.eu/\"><thtootajad><thtootaja>"
                        + "<isikukood>37605030299</isikukood><eesnimi>Mari</eesnimi><perenimi>Maasikas</perenimi>"
                        + "<registrinumber>D00009</registrinumber><alates>2002-02-11</alates><thtootaja_kutse>Arst</thtootaja_kutse>"
                        + "<erialad><eriala><eriala>E600</eriala><alates>2002-02-11</alates></eriala><eriala><eriala>E240</eriala>"
                        + "<alates>2002-02-11</alates><kuni>2020-01-01</kuni></eriala></erialad><tookohad><tookoht>"
                        + "<thtosutaja_kood>10121041</thtosutaja_kood><alates>2021-09-30</alates></tookoht></tookohad></thtootaja>"
                        + "</thtootajad></ns3:tervishoiutootajamuudatusResponse>";
        var all = XRoadXml.mapper()
                .readValue(wire, TervishoiutootajamuudatusResponse.class)
                .thtootajad()
                .thtootaja();
        assertThat(all).hasSize(1);
        var t = all.get(0);
        assertThat(t.isikukood()).isEqualTo("37605030299");
        assertThat(t.registrinumber()).isEqualTo("D00009");
        assertThat(t.thtootajaKutse()).isEqualTo("Arst");
        assertThat(t.erialad().eriala()).extracting(e -> e.eriala()).containsExactly("E600", "E240");
        assertThat(t.erialad().eriala().get(1).kuni()).isEqualTo(LocalDate.of(2020, 1, 1));
        assertThat(t.tookohad().tookoht().get(0).thtosutajaKood()).isEqualTo("10121041");
        assertThat(t.kontaktandmed()).isNull();
    }
}
