package org.helex.forge.xroad.kirst.erk;

import java.time.LocalDate;
import java.util.List;
import org.helex.forge.xroad.kirst.common.IgaAadress;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code erkkaardi_taotlus2Response} — the ERK / EHIC card-query result. The echoed {@code <request>}
 * is ignored (the transport mapper does not fail on unknown properties); only {@code <response>} is
 * bound.
 */
@JacksonXmlRootElement(localName = "erkkaardi_taotlus2Response", namespace = ErkKaardiTaotlus2Request.NS)
public record ErkKaardiTaotlus2Response(
        @JacksonXmlProperty(localName = "response") Response response) {

    /**
     * {@code erkkaardi_taotlus2ResponseType} — the queried persons plus the fault / dispatch fields.
     *
     * @param faultCode            fault code, when the query failed (optional)
     * @param faultString          fault message, when the query failed (optional)
     * @param isikud               the queried persons and their cards ({@code erkIsikudType}, optional)
     * @param aadress              where a newly ordered card would be sent ({@code igaAadressType}, optional)
     * @param byroo                bureau a newly ordered card would be sent to ({@code byroodEnumType}, optional)
     * @param tohibTeiseleTaotleda date from which the person may apply on another's behalf ({@code xsd:date}, optional)
     * @param teade                free-text message (optional)
     */
    public record Response(
            @JacksonXmlProperty(localName = "faultCode") String faultCode,
            @JacksonXmlProperty(localName = "faultString") String faultString,
            @JacksonXmlProperty(localName = "isikud") Isikud isikud,
            @JacksonXmlProperty(localName = "aadress") IgaAadress aadress,
            @JacksonXmlProperty(localName = "byroo") String byroo,

            @JacksonXmlProperty(localName = "tohibTeiseleTaotleda")
            LocalDate tohibTeiseleTaotleda,

            @JacksonXmlProperty(localName = "teade") String teade) {}

    /** {@code erkIsikudType} — the person-list wrapper ({@code item} repeating). */
    public record Isikud(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<ErkIsik> item) {}

    /** Convenience: the queried persons, or an empty list. */
    public List<ErkIsik> persons() {
        return response == null
                        || response.isikud() == null
                        || response.isikud().item() == null
                ? List.of()
                : response.isikud().item();
    }

    /** Convenience: the fault code, if the query reported a fault. */
    public String faultCode() {
        return response == null ? null : response.faultCode();
    }
}
