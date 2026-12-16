package org.helex.forge.xroad.kirst.leping;

import java.math.BigDecimal;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rahalineLisaTegelikType} — the realised figures ({@code tegelik}) on an annex row:
 * treatment-case count, amount, and average cost per case.
 *
 * @param rjArv realised number of treatment cases
 * @param summa realised row amount
 * @param rjkm  realised average cost per case
 */
public record RahalineLisaTegelik(
        @JacksonXmlProperty(localName = "rjArv") Integer rjArv,
        @JacksonXmlProperty(localName = "summa") BigDecimal summa,
        @JacksonXmlProperty(localName = "rjkm") BigDecimal rjkm) {}
