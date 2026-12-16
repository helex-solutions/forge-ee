package org.helex.forge.xroad.tam.common;

import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/** {@code tamKoodType} — a typed code: kind ({@code liik}), authority ({@code autoriteet}), value ({@code sisu}). */
public record TamKood(
        @JacksonXmlProperty(localName = "liik") String liik,
        @JacksonXmlProperty(localName = "autoriteet") String autoriteet,
        @JacksonXmlProperty(localName = "sisu") String sisu) {}
