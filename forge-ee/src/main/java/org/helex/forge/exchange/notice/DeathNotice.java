package org.helex.forge.exchange.notice;

import java.time.OffsetDateTime;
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
 * Death notice (message model)
 *
 * <p>A death notice (Surmateatis, ST 1, national document type 89) to the national health
 * information system, as the cdr death case hands it to the ledger. One entry of the request
 * message of the event death-notice (IXE.28.1 § Ledger contracts, IXE.17 § The message). The
 * operation, subject and idempotency key travel in the message header, not here.
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/notice/death-notice")
public class DeathNotice extends ExchangeResource {
    /**
     * Death case
     *
     * <p>The id of the cdr death case.
     */
    private String caseId;

    /**
     * Record
     *
     * <p>The id of the cdr death notice record; the subject is DeathNotice/{recordId}.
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
     * <p>The person code the document is sent under, fixed on the record at its first sign-off and
     * never re-keyed.
     */
    private Identifier identifier;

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
     * Identification
     *
     * <p>The identity document the deceased was identified by (ST section ID); mandatory for a foreign
     * deceased, not filled for an Estonian personal code.
     */
    private Identification identification;

    /**
     * Establisher
     *
     * <p>The practitioner who established the death: the caller.
     */
    private Reference establisher;

    /**
     * Establisher role
     *
     * <p>doctor | nurse (author type list …6.2.2.15); a nurse only with the nursing-care privilege.
     */
    private String establisherRole;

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
     * <p>The person code the document is sent under, fixed on the record at its first sign-off and
     * never re-keyed.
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
         * <p>The kind of place, on the list Suremispaik.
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
         * <p>The address of the place, to municipality level at least.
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
         * <p>The address of the place, to municipality level at least.
         */
        @Getter
        @Setter
        @Accessors(chain = true)
        public static class Address extends BackboneElement {
            /**
             * County code
             *
             * <p>The county's EHAK code.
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
             * <p>The municipality's EHAK code.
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
     * Identification
     *
     * <p>The identity document the deceased was identified by (ST section ID); mandatory for a foreign
     * deceased, not filled for an Estonian personal code.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Identification extends BackboneElement {
        /**
         * Document kind
         *
         * <p>The kind of identity document, on the list Isikut tõendav dokument.
         */
        private Coding documentKind;

        /**
         * Document number
         *
         * <p>The number of the identity document.
         */
        private String documentNumber;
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
