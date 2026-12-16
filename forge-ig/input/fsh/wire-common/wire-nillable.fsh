// Hand-written, NOT generated, like the other wire-common extensions (see wire-name.fsh for
// why this layer exists and ships with :forge-xroad). The generator stamps it on ELEMENTS of
// the models it emits; without this definition the IG Publisher rejects every use as an
// unknown extension.
// The url is pinned, not derived -- see wire-name.fsh.

Extension: WireNillable
Id: wire-nillable
Title: "Wire nillable"
Description: "The schema declares this element nillable=\"true\": the registry may send it as an empty element carrying xsi:nil=\"true\" rather than leaving it out. A logical model has no notion of nil -- both read as absent -- so this records the schema fact for readers of the guide and writers of the message."
Context: ElementDefinition
* ^url = "https://helex.org/fhir/StructureDefinition/wire-nillable"
* value[x] only boolean
* valueBoolean 1..1
