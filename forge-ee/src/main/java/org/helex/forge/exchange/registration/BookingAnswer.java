package org.helex.forge.exchange.registration;

import java.time.OffsetDateTime;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Booking answer (message model)
 *
 * <p>The answer to a national booking, as flow hands it to the ledger. One entry of the request
 * message of the event national-booking (IXE.17 § The message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/registration/booking-answer")
public class BookingAnswer extends ExchangeResource {
    /**
     * National booking
     *
     * <p>The national id of the booking answered.
     */
    private String nationalBookingId;

    /**
     * Answers
     *
     * <p>What the answer answers.
     */
    private String answers;

    /**
     * Appointment
     *
     * <p>The local id of the appointment booked.
     */
    private Long appointmentId;

    /**
     * Slot
     *
     * <p>The local id of the slot booked.
     */
    private Long slotId;

    /**
     * Status
     *
     * <p>The status of the booking.
     */
    private String status;

    /**
     * Reason
     *
     * <p>Why the booking was rejected or cancelled.
     */
    private String reason;

    /**
     * Held until
     *
     * <p>Until when the slot is held.
     */
    private OffsetDateTime heldUntil;

    /**
     * Text
     *
     * <p>A message to the patient.
     */
    private String text;
}
