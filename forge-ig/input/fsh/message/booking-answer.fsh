Logical: BookingAnswer
Id: booking-answer
Title: "Booking answer (message model)"
Description: "The answer to a national booking, as flow hands it to the ledger. One entry of the request message of the event national-booking (IXE.17 § The message)."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/message/registration/booking-answer"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false
* ^extension[0].url = "http://hl7.org/fhir/StructureDefinition/structuredefinition-type-characteristics"
* ^extension[0].valueCode = #can-be-target

* nationalBookingId 1..1 string "National booking" "The national id of the booking answered."
* answers 0..1 string "Answers" "What the answer answers."
* appointmentId 0..1 integer64 "Appointment" "The local id of the appointment booked."
* slotId 0..1 integer64 "Slot" "The local id of the slot booked."
* status 0..1 string "Status" "The status of the booking."
* reason 0..1 string "Reason" "Why the booking was rejected or cancelled."
* heldUntil 0..1 dateTime "Held until" "Until when the slot is held."
* text 0..1 string "Text" "A message to the patient."
