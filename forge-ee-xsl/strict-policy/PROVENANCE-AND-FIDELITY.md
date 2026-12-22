# Source-aware fidelity contract

Status: proposed design, revised for independent review; not an implementation or clinical approval. This document applies to C4–C6 and AC3–AC5 and AC9–AC10 of the specification. This revision writes in the catalogue, markers and failure order that the pilot implements, the deviations the product owner approved on 2026-12-16 (decision record, item 13), and the script-filled lab results (items 7–12). A missing, incomplete or unapproved entry catalogue is a release and implementation-approval blocker, not evidence that an entry is supported. Only the two pilot entries have an approved structural classification; none of the candidate inventories is an approved catalogue.

The specification (its criteria are cited as C1, AC3, OQ1 and so on) and the decision record (cited by item number) are kept outside this repository.

## Provenance and failure precedence

1. **Parse.** Parse CDA under C2/C5 from one private copy of the caller's bytes, which are never mutated: the same hardened parser reads it at selection and again for the transform, so what is selected is what is transformed. No renderer namespace is reserved and the document is not scanned for markers; what decides is what reaches the output:
   - A marker is accepted only with this render's nonce (rule 3), which no document can know. A `data-forge-strict` attribute the stylesheet copies from the document therefore fails `UNSAFE_FIDELITY`, and one it does not copy has no effect.
   - Escaped markup in document text is serialized as text and never parsed again (HTML policy rule 1).
   - Output written without escaping fails, even from a constant (HTML policy rule 11), so no escaped string can become a marker.
   - A `DROP` site loses its content in the stylesheet (rule 2), so nothing the document puts there reaches reconstruction.
2. **Catalogue.** Verify each original stylesheet and dependency against C4 before transformation. Apply only the dialect rewrite in C5, the reviewed deterministic source instrumentation described in a digest-pinned structural catalogue, and the forge-owned modules that catalogue pins (§ Forge-owned modules).
   - *Sources.* The reviewable sources are `catalogue/*.tsv`, one per entry. Each names its sites by stylesheet file, line and tag, with an action and a reason.
   - *Generated catalogue.* `scripts/cda/build-strict-catalogue.py` resolves the sites to namespace-aware element paths with positional predicates, re-checks every resource digest, and writes `forge-ee-xsl/src/main/resources/org/helex/forge/cda/xsl/strict/catalogue.tsv`. Its SHA-256 is `resourceManifestSha256` (C1). `--check` fails when the generated file is stale. Running it is a manual step: nothing in the build or CI runs it (approved as built, decision record, item 13).
   - *Records.* A record identifies the entry, the resource and its digest, the element path, the expected tag and an action:
     - `DROP`: UI only. The site loses its content in the stylesheet, and its output is removed.
     - `KEEP`: shown, including content the screen hides until clicked or printed.
     - `CONTROL`: a clinical control (HTML policy rule 6).
     - `IMAGE`: a reviewed image (HTML policy rules 4 and 7).
     - `UNSUPPORTED`: any document reaching it fails `UNSAFE_FIDELITY`.
   - *Other lines.* `hide` lines list the classes and ids the entry's screen CSS hides. `preline` lines list its `white-space: pre-line` classes (HTML policy rule 10). `flag` lines list the classes by which alone it marks an abnormal finding (rule 12). `module` lines pin forge-owned modules; a module may import one other forge module, which is pinned with it.
   - *Builder rejections.* The builder rejects:
     - an entry with unresolved includes or runtime `document()` targets
     - a site classified twice or ambiguously
     - a site nested in a `DROP` or `UNSUPPORTED` site
     - an unclassified output element that the reconstructor would reject or drop unmarked (HTML policy rule 1's containers, void metadata and unsafe elements; a `title` only outside the head), a form or label, a hidden class or id, an inline hiding style (rule 8, read as the reconstructor reads it, a CSS escape or comment counting as hiding), a `hidden` or `popover` attribute or an `xsl:element`, an `xsl:attribute` named `class`, `style`, `id`, `hidden`, `popover`, `dir`, `type`, `checked` or `src`, an element whose `style`, `dir`, `hidden` or `popover` an attribute value template builds, or a literal style that fails HTML policy rule 8's allowlist outside a `DROP` or `UNSUPPORTED` site, unless its `KEEP` site names that exact style and rule 8 lets a reviewer accept it there. A class or id an attribute value template builds is not flagged; rule 8 states why and how such ids are bounded. `StrictRuleSyncTest` holds the builder's element sets and style reading equal to the reconstructor's.
   - *Load time.* A record whose element path names no element, the wrong tag, an XSL instruction or another inline style than the element has fails the compile, as do a changed stylesheet digest and a duplicate or malformed line. Never instrument a guessed match.
   - *What a record does not name.* Permitted attributes are fixed for every entry by HTML policy rule 2. The source-to-output relationship is still required for `CONTROL` sites (rule 4); no catalogued entry has one.
   - *Status.* Each approved entry has a complete audited catalogue, with an explicit empty classification where applicable; absence means unsupported, not an empty catalogue. An entry renders only with status `pilot`. The product owner approved the structural classifications of `8.1/epikriis.xsl` and `9.0/saatekiri.xsl` on 2026-12-16. That is not clinical approval (AC3) or approval of a document-type mapping (OQ1).
   - *Entries proposed 2026-12-20.* The other published versions of the two documents: `epikriis.xsl` 4.0, 5.0, 5.1, 5.2, 6.0, 7.0, 8.0 and 9.0, and `saatekiri.xsl` 6.0, 6.1, 7.0, 8.0, 8.1 and 8.2. `9.0/saatekiri.xsl` changes with them: it refused every document with objective findings and now shows them (HTML policy rule 12). No sample names `epikriis.xsl` 4.0 to 6.0 or 9.0, or `saatekiri.xsl` 6.0 or 6.1; those are compared on samples of a neighbouring version made to name them, which is no evidence about real documents of these versions. `REFERRAL_ANALYSIS_V2` and `REFERRAL_PROCEDURE_V2` name a relative path and are refused as they are; they are compared naming the 8.0 stylesheet their commented-out instruction names. A document that names `main.xsl`, as the oldest ones do, is not covered: that stylesheet draws many document types.
   - *Entries proposed 2026-12-22.* The outpatient epicrisis (`ambulatoorne.xsl` 5.1, 5.2, 6.0, 7.0, 8.0, 8.1 and 9.0), the day care epicrisis (`paevaravi.xsl` 8.1 and 9.0), the nursing epicrisis (`oendusepikriis.xsl` 8.0, 8.1, 8.2 and 9.0) and the referral answer (`vastusSaatekirjale.xsl` 5.0, 5.1, 5.2, 6.0 and 7.0). Each is compared on a sample the national standard publishes for its version, except the three 9.0 entries: those are shown the sample of the version before, which is no evidence about real 9.0 documents. What each page leaves out, and why, is in `visits.tsv`, `nursing.tsv` and `answers.tsv` of the test resources `strict-pages/`.
3. **Markers.**
   - For each render, generate a fresh 128-bit `SecureRandom` nonce. Pass it to the instrumented stylesheet only as the stylesheet parameter `forge-strict-nonce`, declared by the entry module after its last `xsl:import`. It is inaccessible to document expressions and external resources.
   - A catalogued literal result element gets the attribute `data-forge-strict="{$forge-strict-nonce}:RECORD"`; an `xsl:element` gets it through a first-child `xsl:attribute`. Do not place the nonce in the CDA tree, XPath variables visible to CDA, logs or returned HTML.
   - Reconstruction accepts an action only when the marker holds this render's exact nonce and a record identifier of this entry, on an element of the record's tag. A malformed, foreign or unknown marker, or one on another tag (moved), fails `UNSAFE_FIDELITY`. All markers are removed before final output, and final output containing the nonce fails `RENDER_FAILED`. No marker or identifier supplied by CDA is trustworthy.
   - An `xsl:element` record (tag `element`) is not checked against a tag, since the stylesheet computes it. Its action still bounds what it accepts: `KEEP` rejects a container (a `title` only outside the head), a void metadata element and an element of HTML policy rule 1's unsafe list; `CONTROL` accepts only a checkbox or radio `input`; `IMAGE` only an `img`; `DROP` and `UNSUPPORTED` act as for any record.
   - One site's marker on several elements is valid: a site inside a loop emits it once per iteration (rule 4). A result tree cannot hold two attributes of one name on one element; a later `data-forge-strict` attribute replaces the marker, and the replacement then fails as foreign.
   - If escaping, markup reparsing, source copying, error recovery or dynamic XSL generation can forge, move or expose a marker for an entry, reject that document or entry until a reviewed approach demonstrably prevents it. Nonce presence by itself is not a proof.
4. **Associations.** Check source-to-output associations by the reviewed instrumentation, not by DOM order or class-only matching.
   - A `CONTROL` record binds to a stylesheet site, not to a source node occurrence: every control that site emits carries the same record (approved as listed, decision record, item 13). No pilot entry has a `CONTROL` site.
   - An entry whose controls need occurrence identity bound to a specific source node, or an association that is one-to-many or many-to-one without an approved explicit rule, is not catalogued until that binding is specified and reviewed. Otherwise it fails `UNSAFE_FIDELITY`.
   - Marker verification precedes sanitization. Partial output is never returned.
5. **Failure precedence.** A render ends at the first failure, checked in this order, and returns one fixed category with no partial output:
   1. Null arguments and nonpositive limits (C1 runtime exceptions).
   2. Input over its limit: `LIMIT_EXCEEDED`.
   3. C2/C3/C5 parsing and selection, after the whole document has been parsed:
      - `INVALID_XML` for anything the hardened parse rejects, including XML 1.1, another encoding, a DOCTYPE and a root other than `ClinicalDocument`
      - then `UNSUPPORTED_DOCUMENT` for a `nonXMLBody`
      - then `UNSUPPORTED_STYLESHEET` without exactly one valid live prolog PI
   4. An entry that the catalogue does not list as `pilot`: `UNSUPPORTED_STYLESHEET`. Dental entries are not catalogued, so a dental document fails here; whether a catalogued dental entry would instead use `UNSUPPORTED_DOCUMENT` (§ Controls, dental charts and UI) remains open.
   5. Compilation: `RESOURCE_DENIED` for a denied or changed resource, otherwise `RENDER_FAILED`.
   6. Transformation:
      - `LIMIT_EXCEEDED` if the intermediate output overflowed
      - otherwise `UNSAFE_FIDELITY` for raw output (HTML policy rule 11) or a forge-owned module's refusal
      - otherwise `RESOURCE_DENIED` for a denied runtime target
      - otherwise `RENDER_FAILED`
   7. Reconstruction, in document order: `UNSAFE_FIDELITY` for an `UNSUPPORTED` site, a bad marker or anything HTML policy rules 1–8 cannot classify; `LIMIT_EXCEEDED` for excessive depth. Then `LIMIT_EXCEEDED` if the final output overflows.

   An `UNSUPPORTED` site fails `UNSAFE_FIDELITY`, not `UNSUPPORTED_DOCUMENT`, although it is a known, deterministic gap rather than a detected hazard (approved as built, decision record, item 13). A host therefore cannot tell it from a detected hazard, and neither can it tell a lab refusal apart.

## Forge-owned modules

A forge-owned module is a stylesheet under `strict/` in `forge-ee-xsl`, written in this repository, that replaces vendored templates whose published output depends on script. It is the only stylesheet the strict path may add to a vendored entry.
- A `module` line in the entry's catalogue names it, and the builder pins its SHA-256 as one of the entry's resources. A module outside `strict/`, an unpinned module and a duplicate are rejected.
- The renderer compiles a wrapper that imports the entry and includes each module, so a module's templates take precedence over the vendored ones. The vendored site it replaces stays classified, normally `UNSUPPORTED`, and is reached only if the module is missing.
- The builder runs the same unclassified-output check over a module as over the entry's closure.
- A module refuses a document by raising `forge:UNSAFE_FIDELITY` in the namespace `urn:forge-strict`. The renderer maps that to `UNSAFE_FIDELITY` and discards the module's reason, which only tests read.
- A module's output is forge-authored. It is not national stylesheet output, and its fidelity is measured against what the published page shows (§ Script-filled lab results).

## Script-filled lab results

Decision record, items 7–12. In this section, *item N* is an entry of that record and *row N* a row of the canonical tables below, numbered as the defects were when the product owner decided them. In the 8.1, 8.2 and 9.0 clinical entries, the published page draws lab results with its script `analysis.js` (SHA-256 `5901bfd47828e1d5a74ac2dba12708ed22fcb3a640a10498d6d44b0ab5c112dd` in both pilot closures). The XSL output holds only placeholders.
- **Module.** `strict/labs.xsl` replaces the vendored named template `Analüüsid` (`analysis-template.xsl`, SHA-256 `0ec10fd1da1667b083ee68cb4987f098310dbc076aae92e71b91b72ced92d57a` in both pilot closures) in every entry whose catalogue lists it as a module. Its digest is pinned in the catalogue.
- **The 8.0 entries** (proposed 2026-12-20). `strict/labs-8.0.xsl` replaces the same template of the 8.0 set (`analysis-template.xsl`, SHA-256 `ad9b219e…`; `analysis.js`, SHA-256 `5fb618de…`). It imports `strict/labs.xsl` and changes only the remark rows, as the 8.0 template writes them. Two corrections of the 8.0 page are proposed with it: a coded result is flagged by comparing the codes, as 8.1 does (the 8.0 script compares with a truth value and flags a result equal to its reference); and a document with a `<` in an attribute shows its table (the 8.0 script cannot parse its copy and draws none).
- **Equivalence target.** The table a reader sees on the published page in Chrome after the script runs. The published page here is forge's own legacy render of the document with its scripts kept (Saxon-HE), opened in headless Chrome by `scripts/cda/lab-view-baseline.py`, not a browser's own XSLT of the stylesheet: the script and the DOM it runs on are the page's, the serialization is forge's (hence the `wrapped N` tolerance below). The page as a browser's own XSLT draws it belongs to the clinical review (AC3). The table compared:
  - the group date headers
  - for each row: its level, shape, name, results with their abnormal and bold flags, unit, reference, time and remarks

  Pixels, layout and styling are not compared. Equal tables do not prove that either is clinically right (AC3).
- **Comparison** (`strict-labs/expected.tsv`, `LabViewEquivalenceTest`). Each case reads the same as the page, reads the same apart from the corrections its line declares, or is refused for the reason its line names. A refused or corrected case `defect-X` has a twin `twin-X`, the same document without the trigger, which must read the same as the page. One tolerance applies: a line may declare `wrapped N`, taking exactly N line breaks the page draws, where the module draws a space, as that space. forge-ee renders the published page with Saxon-HE, whose indenter wraps a long text line of the page's copy of the document at a space and has no setting to stop it; a 9.0 pre-line cell shows the wrap. The module breaks a line only where the document does. Any other count fails, so a document break the module joined is never absorbed. Only `answer-in-referral` declares it (`wrapped 9`).
- **The lab answer.** The official lab answer `referral/Vastus_saatekirjale.xml` has its own page, which runs another script (`skip`). Its lab section, whose analyses carry the statuses that schema version 8 added, is compared in the frames of both pilot entries: `answer-in-epikriis` (8.1) and `answer-in-referral` (9.0), with the status corrections of row S.
- **Reading.** The module reads the document as the script reads its raw source copy:
  - jQuery path steps, matched without regard to case: an element by its name as written, an `ns:` prefix stripped as the script strips it, or by its namespace and local name whatever its prefix (row 12)
  - the first path that finds anything wins
  - an attribute is read from the first element found; text is the concatenated text

  Groups are by sample date and report, newest first, with ties in reverse document order (as the page's sort leaves them). Levels 1–3 follow the script.
- **Presentation** (items 9 and 10):
  - one table, with a date header row per group
  - four no-break spaces of indent per level
  - an organism result in bold, remarks in italics, and the published cell shapes
  - an abnormal result as `<strong>` followed by the text ` (!)`

  The page marks an abnormal result in bold red, which strict output cannot carry. ` (!)` is a fixed forge-authored string that the page does not show; it is never document content.
- **Never reproduce a page defect.** Where the published page shows a result wrongly, the module applies the owner's correction listed below, or refuses the whole document with `UNSAFE_FIDELITY`. A refusal anywhere in a document wins over every correction (case `defect-refusal-wins`).

**Canonical table: corrections** (items 8, 11, 15 and 16): row S is item 8; rows 1–10 and 11a are item 11; row 12 is item 15, its result types item 16; row 13 is item 16. The case names are the test documents in `strict-labs/cases`; each correction is declared in `strict-labs/expected.tsv`.

| # | Shape in the document | Published page shows | Strict output | Cases |
|---|---|---|---|---|
| S | a status `aborted`, `active` or `nullified` at level 1 or 2 | `undefined`, flagged (at level 2 also bold) | the status text (`katkestatud`, `tellitud`, `tühistatud`), never bold, in place of the results; flagged by the page's level-3 rule: `nullified` always, otherwise when the level's value is not normal against its reference (no value against a range is not normal) | `defect-status-level1`, `defect-status-level2`, `defect-status-flags`, and `status-level3-flags` for the page's own rule; the official lab answer in both pilot entries, `answer-in-epikriis` and `answer-in-referral` |
| 1 | a time with only a date: `yyyyMMdd`, optionally with a zone | `NaN.NaN.NaN` | the date without an hour | `defect-short-date` |
| 2 | a month, day, hour or minute out of range, or a year below 100 | a rolled-over date | the value as written | `defect-month-overflow` |
| 3 | `$$`, `$&`, `` $` `` or `$'` in a shown value | mangled text | the text as written | `defect-dollar` |
| 4 | markup inside an interpretation (`interpretationCode/originalText`) | the copy's indentation as text; an empty labelled row for markup only | its text without the markup; no row when it has no text | `defect-markup-text`, `defect-markup-indented` |
| 5 | an interval result against a lower bound, the lowest value chosen by sorting text | a wrong flag | the lowest number decides | `defect-lowest-sort` |
| 6 | a result at an inclusive bound of a two-sided range, equal as a plain decimal but not as text (`3.50` at `3.5`) | flagged | normal | `defect-string-equal`; `inclusive-blank` (blanks, as the page) |
| 7 | a closed interval result wholly inside a two-sided range | flagged, whatever its values | normal; wholly outside, flagged as on the page | `defect-interval-in-range`; `corrections-agree` |
| 8 | a ratio result given as a bound (`<=1:40`), against a reference bound pointing the same way | flagged (NaN) | normal when every value the result allows is within the reference; otherwise flagged, as on the page | `defect-ratio-bound-result`; `corrections-agree` |
| 9 | an inclusive interval result | `<5`, the `=` dropped | `<=5`, the page's notation | `defect-inclusive-result` |
| 10 | `&{` in any attribute of the document | no lab table | the table | `defect-attr-amp-brace` |
| 11a | a procedure with several analysis observations | the first observation only | one row per observation, with its own unit, range and remarks; sub-procedures after the last | `defect-several-ana` |
| 12 | the HL7 namespace under a prefix other than `ns:` (`hl7:`); a result type written with the HL7 prefix (`ns:ED`); the schema-instance namespace under another prefix | `hl7:`: no lab table; `ns:ED` or a rebound `xsi:type`: the ED result is not recognised, so its reference is lost and it is flagged | the table the page draws for the same document in the default namespace; an element is read by namespace and name, `xsi:type` by namespace, and a type `P:ED` is ED when `P` is a prefix bound to the HL7 namespace; `:ED`, with no prefix, is read as written, as the page reads it | `defect-prefix-sample`, `defect-prefix-values`, `defect-prefix-text`, `defect-prefix-ns-values`, `defect-prefix-ext`; `prefix-ns-text` (a prefix the page already reads) and `type-empty-prefix` (an empty prefix), drawn as the page draws them |
| 13 | a plain ratio result at an inclusive reference ratio bound, its denominator equal to the bound's as a plain decimal but not as text (`1:40.0` against `<=1:40`) | flagged | normal; a denominator equal only in another number notation is refused, as in row 6 | `defect-ratio-notation` |

**Canonical table: refusals.** Each fails the document with `UNSAFE_FIDELITY`. The reason is what the module names; it is not returned to the caller.

| Shape | Published page shows | Module reason | Case |
|---|---|---|---|
| several values in one observation (row 11b) | the first value | `several lab results where the script reads one` | `defect-two-values` |
| several reference ranges (row 11c) | the first range, and the flag against it | `several reference ranges where the script reads one` | `defect-two-ranges` |
| an open interval result against a two-sided range (row 7) | flagged | `an open interval result against a two-sided range` | `defect-interval-open` |
| an interval result crossing a bound of a two-sided range (row 7) | flagged | `an interval result crosses a bound of a two-sided range` | `defect-interval-crossing` |
| a ratio bound result against a reference bound the other way, or a plain reference (row 8) | flagged | `a ratio bound result against a reference that is not a bound the same way` | `defect-ratio-opposite` |
| a result or bound in radix notation, where the script compares it as a JavaScript number (at an inclusive bound) | `0x10`, flagged | `a number in radix notation` | `defect-radix` |
| a result at an inclusive bound of a two-sided range, or a plain ratio result's denominator at an inclusive reference ratio bound, equal to it only in another number notation (`1e2` at `100`, `1:1e2` at `<=1:100`) | the result as written (`1e2`, `1:1e2`), flagged | `a result at an inclusive bound is equal to it only in another number notation` | `defect-bound-notation`, `defect-ratio-bound-notation` |
| an interval result against a two-sided range (row 7), or a ratio bound result (row 8), where a bound the answer depends on is not a plain decimal (`2e1`) | flagged | `a bound that is not a plain number` | `defect-bound-not-number` |
| a ratio result whose denominator is an interval, against a reference ratio | its high bound only (`<1:80`), flagged | `an interval ratio result is compared as text` | `defect-interval-ratio` |
| a result without a denominator value (a number) against a reference ratio | the number, flagged | `a ratio result without a denominator value is compared as NaN` | `defect-ratio-no-denominator` |
| an interval result with a value that is not a number, against a lower bound | not flagged (`<5 >-`) | `an interval with a value that is not a number against a lower bound` | `defect-interval-not-number` |
| a time holding a supplementary character | `NaN.NaN.NaN NaN:NaN` | `a time holds a supplementary character` | `defect-time-supplementary` |
| a time other than a full time or a date alone (row 1), such as `2014051610` | `NaN.NaN.NaN NaN:NaN` | `a time the script shows as NaN` | `defect-time-nan` |
| a result or reference value holding markup (`5<br/>10`) | its text joined across the markup (`510`) | `a lab text field holds markup` | `defect-value-markup` |
| several reference values in one reference range | the first | `several reference values where the script reads one` | `defect-two-reference-values` |
| a level-3 procedure with several result observations | the first | `several lab results where the script reads one` | `defect-two-results-level3` |

**Implementation choices** (item 12):
- Row 4 applies to interpretations. Remarks, procedure notes and range texts are `text` elements, which the page and the module already show as plain text. A result or reference value holding markup is refused: joining its text across the markup could change a number (`5<br/>10` reads `510`).
- A bound is inclusive only with `inclusive="true"`, as the script reads it. HL7's default (inclusive when absent) is not applied.
- "A time with only a date" covers `yyyyMMdd` with an optional zone; other short times are refused.
- One row per observation applies at level 1; at level 3 several result observations are refused.
- Row 6 compares plain decimals (`3.50`, `+3.5`, `.5`). A result equal to the bound only in another notation (`1e2` at `100`, padded with white space) is refused, and a blank is never equal to a number.
- Rows 7 and 8 treat "it may be out of range" differently. An interval crossing a bound of a two-sided range is refused. A ratio bound past a same-way reference bound (`<=1:80` against `<=1:40`) allows titres both inside and outside the reference, and is flagged, as the page flags it.
- A guard reads its value only where the answer depends on it: XPath may skip an operand that cannot change the result, and an error it would raise. A bound the answer does not need is not refused, however it is written, and the table drawn is right without it; `defect-bound-not-number` puts its bound where the answer depends on it.
- Row 12 draws the rows for a prefixed document, as item 15 decided, and reads a result type by namespace (`ns:ED`, a rebound `xsi`), as item 16 confirmed.
- An interpretation holding only white space around its markup gets no row. The pilot entries strip white-space-only text (`xsl:strip-space elements="*"`) before the module reads the document, so the module's own trim is a guard for an entry without that.

## Vocabulary fallback

Withdrawn (decision record, item 18). A file missing from the publication does not exist anywhere else and will not be supplied, so nothing substitutes for it: no empty-root template, no synthesized lookup document, no copy from another version. An entry whose stylesheets look up a missing file stays uncatalogued, and an invoked runtime target that is not listed fails C5. The empty-root templates and the 5.0 label copy under `fixtures/stubs/` are superseded research evidence, never loaded.

## Controls, dental charts and UI

- **Controls:** Radio pairs retain the stylesheet's true, false and absent distinctions. Per the product owner's direction, single health-declaration checkboxes match the current two-state display: true is checked; false and absent are unchecked. The product owner explicitly approved this two-state display without additional clinical approval of the choice. This display does not establish that an absent value is a negative clinical answer. Use reviewed trusted provenance and source association (rule 4); unknown or unsupported states and unapproved expectations fail `UNSAFE_FIDELITY`. No active form control survives.
- **Dental:** Before a tooth code is used in a selector or class, validate it as a complete single token against the approved per-entry tooth-code-to-asset table; reject whitespace, unknown tokens, ambiguous case or unapproved uppercase/lowercase `L` mapping. A table row pins entry, input code, tooth identity, clinical state, trusted emitting location, output selector, image digest and bytes. Never bind based on CDA-provided classes. Catalogue and test toolbar icons and script-dependent `.tr-open`/`rowspan`/`colspan` table mutations explicitly. A dental document whose chart has not been validated must never render with the chart silently omitted. Today no dental entry is catalogued, so it fails `UNSUPPORTED_STYLESHEET` (rule 5, step 4); whether a dental entry catalogued before its chart is validated would return `UNSUPPORTED_DOCUMENT` instead is open, and needs the product owner's decision before such an entry is catalogued. If a supposedly validated chart cannot be safely reconstructed for a particular document, fail `UNSAFE_FIDELITY`. The 2,090 candidate asset hashes do not approve mappings or validate chart layout. *Not implemented: no dental entry is catalogued, so a dental document fails `UNSUPPORTED_STYLESHEET` (rule 5, step 4).*
- **UI/duplicates:** The same catalogue records each UI-only node or duplicate pair, exact XSL source location, permitted clinical content, canonical copy, order and proof references. No blanket class, ID or `display:none` removal; in particular `.show-in-print` in `8.1/epikriis.xsl` may carry unique clinical text, and the approved classification keeps it. Missing evidence or conflict fails closed.

## Acceptance scenarios and evidence

All scenarios are implementation tests unless called out as review or clinical approval; expected errors are `UNSAFE_FIDELITY` without partial output unless stated otherwise. These supplement AC3–AC5 and AC9–AC10; they do not replace their browser, host, isolation or clinical checks.

| Scenario | Expected outcome | Evidence and stage |
| --- | --- | --- |
| Reviewed catalogue entry and real trusted control; spoofed same-looking CDA element, forged marker, a marker copied from the document, escaped marker emitted by disable-output-escaping, a marker moved to another tag, and changed stylesheet digest | Trusted node alone is classified; spoofed or ambiguous cases fail; digest mismatch fails closed before compilation. | Adversarial end-to-end tests, input/output capture and direct instrumentation tests; security review before implementation approval. |
| An entry whose compile-time closure has an unresolved include or a runtime `document()` target; at render time, an include or target the catalogue does not list, or whose bytes are missing or changed | The catalogue build fails, naming the entry, and writes nothing, so the entry cannot be catalogued; at render time the read fails `RESOURCE_DENIED`, and nothing is substituted (item 18). | `StrictRenderTest.aChangedStylesheetOrAnUnlistedRuntimeTargetIsDenied` and `StrictResourceResolverTest`; implementation tests. The build failure has no automated test: a check kept with the specification gives the builder a temporary closure in which `8.1/epikriis.xsl` has a runtime target and fails unless the build reports that entry; a manual check at each catalogue build, like `--check` (item 13). |
| Checkbox source true, false and absent with same HTML for the latter two; radio true/false/absent | True renders checked, false and absent render unchecked to match the current two-state display; no unchecked checkbox alone is interpreted as a negative clinical finding. Radio states remain distinct. | Actual source-to-output tests for each supported entry against the approved two-state checkbox rule and three-state radio rule; no additional clinical approval of the two-state choice is required. |
| Dental codes `18`, `18 tooth-image-11`, `L18`, `l18`, and unknown code; unverified asset, sidebar and rowspan mutation | A dental document fails `UNSUPPORTED_STYLESHEET` while no dental entry is catalogued (rule 5, step 4); the category for a catalogued, unvalidated dental entry is open. For validated charts only exact approved mappings render, injected, ambiguous or unknown codes fail `UNSAFE_FIDELITY`, and retained charts have approved row/column semantics without scripts. | Static catalogue audit, actual transformation and browser-visible cell/asset comparisons; clinical approval before AC3 pass. Pending: no dental entry is catalogued. |
| Unique `.show-in-print` SUM content and genuinely duplicated blocks; missing or stale manifest record | Unique content remains; only proven duplicate is removed; missing/stale record fails. | Per-entry source-location audit, mutation tests, visible text/order comparison; clinical review before AC3 pass. |
| A catalogued `UNSUPPORTED` site reached by a document | The whole document fails `UNSAFE_FIDELITY`. | `StrictRenderTest.aSectionTheCatalogueMarksUnsupportedFailsTheWholeDocument`; implementation test. |
| Every document a `strict-pages/*.tsv` lists, at least one for each catalogued entry, on its published page in headless Chrome after the page's scripts ran, its print and navigation controls hidden | Each piece of text the page shows, or hides until a click or in print, is on the strict page as often as on the published one, or a `missing` line names it with the reason. The catalogue has no part in the comparison, so a site wrongly classified `DROP` fails. Text only: a meaning carried by colour alone needs a `flag` record and a test of its own (HTML policy rule 12). | `StrictPageTextTest` against baselines captured by `scripts/cda/page-text-baseline.py` from the pages `./gradlew :forge-ee-xsl:strictPages` writes; implementation test, baseline recapture manual. A page whose text no longer is what its baseline was captured from fails. |
| A lab section: each real sample and synthetic case the lab-view test reads, except those `strict-labs/expected.tsv` declares `skip` | The strict table equals the published page's table, except the changes `expected.tsv` declares for the corrections above; each refusal case fails with its named reason; nothing else differs. | `LabViewEquivalenceTest` (module alone, and the whole `renderStrict` pipeline) against baselines captured in headless Chrome by `scripts/cda/lab-view-baseline.py`, and `everyDocumentWhosePageDrawsTheLabTableHasABaselineAndNoOtherDoes` for the set of baselines; implementation test, baseline recapture manual. |
| One correctable and one refused lab shape in the same document | The document fails `UNSAFE_FIDELITY`; no corrected table is returned. | Case `defect-refusal-wins`, compared against its twin; implementation test. |

The catalogue schema and complete approved mappings, marker non-forgeability including disable-output-escaping, fixture coverage and source-aware control instrumentation must be demonstrated to an independent reviewer for every entry beyond the pilot; this design is not itself evidence that all 97 candidates can be supported.
