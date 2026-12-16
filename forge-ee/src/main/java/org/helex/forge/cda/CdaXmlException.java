package org.helex.forge.cda;

/** A CDA document could not be read or written with the generated classes. */
public class CdaXmlException extends RuntimeException {

    public CdaXmlException(String message) {
        super(message);
    }

    public CdaXmlException(String message, Throwable cause) {
        super(message, cause);
    }
}
