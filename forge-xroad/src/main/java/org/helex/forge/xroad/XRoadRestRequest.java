package org.helex.forge.xroad;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;
import java.util.TreeSet;

/**
 * One X-Road REST request: the HTTP method, the path inside the service, the query parameters,
 * extra headers and an optional body. Immutable — every {@code with...} method returns a copy.
 *
 * <p>The path and the query are given <em>unencoded</em>; {@link XRoadRestClient} percent-encodes
 * them. The body is opaque bytes: the caller serialises it and names its {@code Content-Type} as a
 * header. Nothing here is JSON- or FHIR-specific.
 */
public final class XRoadRestRequest {

    /** One query parameter. {@code value} may be {@code null}: the name is then sent alone. */
    public record QueryParam(String name, String value) {
        public QueryParam {
            if (name == null || name.isEmpty()) throw new IllegalArgumentException("query parameter name is required");
        }
    }

    private final String method;
    private final String path;
    private final List<QueryParam> query;
    private final Map<String, String> headers;
    private final byte[] body;
    private final Set<String> redactedHeaders;

    private XRoadRestRequest(
            String method,
            String path,
            List<QueryParam> query,
            Map<String, String> headers,
            byte[] body,
            Set<String> redactedHeaders) {
        this.method = method;
        this.path = path;
        this.query = query;
        this.headers = headers;
        this.body = body;
        this.redactedHeaders = redactedHeaders;
    }

    /**
     * @param method HTTP method, e.g. {@code GET} or {@code POST}
     * @param path path below the service code, unencoded, with or without a leading slash — e.g.
     *     {@code v2/token} or {@code Patient/$lookup}; {@code null} or empty addresses the service root
     */
    public static XRoadRestRequest of(String method, String path) {
        if (method == null || method.isBlank()) throw new IllegalArgumentException("method is required");
        return new XRoadRestRequest(
                method.trim().toUpperCase(Locale.ROOT),
                path == null ? "" : path,
                List.of(),
                Collections.emptyMap(),
                null,
                Collections.emptySet());
    }

    /** A copy with one more query parameter. Parameters keep their order; a name may repeat. */
    public XRoadRestRequest withQuery(String name, String value) {
        List<QueryParam> next = new ArrayList<>(query);
        next.add(new QueryParam(name, value));
        return new XRoadRestRequest(method, path, List.copyOf(next), headers, body, redactedHeaders);
    }

    /**
     * A copy with the given header set (names are case-insensitive; a second value replaces the
     * first). The transport's own headers — {@code X-Road-Id}, {@code X-Road-Client} when the
     * config sends it, and the transport bearer header — win over a header of the same name here.
     */
    public XRoadRestRequest withHeader(String name, String value) {
        if (name == null || name.isBlank()) throw new IllegalArgumentException("header name is required");
        if (value == null) throw new IllegalArgumentException("header value is required");
        Map<String, String> next = new TreeMap<>(String.CASE_INSENSITIVE_ORDER);
        next.putAll(headers);
        next.remove(name);
        next.put(name, value);
        return new XRoadRestRequest(method, path, query, Collections.unmodifiableMap(next), body, redactedHeaders);
    }

    /** A copy with the given body, sent as UTF-8. */
    public XRoadRestRequest withBody(String text) {
        return withBody(text == null ? null : text.getBytes(StandardCharsets.UTF_8));
    }

    /** A copy with the given body bytes ({@code null} = no body). */
    public XRoadRestRequest withBody(byte[] bytes) {
        return new XRoadRestRequest(
                method, path, query, headers, bytes == null ? null : bytes.clone(), redactedHeaders);
    }

    /**
     * A copy that also hides the named header's value from the integration log, in the request and
     * in the response. Use it for every credential the caller adds itself (a service token in a
     * header of its own, for example). {@code Authorization}, {@code Proxy-Authorization} and the
     * transport bearer header are always hidden.
     */
    public XRoadRestRequest withRedactedHeader(String name) {
        if (name == null || name.isBlank()) throw new IllegalArgumentException("header name is required");
        Set<String> next = new TreeSet<>(String.CASE_INSENSITIVE_ORDER);
        next.addAll(redactedHeaders);
        next.add(name);
        return new XRoadRestRequest(method, path, query, headers, body, Collections.unmodifiableSet(next));
    }

    public String method() {
        return method;
    }

    public String path() {
        return path;
    }

    public List<QueryParam> query() {
        return query;
    }

    /** The extra headers, case-insensitive by name. */
    public Map<String, String> headers() {
        return headers;
    }

    /** A copy of the body bytes, or {@code null} when the request has no body. */
    public byte[] body() {
        return body == null ? null : body.clone();
    }

    /** The header names the caller asked to hide from the integration log, case-insensitive. */
    public Set<String> redactedHeaders() {
        return redactedHeaders;
    }
}
