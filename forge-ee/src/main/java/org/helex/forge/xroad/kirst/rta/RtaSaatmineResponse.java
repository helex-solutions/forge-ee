package org.helex.forge.xroad.kirst.rta;

import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code rta_saatmineResponse} — the payer's submission result. The echoed {@code <request>} is
 * ignored (the transport mapper does not fail on unknown properties); only {@code <response>} is
 * bound.
 */
@JacksonXmlRootElement(localName = "rta_saatmineResponse", namespace = RtaSaatmineRequest.NS)
public record RtaSaatmineResponse(
        @JacksonXmlProperty(localName = "response") Response response) {

    /** {@code rta_saatmineResponseType} — the per-invoice results. */
    public record Response(
            @JacksonXmlProperty(localName = "raviarved") Raviarved raviarved) {}

    /** {@code rtaDokVastusedType} — the list of per-invoice results. */
    public record Raviarved(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<RtaDokVastus> item) {}

    /** Convenience: the per-invoice results, or an empty list. */
    public List<RtaDokVastus> results() {
        return response == null
                        || response.raviarved() == null
                        || response.raviarved().item() == null
                ? List.of()
                : response.raviarved().item();
    }
}
