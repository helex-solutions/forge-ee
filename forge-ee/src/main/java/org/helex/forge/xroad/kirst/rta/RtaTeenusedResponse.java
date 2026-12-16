package org.helex.forge.xroad.kirst.rta;

import java.util.List;
import org.helex.forge.xroad.kirst.common.KirstNs;
import org.helex.forge.xroad.kirst.common.Vead;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code rta_teenusedResponse} — the payer price-list rows for the query. The echoed {@code <request>}
 * is ignored (the transport mapper does not fail on unknown properties); only {@code <response>} is
 * bound.
 */
@JacksonXmlRootElement(localName = "rta_teenusedResponse", namespace = KirstNs.NS)
public record RtaTeenusedResponse(
        @JacksonXmlProperty(localName = "response") Response response) {

    /** {@code rta_teenusedResponseType} — the price-list rows plus any messages. */
    public record Response(
            @JacksonXmlProperty(localName = "teenused") Teenused teenused,
            @JacksonXmlProperty(localName = "vead") Vead vead) {}

    /** The list of price-list rows. */
    public record Teenused(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<RtaTeenus2> item) {}

    /** Convenience: the price-list rows, or an empty list. */
    public List<RtaTeenus2> teenused() {
        return response == null
                        || response.teenused() == null
                        || response.teenused().item() == null
                ? List.of()
                : response.teenused().item();
    }
}
