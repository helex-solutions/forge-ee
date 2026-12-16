package org.helex.forge.xroad.ravimiregister.ingredient;

import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * WSDL {@code Toimeaine} — an active substance. Feeds {@code meds.substance} (SubstanceDefinition);
 * {@code id} is the source key referenced by {@code ATCToimeaine.toimeaineID} and
 * {@code PakendToimeaine.toimeaineID}.
 *
 * @param liik substance kind — {@code TAkuuluvus}: {@code maaramata} | {@code narkootiline} |
 *     {@code psuhhotroopne} (kept as the raw code; resolved to a tx concept by the adapter).
 * @param kordsus multiplicity flag.
 */
public record ActiveIngredient(
        @JacksonXmlProperty(localName = "id") Long id,
        @JacksonXmlProperty(localName = "nimiEesti") String nimiEesti,
        @JacksonXmlProperty(localName = "nimiInglise") String nimiInglise,
        @JacksonXmlProperty(localName = "nimiLadina") String nimiLadina,
        @JacksonXmlProperty(localName = "liik") String liik,
        @JacksonXmlProperty(localName = "kordsus") Boolean kordsus) {}
