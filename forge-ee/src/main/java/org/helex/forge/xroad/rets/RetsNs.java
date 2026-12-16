package org.helex.forge.xroad.rets;

/**
 * Retseptikeskus producer namespace — verbatim from the WSDL
 * {@code targetNamespace="http://rets.x-road.eu"} (<b>no</b> trailing slash). Applied to every
 * marshalled (request-path) element.
 *
 * <p>Hand-written, like {@code KirstNs}, and read by the generated records rather than repeated in
 * them: an X-Road producer checks the namespace on a request element, so a second copy of the URI
 * is one trailing slash away from a round of rejected messages. It carries no {@code @Generated}
 * marker, which is what makes the emitter preserve it on every run.
 */
public final class RetsNs {
    public static final String NS = "http://rets.x-road.eu";

    private RetsNs() {}
}
