package org.helex.forge.exchange.certificate;

import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Health certificate submission (message model)
 *
 * <p>A health certificate created, updated, suspended or cancelled at the national health
 * information system, as cdr hands it to the ledger; the certificate's Composition travels as an
 * entry of its own. One entry of the request message of the event health-certificate (IXE.17 § The
 * message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/certificate/health-certificate-submission")
public class HealthCertificateSubmission extends ExchangeResource {
    /**
     * Submission
     *
     * <p>The local id of the submission.
     */
    private Long submissionId;

    /**
     * Certificate
     *
     * <p>The local id of the certificate.
     */
    private Long certificateId;

    /**
     * National id
     *
     * <p>The national id of the certificate, once there is one.
     */
    private String nationalId;

    /**
     * National version
     *
     * <p>The national version of the certificate.
     */
    private String nationalVersion;

    /**
     * Reason
     *
     * <p>Why the certificate is suspended or cancelled.
     */
    private String reason;

    /**
     * Patient personal code
     *
     * <p>The patient's national personal code.
     */
    private String patientPersonalCode;

    /**
     * Purpose
     *
     * <p>What the certificate is for.
     */
    private String purpose;
}
