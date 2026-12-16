package org.helex.forge.xroad.kirst.rta;

import java.util.List;
import org.helex.forge.xroad.kirst.common.KirstNs;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code rta_tyhistus} — cancel one or more submitted treatment invoices. Body fields wrap in a
 * {@code <request>} element in the KIRST producer namespace {@link KirstNs#NS} (namespace-strict,
 * no trailing slash — same rule as {@link RtaSaatmineRequest}).
 */
@JacksonXmlRootElement(localName = "rta_tyhistus", namespace = KirstNs.NS)
public record RtaTyhistusRequest(
        @JacksonXmlProperty(localName = "request", namespace = KirstNs.NS)
        Request request) {

    /** {@code rta_tyhistusRequestType} — the invoices to cancel. */
    public record Request(
            @JacksonXmlProperty(localName = "raviarveTyhistused", namespace = KirstNs.NS)
            RaviarveTyhistused raviarveTyhistused) {}

    /** {@code rtaTyhistusedType} — the list of cancellations. */
    public record RaviarveTyhistused(
            @JacksonXmlProperty(localName = "item", namespace = KirstNs.NS)
            @JacksonXmlElementWrapper(useWrapping = false)
            List<RtaTyhistus> item) {}

    /** Build a cancellation request for a batch of invoices. */
    public static RtaTyhistusRequest of(List<RtaTyhistus> cancellations) {
        return new RtaTyhistusRequest(new Request(new RaviarveTyhistused(cancellations)));
    }
}
