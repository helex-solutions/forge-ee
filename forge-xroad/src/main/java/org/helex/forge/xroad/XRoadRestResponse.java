package org.helex.forge.xroad;

import java.nio.charset.StandardCharsets;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

/**
 * Result of an X-Road REST call: the HTTP status, the response headers and the body as received,
 * plus the {@code x-road-id} the call was sent with. Any status is a result — a 4xx or 5xx answer
 * is returned, not thrown; the caller maps it.
 *
 * @param status HTTP status code
 * @param headers response headers, case-insensitive by name, unmodifiable
 * @param body response body bytes; empty when the answer had none
 * @param xRoadId the {@code X-Road-Id} request header value of this call
 */
public record XRoadRestResponse(int status, Map<String, List<String>> headers, byte[] body, String xRoadId) {

    public XRoadRestResponse {
        Map<String, List<String>> copy = new TreeMap<>(String.CASE_INSENSITIVE_ORDER);
        if (headers != null) headers.forEach((name, values) -> copy.put(name, List.copyOf(values)));
        headers = Collections.unmodifiableMap(copy);
        if (body == null) body = new byte[0];
    }

    /** {@code true} for a 2xx status. */
    public boolean isSuccessful() {
        return status / 100 == 2;
    }

    /** The first value of the named header (case-insensitive), or {@code null} when absent. */
    public String header(String name) {
        List<String> values = headers.get(name);
        return values == null || values.isEmpty() ? null : values.get(0);
    }

    /** The body decoded as UTF-8. */
    public String bodyText() {
        return new String(body, StandardCharsets.UTF_8);
    }
}
