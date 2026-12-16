package org.helex.forge.xroad.kirst.rta;

import java.time.LocalDate;
import org.helex.forge.xroad.kirst.common.KirstNs;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code rta_koond_arve_info} — list the payer's consolidated invoices (koondarve) and their
 * settlement documents for a period. Body fields wrap in a {@code <request>} element in the KIRST
 * producer namespace {@link KirstNs#NS} (namespace-strict, no trailing slash). Every request field
 * is optional; the payer filters on whichever are supplied.
 */
@JacksonXmlRootElement(localName = "rta_koond_arve_info", namespace = KirstNs.NS)
public record RtaKoondArveInfoRequest(
        @JacksonXmlProperty(localName = "request", namespace = KirstNs.NS)
        Request request) {

    /** {@code rta_koondArveInfoRequestType} — the (all-optional) query filters. */
    public record Request(
            @JacksonXmlProperty(localName = "kaTyyp", namespace = KirstNs.NS)
            String kaTyyp,

            @JacksonXmlProperty(localName = "kaAlates", namespace = KirstNs.NS)
            LocalDate kaAlates,

            @JacksonXmlProperty(localName = "kaKuni", namespace = KirstNs.NS)
            LocalDate kaKuni,

            @JacksonXmlProperty(localName = "arveAlates", namespace = KirstNs.NS)
            LocalDate arveAlates,

            @JacksonXmlProperty(localName = "arveKuni", namespace = KirstNs.NS)
            LocalDate arveKuni,

            @JacksonXmlProperty(localName = "arveNumber", namespace = KirstNs.NS)
            String arveNumber,

            @JacksonXmlProperty(localName = "arveHkId", namespace = KirstNs.NS)
            String arveHkId,

            @JacksonXmlProperty(localName = "kaNumber", namespace = KirstNs.NS)
            String kaNumber) {}

    /** Build a koondarve-info query for a consolidated-invoice creation period. */
    public static RtaKoondArveInfoRequest of(LocalDate kaAlates, LocalDate kaKuni) {
        return new RtaKoondArveInfoRequest(new Request(null, kaAlates, kaKuni, null, null, null, null, null));
    }

    /** Build a fully-specified koondarve-info query. */
    public static RtaKoondArveInfoRequest of(
            String kaTyyp,
            LocalDate kaAlates,
            LocalDate kaKuni,
            LocalDate arveAlates,
            LocalDate arveKuni,
            String arveNumber,
            String arveHkId,
            String kaNumber) {
        return new RtaKoondArveInfoRequest(
                new Request(kaTyyp, kaAlates, kaKuni, arveAlates, arveKuni, arveNumber, arveHkId, kaNumber));
    }
}
