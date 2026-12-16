Logical: IncapacityModificationRequest
Id: incapacity-modification-request
Title: "Incapacity modification request (exchange model)"
Description: "Change a certificate the registry has already accepted. The register shape minus the identifiers that cannot change."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-modification-request"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false

* idempotencyKey 1..1 string "Idempotency key" "As on registration: a retry re-sends the same key and the adapter replays the cached outcome."
* tenantId 1..1 integer64 "Tenant" "The organization the certificate belongs to."
* certificateId 1..1 integer64 "Certificate" "Local id of the certificate being modified."
* registryId 1..1 string "Registry id" "The identifier the registry assigned when it accepted the certificate."
* practitionerCode 0..1 string "Practitioner code" "The code the registry knows the modifying practitioner by."
* practitionerSpeciality 0..1 string "Practitioner speciality" "The modifying practitioner's speciality."
* reasonCode 0..1 string "Reason" "The revised reason for the exemption."
* exemptionStartDate 0..1 date "Exempt from" "The revised first day of the exemption."
* exemptionEndDate 0..1 date "Exempt until" "The revised last day of the exemption."
* diagnosisCode 0..1 string "Diagnosis" "The revised diagnosis."
* treatmentType 0..1 string "Treatment type" "The revised treatment type."
* caredPersonIdCode 0..1 string "Cared-for person national code" "The revised national code of the person being cared for."
* expectedBirthDate 0..1 date "Expected date of birth" "The revised expected date of birth."
* workAccident 1..1 boolean "Caused by a work accident" "Whether the incapacity arises from an accident at work."
* workAccidentDate 0..1 date "Work accident date" "When the work accident happened."
* lighterWorkConditions 0..1 string "Lighter duties" "The revised lighter duties."
* lighterWorkStartDate 0..1 date "Lighter duties from" "The revised first day the lighter duties apply."
* lighterWorkEndDate 0..1 date "Lighter duties until" "The revised last day the lighter duties apply."
* nonComplianceDate 0..1 date "Non-compliance date" "When the patient failed to follow the prescribed treatment."
* nonComplianceReason 0..1 string "Non-compliance reason" "How the patient failed to follow the prescribed treatment."
