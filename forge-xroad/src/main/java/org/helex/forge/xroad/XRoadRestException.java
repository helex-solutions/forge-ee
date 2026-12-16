package org.helex.forge.xroad;

/**
 * Raised by {@link XRoadRestClient} when no HTTP answer was obtained. An answer with a non-2xx
 * status is <em>not</em> an exception. {@link #failure()} tells a timeout from an unreachable server
 * so a caller can answer 504 or 502; {@link #xRoadId()} is the id the failed call was sent with.
 */
public class XRoadRestException extends XRoadException {

    /** Why no answer was obtained. */
    public enum Failure {
        /** Connecting, or waiting for the answer, took longer than the configured timeout. */
        TIMEOUT,
        /** No connection could be made: refused, no route, or the host name did not resolve. */
        UNREACHABLE,
        /** Any other transport failure — a broken connection, a TLS failure, an interrupted call. */
        IO
    }

    private final Failure failure;
    private final String xRoadId;

    public XRoadRestException(Failure failure, String message, String xRoadId, Throwable cause) {
        super(message, cause);
        this.failure = failure;
        this.xRoadId = xRoadId;
    }

    /** The kind of transport failure. */
    public Failure failure() {
        return failure;
    }

    /** The {@code X-Road-Id} request header value of the failed call. */
    public String xRoadId() {
        return xRoadId;
    }
}
