plugins {
    id("com.diffplug.spotless") version "8.12.0"
    // Gives the root project the `javaToolchains` service without applying the
    // `java` plugin to it. `aggregateJavadoc` below needs to pick the JDK 25
    // javadoc tool explicitly: the root project has no toolchain of its own, so
    // without this the task would silently run whichever javadoc the Gradle
    // daemon happens to be started with.
    id("jvm-toolchains")
}

/**
 * Reads an environment variable, treating a blank value as absent.
 *
 * GitHub Actions materialises an unavailable secret as an EMPTY STRING, not as
 * an unset variable: `env: FOO: ${'$'}{{ secrets.MISSING }}` yields
 * `System.getenv("FOO") == ""`. A plain `getenv(a) ?: getenv(b)` chain
 * therefore never falls through — it authenticates with an empty password and
 * the publish dies on an opaque `401 Unauthorized` from GitHub Packages.
 */
fun envOrNull(name: String): String? = System.getenv(name)?.takeIf { it.isNotBlank() }

allprojects {
    group = "org.helex.forge"
    // version is inherited from gradle.properties — see the `version=` line
    // there. Override with `-Pversion=<x>` on the CLI.

    repositories {
        // Opt-in only (-PuseMavenLocal=true): ~/.m2 is unverified local state, and as the first
        // repository it would silently shadow Maven Central for every coordinate. Even when enabled
        // it serves only Forge's own snapshots (`./gradlew publishToMavenLocal`).
        if (providers.gradleProperty("useMavenLocal").orNull == "true") {
            mavenLocal {
                content { includeGroup("org.helex.forge") }
            }
        }
        mavenCentral()
        // The country-neutral Forge modules (forge-model, forge-core, forge-model-gen), published from
        // helex-solutions/forge. GitHub Packages refuses anonymous reads even of public packages, so a
        // build needs a token with read:packages: ORG_REPO_TOKEN in CI (the job's GITHUB_TOKEN reads
        // only this repository's own packages), else GITHUB_TOKEN, else gpr.user/gpr.key in
        // ~/.gradle/gradle.properties.
        maven {
            name = "ForgePackages"
            url = uri("https://maven.pkg.github.com/helex-solutions/forge")
            credentials {
                username = envOrNull("GITHUB_ACTOR") ?: providers.gradleProperty("gpr.user").orNull
                password = envOrNull("ORG_REPO_TOKEN")
                    ?: envOrNull("GITHUB_TOKEN")
                    ?: providers.gradleProperty("gpr.key").orNull
            }
            content { includeGroup("org.helex.forge") }
        }
    }
}

spotless {
    java {
        target("forge-*/src/**/*.java")
        // MUST equal `palantir-java-format` in gradle/libs.versions.toml: the byte-identity
        // tests format regenerated sources in-process with the catalog's version and compare
        // them with the committed files this step formatted. Moving it reformats the tree
        // (`./gradlew spotlessApply`, committed on its own). 2.71.0 was the first release
        // that runs on JDK 25 (javac's Log$DeferredDiagnosticHandler.getDiagnostics() went
        // from Queue to List); 2.103.0 also drops the Jackson 2.19 / Guava 33.4 it brought.
        palantirJavaFormat("2.103.0")
        // No removeUnusedImports(): the palantir step already drops unused imports and orders the
        // rest, and that step's default engine, google-java-format (2.0.0, the latest), pins
        // Guava 33.6.0, which has a HIGH advisory (GHSA-xxph-c9ww-hj94) the CVE gate fails on.
        trimTrailingWhitespace()
        endWithNewline()
    }
    kotlinGradle {
        target("**/*.gradle.kts")
        // A plain string, so Dependabot does not see it: bump by hand.
        ktlint("1.8.0")
    }
}

subprojects {
    // Only apply Java conventions to projects that have a build file of their own
    if (file("$projectDir/build.gradle.kts").exists()) {
        apply(plugin = "java-library")
        apply(plugin = "maven-publish")

        extensions.configure<JavaPluginExtension> {
            toolchain {
                languageVersion.set(JavaLanguageVersion.of(25))
            }
            withSourcesJar()
            // No withJavadocJar(). Measured 2026-09-04 at 0.22.0: the javadoc jar is
            // 4-8 MB per module against a 10-40 KB jar (forge-core 7.79 MB vs 1.20 MB;
            // the smallest 10 KB), so across ten modules and 23 versions it
            // was ~1.4 GB of metered GitHub Packages storage — against an org-wide
            // allowance of 2 GB shared with other repositories. Nothing consumed it:
            // javadoc reached a consumer only as a jar attached to a coordinate, and
            // there was no browsable HTML anywhere. Sources stay — they are 10-640 KB
            // and IDEs actually use them. Browsable API docs belong on a site: see
            // the `aggregateJavadoc` / `javadocIndex` tasks below.
        }

        val libs =
            rootProject.extensions
                .getByType<VersionCatalogsExtension>()
                .named("libs")

        dependencies {
            "compileOnly"(libs.findLibrary("lombok").get())
            "annotationProcessor"(libs.findLibrary("lombok").get())
            "testCompileOnly"(libs.findLibrary("lombok").get())
            "testAnnotationProcessor"(libs.findLibrary("lombok").get())

            // The BOM is what supplies junit-platform-launcher's version. Without it the
            // launcher resolves to a blank version and every `test` task dies at dependency
            // resolution with "Could not find org.junit.platform:junit-platform-launcher:".
            "testImplementation"(platform(libs.findLibrary("junit-bom").get()))
            "testImplementation"(libs.findLibrary("junit-jupiter").get())
            "testImplementation"(libs.findLibrary("assertj-core").get())
            "testRuntimeOnly"("org.junit.platform:junit-platform-launcher")
        }

        tasks.withType<Test> {
            useJUnitPlatform()
        }

        // Every jar (main and sources) carries the licence and the third-party notices: the HL7
        // schema licence asks binary redistributions to reproduce its notice (see NOTICE).
        tasks.withType<Jar> {
            metaInf {
                from(rootProject.file("LICENSE"))
                from(rootProject.file("NOTICE"))
            }
        }

        tasks.withType<JavaCompile> {
            options.encoding = "UTF-8"
            options.compilerArgs.add("-parameters")
        }

        tasks.withType<Javadoc> {
            (options as StandardJavadocDocletOptions).addStringOption("Xdoclint:none", "-quiet")
        }

        extensions.configure<PublishingExtension> {
            publications {
                create<MavenPublication>("maven") {
                    from(components["java"])
                    pom {
                        name.set(project.name)
                        description.set("Forge — HelexEMR FHIR model library (${project.name})")
                        url.set("https://github.com/helex-solutions/forge")
                        licenses {
                            license {
                                name.set("Apache-2.0")
                                url.set("https://www.apache.org/licenses/LICENSE-2.0.txt")
                            }
                        }
                        developers {
                            developer {
                                name.set("Helex Solutions")
                                organization.set("Helex Solutions")
                                organizationUrl.set("https://github.com/helex-solutions")
                            }
                        }
                        scm {
                            url.set("https://github.com/helex-solutions/forge")
                            connection.set("scm:git:https://github.com/helex-solutions/forge.git")
                        }
                    }
                }
            }
            repositories {
                maven {
                    name = "GitHubPackages"
                    url = uri("https://maven.pkg.github.com/helex-solutions/forge-ee")
                    credentials {
                        username = envOrNull("GITHUB_ACTOR")
                            ?: providers.gradleProperty("gpr.user").orNull
                        password = envOrNull("GITHUB_TOKEN")
                            ?: providers.gradleProperty("gpr.key").orNull
                    }
                }
            }
        }
    }
}

// ---------------------------------------------------------------------------
// Aggregate Javadoc
// ---------------------------------------------------------------------------
// `./gradlew aggregateJavadoc` -> build/docs/javadoc, one tree over every
// published module.
//
// This is the "browsable API docs belong on a site" half of the change that
// stopped publishing per-module javadoc jars: the jars were ~1.4 GB of
// metered Packages storage that nothing consumed. The site that consumes this
// tree is docs.helex.org/forge, whose deploy stages it into the mdbook
// project's `public/javadoc/`.
//
// ONE task over the union of the source sets, not ten per-module tasks stitched
// together with `-link`. It is the difference between `ForgeValidator`
// linking to `org.helex.forge.resource.Patient` and rendering it as bare text:
// cross-module references only resolve when the classes are documented in the
// same javadoc run. It also yields one index and one search box instead of ten.
//
// Lombok-generated members (getters, builders) are absent by design. Javadoc
// runs no annotation processors, and delombok would mean a second source
// pipeline to keep honest. So a doc comment must not `{@link}` a generated
// accessor (`ReferenceRange#getSource()`) — javadoc reports `reference not
// found` and renders it as bare text anyway. Name the property with `{@code}`
// instead; the build is at zero javadoc warnings, so a new one is a mistake to
// fix rather than noise. The annotations themselves resolve, because lombok is
// on the classpath below.
val javadocModules = subprojects.filter { file("${it.projectDir}/build.gradle.kts").exists() }

// Javadoc needs the modules' dependencies on its classpath, and it has to get
// them through a configuration the ROOT project owns. Reading each module's own
// `sourceSets["main"].compileClasspath` from here looks equivalent and is the
// obvious first attempt, but Gradle 9 refuses it at execution time —
// "Resolution of the configuration ':forge-xroad:compileClasspath' was
// attempted without an exclusive lock" — because a task in one project may not
// resolve another project's configuration.
//
// Lombok has to be named explicitly. The project dependencies below carry the
// api/implementation graph, but lombok is `compileOnly` in every module and so
// is absent from it — and without it javadoc dies on `package lombok does not
// exist` while parsing the annotations, an ordinary javac error that
// `-Xdoclint:none` does not suppress.
val aggregateJavadocClasspath by configurations.creating {
    isCanBeConsumed = false
    isCanBeResolved = true
}

dependencies {
    javadocModules.forEach { aggregateJavadocClasspath(project(it.path)) }
    aggregateJavadocClasspath(libs.lombok)
}

// Package groups, shared by the Javadoc overview page and the Markdown index
// below so the two never drift apart. The patterns do not overlap:
// `org.helex.forge.gen*` does not match `org.helex.forge.wearable.gen`, which
// the wearable pattern claims — first match wins, in this order.
val packageGroups =
    listOf(
        // forge-model (datatype, validation), forge-core (resource, the extension base
        // classes and extension.helex, registry, validator) and forge-hl7-extensions (extension.hl7).
        "FHIR model" to
            listOf(
                "org.helex.forge.datatype*",
                "org.helex.forge.resource*",
                "org.helex.forge.extension*",
                "org.helex.forge.registry*",
                "org.helex.forge.validation*",
                "org.helex.forge.validator*",
            ),
        // jackson is forge-core's, util forge-model's.
        "Serialization and utilities" to listOf("org.helex.forge.jackson*", "org.helex.forge.util*"),
        "Wearables" to listOf("org.helex.forge.wearable*"),
        // forge-xroad, the generic client. Named package by package: its registry clients share
        // the org.helex.forge.xroad prefix but ship in forge-ee and are grouped there.
        "X-Road client" to
            listOf(
                "org.helex.forge.xroad",
                "org.helex.forge.xroad.soap*",
                "org.helex.forge.xroad.util*",
                "org.helex.forge.xroad.xml*",
            ),
        // forge-ee and forge-ee-xsl: the EE IG registrations, the national CDA and its stylesheets,
        // the TIS exchange models and the registry X-Road clients.
        "Estonia (forge-ee)" to
            listOf(
                "org.helex.forge.ee*",
                "org.helex.forge.cda*",
                "org.helex.forge.exchange*",
                "org.helex.forge.xroad.kirst*",
                "org.helex.forge.xroad.rets*",
                "org.helex.forge.xroad.tam*",
                "org.helex.forge.xroad.rr*",
                "org.helex.forge.xroad.ravimiregister*",
            ),
        "Code generation" to listOf("org.helex.forge.gen*", "org.helex.forge.modelgen*"),
    )

tasks.register<Javadoc>("aggregateJavadoc") {
    group = "documentation"
    description = "Javadoc for every published module, as one cross-linked tree in build/docs/javadoc."

    // Safe to read here: the `subprojects { }` block above runs during THIS
    // script's evaluation, so `java-library` — and with it `sourceSets` — is
    // already applied to each module by the time this line executes. The
    // source dirs and the classpath are resolved later, at execution, so the
    // modules' own build scripts still get to contribute to them.
    val mainSourceSets =
        javadocModules.map {
            it.extensions.getByType<SourceSetContainer>().getByName("main")
        }
    source(mainSourceSets.map { it.allJava })
    classpath = aggregateJavadocClasspath
    setDestinationDir(
        layout.buildDirectory
            .dir("docs/javadoc")
            .get()
            .asFile,
    )

    javadocTool.set(
        javaToolchains.javadocToolFor {
            languageVersion.set(JavaLanguageVersion.of(25))
        },
    )

    (options as StandardJavadocDocletOptions).apply {
        encoding = "UTF-8"
        charSet = "UTF-8"
        docEncoding = "UTF-8"
        docTitle = "Forge ${project.version}"
        windowTitle = "Forge ${project.version}"

        // Same as the per-module tasks: Forge documents intent, not every
        // parameter, and doclint would fail the build over missing @param tags
        // on 1200+ generated model classes.
        addStringOption("Xdoclint:none", "-quiet")

        // 45 packages in one flat list is a wall. Group them the way the modules
        // are split, so the overview page reads as a table of contents.
        packageGroups.forEach { (heading, patterns) -> group(heading, *patterns.toTypedArray()) }
    }

    // JDK javadoc drops three third-party licence notices into legal/ as
    // MARKDOWN. Nothing in the generated HTML links to them — they are there for
    // compliance — but any site generator pointed at this tree reads them as
    // pages: on the mdbook site they surfaced as six orphan routes and three
    // search hits. Rename them so the tree is publishable as it stands; the
    // licence text still ships, under an extension nothing tries to render.
    doLast {
        destinationDir
            ?.resolve("legal")
            ?.listFiles()
            ?.filter { it.extension == "md" }
            ?.forEach { it.renameTo(it.resolveSibling("${it.nameWithoutExtension}.txt")) }
    }

    // No `links(...)` to the JDK API on purpose. It would make java.lang and
    // java.util types clickable, but javadoc fetches the remote `element-list`
    // on every run — a network round trip inside a docs deploy, and a warning
    // storm when it is unreachable. Add it if the deploy proves to be online
    // anyway.
}

// ---------------------------------------------------------------------------
// Javadoc -> Markdown package index
// ---------------------------------------------------------------------------
// `./gradlew javadocIndex` -> api/, one Markdown page per package, each listing
// that package's types with their summary sentence and linking into the real
// Javadoc.
//
// This is a BRIDGE, not a replacement. The Javadoc tree is published verbatim
// at /forge/javadoc/ and stays the reference — it carries the inherited
// members, the type hierarchies, the use pages and the constant values, none of
// which Markdown would have without reimplementing a doclet. What it does not
// have is a place in the docs site's own search: to a reader on docs.helex.org
// those 1275 classes are invisible, because the site indexes its own 11 pages
// and nothing inside a copied asset tree.
//
// 45 pages is the whole cost of fixing that. Searching "ForgeValidator" on
// the site now lands on the package page, one click from the Javadoc. A page
// per CLASS would be ~1300 — the scale at which the EMR site needs an 8 GB heap
// to build and ships a 29 MB search index — for a reference that already
// exists, rendered better, next door.
//
// The source is the Javadoc's own package-summary.html. Parsing generated HTML
// with regexes is normally a poor idea; here the generator is javac's doclet,
// the markup is stable for a given JDK, and the alternative is a second pass
// over 1275 source files that would disagree with the Javadoc the moment it did.
val javadocIndexDir = layout.projectDirectory.dir("api")

fun stripHtml(s: String) =
    s
        .replace(Regex("<[^>]+>"), "")
        .replace("&nbsp;", " ")
        .replace("&lt;", "<")
        .replace("&gt;", ">")
        .replace("&quot;", "\"")
        .replace("&#39;", "'")
        .replace("&amp;", "&")
        .replace(Regex("\\s+"), " ")
        .trim()

// A cell in a Markdown table cannot carry a bare pipe.
fun mdCell(s: String) = stripHtml(s).replace("|", "\\|")

// Links into the Javadoc are RELATIVE and carry an explicit target.
//
// Relative, because this site is served at / by `dev` and at /forge/ in
// deployment: `../javadoc/x` resolves under both, where an absolute path would
// have to know the base. `target`, because the Javadoc is a copied asset with
// no VitePress route — without it the theme hands the click to its SPA router,
// which has no route to find and answers with the 404 page.
fun javadocLink(
    href: String,
    text: String,
) = """<a href="../javadoc/$href" target="_self">$text</a>"""

// `Regex.escape` wraps the pattern in \Q…\E, so the `*` inside it is already
// literal and carries no backslash — matching on "\\*" here finds nothing and
// every package silently falls through to "Other".
// Page file name for a package. NOT the package name: `mdbook serve` resolves an
// extensionless URL by checking `path.extname()` first, and for
// "/api/org.helex.forge.jackson" that reports ".jackson" — so it looks for a file of
// that exact name, never tries the .html, and answers 404. Measured; the page
// builds fine and is unreachable. Dropping the common prefix and the dots also
// makes the URL readable: /api/xroad-tam-tto16.
fun pageSlug(pkg: String) = pkg.removePrefix("org.helex.forge.").replace('.', '-')

fun globToRegex(p: String) = Regex("^" + Regex.escape(p).replace("*", """\E.*\Q""") + "$")

tasks.register("javadocIndex") {
    group = "documentation"
    description = "Markdown package index over the aggregate Javadoc, so class names reach the docs site's search."

    // Referred to by name and by path rather than through a typed TaskProvider:
    // capturing `tasks.named<Javadoc>(...)` in the action crashes the Kotlin DSL
    // code generator. The directory is the one aggregateJavadoc writes.
    dependsOn("aggregateJavadoc")
    val javadocOutput = layout.buildDirectory.dir("docs/javadoc")
    val groups = packageGroups
    inputs.dir(javadocOutput)
    outputs.dir(javadocIndexDir)

    doLast {
        val src = javadocOutput.get().asFile
        val out = javadocIndexDir.asFile
        out.deleteRecursively()
        out.mkdirs()

        val rowRe = Regex("""<a href="([^"]+)"[^>]*title="([^"]*)"[^>]*>([^<]*)</a>""")
        val blockRe = Regex("""<div class="block">(.*?)</div>""", RegexOption.DOT_MATCHES_ALL)
        val descRe =
            Regex(
                """<section class="package-description"[^>]*>\s*<div class="block">(.*?)</div>""",
                RegexOption.DOT_MATCHES_ALL,
            )

        // name to (description, type count), collected while the pages are written
        val summaries = linkedMapOf<String, Pair<String, Int>>()
        var typeTotal = 0

        src.walkTopDown().filter { it.name == "package-summary.html" }.sortedBy { it.path }.forEach { file ->
            val html = file.readText()
            val rel =
                file.parentFile
                    .relativeTo(src)
                    .path
                    .replace(File.separatorChar, '/')
            val name = rel.replace('/', '.')
            val description =
                descRe
                    .find(html)
                    ?.groupValues
                    ?.get(1)
                    ?.let { stripHtml(it) }
                    .orEmpty()

            val body = StringBuilder()
            body.append("# ").append(name).append("\n\n")
            if (description.isNotBlank()) body.append(description).append("\n\n")
            body.append(javadocLink("$rel/package-summary.html", "Full Javadoc for this package")).append(" ↗\n\n")

            // Each row of the class table opens with a col-first cell, so
            // splitting on it keeps every regex anchored inside one row.
            val rows = html.substringAfter("""id="class-summary"""", "").split("""<div class="col-first""").drop(1)
            val types =
                rows
                    .mapNotNull { row ->
                        val m = rowRe.find(row) ?: return@mapNotNull null
                        val (href, title, label) = m.destructured
                        // title reads "class in org.helex.forge.jackson", "interface in …",
                        // "enum class in …", "record class in …", "annotation interface in …".
                        val kind = title.substringBefore(" in ").ifBlank { "class" }
                        val summary =
                            blockRe
                                .find(row)
                                ?.groupValues
                                ?.get(1)
                                ?.let { mdCell(it) }
                                .orEmpty()
                        Triple(
                            stripHtml(label),
                            kind,
                            "| ${javadocLink("$rel/$href", stripHtml(label))} | $kind | $summary |",
                        )
                    }.sortedBy { it.first }

            if (types.isEmpty()) {
                body.append("_No documented types._\n")
            } else {
                body.append("| Type | Kind | Summary |\n|---|---|---|\n")
                types.forEach { body.append(it.third).append("\n") }
            }
            File(out, "${pageSlug(name)}.md").writeText(body.toString())
            summaries[name] = description to types.size
            typeTotal += types.size
        }

        val compiled = groups.map { (h, ps) -> h to ps.map(::globToRegex) }
        val readme = StringBuilder()
        readme.append("# API reference\n\n")
        readme.append(
            "Every package in Forge, with the types it publishes. These pages exist so class names are " +
                "findable from this site's search; each links through to the " +
                javadocLink("index.html", "full Javadoc") + ", which stays the reference.\n\n",
        )
        (groups.map { it.first } + "Other").forEach { heading ->
            val ps =
                summaries.filter { (pkg, _) ->
                    (compiled.firstOrNull { (_, res) -> res.any { it.matches(pkg) } }?.first ?: "Other") == heading
                }
            if (ps.isEmpty()) return@forEach
            readme.append("## ").append(heading).append("\n\n| Package | Types | Summary |\n|---|---|---|\n")
            ps.forEach { (pkg, v) ->
                readme.append("| [$pkg](${pageSlug(pkg)}.md) | ${v.second} | ${v.first.replace("|", "\\|")} |\n")
            }
            readme.append("\n")
        }
        File(out, "README.md").writeText(readme.toString())

        logger.lifecycle("javadocIndex: ${summaries.size} packages, $typeTotal types -> ${out.relativeTo(rootDir)}")
    }
}

// --------------------------------------------------------------------------
// forge-ig — FHIR Logical Models (FSH) and the SD JSON compiled from them
// --------------------------------------------------------------------------
//
// `forge-ig/` is deliberately NOT a Gradle subproject: it has no build.gradle.kts, so
// the `subprojects` block above gives it neither java-library nor maven-publish, and it
// ships no jar. It holds conformance SOURCE. These two tasks live here, at the root,
// like `aggregateJavadoc` does, because they are cross-cutting rather than one module's.
//
//   • compileConformance — on-demand. Runs SUSHI over forge-ig/, mirrors the compiled
//                          StructureDefinitions into forge-ig/generated/<layer>/ keeping
//                          SUSHI's StructureDefinition-<id>.json filename, ships each
//                          layer as classpath resources in the module that layer's Java
//                          lives in, and writes the .fsh-checksums manifest. Needs SUSHI
//                          (`npm install -g fsh-sushi@3`) and the network on a cold FHIR
//                          package cache, so it is NOT wired into `build`: a developer
//                          without SUSHI can still build the repo.
//   • verifyConformance  — wired into `check`. Recomputes each .fsh's sha256 and compares
//                          it to the manifest, then compares each shipped resource to the
//                          compiled JSON as bytes and checks index.txt lists exactly what
//                          is there. No SUSHI, no network, and no mtimes — mtimes are
//                          meaningless on a CI runner that just cloned. This is the gate
//                          that catches an FSH edited without recompiling.
//
// The filename prefix is load-bearing in both directions: the Java emitter discovers its
// input by StructureDefinition-*.json, and forge-definitions-r5 ships conformance under
// the same convention. Writing a bare id here left this task green and every generator
// run reporting an empty input directory.
//
// Java is emitted from the compiled models by :forge-ig-gen, a separate manual step for
// the same reason forge-gen is: generated sources are committed.
//
//   ./gradlew :forge-ig-gen:generateWireRecords      -> forge-ee (org.helex.forge.xroad.kirst)
//   ./gradlew :forge-ig-gen:generateRetsWireRecords  -> forge-ee (org.helex.forge.xroad.rets)
//   ./gradlew :forge-ig-gen:generateExchangeModels   -> forge-ee (org.helex.forge.exchange)
//   ./gradlew :forge-ig-gen:generateMessageModels    -> forge-ee (org.helex.forge.exchange.message)
//
// The gate is a checksum manifest. A byte-compare of recompiled output was the obvious alternative and is worse:
// it needs SUSHI on every CI runner to check anything at all.
//
// Regenerating the GENERATED wire models (they are not hand-edited — the header in each
// file says so) is a separate, manual step, one command per registry. The KIRST WSDL is
// not vendored here (take it from the X-Road catalogue); the rets WSDL is vendored
// byte-verbatim beside its provenance:
//
//   python3 scripts/generators/gen-xroad-fsh.py \
//     <path to>/kirst.wsdl \
//     forge-ig/wire/kirst/operations.txt forge-ig/input/fsh/kirst-wire \
//     --overrides forge-ig/wire/kirst/overrides.json \
//     --java-packages forge-ig/wire/kirst/java-packages.txt
//
//   python3 scripts/generators/gen-xroad-fsh.py \
//     forge-ig/wire/rets/rets.wsdl \
//     forge-ig/wire/rets/operations.txt forge-ig/input/fsh/rets-wire \
//     --overrides forge-ig/wire/rets/overrides.json \
//     --prefix rets --canonical https://tervisekassa.ee/fhir/rets/StructureDefinition \
//     --request-body keha --response-body keha --response-echo paring
//
//   ./gradlew compileConformance
//
// Then, if the Java records are to follow the models, regenerate and FORMAT them -- the
// emitter's raw output differs from the committed files by Spotless's wrapping and its
// unused-import pruning, so a diff read before formatting shows all 230 generated records
// as changed and means nothing:
//
//   ./gradlew :forge-ig-gen:generateWireRecords :forge-ig-gen:generateRetsWireRecords
//   ./gradlew spotlessApply
//
// Those are TWO INVOCATIONS and must stay two. Nothing declares spotlessApply to run after
// the generators, and this build sets org.gradle.parallel=true, so asking one invocation
// for both lets the formatter run beside the emitter: it formats files the generators then
// overwrite with raw output, and the next spotlessCheck fails on ~237 generated files with
// a diff that looks like the committed records were never formatted at all.

val igDir = file("forge-ig")
val igFshDir = File(igDir, "input/fsh")
val igGenDir = File(igDir, "generated")
val igManifest = File(igGenDir, ".fsh-checksums")

// Where each compiled layer is shipped as classpath conformance, so a consumer stages the models
// from its own dependencies instead of fetching an IG at runtime. Layout and index.txt follow
// forge-definitions-r5, whose consumers already read an index rather than scanning the classpath.
//
// Each layer ships with the module that layer's Java lives in, under that layer's own package
// directory: forge-ee carries the KIRST, rets, exchange and message layers (formerly shipped by
// forge-xroad-kirst, forge-xroad-rets and forge-exchange, at the same classpath paths), so a
// consumer of forge-ee can validate a KIRST body or an exchange payload.
// `wire-common` is the exception that proves the rule: it holds no models, only the
// wire-* extensions every wire layer's models cite, so it ships with :forge-xroad, the
// generic transport jar forge-ee's registry clients depend on. A registry layer that carried
// its own copy would publish a second StructureDefinition under the same id.
val igShipped =
    mapOf(
        "wire-common" to file("forge-xroad/src/main/resources/org/helex/forge/xroad/conformance"),
        "kirst-wire" to file("forge-ee/src/main/resources/org/helex/forge/xroad/kirst/conformance"),
        "rets-wire" to file("forge-ee/src/main/resources/org/helex/forge/xroad/rets/conformance"),
        "exchange" to file("forge-ee/src/main/resources/org/helex/forge/exchange/conformance"),
        "message" to file("forge-ee/src/main/resources/org/helex/forge/exchange/message/conformance"),
    )

/**
 * The compiled JSON of one layer, sorted by filename.
 *
 * A layer ships its StructureDefinitions AND the terminology they bind to. Shipping the
 * models alone would be the more obvious filter and would quietly defeat the bindings: a
 * consumer stages a model whose element is `required` against a value set it cannot
 * resolve, and $validate then cannot check the one thing the binding was added for.
 */
fun igLayerFiles(layer: String): List<File> =
    File(igGenDir, layer)
        .listFiles { f: File ->
            f.extension == "json" &&
                (
                    f.name.startsWith("StructureDefinition-") ||
                        f.name.startsWith("ValueSet-") ||
                        f.name.startsWith("CodeSystem-")
                )
        }?.sortedBy { it.name } ?: emptyList()

fun sha256(f: File): String =
    java.security.MessageDigest
        .getInstance("SHA-256")
        .digest(f.readBytes())
        .joinToString("") { "%02x".format(it) }

// Sorted, recursive, and relative so the manifest is stable across checkouts and OSes.
fun igFshFiles(): List<File> =
    if (!igFshDir.isDirectory) {
        emptyList()
    } else {
        igFshDir
            .walkTopDown()
            .filter { it.isFile && it.extension == "fsh" }
            .sortedBy { it.relativeTo(igFshDir).invariantSeparatorsPath }
            .toList()
    }

tasks.register("compileConformance") {
    group = "conformance"
    description = "Compile forge-ig FSH with SUSHI into forge-ig/generated/ and write the checksum manifest."
    doLast {
        val sources = igFshFiles()
        if (sources.isEmpty()) {
            throw GradleException(
                "compileConformance: no .fsh under ${igFshDir.relativeTo(rootDir)}",
            )
        }

        providers
            .exec {
                commandLine("sushi", "build", ".")
                workingDir = igDir
            }.result
            .get()
            .assertNormalExitValue()

        val out = File(igDir, "fsh-generated/resources")
        val compiled =
            out
                .listFiles { f: File -> f.extension == "json" && f.name.startsWith("StructureDefinition-") }
                ?.sortedBy { it.name } ?: emptyList()
        if (compiled.isEmpty()) throw GradleException("compileConformance: SUSHI wrote no StructureDefinition to $out")

        // Replace the tree rather than merging into it, so a model deleted from the FSH
        // also disappears from generated/ instead of lingering as a stale resource.
        igGenDir.deleteRecursively()
        igGenDir.mkdirs()
        // generated/ mirrors input/fsh/'s subdirectories, so each layer compiles into its own
        // directory. That matters to the Java generators: a run is identified by a URL pattern and
        // reports every logical SD whose url does not match, because a mismatch is usually a typo in
        // a canonical. Point both runs at one flat directory and each reports the other layer's
        // models — 48 or 9 lines of expected noise that a real typo would hide in.
        val byId = compiled.associateBy { it.name.removePrefix("StructureDefinition-").removeSuffix(".json") }
        // Terminology and invariants do not follow one-model-per-file: a layer's code lists
        // compile to many ValueSet/CodeSystem resources out of a single .fsh, and Invariants
        // are not standalone resources at all — they land inside the models that obey them.
        // Such a file is held to its own declared ids instead of to the filename rule below.
        val termResources =
            out
                .listFiles { f: File ->
                    f.extension == "json" &&
                        (f.name.startsWith("ValueSet-") || f.name.startsWith("CodeSystem-"))
                }?.sortedBy { it.name } ?: emptyList()
        val termIds = termResources.map { it.name.substringAfter('-').removeSuffix(".json") }.toSet()
        val declares = Regex("^(ValueSet|CodeSystem|Invariant):\\s*(\\S+)", RegexOption.MULTILINE)

        val orphans = mutableListOf<String>()
        sources.forEach { fsh ->
            val id = fsh.nameWithoutExtension
            val declared = declares.findAll(fsh.readText()).map { it.groupValues[1] to it.groupValues[2] }.toList()
            if (byId[id] == null && declared.isNotEmpty()) {
                // Terminology belongs to the layer whose .fsh declared it, so it ships in that
                // layer's jar beside the models that bind to it.
                val termTarget = File(igGenDir, fsh.parentFile.relativeTo(igFshDir).invariantSeparatorsPath)
                termTarget.mkdirs()
                declared.filter { (kind, _) -> kind != "Invariant" }.forEach { (kind, name) ->
                    termResources
                        .filter { it.name.startsWith("$kind-") && it.readText().contains("\"name\": \"$name\"") }
                        .forEach { it.copyTo(File(termTarget, it.name), overwrite = true) }
                }
                // Every ValueSet/CodeSystem it declares must have compiled. An Invariant has no
                // resource of its own, so its presence is proven by the model that obeys it —
                // which the id rule already covers.
                val missing =
                    declared
                        .filter { (kind, _) -> kind != "Invariant" }
                        .map { (_, name) -> name }
                        .filterNot { name ->
                            termResources.any { r -> r.readText().contains("\"name\": \"$name\"") } ||
                                termIds.any { it.equals(name, ignoreCase = true) }
                        }
                if (missing.isNotEmpty()) {
                    orphans += fsh.relativeTo(igFshDir).invariantSeparatorsPath +
                        " (declared but not compiled: " + missing.joinToString(", ") + ")"
                }
                return@forEach
            }
            val src = byId[id]
            if (src == null) {
                orphans += fsh.relativeTo(igFshDir).invariantSeparatorsPath
                return@forEach
            }
            val target = File(igGenDir, fsh.parentFile.relativeTo(igFshDir).invariantSeparatorsPath)
            target.mkdirs()
            // Keep SUSHI's StructureDefinition-<id>.json filename. The Java emitter discovers
            // its input by exactly that prefix, and forge-definitions-r5 ships conformance under
            // the same convention, so stripping it to a bare id would leave this task green and
            // every generator run reporting an empty input directory.
            src.copyTo(File(target, "StructureDefinition-$id.json"), overwrite = true)
        }
        // A .fsh whose id is not its filename compiles to a resource this task cannot place, and
        // verifyConformance would then report it as missing on every later build. Fail here, where
        // the cause is visible, rather than there.
        if (orphans.isNotEmpty()) {
            throw GradleException(
                "compileConformance: ${orphans.size} .fsh produced no StructureDefinition of the same " +
                    "id — rename the file to match its Id, or the resource to match the file:\n" +
                    orphans.joinToString("\n") { "  $it" },
            )
        }

        igManifest.writeText(
            buildString {
                appendLine("# sha256 of every forge-ig .fsh at the last compileConformance run.")
                appendLine("# verifyConformance fails when a source no longer matches. Do not hand-edit.")
                sources.forEach { appendLine("${sha256(it)}  ${it.relativeTo(igFshDir).invariantSeparatorsPath}") }
            },
        )
        // Ship each layer as classpath resources. Replaced wholesale, like generated/ above, so a
        // deleted model does not linger in a published jar as a resource nothing declares any more.
        val shipped =
            igShipped.map { (layer, target) ->
                val models = igLayerFiles(layer)
                if (models.isEmpty()) throw GradleException("compileConformance: no compiled JSON for layer $layer")
                target.deleteRecursively()
                target.mkdirs()
                models.forEach { it.copyTo(File(target, it.name), overwrite = true) }
                // Headerless and one filename per line, exactly as forge-definitions-r5 writes it:
                // its consumers read every line as a filename and filter nothing.
                File(target, "index.txt").writeText(models.joinToString("") { it.name + "\n" })
                "$layer -> ${target.relativeTo(rootDir).invariantSeparatorsPath} (${models.size})"
            }

        logger.lifecycle(
            "compileConformance: ${sources.size} .fsh -> ${compiled.size} StructureDefinition " +
                "-> ${igGenDir.relativeTo(rootDir)}",
        )
        shipped.forEach { logger.lifecycle("compileConformance: shipped $it") }
    }
}

tasks.register("verifyConformance") {
    group = "conformance"
    description = "Fail when a forge-ig .fsh differs from the checksum manifest compileConformance wrote."
    doLast {
        val sources = igFshFiles()
        if (sources.isEmpty()) {
            logger.lifecycle("verifyConformance: no .fsh under ${igFshDir.relativeTo(rootDir)}, nothing to check")
            return@doLast
        }
        if (!igManifest.isFile) {
            throw GradleException(
                "verifyConformance: ${sources.size} .fsh but no manifest at " +
                    "${igManifest.relativeTo(rootDir)} — run ./gradlew compileConformance",
            )
        }
        val recorded =
            igManifest
                .readLines()
                .filter { it.isNotBlank() && !it.startsWith("#") }
                .associate { line -> line.substringAfter("  ") to line.substringBefore("  ") }
        val actual = sources.associate { it.relativeTo(igFshDir).invariantSeparatorsPath to sha256(it) }

        val problems = mutableListOf<String>()
        (recorded.keys + actual.keys).sorted().distinct().forEach { path ->
            when {
                path !in actual -> problems += "$path: in the manifest but no longer on disk"
                path !in recorded -> problems += "$path: not in the manifest — never compiled"
                recorded[path] != actual[path] -> problems += "$path: changed since it was compiled"
            }
        }
        // A compiled model must also be present as JSON, or nothing downstream can read it.
        // A terminology source is held to the same standard by a different name: it declares
        // ValueSets and CodeSystems rather than one same-named model, so each declared id must
        // be on disk. Invariants have no resource of their own — they land inside the models
        // that obey them — so a file declaring only those is checked by its models, not here.
        val declaresTerm = Regex("^(ValueSet|CodeSystem|Invariant):\\s*(\\S+)", RegexOption.MULTILINE)
        actual.keys.forEach { path ->
            val stem = File(path).nameWithoutExtension
            // generated/ mirrors input/fsh/, so the JSON sits beside its source's relative path.
            val mirrored = File(igGenDir, path).resolveSibling("StructureDefinition-$stem.json")
            if (mirrored.isFile) return@forEach
            val declared =
                declaresTerm
                    .findAll(File(igFshDir, path).readText())
                    .map { it.groupValues[1] }
                    .toList()
            if (declared.isEmpty()) {
                problems += "$path: no ${mirrored.relativeTo(igDir).invariantSeparatorsPath}"
                return@forEach
            }
            val dir = File(igGenDir, path).parentFile
            declared.filter { it != "Invariant" }.distinct().forEach { kind ->
                val any = dir.listFiles { f: File -> f.name.startsWith("$kind-") && f.extension == "json" }
                if (any == null || any.isEmpty()) {
                    problems += "$path: declares a $kind but generated/${dir.name} has none"
                }
            }
        }
        // The shipped classpath copy must equal the compiled JSON byte for byte, and the index must
        // list exactly what is there. Compared as bytes, not as parsed content: a check that parses
        // both sides cannot see a reformat, and the shipped file is what a consumer actually reads.
        igShipped.forEach { (layer, target) ->
            val models = igLayerFiles(layer)
            val index = File(target, "index.txt")
            if (!index.isFile) {
                problems += "$layer: no ${index.relativeTo(rootDir).invariantSeparatorsPath}"
                return@forEach
            }
            val listed = index.readLines().filter { it.isNotBlank() }
            if (listed != models.map { it.name }) {
                problems += "$layer: index.txt lists ${listed.size} file(s), the layer compiled to ${models.size}"
            }
            models.forEach { model ->
                val copy = File(target, model.name)
                when {
                    !copy.isFile -> {
                        problems += "$layer/${model.name}: not shipped"
                    }

                    sha256(copy) != sha256(model) -> {
                        problems += "$layer/${model.name}: shipped copy differs from the compiled JSON"
                    }
                }
            }
            target
                .listFiles { f: File -> f.extension == "json" }
                ?.filter { f -> models.none { it.name == f.name } }
                ?.forEach { problems += "$layer/${it.name}: shipped but no longer compiled" }
        }

        if (problems.isNotEmpty()) {
            throw GradleException(
                "verifyConformance: ${problems.size} problem(s) — run ./gradlew compileConformance\n" +
                    problems.joinToString("\n") { "  $it" },
            )
        }
        logger.lifecycle("verifyConformance: ${sources.size} .fsh match the manifest and have generated JSON")
    }
}

tasks.named("check") { dependsOn("verifyConformance") }
