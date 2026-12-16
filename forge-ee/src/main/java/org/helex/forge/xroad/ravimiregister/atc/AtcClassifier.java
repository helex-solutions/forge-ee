package org.helex.forge.xroad.ravimiregister.atc;

import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * WSDL {@code ATCKlassifikaator} — one ATC classification node with its localized names and the
 * active ingredients that sit under it. Feeds the tx {@code atc} CodeSystem
 * ({@code http://www.whocc.no/atc}); the ingredient links seed {@code meds} ATC↔substance edges.
 */
public record AtcClassifier(
        @JacksonXmlProperty(localName = "kood") String kood,
        @JacksonXmlProperty(localName = "nimiEesti") String nimiEesti,
        @JacksonXmlProperty(localName = "nimiInglise") String nimiInglise,
        @JacksonXmlProperty(localName = "nimiLadina") String nimiLadina,
        @JacksonXmlProperty(localName = "toimeained") Ingredients toimeained) {

    /** {@code ArrayOfATCToimeaine} — the active-ingredient references under this ATC node. */
    public record Ingredients(
            @JacksonXmlProperty(localName = "Item") @JacksonXmlElementWrapper(useWrapping = false)
            List<Ingredient> item) {}

    /** {@code ATCToimeaine} — a reference to a {@code toimeained} record plus its ordering. */
    public record Ingredient(
            @JacksonXmlProperty(localName = "toimeaineID") Long toimeaineId,
            @JacksonXmlProperty(localName = "jarjekorraNr") Integer jarjekorraNr) {}

    /** Never-null accessor for the contained ingredient references. */
    public List<Ingredient> ingredients() {
        return toimeained == null || toimeained.item() == null ? List.of() : toimeained.item();
    }
}
