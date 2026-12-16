# Security policy

Forge models, parses and transports health data (FHIR, CDA, X-Road messages). A flaw in it can
expose patient data in every system built on it, so please report vulnerabilities privately.

## Reporting a vulnerability

Use GitHub's private vulnerability reporting: **Security → Report a vulnerability** on this
repository. Do not open a public issue, pull request or discussion for a suspected vulnerability.

Please include:

- the affected module(s) and version (or commit);
- what an attacker can do, and under which preconditions;
- a minimal reproduction (a test, an input document, a request) if you have one;
- whether you believe it is already known or exploited.

Never include real personal or health data in a report. Use synthetic test data.

## What to expect

- Acknowledgement within 5 working days.
- An initial assessment (accepted / not a vulnerability / needs more information) within
  15 working days.
- A fix in a patch release of the latest minor version, and a GitHub security advisory crediting
  you unless you prefer otherwise. We ask you to keep the issue confidential until the advisory is
  published, and we aim to publish within 90 days of the report.

## Supported versions

Only the latest released minor version receives security fixes. Older lines are not patched;
upgrade to the latest release.

## Scope

In scope: the code in this repository and the artifacts built from it (the `org.helex.forge:*`
jars and `@helex-solutions/comm-client`).

Out of scope, report upstream instead:

- vulnerabilities in third-party dependencies (unless Forge uses them in a vulnerable way);
- the vendored national schemas, stylesheets and service descriptions, which are copied unchanged
  from their publishers (see NOTICE) — report those to the publisher; do tell us if Forge's use of
  them makes a flaw exploitable;
- the national services Forge talks to.

## Hardening already in place

XML parsing (DOM, StAX, schema and XSLT factories) refuses external entities and DTD-based
attacks; JSON (de)serialisation uses no default typing; ZIP reading guards against path traversal;
X-Road clients use timeouts and default TLS and mask credentials in logs. Dependencies are scanned
for known vulnerabilities on every pull request and daily (`.github/workflows/security.yml`).
