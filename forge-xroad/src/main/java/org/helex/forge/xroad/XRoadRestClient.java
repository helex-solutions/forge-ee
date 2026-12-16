package org.helex.forge.xroad;

import java.io.IOException;
import java.net.ConnectException;
import java.net.NoRouteToHostException;
import java.net.SocketTimeoutException;
import java.net.URI;
import java.net.UnknownHostException;
import java.nio.channels.UnresolvedAddressException;
import java.nio.charset.CodingErrorAction;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;
import java.util.TreeSet;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;
import org.apache.hc.client5.http.classic.HttpClient;
import org.apache.hc.client5.http.classic.methods.HttpUriRequestBase;
import org.apache.hc.client5.http.config.Configurable;
import org.apache.hc.client5.http.config.ConnectionConfig;
import org.apache.hc.client5.http.config.RequestConfig;
import org.apache.hc.client5.http.impl.classic.HttpClients;
import org.apache.hc.client5.http.impl.io.ManagedHttpClientConnectionFactory;
import org.apache.hc.client5.http.impl.io.PoolingHttpClientConnectionManagerBuilder;
import org.apache.hc.client5.http.io.ManagedHttpClientConnection;
import org.apache.hc.core5.http.ClassicHttpResponse;
import org.apache.hc.core5.http.ConnectionRequestTimeoutException;
import org.apache.hc.core5.http.Header;
import org.apache.hc.core5.http.HttpEntity;
import org.apache.hc.core5.http.config.CharCodingConfig;
import org.apache.hc.core5.http.io.HttpConnectionFactory;
import org.apache.hc.core5.http.io.entity.ByteArrayEntity;
import org.apache.hc.core5.http.io.entity.EntityUtils;
import org.apache.hc.core5.util.Timeout;
import org.helex.forge.xroad.XRoadRestException.Failure;

/**
 * Stateless X-Road REST transport (X-Road message protocol for REST, {@code r1}), the sibling of
 * the SOAP {@link XRoadClient}. Addresses a service as
 * {@code {base}/r1/{instance}/{memberClass}/{memberCode}/{subsystem}/{serviceCode}/{path}}, sends
 * the caller's method, query, headers and body, and returns the status, headers and body as
 * received. Every exchange is handed to the {@link MessageLogSink} as text, with credential
 * headers hidden.
 *
 * <p>No JSON, no FHIR, no business semantics — the caller serialises the body and maps the answer.
 * Only a transport failure is an exception ({@link XRoadRestException}); a 4xx or 5xx answer is
 * returned like any other.
 *
 * <p>Each call gets a new {@code X-Road-Id} (a UUID), available on the response and on the
 * exception. {@code X-Road-Client} is sent only when {@link XRoadRestConfig#sendClientHeader()} says
 * so.
 *
 * <p><b>Header values travel as UTF-8</b>, in both directions. X-Road carries free text in headers
 * (the request reason in {@code X-Road-Issue}, for one), and Estonian text is not ASCII. That is why
 * the transport is Apache HttpClient 5 and not the JDK client, which writes every non-ASCII header
 * character as {@code ?}. A response header value that is not valid UTF-8 is read with the
 * replacement character in place of the bad bytes; it does not fail the call.
 *
 * <p>The client built by default sends exactly what the caller asked for: no automatic retry (a
 * repeat would reuse the {@code X-Road-Id}), no redirect following, no cookies, no content decoding,
 * and one connection per call, closed when the answer has been read.
 */
public final class XRoadRestClient {

    /** Request header carrying the unique id of the call. */
    public static final String HEADER_ID = "X-Road-Id";

    /** Request header carrying the consumer subsystem, {@code instance/class/member/subsystem}. */
    public static final String HEADER_CLIENT = "X-Road-Client";

    /** What a hidden header value is replaced with in the integration log. */
    public static final String REDACTED = "[REDACTED]";

    private static final String PROTOCOL_VERSION = "r1";
    // RFC 3986: sub-delims plus ':' and '@' may stand unencoded in a path segment — which keeps a
    // FHIR operation name such as $lookup readable. A query name or value keeps only the unreserved
    // characters, so '|', '&', '=', '+' and the rest are always encoded.
    private static final String PATH_SEGMENT_EXTRA = "!$&'()*+,;=:@";
    private static final char[] HEX = "0123456789ABCDEF".toCharArray();

    /** The request headers a caller may not set: the HTTP layer writes them itself. */
    private static final Set<String> RESTRICTED_HEADERS = restrictedHeaders();

    private static final int UNBOUNDED = Integer.MAX_VALUE;

    private final XRoadRestConfig config;
    private final MessageLogSink log;
    private final HttpClient http;

    public XRoadRestClient(XRoadRestConfig config) {
        this(config, MessageLogSink.NOOP);
    }

    public XRoadRestClient(XRoadRestConfig config, MessageLogSink log) {
        this(config, log, null);
    }

    /**
     * @param http the Apache HttpClient 5 (classic) client to send with — for a caller that needs
     *     its own TLS setup or wants connections kept alive between calls, or a test. Its own
     *     connect timeout applies instead of {@link XRoadRestConfig#connectTimeout()}, and its own
     *     retry, redirect and content-decoding settings apply too. <b>Build its connection manager
     *     with {@link #utf8ConnectionFactory()}</b>: the header charset belongs to the connection,
     *     and a client built without it writes {@code päš} as the bytes {@code 70 E4 3F}. {@code
     *     null} builds the default client described on the class.
     */
    public XRoadRestClient(XRoadRestConfig config, MessageLogSink log, HttpClient http) {
        if (config == null) throw new IllegalArgumentException("config is required");
        this.config = config;
        this.log = log == null ? MessageLogSink.NOOP : log;
        this.http = http != null ? http : defaultHttpClient(config);
    }

    /**
     * The connection factory that makes an Apache client write and read header values as UTF-8.
     * For a caller that builds its own client:
     *
     * <pre>{@code
     * HttpClients.custom()
     *     .setConnectionManager(PoolingHttpClientConnectionManagerBuilder.create()
     *         .setConnectionFactory(XRoadRestClient.utf8ConnectionFactory())
     *         .build())
     *     .disableAutomaticRetries()
     *     .build();
     * }</pre>
     */
    public static HttpConnectionFactory<ManagedHttpClientConnection> utf8ConnectionFactory() {
        return ManagedHttpClientConnectionFactory.builder()
                .charCodingConfig(CharCodingConfig.custom()
                        .setCharset(StandardCharsets.UTF_8)
                        .setMalformedInputAction(CodingErrorAction.REPLACE)
                        .setUnmappableInputAction(CodingErrorAction.REPLACE)
                        .build())
                .build();
    }

    /**
     * HTTP/1.1, the configured connect timeout, the JVM's default TLS context and proxy selector
     * (what the JDK client used before), and nothing done on the caller's behalf — see the class
     * comment. Connections are not kept alive: the transport has no {@code close()}, and an idle
     * pooled connection would outlive a client built for one call.
     */
    private static HttpClient defaultHttpClient(XRoadRestConfig config) {
        return HttpClients.custom()
                .setConnectionManager(PoolingHttpClientConnectionManagerBuilder.create()
                        .setConnectionFactory(utf8ConnectionFactory())
                        .setDefaultConnectionConfig(ConnectionConfig.custom()
                                .setConnectTimeout(timeout(config.connectTimeout()))
                                .setSocketTimeout(timeout(config.readTimeout()))
                                .build())
                        .setMaxConnTotal(UNBOUNDED)
                        .setMaxConnPerRoute(UNBOUNDED)
                        .useSystemProperties()
                        .build())
                .useSystemProperties()
                .setConnectionReuseStrategy((request, response, context) -> false)
                .disableAutomaticRetries()
                .disableRedirectHandling()
                .disableCookieManagement()
                .disableAuthCaching()
                .disableContentCompression()
                .build();
    }

    /**
     * Send {@code request} to {@code service} and return whatever the server answered.
     *
     * <p>{@link XRoadServiceId#serviceVersion()} is not part of a REST service address and is
     * ignored; a version, where a service has one, belongs in the path.
     *
     * @throws XRoadRestException when no answer was obtained: timeout, unreachable, other I/O
     * @throws IllegalArgumentException when the service id or the request cannot be addressed
     */
    public XRoadRestResponse send(XRoadServiceId service, XRoadRestRequest request) {
        if (request == null) throw new IllegalArgumentException("request is required");
        URI uri = uri(service, request);
        String xRoadId = UUID.randomUUID().toString();

        // Caller headers first, then the transport's own, so the transport wins a name clash.
        Map<String, String> headers = new TreeMap<>(String.CASE_INSENSITIVE_ORDER);
        headers.putAll(request.headers());
        put(headers, HEADER_ID, xRoadId);
        if (config.sendClientHeader()) put(headers, HEADER_CLIENT, clientHeader());
        if (config.hasBearerToken()) put(headers, config.bearerHeader(), "Bearer " + config.bearerToken());

        headers.forEach(XRoadRestClient::checkHeader);

        byte[] body = request.body();
        HttpUriRequestBase httpRequest = new HttpUriRequestBase(request.method(), uri);
        httpRequest.setConfig(RequestConfig.copy(requestDefaults())
                .setResponseTimeout(timeout(config.readTimeout()))
                .build());
        if (body != null) httpRequest.setEntity(new ByteArrayEntity(body, null));
        headers.forEach(httpRequest::setHeader);

        Set<String> hidden = hiddenHeaders(request);
        String requestText = requestText(request.method(), uri, headers, body, hidden);
        String responseText = null;
        boolean ok = false;
        try {
            Answer answer = exchange(httpRequest, xRoadId);
            XRoadRestResponse response =
                    new XRoadRestResponse(answer.status(), answer.headers(), answer.body(), xRoadId);
            responseText = responseText(response, hidden);
            ok = response.isSuccessful();
            return response;
        } finally {
            log.record(service, xRoadId, requestText, responseText, ok);
        }
    }

    /**
     * The full address {@code request} is sent to for {@code service}: path segments and query
     * percent-encoded, the service version left out.
     */
    public URI uri(XRoadServiceId service, XRoadRestRequest request) {
        if (service == null) throw new IllegalArgumentException("service is required");
        String base = config.baseUri().toString();
        while (base.endsWith("/")) base = base.substring(0, base.length() - 1);
        StringBuilder sb = new StringBuilder(base).append('/').append(PROTOCOL_VERSION);
        segment(sb, service.xRoadInstance(), "service xRoadInstance");
        segment(sb, service.memberClass(), "service memberClass");
        segment(sb, service.memberCode(), "service memberCode");
        segment(sb, service.subsystemCode(), "service subsystemCode");
        segment(sb, service.serviceCode(), "service serviceCode");

        String path = request.path();
        if (!path.isEmpty()) {
            for (String part : (path.startsWith("/") ? path.substring(1) : path).split("/", -1)) {
                // A dot segment would let a value interpolated into the path climb out of the service.
                if (part.equals(".") || part.equals("..")) {
                    throw new IllegalArgumentException("path must not contain '.' or '..' segments");
                }
                sb.append('/').append(encode(part, PATH_SEGMENT_EXTRA));
            }
        }
        char separator = '?';
        for (XRoadRestRequest.QueryParam param : request.query()) {
            sb.append(separator).append(encode(param.name(), ""));
            if (param.value() != null) sb.append('=').append(encode(param.value(), ""));
            separator = '&';
        }
        return URI.create(sb.toString());
    }

    /** The request settings an injected client was built with, so only the read timeout is replaced. */
    private RequestConfig requestDefaults() {
        RequestConfig defaults = http instanceof Configurable configurable ? configurable.getConfig() : null;
        return defaults == null ? RequestConfig.DEFAULT : defaults;
    }

    /** What the server answered, read to the end. */
    private record Answer(int status, Map<String, List<String>> headers, byte[] body) {}

    /**
     * The read timeout bounds each wait for bytes, so a server that keeps trickling an answer would
     * hold the caller for as long as it likes. The whole exchange is therefore also bounded by
     * connect + read timeout: it runs on a thread of its own, and the caller stops waiting — and
     * the connection is dropped — when that deadline passes.
     */
    private Answer exchange(HttpUriRequestBase httpRequest, String xRoadId) {
        CompletableFuture<Answer> pending = new CompletableFuture<>();
        Thread.ofVirtual().name("xroad-rest-" + xRoadId).start(() -> {
            try {
                pending.complete(http.execute(httpRequest, XRoadRestClient::read));
            } catch (Throwable t) {
                pending.completeExceptionally(t);
            }
        });
        long deadlineNanos = config.connectTimeout().plus(config.readTimeout()).toNanos();
        try {
            return pending.get(deadlineNanos, TimeUnit.NANOSECONDS);
        } catch (TimeoutException e) {
            httpRequest.cancel();
            throw new XRoadRestException(Failure.TIMEOUT, "X-Road REST call timed out", xRoadId, e);
        } catch (InterruptedException e) {
            httpRequest.cancel();
            Thread.currentThread().interrupt();
            throw new XRoadRestException(Failure.IO, "X-Road REST call interrupted", xRoadId, e);
        } catch (ExecutionException e) {
            Throwable cause = e.getCause() == null ? e : e.getCause();
            Failure failure = classify(cause);
            String message = switch (failure) {
                case TIMEOUT -> "X-Road REST call timed out";
                case UNREACHABLE -> "X-Road security server is unreachable";
                case IO -> "X-Road REST call failed";
            };
            throw new XRoadRestException(failure, message, xRoadId, cause);
        }
    }

    private static Answer read(ClassicHttpResponse response) throws IOException {
        Map<String, List<String>> headers = new TreeMap<>(String.CASE_INSENSITIVE_ORDER);
        for (Header header : response.getHeaders()) {
            headers.computeIfAbsent(header.getName(), name -> new ArrayList<>())
                    .add(header.getValue() == null ? "" : header.getValue());
        }
        HttpEntity entity = response.getEntity();
        return new Answer(response.getCode(), headers, entity == null ? new byte[0] : EntityUtils.toByteArray(entity));
    }

    /** Timeout, unreachable, or any other I/O failure — looking through wrapping exceptions. */
    private static Failure classify(Throwable failure) {
        for (Throwable t = failure; t != null; t = t.getCause() == t ? null : t.getCause()) {
            // Covers Apache's ConnectTimeoutException too: it is a SocketTimeoutException.
            if (t instanceof SocketTimeoutException || t instanceof ConnectionRequestTimeoutException) {
                return Failure.TIMEOUT;
            }
            if (t instanceof ConnectException
                    || t instanceof NoRouteToHostException
                    || t instanceof UnknownHostException
                    || t instanceof UnresolvedAddressException) {
                return Failure.UNREACHABLE;
            }
        }
        return Failure.IO;
    }

    /** A zero timeout means "wait forever" to the HTTP client, so a sub-millisecond one is rounded up. */
    private static Timeout timeout(Duration duration) {
        return Timeout.ofMilliseconds(Math.max(1, duration.toMillis()));
    }

    /**
     * What the JDK client refused before the move to Apache HttpClient, which would send it: a name
     * that is not an HTTP token, a header the HTTP layer writes itself, and a value with a control
     * character in it (a line break would start a header of the caller's choosing).
     */
    private static void checkHeader(String name, String value) {
        for (int i = 0; i < name.length(); i++) {
            char c = name.charAt(i);
            boolean tokenChar = (c >= 'A' && c <= 'Z')
                    || (c >= 'a' && c <= 'z')
                    || (c >= '0' && c <= '9')
                    || "!#$%&'*+-.^_`|~".indexOf(c) >= 0;
            if (!tokenChar) throw new IllegalArgumentException("invalid header name: \"" + name + "\"");
        }
        if (RESTRICTED_HEADERS.contains(name)) {
            throw new IllegalArgumentException("restricted header name: \"" + name + "\"");
        }
        for (int i = 0; i < value.length(); i++) {
            char c = value.charAt(i);
            if ((c < 0x20 && c != '\t') || c == 0x7F) {
                throw new IllegalArgumentException("header " + name + " carries a control character");
            }
        }
    }

    private static Set<String> restrictedHeaders() {
        Set<String> names = new TreeSet<>(String.CASE_INSENSITIVE_ORDER);
        names.addAll(List.of("Connection", "Content-Length", "Expect", "Host", "Upgrade"));
        return names;
    }

    private String clientHeader() {
        XRoadClientId client = config.client();
        return required(client.xRoadInstance(), "client xRoadInstance")
                + '/'
                + required(client.memberClass(), "client memberClass")
                + '/'
                + required(client.memberCode(), "client memberCode")
                + '/'
                + required(client.subsystemCode(), "client subsystemCode");
    }

    /** Header names whose values never reach the integration log. */
    private Set<String> hiddenHeaders(XRoadRestRequest request) {
        Set<String> hidden = new TreeSet<>(String.CASE_INSENSITIVE_ORDER);
        hidden.add("Authorization");
        hidden.add("Proxy-Authorization");
        hidden.add(config.bearerHeader());
        hidden.addAll(request.redactedHeaders());
        return hidden;
    }

    private static String requestText(
            String method, URI uri, Map<String, String> headers, byte[] body, Set<String> hidden) {
        StringBuilder sb = new StringBuilder(256).append(method).append(' ').append(uri);
        headers.forEach((name, value) -> headerLine(sb, name, value, hidden));
        return withBody(sb, body);
    }

    private static String responseText(XRoadRestResponse response, Set<String> hidden) {
        StringBuilder sb = new StringBuilder(256).append("HTTP ").append(response.status());
        for (Map.Entry<String, List<String>> header : response.headers().entrySet()) {
            for (String value : header.getValue()) headerLine(sb, header.getKey(), value, hidden);
        }
        return withBody(sb, response.body());
    }

    private static void headerLine(StringBuilder sb, String name, String value, Set<String> hidden) {
        sb.append('\n').append(name).append(": ").append(hidden.contains(name) ? REDACTED : value);
    }

    private static String withBody(StringBuilder sb, byte[] body) {
        if (body != null && body.length > 0) {
            sb.append("\n\n").append(new String(body, StandardCharsets.UTF_8));
        }
        return sb.toString();
    }

    /** Replaces a same-named header whatever its case, so the transport's spelling is the one sent. */
    private static void put(Map<String, String> headers, String name, String value) {
        headers.remove(name);
        headers.put(name, value);
    }

    private static void segment(StringBuilder sb, String value, String what) {
        sb.append('/').append(encode(required(value, what), PATH_SEGMENT_EXTRA));
    }

    private static String required(String value, String what) {
        if (value == null || value.isBlank()) throw new IllegalArgumentException(what + " is required");
        return value;
    }

    /** Percent-encodes everything but the RFC 3986 unreserved characters and {@code extraAllowed}. */
    private static String encode(String value, String extraAllowed) {
        StringBuilder sb = new StringBuilder(value.length() + 8);
        for (byte b : value.getBytes(StandardCharsets.UTF_8)) {
            int c = b & 0xFF;
            boolean literal = (c >= 'A' && c <= 'Z')
                    || (c >= 'a' && c <= 'z')
                    || (c >= '0' && c <= '9')
                    || c == '-'
                    || c == '.'
                    || c == '_'
                    || c == '~'
                    || (c < 0x80 && extraAllowed.indexOf(c) >= 0);
            if (literal) {
                sb.append((char) c);
            } else {
                sb.append('%').append(HEX[c >> 4]).append(HEX[c & 0x0F]);
            }
        }
        return sb.toString();
    }
}
