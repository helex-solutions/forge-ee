Logical: IncapacityClosingRequest
Id: incapacity-closing-request
Title: "Incapacity closing request (exchange model)"
Description: "Finalise a certificate: the exemption has ended and the registry should close it."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-closing-request"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false

* idempotencyKey 1..1 string "Idempotency key" "As on registration: a retry re-sends the same key and the adapter replays the cached outcome."
* certificateId 1..1 integer64 "Certificate" "Local id of the certificate being closed."
* registryId 1..1 string "Registry id" "The identifier the registry assigned when it accepted the certificate."
* practitionerCode 0..1 string "Practitioner code" "The code the registry knows the closing practitioner by."
* practitionerSpeciality 0..1 string "Practitioner speciality" "The closing practitioner's speciality."
* closingDecisionCode 1..1 string "Closing decision" "What the practitioner decided when closing: fit to work, referred onward, and so on."
* closingDecisionDate 1..1 date "Closing decision date" "When the closing decision was made."
* exemptionEndDate 1..1 date "Exempt until" "Last day of the exemption as closed."
