# forge-ee

Everything of Forge that is Estonian, as **one jar** on top of the country-neutral `forge-core`
(and the generic X-Road client `forge-xroad`; both are `api` dependencies).

```kotlin
dependencies {
    implementation("org.helex.forge:forge-ee:<forge version>")
    // only to render documents with the national stylesheets:
    implementation("org.helex.forge:forge-ee-xsl:<forge version>")
}
```

Module moves: `forge-cda`, `forge-exchange` and the five registry X-Road modules
(`forge-xroad-kirst`, `-rets`, `-tam`, `-rr`, `-ravimiregister`) → `forge-ee`; `forge-cda-xsl` →
`forge-ee-xsl`. The merged modules kept their Java packages and classpath resource paths; only
the Maven coordinates changed.

| Package | Holds | Was |
|---|---|---|
| `org.helex.forge.ee` | `EeBootstrap`, the `ForgeBootstrapContribution` that registers the EE base IG (`hl7.fhir.ee.base` 2.0.0) extensions and profile URLs, the EE MPI IG (`hl7.fhir.ee.mpi` 1.5.0) profile URLs and the Ester qualitative-result vocabulary of `ReferenceRangeParser` | in `forge-core` (`ForgeCoreBootstrap`, `ReferenceRangeParser`) |
| `org.helex.forge.ee.extension` | The EE base IG extensions (`EeEhakExtension`, `EeAdsAdrIdExtension`, …) | `forge-core`, package `org.helex.forge.extension.ee` |
| `org.helex.forge.cda` and below | The national CDA, described in the rest of this README | `forge-cda` |
| `org.helex.forge.exchange` and below | The TIS exchange payloads and the ledger's message models, generated from the ixe IG ([`forge-ig/`](../forge-ig/README.md)), and `IxeMessage` | `forge-exchange` |
| `org.helex.forge.xroad.kirst`, `.rets` | Wire records of the health insurance fund's KIRST service and of the prescription centre, generated from the ixe IG | `forge-xroad-kirst`, `forge-xroad-rets` |
| `org.helex.forge.xroad.tam`, `.rr`, `.ravimiregister` | Hand-written wire records of the TAM/TVI services, the Population Register and the Medicines Register | `forge-xroad-tam`, `forge-xroad-rr`, `forge-xroad-ravimiregister` |

## Registration

Nothing to call beyond what a consumer of `forge-core` already does: `ForgeCoreBootstrap.init()`
finds `EeBootstrap` through
`META-INF/services/org.helex.forge.registry.ForgeBootstrapContribution` and runs it after its own
registrations. With this jar on the classpath `ForgeUrls` resolves every `https://fhir.ee/...` URL
the bootstrap used to register itself, and `ReferenceRangeParser` codes Ester's qualitative results
(`neg`, `positiivne`, …) as before. `EeBootstrapTest` pins both.

`forge-ee` uses no HL7 standard extension class, so it does not depend on `forge-hl7-extensions`;
a consumer that needs those adds that jar itself, and its contribution runs beside `EeBootstrap`
(no URL is registered by both).

## The national CDA (`org.helex.forge.cda`)

HL7 v3 **CDA R2** (`POCD_MT000040`) and the **national extension** classes for the national
document exchange, generated from the published national schema set, plus a **Bundle → CDA
mapping SPI**. First consumer: the epicrisis adapter of IXE.21 (`adapter-tis-document`); later
document types (visit records, referral notes) reuse the same classes and SPI.

### What is in it

| Package | Holds | Source |
|---|---|---|
| `org.helex.forge.cda.v3` | `urn:hl7-org:v3`: `POCDMT000040ClinicalDocument` and the rest of the header, `encompassingEncounter`, `structuredBody` / `section` / `entry`, the act types (`POCDMT000040Observation`, `…SubstanceAdministration`, `…Procedure`, `…Act`, `…Encounter`, …), the HL7 datatypes (`II`, `CD`, `CE`, `TS`, `IVLTS`, `PQ`, `ST`, …) and the `StrucDoc*` narrative | generated (xjc) |
| `org.helex.forge.cda.ext` | `urn:hl7-EE-DL-Ext:v1`: the national extension elements — `Encounter` (`ext:encounter`: case id and type, status, urgency `priorityCode`, way of arrival `admissionReferralSourceCode`, bed-days `lengthOfStayQuantity`, discharge, referrer, subject), `AsLicencedEntity` (speciality), `PatientPerson` / `AsEmployment` (workplace), `AsPatientOfOtherProvider` (family doctor) — and the datatypes in that namespace | generated (xjc) |
| `org.helex.forge.cda.message` | The HL7 V3 messages a document travels in, from the 2006 NORMATIVE schemas: `RCMRIN000006UV01` (status change with content: submit / replace), `RCMRIN000005UV01` (status change without content, e.g. `nullified`), `MCCIIN000002UV01` (acknowledgement) | generated (xjc, second run) |
| `org.helex.forge.cda.query` / `.query.ext` | The **document queries** of `digilugu/hl7`, from the 2007-09 schema set with its national extension: `RCMRIN000029UV01` (document list, declarations of intent) and its answer `RCMRIN000030UV01`, `RCMRIN000031UV01` (one document, the immunisation passport) and its answer `RCMRIN000032UV01`; `.query.ext` holds the extension control acts and the `queryContinuation` paging | generated (xjc, third run) |
| `org.helex.forge.cda` | `CdaQueries` (read / write the query messages, the document out of an answer's MIME text, `queryResponseCode`, query template constants), `CdaMessages` (read / write the messages, embed and extract the base64 document, acknowledgement as an outcome, message template constants), `CdaXml` (strict read, write with the national prefixes and `xsi:schemaLocation`, schema validation, normalization), `CdaNormalizer` / `CdaNormalizers` / `NormalizedCda`, `CdaTemplate` (template versions), `CdaTypes` / `CdaExtTypes` (datatype factories), `CdaNarrative` (XHTML → `StrucDoc.Text`) | hand-written |
| `org.helex.forge.cda.spi` | `CdaDocumentMapper` (Bundle → CDA per template version), `TemplateDocumentMapper` (composition of `CdaHeaderBuilder` + a `CdaSectionBuilder` per national section code + `CdaEntryBuilder`s per FHIR resource type), `CdaMappingContext`, `CdaMappingResult` (document + section trace + warnings) | hand-written |

The class names are xjc's standard ones for CDA (`POCDMT000040ClinicalDocument`,
`POCDMT000040Section`, …), the names CDA implementers know, and never ambiguous next to Forge's
FHIR `Patient` / `Encounter` / `Observation` in a mapper that imports both. Confidentiality flags
travel the CDA way (`confidentialityCode` with the guardian and doctor flags as
`translation`s), so they need no extension class.

The extension points of the national schema are `xs:any` elements bound **lax**: a national
element comes back typed (`ext.Encounter`, `ext.AsLicencedEntity`) in the owner's `getAny()`, not
as a DOM node.

### Generation

`./gradlew :forge-ee:generateCdaClasses` (wired before `compileJava`) runs xjc from Jakarta XML
Binding 4 over a staged copy of the vendored schemas (`build/xjc/input`) with
`src/main/jaxb/cda.xjb`. The sources land in
`build/generated/sources/xjc` and are **never committed** — the same schemas always generate the
same classes (`-no-header`), and a checked-in copy could only drift from them. The bindings:

- one Java package per namespace (`v3`, `ext`);
- `generateMixedExtensions="true"` — without it xjc binds the text of `ED` / `ST` (and so every
  `title`, `originalText`, name part) to nothing, because those types derive mixed content from
  the abstract `BIN`; reading a document would silently drop its text;
- the `ID` attribute of `section` / `observationMedia` / `regionOfInterest` becomes `idAttribute`,
  and the fixed `realmCode` attribute of the extension types `realmCodeAttribute` (each clashes
  with an element of the same name);
- The current AKK CDA schema includes extension points for `ext:specimen` in procedure and
  observation; the sample epicrises validate against it. Schema staging adds an include of the
  published infrastructure schema so xjc can resolve groups referenced by the medication extension.
  Runtime validation uses a wrapper that includes the same infrastructure and CDA schemas; the
  downloaded schemas remain unchanged. The two clinical document wildcards have distinct binding
  names, and optional nillable medication content preserves absence separately from `xsi:nil`;
- **the messages are a second run.** `RCMR_IN000006UV01` / `RCMR_IN000005UV01` / `MCCI_IN000002UV01`
  are in the same `urn:hl7-org:v3` namespace as the document but from another datatype release
  (2006 NORMATIVE vs the 2005-based document schema); one xjc run cannot bind one namespace to two
  packages, so `generateCdaMessageClasses` binds them into `org.helex.forge.cda.message` with
  `src/main/jaxb/message.xjb`, and `CdaMessages` has its own JAXB context. The document never
  travels as nested XML: it is a base64 MIME part in `clinicalDocument/text`;
- the extension schema also `xs:import`s the chameleon datatypes without a namespace; xjc's
  no-namespace copy of them (package `generated`) is unreferenced and deleted after generation.

**Why JAXB and not the Jackson XML records of `forge-xroad`.** The X-Road wire records are a
handful of flat, closed messages. CDA is ~400 schema types with mixed content (the narrative and
every text datatype), `xsi:type` substitution on `ANY`-typed values (`observation/value` is `CD`,
`PQ`, `IVL_PQ`, `ED`, `RTO_PQ_PQ`, …) and an open extension point per national element.
Jackson's XML module models none of the three, and hand-written records are not viable at this
size. xjc is build-time only; at run time the module needs the Jakarta XML Binding API and its
reference implementation, and nothing else (no Spring, no HAPI).

### Vendored sources

Everything is copied verbatim from the national authority's public code repository or its catalogue;
nothing is fetched at build or test time.

One exception, in the test samples (`src/test/resources/.../samples`, `messages`, `queries`, and `strict-pages/cases` of `forge-ee-xsl`): the
e-mail addresses, telephone and fax numbers and practitioner register codes of the published
examples are replaced by fictional ones (`@example.org`, `+372 5 000 0NN`, `D900NN`), consistently
within and across files. The document structure, templates and every other value are unchanged.

| What | Where in this module | From | Version |
|---|---|---|---|
| Current HL7 V3 and national extension schemas, all sets of the published collection: the CDA document schema with the national extension points (`CDA_EE01.xsd`, `POCD_MT000040_EE01.xsd`), the national extension schemas, the message, query and CMET schemas of the 2005 to 2010-09 editions, and the epSOS set. The classes are generated from the 2005, 2006 and 2007-09 sets; the others only ship | `src/main/resources/org/helex/forge/cda/schema/` (ships in the jar) | the national health IT centre's catalogue, `https://akk.tehik.ee` | taken in December 2026; the catalogue's file numbers were not recorded. `cda-schema-wrapper.xsd` is written here, not downloaded |
| Sample epicrises: inpatient template v10 (`CDA_Epikriis.xml`), outpatient v11 (`CDA_Ambulatoorne.xml`), day care v6 (`CDA_Paevaravi.xml`) | `src/test/resources/org/helex/forge/cda/samples/` | same repository, `Versioon_8.1/DL/XML/` | commit `603dba446a4e` |
| Legacy HL7 V3 2007-09 query schemas with the national extension, read only by `LegacyEbmedsQueries`: `HL7-ORG-V3-2007-09/` (the base `RCMR_IN000029UV01` … `RCMR_IN000032UV01`, their CMETs and core schemas), `HL7-ORG-V3-2007-09-EE-DL-Ext-V1/` (the `_Extension` interactions, `RCMR_MT000001UV` / `RCMR_MT000003UV` extensions, the `_EE01` CMETs) and `EBMeDS/ebmeds.xsd` (included by two extension schemas) — 57 files. Left out: `COCT_MT530004UV_EE01_vigane_muudatus_2013_dets.xsd`, which the authority's own file name marks as the erroneous December 2013 change; nothing includes it | `src/main/resources/org/helex/forge/cda/legacy-ebmeds-schema/` (ships in the jar) | the national authority's X-Road schema compilation of its own services (`common-lib/xroad-schema-compilation/src/main/schemas/xjc/hl7/`, identical in its patient-portal and TJT code bases); newer than the published `digilugu-v3-2007-09` package (15 files differ, among them all four `RCMR_IN0000xx` interactions) | copied 2026-11-21 |
| Sample query messages: `RCMR_IN000029UV01_list.xml` (document list), `RCMR_IN000031UV01_read.xml` (one document), `RCMR_IN000031UV01_immunisation_passport.xml` (passport query), `RCMR_IN000030UV01_list_answer.xml` (a paged list answer); content verbatim, renamed | `src/test/resources/org/helex/forge/cda/queries/` (test only) | the national standard collection's samples (`RCMR_IN000029UV01_dokumendid.xml`, `RCMR_IN000031UV01_dokument.xml`, `RCMR_IN000031UV01_Immuniseerimispassi_paring.xml`) and the paged list answer the national document query adapter tests with | copied 2026-11-21 |
| Sample messages: status change with content carrying an epicrisis, status change without content, positive and negative acknowledgement | `src/test/resources/org/helex/forge/cda/messages/` | same repository, `Versioon_8.0/DL/XML/` | commit `603dba446a4e` (the files last changed in `a3a103d`, 2024-09-24) |
| Samples of the previous template versions, one per readable-only constant, named after it (`REFERRAL_ANSWER_V9.xml` …) | `src/test/resources/org/helex/forge/cda/samples/readable/` (test only) | as below, file ids in `CdaTemplate` | downloaded 2026-11-10 |
| Sample referrals and referral answer, one per format at its current version: `Saatekiri_haiglaravile.xml` (format 4.1, AKK file 5149), `Saatekiri_ambulatoorsele_vastuvotule.xml` (5.1, file 5148), `Saatekiri_oendusabiteenusele.xml` (4.1, file 5169), `saatekiri_uuringule.xml` (3.0, file 5284), `saatekiri_analuusile.xml` (3.0, file 5281, published as `saatekiri_analüüsile.xml`), `saatekiri_protseduurile.xml` (3.0, file 5277), `Saatekiri_e-konsultatsioonile.xml` (6.1, file 5158), `Vastus_saatekirjale.xml` (10.1, file 5675); the spaces of the published names are underscores here, the content is verbatim | `src/test/resources/org/helex/forge/cda/samples/referral/` (test only) | the format pages `https://teabekeskus.tehik.ee/et/vormingud/<format>/<version>` (file list), served by `https://akk.tehik.ee/api/v1/akk_backend/front/file/file_download/<file>` | downloaded 2026-11-10 |
| Sample national notices, one per format at its current major version: `CDA_NAKIS_Nakkushaige_teatis.xml` (NHT 3), `CDA_NAKIS_Nakkushaige_kahtluse_teatis.xml` (NHKT 3), `CDA_Immuniseerimise_teatis.xml` (IMM_T 1), `CDA_Surmateatis.xml` (ST 1), `CDA_Surma_pohjuse_teatis.xml` (SPT 1), `CDA_Perinataalsurma_pohjuse_teatis.xml` (PSPT 1); the spaces of the published names are underscores here, the content is verbatim but for the name of one clinician in the immunisation notice | `src/test/resources/org/helex/forge/cda/samples/notice/` (test only) | `https://koodivaramu.eesti.ee/tehik/teabekeskus/kogumikud`, `Versioon_8.0/` (`CDA_*.xml`); format pages `https://teabekeskus.tehik.ee/et/vormingud/<format>` | downloaded 2026-11-11 |
| Sample notice of the former child health check, `CDA_Tervisekontroll_immuniseerimise_teatis.xml` (template `…60.2`): the later immunisation notice stylesheets still draw this template with a layout of its own; contact data, clinician codes and the name of a clinician replaced | `src/test/resources/org/helex/forge/cda/samples/notice/` (test only) | `https://koodivaramu.eesti.ee/tehik/teabekeskus/kogumikud`, `Versioon_5.1/DL/XML/` | commit `603dba446a4e`, copied 2026-12-22 |
| Sample descriptions of the state of health (terviseseisundi kirjeldus, TSK; document type 85), `CDA_TSK_KM_1-6.1.xml` and `CDA_TSK_KM_1-7.0.xml`, one for each stylesheet version; in the 6.1 one the abnormal mark of the two psychiatric findings is removed, because the 6.1 stylesheet stops with an error on it. With their marks, for the strict page alone: `CDA_TSK_KM_1.xml` and `CDA_TSK_KM_3.xml` (document type 87) of 6.1 in `forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl/strict-pages/cases/6.1/`. For the strict page of 8.0 to 9.0: `CDA_TSK_KM_1.xml` of 8.0 and of 8.2 in the folders `8.0/` and `8.2/` beside it. Contact data and clinician codes replaced in all | `src/test/resources/org/helex/forge/cda/samples/certificate/` (test only) | `https://koodivaramu.eesti.ee/tehik/teabekeskus/kogumikud`, `Versioon_6.1/DL/XML/`, `Versioon_7.0/DL/XML/`, `Versioon_8.0/DL/XML/` and `Versioon_8.2/DL/XML/`, `CDA_TSK_KM_1.xml` and `CDA_TSK_KM_3.xml` | commit `603dba446a4e`, copied 2026-12-22 |
| Sample descriptions of the state of health for a health professional (document type 95), `CDA_TSK_Tervishoiutootajale.xml` of 8.0 and of 8.2; contact data, clinician codes and the names of the two ambulance clinicians replaced | `forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl/strict-pages/cases/` `8.0/` and `8.2/` (test only) | `https://koodivaramu.eesti.ee/tehik/teabekeskus/kogumikud`, `Versioon_8.0/DL/XML/` and `Versioon_8.2/DL/XML/` | commit `603dba446a4e`, copied 2026-12-22 |
| Sample immunisation passports, `CDA_Immuniseerimispass-6.0.xml`, `-7.0.xml` and `-8.0.xml`, one for each stylesheet version that has one; clinician codes replaced | `src/test/resources/org/helex/forge/cda/samples/passport/` (test only) | `https://koodivaramu.eesti.ee/tehik/teabekeskus/kogumikud`, `Versioon_6.0/DL/XML/`, `Versioon_7.0/DL/XML/` and `Versioon_8.0/DL/XML/`, `CDA_Immuniseerimispass.xml` | commit `603dba446a4e`, copied 2026-12-22 |
| Samples of the versions the rows above lack, for the strict page of each version: `CDA_Ambulatoorne.xml` of 5.1, 5.2 and 6.0; `CDA_Ambulatoorne_active_staatusega.xml` of 8.0, an open case; `Vastus_saatekirjale.xml` of 5.0, 5.1, 5.2, 6.0 and 7.0 with `Vastus_saatekirjale_e-konsultatsioon.xml` of 6.0 and 7.0; `CDA_Kodu-ja_iseseisva_statsionaarse_oenduse_epikriis.xml` and `CDA_Synniepikriis.xml` of 8.1; `Vastus_saatekirjale_e-konsultatsioon.xml` and `Vastus_saatekirjale_e-konsultatsioon_ulevotmisega.xml` of 8.0; `Vastus_saatekirjale_analuusid_parameetriga.xml` of 8.1. In the birth summary and the answers of 8.0 and 8.1 the contact data is replaced by neutral values. Each stands in the folder of the stylesheet version it names; spaces in the published names are underscores here | `forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl/strict-pages/cases/` (test only) | `https://koodivaramu.eesti.ee/tehik/teabekeskus/kogumikud`, `Versioon_<version>/DL/XML/` and `Versioon_<version>/DR/XML/DR Saatekiri/`; the 6.0 e-consultation answer is in `Versioon_6.1` | commit `603dba446a4e` |
| Synthetic documents, cut from the samples above to one or two sections and changed: `nursing_medication.xml`, the 8.2 nursing epicrisis with its four administered medicines prescribed, given, reported and to be administered, and with a fax and a birthplace; `answer_pathology.xml`, the 6.0 referral answer as a document of version 2, with pathology examinations of 0 to 3 alternative codes and 1 to 4 results; `birth_old.xml`, the 8.1 birth summary as a document of version 3, with three laboratory examinations in the shape the page reads for such a document; `referral_pathology.xml`, the 9.0 referral to an examination with three pathology examinations added; `daycare_old.xml`, the 8.1 day care epicrisis as a document of version 3, with two laboratory examinations in the shape the page reads for such a document; `state_of_health_units.xml`, the 7.0 description of the state of health with a laboratory and a colonoscopy section alone, whose results lack a unit in the first, a middle or the last row, or are several for one parameter, and with colonoscopies of none, one and three findings (`scripts/cda/make-tsk-units-case.py`) | `forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl/strict-pages/cases/synthetic/` (test only) | made here; not published | |
| Samples of the health declarations, health certificates and declarations of will that `certificatemain.xsl` draws, 20 files named after the published ones with the version of the folder they come from; spaces in the published names are underscores here; contact data, clinician codes and one family doctor's name and practice are replaced | `src/test/resources/org/helex/forge/cda/samples/certificatemain/` (test only) | `https://koodivaramu.eesti.ee/tehik/teabekeskus/kogumikud`, `Versioon_4/` (`-4.0`), `Versioon_5.1/`, `Versioon_7.0/` and `Versioon_8.2/` | commit `603dba446a4e`, copied 2026-12-22 |
| Samples that name the general stylesheet `main.xsl`, thirteen of the versions 2.0 to 8.0, chosen by type (`strict-pages/main.tsv`): `CDA_Epikriis.xml` and `CDA_Tervisekontrolli_kaart_2.xml` of 2.0, the latter also of 3.0, `CDA_epSOS_PatientSummary_Friendly.xml` of 4.0 and 6.0, `Kutse_RV_skriiningus_osalemiseks.xml` of 5.0 and 5.2, `CDA_Synniepikriis.xml` of 5.1, `CDA_NAKIS_AIDS_teatis.xml` of 6.0, `CDA_Tervishoiustatistika_koondandmed_AMB.xml` and `CDA_Patsiendi_volitus_usaldusisikule.xml` of 7.0, `CDA_Tervisekontroll_kasvamise_teatis.xml` and `CDA_Seadusliku_esindaja_volitus.xml` of 8.0. So are, for the tests of a decision alone, `CDA_Tahteavaldus_isikuandmete_tootlemiseks_valisriigis_ei.xml`, `CDA_Tahteavaldus_isikuandmete_tootlemiseks_KM_jah.xml`, `CDA_Tahteavaldus_tervishoiuteenuse_osutamiseks_kudede_ja_elundi_siirdamine_JAH.xml` and `CDA_Tahteavaldus_tervishoiuteenuse_osutamiseks_vere_ylekandmine_JAH_kehtuvusajaga.xml` of 8.0. XML comments are removed, and the names of clinicians and contact persons are replaced too; spaces in the published names are underscores here | `forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl/strict-pages/cases/` (test only) | `https://koodivaramu.eesti.ee/tehik/teabekeskus/kogumikud`, `Versioon_<version>/` | commit `603dba446a4e` |
| Nine samples of the first collection, one of each type of document (`strict-pages/main-1.0.tsv`), changed in the same way: `CDA_Aegkriitiliste_andmete_teatis.xml`, `CDA_Ambulatoorne.xml`, `CDA_Epikriis.xml`, `CDA_haigusjuhtumi_avamine_STAT.xml`, `CDA_haigusjuhtumi_lopetamine_STAT.xml`, `CDA_Paevaravi.xml`, `CDA_Patsiendi_volitus_usaldusisikule.xml`, `CDA_Synniepikriis.xml` and `CDA_Tervishoiustatistika_koondandmed_STAT.xml` | `forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl/strict-pages/cases/1.0/` (test only) | `https://koodivaramu.eesti.ee/tehik/teabekeskus/kogumikud`, `Versioon_1/st_<type>/1.0/` | commit `603dba446a4e` |
| Sample ambulance card, `CDA_Kiirabikaart.xml` of 8.0, for the strict page of the ambulance card with the resuscitation card in each version. The published file names another stylesheet of its version; no published sample names this one. Phone numbers, e-mail addresses, clinician codes and the names of six clinicians replaced | `forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl/strict-pages/cases/8.0/` (test only) | `https://koodivaramu.eesti.ee/tehik/teabekeskus/kogumikud`, `Versioon_8.0/DL/XML/CDA_Kiirabikaart.xml` | commit `603dba446a4e`, copied 2026-12-22 |
| Synthetic descriptions of the state of health with one laboratory section, for the laboratory table of 8.0 to 9.0; written by `scripts/cda/make-lab-tsk-cases.py` | `forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl/strict-labs-tsk/cases/` (test only) | made here; not published | |
| Synthetic descriptions of the state of health for a health professional, one for each group of rules of its strict page; the header is that of the sample above, the rest is written by `scripts/cda/make-tsk-t-cases.py` | `forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl/strict-tsk-t/cases/` (test only) | made here; not published | |
| Synthetic documents, cut from the samples above to one or two sections and changed: `nursing_medication.xml`, the 8.2 nursing epicrisis with its four administered medicines prescribed, given, reported and to be administered, and with a fax and a birthplace; `answer_pathology.xml`, the 6.0 referral answer as a document of version 2, without its laboratory section and with pathology examinations of 0 to 3 alternative codes and 1 to 4 results; `referral_pathology.xml`, the 9.0 referral to an examination with three pathology examinations added; `daycare_old.xml`, the 8.1 day care epicrisis as a document of version 3, with two laboratory examinations in the shape the page reads for such a document; `state_of_health_units.xml`, the 7.0 description of the state of health with a laboratory and a colonoscopy section alone, whose results lack a unit in the first, a middle or the last row, or are several for one parameter, and with colonoscopies of none, one and three findings (`scripts/cda/make-tsk-units-case.py`) | `forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl/strict-pages/cases/synthetic/` (test only) | made here; not published | |
| Sample nursing epicrises (document type 94): template v2 `samples/nursing/CDA_Kodu-ja_iseseisva_statsionaarse_oenduse_epikriis.xml` (`Versioon_8.2/DL/XML/`) and v1 `samples/readable/NURSING_EPICRISIS_V1.xml` (`Versioon_8.0/DL/XML/`, same file name); content verbatim | `src/test/resources/org/helex/forge/cda/samples/` (test only) | `https://koodivaramu.eesti.ee/tehik/teabekeskus/kogumikud` | commit `ce437b0b8d1e7` (2026-10-19), downloaded 2026-11-21 |
| Inpatient epicrisis Schematron rule set (`AK_Kontrollid_STE_K_v6.sch`) | `src/test/resources/org/helex/forge/cda/schematron/` (test only) | `https://koodivaramu.eesti.ee/tehik/teabekeskus/meditsiinidokumentide-kontrollid.git`, `Kehtivad kontrollid/Toodangu jaoks vajaminevad kontrollid/` | commit `027e528530019` (2026-10-12); the file last changed in `3ce744786985` (2026-09-08) |

The repository publishes the schemas flattened (`Schema_HL7-ORG-V3-2005-NORMATIVE-EE-DL-Ext-V1_infrastructure_cda_CDA_EE01.xsd`);
they are stored here under their original relative paths
(`HL7-ORG-V3-2005-NORMATIVE-EE-DL-Ext-V1/infrastructure/cda/CDA_EE01.xsd`), which is what their
`xs:include` / `xs:import` locations expect and what the documents' `xsi:schemaLocation` names.
To update: copy the new files the same way, record the new commit here, bump the Forge version.

### Template-version policy

A national document declares the template it was built against:
`<templateId root="1.3.6.1.4.1.28284.6.1.1" extension="{template root}.{version}"/>`.

| `CdaTemplate` | Template root | Version | Template id |
|---|---|---|---|
| `EPICRISIS_INPATIENT_V10` | `1.3.6.1.4.1.28284.6.1.1.1` | 10 | `1.3.6.1.4.1.28284.6.1.1.1.10` |
| `EPICRISIS_OUTPATIENT_V11` | `1.3.6.1.4.1.28284.6.1.1.5` | 11 | `1.3.6.1.4.1.28284.6.1.1.5.11` |
| `EPICRISIS_DAY_CARE_V6` | `1.3.6.1.4.1.28284.6.1.1.6` | 6 | `1.3.6.1.4.1.28284.6.1.1.6.6` |
| `NURSING_EPICRISIS_V2` (94, formats 2.0/2.1) | `1.3.6.1.4.1.28284.6.1.1.312` | 2 | `1.3.6.1.4.1.28284.6.1.1.312.2` |
| `REFERRAL_INPATIENT_V4` (63.1, format 4.1) | `1.3.6.1.4.1.28284.6.1.1.63.1` | 4 | `1.3.6.1.4.1.28284.6.1.1.63.1.4` |
| `REFERRAL_OUTPATIENT_V5` (63.3, format 5.1) | `1.3.6.1.4.1.28284.6.1.1.63.3` | 5 | `1.3.6.1.4.1.28284.6.1.1.63.3.5` |
| `REFERRAL_NURSING_V4` (63.4, format 4.1) | `1.3.6.1.4.1.28284.6.1.1.63.4` | 4 | `1.3.6.1.4.1.28284.6.1.1.63.4.4` |
| `REFERRAL_EXAMINATION_V3` (63.5) | `1.3.6.1.4.1.28284.6.1.1.63.5` | 3 | `1.3.6.1.4.1.28284.6.1.1.63.5.3` |
| `REFERRAL_ANALYSIS_V3` (63.6) | `1.3.6.1.4.1.28284.6.1.1.63.6` | 3 | `1.3.6.1.4.1.28284.6.1.1.63.6.3` |
| `REFERRAL_PROCEDURE_V3` (63.7) | `1.3.6.1.4.1.28284.6.1.1.63.7` | 3 | `1.3.6.1.4.1.28284.6.1.1.63.7.3` |
| `REFERRAL_E_CONSULTATION_V6` (63.9, format 6.1) | `1.3.6.1.4.1.28284.6.1.1.63.9` | 6 | `1.3.6.1.4.1.28284.6.1.1.63.9.6` |
| `REFERRAL_ANSWER_V10` (64, format 10.1) | `1.3.6.1.4.1.28284.6.1.1.64` | 10 | `1.3.6.1.4.1.28284.6.1.1.64.10` |
| `NOTICE_COMMUNICABLE_DISEASE_V3` (38, NHT format 3.2) | `1.3.6.1.4.1.28284.6.1.1.180` | 3 | `1.3.6.1.4.1.28284.6.1.1.180.3` |
| `NOTICE_SUSPECTED_COMMUNICABLE_DISEASE_V3` (39, NHKT format 3.1) | `1.3.6.1.4.1.28284.6.1.1.181` | 3 | `1.3.6.1.4.1.28284.6.1.1.181.3` |
| `NOTICE_IMMUNISATION_V1` (84, IMM_T format 1.1) | `1.3.6.1.4.1.28284.6.1.1.283` | 1 | `1.3.6.1.4.1.28284.6.1.1.283.1` |
| `NOTICE_DEATH_V1` (89, ST format 1.1) | `1.3.6.1.4.1.28284.6.1.1.301` | 1 | `1.3.6.1.4.1.28284.6.1.1.301.1` |
| `NOTICE_CAUSE_OF_DEATH_V1` (90, SPT format 1.1) | `1.3.6.1.4.1.28284.6.1.1.303` | 1 | `1.3.6.1.4.1.28284.6.1.1.303.1` |
| `NOTICE_PERINATAL_CAUSE_OF_DEATH_V1` (91, PSPT format 1.1) | `1.3.6.1.4.1.28284.6.1.1.302` | 1 | `1.3.6.1.4.1.28284.6.1.1.302.1` |

The referral and answer rows are the national health IT centre's format pages (`https://teabekeskus.tehik.ee/et/vormingud/<format>/<version>`):
the OID of the current version, read 2026-11-10. A dotted format version keeps the template id of its major
version — the page of answer format 10.1 names OID `…6.1.1.64.10`, as its samples declare — so the
version here is the major one. The analysis (63.6) and procedure (63.7) samples declare `…63.5.3`, the
examination referral's id; the format pages' OIDs are followed (and Schematron SK.EY.01-4 of
`AK_Kontrollid_SKU_Kv3.sch` requires template `…63.6` / `…63.7` to carry type 63.6 / 63.7).
The notice rows (`CdaTemplate.NOTICES`) are the format pages of each notice, at the current major
version, checked against the vendored samples under `samples/notice/`.
`CdaTemplate.forDocumentType` finds a template by its document type code.

**Readable versions.** `KNOWN` is what builders stamp (the rows above). `READABLE` adds, per template root,
the two previous template versions — the national health IT centre's policy is that a received document of the last three
published versions is read: inpatient epicrisis v9, v8; outpatient v10, v9; day care v5, v4; referral to
inpatient care v3, v2; outpatient v4, v3; nursing v3, v2; examination, analysis and procedure v2, v1;
e-consultation v5, v4; referral answer v9 (formats 9.0/9.1), v8. Nursing epicrisis (type 94): v1 only — the national health IT centre has
published two versions, so that root has two readable versions, not three. Type 94 is the epicrisis of home
nursing (`HH`) and independent inpatient nursing care (`ISNC`); the case type is the document's (rule OE.EP.10
of `AK_Kontrollid_OE_EP.sch`), so the constant fixes only its list (`…6.2.1.5.3`). OIDs from the version list of each format
page; type, list version, title and case type from the national health IT centre's sample of that version (vendored under
`samples/readable/`, named after the constant; AKK file ids in the constants' javadoc). The pre-2013
referral versions (v2, v1 of 63.1/63.4/63.5/63.6/63.7) are the one generic referral of that time: their
samples carry type 63, title "Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)" and template
id `…63.5.<version>`; the constants keep each format page's OID. `CdaTemplate.readableTemplateId` /
`readableDeclaredBy` look up a readable version; `forTemplateId` / `declaredBy` stay send-only.
The notices have no readable previous versions: they are sent, never received back.

The birth epicrisis (`…6.1.1.7`) comes later, as a new constant.

1. **One version tag per template root and version.** Each `CdaTemplate` constant is one version
   of one template. The template versions share the schema set, so they share the generated
   classes; what a version fixes is the content the national Schematron accepts.
2. **A mapper builds exactly one version.** `CdaDocumentMapper.template()` names it, and
   `TemplateDocumentMapper` stamps `templateId`, `code` and `title` from it — the declared version
   is never taken from data.
3. **Constants are added, never edited.** A new national revision is a new constant
   (`EPICRISIS_INPATIENT_V11`) beside the old one, with its own mapper; the old one stays while
   anything builds against it (which revision binds a document on a given date is the adapter's
   configuration — IXE.21 open question 2).
4. **Unknown is unknown.** `CdaTemplate.declaredBy(document)` answers empty for a template id this
   library does not know; nothing falls back to a "nearest" version.
5. **A schema change is a new schema set.** If a revision ever changes the schema itself, its set
   is vendored beside the current one and generated into its own package; existing classes do not
   change under a consumer.

### The mapping SPI

```java
CdaDocumentMapper mapper = TemplateDocumentMapper.builder(CdaTemplate.EPICRISIS_INPATIENT_V10)
        .header(new EpicrisisHeader(...))                                  // CdaHeaderBuilder
        .section(CdaSectionBuilder.text("ANAM", "1.3.6.1.4.1.28284.6.2.2.11.2", "Anamnees, …"))
        .section(new DischargeStateSection(...))                            // CdaSectionBuilder
        .entry(new DiagnosisEntries(...))                                   // CdaEntryBuilder<Condition>, DGN
        .build();

CdaMappingResult result = mapper.map(documentBundle);   // Composition first, resolved resources after
byte[] xml = CdaXml.toBytes(result.document());
List<String> schemaErrors = CdaXml.validate(xml);
result.sectionOf(errorPath);                            // national error path → section code
```

- A `Composition.section` maps to the section builder of the first of its codings whose code is
  registered; a section with no such code **fails** the mapping — sections are never dropped.
- Each `section.entry` is resolved in the Bundle (`fullUrl` or `Type/id`) and handed to the entry
  builder registered for that section code and resource type. A reference resolving to an
  `OperationOutcome` is a consent-suppressed entry: the section keeps its text, the entry is left
  out, a warning is recorded. An unresolvable reference, or a type no builder maps, fails the
  mapping on that section (`CdaMappingException.sectionCode()`).
- Forge holds the contract only. The national rules — header projection, concept maps, code-list
  versions, the validation stages — are the adapter's.

### The messages

```java
RCMRIN000006UV01 submit = ...;                         // header, sender/receiver, controlActProcess
subject.getClinicalDocument().setText(CdaMessages.embed(sealedCdaBytes));
byte[] wire = CdaMessages.toBytes(submit);

MCCIIN000002UV01 ack = (MCCIIN000002UV01) CdaMessages.read(responseBytes);
CdaMessages.Acknowledgement outcome = CdaMessages.acknowledgement(ack);   // AA / AE / AR + details
```

- `embed` writes the document as the national samples carry it: a `text/plain` `ED` holding a
  MIME part (`content-type: text/xml`, base64, 76-character lines); `extract` / `documentOf`
  read it back byte for byte. Embed exactly the bytes that were normalized, validated and sealed.
- The message templates have versions of their own: `STATUS_CHANGE_WITH_CONTENT_V6`
  (`…6.1.1.26.6`), `STATUS_CHANGE_V7` (`…6.1.1.25.7`), `ACKNOWLEDGEMENT` (`…6.1.1.49.1.1`).
- The samples put `xsi:nil="false"` on `clinicalDocument`; JAXB does not write it back. XML
  Schema defines it as the same as no `xsi:nil`; should the national side ever require it, it is
  a one-line outbound normalizer.

### The queries

```java
RCMRIN000031UV01 passportQuery = ...;          // template CdaQueries.IMMUNISATION_PASSPORT_TEMPLATE, receiver IMM
byte[] wire = CdaQueries.toBytes(passportQuery);

RCMRIN000032UV01 answer = CdaQueries.read(responseBytes, RCMRIN000032UV01.class);
Optional<byte[]> cda = CdaQueries.documentOf(answer);   // empty when queryResponseCode is NF
```

- Third xjc run (`generateCdaQueryClasses`, `src/main/jaxb/query.xjb`): the base interactions are passed to xjc next
  to the `_Extension` ones, because an extension schema imports `urn:hl7-org:v3` several times and a schema parser
  honours only the first import of a namespace. As in the document binding, the fixed `realmCode` attribute of the
  extension types is `realmCodeAttribute`.
- Template constants: `LIST_TEMPLATE` (`…6.1.1.42.4`), `READ_TEMPLATE` (`…6.1.1.46.3`),
  `IMMUNISATION_PASSPORT_TEMPLATE` (`…6.1.1.282.1`), `DECLARATIONS_TEMPLATE` (`…6.1.1.268.1`).

### EBMeDS in document queries

The current AKK query extension schemas removed `DSSRequest` and `DSSResponse`. `CdaQueries.read`
continues to use the current model and does not fall back to a legacy reader. For archived messages,
`LegacyEbmedsQueries.read(bytes)` explicitly validates RCMR_IN000029UV01 and RCMR_IN000030UV01
against the pinned 2007-09 schema set that forge-ee 1.3.0 and older shipped as current, unchanged.
`LegacyEbmedsQueries.toBytes(message)` returns the original bytes unchanged; this does not establish
signature validity. Other roots, DTDs, unknown content and invalid schema values are rejected. The
schema resolver uses only the pinned local resources; instance schema-location hints are ignored.
This archival reader does not establish that a live service accepts legacy messages. The legacy
schemas come from the national health IT centre's published collections and are covered by its
statement on the use of those formats (see `NOTICE`); the rights in the EBMeDS message content stay
with its owner. Optional local reference tests use `LEGACY_EBMEDS_EXAMPLES` pointing to the `DL/XML`
directory of the national health IT centre's 8.0 collection.

### Normalization (outbound and inbound)

A **normalization step** can sit between the
model and the wire in both directions:

```java
// outbound: build → normalize → validate (schema, Schematron, terminology) → seal → send
NormalizedCda out = CdaXml.normalize(result.document(), outboundNormalizers);
List<String> errors = CdaXml.validate(out.xml());

// inbound: receive → normalize → read
NormalizedCda in = CdaXml.normalize(receivedBytes, inboundNormalizers);
POCDMT000040ClinicalDocument document = CdaXml.read(in.xml());
```

- A `CdaNormalizer` repairs one known gap on the serialized document (DOM), so it can touch
  anything — also content the generated classes do not model, or that the strict reader would
  refuse. Normalizers run in order, each on the previous one's result.
- Every change is recorded (`NormalizedCda.changes()`: normalizer, path in the document as
  given, reason), so a sent document can be explained against the one that was built, and a read
  one against the one that was received. Log them with the exchange.
- `CdaNormalizers.remove(name, xpath, reason)` is the ready-made one: removes every node an XPath
  1.0 expression selects (prefixes `v3`, `ext`, `xsi` bound); the expression is checked when the
  normalizer is made. For example, removing specimens when an integration requires it:
  `CdaNormalizers.remove("published-schema-specimen", "//v3:procedure/ext:specimen | //v3:observation/ext:specimen", "…")`.
- Which normalizers apply — per direction, template version and rule-set revision — is the
  adapter's configuration; Forge only provides and runs them. With none, the bytes pass through
  untouched.

### Tests

- `SampleRoundTripTest` — the three published sample epicrises read into the classes and written
  back are the same document modulo whitespace: same elements and order, same attributes,
  same text with whitespace collapsed, `xsi:type` compared as the QName it resolves to.
  Comments and processing instructions (the samples' `xml-stylesheet` and explanatory comments)
  are not document data and are not carried; an `xsi:type` naming the type the schema already
  declares (`<translation xsi:type="CD">`) is redundant and not written back. The same test pins
  that the samples validate against the current published schema.
- `CdaMessagesTest` — the four sample messages round-trip modulo whitespace; the epicrisis inside
  the status-change sample is extracted; embed → extract is byte-identical and line-wrapped as the
  samples; a non-base64 text is refused; positive and negative acknowledgements read as outcomes
  with their details; the message template version is declared.
- `CdaQueriesTest` — the four sample query messages read strictly into the 2007-09 classes and write back stably;
  the passport query carries template 282.1, the `IMM` receiver and `imm_summary`; a document answer gives its CDA
  out of the MIME text and `NF` gives none; a wrong type or unknown content fails the read.
- `CdaNormalizationTest` — outbound: a normalizer makes the samples valid against the published
  schema and records all 13 changes with their paths; inbound: a received document the strict
  reader refuses reads after normalization; no normalizers = pass-through; order; a bad XPath
  fails at configuration time.
- `ReferralTemplateTest`, `NoticeTemplateTest`, `NursingEpicrisisTemplateTest` — each current
  referral, referral answer, notice and nursing-epicrisis template against the vendored sample of
  its format: the template id the sample declares, its document type code, the version of the
  document type list and the title; the readable constants against the samples under
  `samples/readable/`.
- `ReferenceInpatientMapperTest` — the SPI's reference implementation builds a minimal inpatient
  document (header + HOSP + DGN + ANAM + SUM + STATE) from a FHIR document Bundle; it passes the
  national schema and **every** rule of the published inpatient Schematron, run in-process with
  Saxon-HE and SchXslt2 (no network), with a control case proving the rules fire.
