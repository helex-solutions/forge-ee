package org.helex.forge.xroad.kirst.leping;

import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/** {@code rahalineLisaErialaType} — the specialty ({@code eriala}) on an annex row: code + name. */
public record RahalineLisaEriala(
        @JacksonXmlProperty(localName = "kood") String kood,
        @JacksonXmlProperty(localName = "nimi") String nimi) {}
