// Hand-written, NOT generated, like the other wire-common extensions (see wire-name.fsh for
// why this layer exists and ships with :forge-xroad). The generator stamps it on ELEMENTS of
// the models it emits; without this definition the IG Publisher rejects every use as an
// unknown extension.
// The url is pinned, not derived -- see wire-name.fsh.

Extension: WireValueSet
Id: wire-value-set
Title: "Wire value set"
Description: "The value set holding the schema's xsd:enumeration for an element whose type FHIR does not allow a binding on (an integer code list, for example). The type is kept as the schema states it, so the element cannot carry ElementDefinition.binding; this names the list instead, and an invariant on the element enforces it."
Context: ElementDefinition
* ^url = "https://helex.org/fhir/StructureDefinition/wire-value-set"
* value[x] only canonical
* valueCanonical 1..1
