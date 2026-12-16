Logical: DonorDataSet
Id: donor-data-set
Title: "Donor data set (message model)"
Description: "A donor's data set sent to the donation centre, as ixe hands it to the ledger. One entry of the request message of the event organ-donation.donor-data-set (IXE.17 § The message)."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/message/donation/donor-data-set"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false
* ^extension[0].url = "http://hl7.org/fhir/StructureDefinition/structuredefinition-type-characteristics"
* ^extension[0].valueCode = #can-be-target

* caseId 1..1 string "Case" "The local id of the donation case."
* version 0..1 string "Version" "The version of the data set sent."
