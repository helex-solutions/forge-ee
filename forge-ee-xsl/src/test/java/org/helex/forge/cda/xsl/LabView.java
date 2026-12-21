package org.helex.forge.cda.xsl;

import java.nio.file.Path;

/** Shared names for the lab-view baseline: one per document, the same for its page, its JSON and its test. */
final class LabView {
    private LabView() {}

    /** {@code sample__referral__x} for forge-ee's samples, {@code case__x} for the synthetic cases. */
    static String caseName(Path samples, Path cases, Path document) {
        Path relative = document.startsWith(cases) ? cases.relativize(document) : samples.relativize(document);
        String name = relative.toString().replace('/', '_').replace('\\', '_');
        name = name.substring(0, name.length() - ".xml".length());
        return (document.startsWith(cases) ? "case__" : "sample__") + name;
    }
}
