// forge-ee — everything of Forge that is Estonian, as one jar on top of the country-neutral
// forge-core. One module and one jar, so a consumer takes on Estonia with one coordinate
// (org.helex.forge:forge-ee) and forge-core itself names no national IG. What it holds, each part
// in the Java package it had as a module of its own (only the Maven coordinates changed):
//
//   org.helex.forge.ee, .ee.extension  the Estonian base and MPI IG extensions and profile URLs.
//                                      EeBootstrap registers them through forge-core's
//                                      ForgeBootstrapContribution service, so adding this jar to a
//                                      classpath is all a consumer does.
//   org.helex.forge.cda                the national CDA (was forge-cda); docs in README.md here.
//   org.helex.forge.exchange           the TIS exchange models from the ixe IG (was forge-exchange).
//   org.helex.forge.xroad.kirst, .rets, .tam, .rr, .ravimiregister
//                                      the registry X-Road clients and wire models (were the five
//                                      forge-xroad-* registry modules). The generic X-Road client
//                                      stays in :forge-xroad, which this module depends on.
//
// The national display stylesheets are NOT here: they are ~60 MB and only a consumer that shows
// documents needs them, so they stay a separate optional jar, :forge-ee-xsl.
//
// ---------------------------------------------------------------------------------------------
// The CDA part (was forge-cda/build.gradle.kts)
// ---------------------------------------------------------------------------------------------
//
// HL7 v3 CDA R2 (POCD_MT000040) and the national extension classes, generated at build time from
// the vendored national schema set, plus the Bundle -> CDA mapping SPI.
//
// The schemas live in src/main/resources/org/helex/forge/cda/schema (provenance in README.md) and
// ship in the jar, so a consumer validates against exactly the schema the classes were generated
// from. The generated sources are build output (build/generated/sources/xjc) and never committed:
// regenerating from the same schemas is deterministic, and a checked-in copy could only ever drift
// from them.
//
// Why JAXB and not the Jackson XML records of forge-xroad: CDA is ~400 schema types with
// mixed content (the StrucDoc narrative, every ED/ST/AD/PN), xsi:type substitution on the
// ANY-typed values (observation/value is CD, PQ, IVL_PQ, ED, ...) and an xs:any extension
// point per national element. Jackson's XML module models none of the three, and the
// hand-written-record route is not viable at this size. xjc is a build-time tool only; the
// runtime dependency is the Jakarta XML Binding API + its reference implementation.
//
// ---------------------------------------------------------------------------------------------
// The exchange models (was forge-exchange/build.gradle.kts)
// ---------------------------------------------------------------------------------------------
//
// Registry-neutral exchange payloads generated from the ixe IG's logical models: the exchange
// layer (org.helex.forge.exchange.incapacity) and the ledger's message models, one sub-package per
// family (birth, blood, certificate, document, donation, food, notice, referral, registration,
// registry, restraint, waitlist). Hand-written beside them: ExchangeResource (their base, so a
// model travels as an entry of a FHIR message Bundle), ExchangeResourceTypes and IxeMessage (that
// Bundle, composed and read).
//
// These are the records that cross RabbitMQ between a business module and ixe, so they carry
// English field names and no X-Road or registry vocabulary. The registry-shaped counterpart is
// org.helex.forge.xroad.kirst, generated from the same IG.
//
// Both exist because architecture/events/06 requires an event payload to be "a typed record whose
// fields are Forge Element subclasses and/or Reference — never Map<String, Object>", and today's
// cdr<->ixe seam is an untyped Map.
//
// ---------------------------------------------------------------------------------------------
// The registry X-Road wire records (were the forge-xroad-* registry modules)
// ---------------------------------------------------------------------------------------------
//
//   xroad.kirst          the health insurance fund's KIRST service (RTA raviarve first, per
//                        IXE.11). Most records are generated from the ixe IG; the emitter keeps the
//                        hand-written ones (no @Generated marker).
//   xroad.rets           the Retseptikeskus (digiretsept) service, generated from its own WSDL.
//   xroad.tam            Terviseamet's TAM/TVI services, hand-authored.
//   xroad.rr             the Population Register (Rahvastikuregister, RR) guardianship/custody
//                        query (IXE.07), hand-authored. The exact RR service code and element names
//                        are pending confirmation with the national health IT centre (per the
//                        IXE.07 spec); the records follow RR's established conventions (request
//                        wrapper, http://rr.x-road.eu/producer namespace, c/d/i field-name
//                        prefixes) and the service code is overridable per deployment. Confirm
//                        against the published WSDL before going live.
//   xroad.ravimiregister the Medicines Register (Ravimiamet) service
//                        EE/GOV/70003477/ravimiregister, the MEDS catalogue sync source.
//
// All are schema-faithful records bound to the SOAP body through forge-xroad's shared XmlMapper;
// mapping them to FHIR is the consumer's job (the ixe adapter), never here.
//
// ---------------------------------------------------------------------------------------------
// Generated sources
// ---------------------------------------------------------------------------------------------
//
// The exchange models and the KIRST / rets wire records are committed, per Forge's convention.
// Regenerate with
//   ./gradlew :forge-ig-gen:generateWireRecords :forge-ig-gen:generateRetsWireRecords \
//             :forge-ig-gen:generateExchangeModels :forge-ig-gen:generateMessageModels
//   ./gradlew spotlessApply      <- as its own invocation (see forge-ig-gen/build.gradle.kts)
// The generator lives in :forge-ig-gen, deliberately not here, so that nothing on a consumer's
// runtime classpath pulls in javapoet or the emitter. The CDA classes are NOT committed: xjc
// generates them on every build (below).

val xjc by configurations.creating

dependencies {
    // Generated models extend forge-core's Element, the CDA SPI maps a forge-core Bundle, and
    // EeBootstrap registers into forge-core's registry. `api` so consumers get the base types
    // transitively.
    api("org.helex.forge:forge-core:${property("forgeCoreVersion")}")
    // The transport jar of every registry client here: XML mapper + annotations, and the wire-*
    // extension conformance the generated wire models cite.
    api(project(":forge-xroad"))
    api(libs.jakarta.xml.bind.api)
    // `implementation`, not `runtimeOnly`: CdaXml sets the reference implementation's namespace
    // prefix mapper so the output carries the prefixes the national documents use.
    implementation(libs.jaxb.runtime)

    xjc(libs.jaxb.xjc)
    xjc(libs.jaxb.runtime)

    testImplementation(libs.saxon.he)
    testImplementation(libs.schxslt2)
}

val schemaDir = layout.projectDirectory.dir("src/main/resources/org/helex/forge/cda/schema")
val xjcInput = layout.buildDirectory.dir("xjc/input")
val xjcOutput = layout.buildDirectory.dir("generated/sources/xjc/java/main")

// The published samples put the national `ext:specimen` (the specimen of a lab or pathology
// result) inside `procedure` and `observation`, at the position of the CDA `specimen` element —
// two places where the published POCD_MT000040_EE01.xsd has no extension point, so a document
// that carries it cannot be read whole. The BINDING copy of that schema gets the national
// authority's own extension point there, exactly as it declares the other five:
// <xs:any namespace="urn:hl7-EE-DL-Ext:v1" minOccurs="0" maxOccurs="unbounded"/>.
// The vendored file itself stays verbatim (it is what ships in the jar and what CdaXml.schema()
// validates against); the build fails if the anchor is no longer where it was.
val specimenExtensionPoint =
    "<xs:any namespace=\"urn:hl7-EE-DL-Ext:v1\" minOccurs=\"0\" maxOccurs=\"unbounded\"/>\n\t\t\t"
val specimenExtensionTypes = listOf("POCD_MT000040.Observation", "POCD_MT000040.Procedure")

val stageCdaSchemas by tasks.registering(Sync::class) {
    description = "Stage the schemas and bindings xjc reads, with the specimen extension points added."
    from(schemaDir) { into("schema") }
    from("src/main/jaxb")
    into(xjcInput)
    val types = specimenExtensionTypes
    val point = specimenExtensionPoint
    doLast {
        val pocd =
            xjcInput
                .get()
                .file("schema/HL7-ORG-V3-2005-NORMATIVE-EE-DL-Ext-V1/infrastructure/cda/POCD_MT000040_EE01.xsd")
                .asFile
        var xsd = pocd.readText()
        for (type in types) {
            val start = xsd.indexOf("<xs:complexType name=\"$type\">")
            val end = xsd.indexOf("</xs:complexType>", start)
            val anchor = xsd.indexOf("<xs:element name=\"specimen\"", start)
            check(start >= 0 && anchor in start..end) { "no specimen element in $type of $pocd" }
            xsd = xsd.substring(0, anchor) + point + xsd.substring(anchor)
        }
        pocd.writeText(xsd)
    }
}

val generateCdaClasses by tasks.registering(JavaExec::class) {
    group = "build"
    description = "Generate the CDA R2 + national extension classes from the vendored schemas (xjc)."
    dependsOn(stageCdaSchemas)
    classpath = xjc
    mainClass.set("com.sun.tools.xjc.XJCFacade")
    inputs.dir(xjcInput)
    outputs.dir(xjcOutput)
    // Same JDK as the compile, so the run does not depend on whichever java launched Gradle.
    javaLauncher.set(javaToolchains.launcherFor { languageVersion.set(JavaLanguageVersion.of(25)) })
    doFirst {
        val out = xjcOutput.get().asFile
        out.deleteRecursively()
        out.mkdirs()
    }
    // The extension schema also <xs:import>s the chameleon datatypes.xsd WITHOUT a namespace, so
    // xjc emits a third, no-namespace copy of every datatype into the default package `generated`.
    // Nothing references it (the extension types resolve to their urn:hl7-EE-DL-Ext:v1 copies) and
    // the JAXB context is built from the two ObjectFactories only, so it is dropped rather than
    // shipped as ~800 dead classes. If anything ever did reference it, compileJava would fail.
    doLast {
        xjcOutput
            .get()
            .dir("generated")
            .asFile
            .deleteRecursively()
    }
    argumentProviders.add(
        CommandLineArgumentProvider {
            val input = xjcInput.get()
            listOf(
                "-quiet",
                "-no-header", // no timestamp: identical schemas give identical sources
                "-encoding",
                "UTF-8",
                "-d",
                xjcOutput.get().asFile.absolutePath,
                "-b",
                input.file("cda.xjb").asFile.absolutePath,
                input
                    .file(
                        "schema/HL7-ORG-V3-2005-NORMATIVE-EE-DL-Ext-V1/infrastructure/cda/CDA_EE01.xsd",
                    ).asFile.absolutePath,
                input
                    .file(
                        "schema/HL7-ORG-V3-2006-NORMATIVE-EE-DL-Ext-V1/processable/multicacheschemas/POCD_MT000040_EE01_Extension.xsd",
                    ).asFile.absolutePath,
            )
        },
    )
}

// The HL7 V3 messages that carry a national document over the wire — RCMR_IN000006UV01 (status
// change with content), RCMR_IN000005UV01 (without content) and the MCCI_IN000002UV01
// acknowledgement — come from the 2006 NORMATIVE schema set: the same urn:hl7-org:v3 namespace as
// the document, but another release of the datatypes. One xjc run cannot bind one namespace to two
// packages, so the messages get a run, a package (org.helex.forge.cda.message) and a JAXB context
// (CdaMessages) of their own; the document travels inside them base64-encoded, never as nested XML.
val xjcMessageOutput = layout.buildDirectory.dir("generated/sources/xjc-message/java/main")

val generateCdaMessageClasses by tasks.registering(JavaExec::class) {
    group = "build"
    description = "Generate the HL7 V3 message classes (RCMR_IN000006UV01, RCMR_IN000005UV01, MCCI_IN000002UV01) (xjc)."
    dependsOn(stageCdaSchemas)
    classpath = xjc
    mainClass.set("com.sun.tools.xjc.XJCFacade")
    inputs.dir(xjcInput)
    outputs.dir(xjcMessageOutput)
    javaLauncher.set(javaToolchains.launcherFor { languageVersion.set(JavaLanguageVersion.of(25)) })
    doFirst {
        val out = xjcMessageOutput.get().asFile
        out.deleteRecursively()
        out.mkdirs()
    }
    argumentProviders.add(
        CommandLineArgumentProvider {
            val input = xjcInput.get()
            val messages = "schema/HL7-ORG-V3-2006-NORMATIVE/processable/multicacheschemas"
            listOf(
                "-quiet",
                "-no-header",
                "-encoding",
                "UTF-8",
                "-d",
                xjcMessageOutput.get().asFile.absolutePath,
                "-b",
                input.file("message.xjb").asFile.absolutePath,
            ) +
                listOf("RCMR_IN000006UV01", "RCMR_IN000005UV01", "MCCI_IN000002UV01").map {
                    input.file("$messages/$it.xsd").asFile.absolutePath
                }
        },
    )
}

// The document QUERIES of digilugu/hl7 — RCMR_IN000029UV01 / RCMR_IN000030UV01 (document list and answer),
// RCMR_IN000031UV01 / RCMR_IN000032UV01 (one document, the immunisation passport, and answer) — come from the
// 2007-09 schema set with its national extension: the same namespaces again, a third release of the datatypes,
// so a run, packages (org.helex.forge.cda.query, .query.ext) and a JAXB context (CdaQueries) of their own.
val xjcQueryOutput = layout.buildDirectory.dir("generated/sources/xjc-query/java/main")

val generateCdaQueryClasses by tasks.registering(JavaExec::class) {
    group = "build"
    description = "Generate the HL7 V3 2007-09 document query classes (RCMR_IN000029UV01 .. RCMR_IN000032UV01) (xjc)."
    dependsOn(stageCdaSchemas)
    classpath = xjc
    mainClass.set("com.sun.tools.xjc.XJCFacade")
    inputs.dir(xjcInput)
    outputs.dir(xjcQueryOutput)
    javaLauncher.set(javaToolchains.launcherFor { languageVersion.set(JavaLanguageVersion.of(25)) })
    doFirst {
        val out = xjcQueryOutput.get().asFile
        out.deleteRecursively()
        out.mkdirs()
    }
    // As for the document: a no-namespace copy of the chameleon datatypes lands in `generated`; nothing uses it.
    doLast {
        xjcQueryOutput
            .get()
            .dir("generated")
            .asFile
            .deleteRecursively()
    }
    argumentProviders.add(
        CommandLineArgumentProvider {
            val input = xjcInput.get()
            val base = "schema/HL7-ORG-V3-2007-09/processable/multicacheschemas"
            val ext = "schema/HL7-ORG-V3-2007-09-EE-DL-Ext-V1/processable/multicacheschemas"
            val interactions =
                listOf("RCMR_IN000029UV01", "RCMR_IN000030UV01", "RCMR_IN000031UV01", "RCMR_IN000032UV01")
            // The base interactions are named too: an extension schema xs:imports urn:hl7-org:v3 several times
            // (datatypes, voc, the base interaction) and a schema parser honours only the first import per namespace.
            listOf(
                "-quiet",
                "-no-header",
                "-encoding",
                "UTF-8",
                "-d",
                xjcQueryOutput.get().asFile.absolutePath,
                "-b",
                input.file("query.xjb").asFile.absolutePath,
            ) +
                interactions.map { input.file("$base/$it.xsd").asFile.absolutePath } +
                interactions.map { input.file("$ext/${it}_Extension.xsd").asFile.absolutePath }
        },
    )
}

sourceSets.named("main") {
    java.srcDir(generateCdaClasses.map { xjcOutput.get() })
    java.srcDir(generateCdaMessageClasses.map { xjcMessageOutput.get() })
    java.srcDir(generateCdaQueryClasses.map { xjcQueryOutput.get() })
}

tasks.named<Jar>("sourcesJar") {
    dependsOn(generateCdaClasses, generateCdaMessageClasses, generateCdaQueryClasses)
}
