Logical: IncapacityRegistryOutcome
Id: incapacity-registry-outcome
Title: "Incapacity registry outcome (exchange model)"
Description: "What the registry made of a write. Three shapes: accepted, rejected, or handed to the transport and still in flight."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-registry-outcome"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false

* success 1..1 boolean "Accepted" "True when the registry accepted the write. False covers both a rejection and a write still in flight, so read it together with pending."
* errorMessage 0..1 string "Rejection" "Why the registry rejected the write, or why it could not be reached. Present only on a rejection."
* registryId 0..1 string "Registry id" "The identifier the registry assigned, on a registration it accepted."
* registryStatus 0..1 string "Registry status" "The status the certificate now holds in the registry."
* timestamp 1..1 instant "Observed at" "When this outcome was observed."
* pending 1..1 boolean "Still in flight" "True when the write was handed to the transport asynchronously and the outcome will arrive later as an event. Local state must not advance on a pending outcome."
* submissionRef 0..1 integer64 "Submission" "The transport's request id, when it answered with one. Used to correlate the later outcome event."
