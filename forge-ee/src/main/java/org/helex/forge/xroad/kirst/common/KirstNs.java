package org.helex.forge.xroad.kirst.common;

/**
 * KIRST producer namespace — verbatim from the WSDL {@code targetNamespace="http://kirst.x-road.eu"}
 * (<b>no</b> trailing slash). KIRST is namespace-strict: request elements must carry this namespace
 * or the backend rejects the message ({@code invalid_soap "envelope missing"}). Applied to every
 * marshalled (request-path) element.
 */
public final class KirstNs {
    public static final String NS = "http://kirst.x-road.eu";

    private KirstNs() {}
}
