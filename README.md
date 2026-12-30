# Forge EE

The Estonian layer of [Forge](https://github.com/helex-solutions/forge), the HelexEMR FHIR model
library. Everything country-specific lives here; the country-neutral modules (`forge-model`,
`forge-core`, `forge-hl7-extensions`, the generators) are developed in `helex-solutions/forge`
and consumed from GitHub Packages at `forgeCoreVersion` in `gradle.properties`.

| Artifact | Purpose |
|---|---|
| `org.helex.forge:forge-xroad` | X-Road transport, no FHIR and no framework: the SOAP `XRoadClient` (JDK `HttpClient`) and the REST `XRoadRestClient` (Apache HttpClient 5). Both report every exchange to a `MessageLogSink`. |
| `org.helex.forge:forge-ee` | Everything Estonian, as one jar on `forge-core` and `forge-xroad`: the Estonian base and MPI IG extensions (`org.helex.forge.ee.extension`), registered by `EeBootstrap` through `ForgeCoreBootstrap.init()`; the national CDA (`org.helex.forge.cda`); the TIS exchange models (`org.helex.forge.exchange`); the registry X-Road wire records (`org.helex.forge.xroad.kirst`, `.rets`, `.tam`, `.rr`, `.ravimiregister`). See [forge-ee/README.md](forge-ee/README.md). |
| `org.helex.forge:forge-ee-xsl` | The national CDA display stylesheets and `CdaStylesheets` (`org.helex.forge.cda.xsl`). `CdaStylesheets.renderStrict` returns script-free HTML for the documents its catalogue covers, which is every published stylesheet from 1.0 to 9.0, puts fixed words in the place of a part it cannot show safely, and refuses any other document (`forge-ee-xsl/strict-policy`). Optional, on top of `forge-ee`. |
| `org.helex.forge:forge-ig-gen` | Maintainer-only generator for the logical models in [`forge-ig/`](forge-ig/): writes the committed wire records and exchange models into `forge-ee`. |

Coordinates and Java packages are the ones these modules had in `helex-solutions/forge` up to 1.1.2.

## Building

```bash
./gradlew build
```

The country-neutral modules come from GitHub Packages, which needs a token with `read:packages`
even for public packages: set `GITHUB_ACTOR`/`GITHUB_TOKEN`, or `gpr.user`/`gpr.key` in
`~/.gradle/gradle.properties`. In `gradle.properties`, `version` is this build's version and
`forgeCoreVersion` the version of the `forge` modules it builds against: this repository releases on
its own.

[`forge-ig/`](forge-ig/) is not a module: it holds the FSH sources of the logical models and the
StructureDefinition JSON compiled from them, checked by the root `verifyConformance` task. See
[forge-ig/README.md](forge-ig/README.md).

Third-party material and its terms: [NOTICE](NOTICE).
