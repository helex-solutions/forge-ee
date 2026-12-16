// See wire-name.fsh for why these four are hand-written.
Extension: WireDirection
Id: wire-direction
Title: "Wire direction"
Description: "Whether this model describes a request or a response. A registry often uses one schema type in both directions with different cardinalities, so the direction is part of the model's identity rather than a property of the exchange."
Context: StructureDefinition
// The url is pinned, not derived. SUSHI would mint it under the IG canonical
// (https://helex.org/fhir/ixe/...), but the generator stamps these extensions at the
// layer-wide https://helex.org/fhir/StructureDefinition/ — they describe the wire, not
// one exchange — and an extension published anywhere other than the url its users cite
// is an undefined extension to every validator.
* ^url = "https://helex.org/fhir/StructureDefinition/wire-direction"
* value[x] only code
* valueCode 1..1
