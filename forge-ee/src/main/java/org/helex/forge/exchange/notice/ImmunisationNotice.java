package org.helex.forge.exchange.notice;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.List;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.datatype.BackboneElement;
import org.helex.forge.datatype.Coding;
import org.helex.forge.datatype.Reference;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Immunisation notice (message model)
 *
 * <p>A notice of an immunisation to the national health information system, as meds hands it to
 * the ledger. One entry of the request message of the event immunisation-notice (IXE.17 § The
 * message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/notice/immunisation-notice")
public class ImmunisationNotice extends ExchangeResource {
    /**
     * Immunisation
     *
     * <p>The local id of the immunisation.
     */
    private String immunisationId;

    /**
     * Patient
     *
     * <p>Who was immunised.
     */
    private Reference patient;

    /**
     * Encounter
     *
     * <p>The encounter of the immunisation.
     */
    private Reference encounter;

    /**
     * Vaccine
     *
     * <p>The vaccine product.
     */
    private Coding vaccineCode;

    /**
     * ATC
     *
     * <p>The vaccine's ATC code.
     */
    private Coding atc;

    /**
     * Lot
     *
     * <p>The vaccine lot number.
     */
    private String lotNumber;

    /**
     * Expires
     *
     * <p>When the lot expires.
     */
    private LocalDate expirationDate;

    /**
     * Dose number
     *
     * <p>The dose's number in the series.
     */
    private Integer doseNumber;

    /**
     * Series doses
     *
     * <p>How many doses the series has.
     */
    private Integer seriesDoses;

    /**
     * Target disease
     *
     * <p>The diseases the vaccine protects against.
     */
    private List<Coding> targetDisease;

    /**
     * Occurrence
     *
     * <p>When the vaccine was given.
     */
    private OffsetDateTime occurrence;

    /**
     * Site
     *
     * <p>Where on the body the vaccine was given.
     */
    private Coding site;

    /**
     * Route
     *
     * <p>How the vaccine was given.
     */
    private Coding route;

    /**
     * Performer
     *
     * <p>Who gave the vaccine.
     */
    private Reference performer;

    /**
     * Location
     *
     * <p>Where the vaccine was given.
     */
    private Reference location;

    /**
     * Reason
     *
     * <p>Why the vaccine was given, as its display.
     */
    private Coding reasonCode;

    /**
     * Dose quantity
     *
     * <p>The amount of vaccine given.
     */
    private DoseQuantity doseQuantity;

    /**
     * Next dose
     *
     * <p>When the next dose is due.
     */
    private LocalDate nextDoseDate;

    /**
     * Signing method
     *
     * <p>How the notice was signed; absent on a cancel.
     */
    private String signingMethod;

    /**
     * Signed container
     *
     * <p>The signed container, as IxeSigning/{id}.
     */
    private String signedContainer;

    /**
     * National document
     *
     * <p>The national document id; empty on the first submit.
     */
    private String nationalDocumentId;

    /**
     * Dose quantity
     *
     * <p>The amount of vaccine given.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class DoseQuantity extends BackboneElement {
        /**
         * Value
         *
         * <p>The amount.
         */
        private BigDecimal value;

        /**
         * Unit
         *
         * <p>The unit of the amount.
         */
        private String unit;
    }
}
