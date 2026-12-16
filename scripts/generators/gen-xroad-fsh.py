#!/usr/bin/env python3
"""
Generate FHIR Logical Model FSH for X-Road wire records from a service's own WSDL.

Why FSH and not StructureDefinition JSON: FSH is the editable, reviewable artefact
and SUSHI stays the only compiler, so a generated model can be given the prose that
`forge-model-gen` carries into the emitted javadoc. A generator writing SD JSON
directly would either skip that prose or own a second compiler.

Why generate at all: the hand-written registry wire records (`org.helex.forge.xroad.*` in
`forge-ee`, formerly the `forge-xroad-*` modules) were transcribed by
hand, and a transcription error is invisible until the registry rejects a message
(or, worse, answers with nulls). A measured run of this converter against the KIRST
WSDL reproduced 15 of 16 hand-written message shapes node-for-node, so the schema is
a sufficient source for the wire layer.

Pipeline:  WSDL  ->  this script  ->  FSH  ->  SUSHI  ->  SD JSON  ->  forge-model-gen  ->  Java

What the schema decides, and what it cannot
-------------------------------------------
Taken from the WSDL, never overridable:
  - element names, nesting and ORDER. `xsd:sequence` order is load-bearing — KIRST
    rejects a reordered body — so the emitted element order is the schema's order.
  - cardinality from minOccurs/maxOccurs.
  - primitive types, chasing named `xsd:simpleType` restrictions to their built-in base.

Not in the schema, so supplied by --overrides:
  - `short` / `definition` prose. The KIRST WSDL carries 26 `xsd:documentation` nodes
    across 971 KB, i.e. effectively none, and `forge-model-gen` turns this prose into
    javadoc. Absent an override, `short` is the wire name and `definition` records the
    schema fact (wire name, schema type, declaring type) — useless as prose but true.
  - a narrower type for a weak element (untyped, `xs:any`, `xs:string` carrying a date).

Per IXE.03 AC-3 the override file is the only hand-maintained part of this layer, it
is configuration committed beside the schema, and **generation never fails on a weak
schema element** — it degrades to `string` and reports the degradation on stderr.

Direction and namespacing
-------------------------
`wire-direction` is required on every model and decides namespacing: a request-path
element must be namespace-qualified, a response-path element must not be. Direction is
computed by reachability, not declared, and a type reached from BOTH directions is
emitted ONCE in the request (namespaced) form. That is what the hand-written corpus
does — `forge-ee/.../xroad/kirst/common/IsikLiht.java` has a single namespaced variant and
says why: "request-path elements are namespace-qualified; on the read path Jackson
matches leniently by local name". Jackson writes strictly and reads leniently, so the
namespaced form serves both and a second variant would be dead weight.

Messages vs data types
----------------------
A model is a MESSAGE if it carries the `wire-name` extension AT MODEL LEVEL
(`StructureDefinition.extension`), which the emitter reads as the XML root element name;
a data type must not carry it there. Messages come from the top-level `xsd:element` per
operation.

Read that level qualifier literally: `wire-name` is emitted at TWO levels with two
different meanings, and the URL is the same at both.

  * model level, `StructureDefinition.extension` -- this model is an operation envelope,
    and the value is its XML root element name. Only messages carry it.
  * element level, `differential.element[].extension` -- this ELEMENT was renamed, and the
    value is the schema's own spelling of it. Any model can carry it, messages and data
    types alike.

As of the current KIRST set that is 124 model-level occurrences against 480 element-level
ones spread over 110 of 244 models (rets: 80 against 411 over 87 of 173). So a consumer
asking "is this model an operation?" MUST pin the level. A naive recursive extension scan
answers yes for a payload type that merely renames a field, and the failure is silent --
every data type with a renamed element is promoted to a call. Downstream code that groups
a guide by operation is the usual victim; a downstream IG explorer that reads
`sd.get("extension", [])` and deliberately never descends is correct. The request/response body type it wraps is
inlined one level, because the wire document has that level and the hand-written records
reproduce it. Every other named `complexType` reached from a selected operation becomes
its own data-type model.

Service families
----------------
`wire-family` names the group of operations a registry's own documentation treats as one
subject. It is the one piece of model metadata the WSDL does not contain: which operations
form a family is a statement about the service, so it is DECLARED, in `#@family <token>`
directives in the operation list, and only measured from there on. A `#@family` line sets
the family for the operations that follow it; a BLANK line clears it, so a block the file
does not gloss can stay untagged on purpose instead of inheriting its neighbour's family.
All 417 models classify today, but that is a fact about the directives and not a property
of the generator: the untagged path is the supported one, not a defect to code around.

The propagation is the same reachability pass the Java sub-package rides: a message takes
its own operation's family, and a data type takes the single family that reaches it, or
`families.shared` when several do. Absence is published as absence -- no extension at all,
never a default -- because a wrong family is worse than a missing one here: `wire-family`
goes into a published guide, where a consumer cannot tell a guess from a decision.

Do not reach for `java.default_package` as the fallback. It answers a different question
(where should this class live) and answers it with a catch-all: kirst's is `tvl`, so
defaulting would publish `wire-family: incapacity-certificate` on every insurance and
patient-list model in the registry. Correct as packaging, false as a domain fact.
"""

import argparse
import collections
import hashlib
import json
import pathlib
import re
import sys
import xml.etree.ElementTree as ET

XSD = "{http://www.w3.org/2001/XMLSchema}"
EXT = "https://helex.org/fhir/StructureDefinition/"

# Element names FHIR defines on every element, which a logical model therefore cannot
# declare. `url` and `value` are NOT here: they are reserved on Extension only, and a
# logical model does not derive from Extension.
RESERVED_SEGMENTS = {"id", "extension", "modifierExtension"}

# xsd built-in -> FHIR primitive. Deliberately conservative: a numeric xsd type whose
# FHIR counterpart would constrain the value space more than the schema does maps to the
# wider FHIR type, because the registry, not this model, decides what it will accept.
BUILTIN = {
    "string": "string", "normalizedString": "string", "token": "string",
    "NMTOKEN": "string", "Name": "string", "NCName": "string", "ID": "string",
    "date": "date", "dateTime": "dateTime", "time": "time",
    "gYear": "string", "gYearMonth": "string", "duration": "string",
    "decimal": "decimal", "float": "decimal", "double": "decimal",
    "int": "integer", "integer": "integer", "short": "integer", "byte": "integer",
    "nonNegativeInteger": "integer", "unsignedInt": "integer",
    "positiveInteger": "positiveInt",
    "long": "integer64", "unsignedLong": "integer64",
    "boolean": "boolean", "base64Binary": "base64Binary", "hexBinary": "string",
    "anyURI": "uri", "anyType": "string", "anySimpleType": "string",
}

FHIR_PRIMITIVES = set(BUILTIN.values())

# The XSD facets beyond enumeration / length / pattern that the generator carries. Each one
# lands where FHIR has a home for it, and in a wire-* extension where FHIR has none -- see
# `facet_rules`. Reading a facet and dropping it is the failure this list exists to stop:
# up to 0.63.0 every one of these was discarded without a note, so the guide showed `integer`
# for a field the registry bounds to 1..99.
BOUND_FACETS = ("minInclusive", "maxInclusive", "minExclusive", "maxExclusive",
                "totalDigits", "fractionDigits")

# FHIR type -> the suffix of ElementDefinition.minValue[x] / maxValue[x] that carries it.
# Types missing here have no minValue[x] choice, so a bound on them is reported, not emitted.
BOUND_SUFFIX = {
    "integer": "Integer", "positiveInt": "PositiveInt", "unsignedInt": "UnsignedInt",
    "integer64": "Integer64", "decimal": "Decimal", "date": "Date", "dateTime": "DateTime",
    "time": "Time",
}

# Core HL7 extensions for the two length/precision facets FHIR's ElementDefinition has no
# element for. The FHIR validator enforces both, so they are checks, not decoration.
HL7_MIN_LENGTH = "http://hl7.org/fhir/StructureDefinition/minLength"
HL7_MAX_DECIMAL_PLACES = "http://hl7.org/fhir/StructureDefinition/maxDecimalPlaces"


def strip_ns(name):
    return name.split(":")[-1] if name else name


def pascal(raw):
    """xsd type name -> FSH Logical name.

    The KIRST families are not consistent with each other: `leping` names a body type
    camelCase (`lepingudRequestType`) while `erk`/`rta` name it after the snake_case
    operation (`rta_detailRequestType`). Splitting on "_" and PascalCasing each part
    handles both; a genuinely ambiguous compound needs a `names` override.
    """
    stem = re.sub(r"Type$", "", raw or "")
    return deacronym("".join(p[:1].upper() + p[1:] for p in stem.split("_") if p))


def deacronym(name):
    """`ATCInfo` -> `AtcInfo`, `VMRequest` -> `VmRequest`, `PAInfo` -> `PaInfo`.

    Not cosmetic. The Java emitter derives a class name from the model's URL by de-kebabbing
    its id, and this repo's one rule for both IG layers is that the class name equals the
    model's `name` verbatim. kebab() splits on a lowercase-to-uppercase boundary, so a run of
    capitals survives it as one segment -- `ATCInfo` kebabs to `atcinfo` and comes back as
    `Atcinfo`, which is NOT the name the IG published. The emitter then wrote a file named
    after one spelling holding a class named after the other, and javac said only that a
    public class was in the wrong file.

    So an acronym run is folded to initial-capital here, where the name is minted, rather
    than taught to kebab/dekebab in two places that would have to agree forever. A run
    followed by a lowercase letter keeps its last capital as the start of that next word,
    which is what makes `SOMValjaost` -> `SomValjaost` and not `SomvAljaost`.
    """
    def fold(m):
        run = m.group(0)
        tail = name[m.end():m.end() + 1]
        if tail.islower():
            return run[0] + run[1:-1].lower() + run[-1]
        return run[0] + run[1:].lower()

    return re.sub(r"[A-Z]{2,}", fold, name or "")


def kebab(name):
    """PascalCase -> kebab-case, for the FHIR id."""
    s = re.sub(r"(?<=[a-z0-9])(?=[A-Z])", "-", name)
    s = re.sub(r"(?<=[A-Za-z])(?=[0-9])", "-", s)
    return s.lower()


def java_field(local):
    """Wire local name -> Java identifier. Returns the name unchanged when it already is one."""
    if "_" not in local:
        return local
    head, *rest = local.split("_")
    return head + "".join(p[:1].upper() + p[1:] for p in rest)


XROAD_TITLE = "{http://x-road.eu/xsd/xroad.xsd}title"
XML_LANG = "{http://www.w3.org/XML/1998/namespace}lang"


def fsh_string(text):
    return '"' + str(text).replace("\\", "\\\\").replace('"', '\\"') + '"'


def cardinality(el):
    lo = el.get("minOccurs", "1")
    hi = el.get("maxOccurs", "1")
    repeats = hi == "unbounded" or (hi.isdigit() and int(hi) > 1)
    return (0 if lo == "0" else 1), ("*" if repeats else "1")


class Schema:
    """The WSDL's inline schemas, flattened. Prefix-agnostic: the file mixes xsd: and xs:."""

    def __init__(self, path):
        root = ET.parse(path).getroot()
        # The producer namespace goes on the wire verbatim in every request element, and
        # KIRST rejects a body that gets it wrong -- a trailing slash alone was enough
        # once (see KindlustatusRequest). The WSDL states it, so it is read rather than
        # retyped on the command line, where a schema change would not reach it.
        self.target_namespace = root.get("targetNamespace")
        self.complex, self.simple, self.elements, self.groups = {}, {}, {}, {}
        for sch in root.iter(f"{XSD}schema"):
            for gr in sch.findall(f"{XSD}group"):
                if gr.get("name"):
                    self.groups[gr.get("name")] = gr
            for ct in sch.findall(f"{XSD}complexType"):
                if ct.get("name"):
                    self.complex[ct.get("name")] = ct
            for st in sch.findall(f"{XSD}simpleType"):
                if st.get("name"):
                    self.simple[st.get("name")] = st
            for el in sch.findall(f"{XSD}element"):
                if el.get("name"):
                    self.elements[el.get("name")] = el

    def particles(self, ct, notes=None, owner=""):
        """The ordered child elements of a complexType, plus a note per particle we drop.

        `xsd:all` is unordered by XML Schema, but it is read in document order so that a
        model is reproducible; nothing in the KIRST families uses it.

        An `xsd:group ref` is RESOLVED, not dropped: the named group's own particles are
        spliced in at the position of the ref, which is what XML Schema says the ref means
        and is the only reading that keeps `xsd:sequence` order -- the order KIRST rejects a
        body for getting wrong. Splicing rather than nesting is deliberate: a group is a
        reuse device in the schema, not a level in the message, so an element inside one sits
        on the wire exactly where a group-less schema would have spelled it out. KIRST has
        one such group, `mp_patsientPAInfoGroup`, referenced by two types; reading the ref as
        a drop cost each of them the group's 15 elements.

        Anything still not an `xsd:element` -- `xsd:any`, a nested `xsd:choice`,
        `xsd:complexContent`, or a group ref naming a group the schema does not declare -- is
        DROPPED, and dropping it silently is the failure mode that cost `LogicalModelEmitter`
        a whole subtree. So every such particle is counted into `notes`.
        """
        return self._particles_of(ct, notes, owner, ())

    def _particles_of(self, ct, notes, owner, seen):  # noqa: C901
        """`particles`, plus the chain of group names already entered on this path.

        The chain is what stops a group that refers to itself (directly or through another)
        from recursing until the stack ends: a ref already on the path is noted and dropped,
        so a cyclic schema yields a short model and a line on stderr rather than a crash.
        """
        if ct is None:
            return []
        for tag in ("sequence", "all", "choice"):
            node = ct.find(f"{XSD}{tag}")
            if node is None:
                continue
            if notes is not None and tag == "choice":
                notes.append(f"{owner}: xsd:choice read as a sequence -- every branch is "
                             f"emitted and each becomes optional on the wire")
            found = []
            for child in node:
                kind = child.tag.replace(XSD, "")
                if kind == "element":
                    found.append(child)
                elif kind == "annotation":
                    continue
                elif kind == "group" and child.get("ref"):
                    name = child.get("ref").split(":")[-1]
                    group = self.groups.get(name)
                    if group is None:
                        if notes is not None:
                            notes.append(f"{owner}: xsd:group ref {name} dropped -- the schema "
                                         f"declares no group under that name")
                    elif name in seen:
                        if notes is not None:
                            notes.append(f"{owner}: xsd:group ref {name} dropped -- it is already "
                                         f"open on this path, so the schema is cyclic here")
                    else:
                        found.extend(self._particles_of(group, notes, owner, seen + (name,)))
                elif notes is not None:
                    notes.append(f"{owner}: xsd:{kind} particle dropped -- not representable "
                                 f"as a logical-model element")
            return found
        if notes is not None and ct.find(f"{XSD}complexContent") is not None:
            notes.append(f"{owner}: xsd:complexContent dropped -- inherited elements are absent "
                         f"from the model")
        return []

    @staticmethod
    def documentation(node):
        """The schema's own description of an element, if it carries one."""
        annotation = node.find(f"{XSD}annotation")
        if annotation is None:
            return None
        for doc in annotation.iter(f"{XSD}documentation"):
            text = " ".join((doc.text or "").split())
            if text:
                return text
        return None

    @staticmethod
    def label(node):
        """The schema's own human label for a type or a code.

        KIRST puts these in `xsd:appinfo` as `xroad:title`, not in `xsd:documentation`, so
        `documentation()` never sees them: 681 of the schema's 693 enumerations carry one.
        Most are tagged `xml:lang="et"`, 211 are untagged and three are `en`; Estonian is
        preferred because it is what the registry's own screens and its error messages say,
        and the second return value reports which language was actually taken so the caller
        can decide whether `^language = #et` is true of the whole code system.
        """
        annotation = node.find(f"{XSD}annotation") if node is not None else None
        if annotation is None:
            return None, None
        titles = [t for ai in annotation.iter(f"{XSD}appinfo") for t in ai.iter(XROAD_TITLE)]
        titles = [t for t in titles if (t.text or "").strip()]
        if not titles:
            return None, None
        for want in ("et", None):
            for t in titles:
                if t.get(XML_LANG) == want:
                    return " ".join(t.text.split()), want
        return " ".join(titles[0].text.split()), titles[0].get(XML_LANG)

    def facets(self, ref):
        """The named simpleType restricting `ref`, as the facets worth carrying into FHIR.

        `primitive()` deliberately chases a restriction chain down to its built-in base,
        which is what the FSH type has to be — and which throws away every facet on the
        way. The schema says `tvlStaatusType` is one of twenty codes and `tvlNumber` is at
        most 20 characters; a model that keeps only `string` cannot check either, so
        $validate passes a 200-character staatus of "BANANA". This returns what was lost.

        Only the first named simpleType in the chain is read. A restriction of a
        restriction would need the facets intersected, and the KIRST schema has none.
        """
        name = strip_ns(ref)
        if name not in self.simple:
            return None
        return self.facets_of_restriction(
            self.simple[name].find(f"{XSD}restriction"), name, self.simple[name])

    def facets_of_restriction(self, restriction, name, owner_type=None):
        """The facets on one `xsd:restriction`, or None when it carries none worth keeping."""
        if restriction is None:
            return None
        codes = []
        for e in restriction.findall(f"{XSD}enumeration"):
            if e.get("value") is None:
                continue
            display, lang = self.label(e)
            codes.append({"code": e.get("value"), "display": display, "lang": lang})
        def value(facet):
            node = restriction.find(f"{XSD}{facet}")
            return node.get("value") if node is not None else None

        # `length` is both bounds at once, so it is folded into them here and the emitter
        # only ever sees minLength / maxLength.
        length = value("length")
        out = {
            "type": name,
            "title": self.label(owner_type)[0],
            "codes": codes,
            "maxLength": value("maxLength") or length,
            "minLength": value("minLength") or length,
            "pattern": value("pattern"),
        }
        out.update({facet: value(facet) for facet in BOUND_FACETS})
        if not codes and not any(out[k] for k in ("maxLength", "minLength", "pattern", *BOUND_FACETS)):
            return None
        return out

    def inline_facets(self, el):
        """Facets declared inline on an element, which is where most of this schema's are."""
        inline = el.find(f"{XSD}simpleType")
        if inline is None:
            return None
        return self.facets_of_restriction(inline.find(f"{XSD}restriction"), None, inline)

    def simple_content(self, ct):
        """The text value of an `xsd:simpleContent` type, as a one-element list (or empty).

        It has no name in the schema -- it is the element's own text -- so it is modelled as
        an element named `value` typed by the extension's base, and marked wire-form text.
        `value` is reserved only on Extension, which a logical model does not derive from.
        """
        if ct is None:
            return []
        sc = ct.find(f"{XSD}simpleContent")
        if sc is None:
            return []
        ext = sc.find(f"{XSD}extension")
        if ext is None or not ext.get("base"):
            return []
        text = ET.Element(f"{XSD}element", {"name": "value", "type": ext.get("base")})
        doc = ct.find(f"{XSD}annotation")
        if doc is not None:
            text.append(doc)
        return [text]

    def attributes(self, ct, notes=None, owner=""):
        """The `xsd:attribute`s of a complexType, on itself or on its simpleContent extension."""
        if ct is None:
            return []
        holders = [ct]
        sc = ct.find(f"{XSD}simpleContent")
        if sc is not None:
            holders += [n for n in (sc.find(f"{XSD}extension"), sc.find(f"{XSD}restriction")) if n is not None]
        found = []
        for holder in holders:
            for attr in holder.findall(f"{XSD}attribute"):
                if attr.get("name") is None:
                    if notes is not None:
                        notes.append(f"{owner}: xsd:attribute ref {attr.get('ref')} dropped -- "
                                     f"a referenced attribute is not resolved")
                    continue
                if attr.get("use") == "prohibited":
                    continue
                found.append(attr)
            if notes is not None and holder.find(f"{XSD}attributeGroup") is not None:
                notes.append(f"{owner}: xsd:attributeGroup dropped -- not resolved")
        return found

    def primitive(self, ref):
        """Resolve a type reference to a FHIR primitive, or None if it is a complexType."""
        name = strip_ns(ref)
        if name in BUILTIN:
            return BUILTIN[name]
        seen = set()
        while name in self.simple and name not in seen:
            seen.add(name)
            restriction = self.simple[name].find(f"{XSD}restriction")
            if restriction is None:
                return "string"
            name = strip_ns(restriction.get("base") or "")
            if name in BUILTIN:
                return BUILTIN[name]
        return None


class Emitter:
    def __init__(self, schema, cfg, overrides):
        self.schema = schema
        self.cfg = cfg
        self.ov = overrides
        self.notes = []
        self.documented = 0
        self.undocumented = 0
        self.models = {}          # logical name -> dict
        self.reached_from = {}    # xsd type name -> set("request"|"response")
        self.reached_by_pkg = {}  # xsd type name -> set(java sub-package)
        self.reached_by_family = {}  # xsd type name -> set(wire-family token)
        self.op_family = {}      # operation element name -> wire-family token
        self.valuesets = {}       # xsd simpleType name -> {"id","codes"}
        self.invariants = {}      # invariant id -> {"pattern","owner"}

    # ---- naming ------------------------------------------------------------

    def logical_name(self, xsd_type):
        """The FSH Logical name, carrying --prefix when one is set.

        One IG, one SUSHI project, one namespace: two registries that both declare a
        `jurIsikLihtType`, a `patsiendi_info` or an `email` pattern collide on the NAME, and
        SUSHI skips the second silently enough that only the models referring to it fail. The
        canonical URLs never collided -- they sit under different registry segments -- which
        is exactly why the clash is invisible until SUSHI runs. So a second registry takes a
        --prefix and wears it on every entity it declares.
        """
        return self.prefixed_name(self.ov.get("names", {}).get(xsd_type) or pascal(xsd_type))

    def prefixed_name(self, name):
        return f"{pascal(self.cfg.prefix)}{name}" if self.cfg.prefix else name

    def prefixed_id(self, ident):
        return f"{self.cfg.prefix}-{ident}" if self.cfg.prefix else ident

    def package_of(self, root_element_name):
        """Java sub-package for the operation this message belongs to, or None.

        Configuration, not code: the prefixes live in the override file's `java.packages`,
        because which service families deserve their own package is a decision about the
        consuming codebase and not something the schema states. Longest prefix wins, so
        `rta_koond_arve_info` is not decided by a shorter entry that happens to also match.
        An operation no prefix claims takes `java.default_package`.
        """
        java = self.ov.get("java", {})
        base = root_element_name[:-len("Response")] if root_element_name.endswith("Response") \
            else root_element_name
        best = None
        for prefix, package in java.get("packages", {}).items():
            if base.startswith(prefix) and (best is None or len(prefix) > len(best[0])):
                best = (prefix, package)
        return best[1] if best else java.get("default_package")

    def family_of(self, root_element_name):
        """The declared `wire-family` of the operation this message belongs to, or None.

        A lookup, not a rule: the token comes from the operation list's `#@family`
        directives. Both halves of a call are listed there and both sit under the same
        directive, so the plain lookup answers for a Response too; the suffix strip is a
        fallback for a list that names only the request.
        """
        if root_element_name in self.op_family:
            return self.op_family[root_element_name]
        if root_element_name.endswith("Response"):
            return self.op_family.get(root_element_name[:-len("Response")])
        return None

    @property
    def shared_family(self):
        return self.ov.get("families", {}).get("shared", "shared")

    def model_id(self, logical):
        # The id is the kebab of the Logical name, which already carries --prefix. The
        # registry segment is in the canonical path as well
        # (…/fhir/kirst/StructureDefinition/tvl-arst-2); a prefix added here too would say the
        # registry twice in one URL, so it is not added twice.
        return fhir_id(kebab(logical))

    @property
    def base_canonical(self):
        """…/fhir/kirst, the canonical the SD/VS/CS paths all hang off."""
        return self.cfg.canonical.rsplit("/StructureDefinition", 1)[0]

    def terminology_id(self, xsd_type):
        """tvlStaatusType -> tvl-staatus. The trailing `Type` is schema noise, not a name."""
        name = xsd_type[:-4] if xsd_type.endswith("Type") else xsd_type
        return fhir_id(self.prefixed_id(kebab(pascal(name))))

    def register_valueset(self, facets, owner, path):
        """Record an enumerated schema type as a value set; return the canonical to bind to.

        A named type gives one value set shared by every element restricted to it. An
        inline enumeration has no name to share, so it is keyed by where it was declared
        and gets a value set of its own — which is honest: the schema really did state
        that list once, for that element, and nothing says another element's identical
        list is the same concept.
        """
        xsd_type = facets["type"]
        if xsd_type:
            key, vs_id = xsd_type, self.terminology_id(xsd_type)
        else:
            key = f"{owner}.{path}"
            # `owner` is the Logical name, so it already carries --prefix.
            vs_id = fhir_id(f"{kebab(pascal(owner))}-{kebab(path.replace('.', '-'))}")
        if key not in self.valuesets:
            # A value the `code` primitive cannot carry cannot become a concept. rets spells
            # "Avatud" (open) as a single space, against "X" for closed, and that is the whole
            # of one enumeration's other value -- so the list is published WITHOUT it and the
            # binding is weakened below from required to preferred. Keeping it required would
            # make $validate reject every open record, which is worse than an unbound value:
            # the registry says the blank is legal and the generator does not get a vote.
            usable = [c for c in facets["codes"] if FHIR_CODE.match(c["code"] or "")]
            dropped = [c["code"] for c in facets["codes"] if c not in usable]
            if dropped:
                self.notes.append(
                    f"{owner}.{path}: {len(dropped)} of {len(facets['codes'])} codes of "
                    f"{xsd_type or 'an inline list'} are not expressible as a FHIR code "
                    f"({', '.join(repr(d) for d in dropped)}); published without them and "
                    f"bound `preferred` rather than `required`")
            self.valuesets[key] = {"id": vs_id, "codes": usable,
                                   "title": facets.get("title"),
                                   "incomplete": bool(dropped),
                                   "source": xsd_type or f"the inline list on {owner}.{path}"}
        vs = self.valuesets[key]
        strength = "preferred" if vs["incomplete"] else "required"
        return f"{self.base_canonical}/ValueSet/{vs['id']}", strength

    def register_invariant(self, facets, owner, path, fsh_type):
        """Record an xsd:pattern as a FHIRPath invariant; return its key.

        A named type gets one invariant shared by every element that uses it. An inline
        restriction has no name to share, so it gets one keyed by where it was declared.

        `fsh_type` is carried because the expression depends on it: see MATCHABLE. A shared
        invariant whose elements do not agree on matchability cannot be rendered one way, so
        that stops the run rather than silently picking the first.
        """
        if facets["type"]:
            key = f"{self.terminology_id(facets['type'])}-pattern"
        else:
            key = fhir_id(f"{kebab(pascal(owner))}-{kebab(path.replace('.', '-'))}-pattern")
        matchable = fsh_type in MATCHABLE
        if not matchable and fsh_type not in STRINGIFIABLE:
            sys.exit(f"{owner}.{path} is typed {fsh_type} and carries the xsd:pattern "
                     f"{facets['pattern']!r}, which cannot be expressed as a FHIRPath invariant: "
                     f"matches() does not accept {fsh_type}, and toString() is not known to "
                     f"reproduce the lexical form the pattern was written against. See "
                     f"STRINGIFIABLE.")
        existing = self.invariants.setdefault(
            key, {"pattern": facets["pattern"], "owner": owner, "matchable": matchable})
        if existing["matchable"] != matchable:
            sys.exit(f"invariant {key} is shared by elements of different FHIR types "
                     f"({owner}.{path} is {fsh_type}), so one expression cannot serve both. "
                     f"Give the elements distinct types or the pattern distinct invariants.")
        return key

    def register_codes_invariant(self, facets, owner, path, fsh_type):
        """Enforce a non-string code list with an invariant; return its key, or None.

        The CodeSystem/ValueSet documents the list, but nothing checks a value against it --
        a binding is what would, and FHIR does not allow one on an integer. Only the integer
        family is handled: its codes have one canonical literal (`050` is 50), which is what
        FHIRPath compares. Anything else is reported rather than rendered approximately.
        """
        if fsh_type not in STRINGIFIABLE:
            self.notes.append(f"{owner}.{path}: code list on a {fsh_type}; published but not "
                              f"enforced (no invariant for that type)")
            return None
        try:
            values = sorted({int(c["code"]) for c in facets["codes"]})
        except ValueError:
            self.notes.append(f"{owner}.{path}: code list on a {fsh_type} holds a non-integer "
                              f"code; published but not enforced")
            return None
        if facets["type"]:
            key = f"{self.terminology_id(facets['type'])}-codes"
        else:
            key = fhir_id(f"{kebab(pascal(owner))}-{kebab(path.replace('.', '-'))}-codes")
        self.invariants.setdefault(key, {
            "expression": "$this in (" + " | ".join(str(v) for v in values) + ")",
            "description": "Must be one of the schema's codes: " + ", ".join(str(v) for v in values),
        })
        return key

    def field_name(self, owner, local):
        """The Java field name for a wire element.

        `forge-model-gen` reads two names off each element and they are independent:
        `ModelField.name` is the FSH path segment and becomes the Java field, while
        `ModelField.wireName` is the `wire-name` extension FALLING BACK to that segment and
        becomes the XML name. So the path segment -- not the wire name -- is the primary
        input, and a `fields` override lets a generated record carry house-convention
        accessors (`idCode()`) while still reading and writing the registry's element
        (`<isikukood>`). Without an override the segment is the de-snaked wire name, which
        keeps a model faithful to its schema by default.
        """
        override = self.ov.get("fields", {}).get(f"{owner}.{local}") or \
            self.ov.get("fields", {}).get(local)
        name = override or java_field(local)
        if name in RESERVED_SEGMENTS:
            # FHIR reserves these on every element. Measured against IG Publisher 3.0.4: an
            # `id` NESTED under a BackboneElement is rejected outright ("invalid constrained
            # type string ... in Base") and the publisher stops there, so the guide cannot be
            # published at all; an `id` at a model's root is accepted today. KIRST has both —
            # the `id` inside each tvl_taiendamine body is nested, tvlTaType.id is not.
            #
            # The rename is applied to both anyway. A rule that turned on an element's depth
            # would rename a Java field the day a type got nested somewhere, which is a worse
            # trade than one model root carrying `wireId` it did not strictly have to.
            #
            # Renaming is the only option (the collision is with an inherited element, not a
            # type), and it costs nothing to a reader: the element already carries the
            # schema's own spelling in the wire-name extension, and forge-model-gen reads
            # wireName for the XML, so the serialised message is unchanged.
            name = "wire" + name[0].upper() + name[1:]
        return name

    # ---- prose -------------------------------------------------------------

    def prose(self, owner, path, local, el, declaring):
        """(short, definition) for one element.

        Precedence: the override file, then the schema's own `xsd:documentation`, then a
        statement of schema fact. The schema's text is quoted verbatim and attributed
        rather than translated -- it is the registry's description of its own field, and a
        translation would be a guess presented as documentation.
        """
        entry = self.ov.get("elements", {}).get(f"{owner}.{path}") or \
            self.ov.get("elements", {}).get(local) or {}
        short = entry.get("short") or local
        definition = entry.get("definition")
        if not definition:
            documented = Schema.documentation(el)
            if documented:
                definition = f'The service schema describes this element as: "{documented}".'
                self.documented += 1
            else:
                kind = strip_ns(el.get("type")) if el.get("type") else "untyped"
                definition = (f"Wire element {local} ({kind}) of {declaring}. "
                              f"The service schema carries no description for it.")
                self.undocumented += 1
        return short, definition

    def model_prose(self, xsd_type, logical, is_message, root):
        entry = self.ov.get("models", {}).get(xsd_type, {})
        title = entry.get("title") or (
            f"{logical} (X-Road wire message)" if is_message else f"{logical} (X-Road wire type)")
        if entry.get("description"):
            return title, entry["description"]
        if is_message:
            desc = (f"Wire shape of the {root} message, generated from the service schema. "
                    f"Element order is the schema's and is load-bearing.")
        else:
            desc = (f"Wire shape of the schema type {xsd_type}, generated from the service schema. "
                    f"Element order is the schema's and is load-bearing.")
        return title, desc

    # ---- type resolution ---------------------------------------------------

    def element_type(self, owner, el, direction):
        """-> (fshType, xsdTypeNameOrNone). Never raises: a weak element degrades to string."""
        local = el.get("name")
        forced = self.ov.get("types", {}).get(f"{owner}.{local}")
        if forced:
            if forced not in FHIR_PRIMITIVES:
                self.notes.append(f"{owner}.{local}: override type {forced!r} is not a FHIR primitive")
            return forced, None

        if el.find(f"{XSD}complexType") is not None:
            return "BackboneElement", None

        inline = el.find(f"{XSD}simpleType")
        if inline is not None:
            restriction = inline.find(f"{XSD}restriction")
            base = strip_ns(restriction.get("base") or "") if restriction is not None else ""
            return BUILTIN.get(base) or self.schema.primitive(base) or "string", None

        ref = el.get("type")
        if ref is None:
            self.notes.append(f"{owner}.{local}: untyped element, degraded to string")
            return "string", None

        primitive = self.schema.primitive(ref)
        if primitive:
            return primitive, None

        name = strip_ns(ref)
        if name in self.schema.complex:
            self.mark(name, direction)
            return self.logical_name(name), name

        self.notes.append(f"{owner}.{local}: unresolved type {ref}, degraded to string")
        return "string", None

    def mark(self, xsd_type, direction):
        """Record that a named type is reachable from `direction`, and recurse.

        Reachability has to descend exactly as far as `walk` does, because `walk` is what
        emits the cross-references and this is what decides which models exist to be
        referenced. `walk` steps into an element that declares an inline complexType; a
        named type cited from inside such a wrapper -- the `<haiglaliigid><item
        type="rtaTeenusHaiglaType"/>` shape, which both registries use for a repeated list --
        is reachable only that way. Following direct `type` attributes alone left 8 models
        across the two layers cited by FSH and never generated, and SUSHI reports that as
        "Cannot read properties of undefined (reading 'sdType')" against the citing line,
        which names neither the missing model nor the reason.
        """
        self._reach(self.reached_from, xsd_type, direction)

    def mark_pkg(self, xsd_type, package):
        """Record that a named type is reachable from an operation of `package`.

        A second tag over the SAME descent as `mark`, deliberately not a second walker. The
        Java sub-package a model belongs to is the set of service families that can reach it:
        one family owns it, more than one makes it shared. That is the rule
        forge-ig/README.md already states for the four types routed by hand, and measuring it
        here rather than listing names in Java is what keeps a widened operations.txt from
        silently re-homing nothing. A separate copy of this descent is how the direction pass
        lost 8 models, so there is one copy and both tags ride it.
        """
        if package:
            self._reach(self.reached_by_pkg, xsd_type, package)

    def mark_family(self, xsd_type, family):
        """Record that a named type is reachable from an operation of `family`.

        A third tag over the one descent `mark` makes, for the same reason `mark_pkg` is:
        a separate walker is how the direction pass lost 8 models. The family and the Java
        sub-package are measured the same way but are NOT the same answer -- `java.packages`
        groups by where a class should live and merges families that share a package, while
        a family is the service's own partition -- so they are two stores, not one.
        """
        if family:
            self._reach(self.reached_by_family, xsd_type, family)

    def mark_particles(self, ct, direction):
        self._reach_particles(self.reached_from, ct, direction)

    def _reach(self, store, xsd_type, tag):
        seen = store.setdefault(xsd_type, set())
        if tag in seen:
            return
        seen.add(tag)
        self._reach_particles(store, self.schema.complex[xsd_type], tag)

    def _reach_particles(self, store, ct, tag):
        for el in self.schema.particles(ct):
            ref = el.get("type")
            if ref and strip_ns(ref) in self.schema.complex:
                self._reach(store, strip_ns(ref), tag)
            inline = el.find(f"{XSD}complexType")
            if inline is not None:
                self._reach_particles(store, inline, tag)

    # ---- element walk ------------------------------------------------------

    def walk(self, owner, ct, prefix, declaring, direction, rules, depth=0):
        if depth > 12:
            self.notes.append(f"{owner}: element nesting deeper than 12, truncated at {prefix}")
            return
        # Three kinds of node carry a value on the wire, and all three go through one emission
        # path so they get the same facets. Up to 0.63.0 only the first was read: a type with
        # `xsd:simpleContent` (KIRST's ContentRef, the base64 attachment body) compiled to an
        # EMPTY model, and its Java record to `ContentRef() {}`, so a request built from it
        # sent the attachment without its content; and every `xsd:attribute` was dropped.
        nodes = [(text, "text") for text in self.schema.simple_content(ct)]
        nodes += [(el, "element") for el in self.schema.particles(ct, self.notes, owner)]
        nodes += [(attr, "attribute") for attr in self.schema.attributes(ct, self.notes, owner)]
        for el, form in nodes:
            local = el.get("name")
            if local is None:
                self.notes.append(f"{owner}: unnamed particle skipped (ref / any / choice) at {prefix or owner}")
                continue
            field = self.field_name(owner, local)
            path = f"{prefix}.{field}" if prefix else field
            if form == "element":
                lo, hi = cardinality(el)
            elif form == "attribute":
                lo, hi = (1 if el.get("use") == "required" else 0), "1"
            else:
                # The text of an element is present whenever the element is; an empty one
                # reads back as null, so it is optional rather than claimed 1..1.
                lo, hi = 0, "1"
            fsh_type, xsd_type = self.element_type(owner, el, direction)

            # What the schema constrains beyond the type. `element_type` resolves a
            # restriction chain down to a FHIR primitive and drops every facet on the way,
            # which is why a model built from it can only check shape. Read them back.
            facets = self.schema.inline_facets(el) or (
                self.schema.facets(el.get("type")) if el.get("type") else None)
            binding, binding_strength, value_set = None, None, None
            if facets and facets["codes"] and fsh_type == "string":
                # An element the schema restricts to a code list is a `code`, not free text.
                # forge-model-gen maps both to String, so the Java is unchanged.
                fsh_type = "code"
                binding, binding_strength = self.register_valueset(facets, owner, path)
            elif facets and facets["codes"]:
                # A code list on a NON-string type -- KIRST's kindlustuseOmadused 1..8,
                # kindlustusliik, paa_staatus; rets's soodusmaar. FHIR forbids a binding on
                # an integer (eld-11), and retyping the element to `code` would turn an
                # Integer field into a String in every consumer. So the type stays, the list
                # is still published as a CodeSystem + ValueSet, the element points at it
                # through wire-value-set, and an invariant is what actually enforces it.
                # Up to 0.63.0 these lists were dropped without a note.
                value_set, _ = self.register_valueset(facets, owner, path)

            short, definition = self.prose(owner, path, local, el, declaring)

            rules.append(f"* {path} {lo}..{hi} {fsh_type} {fsh_string(short)} {fsh_string(definition)}")
            if binding:
                rules.append(f"* {path} from {binding} ({binding_strength})")
            if value_set:
                key = self.register_codes_invariant(facets, owner, path, fsh_type)
                if key:
                    rules.append(f"* {path} obeys {key}")
            rules += self.facet_rules(owner, path, fsh_type, facets)
            if facets and facets["pattern"]:
                rules.append(f"* {path} obeys {self.register_invariant(facets, owner, path, fsh_type)}")
            if el.get("default") is not None:
                # R5 has no defaultValue[x]; meaningWhenMissing is the element FHIR keeps for
                # exactly this ("what an absent value means").
                rules.append(f"* {path} ^meaningWhenMissing = "
                             f"{fsh_string('Absent means ' + el.get('default') + ' (the schema default).')}")

            # Element-level extensions. Indices are counted, never literal: two literals
            # writing [0] silently overwrite each other in FSH's index assignment.
            ext = []
            if field != local:
                # ELEMENT-level wire-name: this element was renamed, so record the schema's
                # own spelling. Same extension URL as the model-level envelope marker in
                # render(), a different meaning -- see "Messages vs data types" in the module
                # docstring. Do not conclude from this that the OWNING model is an operation.
                ext.append((f"{EXT}wire-name", "valueString", fsh_string(local)))
            if form != "element":
                # forge-model-gen reads this to write an XML attribute or the element's text
                # instead of a child element.
                ext.append((f"{EXT}wire-form", "valueCode", f"#{form}"))
            if el.get("nillable") == "true":
                # xsi:nil has no FHIR counterpart: an empty element and a nil one are both
                # just "absent" in a logical model. Recorded so a reader of the guide -- and
                # a writer of the message -- knows the registry may send <x xsi:nil="true"/>.
                ext.append((f"{EXT}wire-nillable", "valueBoolean", "true"))
            if value_set:
                ext.append((f"{EXT}wire-value-set", "valueCanonical", value_set))
            if facets and facets["minLength"]:
                if fsh_type in ("string", "code"):
                    ext.append((HL7_MIN_LENGTH, "valueInteger", facets["minLength"]))
                else:
                    self.notes.append(f"{owner}.{path}: minLength {facets['minLength']} on a "
                                      f"{fsh_type}, not carried")
            if facets and facets["fractionDigits"]:
                ext.append((HL7_MAX_DECIMAL_PLACES, "valueInteger", facets["fractionDigits"]))
            if facets and facets["totalDigits"]:
                # FHIR has no total-digits facet and no extension for one.
                ext.append((f"{EXT}wire-total-digits", "valueInteger", facets["totalDigits"]))
            for i, (url, value_field, literal) in enumerate(ext):
                rules.append(f'* {path} ^extension[{i}].url = "{url}"')
                rules.append(f"* {path} ^extension[{i}].{value_field} = {literal}")

            if form == "element" and fsh_type == "BackboneElement" and el.find(f"{XSD}complexType") is not None:
                self.walk(owner, el.find(f"{XSD}complexType"), path,
                          f"{declaring}.{local}", direction, rules, depth + 1)

    def facet_rules(self, owner, path, fsh_type, facets):
        """maxLength and the value bounds, which FHIR's ElementDefinition carries natively."""
        if not facets:
            return []
        rules = []
        if facets["maxLength"]:
            if fsh_type in ("string", "code"):
                rules.append(f'* {path} ^maxLength = {facets["maxLength"]}')
            else:
                self.notes.append(f"{owner}.{path}: maxLength {facets['maxLength']} on a "
                                  f"{fsh_type}, not carried")
        for side, inclusive, exclusive, step in (("min", "minInclusive", "minExclusive", 1),
                                                 ("max", "maxInclusive", "maxExclusive", -1)):
            bound = facets[inclusive]
            if bound is None and facets[exclusive] is not None:
                # An exclusive bound has an inclusive equivalent only on a discrete type.
                if fsh_type in STRINGIFIABLE:
                    bound = str(int(facets[exclusive]) + step)
                else:
                    self.notes.append(f"{owner}.{path}: {exclusive} {facets[exclusive]} on a "
                                      f"{fsh_type} has no FHIR counterpart, not carried")
                    continue
            if bound is None:
                continue
            suffix = BOUND_SUFFIX.get(fsh_type)
            if suffix is None:
                self.notes.append(f"{owner}.{path}: {side} bound {bound} on a {fsh_type}, "
                                  f"which has no {side}Value[x], not carried")
                continue
            literal = bound if suffix in ("Integer", "PositiveInt", "UnsignedInt", "Decimal") \
                else fsh_string(bound)
            rules.append(f"* {path} ^{side}Value{suffix} = {literal}")
        return rules

    # ---- model emission ----------------------------------------------------

    def message(self, root_element_name, el):
        """One operation's top-level element -> a message model.

        The element carries its complexType one of two ways and both are in use: KIRST
        declares it inline, rets names it and refers to it (`<xsd:element
        name="koostoime_list_apteek" type="rts:koostoime_list_apteek"/>`). Resolving the
        named form here rather than at the call site keeps every later step -- bodies,
        direction, walking -- reading one node whichever way the schema spelled it.
        """
        inline = el.find(f"{XSD}complexType")
        if inline is None:
            named = strip_ns(el.get("type") or "")
            inline = self.schema.complex.get(named)
            if inline is None:
                self.notes.append(f"{root_element_name}: declares neither an inline complexType "
                                  f"nor a named type the schema defines"
                                  + (f" ({named})" if named else "") + "; skipped")
                return None
        bodies = {c.get("name"): strip_ns(c.get("type") or "")
                  for c in self.schema.particles(inline, self.notes, root_element_name)}
        is_response = root_element_name.endswith("Response")
        direction = "response" if is_response else "request"
        part = self.cfg.response_body if is_response else self.cfg.request_body
        body = bodies.get(part)
        if not body:
            self.notes.append(f"{root_element_name}: no {direction} body element <{part}>, skipped")
            return None

        logical = self.logical_name(body)
        # A Response message echoes the request element beside the response one; both levels
        # exist on the wire, so both are walked. Direction stays the message's.
        rules = []
        for child in self.schema.particles(inline):  # already noted above
            local = child.get("name")
            ref = strip_ns(child.get("type") or "")
            lo, hi = cardinality(child)
            short, definition = self.prose(logical, local, local, child, root_element_name)
            rules.append(f"* {local} {lo}..{hi} BackboneElement {fsh_string(short)} {fsh_string(definition)}")
            if ref in self.schema.complex:
                # The echo part of a Response carries the REQUEST shape, so it is marked and
                # walked as request-path however the enclosing message is directed; getting
                # this wrong namespaces half a body the wrong way.
                echoed = is_response and local == self.cfg.response_echo
                self.mark(ref, "request" if echoed else direction)
                # The package tag is NOT direction-sensitive: an echoed request part is still
                # reached by this operation's family, so it rides the same loop to keep the
                # two reachability passes from descending differently.
                self.mark_pkg(ref, self.package_of(root_element_name))
                self.mark_family(ref, self.family_of(root_element_name))
                self.walk(logical, self.schema.complex[ref], local, ref,
                          "request" if echoed else direction, rules)
        self.register(body, logical, direction, root_element_name, rules, "message")
        return logical

    def data_type(self, xsd_type):
        directions = self.reached_from.get(xsd_type, set())
        # Both directions -> the request (namespaced) form, which Jackson also reads.
        direction = "request" if "request" in directions else "response"
        logical = self.logical_name(xsd_type)
        rules = []
        self.walk(logical, self.schema.complex[xsd_type], "", xsd_type, direction, rules)
        self.register(xsd_type, logical, direction, None, rules, "data type",
                      both="request" in directions and "response" in directions)

    def register(self, xsd_type, logical, direction, root, rules, kind, both=False):
        if logical in self.models:
            existing = self.models[logical]
            if existing["xsd"] == xsd_type:
                # One schema type serving several operations, not a clash: rets gives three
                # retseptide_loetelu_* operations the one `retseptideLoeteluResponse` body.
                # The shape is already modelled, so the later operations are recorded against
                # it rather than compiling a second identical model under a mangled name.
                if root and root not in existing["also_roots"] and root != existing["root"]:
                    existing["also_roots"].append(root)
                    # One shape, several operations: if they are not all of one family the
                    # model belongs to no single family, so it widens to the shared code
                    # rather than keeping whichever operation happened to register first.
                    later = self.family_of(root)
                    if later and existing["family"] and later != existing["family"]:
                        existing["family"] = self.shared_family
                    elif later and not existing["family"]:
                        existing["family"] = later
                return
            self.notes.append(f"{logical}: name collision between {existing['xsd']} "
                              f"and {xsd_type}; add a `names` override")
            return
        title, description = self.model_prose(xsd_type, logical, root is not None, root)
        # A message takes its own operation's declared family; a data type takes the one
        # family that reaches it, or the shared code when several do. No fallback: an
        # unclassified model publishes no wire-family at all. See the module docstring.
        if root:
            family = self.family_of(root)
        else:
            reached = self.reached_by_family.get(xsd_type, set())
            family = next(iter(reached)) if len(reached) == 1 else \
                (self.shared_family if reached else None)
        self.models[logical] = {
            "xsd": xsd_type, "id": self.model_id(logical), "direction": direction,
            "root": root, "rules": rules, "kind": kind, "title": title,
            "description": description, "both": both, "also_roots": [], "family": family,
        }

    # ---- FSH text ----------------------------------------------------------

    def render(self, logical):
        m = self.models[logical]
        out = [
            f"// Generated by scripts/generators/gen-xroad-fsh.py from {self.cfg.wsdl.name}.",
            f"// Schema type: {m['xsd']}. Do not hand-edit — change the schema or the override file.",
            f"// Element order is the schema's {('xsd:sequence' )} order and is load-bearing.",
        ]
        if m["both"]:
            out.append("// Reached from both directions; emitted in the request (namespaced) form, "
                       "which Jackson also reads.")
        if m["also_roots"]:
            out.append(f"// The schema gives this one shape to several operations; also the body of "
                       f"{', '.join(m['also_roots'])}.")
        out += [
            "",
            f"Logical: {logical}",
            f"Id: {m['id']}",
            f"Title: {fsh_string(m['title'])}",
            f"Description: {fsh_string(m['description'])}",
            "Characteristics: #can-be-target",
            f'* ^url = "{self.cfg.canonical}/{m["id"]}"',
            f'* ^version = "{self.cfg.version}"',
            "* ^status = #draft",
            "* ^experimental = false",
        ]
        # The indices are positions in ONE StructureDefinition.extension array, so they are
        # counted rather than written as literals: wire-name is conditional on the model
        # being a message and wire-family on the family being declared, and a literal [2]
        # for one of them silently overwrites the other in FSH's index assignment.
        ext = [
            ("wire-direction", "valueCode", f"#{m['direction']}"),
            ("wire-namespace", "valueUri", f'"{self.cfg.namespace}"'),
        ]
        if m["root"]:
            # MODEL-level wire-name: the envelope marker, emitted for messages ONLY, and the
            # one signal a consumer may read as "the service answers this call". Element-level
            # wire-name above means something else entirely. Adding it to a data type here,
            # or dropping it from an envelope, silently re-partitions every guide built on it.
            ext.append(("wire-name", "valueString", fsh_string(m["root"])))
        if m["family"]:
            # Omitted, never defaulted, when the family is not declared: see the docstring.
            ext.append(("wire-family", "valueCode", f"#{m['family']}"))
        for i, (slug, value_field, literal) in enumerate(ext):
            out += [
                f'* ^extension[{i}].url = "{EXT}{slug}"',
                f"* ^extension[{i}].{value_field} = {literal}",
            ]
        out += [""] + m["rules"] + [""]
        return "\n".join(out)


FSH_BARE_CODE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_.\-]*$")


# FHIR's `code` primitive: no leading or trailing whitespace, and never whitespace alone.
# A registry may still use a blank as a sentinel -- rets spells "open" as a single space --
# and such a value cannot be a concept in a CodeSystem however it is quoted.
FHIR_CODE = re.compile(r"^[^\s]+(\s?[^\s]+)*$")

# The FHIR primitives FHIRPath `matches()` will accept. It is defined on String, and the
# spec implicitly converts only these; on anything else the expression ERRORS at evaluation
# rather than returning false, so the invariant never runs and every value passes. An
# allowlist rather than a list of numeric types on purpose: a pattern on a date- or
# boolean-typed element would fail the same way, and the schema is free to add one.
MATCHABLE = {"string", "code", "id", "uri", "url", "canonical", "oid", "uuid", "markdown", "base64Binary"}

# Types whose `toString()` is known to reproduce the lexical form an xsd:pattern was written
# against, so the pattern can be applied to the stringified value. The integer family only,
# and deliberately NOT decimal: FHIR keeps a decimal's scale, so `toString()` on 5.0 yields
# "5.0" and a `^\d+$` written for the XSD lexical space would start REJECTING values the
# registry accepts -- trading an invariant that never fires for one that fires wrongly, which
# is the worse of the two. A pattern on any other type stops the run instead of being
# rendered into something plausible: whoever needs it can add the type here once they have
# checked what toString() yields for it.
STRINGIFIABLE = {"integer", "positiveInt", "unsignedInt", "integer64"}

# FHIR ids are capped at 64 characters. An id built from an element path can exceed it
# (`nimistu_muudatused`'s inline `suund` list reaches 66), and SUSHI rejects the resource
# outright, so the overflow is folded into a short digest of the full id rather than simply
# cut -- cutting alone would collide two long sibling paths that share a prefix.
def fhir_id(raw):
    if len(raw) <= 64:
        return raw
    digest = hashlib.sha1(raw.encode("utf-8")).hexdigest()[:6]
    return raw[: 64 - len(digest) - 1].rstrip("-") + "-" + digest


def TypeNaming_dekebab(kebab_id):
    """`TypeNaming.dekebab` from forge-model-gen, mirrored so the check above tests what the
    Java emitter will actually do rather than an approximation of it."""
    return "".join(p[:1].upper() + p[1:] for p in kebab_id.split("-") if p)


def fsh_code(code):
    """`#ava`, but `#"ÜP"` — FSH needs a quoted code once it leaves [A-Za-z0-9_.-]."""
    return f"#{code}" if FSH_BARE_CODE.match(code) else f'#"{code}"'


def split_code_prefix(code, display):
    """A concept's label and, when the registry restated the code in it, the original.

    Where a code is a bare number the registry writes its label as "1 - haigestumine", so
    the label stands alone in a dropdown. FHIR renders `display` beside the code, so
    carrying that verbatim gives "1 - 1 - haigestumine". The prefix is dropped from the
    display and the registry's own string is kept as the concept's definition, so nothing
    the schema said is lost.

    The match is anchored on this concept's own code, so a label that merely starts with
    a digit, or `la` -> "Lapsendamisleht", is left alone; and a label that is nothing but
    its own code keeps it, since an empty display would be worse than a redundant one.
    """
    if not display:
        return display, None
    m = re.match(rf"\s*{re.escape(code)}\s*[-\u2013\u2014:]\s+(.+)", display)
    if not m:
        return display, None
    return m.group(1).strip(), display


def render_terminology(emitter):
    """One FSH file holding every code list the schema restricts an element to.

    These are the registry's code lists, so they are minted under the registry's own
    canonical, not ours. Each code carries the schema's own `xroad:title` as its display:
    the registry writes them, so `ha` reads as "Haigusleht" rather than as four letters,
    and `$lookup` has something to answer with. They are Estonian, which is what the
    registry's own screens say, so the code system declares `^language = #et` whenever
    every display it took was Estonian or untagged. A code the schema left unlabelled gets
    no display at all rather than one invented from its own spelling.
    """
    if not emitter.valuesets:
        return None
    base = emitter.base_canonical
    out = [
        "// Generated by scripts/generators/gen-xroad-fsh.py from "
        f"{emitter.cfg.wsdl.name}.",
        "// The schema's xsd:enumeration lists, as code systems and the value sets that bind",
        "// to them. Do not hand-edit — change the schema or the override file.",
    ]
    def concept_line(c):
        display, definition = split_code_prefix(c["code"], c["display"])
        line = f"* {fsh_code(c['code'])}"
        if display:
            line += f" {fsh_string(display)}"
            if definition:
                line += f" {fsh_string(definition)}"
        return line

    for key in sorted(emitter.valuesets):
        vs = emitter.valuesets[key]
        name = pascal(vs["id"].replace("-", " ").title().replace(" ", ""))
        title = vs.get("title") or f"{vs['source']} ({len(vs['codes'])} codes)"
        restricts_to = f"Codes {vs['source']} restricts an element to."
        every_code = f"Every code of {vs['source']}."
        if vs.get("incomplete"):
            omitted = (" One value of this list is omitted because FHIR's code primitive cannot "
                       "carry it, so elements bind this preferred rather than required.")
            restricts_to += omitted
            every_code += omitted
        out += [
            "",
            f"CodeSystem: {name}Cs",
            f"Id: {vs['id']}",
            f"Title: {fsh_string(title)}",
            f"Description: {fsh_string(restricts_to)}",
            f'* ^url = "{base}/CodeSystem/{vs["id"]}"',
            f'* ^version = "{emitter.cfg.version}"',
            "* ^status = #draft",
            "* ^experimental = false",
            "* ^caseSensitive = true",
            "* ^content = #complete",
        ] + ([] if any(c["lang"] == "en" for c in vs["codes"]) else ["* ^language = #et"]) + [
            concept_line(c) for c in vs["codes"]
        ] + [
            "",
            f"ValueSet: {name}Vs",
            f"Id: {vs['id']}",
            f"Title: {fsh_string(title)}",
            f"Description: {fsh_string(every_code)}",
            f'* ^url = "{base}/ValueSet/{vs["id"]}"',
            f'* ^version = "{emitter.cfg.version}"',
            "* ^status = #draft",
            "* ^experimental = false",
            f'* include codes from system {base}/CodeSystem/{vs["id"]}',
        ]
    return "\n".join(out) + "\n"


def render_invariants(emitter):
    """The schema's xsd:pattern facets as FHIRPath invariants.

    An xsd:pattern is implicitly anchored and FHIRPath `matches()` is not, so each is
    anchored here. Without this the regex would match a substring and let a longer,
    invalid value through — a check that is worse than none, because it reports success.
    """
    if not emitter.invariants:
        return None
    out = [
        "// Generated by scripts/generators/gen-xroad-fsh.py from "
        f"{emitter.cfg.wsdl.name}.",
        "// xsd:pattern facets (anchored) and code lists on non-string types. Do not hand-edit.",
    ]
    for key in sorted(emitter.invariants):
        inv = emitter.invariants[key]
        if "expression" in inv:
            # A code-list invariant (register_codes_invariant): no regex, so no escaping.
            out += [
                "",
                f"Invariant: {key}",
                f"Description: {fsh_string(inv['description'])}",
                "Severity: #error",
                f"Expression: {fsh_string(inv['expression'])}",
            ]
            continue
        pattern = inv["pattern"]
        description = f"Must match the schema pattern {pattern}"
        # Two different string syntaxes sit between this regex and the engine that runs it,
        # and each eats a backslash.
        #
        # The inner one is FHIRPath's: `'...'` is a FHIRPath string literal with its own
        # escape set, and `\d` is not in it. An expression carrying a bare `\d` does not
        # match digits -- it fails to PARSE ("Unknown FHIRPath character escape \d"), so the
        # invariant never runs and every value passes. All six KIRST patterns shipped that
        # way in 0.56.0: isikukood, doctor code, speciality, nimistu, phone and email were
        # all inert, which is worse than having no invariant because the guide claims the
        # check exists. Doubling the backslash is what gets a literal one to the regex
        # engine, which has understood `\d` all along.
        #
        # The outer one is FSH's, handled by fsh_string. Rewriting `\d` to `[0-9]` instead
        # would dodge both, but it would also paraphrase the registry's own constraint, and
        # these patterns are quoted from the schema rather than restated for exactly the
        # same reason the descriptions are.
        # `matches()` only accepts the MATCHABLE primitives. On an integer -- and KIRST
        # types `aasta` as one, with an inline `\d{4}` beside it -- the expression does not
        # evaluate to false, it ERRORS, so the invariant never runs and every value passes.
        # That is the same inert-invariant shape as the `\d` escaping bug above, reached a
        # different way, and the IG Publisher is what reports it: SUSHI compiles it happily.
        # `toString()` on the integer family reproduces the digits, so converting first
        # preserves the registry's own pattern instead of paraphrasing it, and 2026 -> "2026"
        # satisfies `^\d{4}$`. Two ways it is marginally stricter than the XSD, both chosen
        # rather than inherited: a lexical form carrying leading zeros is parsed before
        # toString sees it, and a negative value stringifies with its sign, so -5 fails
        # `^\d{0,3}$`. Both are what the registry means by a digit pattern; neither is what
        # the XSD literally states. Types outside STRINGIFIABLE do not reach here -- they
        # stop the run, rather than ship an expression that fires wrongly.
        subject = "$this" if inv["matchable"] else "$this.toString()"
        expression = fsh_string(f"{subject}.matches('^{pattern}$')".replace("\\", "\\\\"))
        out += [
            "",
            f"Invariant: {key}",
            f"Description: {fsh_string(description)}",
            "Severity: #error",
            f"Expression: {expression}",
        ]
    return "\n".join(out) + "\n"


def read_operations(path):
    """The operation list and its `#@family` declarations.

    Returns (operations, families): the element names in file order, and the
    operation -> family token map built from the directives.

    The two sentinels are deliberately different in kind. `#@family X` sets the family for
    everything after it; a BLANK line clears it. Clearing on blanks rather than on the next
    directive is what lets a block carry no family: the file's own paragraph breaks already
    separate the families, so an untagged block needs no sentinel of its own and cannot
    silently inherit its neighbour's. The alternative -- family persists until replaced --
    would have given kirst's `pks_*` operations the `prescription` family of the block above
    them, and the error would have shipped looking exactly like a decision. Those two are
    tagged now (the term's expansion came from domain documentation outside this repo), but that is the point: the gap
    stayed visible until someone could close it, instead of being papered over on day one.
    """
    operations, families, current = [], {}, None
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line:
            current = None
        elif line.startswith("#@family"):
            parts = line.split()
            if len(parts) != 2:
                sys.exit(f"{path.name}: `{line}` -- #@family takes exactly one token")
            current = parts[1]
        elif line.startswith("#"):
            continue
        else:
            operations.append(line)
            if current:
                families[line] = current
    return operations, families


def report_families(emitter, operations_path):
    """Say what `wire-family` landed where, and name every model that got none.

    The unclassified set is printed rather than counted because it is a worklist: a model
    with no family is a gap in the operation list's directives, and the only way to close
    it is for someone to decide which family those operations form. Counting them would
    make the gap a statistic; naming them makes it an item.
    """
    counts = collections.Counter(m["family"] for m in emitter.models.values() if m["family"])
    unclassified = sorted(n for n, m in emitter.models.items() if not m["family"])
    print(f"wire-family: {sum(counts.values())} of {len(emitter.models)} models classified "
          f"into {len(counts)} families ({dict(sorted(counts.items()))})")
    if unclassified:
        print(f"wire-family: {len(unclassified)} model(s) carry NO family and publish none; "
              f"tag their operations in {operations_path.name} to classify them:\n  "
              + "\n  ".join(unclassified), file=sys.stderr)


def write_java_packages(emitter, path):
    """Emit model name -> Java sub-package, measured off the schema.

    The Java emitter cannot compute this: it sees StructureDefinition URLs, never the WSDL,
    so it cannot know which operations reach a type. Shipping the answer as a committed
    manifest keeps the measurement where the schema is and makes a re-homing visible in a
    diff -- which a map of names inside IgModelGenerator would not, because nothing there
    would change when operations.txt widens.

    A message belongs to its own operation's family. A data type belongs to the one family
    that reaches it, or to `java.shared_package` when several do.
    """
    java = emitter.ov.get("java", {})
    shared = java.get("shared_package")
    targets = java.get("targets", {})
    rows, shared_n = [], 0
    for logical, m in sorted(emitter.models.items()):
        if m["root"]:
            package = emitter.package_of(m["root"])
        else:
            reached = emitter.reached_by_pkg.get(m["xsd"], set())
            if len(reached) == 1:
                package = next(iter(reached))
            elif reached:
                package, shared_n = shared, shared_n + 1
            else:
                package = java.get("default_package")
        name = targets.get(logical, logical)
        if "." in name:
            sys.exit(f"java.targets[{logical}] must be a bare class name, was {name!r}: "
                     f"the package is measured, not declared.")
        rows.append((logical, f"{package}.{name}" if package else name))

    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(
        "# Model name -> Java sub-package.ClassName, written by "
        "scripts/generators/gen-xroad-fsh.py.\n"
        "# Do not hand-edit: a family comes from which operations reach the type (one family\n"
        "# owns it, several make it shared), and a class name only differs from the model name\n"
        "# where the override file's java.targets says so. Read by IgModelGenerator.\n"
        + "".join(f"{n} {t}\n" for n, t in rows), encoding="utf-8")
    counts = collections.Counter(t.rsplit(".", 1)[0] for _, t in rows if "." in t)
    print(f"java packages: {len(rows)} models -> {path} "
          f"({dict(sorted(counts.items()))}; {shared_n} shared by more than one family, "
          f"{len(targets)} renamed by override)")


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("wsdl", type=pathlib.Path)
    ap.add_argument("operations", type=pathlib.Path,
                    help="one operation element name per line; # comments and blanks ignored, "
                         "`#@family <token>` declares the wire-family of the lines that "
                         "follow it and a blank line clears it")
    ap.add_argument("out", type=pathlib.Path, help="FSH output directory")
    ap.add_argument("--overrides", type=pathlib.Path,
                    help="JSON: models/elements prose, types narrowing, names remapping (IXE.03 AC-3)")
    ap.add_argument("--namespace",
                    help="the producer XML namespace URI. Defaults to the WSDL's own "
                         "targetNamespace; pass it only to assert what you expect, and "
                         "generation fails if the schema disagrees.")
    ap.add_argument("--prefix", default="",
                    help="id prefix; empty when the canonical path already carries the "
                         "registry segment (…/fhir/kirst/StructureDefinition/tvl-arst-2)")
    ap.add_argument("--canonical",
                    default="https://tervisekassa.ee/fhir/kirst/StructureDefinition",
                    help="canonical base. Registry-shaped models are the registry's "
                         "artefacts and are minted under its own domain, not ours")
    ap.add_argument("--version", default="0.1.0")
    ap.add_argument("--java-packages", type=pathlib.Path,
                    help="write the Java sub-package manifest here. Requires a `java` section "
                         "in the override file. Omit it for a registry whose records are flat.")
    # Which child of an operation element holds the payload. A producer picks these names
    # once and keeps them, but they are NOT the same across producers: KIRST wraps bodies in
    # <request>/<response>, rets in <keha> with the echoed query in <paring>. Reading them
    # from flags is what lets one generator serve both; hardcoding KIRST's spelling made
    # every rets message look like it had no body at all.
    ap.add_argument("--request-body", default="request",
                    help="child element of a request operation element that holds the payload")
    ap.add_argument("--response-body", default="response",
                    help="child element of a Response operation element that holds the payload")
    ap.add_argument("--response-echo", default="request",
                    help="child element of a Response operation element that echoes the "
                         "request; it is walked as request-path whatever the message's own "
                         "direction")
    args = ap.parse_args()

    operations, op_family = read_operations(args.operations)
    overrides = json.loads(args.overrides.read_text(encoding="utf-8")) if args.overrides else {}

    schema = Schema(args.wsdl)
    if not schema.target_namespace:
        sys.exit(f"{args.wsdl.name} declares no targetNamespace; pass --namespace")
    if args.namespace and args.namespace != schema.target_namespace:
        sys.exit(f"--namespace {args.namespace} disagrees with {args.wsdl.name}'s "
                 f"targetNamespace {schema.target_namespace}. The wire namespace is the "
                 f"schema's to state; drop the flag or fix the expectation.")
    args.namespace = schema.target_namespace
    emitter = Emitter(schema, args, overrides)
    emitter.op_family = op_family

    unknown = [op for op in operations if op not in schema.elements]
    if unknown:
        sys.exit(f"not a top-level element in {args.wsdl.name}: {', '.join(unknown)}")

    for op in operations:
        emitter.message(op, schema.elements[op])

    # Every named type reached from a selected operation, minus the bodies already inlined
    # into a message. Sorted so a run is reproducible.
    inlined = {m["xsd"] for m in emitter.models.values()}
    for xsd_type in sorted(emitter.reached_from):
        if xsd_type not in inlined:
            emitter.data_type(xsd_type)

    # The Java emitter derives its class name by de-kebabbing the model id out of the URL,
    # and both IG layers promise that name equals the model's own. A name that does not
    # survive the round trip breaks that silently -- javac reports only a public class in the
    # wrong file, naming neither the model nor the cause -- so it stops the run here instead.
    drifted = [
        (logical, m["id"], TypeNaming_dekebab(m["id"]))
        for logical, m in sorted(emitter.models.items())
        if TypeNaming_dekebab(m["id"]) != logical
    ]
    if drifted:
        sys.exit(
            f"{len(drifted)} model name(s) do not survive kebab -> de-kebab, so the emitted Java "
            f"class would not be the name the IG publishes:\n"
            + "\n".join(f"  {n}  (id {i})  would emit  {back}" for n, i, back in drifted)
            + "\n\nAdd a `names` override, or fold the acronym run in pascal()."
        )

    report_families(emitter, args.operations)

    if args.java_packages:
        write_java_packages(emitter, args.java_packages)

    args.out.mkdir(parents=True, exist_ok=True)

    # Clear this generator's previous output first. Model ids come from the schema and the
    # --prefix, so a renaming run writes new files and leaves the old ones in place; SUSHI
    # would then compile both and publish two models for one schema type. Only files
    # carrying this generator's own header are removed, so anything hand-written in the
    # directory survives.
    marker = "Generated by scripts/generators/gen-xroad-fsh.py"
    stale = 0
    for existing in sorted(args.out.glob("*.fsh")):
        if marker in existing.read_text(encoding="utf-8"):
            existing.unlink()
            stale += 1

    for logical in sorted(emitter.models):
        (args.out / f"{emitter.models[logical]['id']}.fsh").write_text(
            emitter.render(logical), encoding="utf-8")

    terminology = render_terminology(emitter)
    if terminology:
        (args.out / "terminology.fsh").write_text(terminology, encoding="utf-8")
    invariants = render_invariants(emitter)
    if invariants:
        (args.out / "invariants.fsh").write_text(invariants, encoding="utf-8")

    messages = sum(1 for m in emitter.models.values() if m["root"])
    both = sum(1 for m in emitter.models.values() if m["both"])
    rules = sum(len(m["rules"]) for m in emitter.models.values())
    codes = sum(len(v["codes"]) for v in emitter.valuesets.values())
    labelled = sum(1 for v in emitter.valuesets.values() for c in v["codes"] if c["display"])
    print(f"removed {stale} file(s) from the previous run")
    print(f"terminology: {len(emitter.valuesets)} code systems / value sets "
          f"({codes} codes, {labelled} with a display from the schema), "
          f"{len(emitter.invariants)} invariant(s) from xsd:pattern")
    print(f"{len(emitter.models)} models -> {args.out}  "
          f"({messages} messages, {len(emitter.models) - messages} data types, "
          f"{both} reached from both directions, {rules} rules)")
    described = emitter.documented + emitter.undocumented
    print(f"prose: {described} elements took the fallback -- "
          f"{emitter.documented} from the schema's own xsd:documentation, "
          f"{emitter.undocumented} with no description anywhere. "
          f"Authored prose in the override file replaces either.")
    if emitter.notes:
        print(f"--- {len(set(emitter.notes))} schema weakness(es), all degraded not fatal:",
              file=sys.stderr)
        for note in dict.fromkeys(emitter.notes):
            print("  " + note, file=sys.stderr)


if __name__ == "__main__":
    main()
