package org.helex.forge.xroad.kirst.rta;

import org.helex.forge.xroad.kirst.common.KirstNs;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rtaTyhistusType} — one invoice to cancel at the payer: the payer-assigned id
 * ({@code arveHkId}) and the reason code ({@code tyhistatudPohjus} = {@code rtaPohjendusType}
 * TP001–TP011). A cancelled invoice stays at the payer with {@code arveStaatus=99}.
 */
public record RtaTyhistus(
        @JacksonXmlProperty(localName = "arveHkId", namespace = KirstNs.NS)
        String arveHkId,

        @JacksonXmlProperty(localName = "tyhistatudPohjus", namespace = KirstNs.NS)
        String tyhistatudPohjus) {}
