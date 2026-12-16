package org.helex.forge.xroad;

import static org.assertj.core.api.Assertions.assertThat;

import com.sun.net.httpserver.HttpServer;
import java.net.InetSocketAddress;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import org.junit.jupiter.api.Test;

/**
 * Verifies the managed-proxy transport variant: {@link XRoadClient} forwards the transport bearer in
 * the configured header when the config carries a token, and sends none otherwise (classic mTLS
 * transport). Every request header is captured server-side, so the assertions do not depend on
 * response binding — and a configured header name is asserted together with the absence of
 * {@code Authorization}, which is what a hardcoded header name would fail on.
 */
class XRoadClientTest {

    private static final XRoadClientId CLIENT = new XRoadClientId("ee-dev", "COM", "10000000", "APP");
    private static final XRoadServiceId SERVICE =
            new XRoadServiceId("ee-dev", "GOV", "74000091", "kirst", "kindlustatus", "v1");

    record Req(String isikukood) {}

    private static final String SOAP_RESPONSE =
            "<soapenv:Envelope xmlns:soapenv=\"http://schemas.xmlsoap.org/soap/envelope/\">"
                    + "<soapenv:Body><kindlustatus xmlns=\"http://kirst.x-road.eu\">false</kindlustatus>"
                    + "</soapenv:Body></soapenv:Envelope>";

    @Test
    void forwardsBearerTokenWhenPresent() throws Exception {
        Map<String, String> seen = new ConcurrentHashMap<>();
        HttpServer server = startStub(seen);
        try {
            XRoadClientConfig config =
                    new XRoadClientConfig(endpoint(server), CLIENT, "EMR").withBearerToken("test-token");
            call(config);
            assertThat(header(seen, "Authorization")).isEqualTo("Bearer test-token");
        } finally {
            server.stop(0);
        }
    }

    @Test
    void sendsNoAuthorizationHeaderWithoutToken() throws Exception {
        Map<String, String> seen = new ConcurrentHashMap<>();
        HttpServer server = startStub(seen);
        try {
            XRoadClientConfig config = new XRoadClientConfig(endpoint(server), CLIENT, "EMR");
            call(config);
            assertThat(header(seen, "Authorization")).isNull();
        } finally {
            server.stop(0);
        }
    }

    /**
     * A managed proxy that reads its own bearer from a header of its own (PAI moved to
     * {@code X-PAI-*} on 2026-11-17, and refuses the token in {@code Authorization} with 401). The
     * token must travel under the configured name and <em>nowhere else</em>: leaving it in
     * {@code Authorization} as well would hand the service behind the proxy a transport credential
     * in the header it reads its own token from.
     */
    @Test
    void forwardsBearerTokenInTheConfiguredHeader() throws Exception {
        Map<String, String> seen = new ConcurrentHashMap<>();
        HttpServer server = startStub(seen);
        try {
            XRoadClientConfig config = new XRoadClientConfig(endpoint(server), CLIENT, "EMR")
                    .withBearerToken("test-token", "X-PAI-Authorization");
            call(config);
            assertThat(header(seen, "X-PAI-Authorization")).isEqualTo("Bearer test-token");
            assertThat(header(seen, "Authorization")).isNull();
        } finally {
            server.stop(0);
        }
    }

    @Test
    void blankHeaderNameFallsBackToAuthorization() throws Exception {
        Map<String, String> seen = new ConcurrentHashMap<>();
        HttpServer server = startStub(seen);
        try {
            XRoadClientConfig config =
                    new XRoadClientConfig(endpoint(server), CLIENT, "EMR").withBearerToken("test-token", "  ");
            assertThat(config.bearerHeader()).isEqualTo(XRoadClientConfig.DEFAULT_BEARER_HEADER);
            call(config);
            assertThat(header(seen, "Authorization")).isEqualTo("Bearer test-token");
        } finally {
            server.stop(0);
        }
    }

    /** A config is logged far more easily than a header, so the token must not be in its text form. */
    @Test
    void toStringRedactsTheToken() {
        XRoadClientConfig config = new XRoadClientConfig(
                        URI.create("https://proxy.example/cgi-bin/consumer_proxy"), CLIENT, "EMR")
                .withBearerToken("super-secret", "X-PAI-Authorization");
        assertThat(config.toString()).doesNotContain("super-secret").contains("[REDACTED]", "X-PAI-Authorization");
        assertThat(new XRoadClientConfig(URI.create("https://proxy.example/x"), CLIENT, "EMR").toString())
                .contains("bearerToken=none");
    }

    /** Only the outbound request (header capture) is under test; response binding is out of scope. */
    private static void call(XRoadClientConfig config) {
        try {
            new XRoadClient(config).send(SERVICE, new Req("39001011234"), Object.class);
        } catch (RuntimeException ignored) {
            // response binding is not what this test asserts
        }
    }

    /** HTTP header names are case-insensitive; the stub keys them lowercase. */
    private static String header(Map<String, String> seen, String name) {
        return seen.get(name.toLowerCase(Locale.ROOT));
    }

    private static URI endpoint(HttpServer server) {
        return URI.create("http://localhost:" + server.getAddress().getPort() + "/cgi-bin/consumer_proxy");
    }

    private static HttpServer startStub(Map<String, String> headerSink) throws Exception {
        HttpServer server = HttpServer.create(new InetSocketAddress("localhost", 0), 0);
        server.createContext("/cgi-bin/consumer_proxy", exchange -> {
            exchange.getRequestHeaders().forEach((name, values) -> {
                if (!values.isEmpty()) {
                    headerSink.put(name.toLowerCase(Locale.ROOT), values.get(0));
                }
            });
            byte[] body = SOAP_RESPONSE.getBytes(StandardCharsets.UTF_8);
            exchange.getResponseHeaders().add("Content-Type", "text/xml; charset=UTF-8");
            exchange.sendResponseHeaders(200, body.length);
            exchange.getResponseBody().write(body);
            exchange.close();
        });
        server.start();
        return server;
    }
}
