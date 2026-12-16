package org.helex.forge.xroad;

import java.net.URI;
import java.time.Duration;

/**
 * Configuration of the X-Road REST transport ({@link XRoadRestClient}): where the security server
 * (or the proxy in front of it) is, who the consumer is, how long to wait, and how the transport
 * itself authenticates. Stateless — resolved per call by the caller from tenant configuration; this
 * jar never persists it.
 *
 * <p>{@code baseUri} is the address the {@code /r1/...} service path is appended to, for example
 * {@code https://security-server.example} or {@code https://proxy.example/xroad}.
 *
 * <p>{@code bearerToken} is {@code null} for the classic X-Road transport (own security server +
 * mTLS). It is set for the managed-proxy variant, where an HTTPS proxy admits callers with a bearer
 * token. The token is sent as {@code <bearerHeader>: Bearer <token>}; {@code bearerHeader} defaults
 * to {@code Authorization} and is configurable because the service behind the proxy may need that
 * header for a token of its own.
 *
 * <p>{@code sendClientHeader} decides whether the {@code X-Road-Client} header is sent. A security
 * server requires it; a managed proxy may stamp the consumer identity itself and reject a
 * caller-supplied one, so the caller turns it off there.
 */
public record XRoadRestConfig(
        URI baseUri,
        XRoadClientId client,
        Duration connectTimeout,
        Duration readTimeout,
        String bearerToken,
        String bearerHeader,
        boolean sendClientHeader) {

    /** Header the transport bearer token travels in unless configured otherwise. */
    public static final String DEFAULT_BEARER_HEADER = "Authorization";

    public XRoadRestConfig {
        if (baseUri == null) throw new IllegalArgumentException("baseUri is required");
        String scheme = baseUri.getScheme();
        if (scheme == null || !(scheme.equalsIgnoreCase("http") || scheme.equalsIgnoreCase("https"))) {
            throw new IllegalArgumentException("baseUri must be an absolute http(s) URI");
        }
        if (baseUri.getHost() == null) throw new IllegalArgumentException("baseUri must name a host");
        if (baseUri.getRawQuery() != null || baseUri.getRawFragment() != null) {
            throw new IllegalArgumentException("baseUri must not carry a query or a fragment");
        }
        if (client == null) throw new IllegalArgumentException("client identity is required");
        if (connectTimeout == null) connectTimeout = Duration.ofSeconds(10);
        if (readTimeout == null) readTimeout = Duration.ofSeconds(30);
        if (connectTimeout.isZero() || connectTimeout.isNegative()) {
            throw new IllegalArgumentException("connectTimeout must be positive");
        }
        if (readTimeout.isZero() || readTimeout.isNegative()) {
            throw new IllegalArgumentException("readTimeout must be positive");
        }
        if (bearerHeader == null || bearerHeader.isBlank()) bearerHeader = DEFAULT_BEARER_HEADER;
        // bearerToken is optional: null = classic mTLS transport.
    }

    /** Classic transport: default timeouts, no bearer token, {@code X-Road-Client} sent. */
    public XRoadRestConfig(URI baseUri, XRoadClientId client) {
        this(baseUri, client, null, null, null, null, true);
    }

    /** A copy with the given connect and read timeouts ({@code null} = the default). */
    public XRoadRestConfig withTimeouts(Duration connectTimeout, Duration readTimeout) {
        return new XRoadRestConfig(
                baseUri, client, connectTimeout, readTimeout, bearerToken, bearerHeader, sendClientHeader);
    }

    /** A copy carrying the given transport bearer token in the current {@code bearerHeader}. */
    public XRoadRestConfig withBearerToken(String token) {
        return new XRoadRestConfig(baseUri, client, connectTimeout, readTimeout, token, bearerHeader, sendClientHeader);
    }

    /** A copy carrying the given transport bearer token in the named header. */
    public XRoadRestConfig withBearerToken(String token, String headerName) {
        return new XRoadRestConfig(baseUri, client, connectTimeout, readTimeout, token, headerName, sendClientHeader);
    }

    /** A copy that sends ({@code true}) or leaves out ({@code false}) the {@code X-Road-Client} header. */
    public XRoadRestConfig withSendClientHeader(boolean send) {
        return new XRoadRestConfig(baseUri, client, connectTimeout, readTimeout, bearerToken, bearerHeader, send);
    }

    /** {@code true} when a transport bearer token is configured. */
    public boolean hasBearerToken() {
        return bearerToken != null && !bearerToken.isBlank();
    }

    /** The token never appears in the text form — a config gets logged far more easily than a header. */
    @Override
    public String toString() {
        return "XRoadRestConfig[baseUri=" + baseUri
                + ", client=" + client
                + ", connectTimeout=" + connectTimeout
                + ", readTimeout=" + readTimeout
                + ", bearerToken=" + (hasBearerToken() ? "[REDACTED]" : "none")
                + ", bearerHeader=" + bearerHeader
                + ", sendClientHeader=" + sendClientHeader
                + "]";
    }
}
