package org.helex.forge.exchange.incapacity;

import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Incapacity cancellation request (exchange model)
 *
 * <p>Withdraw a certificate the registry has accepted, because it should not have been issued.
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-cancellation-request")
public class IncapacityCancellationRequest extends ExchangeResource {
    /**
     * Idempotency key
     *
     * <p>As on registration: a retry re-sends the same key and the adapter replays the cached outcome.
     */
    private String idempotencyKey;

    /**
     * Certificate
     *
     * <p>Local id of the certificate being cancelled.
     */
    private Long certificateId;

    /**
     * Registry id
     *
     * <p>The identifier the registry assigned when it accepted the certificate.
     */
    private String registryId;

    /**
     * Practitioner code
     *
     * <p>The code the registry knows the cancelling practitioner by.
     */
    private String practitionerCode;

    /**
     * Practitioner speciality
     *
     * <p>The cancelling practitioner's speciality.
     */
    private String practitionerSpeciality;

    /**
     * Cancellation reason
     *
     * <p>Why the certificate is being withdrawn.
     */
    private String cancellationReasonCode;
}
