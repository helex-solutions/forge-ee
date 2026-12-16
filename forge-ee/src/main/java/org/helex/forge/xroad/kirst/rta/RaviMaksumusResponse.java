package org.helex.forge.xroad.kirst.rta;

import java.util.List;
import org.helex.forge.xroad.kirst.common.KirstNs;
import org.helex.forge.xroad.kirst.common.Vead;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code ravi_maksumusResponse} — the person's treatment-cost history for the period. The echoed
 * {@code <request>} is ignored (the transport mapper does not fail on unknown properties); only
 * {@code <response>} is bound.
 */
@JacksonXmlRootElement(localName = "ravi_maksumusResponse", namespace = KirstNs.NS)
public record RaviMaksumusResponse(
        @JacksonXmlProperty(localName = "response") Response response) {

    /** {@code ravi_maksumusResponseType} — the cost-history invoices plus any messages. */
    public record Response(
            @JacksonXmlProperty(localName = "arved") Arved arved,
            @JacksonXmlProperty(localName = "vead") Vead vead) {}

    /** The list of cost-history invoices; each item element is {@code <arve>}. */
    public record Arved(
            @JacksonXmlProperty(localName = "arve") @JacksonXmlElementWrapper(useWrapping = false)
            List<RaviMaksumusArve> arve) {}

    /** Convenience: the cost-history invoices, or an empty list. */
    public List<RaviMaksumusArve> invoices() {
        return response == null || response.arved() == null || response.arved().arve() == null
                ? List.of()
                : response.arved().arve();
    }
}
