package org.helex.forge.exchange.incapacity;

import java.time.OffsetDateTime;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Incapacity registry status (exchange model)
 *
 * <p>The registry's current view of one certificate, answering a status sync.
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-registry-status")
public class IncapacityRegistryStatus extends ExchangeResource {
    /**
     * Registry status
     *
     * <p>The status the certificate holds in the registry.
     */
    private String registryStatus;

    /**
     * Last modified
     *
     * <p>When the registry last changed the certificate.
     */
    private OffsetDateTime lastModified;
}
