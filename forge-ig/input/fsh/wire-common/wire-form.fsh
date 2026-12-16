// Hand-written, NOT generated, like the other wire-common extensions (see wire-name.fsh for
// why this layer exists and ships with :forge-xroad). The generator stamps it on ELEMENTS of
// the models it emits; without this definition the IG Publisher rejects every use as an
// unknown extension.
// The url is pinned, not derived -- see wire-name.fsh.

Extension: WireForm
Id: wire-form
Title: "Wire form"
Description: "How this element travels in the XML when it is not a child element: `attribute` -- an XML attribute of the parent element (unqualified, as the schema's attributeFormDefault leaves it); `text` -- the parent element's own text content (an xsd:simpleContent type, such as a base64 attachment body that also carries attributes). Absent means an ordinary child element. forge-model-gen reads it to write the attribute or the text instead of a nested element, so the serialised message is the schema's."
Context: ElementDefinition
* ^url = "https://helex.org/fhir/StructureDefinition/wire-form"
* value[x] only code
* valueCode 1..1
