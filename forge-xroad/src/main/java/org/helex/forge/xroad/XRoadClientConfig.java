package org.helex.forge.xroad;

import java.net.URI;
import java.time.Duration;

/**
 * Per-tenant X-Road client configuration: the security-server endpoint, this consumer's
 * identity, the acting user id, the call timeout, and an optional OAuth2 bearer token.
 * Stateless — resolved per call by the caller from tenant configuration; this jar never persists it.
 *
 * <p>{@code bearerToken} is {@code null} for the classic X-Road transport (own security server +
 * mTLS). It is set for the managed-proxy transport variant, where the security server is fronted by
 * an HTTPS proxy that admits callers with a bearer token instead of mTLS. The caller (the
 * {@code ixe} side) acquires the token; this jar only forwards it.
 *
 * <p>The token is sent as {@code <bearerHeader>: Bearer <token>}. {@code bearerHeader} defaults to
 * {@code Authorization} and is configurable for the same reason it is on {@link XRoadRestConfig}: a
 * managed proxy need not read its own bearer from {@code Authorization}, and the service behind it
 * may want that header for a token of its own. Sending it under the wrong name is refused by the
 * proxy, not by the provider, so nothing of the call reaches X-Road at all.
 */
public record XRoadClientConfig(
        URI securityServerUrl,
        XRoadClientId client,
        String userId,
        Duration timeout,
        String bearerToken,
        String bearerHeader) {

    /** Header the transport bearer token travels in unless configured otherwise. */
    public static final String DEFAULT_BEARER_HEADER = "Authorization";

    public XRoadClientConfig {
        if (securityServerUrl == null) throw new IllegalArgumentException("securityServerUrl is required");
        if (client == null) throw new IllegalArgumentException("client identity is required");
        if (timeout == null) timeout = Duration.ofSeconds(30);
        if (userId == null || userId.isBlank()) userId = "EMR";
        if (bearerHeader == null || bearerHeader.isBlank()) bearerHeader = DEFAULT_BEARER_HEADER;
        // bearerToken is optional: null = anonymous / classic mTLS transport.
    }

    public XRoadClientConfig(URI securityServerUrl, XRoadClientId client, String userId) {
        this(securityServerUrl, client, userId, null, null, null);
    }

    public XRoadClientConfig(URI securityServerUrl, XRoadClientId client, String userId, Duration timeout) {
        this(securityServerUrl, client, userId, timeout, null, null);
    }

    public XRoadClientConfig(
            URI securityServerUrl, XRoadClientId client, String userId, Duration timeout, String bearerToken) {
        this(securityServerUrl, client, userId, timeout, bearerToken, null);
    }

    /** A copy carrying the given OAuth2 bearer token in the current {@code bearerHeader}. */
    public XRoadClientConfig withBearerToken(String token) {
        return new XRoadClientConfig(securityServerUrl, client, userId, timeout, token, bearerHeader);
    }

    /** A copy carrying the given OAuth2 bearer token in the named header ({@code null} = the default). */
    public XRoadClientConfig withBearerToken(String token, String headerName) {
        return new XRoadClientConfig(securityServerUrl, client, userId, timeout, token, headerName);
    }

    /** {@code true} when a transport bearer token is configured. */
    public boolean hasBearerToken() {
        return bearerToken != null && !bearerToken.isBlank();
    }

    /** The token never appears in the text form — a config gets logged far more easily than a header. */
    @Override
    public String toString() {
        return "XRoadClientConfig[securityServerUrl=" + securityServerUrl
                + ", client=" + client
                + ", userId=" + userId
                + ", timeout=" + timeout
                + ", bearerToken=" + (hasBearerToken() ? "[REDACTED]" : "none")
                + ", bearerHeader=" + bearerHeader
                + "]";
    }
}
