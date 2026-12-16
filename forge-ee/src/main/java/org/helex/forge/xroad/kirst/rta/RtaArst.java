package org.helex.forge.xroad.kirst.rta;

import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/** {@code rtaArstType} — performing + referring doctor on a raviarve. Schema-faithful. */
public record RtaArst(
        @JacksonXmlProperty(localName = "arstiKood", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String arstiKood,

        @JacksonXmlProperty(localName = "arstiNimi", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String arstiNimi,

        @JacksonXmlProperty(localName = "arstiEriala", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String arstiEriala,

        @JacksonXmlProperty(localName = "arstiErialaNimi", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String arstiErialaNimi,

        @JacksonXmlProperty(localName = "suunanudArstiKood", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String suunanudArstiKood,

        @JacksonXmlProperty(localName = "suunanudArstiNimi", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String suunanudArstiNimi) {}
