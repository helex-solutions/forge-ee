package org.helex.forge.xroad;

/**
 * Hook for the verbatim message log (realised by the {@code ixe.message_log} store, per IXE.00
 * CR-IXE.7; named {@code IntegrationLogSink} until 0.68.0, which kept that name as a deprecated alias until 0.71.0). The transport calls {@link #record} for every X-Road exchange;
 * the implementation persists the raw payloads immutably. Kept as a one-method interface so
 * {@code forge-xroad} stays free of any persistence framework.
 */
@FunctionalInterface
public interface MessageLogSink {

    /**
     * @param service the invoked service operation
     * @param requestXml verbatim request envelope
     * @param responseXml verbatim response envelope, or {@code null} if the call never returned
     * @param ok {@code true} if a response body was successfully parsed
     */
    void record(XRoadServiceId service, String requestXml, String responseXml, boolean ok);

    /**
     * Called by the REST transport ({@link XRoadRestClient}), which also knows the {@code x-road-id}
     * of the exchange — a sink that stores an external message id overrides this. The default hands
     * the exchange to the four-argument {@link #record}, so an existing sink records REST calls
     * without a change.
     *
     * @param service the invoked service
     * @param xRoadId the {@code X-Road-Id} the request was sent with
     * @param request the request as text (method and URL, headers, body), credential headers hidden
     * @param response the response as text (status, headers, body), or {@code null} if the call
     *     never returned
     * @param ok {@code true} if the server answered with a 2xx status
     */
    default void record(XRoadServiceId service, String xRoadId, String request, String response, boolean ok) {
        record(service, request, response, ok);
    }

    /** No-op sink for tests / contexts without a message log. */
    MessageLogSink NOOP = (service, requestXml, responseXml, ok) -> {};
}
