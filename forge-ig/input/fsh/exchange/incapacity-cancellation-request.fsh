Logical: IncapacityCancellationRequest
Id: incapacity-cancellation-request
Title: "Incapacity cancellation request (exchange model)"
Description: "Withdraw a certificate the registry has accepted, because it should not have been issued."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-cancellation-request"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false

* idempotencyKey 1..1 string "Idempotency key" "As on registration: a retry re-sends the same key and the adapter replays the cached outcome."
* certificateId 1..1 integer64 "Certificate" "Local id of the certificate being cancelled."
* registryId 1..1 string "Registry id" "The identifier the registry assigned when it accepted the certificate."
* practitionerCode 0..1 string "Practitioner code" "The code the registry knows the cancelling practitioner by."
* practitionerSpeciality 0..1 string "Practitioner speciality" "The cancelling practitioner's speciality."
* cancellationReasonCode 1..1 string "Cancellation reason" "Why the certificate is being withdrawn."
