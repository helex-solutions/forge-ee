Logical: AdverseReactionReport
Id: adverse-reaction-report
Title: "Adverse reaction report (message model)"
Description: "An adverse transfusion reaction reported to the blood centre, as ixe hands it to the ledger. One entry of the request message of the event blood-adverse-reaction-report (IXE.17 § The message)."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/message/blood/adverse-reaction-report"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false
* ^extension[0].url = "http://hl7.org/fhir/StructureDefinition/structuredefinition-type-characteristics"
* ^extension[0].valueCode = #can-be-target

* din 1..1 string "DIN" "The donation identification number of the unit transfused."
* productCode 0..1 string "Product" "The blood product code."
* onset 0..1 dateTime "Onset" "When the reaction began."
* signs 0..* string "Signs" "The signs of the reaction."
* severity 1..1 string "Severity" "How severe the reaction was."
* imputability 0..1 string "Imputability" "How likely the transfusion caused the reaction."
* outcome 0..1 string "Outcome" "The outcome of the reaction."
* reportedBy 0..1 string "Reported by" "Who reported the reaction."
* hospital 1..1 string "Hospital" "The reporting hospital."
* transfusion 1..1 Reference "Transfusion" "The transfusion Procedure."
