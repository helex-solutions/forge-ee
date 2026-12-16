package org.helex.forge.xroad.kirst.rta;

import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/** {@code rtaDiagnoosType} — one diagnosis: role ({@code liikDiagnoos} P/K/V), ICD code, severity. */
public record RtaDiagnoos(
        @JacksonXmlProperty(localName = "liikDiagnoos", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String liikDiagnoos,

        @JacksonXmlProperty(localName = "diagnoos", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String diagnoos,

        @JacksonXmlProperty(localName = "raskusaste", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String raskusaste) {}
