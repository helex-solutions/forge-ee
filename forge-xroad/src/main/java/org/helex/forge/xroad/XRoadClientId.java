package org.helex.forge.xroad;

/**
 * X-Road client (consumer) identity — the subsystem making the call. Maps to the
 * {@code <xrd:client id:objectType="SUBSYSTEM">} SOAP header element.
 */
public record XRoadClientId(String xRoadInstance, String memberClass, String memberCode, String subsystemCode) {}
