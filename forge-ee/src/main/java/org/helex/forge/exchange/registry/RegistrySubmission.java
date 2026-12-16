package org.helex.forge.exchange.registry;

import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Registry submission (message model)
 *
 * <p>A submission to a national registry, as ixe's registry dispatcher hands it to the ledger. One
 * entry of the request message of the event registry-submission (IXE.17 § The message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/registry/registry-submission")
public class RegistrySubmission extends ExchangeResource {
    /**
     * Submission
     *
     * <p>The local id of the registry submission.
     */
    private Long submissionId;

    /**
     * Profile
     *
     * <p>The local id of the registry profile.
     */
    private Long profileId;
}
