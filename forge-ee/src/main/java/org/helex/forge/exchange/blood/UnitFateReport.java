package org.helex.forge.exchange.blood;

import java.time.OffsetDateTime;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Unit fate report (message model)
 *
 * <p>The fate of a blood unit reported to the blood centre, as ixe hands it to the ledger. One
 * entry of the request message of the event blood-unit-fate-report (IXE.17 § The message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/blood/unit-fate-report")
public class UnitFateReport extends ExchangeResource {
    /**
     * DIN
     *
     * <p>The donation identification number of the unit.
     */
    private String din;

    /**
     * Product
     *
     * <p>The blood product code.
     */
    private String productCode;

    /**
     * Fate
     *
     * <p>Whether the unit was transfused, discarded or returned to the centre.
     */
    private String fate;

    /**
     * At
     *
     * <p>When the fate was recorded.
     */
    private OffsetDateTime at;

    /**
     * Reason
     *
     * <p>Why the unit was discarded or returned.
     */
    private String reason;

    /**
     * Hospital
     *
     * <p>The reporting hospital.
     */
    private String hospital;
}
