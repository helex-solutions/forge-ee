package org.helex.forge.xroad.kirst.rta;

import org.helex.forge.xroad.kirst.common.KirstNs;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rtaHambaraviType} — dental detail on a submitted service line: tooth-formula range
 * ({@code hambavalemAlates}/{@code hambavalemKuni}) and the DMF index code. Request-path — every
 * property carries the namespace-strict {@link KirstNs#NS}.
 */
public record RtaHambaravi(
        @JacksonXmlProperty(localName = "hambavalemAlates", namespace = KirstNs.NS)
        String hambavalemAlates,

        @JacksonXmlProperty(localName = "hambavalemKuni", namespace = KirstNs.NS)
        String hambavalemKuni,

        @JacksonXmlProperty(localName = "dmfKood", namespace = KirstNs.NS)
        Integer dmfKood) {}
