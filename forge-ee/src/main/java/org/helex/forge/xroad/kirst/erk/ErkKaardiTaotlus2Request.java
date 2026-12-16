package org.helex.forge.xroad.kirst.erk;

import org.helex.forge.xroad.kirst.common.IgaAadress;
import org.helex.forge.xroad.kirst.common.IsikLiht;
import org.helex.forge.xroad.kirst.common.KirstNs;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code erkkaardi_taotlus2} — query (and, when {@code kinnita != 0}, request) a person's European
 * Health Insurance Cards (EHIC / ERK). EHIC Phase 4a uses this operation READ-ONLY: to list the
 * cards already issued to the card owner. Body fields wrap in a {@code <request>} element in the
 * KIRST producer namespace {@link #NS}.
 */
@JacksonXmlRootElement(localName = "erkkaardi_taotlus2", namespace = KirstNs.NS)
public record ErkKaardiTaotlus2Request(
        @JacksonXmlProperty(localName = "request", namespace = KirstNs.NS)
        Request request) {

    /** Producer namespace of the KIRST service — verbatim from the WSDL {@code targetNamespace}. */
    public static final String NS = KirstNs.NS;

    /**
     * {@code erkkaardi_taotlus2RequestType} — the query parameters.
     *
     * @param seotudIsikud whether to also return ERK info for related persons ({@code seotud_isikud}, optional)
     * @param omanik       the card owner ({@code isikLihtType}, optional)
     * @param byroo        the fund's bureau ({@code byroodEnumType}, optional)
     * @param aadress      mailing address for a new card ({@code igaAadressType}, optional)
     * @param kinnita      confirm flag: {@code 0} = query only (no card is ordered), non-zero = confirm
     */
    public record Request(
            @JacksonXmlProperty(localName = "seotud_isikud", namespace = KirstNs.NS)
            Boolean seotudIsikud,

            @JacksonXmlProperty(localName = "omanik", namespace = KirstNs.NS)
            IsikLiht omanik,

            @JacksonXmlProperty(localName = "byroo", namespace = KirstNs.NS)
            String byroo,

            @JacksonXmlProperty(localName = "aadress", namespace = KirstNs.NS)
            IgaAadress aadress,

            @JacksonXmlProperty(localName = "kinnita", namespace = KirstNs.NS)
            Integer kinnita) {}

    /**
     * Build a READ-ONLY card query for the owner with the given national id. {@code kinnita} defaults
     * to {@code 0} so no card is ordered.
     */
    public static ErkKaardiTaotlus2Request of(String isikukood) {
        return of(IsikLiht.of(isikukood));
    }

    /** Build a READ-ONLY card query for the given owner. {@code kinnita} defaults to {@code 0}. */
    public static ErkKaardiTaotlus2Request of(IsikLiht omanik) {
        return new ErkKaardiTaotlus2Request(new Request(null, omanik, null, null, 0));
    }
}
