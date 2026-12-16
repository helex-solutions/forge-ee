// forge-ig-gen — the generator for the ixe Implementation Guide's logical models
// (forge-ig/). Maintainer-only: it writes Java sources into forge-ee (formerly into
// forge-xroad-kirst, forge-xroad-rets and forge-exchange), which are committed to Git.
// Each layer writes only its own package, so the four share one source root.
//
//   ./gradlew :forge-ig-gen:generateWireRecords      -> forge-ee/src/main/java (org.helex.forge.xroad.kirst)
//   ./gradlew :forge-ig-gen:generateRetsWireRecords  -> forge-ee/src/main/java (org.helex.forge.xroad.rets)
//   ./gradlew :forge-ig-gen:generateExchangeModels   -> forge-ee/src/main/java (org.helex.forge.exchange)
//   ./gradlew :forge-ig-gen:generateMessageModels    -> forge-ee/src/main/java (org.helex.forge.exchange.message)
//   ./gradlew spotlessApply                          <- ALWAYS, and as its OWN invocation
//
// That last step is not optional and not cosmetic. The emitter writes source the way it
// is easiest to emit -- one line per annotation array, and an `import` for every type it
// mentions, including namespace holders a given file turns out not to reference. Spotless
// re-wraps the arrays and strips the unused imports. So the committed files are the
// FORMATTED output, and `git diff` taken between generating and formatting reports every
// generated file as changed. That diff is the formatter's, not a drift: run spotlessApply
// and it goes to zero. Do not read a pre-format diff as evidence that the committed
// records are stale, and do not commit raw emitter output.
//
// Keep that last line a separate invocation. No task dependency orders spotlessApply after
// the generate tasks, and org.gradle.parallel=true, so one combined invocation can format
// before the emitter writes -- leaving raw output on disk and a spotlessCheck failure that
// reads like the committed records are unformatted.
//
// Why a module of its own rather than a generateModels task inside each target, the
// way :forge-wearable does it:
//
//   * :forge-gen is the same shape already — a standalone generator module whose task
//     writes forge-core/src/main/java — so cross-module generation is the repo's
//     dominant pattern, not a deviation.
//   * No published model jar gains a generator dependency. That matters most for
//     :forge-ee, whose exchange models a clinical module (cdr) consumes; forge-wearable's own
//     build file notes that its generator dep sits on the published runtime classpath
//     only because nothing fences it out.
//   * Every layer of one IG is configured in one file, so the URL split between the
//     layers (kirst, rets, incapacity-, message/) and the routing table that reconciles generated types with hand-written
//     ones are visible together instead of in two modules.

plugins {
    application
}

application {
    mainClass.set("org.helex.forge.ig.gen.IgModelGenerator")
}

tasks.named<JavaExec>("run") {
    workingDir = rootProject.projectDir
}

dependencies {
    implementation("org.helex.forge:forge-model-gen:${property("forgeCoreVersion")}")
}

/** Shared wiring for the layer tasks: same main, same IG, different layer. */
fun registerLayerTask(
    name: String,
    layer: String,
    models: String,
    target: String,
    what: String,
    packages: String? = null,
) = tasks.register<JavaExec>(name) {
    group = "build"
    description = what
    classpath = sourceSets["main"].runtimeClasspath
    mainClass.set("org.helex.forge.ig.gen.IgModelGenerator")
    workingDir = rootProject.projectDir

    // The IG's compiled StructureDefinitions, mirrored into one directory per layer
    // by :compileConformance. Pointing each run at only its own layer keeps the
    // emitter's "logical SD whose url did not match" report empty, so a real typo in
    // a canonical shows up instead of hiding among the other layers' models.
    val input =
        rootProject.layout.projectDirectory
            .dir("forge-ig/generated/$models")
            .asFile.absolutePath
    val output =
        rootProject.layout.projectDirectory
            .dir("$target/src/main/java")
            .asFile.absolutePath

    args("--layer", layer, "--input", input, "--output", output)
    // Only the KIRST layer has families to route and hand-written classes to meet; the
    // generator rejects the flag on the others rather than ignoring it.
    if (packages != null) {
        args(
            "--packages",
            rootProject.layout.projectDirectory
                .file(packages)
                .asFile.absolutePath,
        )
    }
}

registerLayerTask(
    "generateWireRecords",
    "wire",
    "kirst-wire",
    "forge-ee",
    "Generate KIRST wire records from the ixe IG's kirst-* logical models.",
    packages = "forge-ig/wire/kirst/java-packages.txt",
)

registerLayerTask(
    "generateRetsWireRecords",
    "rets-wire",
    "rets-wire",
    "forge-ee",
    "Generate Retseptikeskus wire records from the ixe IG's rets-* logical models.",
)

registerLayerTask(
    "generateExchangeModels",
    "exchange",
    "exchange",
    "forge-ee",
    "Generate registry-neutral exchange payloads from the ixe IG's incapacity-* logical models.",
)

registerLayerTask(
    "generateMessageModels",
    "message",
    "message",
    "forge-ee",
    "Generate the ledger's message models (IXE.17 § The message) from the ixe IG's message/* logical models.",
)
