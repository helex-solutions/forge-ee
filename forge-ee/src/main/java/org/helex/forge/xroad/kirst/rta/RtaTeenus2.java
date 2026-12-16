package org.helex.forge.xroad.kirst.rta;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rtaTeenus2Type} — one price-list row returned by {@code rta_teenused}: the coded service and
 * its name, group, validity window, membership, unit price and currency, optional DRG bounds, extra
 * flags, bed/treatment-day count, the hospital-types it applies to ({@code haiglaliigid}) and its
 * special conditions ({@code tingimused}). Response-path (no namespace); the {@code <xsd:all>}
 * content model is order-insensitive.
 */
public record RtaTeenus2(
        @JacksonXmlProperty(localName = "teenusKood") String teenusKood,
        @JacksonXmlProperty(localName = "teenusKoodNimi") String teenusKoodNimi,
        @JacksonXmlProperty(localName = "teenusGrupp") String teenusGrupp,
        @JacksonXmlProperty(localName = "teenusGruppNimi") String teenusGruppNimi,
        @JacksonXmlProperty(localName = "kehtibAlatesKp") LocalDate kehtibAlatesKp,
        @JacksonXmlProperty(localName = "kehtibKuniKp") LocalDate kehtibKuniKp,
        @JacksonXmlProperty(localName = "loeteluKp") LocalDate loeteluKp,

        @JacksonXmlProperty(localName = "teenusKuuluvusNimi")
        String teenusKuuluvusNimi,

        @JacksonXmlProperty(localName = "teenusHind") BigDecimal teenusHind,
        @JacksonXmlProperty(localName = "teenusHindValuuta") String teenusHindValuuta,
        @JacksonXmlProperty(localName = "drg") Drg drg,
        @JacksonXmlProperty(localName = "tunnus1") String tunnus1,
        @JacksonXmlProperty(localName = "tunnus2") String tunnus2,
        @JacksonXmlProperty(localName = "teenusHulk") Integer teenusHulk,
        @JacksonXmlProperty(localName = "haiglaliigid") Haiglaliigid haiglaliigid,
        @JacksonXmlProperty(localName = "tingimused") Tingimused tingimused) {

    /** DRG cost weight and the price band ({@code alampiir}/{@code ylempiir}) for this service. */
    public record Drg(
            @JacksonXmlProperty(localName = "drgKaal") BigDecimal drgKaal,
            @JacksonXmlProperty(localName = "drgAlampiir") BigDecimal drgAlampiir,
            @JacksonXmlProperty(localName = "drgYlempiir") BigDecimal drgYlempiir) {}

    /** The hospital-types the service is tied to. */
    public record Haiglaliigid(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<RtaTeenusHaigla> item) {}

    /** The service's special conditions. */
    public record Tingimused(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<RtaTeenusTingimus> item) {}

    /** Convenience: the hospital-types, or an empty list. */
    public List<RtaTeenusHaigla> hospitalTypes() {
        return haiglaliigid == null || haiglaliigid.item() == null ? List.of() : haiglaliigid.item();
    }

    /** Convenience: the special conditions, or an empty list. */
    public List<RtaTeenusTingimus> conditions() {
        return tingimused == null || tingimused.item() == null ? List.of() : tingimused.item();
    }
}
