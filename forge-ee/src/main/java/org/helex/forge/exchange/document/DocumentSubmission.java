package org.helex.forge.exchange.document;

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
 * Document submission (message model)
 *
 * <p>A clinical summary document handed to the national health information system, as cdr, nrs or
 * mat hands it to the ledger. One entry of the request message of the events discharge-summary,
 * nursing-summary and birth-summary (IXE.17 § The message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/document/document-submission")
public class DocumentSubmission extends ExchangeResource {
    /**
     * Summary
     *
     * <p>The local id of the summary.
     */
    private Long summaryId;

    /**
     * Document
     *
     * <p>The local document of the summary.
     */
    private Reference documentId;

    /**
     * Type
     *
     * <p>The summary type; absent on a withdraw.
     */
    private String type;

    /**
     * Template
     *
     * <p>The national template the document is built on.
     */
    private String templateId;

    /**
     * National document
     *
     * <p>The national document id, once there is one.
     */
    private String nationalDocumentId;

    /**
     * Bundle URL
     *
     * <p>Where the document Bundle is read, as /fhir/Composition/{id}/$document.
     */
    private String bundleUrl;

    /**
     * Header
     *
     * <p>The national header of the document, as the producer projected it.
     */
    private Header header;

    /**
     * Signing method
     *
     * <p>How the document is signed; absent on a withdraw.
     */
    private String signingMethod;

    /**
     * Signed container
     *
     * <p>The signed container, as IxeSigning/{id}.
     */
    private String signedContainer;

    /**
     * Header
     *
     * <p>The national header of the document, as the producer projected it.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Header extends BackboneElement {
        /**
         * Document type
         *
         * <p>The national document type code.
         */
        private String documentType;

        /**
         * Template root
         *
         * <p>The root of the national template id.
         */
        private String templateRoot;

        /**
         * Template
         *
         * <p>The national template id.
         */
        private String templateId;

        /**
         * Patient
         *
         * <p>The patient the document is about.
         */
        private Reference patient;

        /**
         * Mother
         *
         * <p>The mother, on a birth summary.
         */
        private Reference mother;

        /**
         * Encounter
         *
         * <p>The encounter the document belongs to.
         */
        private Reference encounter;

        /**
         * Author
         *
         * <p>Who authored the document, as a reference; the resolved national party travels in
         * authorParty.
         */
        private Reference author;

        /**
         * Provider subunit
         *
         * <p>The author's subunit.
         */
        private Reference providerSubunit;

        /**
         * Case type
         *
         * <p>The national case type.
         */
        private String caseType;

        /**
         * Case type system
         *
         * <p>The code system of the case type.
         */
        private String caseTypeSystem;

        /**
         * Case
         *
         * <p>The local id of the case.
         */
        private String caseId;

        /**
         * Case status
         *
         * <p>The status of the case.
         */
        private String caseStatus;

        /**
         * Case start
         *
         * <p>When the case started.
         */
        private OffsetDateTime caseStart;

        /**
         * Case end
         *
         * <p>When the case ended.
         */
        private OffsetDateTime caseEnd;

        /**
         * Bed-days
         *
         * <p>Inpatient bed-days of the case.
         */
        private Integer bedDays;

        /**
         * Urgency
         *
         * <p>The urgency code.
         */
        private String urgency;

        /**
         * Urgency display
         *
         * <p>The list's display of the urgency, where it differs from the stored one.
         */
        private String urgencyDisplay;

        /**
         * Way of arrival
         *
         * <p>The way-of-arrival code.
         */
        private String wayOfArrival;

        /**
         * Way of arrival display
         *
         * <p>The list's display of the way of arrival, where it differs from the stored one.
         */
        private String wayOfArrivalDisplay;

        /**
         * Discharge reason
         *
         * <p>The discharge reason code.
         */
        private String dischargeReason;

        /**
         * Discharge reason display
         *
         * <p>The list's display of the discharge reason, where it differs from the stored one.
         */
        private String dischargeReasonDisplay;

        /**
         * Discharge disposition
         *
         * <p>Where the patient went on discharge.
         */
        private String dischargeDisposition;

        /**
         * Condition at discharge
         *
         * <p>The condition-at-discharge code.
         */
        private String conditionAtDischarge;

        /**
         * Condition at discharge display
         *
         * <p>The list's display of the condition at discharge, where it differs from the stored one.
         */
        private String conditionAtDischargeDisplay;

        /**
         * Treatment type
         *
         * <p>The treatment type code.
         */
        private String treatmentType;

        /**
         * Treatment type display
         *
         * <p>The list's display of the treatment type, where it differs from the stored one.
         */
        private String treatmentTypeDisplay;

        /**
         * Treatment goal
         *
         * <p>The treatment goal code.
         */
        private String treatmentGoal;

        /**
         * Treatment goal display
         *
         * <p>The list's display of the treatment goal, where it differs from the stored one.
         */
        private String treatmentGoalDisplay;

        /**
         * Confidentiality
         *
         * <p>R when restricted, else N.
         */
        private String confidentiality;

        /**
         * Guardian flag
         *
         * <p>Whether the document is hidden from the guardian.
         */
        private Boolean guardianFlag;

        /**
         * Doctor flag
         *
         * <p>Whether the document is hidden from other doctors.
         */
        private Boolean doctorFlag;

        /**
         * Practitioner code
         *
         * <p>The responsible practitioner's national code.
         */
        private String practitionerCode;

        /**
         * Speciality
         *
         * <p>The responsible practitioner's speciality code.
         */
        private String speciality;

        /**
         * Provider code
         *
         * <p>The provider's registry code.
         */
        private String providerCode;

        /**
         * Author code
         *
         * <p>The author's national code.
         */
        private String authorCode;

        /**
         * Author speciality
         *
         * <p>The author's national speciality code.
         */
        private String authorSpeciality;

        /**
         * Patient identifier
         *
         * <p>The patient's national personal code.
         */
        private String patientIdentifier;

        /**
         * Document number
         *
         * <p>The local document number.
         */
        private String documentNumber;

        /**
         * Authored
         *
         * <p>When the document was signed off.
         */
        private OffsetDateTime authoredTime;

        /**
         * Main diagnosis
         *
         * <p>The main diagnosis of the case.
         */
        private MainDiagnosis mainDiagnosis;

        /**
         * Risk factors
         *
         * <p>The alert-organism carriage of the patient, on a nursing summary (RISK_FACTOR).
         */
        private RiskFactors riskFactors;

        /**
         * Author party
         *
         * <p>The author resolved as a national party, on a nursing summary — next to the author reference,
         * not in its place.
         */
        private AuthorParty authorParty;

        /**
         * Provider
         *
         * <p>The provider resolved as a national party, on a nursing summary.
         */
        private Provider provider;

        /**
         * Patient party
         *
         * <p>The patient resolved as a national party, on a nursing summary.
         */
        private PatientParty patientParty;

        /**
         * Findings
         *
         * <p>The coded nursing findings of the stay, on a nursing summary; absent parts left out.
         */
        private Findings findings;

        /**
         * Activities
         *
         * <p>The nurse's coded activities of the care-given section, on a nursing summary (NURSE_SUM).
         */
        private List<Activities> activities;

        /**
         * Main diagnosis
         *
         * <p>The main diagnosis of the case.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class MainDiagnosis extends BackboneElement {
            /**
             * Code
             *
             * <p>The diagnosis code.
             */
            private String code;

            /**
             * Display
             *
             * <p>The diagnosis display.
             */
            private String display;

            /**
             * Description
             *
             * <p>The diagnosis description.
             */
            private String description;

            /**
             * Statistical kind
             *
             * <p>The statistical kind of the diagnosis.
             */
            private String statisticalKind;

            /**
             * Diagnosis kind
             *
             * <p>The kind of the diagnosis, MAIN.
             */
            private String diagnosisKind;

            /**
             * Condition
             *
             * <p>The Condition the main diagnosis was read from, on a nursing summary.
             */
            private Reference condition;
        }

        /**
         * Risk factors
         *
         * <p>The alert-organism carriage of the patient, on a nursing summary (RISK_FACTOR).
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class RiskFactors extends BackboneElement {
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
        }

        /**
         * Author party
         *
         * <p>The author resolved as a national party, on a nursing summary — next to the author reference,
         * not in its place.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class AuthorParty extends BackboneElement {
            /**
             * Code
             *
             * <p>The author's national registry code.
             */
            private String code;

            /**
             * Speciality
             *
             * <p>The author's national speciality.
             */
            private Speciality speciality;

            /**
             * Given name
             *
             * <p>The author's given name.
             */
            private String given;

            /**
             * Family name
             *
             * <p>The author's family name.
             */
            private String family;

            /**
             * Speciality
             *
             * <p>The author's national speciality.
             */
            @Getter
            @Setter
            @Accessors(chain = true)
            public static class Speciality extends BackboneElement {
                /**
                 * Code
                 *
                 * <p>The speciality code.
                 */
                private String code;

                /**
                 * Display
                 *
                 * <p>The speciality name.
                 */
                private String display;
            }
        }

        /**
         * Provider
         *
         * <p>The provider resolved as a national party, on a nursing summary.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class Provider extends BackboneElement {
            /**
             * Code
             *
             * <p>The provider's registry code.
             */
            private String code;

            /**
             * Name
             *
             * <p>The provider's name.
             */
            private String name;

            /**
             * Address
             *
             * <p>The provider's address in the national address parts.
             */
            private Address address;

            /**
             * Address
             *
             * <p>The provider's address in the national address parts.
             */
            @Getter
            @Setter
            @Accessors(chain = true)
            public static class Address extends BackboneElement {
                /**
                 * Lines
                 *
                 * <p>The address lines.
                 */
                private List<String> lines;

                /**
                 * City
                 *
                 * <p>The city.
                 */
                private String city;

                /**
                 * County
                 *
                 * <p>The county.
                 */
                private String county;

                /**
                 * Postal code
                 *
                 * <p>The postal code.
                 */
                private String postalCode;

                /**
                 * Country
                 *
                 * <p>The country.
                 */
                private String country;
            }
        }

        /**
         * Patient party
         *
         * <p>The patient resolved as a national party, on a nursing summary.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class PatientParty extends BackboneElement {
            /**
             * Personal code
             *
             * <p>The patient's national personal code.
             */
            private String personalCode;

            /**
             * Gender
             *
             * <p>The patient's administrative gender.
             */
            private String gender;

            /**
             * Birth date
             *
             * <p>The patient's birth date as the Patient carries it; a string because it may be partial (YYYY,
             * YYYY-MM).
             */
            private String birthDate;

            /**
             * Given name
             *
             * <p>The patient's given name.
             */
            private String given;

            /**
             * Family name
             *
             * <p>The patient's family name.
             */
            private String family;

            /**
             * Languages
             *
             * <p>The patient's communication languages.
             */
            private List<String> languages;
        }

        /**
         * Findings
         *
         * <p>The coded nursing findings of the stay, on a nursing summary; absent parts left out.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class Findings extends BackboneElement {
            /**
             * Vitals
             *
             * <p>The latest vital signs and body measurements.
             */
            private Vitals vitals;

            /**
             * Braden
             *
             * <p>The latest Braden score.
             */
            private Integer braden;

            /**
             * Braden at
             *
             * <p>When the Braden score was assessed.
             */
            private OffsetDateTime bradenAt;

            /**
             * Wounds
             *
             * <p>The wounds of the stay.
             */
            private List<Wounds> wounds;

            /**
             * Devices
             *
             * <p>The devices used in the stay.
             */
            private List<Devices> devices;

            /**
             * Medicines
             *
             * <p>The medicines of the stay.
             */
            private List<Medicines> medicines;

            /**
             * Vitals
             *
             * <p>The latest vital signs and body measurements.
             */
            @Getter
            @Setter
            @Accessors(chain = true)
            public static class Vitals extends BackboneElement {
                /**
                 * Pulse
                 *
                 * <p>The pulse.
                 */
                private Pulse pulse;

                /**
                 * Systolic
                 *
                 * <p>The systolic blood pressure.
                 */
                private Systolic systolic;

                /**
                 * Diastolic
                 *
                 * <p>The diastolic blood pressure.
                 */
                private Diastolic diastolic;

                /**
                 * Temperature
                 *
                 * <p>The body temperature.
                 */
                private Temperature temperature;

                /**
                 * Respiration
                 *
                 * <p>The respiratory rate.
                 */
                private Respiration respiration;

                /**
                 * SpO2
                 *
                 * <p>The oxygen saturation.
                 */
                private Spo2 spo2;

                /**
                 * Height
                 *
                 * <p>The body height.
                 */
                private Height height;

                /**
                 * Weight
                 *
                 * <p>The body weight.
                 */
                private Weight weight;

                /**
                 * Pulse
                 *
                 * <p>The pulse.
                 */
                @Getter
                @Setter
                @Accessors(chain = true)
                public static class Pulse extends BackboneElement {
                    /**
                     * Value
                     *
                     * <p>The measured value.
                     */
                    private BigDecimal value;

                    /**
                     * Unit
                     *
                     * <p>The UCUM unit of the value.
                     */
                    private String unit;

                    /**
                     * At
                     *
                     * <p>When it was measured.
                     */
                    private OffsetDateTime at;
                }

                /**
                 * Systolic
                 *
                 * <p>The systolic blood pressure.
                 */
                @Getter
                @Setter
                @Accessors(chain = true)
                public static class Systolic extends BackboneElement {
                    /**
                     * Value
                     *
                     * <p>The measured value.
                     */
                    private BigDecimal value;

                    /**
                     * Unit
                     *
                     * <p>The UCUM unit of the value.
                     */
                    private String unit;

                    /**
                     * At
                     *
                     * <p>When it was measured.
                     */
                    private OffsetDateTime at;
                }

                /**
                 * Diastolic
                 *
                 * <p>The diastolic blood pressure.
                 */
                @Getter
                @Setter
                @Accessors(chain = true)
                public static class Diastolic extends BackboneElement {
                    /**
                     * Value
                     *
                     * <p>The measured value.
                     */
                    private BigDecimal value;

                    /**
                     * Unit
                     *
                     * <p>The UCUM unit of the value.
                     */
                    private String unit;

                    /**
                     * At
                     *
                     * <p>When it was measured.
                     */
                    private OffsetDateTime at;
                }

                /**
                 * Temperature
                 *
                 * <p>The body temperature.
                 */
                @Getter
                @Setter
                @Accessors(chain = true)
                public static class Temperature extends BackboneElement {
                    /**
                     * Value
                     *
                     * <p>The measured value.
                     */
                    private BigDecimal value;

                    /**
                     * Unit
                     *
                     * <p>The UCUM unit of the value.
                     */
                    private String unit;

                    /**
                     * At
                     *
                     * <p>When it was measured.
                     */
                    private OffsetDateTime at;
                }

                /**
                 * Respiration
                 *
                 * <p>The respiratory rate.
                 */
                @Getter
                @Setter
                @Accessors(chain = true)
                public static class Respiration extends BackboneElement {
                    /**
                     * Value
                     *
                     * <p>The measured value.
                     */
                    private BigDecimal value;

                    /**
                     * Unit
                     *
                     * <p>The UCUM unit of the value.
                     */
                    private String unit;

                    /**
                     * At
                     *
                     * <p>When it was measured.
                     */
                    private OffsetDateTime at;
                }

                /**
                 * SpO2
                 *
                 * <p>The oxygen saturation.
                 */
                @Getter
                @Setter
                @Accessors(chain = true)
                public static class Spo2 extends BackboneElement {
                    /**
                     * Value
                     *
                     * <p>The measured value.
                     */
                    private BigDecimal value;

                    /**
                     * Unit
                     *
                     * <p>The UCUM unit of the value.
                     */
                    private String unit;

                    /**
                     * At
                     *
                     * <p>When it was measured.
                     */
                    private OffsetDateTime at;
                }

                /**
                 * Height
                 *
                 * <p>The body height.
                 */
                @Getter
                @Setter
                @Accessors(chain = true)
                public static class Height extends BackboneElement {
                    /**
                     * Value
                     *
                     * <p>The measured value.
                     */
                    private BigDecimal value;

                    /**
                     * Unit
                     *
                     * <p>The UCUM unit of the value.
                     */
                    private String unit;

                    /**
                     * At
                     *
                     * <p>When it was measured.
                     */
                    private OffsetDateTime at;
                }

                /**
                 * Weight
                 *
                 * <p>The body weight.
                 */
                @Getter
                @Setter
                @Accessors(chain = true)
                public static class Weight extends BackboneElement {
                    /**
                     * Value
                     *
                     * <p>The measured value.
                     */
                    private BigDecimal value;

                    /**
                     * Unit
                     *
                     * <p>The UCUM unit of the value.
                     */
                    private String unit;

                    /**
                     * At
                     *
                     * <p>When it was measured.
                     */
                    private OffsetDateTime at;
                }
            }

            /**
             * Wounds
             *
             * <p>The wounds of the stay.
             */
            @Getter
            @Setter
            @Accessors(chain = true)
            public static class Wounds extends BackboneElement {
                /**
                 * Pressure ulcer
                 *
                 * <p>Whether the wound is a pressure ulcer.
                 */
                private Boolean pressureUlcer;

                /**
                 * Site
                 *
                 * <p>The body site code.
                 */
                private String site;

                /**
                 * Stage
                 *
                 * <p>The pressure-ulcer stage.
                 */
                private Integer stage;

                /**
                 * At
                 *
                 * <p>When the wound was recorded.
                 */
                private OffsetDateTime at;

                /**
                 * Label
                 *
                 * <p>The wound as text.
                 */
                private String label;
            }

            /**
             * Devices
             *
             * <p>The devices used in the stay.
             */
            @Getter
            @Setter
            @Accessors(chain = true)
            public static class Devices extends BackboneElement {
                /**
                 * Code
                 *
                 * <p>The device code.
                 */
                private String code;

                /**
                 * Display
                 *
                 * <p>The device display.
                 */
                private String display;

                /**
                 * Inserted
                 *
                 * <p>When the device was inserted.
                 */
                private OffsetDateTime insertedAt;

                /**
                 * Removed
                 *
                 * <p>When the device was removed.
                 */
                private OffsetDateTime removedAt;
            }

            /**
             * Medicines
             *
             * <p>The medicines of the stay.
             */
            @Getter
            @Setter
            @Accessors(chain = true)
            public static class Medicines extends BackboneElement {
                /**
                 * ATC
                 *
                 * <p>The ATC code.
                 */
                private String atc;

                /**
                 * Name
                 *
                 * <p>The medicine name.
                 */
                private String name;

                /**
                 * Dosage
                 *
                 * <p>The dosage as text.
                 */
                private String dosage;
            }
        }

        /**
         * Activities
         *
         * <p>The nurse's coded activities of the care-given section, on a nursing summary (NURSE_SUM).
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
             * <p>The note on the activity.
             */
            private String note;

            /**
             * Every
             *
             * <p>The number of units between activities.
             */
            private Integer every;

            /**
             * Unit
             *
             * <p>The unit of the frequency: d, wk or mo.
             */
            private String unit;
        }
    }
}
