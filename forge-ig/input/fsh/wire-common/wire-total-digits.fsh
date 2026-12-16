// Hand-written, NOT generated, like the other wire-common extensions (see wire-name.fsh for
// why this layer exists and ships with :forge-xroad). The generator stamps it on ELEMENTS of
// the models it emits; without this definition the IG Publisher rejects every use as an
// unknown extension.
// The url is pinned, not derived -- see wire-name.fsh.

Extension: WireTotalDigits
Id: wire-total-digits
Title: "Wire total digits"
Description: "The schema's xsd:totalDigits facet: the most significant digits a decimal value may have. FHIR has no element or core extension for it (the fraction digits travel in the core maxDecimalPlaces extension), so it is recorded here and not enforced by FHIR validation."
Context: ElementDefinition
* ^url = "https://helex.org/fhir/StructureDefinition/wire-total-digits"
* value[x] only integer
* valueInteger 1..1
