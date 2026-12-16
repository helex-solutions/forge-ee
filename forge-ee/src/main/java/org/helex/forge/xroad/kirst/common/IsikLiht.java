package org.helex.forge.xroad.kirst.common;

import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code isikLihtType} — a person's basic identity as carried by KIRST operations: the national id
 * plus (optionally) the name components. Shared across operations that name a person (card owner,
 * insured person, family doctor, …). Fields are marshalled in the KIRST producer namespace
 * {@link KirstNs#NS} so request-path elements are namespace-qualified; on the read path Jackson
 * matches leniently by local name.
 *
 * @param isikukood national identification code ({@code igaIsikukoodType})
 * @param perenimi  family name (optional)
 * @param eesnimi   given name (optional)
 */
public record IsikLiht(
        @JacksonXmlProperty(localName = "isikukood", namespace = KirstNs.NS)
        String isikukood,

        @JacksonXmlProperty(localName = "perenimi", namespace = KirstNs.NS)
        String perenimi,

        @JacksonXmlProperty(localName = "eesnimi", namespace = KirstNs.NS)
        String eesnimi) {

    /** Build an id-only person (name components left unset). */
    public static IsikLiht of(String isikukood) {
        return new IsikLiht(isikukood, null, null);
    }
}
