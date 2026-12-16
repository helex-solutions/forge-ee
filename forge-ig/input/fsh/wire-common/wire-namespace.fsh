// See wire-name.fsh for why these four are hand-written.
Extension: WireNamespace
Id: wire-namespace
Title: "Wire namespace"
Description: "The XML target namespace the model's elements are serialised in, taken verbatim from the schema's targetNamespace. It goes on the wire exactly as written: a trailing slash alone has been enough for a registry to reject a message."
Context: StructureDefinition
// The url is pinned, not derived. SUSHI would mint it under the IG canonical
// (https://helex.org/fhir/ixe/...), but the generator stamps these extensions at the
// layer-wide https://helex.org/fhir/StructureDefinition/ — they describe the wire, not
// one exchange — and an extension published anywhere other than the url its users cite
// is an undefined extension to every validator.
* ^url = "https://helex.org/fhir/StructureDefinition/wire-namespace"
* value[x] only uri
* valueUri 1..1
