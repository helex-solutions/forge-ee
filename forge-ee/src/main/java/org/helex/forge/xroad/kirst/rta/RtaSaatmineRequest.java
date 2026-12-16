package org.helex.forge.xroad.kirst.rta;

import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code rta_saatmine} — submit one or more treatment invoices to KIRST. Body fields wrap in a
 * {@code <request>} element in the KIRST producer namespace {@link #NS} (no trailing slash —
 * KIRST is namespace-strict; see the kindlustatus adapter for the same rule).
 */
@JacksonXmlRootElement(localName = "rta_saatmine", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
public record RtaSaatmineRequest(
        @JacksonXmlProperty(localName = "request", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
        Request request) {

    /** Producer namespace of the KIRST service — verbatim from the WSDL {@code targetNamespace}. */
    public static final String NS = org.helex.forge.xroad.kirst.common.KirstNs.NS;

    /** {@code rta_saatmineRequestType} — optional test flag + the invoices to send. */
    public record Request(
            @JacksonXmlProperty(localName = "testimine", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
            Boolean testimine,

            @JacksonXmlProperty(localName = "raviarved", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
            Raviarved raviarved) {}

    /** {@code raviarvedType} — the list of invoices. */
    public record Raviarved(
            @JacksonXmlProperty(localName = "item", namespace = org.helex.forge.xroad.kirst.common.KirstNs.NS)
            @JacksonXmlElementWrapper(useWrapping = false)
            List<Rta> item) {}

    /** Build a submission for a batch of invoices (test flag optional). */
    public static RtaSaatmineRequest of(Boolean testimine, List<Rta> invoices) {
        return new RtaSaatmineRequest(new Request(testimine, new Raviarved(invoices)));
    }
}
