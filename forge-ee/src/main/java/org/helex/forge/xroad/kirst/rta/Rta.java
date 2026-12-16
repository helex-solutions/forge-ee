package org.helex.forge.xroad.kirst.rta;

import java.time.LocalDate;
import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rtaType} — one treatment invoice (raviarve) submitted to KIRST: header + doctor + patient
 * + diagnoses + service lines. Schema-faithful to the published KIRST WSDL; English mapping to
 * {@code acc} is the ixe adapter's job, never here (IXE.11 § Mapping).
 */
public record Rta(
        @JacksonXmlProperty(localName = "arveJrk", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        Integer arveJrk,

        @JacksonXmlProperty(localName = "arveNumber", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String arveNumber,

        @JacksonXmlProperty(localName = "rahastamiseAllikas", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String rahastamiseAllikas,

        @JacksonXmlProperty(localName = "arveTeenusTyyp", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String arveTeenusTyyp,

        @JacksonXmlProperty(localName = "lepingupartner", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String lepingupartner,

        @JacksonXmlProperty(localName = "saabusHaiglast", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String saabusHaiglast,

        @JacksonXmlProperty(localName = "liikusHaiglasse", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String liikusHaiglasse,

        @JacksonXmlProperty(localName = "eriala", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String eriala,

        @JacksonXmlProperty(localName = "teenusKoht", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String teenusKoht,

        @JacksonXmlProperty(localName = "algKp", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        LocalDate algKp,

        @JacksonXmlProperty(localName = "loppKp", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        LocalDate loppKp,

        @JacksonXmlProperty(localName = "yletoo", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        Boolean yletoo,

        @JacksonXmlProperty(localName = "saabumiseLiik", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String saabumiseLiik,

        @JacksonXmlProperty(localName = "lopetamisePohjus", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String lopetamisePohjus,

        @JacksonXmlProperty(localName = "arst", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        RtaArst arst,

        @JacksonXmlProperty(localName = "esmaseArveHkId", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String esmaseArveHkId,

        @JacksonXmlProperty(localName = "valtimatuAbi", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        Boolean valtimatuAbi,

        @JacksonXmlProperty(localName = "saatekirjaNr", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String saatekirjaNr,

        @JacksonXmlProperty(localName = "tvlJuhtum", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String tvlJuhtum,

        @JacksonXmlProperty(localName = "patsient", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        RtaPatsient patsient,

        @JacksonXmlProperty(localName = "arveDiagnoosid", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        Diagnoosid arveDiagnoosid,

        @JacksonXmlProperty(localName = "arveTeenused", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        Teenused arveTeenused,

        @JacksonXmlProperty(localName = "elDokAndmed", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        RtaElDokAndmed elDokAndmed) {

    /** {@code rtaDiagnoosidType} — the diagnoses list wrapper. */
    public record Diagnoosid(
            @JacksonXmlProperty(localName = "item", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
            @JacksonXmlElementWrapper(useWrapping = false)
            List<RtaDiagnoos> item) {}

    /** {@code rtaTeenusedType} — the service-lines list wrapper. */
    public record Teenused(
            @JacksonXmlProperty(localName = "item", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
            @JacksonXmlElementWrapper(useWrapping = false)
            List<RtaTeenus> item) {}
}
