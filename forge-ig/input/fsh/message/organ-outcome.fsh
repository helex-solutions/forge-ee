Logical: OrganOutcome
Id: organ-outcome
Title: "Organ outcome (message model)"
Description: "The outcome of a donated organ as the donation centre reports it, received through the ledger. One entry of the request message of the event organ-donation.organ-outcome (IXE.17 § The message)."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/message/donation/organ-outcome"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false
* ^extension[0].url = "http://hl7.org/fhir/StructureDefinition/structuredefinition-type-characteristics"
* ^extension[0].valueCode = #can-be-target

* centreCaseId 1..1 string "Centre case" "The donation centre's id of the case."
* caseId 1..1 string "Case" "The local id of the donation case."
* organ 1..1 Coding "Organ" "The organ."
* laterality 0..1 string "Laterality" "Which side the organ is from."
* kind 1..1 string "Kind" "What happened to the organ."
* centre 0..1 string "Centre" "The centre that reported the outcome."
* at 0..1 dateTime "At" "When it happened."
* reason 0..1 string "Reason" "Why, where the outcome gives one."
