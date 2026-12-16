package org.helex.forge.exchange.incapacity;

import java.time.OffsetDateTime;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Incapacity registry outcome (exchange model)
 *
 * <p>What the registry made of a write. Three shapes: accepted, rejected, or handed to the
 * transport and still in flight.
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-registry-outcome")
public class IncapacityRegistryOutcome extends ExchangeResource {
    /**
     * Accepted
     *
     * <p>True when the registry accepted the write. False covers both a rejection and a write still in
     * flight, so read it together with pending.
     */
    private Boolean success;

    /**
     * Rejection
     *
     * <p>Why the registry rejected the write, or why it could not be reached. Present only on a
     * rejection.
     */
    private String errorMessage;

    /**
     * Registry id
     *
     * <p>The identifier the registry assigned, on a registration it accepted.
     */
    private String registryId;

    /**
     * Registry status
     *
     * <p>The status the certificate now holds in the registry.
     */
    private String registryStatus;

    /**
     * Observed at
     *
     * <p>When this outcome was observed.
     */
    private OffsetDateTime timestamp;

    /**
     * Still in flight
     *
     * <p>True when the write was handed to the transport asynchronously and the outcome will arrive
     * later as an event. Local state must not advance on a pending outcome.
     */
    private Boolean pending;

    /**
     * Submission
     *
     * <p>The transport's request id, when it answered with one. Used to correlate the later outcome
     * event.
     */
    private Long submissionRef;
}
