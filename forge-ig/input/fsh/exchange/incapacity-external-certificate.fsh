Logical: IncapacityExternalCertificate
Id: incapacity-external-certificate
Title: "Externally issued incapacity certificate (exchange model)"
Description: "A certificate read back from the registry, which may have been issued by a different provider. Read-only: nothing local is derived from it beyond display."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-external-certificate"
* ^version = "0.2.0"
* ^status = #draft
* ^experimental = false

// Element order and names mirror the CDR SPI's ExternalCertificate record component for
// component, so the two can be diffed by eye and by a parity test in the consuming
// application. This model carried 9 of the SPI's 27 fields when it was first authored; typing
// the read-back direction against it would have dropped the other 18 — among them every
// field IXE.16 GAP-14 was about. An exchange payload is JSON on a message bus, so unlike
// the wire models this order is for readers, not for a validator.

* registryId 1..1 string "Registry id" "The identifier the registry holds this certificate under."
* certificateNumber 0..1 string "Certificate number" "The number printed on the certificate."
* certificateType 0..1 string "Certificate type" "Which kind of certificate it is. The SPI record still calls this field tvlType."
* reasonCode 0..1 string "Reason" "Why the patient was exempt from work."
* exemptionStartDate 0..1 date "Exempt from" "First day of the exemption."
* exemptionEndDate 0..1 date "Exempt until" "Last day of the exemption, where it has ended."
* diagnosisCode 0..1 string "Diagnosis" "The diagnosis underlying the exemption."
* issuingOrganisation 0..1 string "Issued by (organisation)" "The organisation that issued the certificate."
* issuingOrganisationCode 0..1 string "Issuing organisation code" "The registry's code for the issuing organisation."
* issuingPractitioner 0..1 string "Issued by (practitioner)" "The practitioner who issued the certificate."
* issuingPractitionerName 0..1 string "Issuing practitioner name" "The issuing practitioner's name as the registry holds it."
* issuingPractitionerSpeciality 0..1 string "Issuing practitioner speciality" "The speciality the issuing practitioner acted under."
* registryStatus 0..1 string "Registry status" "The status the certificate holds in the registry."
* subjectIdCode 0..1 string "Subject id code" "National personal code of the person the certificate was issued for."
* subjectName 0..1 string "Subject name" "Name of the person the certificate was issued for."
* caredPersonIdCode 0..1 string "Cared-for person id code" "National personal code of the dependent being cared for, on a care certificate."
* caredPersonName 0..1 string "Cared-for person name" "Name of the dependent being cared for."
* caredPersonBirthDate 0..1 date "Cared-for person birth date" "Birth date of the dependent being cared for."
* primaryRegistryId 0..1 string "Primary certificate registry id" "Registry id of the first certificate in the series, where this one continues another."
* workAccidentDate 0..1 date "Work accident date" "When the work accident happened, where the exemption follows one."
* childbirthDate 0..1 date "Childbirth date" "When the birth happened, on a maternity certificate."
* nonComplianceDate 0..1 date "Non-compliance date" "When the patient was recorded as not following the treatment regime."
* nonComplianceReason 0..1 string "Non-compliance reason" "Why the patient was recorded as not following the treatment regime."
* lighterWorkConditions 0..1 string "Lighter-work conditions" "The lighter-work conditions prescribed."
* lighterWorkDays 0..1 integer "Lighter-work days" "Days spent on lighter work. The registry declares this element on one certificate type only."
* closingDecisionCode 0..1 string "Closing decision" "The decision the certificate was closed with."
* closingDecisionDate 0..1 date "Closing decision date" "When the closing decision was taken."
