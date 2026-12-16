package org.helex.forge.xroad.kirst.leping;

import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rahalineLisaAsukohtType} — the place of service ({@code teenusKoht}) on an annex row:
 * EHAK code(s) + name(s).
 */
public record RahalineLisaAsukoht(
        @JacksonXmlProperty(localName = "kood") String kood,
        @JacksonXmlProperty(localName = "nimi") String nimi) {}
