"""The pass/fail decision over osv-scanner's JSON output. CI only (.github/workflows/security.yml).

Fails on every advisory group that is
  * HIGH or CRITICAL: a CVSS score of 7.0 or more, or
  * unscored: no CVSS score at all. Many GitHub advisories carry only a qualitative severity, and
    an advisory nobody has scored is not thereby harmless; it fails until it is scored or waived.
Everything else is listed and passes. A waiver is an [[IgnoredVulns]] entry in osv-scanner.toml
at the repository root (id, effectiveUntil, reason): osv-scanner drops a waived advisory from its
output before this script sees it, and brings it back once effectiveUntil has passed (2.x deprecated ignoreUntil).

Each finding names where the package came from, so a test-only or build-tooling finding is told
apart from one that ships:
  project       a gradle.lockfile configuration that is not test-only (compile, runtime, javadoc)
  test only     only test configurations of a gradle.lockfile
  plugin        buildscript-/settings-gradle.lockfile: the Gradle plugins and their classpath
  tooling       resolved outside any configuration (Spotless formatters; see tooling-lockfile.py)
  npm           comm-client/package-lock.json (npm dev dependencies are marked "npm dev")

    python3 osv-gate.py <osv.json> [<osv.json> ...]
"""

import json
import pathlib
import sys

HIGH = 7.0


def lock_configurations(path):
    """group:artifact:version -> configuration names, from a Gradle lock file."""
    configs = {}
    try:
        lines = pathlib.Path(path).read_text().splitlines()
    except OSError:
        return configs
    for line in lines:
        if line and not line.startswith("#") and "=" in line:
            coordinate, names = line.split("=", 1)
            configs[coordinate] = [n for n in names.split(",") if n]
    return configs


def origin(path, pkg, cache={}):
    name = pathlib.Path(path).name
    if name == "package-lock.json":
        groups = pkg.get("package", {}).get("depGroups") or pkg.get("depGroups") or []
        return "npm dev" if "dev" in groups else "npm"
    if name in ("buildscript-gradle.lockfile", "settings-gradle.lockfile"):
        return "plugin"
    if name == "gradle.lockfile":
        if path not in cache:
            cache[path] = lock_configurations(path)
        coordinate = f'{pkg["package"]["name"]}:{pkg["package"]["version"]}'
        configs = cache[path].get(coordinate, [])
        if configs == ["tooling"]:
            return "tooling"
        if configs and all("test" in c.lower() for c in configs):
            return "test only"
        return "project"
    return name


def qualitative(pkg, ids):
    """The advisory database's own severity word for an unscored group, when it gives one."""
    words = {
        (v.get("database_specific") or {}).get("severity")
        for v in pkg.get("vulnerabilities", [])
        if v.get("id") in ids
    }
    words.discard(None)
    return "/".join(sorted(words)) or "no severity"


failing, listed = [], []
for report in sys.argv[1:]:
    data = json.load(open(report))
    for result in data.get("results", []):
        path = result.get("source", {}).get("path", "")
        for pkg in result.get("packages", []):
            name = f'{pkg["package"]["name"]}@{pkg["package"]["version"]}'
            where = origin(path, pkg)
            for group in pkg.get("groups", []):
                ids = group.get("ids", [])
                raw = str(group.get("max_severity") or "").strip()
                try:
                    score = float(raw) if raw else None
                except ValueError:
                    score = None
                if score is None:
                    failing.append(f"[{where}] {name}: {', '.join(ids)} (unscored, {qualitative(pkg, ids)})")
                elif score >= HIGH:
                    failing.append(f"[{where}] {name}: {', '.join(ids)} (CVSS {score})")
                else:
                    listed.append(f"[{where}] {name}: {', '.join(ids)} (CVSS {score})")

for line in sorted(set(listed)):
    print(f"::notice::{line}")
for line in sorted(set(failing)):
    print(f"::error::{line}")
print(f"{len(set(failing))} failing (HIGH, CRITICAL or unscored), {len(set(listed))} below the threshold")
sys.exit(1 if failing else 0)
