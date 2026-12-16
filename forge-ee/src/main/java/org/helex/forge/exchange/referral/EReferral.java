package org.helex.forge.exchange.referral;

import java.time.LocalDate;
import java.util.List;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.datatype.BackboneElement;
import org.helex.forge.datatype.Coding;
import org.helex.forge.datatype.Reference;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * E-referral (message model)
 *
 * <p>An e-referral or e-consultation request to the national health information system, as flow
 * hands it to the ledger. One entry of the request message of the event e-referral (IXE.17 § The
 * message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/referral/e-referral")
public class EReferral extends ExchangeResource {
    /**
     * Exchange
     *
     * <p>The local id of the national referral exchange.
     */
    private Long exchangeId;

    /**
     * Service request
     *
     * <p>The local id of the ServiceRequest.
     */
    private Long serviceRequestId;

    /**
     * Patient
     *
     * <p>Who is referred.
     */
    private Reference patient;

    /**
     * Encounter
     *
     * <p>The encounter the referral was written in.
     */
    private Reference encounter;

    /**
     * Kind
     *
     * <p>Whether it is an e-referral or an e-consultation.
     */
    private String kind;

    /**
     * Service request URL
     *
     * <p>Where the ServiceRequest is read, as /fhir/ServiceRequest/{id}.
     */
    private String serviceRequestUrl;

    /**
     * Supporting information
     *
     * <p>What the referral carries with it.
     */
    private List<Reference> supportingInfo;

    /**
     * National referral number
     *
     * <p>The national number of the referral, once there is one.
     */
    private String nationalReferralNumber;

    /**
     * Reason
     *
     * <p>Why the operation was requested.
     */
    private String reason;

    /**
     * Anamnesis
     *
     * <p>The anamnesis of the referral; submit only.
     */
    private String anamnesis;

    /**
     * Nursing
     *
     * <p>The nursing block of a nursing care referral; submit only.
     */
    private Nursing nursing;

    /**
     * Signing method
     *
     * <p>How the referral was signed; submit only.
     */
    private String signingMethod;

    /**
     * Signed container
     *
     * <p>The signed container, as IxeSigning/{id}.
     */
    private String signedContainer;

    /**
     * Nursing
     *
     * <p>The nursing block of a nursing care referral; submit only.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Nursing extends BackboneElement {
        /**
         * Assessed on
         *
         * <p>When the patient was assessed.
         */
        private LocalDate assessedOn;

        /**
         * Activities
         *
         * <p>The nursing activities the patient needs.
         */
        private List<Activities> activities;

        /**
         * MRSA
         *
         * <p>MRSA carriage: yes, no or unknown.
         */
        private String mrsa;

        /**
         * ESBL
         *
         * <p>ESBL carriage: yes, no or unknown.
         */
        private String esbl;

        /**
         * Oral problems
         *
         * <p>Whether the patient has oral problems.
         */
        private Boolean oralProblems;

        /**
         * Oral problems note
         *
         * <p>A note on the oral problems.
         */
        private String oralProblemsNote;

        /**
         * Tobacco
         *
         * <p>The patient's tobacco use.
         */
        private Coding tobacco;

        /**
         * AUDIT score
         *
         * <p>The patient's AUDIT score.
         */
        private Integer auditScore;

        /**
         * Substance use
         *
         * <p>Whether the patient uses other substances.
         */
        private Boolean substanceUse;

        /**
         * Activities
         *
         * <p>The nursing activities the patient needs.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class Activities extends BackboneElement {
            /**
             * Code
             *
             * <p>The activity code.
             */
            private String code;

            /**
             * Display
             *
             * <p>The activity display.
             */
            private String display;

            /**
             * Note
             *
             * <p>A note on the activity.
             */
            private String note;

            /**
             * Frequency
             *
             * <p>How often the activity is done.
             */
            private Every every;

            /**
             * Frequency
             *
             * <p>How often the activity is done.
             */
            @Getter
            @Setter
            @Accessors(chain = true)
            public static class Every extends BackboneElement {
                /**
                 * Value
                 *
                 * <p>The number of units between activities.
                 */
                private Integer value;

                /**
                 * Unit
                 *
                 * <p>The unit of the frequency.
                 */
                private String unit;
            }
        }
    }
}
