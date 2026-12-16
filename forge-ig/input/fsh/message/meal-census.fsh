Logical: MealCensus
Id: meal-census
Title: "Meal census (message model)"
Description: "A ward's meal census for one meal to the food service, as pam hands it to the ledger. One entry of the request message of the event meal-census (IXE.17 § The message)."
* ^url = "https://helex.org/fhir/ixe/StructureDefinition/message/food/meal-census"
* ^version = "0.1.0"
* ^status = #draft
* ^experimental = false
* ^extension[0].url = "http://hl7.org/fhir/StructureDefinition/structuredefinition-type-characteristics"
* ^extension[0].valueCode = #can-be-target

* ward 1..1 Reference "Ward" "The ward, as its Organization."
* serviceDate 1..1 date "Service date" "The day the meal is served."
* meal 1..1 string "Meal" "Which meal of the day."
* lines 0..* BackboneElement "Lines" "One line per patient served."
* lines.lineId 1..1 string "Line" "The id of the line."
* lines.room 0..1 string "Room" "The patient's room."
* lines.bed 0..1 string "Bed" "The patient's bed."
* lines.displayToken 0..1 string "Display token" "The token shown on the tray instead of the name."
* lines.diet 0..* string "Diet" "The diet codes."
* lines.texture 0..* string "Texture" "The texture codes."
* lines.exclusions 0..* string "Exclusions" "The excluded food codes."
* lines.supplements 0..* string "Supplements" "The supplement codes."
* lines.eatingPlace 0..1 string "Eating place" "Where the patient eats."
* lines.nilByMouth 1..1 boolean "Nil by mouth" "Whether the patient must not eat."
* lines.amendmentOf 0..1 string "Amendment of" "The line this one amends."
