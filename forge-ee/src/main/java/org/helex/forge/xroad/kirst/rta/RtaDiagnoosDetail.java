package org.helex.forge.xroad.kirst.rta;

import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rtaDiagnoosDetailType} — one diagnosis on a priced invoice, enriched with its name
 * ({@code diagnoosNimi}). Response-path (no namespace).
 */
public record RtaDiagnoosDetail(
        @JacksonXmlProperty(localName = "liikDiagnoos") String liikDiagnoos,
        @JacksonXmlProperty(localName = "diagnoos") String diagnoos,
        @JacksonXmlProperty(localName = "diagnoosNimi") String diagnoosNimi,
        @JacksonXmlProperty(localName = "raskusaste") String raskusaste) {}
