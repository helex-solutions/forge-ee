package org.helex.forge.xroad.kirst.rta;

import java.util.List;
import org.helex.forge.xroad.kirst.common.KirstNs;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code rta_tyhistusResponse} — the payer's cancellation result. The echoed {@code <request>} is
 * ignored (the transport mapper does not fail on unknown properties); only {@code <response>} is
 * bound.
 */
@JacksonXmlRootElement(localName = "rta_tyhistusResponse", namespace = KirstNs.NS)
public record RtaTyhistusResponse(
        @JacksonXmlProperty(localName = "response") Response response) {

    /** {@code rta_tyhistusResponseType} — the per-invoice cancellation results. */
    public record Response(
            @JacksonXmlProperty(localName = "raviarveTyhistused")
            RaviarveTyhistused raviarveTyhistused) {}

    /** {@code rtaTyhistusVastusedType} — the list of per-invoice results. */
    public record RaviarveTyhistused(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<RtaTyhistusVastus> item) {}

    /** Convenience: the per-invoice results, or an empty list. */
    public List<RtaTyhistusVastus> results() {
        return response == null
                        || response.raviarveTyhistused() == null
                        || response.raviarveTyhistused().item() == null
                ? List.of()
                : response.raviarveTyhistused().item();
    }
}
