"""Writes the build tooling that no lock file records as a gradle.lockfile osv-scanner can read.

CI only (.github/workflows/security.yml). Spotless resolves its formatters (palantir-java-format,
ktlint and what they bring) in detached configurations of its own, so they appear in no lock file
written by resolve-all.init.gradle.kts. Run after a build in a FRESH Gradle user home, the module
cache holds exactly what that build downloaded; every group:artifact:version in it that no lock
file of the repository lists is build tooling, and is written out with the configuration name
`tooling` so a finding in it is told apart from one in a project's own dependencies.

    python3 tooling-lockfile.py <gradle-user-home> <repository-root> <output-lockfile>
"""

import pathlib
import sys

home, repo, out = (pathlib.Path(a) for a in sys.argv[1:4])
cache = home / "caches" / "modules-2" / "files-2.1"

locked = set()
for lockfile in repo.rglob("*gradle.lockfile"):
    if "node_modules" in lockfile.parts or lockfile.resolve() == out.resolve():
        continue
    for line in lockfile.read_text().splitlines():
        if line and not line.startswith("#") and "=" in line and line.count(":") == 2:
            locked.add(line.split("=", 1)[0])

cached = {
    f"{group.name}:{artifact.name}:{version.name}"
    for group in cache.iterdir()
    if group.is_dir()
    for artifact in group.iterdir()
    if artifact.is_dir()
    for version in artifact.iterdir()
    if version.is_dir()
}
tooling = sorted(cached - locked)

out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(
    "# Build tooling resolved outside any configuration (Gradle module cache minus the lock files).\n"
    + "".join(f"{c}=tooling\n" for c in tooling)
)
print(f"{len(cached)} coordinates in the module cache, {len(locked)} in lock files, {len(tooling)} tooling only")
