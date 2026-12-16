# forge-ig — logical models for the integration exchanges

FHIR Logical Models (`kind: logical`), authored in FSH, compiled by SUSHI, and read by
`forge-model-gen` to emit the Java that IXE and the business modules compile against.
They exist so a wire-shape error fails validation instead of returning silent nulls.

Each layer's compiled models are also shipped as classpath conformance, so a consumer
stages them for `$validate` from its own dependencies rather than fetching an IG at
runtime. All four model layers' Java ships in `forge-ee` (module moves: `forge-xroad-kirst`,
`forge-xroad-rets` and `forge-exchange`, like `forge-cda`, `forge-xroad-tam`, `-rr` and
`-ravimiregister`, → `forge-ee`; `forge-cda-xsl` → `forge-ee-xsl`), each in its own package, with
its conformance at the same classpath path as before:

| Layer | Java | Shipped conformance |
|---|---|---|
| `wire-common` | none — eight extension definitions, no models | `org/helex/forge/xroad/conformance/` |
| `kirst-wire` | `forge-ee` — `…xroad.kirst.tvl`, plus 4 shared types in `…kirst.common` | `org/helex/forge/xroad/kirst/conformance/` |
| `rets-wire` | `forge-ee` — `…xroad.rets`, flat | `org/helex/forge/xroad/rets/conformance/` |
| `exchange` | `forge-ee` — `…exchange.incapacity` | `org/helex/forge/exchange/conformance/` |
| `message` | `forge-ee` — one sub-package per family: `…exchange.birth`, `.blood`, `.certificate`, `.document`, `.donation`, `.food`, `.notice`, `.referral`, `.registration`, `.registry`, `.restraint`, `.waitlist` | `org/helex/forge/exchange/message/conformance/` |

`wire-common` holds only the `wire-name` / `wire-direction` / `wire-namespace` /
`wire-family` model extensions and the `wire-form` / `wire-nillable` / `wire-value-set` /
`wire-total-digits` element extensions every wire model cites. They describe the wire layer, not a registry, and are
minted under `https://helex.org/fhir/StructureDefinition/` rather than under any
registry's canonical — so they ship with `:forge-xroad`, the generic transport jar
`forge-ee`'s registry clients depend on (`api`). Two registries cannot
each carry a copy: that is two StructureDefinitions under one id, which SUSHI rejects.
Leaving them in `kirst-wire` would have been worse than it looks — every other registry's
conformance would then depend on the KIRST jar for four extensions that say nothing
about KIRST.

Layout and `index.txt` follow `forge-definitions-r5`, whose consumers already read an
index rather than scanning the classpath.

This directory is **not a Gradle subproject** — it has no `build.gradle.kts`, so it ships
no jar. Its two tasks live in the root `build.gradle.kts`.

## Two kinds of layer, deliberately different shapes

| | `input/fsh/{kirst,rets}-wire/` | `input/fsh/{exchange,message}/` |
|---|---|---|
| Shape | the registry's | country-neutral |
| Element names | the service schema's, Estonian | English |
| Authored | **generated** from the WSDL | by hand |
| Carries wire extensions | yes | no |
| Crosses | the X-Road wire | the message bus |

Keeping them apart is the point: a clinical module asking for a certificate should not
have to know what a registry calls a field, and a wire record must not drift from the
schema just because an English name would read better. The wire column holds one layer
per registry, never one shared wire layer — `kirst-wire` and `rets-wire` are two
registries' own shapes, and the section on terminology below shows what goes wrong when
they are treated as one.

### What the schema constrains, and what survives into FHIR

A logical model that keeps only name, type and cardinality lets `$validate` pass a
200-character `tvlStaatus` of `"BANANA"`. The generator therefore carries every facet the two
schemas use out of the WSDL, each into the closest thing FHIR has for it:

| In the WSDL | In the guide | `kirst-wire` | `rets-wire` |
|---|---|---|---|
| `xsd:enumeration` on a string | a CodeSystem + a ValueSet, bound `required` | 70 lists | 28 lists |
| `xsd:enumeration` on an integer | the same CodeSystem + ValueSet, named by `wire-value-set`, enforced by an `Invariant` | 4 lists, 8 elements | 6 lists, 19 elements |
| `xsd:maxLength`, `xsd:length` | `^maxLength` | 123 elements | 295 elements |
| `xsd:minLength`, `xsd:length` | core extension `minLength` | 72 elements | 166 elements |
| `xsd:pattern` | a FHIRPath `Invariant` the element `obeys` | 16 invariants, 94 uses | 7 invariants, 37 uses |
| `xsd:minInclusive` / `maxInclusive` | `^minValue[x]` / `^maxValue[x]` | 6 bounds | — |
| `xsd:fractionDigits` | core extension `maxDecimalPlaces` | 10 elements | 18 elements |
| `xsd:totalDigits` | `wire-total-digits` (recorded, not enforced: FHIR has no equivalent) | 10 elements | — |
| `nillable="true"` | `wire-nillable` | 30 elements | — |
| `default="…"` | `^meaningWhenMissing` | 16 elements | 10 elements |
| `xsd:attribute` | an element marked `wire-form` `#attribute` | 4 | — |
| `xsd:simpleContent` text | an element `value` marked `wire-form` `#text` | 1 (`ContentRef`) | — |

In total that is 74 code systems / value sets with 664 codes for KIRST and 34 with 171 for rets.
`xsd:whiteSpace` (`collapse` on most restricted strings) is the one facet not carried: it says how
the registry normalises what it receives, not what a sender may put in.

Two rows were silently missing up to 0.63.0, which is what made the guide disagree with the WSDL
in a review: an integer code list (`kindlustatuseOmadusedType` 1–8, `kindlustusliikType`,
`paa_staatusType`, `erkkaartPostituskohtType`) compiled to a bare `integer`, and `nillable`,
`minLength`, the value bounds and the digit facets were never read. A `binding` is not an option
for the integer lists -- FHIR forbids one on an integer (eld-11) -- and retyping those elements to
`code` would turn an `Integer` into a `String` in every consumer, so the type stays and the list is
published beside it. `xsd:simpleContent` was worse than missing: `ContentRef` compiled to an empty
model and its record to `ContentRef() {}`, so an attachment's base64 body never reached the wire.
`forge-model-gen` now reads `wire-form` and writes `isAttribute = true` / `@JacksonXmlText`, and
gives a text-bearing record a small `JsonNode` reader, because Jackson cannot read `@JacksonXmlText`
back into a record's canonical constructor.

Both layers cover every operation their `portType` declares — 62 for KIRST, 42 for rets — so the
counts above are the whole schema's, not a scoped subset's.

Three things are worth knowing about them:

- **An invariant's regex crosses two string syntaxes before it runs.** FSH's, and then
  FHIRPath's: `'...'` is a FHIRPath string literal with its own escape set, and `\d` is
  not in it. An expression carrying a bare `\d` does not match digits — it fails to parse,
  so the invariant never runs and every value passes. All six shipped that way up to
  0.56.0, which made the guide claim six format checks it was not performing. The
  generator doubles the backslash so a literal one reaches the regex engine; the pattern
  itself is still the schema's, not a rewrite of it into `[0-9]`.

- **Codes carry the registry's own labels.** KIRST puts them in `xsd:appinfo` as
  `xroad:title`, not in `xsd:documentation` — 681 of the schema's 693 enumerations have
  one — so `ha` publishes as `"Haigusleht"` and `$lookup` has an answer. They are
  Estonian, and a code system declares `^language = #et` when every display it took was
  Estonian or untagged. A code the schema left unlabelled gets none rather than one
  invented from its own spelling.
- **An element FHIR has already named is renamed.** `id`, `extension` and
  `modifierExtension` exist on every FHIR element, so a logical model that declares its
  own is rejected and the IG cannot be published at all. KIRST has three (`tvlTaType.id`
  and the `id` in both `tvl_taiendamine` bodies). They are emitted as `wireId`, and the
  schema's spelling travels in the `wire-name` extension exactly as a house-convention
  override's would — `forge-model-gen` reads `wireName` for the XML, so the message on the
  wire is unchanged.
- **A label that restates its own code is split.** Where the code is a bare number the
  registry writes `1 - haigestumine`, so the label stands alone in a dropdown; FHIR
  renders `display` *beside* the code, which would give `1 - 1 - haigestumine`. The
  prefix is dropped from the display and the registry's string is kept verbatim as the
  concept's `definition`, so nothing the schema said is lost. The match is anchored on
  that concept's own code, so `la` → `"Lapsendamisleht"` is untouched; 25 of the 80
  codes are affected, all of them in `tv-pohjus` and `tvl-lopetamise-otsus-kood`.
- **Invariant expressions are anchored.** `xsd:pattern` is implicitly anchored and
  FHIRPath `matches()` is not, so every expression is wrapped in `^`…`$`. Without that,
  each one would accept any longer string that merely contains a match.
- **Only what the modelled operations reach.** Facets arrive by reachability, never by hand:
  widen `operations.txt` and the constraints follow. KIRST went from 10 operations to all 62
  and its patterns went from 6 to 16 without a line of terminology being written — the three
  that were once out of scope (`aadress.indeks`, `patsientInfo.vanus`, `leping…aasta`) came in
  with the operations that reach them.
- **A code FHIR cannot carry weakens its own binding.** `code` forbids leading or trailing
  whitespace, so a value that is whitespace alone cannot be a concept however it is quoted.
  rets has exactly one — `retsepti_piirangKoodType` spells "Avatud" (open) as a single space,
  against `X` for closed — and across 870 enumeration values in the two schemas it is the only
  one. That list is published without it and bound `preferred` rather than `required`, because
  a required binding to a list missing a value the registry calls legal would reject every open
  record. The generator says so on every run; it does not get a vote on what the registry
  accepts.

### Wire models

Generated — each file says so in its header, and hand-edits are overwritten on the next
run. Element **order is load-bearing**: the registry rejects a reordered body, so the
emitted order is the schema's `xsd:sequence` order.

`wire-direction` decides namespacing (a request-path element is namespace-qualified, a
response-path element is not) and is computed by reachability, not declared. A type
reached from **both** directions is emitted once in the request form, because Jackson
writes strictly and reads leniently — which is what the hand-written
`forge-ee/.../xroad/kirst/common/IsikLiht.java` already does, and why.

`wire-family` names the group of operations the registry's own documentation treats as one
subject — kirst's `treatment-invoice`, rets's `prescription-read`. Unlike direction and
namespace it is **not** in the WSDL: which operations form a family is a statement about
the service, so it is declared in `#@family <token>` directives in that registry's
`operations.txt`, where the curated blocks the file is already organised into carry it. A
directive sets the family for the lines after it and a blank line clears it, which is how a
block the file does not gloss can stay untagged on purpose rather than inherit its
neighbour's family. All 422 wire models currently classify; kirst's `pks_*` was the one block
that did not, until the domain documentation supplied the term it abbreviates. From the directives it
propagates by the same
reachability pass the Java sub-package rides: a message takes its own operation's family, a
data type takes the single family that reaches it, or `shared` when several do.

Absence is published as absence — no extension rather than a default. The tempting default
is `java.default_package`, and it is wrong: it answers where a class should live, with a
catch-all, so kirst's `tvl` would publish `wire-family: incapacity-certificate` on every
insurance and patient-list model in the registry. Correct as packaging, false as a domain
fact, and in a published guide a consumer cannot tell a guess from a decision. The codes
are deliberately unbound: one registry's families are not another's, so a shared ValueSet
would have to union every registry this repo will ever carry.

Regenerate (manual, one command per registry — KIRST reads a WSDL in the consuming repo's
test resources, rets reads the copy vendored here):

```
python3 scripts/generators/gen-xroad-fsh.py \
  <path-to>/kirst.wsdl \
  forge-ig/wire/kirst/operations.txt forge-ig/input/fsh/kirst-wire \
  --overrides forge-ig/wire/kirst/overrides.json \
  --java-packages forge-ig/wire/kirst/java-packages.txt

python3 scripts/generators/gen-xroad-fsh.py \
  forge-ig/wire/rets/rets.wsdl \
  forge-ig/wire/rets/operations.txt forge-ig/input/fsh/rets-wire \
  --overrides forge-ig/wire/rets/overrides.json \
  --prefix rets --canonical https://tervisekassa.ee/fhir/rets/StructureDefinition \
  --request-body keha --response-body keha --response-echo paring

./gradlew compileConformance
```

Nothing in the generator is KIRST-specific, and what differs between registries is passed
on the command line rather than branched on inside it. The body element names are the
clearest case: KIRST wraps payloads in `<request>`/`<response>`, rets in `<keha>` with the
echoed query in `<paring>`. Those names were once hardcoded, and every one of rets's 83
messages then came out reporting it had no body at all — an entirely green run producing
nothing. `--prefix` scopes both ids and FSH entity names, which matters because one SUSHI
project is one global namespace: without it KIRST's and rets's identically-named
`email-pattern`, `SuguCs` and `ValuutaCs` collide even though their canonical URLs differ.

`wire/<registry>/operations.txt` selects which operations are modelled; the producer XML
namespace is read from the WSDL's own `targetNamespace` (`--namespace` only asserts it,
and a mismatch stops the run — a trailing slash alone was once enough for KIRST to reject
a body);
`wire/<registry>/overrides.json` is the only hand-maintained part of a wire layer (IXE.03
AC-3) and is configuration, not code. Generation **never fails** on a weak schema element
— it degrades to `string` and says so on stderr — so an empty override file still yields a
complete model set. KIRST degrades 1 element (line 12025 writes `type="arstiKood"` where
every other site writes `arstiKoodType`; that is a typo in the registry's own schema, and
the override file records it rather than guessing the author's intent), rets 2.

rets's WSDL is vendored under `wire/rets/` because, unlike KIRST's, no copy exists in any
sibling repo. `wire/rets/provenance.txt` pins the source URL, the upstream commit and the
byte count, and the file is never edited — a hand-patched schema is the one input that
would make every downstream claim in this guide unverifiable.

The override file's main job is prose, because neither schema carries much. Of the 1764
KIRST elements whose description the schema has to supply, **13** come from an
`xsd:documentation` node and 1751 from a statement of schema fact; rets carries no
`xsd:documentation` at all, so all 1273 of its elements get the fallback. That prose becomes javadoc on the generated Java, so
every entry added to an override file is a field a developer no longer has to guess at.

rets does carry labels, just not where FHIR looks for them: each operation declares an
`xroad:title` in its `xsd:appinfo`. All 80 message titles in `wire/rets/overrides.json`
are those strings verbatim, and the file says so — they are the registry's own naming of
its services, not prose anyone here authored, and editing them would be inventing a label
the registry does not use.

### Exchange models

Hand-authored, and they mirror the CDR incapacity registry SPI
(`org.helex.emr.cdr.incapacity.registry`) one-for-one: six requests, three responses.

One deliberate divergence: the SPI calls a field `tvlType`; these models call it
`certificateType`, because new identifiers do not carry a market-specific abbreviation.
Consuming code needs a one-line mapping until the SPI field is renamed.

### Message models

Hand-authored too, under `input/fsh/message/` and the canonical
`https://helex.org/fhir/ixe/StructureDefinition/message/<family>/<id>`: the payloads of the ixe
ledger's request messages (document submission, notices, referrals, registrations, …). Each is
marked `can-be-target`, so an instance travels as an entry of a FHIR message `Bundle` beside
ordinary resources. The generated classes extend the hand-written `ExchangeResource`, land in
one `org.helex.forge.exchange` sub-package per family (the `<family>` segment of the URL), and the bundle
itself is composed and read by the hand-written `IxeMessage`.

## Tasks

| | |
|---|---|
| `./gradlew compileConformance` | runs SUSHI, refreshes `generated/<layer>/`, ships each layer's classpath resources and `index.txt`, rewrites `generated/.fsh-checksums`. Needs SUSHI (`npm install -g fsh-sushi@3`) and, on a cold FHIR package cache, the network — so it is **not** wired into `build` |
| `./gradlew verifyConformance` | wired into `check`. Recomputes each `.fsh`'s sha256 against the manifest, and compares every shipped resource to the compiled JSON **as bytes**. No SUSHI, no network, no mtimes |
| `./gradlew :forge-ig-gen:generateWireRecords` | emits the KIRST wire records into `forge-ee` (`…xroad.kirst`). Manual, like `forge-gen`: generated sources are committed |
| `./gradlew :forge-ig-gen:generateRetsWireRecords` | emits the Retseptikeskus wire records into `forge-ee` (`…xroad.rets`) |
| `./gradlew :forge-ig-gen:generateExchangeModels` | emits the exchange payloads into `forge-ee` (`…exchange.incapacity`) |
| `./gradlew :forge-ig-gen:generateMessageModels` | emits the message models into `forge-ee`, one sub-package per family |

Run `./gradlew spotlessApply` as its own invocation after any of the `forge-ig-gen` tasks:
the committed sources are the formatted output (see `forge-ig-gen/build.gradle.kts`).

`generated/` keeps SUSHI's `StructureDefinition-<id>.json` filename and mirrors
`input/fsh/`'s subdirectories. Both matter: the emitter discovers its input by that
prefix, and pointing a run at one flat directory makes it report every other layer's
models as non-matching URLs — now 392, 240, 22, 9 and 8 resources across five layers, which is
exactly the volume of expected noise a real typo in a canonical would hide in.

### Meeting the hand-written records

Every KIRST model's Java sub-package is **measured off the schema, not chosen**: a model
belongs to the one service family that reaches it, and to `common` when several do. The
generator writes that measurement to `wire/kirst/java-packages.txt`, which
`IgModelGenerator` reads as a routing table over `fixedSubPackage("tvl")` — so a widened
`operations.txt` re-homes models in a diff instead of silently leaving them where a
hardcoded name list put them. The current run assigns `tvl` 153, `rta` 47, `leping` 27,
`erk` 11 and `common` 6. The emitter then preserves any file lacking its `@Generated`
marker, so a hand-written class wins in its own package while every generated
cross-reference still resolves to it: a run writes 190 records and preserves the 54 that
are hand-written.

What still blocks **retiring** those 54 is not packaging. They carry 36 behaviour members
the generator does not produce — static factories, null-safe list accessors, the
`Vead.hasError` / `RtaDokVastus.accepted` predicates — plus 4 `NS` constants, and
a downstream consumer's three kirst adapters call them at 65 call sites. Deleting them is a breaking
change to a published jar, so it needs a decision on where that behaviour goes first. rets
has no hand-written Java at all, which is why its records generate flat.

**Terminology is layer-scoped, not shared, because a shared name is not a shared rule.**
Both schemas define a `sugu`, a `valuuta` and an `email` pattern. One of the three
genuinely agrees: `sugu` is `M`/`N` in both. The other two do not. KIRST's `valuuta`
admits `EEK` as well as `EUR`, rets's only `EUR`. KIRST's email pattern is
`^[\w\d\-_\.]+@[\w\d\-_\.]{2,}\.\w{2,4}$`, rets's is `^[^@]+@[^\.]+\..+$` — same
name, and the second accepts addresses the first rejects. So each layer keeps its own
CodeSystems and Invariants under its own canonical. Folding them would mean publishing a
union, and a union bound `required` accepts, on each registry, values that registry
rejects — which is the drift the generated layer exists to make impossible.

One entry renames as well as re-homes: the schema's `veadLoeteluType` is the class this
repo has always called `Vead`. A collision check that compared class names found the
other two and waved that one through, which would have left two Java classes for one
schema type.

`generated/` is the committed artefact; SUSHI's own `fsh-generated/` is gitignored. The
checksum manifest, rather than a byte-compare of recompiled output, is used for the
same reason as in the consuming application's terminology build: a byte-compare needs SUSHI on
every CI runner to check anything at all.
