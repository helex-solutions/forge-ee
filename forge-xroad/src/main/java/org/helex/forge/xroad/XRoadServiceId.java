package org.helex.forge.xroad;

/**
 * X-Road service identity — the provider operation being invoked. Maps to the
 * {@code <xrd:service id:objectType="SERVICE">} SOAP header element. {@code serviceVersion}
 * is optional (may be {@code null}) and is emitted only when present.
 */
public record XRoadServiceId(
        String xRoadInstance,
        String memberClass,
        String memberCode,
        String subsystemCode,
        String serviceCode,
        String serviceVersion) {

    /** Convenience for a service in the same member/subsystem, varying only code + version. */
    public XRoadServiceId withOperation(String serviceCode, String serviceVersion) {
        return new XRoadServiceId(xRoadInstance, memberClass, memberCode, subsystemCode, serviceCode, serviceVersion);
    }
}
