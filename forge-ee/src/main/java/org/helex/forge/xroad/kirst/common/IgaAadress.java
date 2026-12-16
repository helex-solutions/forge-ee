package org.helex.forge.xroad.kirst.common;

import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code igaAadressType} — a postal address as carried by KIRST operations: a country plus the
 * optional locality / street breakdown and the postal index. Shared value type (used both on the
 * request path, e.g. a card's mailing address, and on the read path, e.g. where an issued card was
 * sent). Fields carry the KIRST producer namespace {@link KirstNs#NS} for request-path qualification;
 * on the read path Jackson matches leniently by local name.
 *
 * @param riik      country ({@code riikType})
 * @param riikTekst free-text country (optional)
 * @param ehak      settlement classifier code (optional)
 * @param maakond   county, for a foreign address (optional)
 * @param linn      city, for a foreign address (optional)
 * @param tanav     street (optional)
 * @param maja      house number or farm name (optional)
 * @param korter    apartment number (optional)
 * @param indeks    postal index
 */
public record IgaAadress(
        @JacksonXmlProperty(localName = "riik", namespace = KirstNs.NS)
        String riik,

        @JacksonXmlProperty(localName = "riikTekst", namespace = KirstNs.NS)
        String riikTekst,

        @JacksonXmlProperty(localName = "ehak", namespace = KirstNs.NS)
        String ehak,

        @JacksonXmlProperty(localName = "maakond", namespace = KirstNs.NS)
        String maakond,

        @JacksonXmlProperty(localName = "linn", namespace = KirstNs.NS)
        String linn,

        @JacksonXmlProperty(localName = "tanav", namespace = KirstNs.NS)
        String tanav,

        @JacksonXmlProperty(localName = "maja", namespace = KirstNs.NS)
        String maja,

        @JacksonXmlProperty(localName = "korter", namespace = KirstNs.NS)
        String korter,

        @JacksonXmlProperty(localName = "indeks", namespace = KirstNs.NS)
        String indeks) {}
