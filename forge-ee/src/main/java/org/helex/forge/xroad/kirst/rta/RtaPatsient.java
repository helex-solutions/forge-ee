package org.helex.forge.xroad.kirst.rta;

import java.time.LocalDate;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/** {@code rtaPatsientType} — patient identity on a raviarve. */
public record RtaPatsient(
        @JacksonXmlProperty(localName = "isikukood", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String isikukood,

        @JacksonXmlProperty(localName = "eesnimi", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String eesnimi,

        @JacksonXmlProperty(localName = "perekonnanimi", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String perekonnanimi,

        @JacksonXmlProperty(localName = "synniKp", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        LocalDate synniKp,

        @JacksonXmlProperty(localName = "sugu", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String sugu,

        @JacksonXmlProperty(localName = "elukohaRiik", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        String elukohaRiik) {}
