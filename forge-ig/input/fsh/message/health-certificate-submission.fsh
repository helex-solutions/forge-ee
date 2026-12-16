Logical: HealthCertificateSubmission
Id: health-certificate-submission
Title: "Health certificate submission (message model)"
Description: "A health certificate created, updated, suspended or cancelled at the national health information system, as cdr hands it to the ledger; the certificate's Composition travels as an entry of its own. One entry of the request message of the event health-certificate (IXE.17 § The message)."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/message/certificate/health-certificate-submission"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false
* ^extension[0].url = "http://hl7.org/fhir/StructureDefinition/structuredefinition-type-characteristics"
* ^extension[0].valueCode = #can-be-target

* submissionId 1..1 integer64 "Submission" "The local id of the submission."
* certificateId 0..1 integer64 "Certificate" "The local id of the certificate."
* nationalId 0..1 string "National id" "The national id of the certificate, once there is one."
* nationalVersion 0..1 string "National version" "The national version of the certificate."
* reason 0..1 string "Reason" "Why the certificate is suspended or cancelled."
* patientPersonalCode 0..1 string "Patient personal code" "The patient's national personal code."
* purpose 0..1 string "Purpose" "What the certificate is for."
