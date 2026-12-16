Logical: WaitlistReport
Id: waitlist-report
Title: "Waitlist report (message model)"
Description: "A periodic waiting-list report to the health authority, as flow hands it to the ledger. One entry of the request message of the event waitlist-report (IXE.17 § The message)."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/message/waitlist/waitlist-report"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false
* ^extension[0].url = "http://hl7.org/fhir/StructureDefinition/structuredefinition-type-characteristics"
* ^extension[0].valueCode = #can-be-target

* runId 1..1 integer64 "Run" "The local id of the report run."
* periodStart 1..1 date "Period start" "The first day the report covers."
* periodEnd 1..1 date "Period end" "The last day the report covers."
* snapshotAt 1..1 dateTime "Snapshot" "When the waiting list was read."
* channel 1..1 string "Channel" "Whether the report is sent electronically or exported as a file."
* contentHash 1..1 string "Content hash" "The hash of the report content."
* format 1..1 string "Format" "The report format."
* supersedes 0..1 integer64 "Supersedes" "The run this report replaces."
* content 0..* BackboneElement "Content" "The rows of the report."
* content.nationalSpecialty 1..1 string "National specialty" "The national specialty of the row."
* content.nationalService 1..1 string "National service" "The national service of the row."
* content.priority 1..1 string "Priority" "The priority of the row."
* content.waiting 1..1 integer "Waiting" "Patients waiting."
* content.medianWaitDays 1..1 decimal "Median wait" "The median wait in days."
* content.maxWaitDays 1..1 integer "Maximum wait" "The longest wait in days."
* content.overMax 1..1 integer "Over maximum" "Patients waiting longer than allowed."
* content.added 1..1 integer "Added" "Patients added in the period."
* content.booked 1..1 integer "Booked" "Patients booked in the period."
* content.removed 1..1 integer "Removed" "Patients removed in the period."
