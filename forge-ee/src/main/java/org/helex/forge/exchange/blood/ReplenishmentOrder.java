package org.helex.forge.exchange.blood;

import java.time.OffsetDateTime;
import java.util.List;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.datatype.BackboneElement;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Replenishment order (message model)
 *
 * <p>A blood stock replenishment order to the blood centre, as bld hands it to the ledger. One
 * entry of the request message of the event blood-replenishment-order (IXE.17 § The message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/blood/replenishment-order")
public class ReplenishmentOrder extends ExchangeResource {
    /**
     * Order
     *
     * <p>The local id of the order.
     */
    private Long orderId;

    /**
     * Identifier
     *
     * <p>The order's business identifier.
     */
    private String identifier;

    /**
     * Hospital
     *
     * <p>The ordering hospital.
     */
    private String hospital;

    /**
     * Lines
     *
     * <p>The products ordered.
     */
    private List<Lines> lines;

    /**
     * Priority
     *
     * <p>The priority of the order; routine by default.
     */
    private String priority;

    /**
     * Needed by
     *
     * <p>When the units are needed.
     */
    private OffsetDateTime neededBy;

    /**
     * For patient
     *
     * <p>The patient the order is for.
     */
    private ForPatient forPatient;

    /**
     * Lines
     *
     * <p>The products ordered.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Lines extends BackboneElement {
        /**
         * Product
         *
         * <p>The blood product code.
         */
        private String productCode;

        /**
         * ABO
         *
         * <p>The ABO group.
         */
        private String abo;

        /**
         * RhD
         *
         * <p>The RhD type.
         */
        private String rhd;

        /**
         * Quantity
         *
         * <p>How many units, at least one.
         */
        private Integer quantity;

        /**
         * Requirements
         *
         * <p>Special requirements of the units.
         */
        private List<String> requirements;
    }

    /**
     * For patient
     *
     * <p>The patient the order is for.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class ForPatient extends BackboneElement {
        /**
         * Pseudonym
         *
         * <p>The patient's pseudonym.
         */
        private String pseudonym;

        /**
         * Requirements
         *
         * <p>The patient's transfusion requirements.
         */
        private List<String> requirements;
    }
}
