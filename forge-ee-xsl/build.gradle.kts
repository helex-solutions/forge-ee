import java.security.MessageDigest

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
    implementation(libs.jsoup)
    // Reads the lab-view baseline (JSON captured from headless Chrome) in the equivalence tests.
    testImplementation(libs.jackson.databind)
}

// The all-entries test compiles every vendored entry stylesheet (13 versions, the dental ones ~4 MB each).
tasks.test {
    maxHeapSize = "2g"
    // The active-content tests also render forge-ee's CDA referral sample with the 9.0 set.
    val samples = project(":forge-ee").file("src/test/resources/org/helex/forge/cda/samples")
    inputs.dir(samples).withPropertyName("cdaSamples").withPathSensitivity(PathSensitivity.RELATIVE)
    systemProperty("forge.cda.samples", samples.absolutePath)
    // Draft strict reference outputs, compared byte for byte; -Pforge.cda.reference.update rewrites them.
    val reference = file("strict-policy/reference")
    inputs.dir(reference).withPropertyName("strictReference").withPathSensitivity(PathSensitivity.RELATIVE)
    systemProperty("forge.cda.reference", reference.absolutePath)
    if (project.hasProperty("forge.cda.reference.update")) systemProperty("forge.cda.reference.update", "true")
    // The catalogue builder, whose element sets and style rule StrictRuleSyncTest holds equal to the reconstructor's.
    val builder = rootProject.file("scripts/cda/build-strict-catalogue.py")
    inputs.file(builder).withPropertyName("strictCatalogueBuilder").withPathSensitivity(PathSensitivity.RELATIVE)
    systemProperty("forge.cda.catalogue.builder", builder.absolutePath)
}

// The published pages behind the lab-view baseline (see scripts/cda/lab-view-baseline.py): every sample and synthetic
// case whose page draws the script lab table, rendered with its scripts kept.
tasks.register<JavaExec>("labViewPages") {
    description = "Writes the published lab-view pages that scripts/cda/lab-view-baseline.py opens in Chrome."
    classpath = sourceSets.test.get().runtimeClasspath
    mainClass.set("org.helex.forge.cda.xsl.LabViewPages")
    args(
        project(":forge-ee").file("src/test/resources/org/helex/forge/cda/samples").absolutePath,
        file("src/test/resources/org/helex/forge/cda/xsl/strict-labs/cases").absolutePath,
        layout.buildDirectory
            .dir("lab-view-pages")
            .get()
            .asFile.absolutePath,
    )
}

// The published pages behind the page-text baseline (see scripts/cda/page-text-baseline.py): every document the
// strict-pages lists name, rendered with its scripts kept.
tasks.register<JavaExec>("strictPages") {
    description = "Writes the published pages that scripts/cda/page-text-baseline.py opens in Chrome."
    classpath = sourceSets.test.get().runtimeClasspath
    mainClass.set("org.helex.forge.cda.xsl.StrictPages")
    args(
        project(":forge-ee").file("src/test/resources/org/helex/forge/cda/samples").absolutePath,
        file("src/test/resources/org/helex/forge/cda/xsl/strict-pages").absolutePath,
        layout.buildDirectory
            .dir("strict-pages")
            .get()
            .asFile.absolutePath,
    )
}

// The strict renderer's rendererVersion: this module's version and the SHA-256 of the pinned policy documents it
// implements (HTML-POLICY.md, a NUL byte, PROVENANCE-AND-FIDELITY.md), fixed at build time so a result names the
// exact rules that produced it.
val strictPolicy =
    files(
        "strict-policy/HTML-POLICY.md",
        "strict-policy/PROVENANCE-AND-FIDELITY.md",
    )
val strictBuildInfo by tasks.registering {
    val moduleVersion = project.version.toString()
    val output = layout.buildDirectory.dir("generated/strict-build-info")
    inputs.files(strictPolicy).withPathSensitivity(PathSensitivity.RELATIVE)
    inputs.property("version", moduleVersion)
    outputs.dir(output)
    doLast {
        require(moduleVersion.isNotBlank() && moduleVersion != "unspecified") { "no module version" }
        val digest = MessageDigest.getInstance("SHA-256")
        strictPolicy.files.forEachIndexed { i, file ->
            if (i > 0) digest.update(0.toByte())
            digest.update(file.readBytes())
        }
        val policy = digest.digest().joinToString("") { byte -> "%02x".format(byte) }
        val file = output.get().file("org/helex/forge/cda/xsl/strict/build.properties").asFile
        file.parentFile.mkdirs()
        file.writeText("version=$moduleVersion\npolicy=$policy\n")
    }
}
sourceSets.main { resources.srcDir(strictBuildInfo) }
