package org.helex.forge.exchange.donation;

import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Donor data set (message model)
 *
 * <p>A donor's data set sent to the donation centre, as ixe hands it to the ledger. One entry of
 * the request message of the event organ-donation.donor-data-set (IXE.17 § The message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/donation/donor-data-set")
public class DonorDataSet extends ExchangeResource {
    /**
     * Case
     *
     * <p>The local id of the donation case.
     */
    private String caseId;

    /**
     * Version
     *
     * <p>The version of the data set sent.
     */
    private String version;
}
