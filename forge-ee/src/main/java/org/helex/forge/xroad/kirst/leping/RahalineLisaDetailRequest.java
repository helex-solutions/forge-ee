package org.helex.forge.xroad.kirst.leping;

import org.helex.forge.xroad.kirst.common.KirstNs;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code leping_rahaline_lisa} — fetch the detail rows of a single financial annex. The annex is
 * keyed by {@code lepinguLiik} × {@code aasta} × {@code poolaasta} × {@code versioon}. Body fields
 * wrap in a {@code <request>} element in the KIRST producer namespace {@link #NS}.
 */
@JacksonXmlRootElement(localName = "leping_rahaline_lisa", namespace = KirstNs.NS)
public record RahalineLisaDetailRequest(
        @JacksonXmlProperty(localName = "request", namespace = KirstNs.NS)
        Request request) {

    /** Producer namespace of the KIRST service — verbatim from the WSDL {@code targetNamespace}. */
    public static final String NS = KirstNs.NS;

    /**
     * {@code rahalineLisaDetailRequestType} — the annex key.
     *
     * @param lepinguLiik contract kind ({@code lepinguLiikType})
     * @param aasta       annex year
     * @param poolaasta   half-year ({@code rtaPoolaastaType}: {@code 1} / {@code 2} / {@code Y})
     * @param versioon    version ({@code lepingVersioonType}: {@code L01} signed / {@code L04} proposal)
     */
    public record Request(
            @JacksonXmlProperty(localName = "lepinguLiik", namespace = KirstNs.NS)
            String lepinguLiik,

            @JacksonXmlProperty(localName = "aasta", namespace = KirstNs.NS)
            Integer aasta,

            @JacksonXmlProperty(localName = "poolaasta", namespace = KirstNs.NS)
            String poolaasta,

            @JacksonXmlProperty(localName = "versioon", namespace = KirstNs.NS)
            String versioon) {}

    /** Build an annex-detail query for the given annex key. */
    public static RahalineLisaDetailRequest of(String lepinguLiik, Integer aasta, String poolaasta, String versioon) {
        return new RahalineLisaDetailRequest(new Request(lepinguLiik, aasta, poolaasta, versioon));
    }
}
