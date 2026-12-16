package org.helex.forge.cda.spi;

/**
 * The Bundle cannot be expressed in the target template: no builder for a section code, a
 * reference that does not resolve, a required value missing. Carries the national section code
 * when the failure belongs to one, so it can be shown on that section.
 */
public class CdaMappingException extends RuntimeException {

    private final String sectionCode;

    public CdaMappingException(String message) {
        this(null, message);
    }

    public CdaMappingException(String sectionCode, String message) {
        super(sectionCode == null ? message : sectionCode + ": " + message);
        this.sectionCode = sectionCode;
    }

    /** The national section code the failure belongs to, or {@code null} for the header. */
    public String sectionCode() {
        return sectionCode;
    }
}
