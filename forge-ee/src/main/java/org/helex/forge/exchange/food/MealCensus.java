package org.helex.forge.exchange.food;

import java.time.LocalDate;
import java.util.List;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.datatype.BackboneElement;
import org.helex.forge.datatype.Reference;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Meal census (message model)
 *
 * <p>A ward's meal census for one meal to the food service, as pam hands it to the ledger. One
 * entry of the request message of the event meal-census (IXE.17 § The message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/food/meal-census")
public class MealCensus extends ExchangeResource {
    /**
     * Ward
     *
     * <p>The ward, as its Organization.
     */
    private Reference ward;

    /**
     * Service date
     *
     * <p>The day the meal is served.
     */
    private LocalDate serviceDate;

    /**
     * Meal
     *
     * <p>Which meal of the day.
     */
    private String meal;

    /**
     * Lines
     *
     * <p>One line per patient served.
     */
    private List<Lines> lines;

    /**
     * Lines
     *
     * <p>One line per patient served.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Lines extends BackboneElement {
        /**
         * Line
         *
         * <p>The id of the line.
         */
        private String lineId;

        /**
         * Room
         *
         * <p>The patient's room.
         */
        private String room;

        /**
         * Bed
         *
         * <p>The patient's bed.
         */
        private String bed;

        /**
         * Display token
         *
         * <p>The token shown on the tray instead of the name.
         */
        private String displayToken;

        /**
         * Diet
         *
         * <p>The diet codes.
         */
        private List<String> diet;

        /**
         * Texture
         *
         * <p>The texture codes.
         */
        private List<String> texture;

        /**
         * Exclusions
         *
         * <p>The excluded food codes.
         */
        private List<String> exclusions;

        /**
         * Supplements
         *
         * <p>The supplement codes.
         */
        private List<String> supplements;

        /**
         * Eating place
         *
         * <p>Where the patient eats.
         */
        private String eatingPlace;

        /**
         * Nil by mouth
         *
         * <p>Whether the patient must not eat.
         */
        private Boolean nilByMouth;

        /**
         * Amendment of
         *
         * <p>The line this one amends.
         */
        private String amendmentOf;
    }
}
