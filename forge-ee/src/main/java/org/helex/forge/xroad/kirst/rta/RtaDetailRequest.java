package org.helex.forge.xroad.kirst.rta;

import org.helex.forge.xroad.kirst.common.KirstNs;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code rta_detail} — read one treatment invoice in its priced form (including settlement docs) by
 * the payer id ({@code arveHkId}) or the provider number ({@code arveNumber}). Body fields wrap in a
 * {@code <request>} element in the KIRST producer namespace {@link KirstNs#NS} (namespace-strict).
 */
@JacksonXmlRootElement(localName = "rta_detail", namespace = KirstNs.NS)
public record RtaDetailRequest(
        @JacksonXmlProperty(localName = "request", namespace = KirstNs.NS)
        Request request) {

    /** {@code rta_detailRequestType} — the invoice to read (by payer id or provider number). */
    public record Request(
            @JacksonXmlProperty(localName = "arveHkId", namespace = KirstNs.NS)
            String arveHkId,

            @JacksonXmlProperty(localName = "arveNumber", namespace = KirstNs.NS)
            String arveNumber) {}

    /** Build a detail query by payer-assigned id. */
    public static RtaDetailRequest byExternalId(String arveHkId) {
        return new RtaDetailRequest(new Request(arveHkId, null));
    }

    /** Build a detail query by provider invoice number. */
    public static RtaDetailRequest byInvoiceNumber(String arveNumber) {
        return new RtaDetailRequest(new Request(null, arveNumber));
    }
}
