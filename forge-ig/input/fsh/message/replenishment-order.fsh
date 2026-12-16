Logical: ReplenishmentOrder
Id: replenishment-order
Title: "Replenishment order (message model)"
Description: "A blood stock replenishment order to the blood centre, as bld hands it to the ledger. One entry of the request message of the event blood-replenishment-order (IXE.17 § The message)."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/message/blood/replenishment-order"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false
* ^extension[0].url = "http://hl7.org/fhir/StructureDefinition/structuredefinition-type-characteristics"
* ^extension[0].valueCode = #can-be-target

* orderId 1..1 integer64 "Order" "The local id of the order."
* identifier 1..1 string "Identifier" "The order's business identifier."
* hospital 1..1 string "Hospital" "The ordering hospital."
* lines 1..* BackboneElement "Lines" "The products ordered."
* lines.productCode 1..1 string "Product" "The blood product code."
* lines.abo 1..1 string "ABO" "The ABO group."
* lines.rhd 1..1 string "RhD" "The RhD type."
* lines.quantity 1..1 integer "Quantity" "How many units, at least one."
* lines.requirements 0..* string "Requirements" "Special requirements of the units."
* priority 1..1 string "Priority" "The priority of the order; routine by default."
* neededBy 0..1 dateTime "Needed by" "When the units are needed."
* forPatient 0..1 BackboneElement "For patient" "The patient the order is for."
* forPatient.pseudonym 1..1 string "Pseudonym" "The patient's pseudonym."
* forPatient.requirements 0..* string "Requirements" "The patient's transfusion requirements."
