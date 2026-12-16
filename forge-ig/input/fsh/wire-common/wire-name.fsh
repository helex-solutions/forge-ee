// Hand-written, NOT generated: these extensions describe the wire layer itself, so
// they are the same for every registry and do not change when a schema does. The generator
// stamps them on the models it emits; without a definition the IG Publisher rejects every
// use as an unknown extension (196 errors from this one alone, measured on kirst).
//
// They sit in their own `wire-common` layer rather than in a registry's, and that layer ships
// with :forge-xroad -- the transport jar forge-ee's registry clients already declare as an
// `api` dependency. Two registries cannot each carry a copy (two StructureDefinitions under
// one id, which SUSHI rejects), and leaving them in kirst-wire would have made every other
// registry's conformance depend on the KIRST jar for four extensions that say nothing about
// KIRST. Shipping them one level up keeps the rule the layer map already states: a consumer
// gets one registry's models without pulling in another's.
Extension: WireName
Id: wire-name
Title: "Wire name"
Description: "The element or message name as the service schema spells it, carried where the FHIR path segment cannot be the same string — because the schema's name is not a legal FHIR element name, or because a house-convention override renamed it. forge-model-gen reads this for the XML name, so the serialised message is the schema's regardless of the path."
Context: StructureDefinition, ElementDefinition
// The url is pinned, not derived. SUSHI would mint it under the IG canonical
// (https://helex.org/fhir/ixe/...), but the generator stamps these extensions at the
// layer-wide https://helex.org/fhir/StructureDefinition/ — they describe the wire, not
// one exchange — and an extension published anywhere other than the url its users cite
// is an undefined extension to every validator.
* ^url = "https://helex.org/fhir/StructureDefinition/wire-name"
* value[x] only string
* valueString 1..1
