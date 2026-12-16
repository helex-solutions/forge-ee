package org.helex.forge.exchange.blood;

import java.time.OffsetDateTime;
import java.util.List;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.datatype.Reference;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Adverse reaction report (message model)
 *
 * <p>An adverse transfusion reaction reported to the blood centre, as ixe hands it to the ledger.
 * One entry of the request message of the event blood-adverse-reaction-report (IXE.17 § The
 * message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/blood/adverse-reaction-report")
public class AdverseReactionReport extends ExchangeResource {
    /**
     * DIN
     *
     * <p>The donation identification number of the unit transfused.
     */
    private String din;

    /**
     * Product
     *
     * <p>The blood product code.
     */
    private String productCode;

    /**
     * Onset
     *
     * <p>When the reaction began.
     */
    private OffsetDateTime onset;

    /**
     * Signs
     *
     * <p>The signs of the reaction.
     */
    private List<String> signs;

    /**
     * Severity
     *
     * <p>How severe the reaction was.
     */
    private String severity;

    /**
     * Imputability
     *
     * <p>How likely the transfusion caused the reaction.
     */
    private String imputability;

    /**
     * Outcome
     *
     * <p>The outcome of the reaction.
     */
    private String outcome;

    /**
     * Reported by
     *
     * <p>Who reported the reaction.
     */
    private String reportedBy;

    /**
     * Hospital
     *
     * <p>The reporting hospital.
     */
    private String hospital;

    /**
     * Transfusion
     *
     * <p>The transfusion Procedure.
     */
    private Reference transfusion;
}
