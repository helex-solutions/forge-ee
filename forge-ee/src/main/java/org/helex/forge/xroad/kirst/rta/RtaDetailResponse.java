package org.helex.forge.xroad.kirst.rta;

import org.helex.forge.xroad.kirst.common.KirstNs;
import org.helex.forge.xroad.kirst.common.Vead;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code rta_detailResponse} — the priced invoice. The echoed {@code <request>} is ignored (the
 * transport mapper does not fail on unknown properties); only {@code <response>} is bound.
 */
@JacksonXmlRootElement(localName = "rta_detailResponse", namespace = KirstNs.NS)
public record RtaDetailResponse(
        @JacksonXmlProperty(localName = "response") Response response) {

    /** {@code rta_detailResponseType} — the priced invoice plus any messages. */
    public record Response(
            @JacksonXmlProperty(localName = "raviarve") RtaDetail raviarve,
            @JacksonXmlProperty(localName = "vead") Vead vead) {}

    /** Convenience: the priced invoice, or {@code null} when the payer returned none. */
    public RtaDetail detail() {
        return response == null ? null : response.raviarve();
    }
}
