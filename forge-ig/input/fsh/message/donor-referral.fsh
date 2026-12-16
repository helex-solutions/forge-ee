Logical: DonorReferral
Id: donor-referral
Title: "Donor referral (message model)"
Description: "A potential organ donor referred to the donation centre, or the referral cancelled, as ixe hands it to the ledger. One entry of the request message of the event organ-donation.donor-referral (IXE.17 § The message)."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/message/donation/donor-referral"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false
* ^extension[0].url = "http://hl7.org/fhir/StructureDefinition/structuredefinition-type-characteristics"
* ^extension[0].valueCode = #can-be-target

* caseId 1..1 string "Case" "The local id of the donation case."
* reason 0..1 string "Reason" "Why the referral is cancelled; cancel only."
