package org.helex.forge.exchange.birth;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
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
 * Birth registration (message model)
 *
 * <p>A newborn's registration with the population register, as mat hands it to the ledger. One
 * entry of the request message of the event birth-registration (IXE.17 § The message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/birth/birth-registration")
public class BirthRegistration extends ExchangeResource {
    /**
     * Newborn record
     *
     * <p>The local newborn record, as NewbornRecord/{id}.
     */
    private Reference newbornRecord;

    /**
     * Newborn
     *
     * <p>The newborn's Patient.
     */
    private Reference newborn;

    /**
     * Birth
     *
     * <p>The facts of the birth.
     */
    private Birth birth;

    /**
     * Mother
     *
     * <p>The newborn's mother.
     */
    private Mother mother;

    /**
     * Attended by
     *
     * <p>Who attended the birth.
     */
    private AttendedBy attendedBy;

    /**
     * Birth
     *
     * <p>The facts of the birth.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Birth extends BackboneElement {
        /**
         * Born at
         *
         * <p>When the child was born.
         */
        private OffsetDateTime at;

        /**
         * Place
         *
         * <p>Where the child was born.
         */
        private Place place;

        /**
         * Birth order
         *
         * <p>The child's order within a multiple birth.
         */
        private Integer order;

        /**
         * Multiplicity
         *
         * <p>How many children were born in the delivery.
         */
        private Integer multiplicity;

        /**
         * Sex
         *
         * <p>The newborn's sex, as recorded.
         */
        private String sex;

        /**
         * Weight
         *
         * <p>Birth weight in grams.
         */
        private Integer weightGrams;

        /**
         * Length
         *
         * <p>Birth length in centimetres.
         */
        private BigDecimal lengthCm;

        /**
         * Gestation
         *
         * <p>Completed weeks of gestation.
         */
        private Integer gestationWeeks;

        /**
         * Live birth
         *
         * <p>Whether the child was born alive.
         */
        private Boolean liveBirth;

        /**
         * Place
         *
         * <p>Where the child was born.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class Place extends BackboneElement {
            /**
             * Provider
             *
             * <p>The provider the birth happened at.
             */
            private String provider;

            /**
             * Location
             *
             * <p>The ward of the birth.
             */
            private Reference location;
        }
    }

    /**
     * Mother
     *
     * <p>The newborn's mother.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Mother extends BackboneElement {
        /**
         * Personal code
         *
         * <p>The mother's national personal code, when she has one.
         */
        private String personalCode;

        /**
         * Name
         *
         * <p>The mother's name.
         */
        private Name name;

        /**
         * Name
         *
         * <p>The mother's name.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class Name extends BackboneElement {
            /**
             * Family name
             *
             * <p>The mother's family name.
             */
            private String family;

            /**
             * Given names
             *
             * <p>The mother's given names.
             */
            private List<String> given;
        }
    }

    /**
     * Attended by
     *
     * <p>Who attended the birth.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class AttendedBy extends BackboneElement {
        /**
         * Practitioner
         *
         * <p>The attending practitioner.
         */
        private Reference practitioner;

        /**
         * Name
         *
         * <p>The attending practitioner's name.
         */
        private String name;
    }
}
