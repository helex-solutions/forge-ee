package org.helex.forge.xroad.kirst.rta;

import java.time.LocalDate;
import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rtaDetailType} — one treatment invoice in its priced, fully-enriched form: identity,
 * routing, status, totals ({@code arveSummad}), contract coefficients, provider + speciality names,
 * doctor, patient, diagnoses, DRG and per-line cost, plus the settlement documents
 * ({@code arveldus}) that reference it. Returned by {@code rta_detail}. Response-path (no namespace).
 */
public record RtaDetail(
        @JacksonXmlProperty(localName = "arveHkId") String arveHkId,
        @JacksonXmlProperty(localName = "arveNumber") String arveNumber,
        @JacksonXmlProperty(localName = "arveldus") Arveldus arveldus,
        @JacksonXmlProperty(localName = "lepingupartner") String lepingupartner,
        @JacksonXmlProperty(localName = "saabusHaiglast") String saabusHaiglast,

        @JacksonXmlProperty(localName = "saabusHaiglastNimi")
        String saabusHaiglastNimi,

        @JacksonXmlProperty(localName = "liikusHaiglasse") String liikusHaiglasse,

        @JacksonXmlProperty(localName = "liikusHaiglasseNimi")
        String liikusHaiglasseNimi,

        @JacksonXmlProperty(localName = "teenusKoht") String teenusKoht,

        @JacksonXmlProperty(localName = "rahastamiseAllikas")
        String rahastamiseAllikas,

        @JacksonXmlProperty(localName = "arveTeenusTyyp") String arveTeenusTyyp,
        @JacksonXmlProperty(localName = "arveStaatus") String arveStaatus,
        @JacksonXmlProperty(localName = "algKp") LocalDate algKp,
        @JacksonXmlProperty(localName = "loppKp") LocalDate loppKp,
        @JacksonXmlProperty(localName = "loodudKp") LocalDate loodudKp,
        @JacksonXmlProperty(localName = "tyhistatudKp") LocalDate tyhistatudKp,
        @JacksonXmlProperty(localName = "tyhistatudPohjus") String tyhistatudPohjus,
        @JacksonXmlProperty(localName = "arveSummad") RtaSummad arveSummad,

        @JacksonXmlProperty(localName = "lepinguKoefitsiendid")
        RtaKoefitsiendid lepinguKoefitsiendid,

        @JacksonXmlProperty(localName = "esmaseArveHkId") String esmaseArveHkId,
        @JacksonXmlProperty(localName = "ttoRegKood") String ttoRegKood,
        @JacksonXmlProperty(localName = "ttoNimi") String ttoNimi,
        @JacksonXmlProperty(localName = "eriala") String eriala,
        @JacksonXmlProperty(localName = "erialaNimi") String erialaNimi,
        @JacksonXmlProperty(localName = "saabumiseLiik") String saabumiseLiik,
        @JacksonXmlProperty(localName = "lopetamisePohjus") String lopetamisePohjus,
        @JacksonXmlProperty(localName = "arst") RtaArst arst,
        @JacksonXmlProperty(localName = "valtimatuAbi") Boolean valtimatuAbi,
        @JacksonXmlProperty(localName = "saatekirjaNr") String saatekirjaNr,
        @JacksonXmlProperty(localName = "tvlJuhtum") String tvlJuhtum,
        @JacksonXmlProperty(localName = "patsient") RtaPatsient patsient,
        @JacksonXmlProperty(localName = "elDokAndmed") RtaElDokAndmed elDokAndmed,
        @JacksonXmlProperty(localName = "arveDiagnoosid") Diagnoosid arveDiagnoosid,
        @JacksonXmlProperty(localName = "drg") RtaDrg drg,
        @JacksonXmlProperty(localName = "arveTeenused") Teenused arveTeenused) {

    /** {@code rtaDiagnoosidDetailType} — the enriched diagnoses list wrapper. */
    public record Diagnoosid(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<RtaDiagnoosDetail> item) {}

    /** {@code rtaTeenusedDetailType} — the priced service-lines list wrapper. */
    public record Teenused(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<RtaTeenusDetail> item) {}

    /** {@code rtaArveldusedType} — the settlement documents referencing this invoice. */
    public record Arveldus(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<RtaArveldus> item) {}

    /** Convenience: the settlement documents, or an empty list. */
    public List<RtaArveldus> settlements() {
        return arveldus == null || arveldus.item() == null ? List.of() : arveldus.item();
    }
}
