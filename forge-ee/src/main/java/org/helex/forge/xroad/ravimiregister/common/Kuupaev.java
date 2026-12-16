package org.helex.forge.xroad.ravimiregister.common;

import java.time.LocalDate;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * WSDL {@code DateNotRequired} — a wrapper carrying a single optional {@code <kuupaev>} date. Used
 * as the {@code keha} of the classifier {@code changes} requests and as {@code muudatusedAlates} on
 * the packages request. A {@code null} date means "no filter" (full pull).
 */
public record Kuupaev(
        @JacksonXmlProperty(localName = "kuupaev") LocalDate kuupaev) {

    /** An empty filter (no {@code <kuupaev>}) — request everything. */
    public static Kuupaev none() {
        return new Kuupaev(null);
    }

    /** A "changed since" filter. */
    public static Kuupaev since(LocalDate date) {
        return new Kuupaev(date);
    }
}
