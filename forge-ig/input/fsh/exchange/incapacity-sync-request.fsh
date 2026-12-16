Logical: IncapacitySyncRequest
Id: incapacity-sync-request
Title: "Incapacity status sync request (exchange model)"
Description: "Ask the registry for the current status of one certificate it has accepted. Read-side, so no idempotency key."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-sync-request"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false

* registryId 1..1 string "Registry id" "The identifier the registry assigned when it accepted the certificate."
