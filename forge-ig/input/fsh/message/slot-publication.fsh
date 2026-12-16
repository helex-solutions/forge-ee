Logical: SlotPublication
Id: slot-publication
Title: "Slot publication (message model)"
Description: "A schedule's slots published to or withdrawn from the national booking system, as flow hands it to the ledger. One entry of the request message of the event slot-publication (IXE.17 § The message)."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/message/registration/slot-publication"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false
* ^extension[0].url = "http://hl7.org/fhir/StructureDefinition/structuredefinition-type-characteristics"
* ^extension[0].valueCode = #can-be-target

* scheduleId 1..1 integer64 "Schedule" "The local id of the Schedule."
* healthcareService 0..1 Reference "Healthcare service" "The HealthcareService the schedule is for."
* practitioner 0..1 Reference "Practitioner" "The practitioner the schedule is for."
* location 0..1 Reference "Location" "Where the appointments happen."
* slotType 0..1 Reference "Slot type" "The type of the slots."
* nationalServiceCode 0..1 string "National service" "The national service code; absent on a withdraw."
* serviceDisplay 0..1 string "Service display" "The national service display."
* specialtyCode 0..1 string "Specialty" "The national specialty code."
* specialtyDisplay 0..1 string "Specialty display" "The national specialty display."
* referralRequired 0..1 boolean "Referral required" "Whether a booking needs a referral; absent on a withdraw."
* payers 0..* string "Payers" "Who pays for the appointments."
* paymentInstructions 0..1 string "Payment instructions" "How the patient pays."
* publicComment 0..1 string "Public comment" "A comment shown to the public."
* window 1..1 BackboneElement "Window" "The time window the publication covers."
* window.start 0..1 dateTime "Start" "When the window starts."
* window.end 0..1 dateTime "End" "When the window ends."
* slots 0..* BackboneElement "Slots" "The slots published; empty on a withdraw."
* slots.slotId 1..1 integer64 "Slot" "The local id of the slot."
* slots.start 1..1 dateTime "Start" "When the slot starts."
* slots.end 1..1 dateTime "End" "When the slot ends."
* slots.status 1..1 string "Status" "Whether the slot is free or busy."
* slots.visitType 1..1 string "Visit type" "The national visit type of the slot."
