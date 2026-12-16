Logical: IncapacityFetchListRequest
Id: incapacity-fetch-list-request
Title: "Incapacity certificate list request (exchange model)"
Description: "Ask the registry for a patient's certificates, including any issued by another provider. Read-side, so it carries no idempotency key: repeating it is safe."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-fetch-list-request"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false

* patientIdCode 1..1 string "Patient national code" "The patient's national personal code, which is how the registry identifies a person."
* certificateType 0..1 string "Certificate type" "Narrow the list to one kind of certificate. Absent means every kind. The SPI record still calls this field tvlType."
* dateFrom 0..1 date "From" "Earliest exemption date to return."
* dateTo 0..1 date "Until" "Latest exemption date to return."
