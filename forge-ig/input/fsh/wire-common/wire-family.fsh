// See wire-name.fsh for why these four are hand-written.
Extension: WireFamily
Id: wire-family
Title: "Wire family"
Description: "The service family this model belongs to: the group of operations a registry's own documentation treats as one subject, and the data types those operations reach. A message carries its operation's family; a data type carries the family that reaches it, or the registry's shared code when operations of more than one family reach it. The codes are a registry's own partition, declared alongside its operation list and not derived from the schema, because which operations form a family is a statement about the service and not something the WSDL records. Absence means the family is not declared for that model, which is a gap to fill rather than a model that belongs nowhere -- so a consumer should treat it as unclassified and must not infer a family from the model's name."
Context: StructureDefinition
// The url is pinned, not derived. SUSHI would mint it under the IG canonical
// (https://helex.org/fhir/ixe/...), but the generator stamps these extensions at the
// layer-wide https://helex.org/fhir/StructureDefinition/ — they describe the wire, not
// one exchange — and an extension published anywhere other than the url its users cite
// is an undefined extension to every validator.
* ^url = "https://helex.org/fhir/StructureDefinition/wire-family"
* value[x] only code
* valueCode 1..1
// Deliberately unbound. The code set is per registry -- kirst's families are not rets'
// -- so a shared ValueSet would either have to union every registry the repo will ever
// carry, or bind each model to a set most of its siblings violate. The declared codes of
// one registry are enumerated in its operations.txt, which is where they are decided.
