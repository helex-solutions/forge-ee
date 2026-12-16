package org.helex.forge.exchange.incapacity;

import java.time.LocalDate;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Incapacity closing request (exchange model)
 *
 * <p>Finalise a certificate: the exemption has ended and the registry should close it.
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-closing-request")
public class IncapacityClosingRequest extends ExchangeResource {
    /**
     * Idempotency key
     *
     * <p>As on registration: a retry re-sends the same key and the adapter replays the cached outcome.
     */
    private String idempotencyKey;

    /**
     * Certificate
     *
     * <p>Local id of the certificate being closed.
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
     * <p>The code the registry knows the closing practitioner by.
     */
    private String practitionerCode;

    /**
     * Practitioner speciality
     *
     * <p>The closing practitioner's speciality.
     */
    private String practitionerSpeciality;

    /**
     * Closing decision
     *
     * <p>What the practitioner decided when closing: fit to work, referred onward, and so on.
     */
    private String closingDecisionCode;

    /**
     * Closing decision date
     *
     * <p>When the closing decision was made.
     */
    private LocalDate closingDecisionDate;

    /**
     * Exempt until
     *
     * <p>Last day of the exemption as closed.
     */
    private LocalDate exemptionEndDate;
}
