package org.helex.forge.xroad.kirst.rta;

import java.time.LocalDate;
import org.helex.forge.xroad.kirst.common.KirstNs;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code rta_teenused} — query the payer service price-list (TTL / DRG service groups) with its
 * conditions. Body fields wrap in a {@code <request>} element in the KIRST producer namespace
 * {@link KirstNs#NS} (namespace-strict, no trailing slash). Every request field is optional; the
 * payer filters on whichever are supplied.
 */
@JacksonXmlRootElement(localName = "rta_teenused", namespace = KirstNs.NS)
public record RtaTeenusedRequest(
        @JacksonXmlProperty(localName = "request", namespace = KirstNs.NS)
        Request request) {

    /** {@code rta_teenusedRequestType} — the (all-optional) price-list query filters. */
    public record Request(
            @JacksonXmlProperty(localName = "teenusKood", namespace = KirstNs.NS)
            String teenusKood,

            @JacksonXmlProperty(localName = "teenusGrupp", namespace = KirstNs.NS)
            String teenusGrupp,

            @JacksonXmlProperty(localName = "teenusKuuluvus", namespace = KirstNs.NS)
            String teenusKuuluvus,

            @JacksonXmlProperty(localName = "tunnus1", namespace = KirstNs.NS)
            String tunnus1,

            @JacksonXmlProperty(localName = "tunnus2", namespace = KirstNs.NS)
            String tunnus2,

            @JacksonXmlProperty(localName = "kehtivusKp", namespace = KirstNs.NS)
            LocalDate kehtivusKp,

            @JacksonXmlProperty(localName = "muutusAlatesKp", namespace = KirstNs.NS)
            LocalDate muutusAlatesKp,

            @JacksonXmlProperty(localName = "muutusKuniKp", namespace = KirstNs.NS)
            LocalDate muutusKuniKp,

            @JacksonXmlProperty(localName = "loeteluAlatesKp", namespace = KirstNs.NS)
            LocalDate loeteluAlatesKp,

            @JacksonXmlProperty(localName = "loeteluKuniKp", namespace = KirstNs.NS)
            LocalDate loeteluKuniKp,

            @JacksonXmlProperty(localName = "teenusLoppKp", namespace = KirstNs.NS)
            LocalDate teenusLoppKp) {}

    /** Build a price-list query for a single service code. */
    public static RtaTeenusedRequest ofCode(String teenusKood, LocalDate kehtivusKp) {
        return new RtaTeenusedRequest(
                new Request(teenusKood, null, null, null, null, kehtivusKp, null, null, null, null, null));
    }

    /** Build a price-list query for a service group. */
    public static RtaTeenusedRequest ofGroup(String teenusGrupp, LocalDate kehtivusKp) {
        return new RtaTeenusedRequest(
                new Request(null, teenusGrupp, null, null, null, kehtivusKp, null, null, null, null, null));
    }
}
