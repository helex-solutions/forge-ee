package org.helex.forge.xroad;

import java.io.IOException;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.util.UUID;
import org.helex.forge.xroad.soap.SoapEnvelope;
import org.helex.forge.xroad.xml.XRoadXml;
import tools.jackson.core.JacksonException;

/**
 * Stateless X-Road v4 transport. Serialises a wire-record request into a SOAP body, wraps it in
 * the X-Road envelope, POSTs it to the configured security server, and binds the response body
 * back into the given record type. Every exchange (verbatim request + response) is handed to the
 * {@link MessageLogSink} for the {@code ixe.message_log} store.
 *
 * <p>No FHIR, no business semantics — this moves typed X-Road messages. Mapping to FHIR is the
 * adapter's job.
 */
public final class XRoadClient {

    private final XRoadClientConfig config;
    private final HttpClient http;
    private final MessageLogSink log;

    public XRoadClient(XRoadClientConfig config) {
        this(config, MessageLogSink.NOOP);
    }

    public XRoadClient(XRoadClientConfig config, MessageLogSink log) {
        this.config = config;
        this.log = log == null ? MessageLogSink.NOOP : log;
        this.http = HttpClient.newBuilder().connectTimeout(config.timeout()).build();
    }

    /**
     * Invoke {@code service} with {@code requestBody} and bind the response into {@code responseType}.
     *
     * @throws XRoadException on a transport error or a SOAP/X-Road fault
     */
    public <T> XRoadResponse<T> send(XRoadServiceId service, Object requestBody, Class<T> responseType) {
        String messageId = UUID.randomUUID().toString();
        String requestXml = buildEnvelope(service, requestBody, messageId);
        String responseXml = null;
        boolean ok = false;
        try {
            HttpRequest.Builder builder = HttpRequest.newBuilder(config.securityServerUrl())
                    .timeout(config.timeout())
                    .header("Content-Type", "text/xml; charset=UTF-8")
                    .header("SOAPAction", "");
            // Managed-proxy transport variant: authenticate with an OAuth2 bearer instead of mTLS, in
            // the header that proxy reads it from (config.bearerHeader(), Authorization by default).
            // Never set an X-Road-Client HTTP header — the consumer identity travels in the SOAP
            // envelope, and a proxy rejects a caller-supplied X-Road-Client header on SOAP (HTTP 400).
            if (config.hasBearerToken()) {
                builder.header(config.bearerHeader(), "Bearer " + config.bearerToken());
            }
            HttpRequest req = builder.POST(HttpRequest.BodyPublishers.ofString(requestXml, StandardCharsets.UTF_8))
                    .build();
            HttpResponse<String> resp = http.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            responseXml = resp.body();
            if (resp.statusCode() / 100 != 2) {
                throw new XRoadException("X-Road returned HTTP " + resp.statusCode());
            }
            String bodyChild = SoapEnvelope.extractBodyChild(responseXml);
            T parsed = XRoadXml.mapper().readValue(bodyChild, responseType);
            ok = true;
            return new XRoadResponse<>(parsed, requestXml, responseXml);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new XRoadException("X-Road call interrupted", e);
        } catch (IOException | JacksonException e) {
            throw new XRoadException("X-Road call failed", e);
        } finally {
            log.record(service, requestXml, responseXml, ok);
        }
    }

    private String buildEnvelope(XRoadServiceId service, Object requestBody, String messageId) {
        try {
            String bodyXml = XRoadXml.mapper().writeValueAsString(requestBody);
            return SoapEnvelope.buildRequest(config.client(), service, config.userId(), messageId, bodyXml);
        } catch (XRoadException e) {
            throw e;
        } catch (Exception e) {
            throw new XRoadException("Failed to serialise X-Road request body", e);
        }
    }
}
