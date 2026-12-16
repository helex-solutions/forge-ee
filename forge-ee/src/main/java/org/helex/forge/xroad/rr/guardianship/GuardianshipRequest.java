package org.helex.forge.xroad.rr.guardianship;

import java.time.LocalDate;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * Estonian Population Register (Rahvastikuregister) guardianship/custody query request (IXE.07) —
 * resolve a person's custodial relationships (legal guardian↔ward, parent↔minor) as of a date.
 *
 * <p><strong>Provisional wire shape.</strong> The exact RR service code and element names for the
 * guardianship query are pending confirmation with the national health IT centre (per the IXE.07 spec). This record
 * follows RR's established conventions — a {@code <request>} wrapper, the {@code http://rr.x-road.eu/producer}
 * namespace, and {@code c}/{@code d} field-name prefixes — and must be reconciled against the published WSDL before
 * production use. The service code itself is supplied by the caller, so a rename does not touch this record.
 */
@JacksonXmlRootElement(localName = "RRsicSeosed", namespace = GuardianshipRequest.NS)
public record GuardianshipRequest(
        @JacksonXmlProperty(localName = "request") Request request) {

    public static final String NS = "http://rr.x-road.eu/producer";

    /** The query parameters: the subject's personal code and the effective date (optional). */
    public record Request(
            @JacksonXmlProperty(localName = "cisikukood") String isikukood,
            @JacksonXmlProperty(localName = "ckuupaev") LocalDate kuupaev) {}

    /** Query the subject's custodial relationships as of {@code kuupaev} (null = today). */
    public static GuardianshipRequest of(String isikukood, LocalDate kuupaev) {
        return new GuardianshipRequest(new Request(isikukood, kuupaev));
    }

    /** Query the subject's custodial relationships as of today. */
    public static GuardianshipRequest of(String isikukood) {
        return of(isikukood, null);
    }
}
