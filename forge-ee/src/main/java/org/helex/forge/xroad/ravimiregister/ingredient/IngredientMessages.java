package org.helex.forge.xroad.ravimiregister.ingredient;

import java.time.LocalDate;
import java.util.List;
import org.helex.forge.xroad.ravimiregister.common.Kuupaev;
import org.helex.forge.xroad.ravimiregister.common.Ravimiregister;
import org.helex.forge.xroad.ravimiregister.common.StringItems;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/** Wire messages for the active-ingredient domain ({@code toimeained} / {@code toimeainedByIDArray}). */
public final class IngredientMessages {

    private IngredientMessages() {}

    @JacksonXmlRootElement(localName = Ravimiregister.Service.INGREDIENT_CHANGES, namespace = Ravimiregister.NS)
    public record ChangesRequest(
            @JacksonXmlProperty(localName = "keha") Kuupaev keha) {
        public static ChangesRequest since(LocalDate date) {
            return new ChangesRequest(Kuupaev.since(date));
        }

        public static ChangesRequest all() {
            return new ChangesRequest(Kuupaev.none());
        }
    }

    public record ChangesResponse(
            @JacksonXmlProperty(localName = "keha") StringItems keha) {
        public List<String> ids() {
            return keha == null ? List.of() : keha.ids();
        }
    }

    @JacksonXmlRootElement(localName = Ravimiregister.Service.INGREDIENT_DETAILS, namespace = Ravimiregister.NS)
    public record DetailsRequest(
            @JacksonXmlProperty(localName = "keha") StringItems keha) {
        public static DetailsRequest of(List<String> ids) {
            return new DetailsRequest(StringItems.of(ids));
        }
    }

    public record DetailsResponse(
            @JacksonXmlProperty(localName = "keha") Items keha) {
        public List<ActiveIngredient> items() {
            return keha == null || keha.item() == null ? List.of() : keha.item();
        }
    }

    /** {@code ArrayOfToimeaine}. */
    public record Items(
            @JacksonXmlProperty(localName = "Item") @JacksonXmlElementWrapper(useWrapping = false)
            List<ActiveIngredient> item) {}
}
