package org.helex.forge.xroad.tam.tto16;

import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code tto16kehtivusResponse} — a healthcare organization's register profile (IXE.04.1): core
 * identity, the activity-licence ({@code tegevusluba}) flags per care type, and its service-place
 * addresses. Estonian boolean flags are wire-faithful; mapping to FHIR {@code Organization} is the
 * consumer's job.
 */
@JacksonXmlRootElement(localName = "tto16kehtivusResponse", namespace = "http://tam.x-road.eu/")
public record Tto16KehtivusResponse(
        @JacksonXmlProperty(localName = "kood") String kood,
        @JacksonXmlProperty(localName = "nimi") String nimi,
        @JacksonXmlProperty(localName = "telefon") String telefon,
        @JacksonXmlProperty(localName = "epost") String epost,

        @JacksonXmlProperty(localName = "on_ariregistris_aktiivne")
        Boolean ariregistrisAktiivne,

        @JacksonXmlProperty(localName = "on_tto") Boolean tto,

        @JacksonXmlProperty(localName = "on_tto_eriarstiabi")
        Boolean ttoEriarstiabi,

        @JacksonXmlProperty(localName = "on_tto_oendusabi") Boolean ttoOendusabi,
        @JacksonXmlProperty(localName = "on_tto_kiirabi") Boolean ttoKiirabi,

        @JacksonXmlProperty(localName = "on_tto_ammaemandusabi")
        Boolean ttoAmmaemandusabi,

        @JacksonXmlProperty(localName = "on_tto_yldarstiabi")
        Boolean ttoYldarstiabi,

        @JacksonXmlProperty(localName = "haigla_liik") String haiglaLiik,
        @JacksonXmlProperty(localName = "kohad") Kohad kohad) {

    /** Wrapper for the service-place addresses ({@code kohad/koht[]}). */
    public record Kohad(
            @JacksonXmlProperty(localName = "koht") @JacksonXmlElementWrapper(useWrapping = false)
            List<Koht> koht) {}

    /** A service place ({@code koht}): ADS address id, free text, and place code. */
    public record Koht(
            @JacksonXmlProperty(localName = "adr_id") String adrId,
            @JacksonXmlProperty(localName = "tekst") String tekst,
            @JacksonXmlProperty(localName = "kood") String kood) {}
}
