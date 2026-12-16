Logical: BirthRegistration
Id: birth-registration
Title: "Birth registration (message model)"
Description: "A newborn's registration with the population register, as mat hands it to the ledger. One entry of the request message of the event birth-registration (IXE.17 § The message)."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/message/birth/birth-registration"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false
* ^extension[0].url = "http://hl7.org/fhir/StructureDefinition/structuredefinition-type-characteristics"
* ^extension[0].valueCode = #can-be-target

* newbornRecord 1..1 Reference "Newborn record" "The local newborn record, as NewbornRecord/{id}."
* newborn 1..1 Reference "Newborn" "The newborn's Patient."
* birth 1..1 BackboneElement "Birth" "The facts of the birth."
* birth.at 1..1 dateTime "Born at" "When the child was born."
* birth.place 1..1 BackboneElement "Place" "Where the child was born."
* birth.place.provider 1..1 string "Provider" "The provider the birth happened at."
* birth.place.location 0..1 Reference "Location" "The ward of the birth."
* birth.order 0..1 integer "Birth order" "The child's order within a multiple birth."
* birth.multiplicity 0..1 integer "Multiplicity" "How many children were born in the delivery."
* birth.sex 0..1 string "Sex" "The newborn's sex, as recorded."
* birth.weightGrams 0..1 integer "Weight" "Birth weight in grams."
* birth.lengthCm 0..1 decimal "Length" "Birth length in centimetres."
* birth.gestationWeeks 0..1 integer "Gestation" "Completed weeks of gestation."
* birth.liveBirth 0..1 boolean "Live birth" "Whether the child was born alive."
* mother 1..1 BackboneElement "Mother" "The newborn's mother."
* mother.personalCode 0..1 string "Personal code" "The mother's national personal code, when she has one."
* mother.name 0..1 BackboneElement "Name" "The mother's name."
* mother.name.family 0..1 string "Family name" "The mother's family name."
* mother.name.given 0..* string "Given names" "The mother's given names."
* attendedBy 0..1 BackboneElement "Attended by" "Who attended the birth."
* attendedBy.practitioner 1..1 Reference "Practitioner" "The attending practitioner."
* attendedBy.name 0..1 string "Name" "The attending practitioner's name."
