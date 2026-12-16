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
 * Cause of death notice (message model)
 *
 * <p>A cause of death notice (Surma põhjuse teatis, SPT 1, national document type 90) or perinatal
 * cause of death notice (Perinataalsurma põhjuse teatis, PSPT 1, type 91) to the national health
 * information system, as the cdr death case hands it to the ledger. One entry of the request
 * message of the event cause-of-death-notice (IXE.28.1 § Ledger contracts, IXE.17 § The message).
 * The operation, subject and idempotency key travel in the message header, not here.
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/notice/cause-of-death-notice")
public class CauseOfDeathNotice extends ExchangeResource {
    /**
     * Death case
     *
     * <p>The id of the cdr death case.
     */
    private String caseId;

    /**
     * Record
     *
     * <p>The id of the cdr cause of death notice record; the subject is CauseOfDeathNotice/{recordId}.
     */
    private String recordId;

    /**
     * Document
     *
     * <p>The local id of the doc envelope that holds the signed body.
     */
    private String documentId;

    /**
     * Patient
     *
     * <p>Who died.
     */
    private Reference patient;

    /**
     * Identifier
     *
     * <p>The person code the document is sent under; equals the death notice's when the case has one.
     */
    private Identifier identifier;

    /**
     * Perinatal
     *
     * <p>True builds PSPT 1, false SPT 1; decided by cdr from the age at death and stillbirth.
     */
    private Boolean perinatal;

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
     * Manner
     *
     * <p>The circumstance that led to the death (list …6.2.1.307).
     */
    private CodeableConcept manner;

    /**
     * Determination method
     *
     * <p>The basis the cause of death was determined on (list …6.2.1.308).
     */
    private Coding determinationMethod;

    /**
     * Cause author
     *
     * <p>Who determined the cause of death (list …6.2.1.309).
     */
    private Coding causeAuthor;

    /**
     * Causes
     *
     * <p>The lines of the cause of death: a…d and II (other significant conditions), or a…e on a
     * perinatal notice.
     */
    private List<Causes> causes;

    /**
     * Autopsy
     *
     * <p>not-performed | planned | performed.
     */
    private String autopsy;

    /**
     * Perinatal data
     *
     * <p>The perinatal part of the notice.
     */
    private PerinatalData perinatalData;

    /**
     * Certifier
     *
     * <p>The practitioner who established the cause of death: the caller.
     */
    private Reference certifier;

    /**
     * Death established elsewhere
     *
     * <p>Why the death notice precondition held when another provider, a portal or an ambulance card
     * established the death. Recorded, not sent.
     */
    private DeathEstablishedElsewhere deathEstablishedElsewhere;

    /**
     * Signing method
     *
     * <p>How the notice was signed; absent on a cancel.
     */
    private String signingMethod;

    /**
     * Signed container
     *
     * <p>The signed container, as IxeSigning/{id}, for a personal signing method.
     */
    private String signedContainer;

    /**
     * National document
     *
     * <p>The national document id; empty on the first submit.
     */
    private String nationalDocumentId;

    /**
     * Version
     *
     * <p>The national version of the document: 1 on submit, raised by one on correct.
     */
    private Integer version;

    /**
     * Cancel
     *
     * <p>Why the notice is cancelled; on a cancel only.
     */
    private Cancel cancel;

    /**
     * Identifier
     *
     * <p>The person code the document is sent under; equals the death notice's when the case has one.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Identifier extends BackboneElement {
        /**
         * Kind
         *
         * <p>estonian | foreign | stillborn | unknown.
         */
        private String kind;

        /**
         * Root
         *
         * <p>The OID of the code, by kind: …6.2.2.1, …6.2.2.16.&lt;country&gt;, …6.2.2.75 or …6.2.4.7.
         */
        private String root;

        /**
         * Value
         *
         * <p>The code itself: the HL7 V3 id extension of recordTarget/patientRole/id.
         */
        private String value;
    }

    /**
     * Causes
     *
     * <p>The lines of the cause of death: a…d and II (other significant conditions), or a…e on a
     * perinatal notice.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Causes extends BackboneElement {
        /**
         * Line
         *
         * <p>The line of the notice.
         */
        private String line;

        /**
         * Code
         *
         * <p>The cause, in RHK-10.
         */
        private Coding code;

        /**
         * Text
         *
         * <p>The cause as free text; the verbal diagnosis.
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
     * Perinatal data
     *
     * <p>The perinatal part of the notice.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class PerinatalData extends BackboneElement {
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

    /**
     * Death established elsewhere
     *
     * <p>Why the death notice precondition held when another provider, a portal or an ambulance card
     * established the death. Recorded, not sent.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class DeathEstablishedElsewhere extends BackboneElement {
        /**
         * Document
         *
         * <p>The document that established the death.
         */
        private Document document;

        /**
         * Person code
         *
         * <p>The person code that document names.
         */
        private String personCode;

        /**
         * Document
         *
         * <p>The document that established the death.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class Document extends BackboneElement {
            /**
             * Kind
             *
             * <p>The kind of that document.
             */
            private String kind;

            /**
             * National document
             *
             * <p>Its national document id, when known.
             */
            private String nationalDocumentId;

            /**
             * Institution
             *
             * <p>The institution that established the death, when known.
             */
            private String institution;
        }
    }

    /**
     * Cancel
     *
     * <p>Why the notice is cancelled; on a cancel only.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Cancel extends BackboneElement {
        /**
         * Ground
         *
         * <p>person-alive | unknown-person-reissue.
         */
        private String ground;

        /**
         * Reason
         *
         * <p>The free-text reason the national health IT centre requires on every cancel.
         */
        private String reason;

        /**
         * Removes death fact
         *
         * <p>Whether the message carries DEATH_NULLIFIED_REASON.
         */
        private Boolean removesDeathFact;

        /**
         * Application
         *
         * <p>The person's application to cancel; for person-alive only.
         */
        private Application application;

        /**
         * Application
         *
         * <p>The person's application to cancel; for person-alive only.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class Application extends BackboneElement {
            /**
             * Received
             *
             * <p>When the application was received.
             */
            private OffsetDateTime receivedAt;

            /**
             * Identity checked
             *
             * <p>Whether the applicant's identity document was checked.
             */
            private Boolean identityDocumentChecked;
        }
    }
}
