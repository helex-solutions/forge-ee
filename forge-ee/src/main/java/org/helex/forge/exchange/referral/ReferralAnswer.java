package org.helex.forge.exchange.referral;

import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.datatype.Reference;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Referral answer (message model)
 *
 * <p>The answer to an imported referral or e-consultation, as flow hands it to the ledger. One
 * entry of the request message of the event referral-answer (IXE.17 § The message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/referral/referral-answer")
public class ReferralAnswer extends ExchangeResource {
    /**
     * Exchange
     *
     * <p>The local id of the national referral exchange.
     */
    private Long exchangeId;

    /**
     * Service request
     *
     * <p>The local id of the ServiceRequest answered.
     */
    private Long serviceRequestId;

    /**
     * National referral number
     *
     * <p>The national number of the referral answered.
     */
    private String nationalReferralNumber;

    /**
     * Answer kind
     *
     * <p>Whether it is a consultation answer or a referral answer.
     */
    private String answerKind;

    /**
     * Patient
     *
     * <p>Who was referred.
     */
    private Reference patient;

    /**
     * Encounter
     *
     * <p>The encounter the answer was written in.
     */
    private Reference encounter;

    /**
     * Bundle URL
     *
     * <p>Where the answer document is read, as /fhir/Composition/{id}/$document.
     */
    private String bundleUrl;

    /**
     * National document
     *
     * <p>The national id of the answer document; correct only.
     */
    private String nationalDocumentId;

    /**
     * Signing method
     *
     * <p>How the answer was signed.
     */
    private String signingMethod;

    /**
     * Signed container
     *
     * <p>The signed container, as IxeSigning/{id}.
     */
    private String signedContainer;
}
