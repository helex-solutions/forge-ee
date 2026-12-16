package org.helex.forge.xroad.kirst.rta;

import java.math.BigDecimal;
import java.time.LocalDate;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rtaTeenusTingimusType} — one special condition ({@code tunnus}) governing a price-list
 * service: validity window, per-invoice scope, related service, allowed quantity / days and related
 * diagnoses. Response-path (no namespace); the {@code <xsd:all>} content model is order-insensitive.
 * Only {@code tunnus} is mandatory.
 */
public record RtaTeenusTingimus(
        @JacksonXmlProperty(localName = "tunnus") String tunnus,
        @JacksonXmlProperty(localName = "kehtibAlatesKp") LocalDate kehtibAlatesKp,
        @JacksonXmlProperty(localName = "kehtibKuniKp") LocalDate kehtibKuniKp,
        @JacksonXmlProperty(localName = "arvePiires") Boolean arvePiires,
        @JacksonXmlProperty(localName = "seotudTeenusKood") String seotudTeenusKood,

        @JacksonXmlProperty(localName = "seotudTeenusKoodNimi")
        String seotudTeenusKoodNimi,

        @JacksonXmlProperty(localName = "kogus") BigDecimal kogus,
        @JacksonXmlProperty(localName = "paevad") Integer paevad,
        @JacksonXmlProperty(localName = "diagnoosid") String diagnoosid) {}
