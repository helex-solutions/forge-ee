package org.helex.forge.xroad.kirst.rta;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * One treatment invoice in the person's cost-history returned by {@code ravi_maksumus}: identity,
 * period dates, performing doctor ({@code arst}) and provider ({@code tto}), total, speciality,
 * lead diagnosis, plus the enriched diagnoses, DRG and priced service lines. Reuses the shared
 * {@code rta_detail} item types ({@link RtaDiagnoosDetail}, {@link RtaDrg}, {@link RtaTeenusDetail}).
 * Response-path (no namespace).
 */
public record RaviMaksumusArve(
        @JacksonXmlProperty(localName = "arveHkId") String arveHkId,
        @JacksonXmlProperty(localName = "raviarveNumber") String raviarveNumber,

        @JacksonXmlProperty(localName = "arveAlustamiseKuupaev")
        LocalDate arveAlustamiseKuupaev,

        @JacksonXmlProperty(localName = "arveLopetamiseKuupaev")
        LocalDate arveLopetamiseKuupaev,

        @JacksonXmlProperty(localName = "arveEsitamiseKuupaev")
        LocalDate arveEsitamiseKuupaev,

        @JacksonXmlProperty(localName = "arst") Arst arst,
        @JacksonXmlProperty(localName = "tto") Tto tto,
        @JacksonXmlProperty(localName = "arveSumma") BigDecimal arveSumma,
        @JacksonXmlProperty(localName = "eriala") String eriala,
        @JacksonXmlProperty(localName = "diagnoos") String diagnoos,
        @JacksonXmlProperty(localName = "arveDiagnoosid") Diagnoosid arveDiagnoosid,
        @JacksonXmlProperty(localName = "drg") RtaDrg drg,
        @JacksonXmlProperty(localName = "arveTeenused") Teenused arveTeenused) {

    /** {@code arstLihtType} — the performing doctor, code plus name. */
    public record Arst(
            @JacksonXmlProperty(localName = "arsti_kood") String arstiKood,
            @JacksonXmlProperty(localName = "nimi") String nimi) {}

    /** {@code jurIsikLihtType} — the healthcare provider, registry code plus name. */
    public record Tto(
            @JacksonXmlProperty(localName = "kood") String kood,
            @JacksonXmlProperty(localName = "nimi") String nimi) {}

    /** {@code rtaDiagnoosidDetailType} — the enriched diagnoses list wrapper. */
    public record Diagnoosid(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<RtaDiagnoosDetail> item) {}

    /** {@code rtaTeenusedDetailType} — the priced service-lines list wrapper. */
    public record Teenused(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<RtaTeenusDetail> item) {}

    /** Convenience: the enriched diagnoses, or an empty list. */
    public List<RtaDiagnoosDetail> diagnoses() {
        return arveDiagnoosid == null || arveDiagnoosid.item() == null ? List.of() : arveDiagnoosid.item();
    }

    /** Convenience: the priced service lines, or an empty list. */
    public List<RtaTeenusDetail> services() {
        return arveTeenused == null || arveTeenused.item() == null ? List.of() : arveTeenused.item();
    }
}
