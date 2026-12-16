package org.helex.forge.xroad.kirst.rta;

import java.math.BigDecimal;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/** {@code rtaKoefitsientType} — one contract coefficient applied to the priced result. */
public record RtaKoefitsient(
        @JacksonXmlProperty(localName = "koefitsiendiLiik") String koefitsiendiLiik,

        @JacksonXmlProperty(localName = "koefitsiendiVaartus")
        BigDecimal koefitsiendiVaartus) {}
