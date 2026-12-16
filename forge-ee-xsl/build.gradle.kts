// forge-ee-xsl (was forge-cda-xsl) — the national health IT centre's published stylesheets for national CDA documents, every version (2.0 to 9.0) as served
// at pub.e-tervis.ee/standards2/Standards/{version}/XSL/, and CdaStylesheets, which renders a document with the
// set it names. A module of its own, outside forge-ee: the sets are ~60 MB unpacked (~9 MB in the jar, the dental
// stylesheets embed their images), and only a consumer that shows documents needs them. Its package stays
// org.helex.forge.cda.xsl. Provenance in the resources' README.md.

dependencies {
    api(project(":forge-ee"))
    // Saxon-HE, not the JDK's XSLTC: the national 8.x stylesheets compare result tree fragments in ways XSLTC's static
    // type check refuses ("Error checking type of the expression"), while a browser — the processor they were
    // written for — and Saxon run them.
    implementation(libs.saxon.he)
}

// The all-entries test compiles every vendored entry stylesheet (13 versions, the dental ones ~4 MB each).
tasks.test {
    maxHeapSize = "2g"
    // The active-content tests also render forge-ee's CDA referral sample with the 9.0 set.
    val samples = project(":forge-ee").file("src/test/resources/org/helex/forge/cda/samples")
    inputs.dir(samples).withPropertyName("cdaSamples").withPathSensitivity(PathSensitivity.RELATIVE)
    systemProperty("forge.cda.samples", samples.absolutePath)
}
