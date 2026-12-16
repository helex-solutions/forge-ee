Logical: UnitFateReport
Id: unit-fate-report
Title: "Unit fate report (message model)"
Description: "The fate of a blood unit reported to the blood centre, as ixe hands it to the ledger. One entry of the request message of the event blood-unit-fate-report (IXE.17 § The message)."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/message/blood/unit-fate-report"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false
* ^extension[0].url = "http://hl7.org/fhir/StructureDefinition/structuredefinition-type-characteristics"
* ^extension[0].valueCode = #can-be-target

* din 1..1 string "DIN" "The donation identification number of the unit."
* productCode 0..1 string "Product" "The blood product code."
* fate 1..1 string "Fate" "Whether the unit was transfused, discarded or returned to the centre."
* at 0..1 dateTime "At" "When the fate was recorded."
* reason 0..1 string "Reason" "Why the unit was discarded or returned."
* hospital 1..1 string "Hospital" "The reporting hospital."
