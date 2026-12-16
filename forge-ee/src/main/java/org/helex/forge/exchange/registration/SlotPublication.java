package org.helex.forge.exchange.registration;

import java.time.OffsetDateTime;
import java.util.List;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.datatype.BackboneElement;
import org.helex.forge.datatype.Reference;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Slot publication (message model)
 *
 * <p>A schedule's slots published to or withdrawn from the national booking system, as flow hands
 * it to the ledger. One entry of the request message of the event slot-publication (IXE.17 § The
 * message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/registration/slot-publication")
public class SlotPublication extends ExchangeResource {
    /**
     * Schedule
     *
     * <p>The local id of the Schedule.
     */
    private Long scheduleId;

    /**
     * Healthcare service
     *
     * <p>The HealthcareService the schedule is for.
     */
    private Reference healthcareService;

    /**
     * Practitioner
     *
     * <p>The practitioner the schedule is for.
     */
    private Reference practitioner;

    /**
     * Location
     *
     * <p>Where the appointments happen.
     */
    private Reference location;

    /**
     * Slot type
     *
     * <p>The type of the slots.
     */
    private Reference slotType;

    /**
     * National service
     *
     * <p>The national service code; absent on a withdraw.
     */
    private String nationalServiceCode;

    /**
     * Service display
     *
     * <p>The national service display.
     */
    private String serviceDisplay;

    /**
     * Specialty
     *
     * <p>The national specialty code.
     */
    private String specialtyCode;

    /**
     * Specialty display
     *
     * <p>The national specialty display.
     */
    private String specialtyDisplay;

    /**
     * Referral required
     *
     * <p>Whether a booking needs a referral; absent on a withdraw.
     */
    private Boolean referralRequired;

    /**
     * Payers
     *
     * <p>Who pays for the appointments.
     */
    private List<String> payers;

    /**
     * Payment instructions
     *
     * <p>How the patient pays.
     */
    private String paymentInstructions;

    /**
     * Public comment
     *
     * <p>A comment shown to the public.
     */
    private String publicComment;

    /**
     * Window
     *
     * <p>The time window the publication covers.
     */
    private Window window;

    /**
     * Slots
     *
     * <p>The slots published; empty on a withdraw.
     */
    private List<Slots> slots;

    /**
     * Window
     *
     * <p>The time window the publication covers.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Window extends BackboneElement {
        /**
         * Start
         *
         * <p>When the window starts.
         */
        private OffsetDateTime start;

        /**
         * End
         *
         * <p>When the window ends.
         */
        private OffsetDateTime end;
    }

    /**
     * Slots
     *
     * <p>The slots published; empty on a withdraw.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Slots extends BackboneElement {
        /**
         * Slot
         *
         * <p>The local id of the slot.
         */
        private Long slotId;

        /**
         * Start
         *
         * <p>When the slot starts.
         */
        private OffsetDateTime start;

        /**
         * End
         *
         * <p>When the slot ends.
         */
        private OffsetDateTime end;

        /**
         * Status
         *
         * <p>Whether the slot is free or busy.
         */
        private String status;

        /**
         * Visit type
         *
         * <p>The national visit type of the slot.
         */
        private String visitType;
    }
}
