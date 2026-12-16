Logical: ReferralAnswer
Id: referral-answer
Title: "Referral answer (message model)"
Description: "The answer to an imported referral or e-consultation, as flow hands it to the ledger. One entry of the request message of the event referral-answer (IXE.17 § The message)."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/message/referral/referral-answer"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false
* ^extension[0].url = "http://hl7.org/fhir/StructureDefinition/structuredefinition-type-characteristics"
* ^extension[0].valueCode = #can-be-target

* exchangeId 1..1 integer64 "Exchange" "The local id of the national referral exchange."
* serviceRequestId 1..1 integer64 "Service request" "The local id of the ServiceRequest answered."
* nationalReferralNumber 1..1 string "National referral number" "The national number of the referral answered."
* answerKind 1..1 string "Answer kind" "Whether it is a consultation answer or a referral answer."
* patient 0..1 Reference "Patient" "Who was referred."
* encounter 0..1 Reference "Encounter" "The encounter the answer was written in."
* bundleUrl 1..1 string "Bundle URL" "Where the answer document is read, as /fhir/Composition/{id}/$document."
* nationalDocumentId 0..1 string "National document" "The national id of the answer document; correct only."
* signingMethod 1..1 string "Signing method" "How the answer was signed."
* signedContainer 0..1 string "Signed container" "The signed container, as IxeSigning/{id}."
