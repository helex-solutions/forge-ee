rootProject.name = "forge-ee"

// The Estonian layer of Forge. It builds on the country-neutral modules (forge-model, forge-core,
// forge-model-gen) published from helex-solutions/forge, at `forgeCoreVersion` (gradle.properties), from GitHub
// Packages (see build.gradle.kts).

// The X-Road transport: the SOAP XRoadClient and the REST XRoadRestClient. No FHIR, no framework.
include(":forge-xroad")
// Everything Estonian: the EE IG registrations, the national CDA, the TIS exchange models and the
// registry X-Road clients (formerly forge-cda, forge-exchange, forge-xroad-kirst, -rets, -tam, -rr
// and -ravimiregister), as one jar.
include(":forge-ee")
// The optional jar of national CDA display stylesheets on top of forge-ee.
include(":forge-ee-xsl")
// Maintainer-only generator for the forge-ig logical models; writes the committed wire records and
// exchange models into forge-ee.
include(":forge-ig-gen")

// `forge-ig/` is intentionally NOT a Gradle subproject. It holds FHIR conformance SOURCE — FSH and
// the StructureDefinition JSON compiled from it — and ships no jar. Its `compileConformance` /
// `verifyConformance` tasks live in the root build.gradle.kts. See forge-ig/README.md.
