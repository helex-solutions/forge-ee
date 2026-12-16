package org.helex.forge.xroad.kirst.rta;

import java.math.BigDecimal;
import java.time.LocalDate;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rtaTeenusDetailType} — one priced service line on a detail invoice: the coded service plus
 * its name, quantity, coefficients, cost, performing doctor, DRG weight ({@code osakaal}) and dental
 * detail. Response-path (no namespace); the {@code <xsd:all>} content model is order-insensitive.
 */
public record RtaTeenusDetail(
        @JacksonXmlProperty(localName = "teenusJrk") Integer teenusJrk,
        @JacksonXmlProperty(localName = "teenusTunnus") String teenusTunnus,
        @JacksonXmlProperty(localName = "teenusGrupp") String teenusGrupp,
        @JacksonXmlProperty(localName = "teenusKp") LocalDate teenusKp,
        @JacksonXmlProperty(localName = "teenusKellaaeg") String teenusKellaaeg,
        @JacksonXmlProperty(localName = "teenusKood") String teenusKood,
        @JacksonXmlProperty(localName = "teenusKoodNimi") String teenusKoodNimi,
        @JacksonXmlProperty(localName = "teenusKogus") BigDecimal teenusKogus,
        @JacksonXmlProperty(localName = "teenusPiirhind") BigDecimal teenusPiirhind,
        @JacksonXmlProperty(localName = "teenusKoefVaartus") BigDecimal teenusKoefVaartus,

        @JacksonXmlProperty(localName = "teenusKoef2Vaartus")
        BigDecimal teenusKoef2Vaartus,

        @JacksonXmlProperty(localName = "teenusMaksumus") BigDecimal teenusMaksumus,
        @JacksonXmlProperty(localName = "teenusOsutaja") Osutaja teenusOsutaja,
        @JacksonXmlProperty(localName = "osakaal") BigDecimal osakaal,
        @JacksonXmlProperty(localName = "emo") Boolean emo,
        @JacksonXmlProperty(localName = "nullRida") Boolean nullRida,
        @JacksonXmlProperty(localName = "hambaravi") RtaHambaravi hambaravi) {

    /** The medical professional who performed the service — code plus (optional) name. */
    public record Osutaja(
            @JacksonXmlProperty(localName = "arstiKood") String arstiKood,
            @JacksonXmlProperty(localName = "arstiNimi") String arstiNimi) {}
}
