package org.helex.forge.xroad.kirst.leping;

import java.math.BigDecimal;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rahalineLisaRidaType} — one row of a financial annex: a planned volume/amount for a
 * specialty ({@code eriala}) at a place of service ({@code teenusKoht}), plus the realised figures
 * ({@code tegelik}, and the year-to-date {@code tegelikAasta}). Rows form a tree via {@code reaId}
 * / {@code ylemineId} (parent row id).
 *
 * @param reaId         row identifier
 * @param ylemineId     parent-row identifier (tree grouping)
 * @param eriala        specialty
 * @param teenusKoht    place of service
 * @param rjArv         planned number of treatment cases
 * @param summa         planned row amount
 * @param rjkm          planned average cost per case
 * @param rjProtsent1Pa share (%) of cases in the first half-year (optional)
 * @param tegelik       realised figures
 * @param tegelikAasta  realised figures for the full year (optional)
 * @param valuuta       row amount currency ({@code valuutaType}: {@code EUR} / {@code EEK})
 */
public record RahalineLisaRida(
        @JacksonXmlProperty(localName = "reaId") String reaId,
        @JacksonXmlProperty(localName = "ylemineId") String ylemineId,
        @JacksonXmlProperty(localName = "eriala") RahalineLisaEriala eriala,
        @JacksonXmlProperty(localName = "teenusKoht") RahalineLisaAsukoht teenusKoht,
        @JacksonXmlProperty(localName = "rjArv") Integer rjArv,
        @JacksonXmlProperty(localName = "summa") BigDecimal summa,
        @JacksonXmlProperty(localName = "rjkm") BigDecimal rjkm,
        @JacksonXmlProperty(localName = "rjProtsent1Pa") BigDecimal rjProtsent1Pa,
        @JacksonXmlProperty(localName = "tegelik") RahalineLisaTegelik tegelik,
        @JacksonXmlProperty(localName = "tegelikAasta") RahalineLisaTegelik tegelikAasta,
        @JacksonXmlProperty(localName = "valuuta") String valuuta) {}
