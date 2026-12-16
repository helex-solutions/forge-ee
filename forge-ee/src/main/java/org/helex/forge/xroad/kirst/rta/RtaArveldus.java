package org.helex.forge.xroad.kirst.rta;

import java.time.LocalDate;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rtaArveldusType} — one settlement document in the koondarve (consolidated-invoice) layer.
 * {@code kaTyyp} is the document type (RE arve / RK kreedit / NA nõue / NX / PA perioodiarve / PX);
 * {@code kaKuluperiood} is its cost period. Response-path (no namespace).
 */
public record RtaArveldus(
        @JacksonXmlProperty(localName = "kaTyyp") String kaTyyp,
        @JacksonXmlProperty(localName = "kaNumber") String kaNumber,
        @JacksonXmlProperty(localName = "kaKp") LocalDate kaKp,
        @JacksonXmlProperty(localName = "kaKuluperiood") String kaKuluperiood,
        @JacksonXmlProperty(localName = "kaSelgitus") String kaSelgitus) {}
