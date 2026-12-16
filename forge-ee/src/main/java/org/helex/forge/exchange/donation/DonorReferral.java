package org.helex.forge.exchange.donation;

import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Donor referral (message model)
 *
 * <p>A potential organ donor referred to the donation centre, or the referral cancelled, as ixe
 * hands it to the ledger. One entry of the request message of the event
 * organ-donation.donor-referral (IXE.17 § The message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/donation/donor-referral")
public class DonorReferral extends ExchangeResource {
    /**
     * Case
     *
     * <p>The local id of the donation case.
     */
    private String caseId;

    /**
     * Reason
     *
     * <p>Why the referral is cancelled; cancel only.
     */
    private String reason;
}
