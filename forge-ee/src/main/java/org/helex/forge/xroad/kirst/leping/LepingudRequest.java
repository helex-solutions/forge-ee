package org.helex.forge.xroad.kirst.leping;

import org.helex.forge.xroad.kirst.common.KirstNs;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code leping} — query a partner's contract(s) and their financial annexes from KIRST. The body
 * fields wrap in a {@code <request>} element in the KIRST producer namespace {@link #NS} (no
 * trailing slash — KIRST is namespace-strict on the request path; see {@code KirstNs}).
 */
@JacksonXmlRootElement(localName = "leping", namespace = KirstNs.NS)
public record LepingudRequest(
        @JacksonXmlProperty(localName = "request", namespace = KirstNs.NS)
        Request request) {

    /** Producer namespace of the KIRST service — verbatim from the WSDL {@code targetNamespace}. */
    public static final String NS = KirstNs.NS;

    /**
     * {@code lepingudRequestType} — the contract query criteria.
     *
     * @param aasta     contract year (optional)
     * @param lepinguNr contract number (optional)
     * @param versioon  contract version — {@code L01} signed / {@code L04} proposal ({@code lepingVersioonType})
     */
    public record Request(
            @JacksonXmlProperty(localName = "aasta", namespace = KirstNs.NS)
            Integer aasta,

            @JacksonXmlProperty(localName = "lepinguNr", namespace = KirstNs.NS)
            String lepinguNr,

            @JacksonXmlProperty(localName = "versioon", namespace = KirstNs.NS)
            String versioon) {}

    /** Build a contract query (year and contract number are both optional filters). */
    public static LepingudRequest of(Integer aasta, String lepinguNr, String versioon) {
        return new LepingudRequest(new Request(aasta, lepinguNr, versioon));
    }
}
