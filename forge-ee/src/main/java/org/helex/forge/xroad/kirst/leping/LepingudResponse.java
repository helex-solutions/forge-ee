package org.helex.forge.xroad.kirst.leping;

import java.util.List;
import org.helex.forge.xroad.kirst.common.Vead;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code lepingResponse} — the contract query result. The echoed {@code <request>} is ignored (the
 * transport mapper does not fail on unknown properties); only {@code <response>} is bound.
 */
@JacksonXmlRootElement(localName = "lepingResponse", namespace = LepingudRequest.NS)
public record LepingudResponse(
        @JacksonXmlProperty(localName = "response") Response response) {

    /** {@code lepingudResponseType} — the returned contracts plus the processing messages. */
    public record Response(
            @JacksonXmlProperty(localName = "lepingud") Lepingud lepingud,
            @JacksonXmlProperty(localName = "vead") Vead vead) {}

    /** {@code lepingudVastusType} — the contract list wrapper. */
    public record Lepingud(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<LepingVastus> item) {}

    /** Convenience: the returned contracts, or an empty list. */
    public List<LepingVastus> contracts() {
        return response == null
                        || response.lepingud() == null
                        || response.lepingud().item() == null
                ? List.of()
                : response.lepingud().item();
    }
}
