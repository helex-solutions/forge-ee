package org.helex.forge.exchange.donation;

import java.time.OffsetDateTime;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.datatype.Coding;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Organ outcome (message model)
 *
 * <p>The outcome of a donated organ as the donation centre reports it, received through the
 * ledger. One entry of the request message of the event organ-donation.organ-outcome (IXE.17 § The
 * message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/donation/organ-outcome")
public class OrganOutcome extends ExchangeResource {
    /**
     * Centre case
     *
     * <p>The donation centre's id of the case.
     */
    private String centreCaseId;

    /**
     * Case
     *
     * <p>The local id of the donation case.
     */
    private String caseId;

    /**
     * Organ
     *
     * <p>The organ.
     */
    private Coding organ;

    /**
     * Laterality
     *
     * <p>Which side the organ is from.
     */
    private String laterality;

    /**
     * Kind
     *
     * <p>What happened to the organ.
     */
    private String kind;

    /**
     * Centre
     *
     * <p>The centre that reported the outcome.
     */
    private String centre;

    /**
     * At
     *
     * <p>When it happened.
     */
    private OffsetDateTime at;

    /**
     * Reason
     *
     * <p>Why, where the outcome gives one.
     */
    private String reason;
}
