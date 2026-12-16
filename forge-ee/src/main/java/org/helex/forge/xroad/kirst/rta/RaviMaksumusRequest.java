package org.helex.forge.xroad.kirst.rta;

import java.time.LocalDate;
import org.helex.forge.xroad.kirst.common.KirstNs;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code ravi_maksumus} — query one person's treatment-cost history (invoices, services, DRG and
 * sums) for an invoice-start period. Body fields wrap in a {@code <request>} element in the KIRST
 * producer namespace {@link KirstNs#NS} (namespace-strict, no trailing slash). {@code isikukood} and
 * {@code arveAlustamineAlates} are mandatory; the remaining filters are optional.
 */
@JacksonXmlRootElement(localName = "ravi_maksumus", namespace = KirstNs.NS)
public record RaviMaksumusRequest(
        @JacksonXmlProperty(localName = "request", namespace = KirstNs.NS)
        Request request) {

    /** {@code ravi_maksumusRequestType} — the cost-history query filters. */
    public record Request(
            @JacksonXmlProperty(localName = "isikukood", namespace = KirstNs.NS)
            String isikukood,

            @JacksonXmlProperty(localName = "arveAlustamineAlates", namespace = KirstNs.NS)
            LocalDate arveAlustamineAlates,

            @JacksonXmlProperty(localName = "arveAlustamineKuni", namespace = KirstNs.NS)
            LocalDate arveAlustamineKuni,

            @JacksonXmlProperty(localName = "arveHkId", namespace = KirstNs.NS)
            String arveHkId,

            @JacksonXmlProperty(localName = "ttoRegKood", namespace = KirstNs.NS)
            String ttoRegKood,

            @JacksonXmlProperty(localName = "arstiKood", namespace = KirstNs.NS)
            String arstiKood,

            @JacksonXmlProperty(localName = "erialaKood", namespace = KirstNs.NS)
            String erialaKood) {}

    /** Build a cost-history query for a person and invoice-start period. */
    public static RaviMaksumusRequest of(String isikukood, LocalDate alates, LocalDate kuni) {
        return new RaviMaksumusRequest(new Request(isikukood, alates, kuni, null, null, null, null));
    }
}
