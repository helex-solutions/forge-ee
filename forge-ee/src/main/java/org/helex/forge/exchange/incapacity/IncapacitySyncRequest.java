package org.helex.forge.exchange.incapacity;

import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Incapacity status sync request (exchange model)
 *
 * <p>Ask the registry for the current status of one certificate it has accepted. Read-side, so no
 * idempotency key.
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-sync-request")
public class IncapacitySyncRequest extends ExchangeResource {
    /**
     * Registry id
     *
     * <p>The identifier the registry assigned when it accepted the certificate.
     */
    private String registryId;
}
