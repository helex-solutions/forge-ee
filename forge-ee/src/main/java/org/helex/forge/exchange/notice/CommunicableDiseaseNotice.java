package org.helex.forge.exchange.notice;

import java.time.LocalDate;
import java.util.List;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.datatype.BackboneElement;
import org.helex.forge.datatype.Coding;
import org.helex.forge.datatype.Identifier;
import org.helex.forge.datatype.Reference;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Communicable disease notice (message model)
 *
 * <p>A notice of a communicable disease to the health authority, as doc hands it to the ledger.
 * One entry of the request message of the event communicable-disease-notice (IXE.17 § The
 * message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/notice/communicable-disease-notice")
public class CommunicableDiseaseNotice extends ExchangeResource {
    /**
     * Document
     *
     * <p>The local id of the notice document.
     */
    private String documentId;

    /**
     * Kind
     *
     * <p>Whether the disease is suspected or confirmed.
     */
    private String kind;

    /**
     * Patient
     *
     * <p>Who has the disease.
     */
    private Reference patient;

    /**
     * Encounter
     *
     * <p>The encounter the notice was written in.
     */
    private Reference encounter;

    /**
     * Disease
     *
     * <p>The notified disease.
     */
    private DiseaseCode diseaseCode;

    /**
     * Onset
     *
     * <p>When the disease began.
     */
    private LocalDate onsetDate;

    /**
     * Diagnosed
     *
     * <p>When the disease was diagnosed.
     */
    private LocalDate diagnosisDate;

    /**
     * Confirmation method
     *
     * <p>How the diagnosis was confirmed.
     */
    private String confirmationMethod;

    /**
     * Lab results
     *
     * <p>The laboratory results that confirmed the diagnosis.
     */
    private List<LabResultDocuments> labResultDocuments;

    /**
     * Organism
     *
     * <p>The causative organism.
     */
    private Coding organism;

    /**
     * Admitted
     *
     * <p>The day the patient was admitted.
     */
    private LocalDate admittedAt;

    /**
     * Care episode
     *
     * <p>The national number of the care episode: its root as the urn:oid: system, the number as the
     * value.
     */
    private Identifier careEpisodeNumber;

    /**
     * Disease-specific
     *
     * <p>What the doctor entered for the disease.
     */
    private DiseaseSpecific diseaseSpecific;

    /**
     * Socio-economic status
     *
     * <p>The patient's socio-economic status.
     */
    private SocioEconomicStatus socioEconomicStatus;

    /**
     * Episode
     *
     * <p>The episode of care the notice belongs to.
     */
    private Reference episode;

    /**
     * Condition
     *
     * <p>The Condition the notice is about.
     */
    private Reference condition;

    /**
     * Author
     *
     * <p>Who authored the notice.
     */
    private Reference author;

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
     * Disease
     *
     * <p>The notified disease.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class DiseaseCode extends BackboneElement {
        /**
         * System
         *
         * <p>The code system of the disease code.
         */
        private String system;

        /**
         * Code
         *
         * <p>The disease code.
         */
        private String code;

        /**
         * Display
         *
         * <p>The disease display.
         */
        private String display;

        /**
         * List version
         *
         * <p>The version of the disease list.
         */
        private String listVersion;
    }

    /**
     * Lab results
     *
     * <p>The laboratory results that confirmed the diagnosis.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class LabResultDocuments extends BackboneElement {
        /**
         * Report
         *
         * <p>The DiagnosticReport of the result.
         */
        private Reference reference;

        /**
         * Document root
         *
         * <p>The root of the result document's national id.
         */
        private String documentRoot;

        /**
         * Document
         *
         * <p>The result document's national id.
         */
        private String documentId;

        /**
         * Confirmed on
         *
         * <p>The day the result confirmed the diagnosis.
         */
        private LocalDate confirmedOn;
    }

    /**
     * Disease-specific
     *
     * <p>What the doctor entered for the disease.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class DiseaseSpecific extends BackboneElement {
        /**
         * Immunisation status
         *
         * <p>The patient's immunisation against the disease.
         */
        private ImmunisationStatus immunisationStatus;

        /**
         * Pregnancy
         *
         * <p>The patient's pregnancy.
         */
        private Pregnancy pregnancy;

        /**
         * Route
         *
         * <p>How the disease was transmitted.
         */
        private Route route;

        /**
         * Travel
         *
         * <p>Travel before the disease began.
         */
        private List<Travel> travel;

        /**
         * Animal bite
         *
         * <p>An animal bite behind the disease.
         */
        private AnimalBite animalBite;

        /**
         * Immunisation status
         *
         * <p>The patient's immunisation against the disease.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class ImmunisationStatus extends BackboneElement {
            /**
             * Status
             *
             * <p>The immunisation status.
             */
            private String status;

            /**
             * Last dose
             *
             * <p>The day of the last dose.
             */
            private LocalDate lastDate;

            /**
             * Doses
             *
             * <p>How many doses were given.
             */
            private Integer doses;
        }

        /**
         * Pregnancy
         *
         * <p>The patient's pregnancy.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class Pregnancy extends BackboneElement {
            /**
             * Pregnant
             *
             * <p>Whether the patient is pregnant.
             */
            private Boolean pregnant;

            /**
             * Weeks
             *
             * <p>Completed weeks of pregnancy.
             */
            private Integer weeks;

            /**
             * Days
             *
             * <p>Days beyond the completed weeks.
             */
            private Integer days;
        }

        /**
         * Route
         *
         * <p>How the disease was transmitted.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class Route extends BackboneElement {
            /**
             * Kind
             *
             * <p>The kind of transmission route.
             */
            private String kind;

            /**
             * Code
             *
             * <p>The transmission route.
             */
            private Coding code;

            /**
             * Text
             *
             * <p>The route as free text.
             */
            private String text;
        }

        /**
         * Travel
         *
         * <p>Travel before the disease began.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class Travel extends BackboneElement {
            /**
             * Country
             *
             * <p>The country travelled to, alpha-3.
             */
            private String country;

            /**
             * From
             *
             * <p>When the stay began.
             */
            private LocalDate from;

            /**
             * To
             *
             * <p>When the stay ended.
             */
            private LocalDate to;
        }

        /**
         * Animal bite
         *
         * <p>An animal bite behind the disease.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class AnimalBite extends BackboneElement {
            /**
             * Kind
             *
             * <p>The kind of contact with the animal.
             */
            private String kind;

            /**
             * Date
             *
             * <p>When the bite happened.
             */
            private LocalDate date;

            /**
             * Species
             *
             * <p>The animal species.
             */
            private Coding species;

            /**
             * Place
             *
             * <p>Where the bite happened.
             */
            private String place;

            /**
             * Place code
             *
             * <p>The administrative code of the place.
             */
            private String placeEhak;

            /**
             * First visit
             *
             * <p>When the patient first sought care.
             */
            private LocalDate firstVisit;

            /**
             * Observed
             *
             * <p>Whether the animal was observed.
             */
            private String observed;
        }
    }

    /**
     * Socio-economic status
     *
     * <p>The patient's socio-economic status.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class SocioEconomicStatus extends BackboneElement {
        /**
         * Status
         *
         * <p>The socio-economic status.
         */
        private Coding status;

        /**
         * Occupation
         *
         * <p>The patient's occupation.
         */
        private Coding occupation;

        /**
         * Workplace
         *
         * <p>The patient's workplace.
         */
        private String workplace;

        /**
         * School
         *
         * <p>The patient's school.
         */
        private String school;
    }
}
