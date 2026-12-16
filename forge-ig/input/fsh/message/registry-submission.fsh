Logical: RegistrySubmission
Id: registry-submission
Title: "Registry submission (message model)"
Description: "A submission to a national registry, as ixe's registry dispatcher hands it to the ledger. One entry of the request message of the event registry-submission (IXE.17 § The message)."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/message/registry/registry-submission"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false
* ^extension[0].url = "http://hl7.org/fhir/StructureDefinition/structuredefinition-type-characteristics"
* ^extension[0].valueCode = #can-be-target

* submissionId 1..1 integer64 "Submission" "The local id of the registry submission."
* profileId 1..1 integer64 "Profile" "The local id of the registry profile."
