Logical: IncapacityRegistryStatus
Id: incapacity-registry-status
Title: "Incapacity registry status (exchange model)"
Description: "The registry's current view of one certificate, answering a status sync."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-registry-status"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false

* registryStatus 1..1 string "Registry status" "The status the certificate holds in the registry."
* lastModified 0..1 instant "Last modified" "When the registry last changed the certificate."
