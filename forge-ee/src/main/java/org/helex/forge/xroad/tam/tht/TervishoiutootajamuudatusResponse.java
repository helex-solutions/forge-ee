package org.helex.forge.xroad.tam.tht;

import java.time.LocalDate;
import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/** {@code tervishoiutootajamuudatus} response — the changed health-care workers, each as a full record. */
@JacksonXmlRootElement(localName = "tervishoiutootajamuudatusResponse", namespace = "http://tam.x-road.eu/")
public record TervishoiutootajamuudatusResponse(
        @JacksonXmlProperty(localName = "thtootajad") Thtootajad thtootajad) {

    /** Wrapper for {@code thtootajad/thtootaja[]}. */
    public record Thtootajad(
            @JacksonXmlProperty(localName = "thtootaja") @JacksonXmlElementWrapper(useWrapping = false)
            List<Thtootaja> thtootaja) {}

    /** {@code thtootajaType} — one health-care worker's register entry. */
    public record Thtootaja(
            @JacksonXmlProperty(localName = "isikukood") String isikukood,
            @JacksonXmlProperty(localName = "eesnimi") String eesnimi,
            @JacksonXmlProperty(localName = "perenimi") String perenimi,

            @JacksonXmlProperty(localName = "registrinumber")
            String registrinumber,

            @JacksonXmlProperty(localName = "alates") LocalDate alates,
            @JacksonXmlProperty(localName = "kuni") LocalDate kuni,

            @JacksonXmlProperty(localName = "thtootaja_kutse")
            String thtootajaKutse,

            @JacksonXmlProperty(localName = "erialad") Erialad erialad,
            @JacksonXmlProperty(localName = "tookohad") Tookohad tookohad,
            @JacksonXmlProperty(localName = "kontaktandmed") Kontaktandmed kontaktandmed) {}

    /** Wrapper for {@code erialad/eriala[]}. */
    public record Erialad(
            @JacksonXmlProperty(localName = "eriala") @JacksonXmlElementWrapper(useWrapping = false)
            List<Eriala> eriala) {}

    /** {@code erialaType} — a speciality code ({@code E…}) and its validity. */
    public record Eriala(
            @JacksonXmlProperty(localName = "eriala") String eriala,
            @JacksonXmlProperty(localName = "alates") LocalDate alates,
            @JacksonXmlProperty(localName = "kuni") LocalDate kuni,

            @JacksonXmlProperty(localName = "padevus") @JacksonXmlElementWrapper(useWrapping = false)
            List<Padevus> padevus) {}

    /** {@code isikErialaPadevus} — a confirmed competence period for the speciality. */
    public record Padevus(
            @JacksonXmlProperty(localName = "padevus_alates")
            LocalDate padevusAlates,

            @JacksonXmlProperty(localName = "padevus_kuni") LocalDate padevusKuni) {}

    /** Wrapper for {@code tookohad/tookoht[]}. */
    public record Tookohad(
            @JacksonXmlProperty(localName = "tookoht") @JacksonXmlElementWrapper(useWrapping = false)
            List<Tookoht> tookoht) {}

    /** {@code tookohtType} — a workplace: the provider's business-register code and the period. */
    public record Tookoht(
            @JacksonXmlProperty(localName = "thtosutaja_kood")
            String thtosutajaKood,

            @JacksonXmlProperty(localName = "alates") LocalDate alates,
            @JacksonXmlProperty(localName = "kuni") LocalDate kuni,
            @JacksonXmlProperty(localName = "positsioon") String positsioon) {}

    /** {@code kontaktAndmedType}. */
    public record Kontaktandmed(
            @JacksonXmlProperty(localName = "telefon") String telefon,
            @JacksonXmlProperty(localName = "e-mail") String email,
            @JacksonXmlProperty(localName = "aadress") String aadress) {}
}
