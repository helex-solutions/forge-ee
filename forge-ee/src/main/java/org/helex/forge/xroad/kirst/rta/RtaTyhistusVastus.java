package org.helex.forge.xroad.kirst.rta;

import org.helex.forge.xroad.kirst.common.Vead;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rtaTyhistusVastusType} — the payer's per-invoice cancellation result: the id
 * ({@code arveHkId}), the resulting status ({@code arveStaatus=99} when cancelled), the provider
 * number ({@code arveNumber}) and any messages ({@code vead}).
 */
public record RtaTyhistusVastus(
        @JacksonXmlProperty(localName = "arveHkId") String arveHkId,
        @JacksonXmlProperty(localName = "arveStaatus") String arveStaatus,
        @JacksonXmlProperty(localName = "arveNumber") String arveNumber,
        @JacksonXmlProperty(localName = "vead") Vead vead) {

    /** True when the payer returned no error-severity message (the cancellation took). */
    public boolean cancelled() {
        return vead == null || !vead.hasError();
    }
}
