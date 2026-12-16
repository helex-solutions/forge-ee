Logical: ImmunisationNotice
Id: immunisation-notice
Title: "Immunisation notice (message model)"
Description: "A notice of an immunisation to the national health information system, as meds hands it to the ledger. One entry of the request message of the event immunisation-notice (IXE.17 § The message)."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/message/notice/immunisation-notice"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false
* ^extension[0].url = "http://hl7.org/fhir/StructureDefinition/structuredefinition-type-characteristics"
* ^extension[0].valueCode = #can-be-target

* immunisationId 1..1 string "Immunisation" "The local id of the immunisation."
* patient 1..1 Reference "Patient" "Who was immunised."
* encounter 0..1 Reference "Encounter" "The encounter of the immunisation."
* vaccineCode 1..1 Coding "Vaccine" "The vaccine product."
* atc 1..1 Coding "ATC" "The vaccine's ATC code."
* lotNumber 0..1 string "Lot" "The vaccine lot number."
* expirationDate 0..1 date "Expires" "When the lot expires."
* doseNumber 0..1 integer "Dose number" "The dose's number in the series."
* seriesDoses 0..1 integer "Series doses" "How many doses the series has."
* targetDisease 0..* Coding "Target disease" "The diseases the vaccine protects against."
* occurrence 0..1 dateTime "Occurrence" "When the vaccine was given."
* site 0..1 Coding "Site" "Where on the body the vaccine was given."
* route 0..1 Coding "Route" "How the vaccine was given."
* performer 0..1 Reference "Performer" "Who gave the vaccine."
* location 0..1 Reference "Location" "Where the vaccine was given."
* reasonCode 0..1 Coding "Reason" "Why the vaccine was given, as its display."
* doseQuantity 0..1 BackboneElement "Dose quantity" "The amount of vaccine given."
* doseQuantity.value 1..1 decimal "Value" "The amount."
* doseQuantity.unit 0..1 string "Unit" "The unit of the amount."
* nextDoseDate 0..1 date "Next dose" "When the next dose is due."
* signingMethod 0..1 string "Signing method" "How the notice was signed; absent on a cancel."
* signedContainer 0..1 string "Signed container" "The signed container, as IxeSigning/{id}."
* nationalDocumentId 0..1 string "National document" "The national document id; empty on the first submit."
