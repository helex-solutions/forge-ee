package org.helex.forge.xroad.kirst.rta;

import java.math.BigDecimal;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/** {@code rtaSummadType} — invoice totals; {@code arveSumma} is the payer-accepted amount. */
public record RtaSummad(
        @JacksonXmlProperty(localName = "kokkuSumma") BigDecimal kokkuSumma,
        @JacksonXmlProperty(localName = "arveSumma") BigDecimal arveSumma,
        @JacksonXmlProperty(localName = "valuuta") String valuuta,
        @JacksonXmlProperty(localName = "ylikallis") Boolean ylikallis) {}
