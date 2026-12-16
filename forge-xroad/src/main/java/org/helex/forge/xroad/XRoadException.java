package org.helex.forge.xroad;

/** Raised on transport failure or a SOAP/X-Road fault. Carries the fault code when one is present. */
public class XRoadException extends RuntimeException {

    private final String faultCode;

    public XRoadException(String message) {
        super(message);
        this.faultCode = null;
    }

    public XRoadException(String message, Throwable cause) {
        super(message, cause);
        this.faultCode = null;
    }

    public XRoadException(String message, String faultCode, Throwable cause) {
        super(message, cause);
        this.faultCode = faultCode;
    }

    /** The SOAP {@code faultcode} / X-Road fault code, or {@code null} for a transport error. */
    public String faultCode() {
        return faultCode;
    }
}
