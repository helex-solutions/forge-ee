package org.helex.forge.xroad.tam.tto18;

import java.time.LocalDate;
import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/** {@code tto18teenusepakkujad} response — one row per licensed service at one service place. */
@JacksonXmlRootElement(localName = "tto18teenusepakkujadResponse", namespace = "http://tam.x-road.eu/")
public record Tto18TeenusepakkujadResponse(
        @JacksonXmlProperty(localName = "teenusepakkujad") Teenusepakkujad teenusepakkujad) {

    /** Wrapper for the rows ({@code teenusepakkujad/teenusepakkuja[]}); absent when nothing matched. */
    public record Teenusepakkujad(
            @JacksonXmlProperty(localName = "teenusepakkuja") @JacksonXmlElementWrapper(useWrapping = false)
            List<Teenusepakkuja> teenusepakkuja) {}

    /** {@code tto18teenusepakkuja} — a service, its licence and the place it is offered at. */
    public record Teenusepakkuja(
            @JacksonXmlProperty(localName = "teenus_nimi") String teenusNimi,
            @JacksonXmlProperty(localName = "teenus_kood") String teenusKood,
            @JacksonXmlProperty(localName = "asutus_nimi") String asutusNimi,
            @JacksonXmlProperty(localName = "asutus_kood") String asutusKood,
            @JacksonXmlProperty(localName = "luba_kood") String lubaKood,
            @JacksonXmlProperty(localName = "luba_alates") LocalDate lubaAlates,
            @JacksonXmlProperty(localName = "luba_kuni") LocalDate lubaKuni,
            @JacksonXmlProperty(localName = "loaliik_nimi") String loaliikNimi,
            @JacksonXmlProperty(localName = "loaliik_kood") String loaliikKood,

            @JacksonXmlProperty(localName = "haiglaliik_nimi")
            String haiglaliikNimi,

            @JacksonXmlProperty(localName = "aadress_tekst") String aadressTekst,
            @JacksonXmlProperty(localName = "aadress_id") String aadressId,
            @JacksonXmlProperty(localName = "aadress_kood") String aadressKood,
            @JacksonXmlProperty(localName = "aadress_kov") String aadressKov,
            @JacksonXmlProperty(localName = "teenus_alates") LocalDate teenusAlates,
            @JacksonXmlProperty(localName = "teenus_kuni") LocalDate teenusKuni) {}
}
