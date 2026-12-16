package org.helex.forge.exchange.notice;

import java.time.OffsetDateTime;
import java.util.List;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.datatype.BackboneElement;
import org.helex.forge.datatype.CodeableConcept;
import org.helex.forge.datatype.Coding;
import org.helex.forge.datatype.Reference;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Death certificate (message model)
 *
 * <p>A medical certificate of death to the national health information system, as doc hands it to
 * the ledger. One entry of the request message of the event death-certificate (IXE.17 § The
 * message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/notice/death-certificate")
public class DeathCertificate extends ExchangeResource {
    /**
     * Document
     *
     * <p>The local id of the certificate document.
     */
    private String documentId;

    /**
     * Patient
     *
     * <p>Who died.
     */
    private Reference patient;

    /**
     * Encounter
     *
     * <p>The encounter the certificate was written in.
     */
    private Reference encounter;

    /**
     * Time of death
     *
     * <p>When the person died.
     */
    private OffsetDateTime deathTime;

    /**
     * Time found
     *
     * <p>When the body was found.
     */
    private OffsetDateTime foundTime;

    /**
     * Place
     *
     * <p>Where the person died.
     */
    private Place place;

    /**
     * Manner
     *
     * <p>The manner of death.
     */
    private CodeableConcept manner;

    /**
     * Determination method
     *
     * <p>How the cause of death was determined.
     */
    private Coding determinationMethod;

    /**
     * Cause author
     *
     * <p>Who determined the cause of death.
     */
    private Coding causeAuthor;

    /**
     * Causes
     *
     * <p>The lines of the cause of death.
     */
    private List<Causes> causes;

    /**
     * Autopsy
     *
     * <p>Whether an autopsy was done.
     */
    private String autopsy;

    /**
     * Perinatal
     *
     * <p>The perinatal part of the certificate.
     */
    private Perinatal perinatal;

    /**
     * Certifier
     *
     * <p>The doctor who certified the death.
     */
    private Reference certifier;

    /**
     * Signing method
     *
     * <p>How the notice was signed; absent on a cancel.
     */
    private String signingMethod;

    /**
     * Signed container
     *
     * <p>The signed container, as IxeSigning/{id}.
     */
    private String signedContainer;

    /**
     * National document
     *
     * <p>The national document id; empty on the first submit.
     */
    private String nationalDocumentId;

    /**
     * Place
     *
     * <p>Where the person died.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Place extends BackboneElement {
        /**
         * Code
         *
         * <p>The kind of place.
         */
        private Coding code;

        /**
         * Display
         *
         * <p>The kind of place as text.
         */
        private String display;

        /**
         * Address
         *
         * <p>The address of the place.
         */
        private Address address;

        /**
         * Institution
         *
         * <p>The institution the person died at.
         */
        private Organisation organisation;

        /**
         * Text
         *
         * <p>The place as free text.
         */
        private String text;

        /**
         * Address
         *
         * <p>The address of the place.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class Address extends BackboneElement {
            /**
             * County code
             *
             * <p>The county's administrative code.
             */
            private String countyCode;

            /**
             * County
             *
             * <p>The county.
             */
            private String county;

            /**
             * Municipality code
             *
             * <p>The municipality's administrative code.
             */
            private String municipalityCode;

            /**
             * Municipality
             *
             * <p>The municipality.
             */
            private String municipality;

            /**
             * Street
             *
             * <p>The street.
             */
            private String street;

            /**
             * House number
             *
             * <p>The house number.
             */
            private String houseNumber;

            /**
             * Postal code
             *
             * <p>The postal code.
             */
            private String postalCode;
        }

        /**
         * Institution
         *
         * <p>The institution the person died at.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class Organisation extends BackboneElement {
            /**
             * Organisation
             *
             * <p>The institution's Organization.
             */
            private Reference reference;

            /**
             * Type
             *
             * <p>The type of the reference.
             */
            private String type;

            /**
             * Unit
             *
             * <p>The ward.
             */
            private String unit;

            /**
             * Code
             *
             * <p>The institution's registry code.
             */
            private String code;

            /**
             * Name
             *
             * <p>The institution's name.
             */
            private String name;
        }
    }

    /**
     * Causes
     *
     * <p>The lines of the cause of death.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Causes extends BackboneElement {
        /**
         * Line
         *
         * <p>The line of the certificate.
         */
        private String line;

        /**
         * Code
         *
         * <p>The cause.
         */
        private Coding code;

        /**
         * Text
         *
         * <p>The cause as free text.
         */
        private String text;

        /**
         * Interval
         *
         * <p>The interval from onset to death.
         */
        private Interval interval;

        /**
         * Interval
         *
         * <p>The interval from onset to death.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class Interval extends BackboneElement {
            /**
             * Start
             *
             * <p>When the cause began.
             */
            private String start;

            /**
             * End
             *
             * <p>When the cause ended.
             */
            private String end;
        }
    }

    /**
     * Perinatal
     *
     * <p>The perinatal part of the certificate.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Perinatal extends BackboneElement {
        /**
         * Mother
         *
         * <p>The mother of the child.
         */
        private Mother mother;

        /**
         * Death timing
         *
         * <p>When the child died relative to birth.
         */
        private Coding deathTiming;

        /**
         * Macerated
         *
         * <p>Whether the stillborn child was macerated.
         */
        private Boolean macerated;

        /**
         * Newborn timing
         *
         * <p>The term of the birth.
         */
        private Coding newbornTiming;

        /**
         * Gestation
         *
         * <p>Completed weeks of gestation.
         */
        private Integer gestationWeeks;

        /**
         * Children born
         *
         * <p>How many children were born in the delivery.
         */
        private Integer childrenBorn;

        /**
         * Weight
         *
         * <p>Birth weight in grams.
         */
        private Integer weightGrams;

        /**
         * Mother
         *
         * <p>The mother of the child.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class Mother extends BackboneElement {
            /**
             * Patient
             *
             * <p>The mother's Patient.
             */
            private Reference reference;

            /**
             * Identifier
             *
             * <p>The mother's national identifier.
             */
            private String identifier;

            /**
             * Identifier root
             *
             * <p>The root of the mother's identifier.
             */
            private String identifierRoot;

            /**
             * Given name
             *
             * <p>The mother's given name.
             */
            private String given;

            /**
             * Family name
             *
             * <p>The mother's family name.
             */
            private String family;
        }
    }
}
