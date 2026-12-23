import java.security.MessageDigest
import java.util.Base64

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

// strict/teeth.xsl, the pictures of the teeth on the dental pages (HTML policy rule 7). The published stylesheets keep
// them as base64 in a script. They are read as text and are not kept in the repository a second time; every one must be
// in strict-policy/teeth.tsv with its SHA-256. The catalogue pins the bytes written here, so the text must stay the one
// that module() in scripts/cda/make-teeth.py gives.
val strictTeeth by tasks.registering {
    val sheets =
        listOf("hambakaart", "hambastaatus").flatMap { page ->
            listOf(
                "5.1",
                "6.0",
                "7.0",
                "8.0",
                "9.0",
            ).map { file("src/main/resources/org/helex/forge/cda/xsl/$it/$page.xsl") }
        }
    val manifest = file("strict-policy/teeth.tsv")
    val output = layout.buildDirectory.dir("generated/strict-teeth")
    inputs.files(sheets, manifest).withPathSensitivity(PathSensitivity.RELATIVE)
    outputs.dir(output)
    doLast {
        // The class of the place, then the kind and the SHA-256 of its picture, in the order of the list.
        val pinned =
            manifest
                .readLines()
                .filter { it.isNotBlank() && !it.startsWith("#") }
                .map { it.split("\t") }
                .associate { (name, kind, digest) -> name to (kind to digest) }
        val line =
            Regex(
                """\$\('\.((?:active-)?tooth-image-(?:l?[1-8][1-8]|full))'\)\.attr\('src'\s*,\s*""" +
                    """'data:image/(jpg|jpeg|png);base64,([A-Za-z0-9+/=\s]+)'\)""",
            )
        val pictures = mutableMapOf<String, String>()
        for (sheet in sheets) {
            val text = sheet.readText()
            val found = line.findAll(text).toList()
            check(found.size == Regex("""\.attr\('src'""").findAll(text).count()) { "$sheet: a picture is not read" }
            // An additional tooth (l before its number) has the picture of the tooth itself. It is counted apart, so that
            // the line of one cannot stand in for a missing line of the other.
            val (additional, own) = found.map { it.groupValues[1] }.partition { "image-l" in it }
            check(own.toSet() == pinned.keys) { "$sheet: other places than in $manifest" }
            check(additional.map { it.replace("image-l", "image-") }.toSet() == own.toSet() - "tooth-image-full") {
                "$sheet: the pictures of additional teeth are not complete"
            }
            for (match in found) {
                val (written, type, base64) = match.destructured
                val name = written.replace("image-l", "image-")
                val data = base64.replace(Regex("\\s"), "")
                val bytes = Base64.getDecoder().decode(data)
                val digest =
                    MessageDigest.getInstance("SHA-256").digest(bytes).joinToString("") { byte -> "%02x".format(byte) }
                val kind = if (type == "jpg") "jpeg" else type
                check(pinned[name] == kind to digest) { "$sheet: $written is not the picture in $manifest" }
                pictures[digest] = "data:image/$kind;base64,$data"
            }
        }
        val digests = pinned.values.map { it.second }.distinct()
        val module =
            buildString {
                append(
                    """
                    |<?xml version="1.0" encoding="UTF-8"?>
                    |<!--
                    |  Written by the build (task strictTeeth). The pictures of the teeth, as the ten published dental stylesheets have
                    |  them in their script, by the class of the place: active is a tooth with something recorded (blue), the others are
                    |  grey. Before each picture stands the SHA-256 of its bytes (HTML policy rule 7).
                    |-->
                    |<xsl:stylesheet version="3.0"
                    |    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                    |    xmlns:xs="http://www.w3.org/2001/XMLSchema"
                    |    xmlns:fd="urn:forge-strict:dental"
                    |    exclude-result-prefixes="#all">
                    |
                    """.trimMargin(),
                )
                digests.forEachIndexed { i, digest ->
                    append("  <!-- $digest -->\n  <xsl:variable name=\"fd:p${i + 1}\" as=\"xs:string\" ")
                    append("select=\"'${pictures[digest]}'\"/>\n")
                }
                append("  <xsl:variable name=\"fd:pictures\" as=\"map(xs:string, xs:string)\" select=\"map{\n")
                append(
                    pinned.entries.joinToString(
                        ",\n",
                    ) { "      '${it.key}': \$fd:p${digests.indexOf(it.value.second) + 1}" },
                )
                append("}\"/>\n</xsl:stylesheet>\n")
            }
        val file = output.get().file("org/helex/forge/cda/xsl/strict/teeth.xsl").asFile
        file.parentFile.mkdirs()
        file.writeText(module)
    }
}
sourceSets.main { resources.srcDir(strictTeeth) }
