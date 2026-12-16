// CI only (.github/workflows/security.yml): resolves every resolvable configuration of every project
// and, run with --write-locks, writes the result to lock files, which osv-scanner then reads. The
// lock files are scan input, not committed state.
//
//   gradle.lockfile              the project's own configurations (main, test, javadoc, ...)
//   buildscript-gradle.lockfile  the build script classpath: every plugin in a `plugins {}` block
//                                (Spotless and what it brings) and any `buildscript {}` dependency
//   settings-gradle.lockfile     the settings script classpath (settings plugins), when there is one
//
// Tools a plugin resolves on its own, outside any configuration (Spotless downloads its formatters
// this way), are in no lock file; the workflow lists those from the Gradle cache instead.

// The settings script's classpath is resolved before any project exists.
beforeSettings {
    buildscript.configurations.configureEach { resolutionStrategy.activateDependencyLocking() }
}

allprojects {
    // Runs as each project is created, before its build script is compiled, so the classpath the
    // `plugins {}` block resolves is locked as well.
    buildscript.configurations.configureEach { resolutionStrategy.activateDependencyLocking() }
    dependencyLocking { lockAllConfigurations() }
    tasks.register("resolveAll") {
        notCompatibleWithConfigurationCache("resolves configurations at execution time")
        val resolvable = configurations.filter { it.isCanBeResolved }
        val scriptClasspath = buildscript.configurations.filter { it.isCanBeResolved }
        doLast { (resolvable + scriptClasspath).forEach { it.resolve() } }
    }
}
