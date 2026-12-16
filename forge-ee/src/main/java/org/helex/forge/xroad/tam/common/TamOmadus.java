package org.helex.forge.xroad.tam.common;

import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/** {@code tamOmadusType} — an output-request property: name ({@code tunnus}) + value ({@code vaartus}). */
public record TamOmadus(
        @JacksonXmlProperty(localName = "tunnus") String tunnus,
        @JacksonXmlProperty(localName = "vaartus") String vaartus) {}
