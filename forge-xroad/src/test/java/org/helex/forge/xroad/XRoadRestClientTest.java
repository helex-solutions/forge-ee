package org.helex.forge.xroad;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.assertj.core.api.Assertions.catchThrowableOfType;

import com.sun.net.httpserver.Headers;
import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.net.ServerSocket;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.CountDownLatch;
import org.apache.hc.client5.http.config.ConnectionConfig;
import org.apache.hc.client5.http.impl.classic.CloseableHttpClient;
import org.apache.hc.client5.http.impl.classic.HttpClients;
import org.apache.hc.client5.http.impl.io.PoolingHttpClientConnectionManagerBuilder;
import org.helex.forge.xroad.XRoadRestException.Failure;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Timeout;

/**
 * {@link XRoadRestClient} against a JDK {@link HttpServer} stub: what goes on the wire (address,
 * query encoding, headers, body) is captured server-side, and what comes back (status, headers,
 * body, transport failures, the integration-log text) is asserted on the client side.
 *
 * <p>The class-wide timeout turns a call that never gives up (a lost deadline) into a failure
 * instead of a hung build.
 */
@Timeout(60)
class XRoadRestClientTest {

    private static final XRoadClientId CLIENT = new XRoadClientId("ee-dev", "COM", "10000000", "APP");
    private static final XRoadServiceId SERVICE = new XRoadServiceId("ee-dev", "GOV", "70009770", "tis", "mpi", null);
    private static final String TOKEN = "s3cr3t-proxy-token";

    /** One request as the stub saw it. */
    record Seen(String method, String rawPath, String rawQuery, String query, Headers headers, byte[] body) {
        String bodyText() {
            return new String(body, StandardCharsets.UTF_8);
        }
    }

    /** One exchange as the sink saw it. */
    record Logged(XRoadServiceId service, String xRoadId, String request, String response, boolean ok) {}

    private final List<Seen> seen = new CopyOnWriteArrayList<>();
    private final List<Logged> logged = new CopyOnWriteArrayList<>();
    private final List<Integer> remotePorts = new CopyOnWriteArrayList<>();
    private final CountDownLatch release = new CountDownLatch(1);
    private HttpServer server;

    private int status = 200;
    private String responseBody = "{\"resourceType\":\"Bundle\"}";

    /** Overrides {@link #answer} for the tests that need a stalling server. */
    private Responder responder = this::answer;

    interface Responder {
        void respond(HttpExchange exchange) throws IOException;
    }

    @BeforeEach
    void startStub() throws IOException {
        server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        server.createContext("/", exchange -> {
            remotePorts.add(exchange.getRemoteAddress().getPort());
            seen.add(new Seen(
                    exchange.getRequestMethod(),
                    exchange.getRequestURI().getRawPath(),
                    exchange.getRequestURI().getRawQuery(),
                    exchange.getRequestURI().getQuery(),
                    exchange.getRequestHeaders(),
                    exchange.getRequestBody().readAllBytes()));
            try {
                responder.respond(exchange);
            } finally {
                exchange.close();
            }
        });
        server.start();
    }

    @AfterEach
    void stopStub() {
        release.countDown();
        server.stop(0);
    }

    // ---- address ----

    @Test
    void addressesTheServiceWithoutAVersion() {
        client(config()).send(SERVICE, XRoadRestRequest.of("GET", "Patient/$lookup"));

        assertThat(seen).hasSize(1);
        assertThat(seen.get(0).method()).isEqualTo("GET");
        assertThat(seen.get(0).rawPath()).isEqualTo("/r1/ee-dev/GOV/70009770/tis/mpi/Patient/$lookup");
        assertThat(seen.get(0).rawQuery()).isNull();
    }

    @Test
    void ignoresAServiceVersionCarriedOverFromSoap() {
        XRoadServiceId versioned = SERVICE.withOperation("auth", "v1");

        client(config()).send(versioned, XRoadRestRequest.of("POST", "/v2/token"));

        assertThat(seen.get(0).rawPath()).isEqualTo("/r1/ee-dev/GOV/70009770/tis/auth/v2/token");
    }

    @Test
    void keepsABasePathAndDropsItsTrailingSlash() {
        XRoadRestConfig config = new XRoadRestConfig(URI.create(base() + "/xroad/"), CLIENT);

        client(config).send(SERVICE, XRoadRestRequest.of("GET", null));

        assertThat(seen.get(0).rawPath()).isEqualTo("/xroad/r1/ee-dev/GOV/70009770/tis/mpi");
    }

    @Test
    void percentEncodesPathSegments() {
        client(config()).send(SERVICE, XRoadRestRequest.of("GET", "Patient/a b%c|õ"));

        assertThat(seen.get(0).rawPath()).isEqualTo("/r1/ee-dev/GOV/70009770/tis/mpi/Patient/a%20b%25c%7C%C3%B5");
    }

    @Test
    void refusesDotSegmentsInThePath() {
        XRoadRestClient client = client(config());

        assertThatThrownBy(() -> client.send(SERVICE, XRoadRestRequest.of("GET", "Patient/../../auth/v2/token")))
                .isInstanceOf(IllegalArgumentException.class);
        assertThat(seen).isEmpty();
    }

    @Test
    void refusesAServiceIdWithAMissingPart() {
        XRoadRestClient client = client(config());
        XRoadServiceId noSubsystem = new XRoadServiceId("ee-dev", "GOV", "70009770", " ", "mpi", null);

        assertThatThrownBy(() -> client.send(noSubsystem, XRoadRestRequest.of("GET", "metadata")))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("subsystemCode");
        assertThat(seen).isEmpty();
    }

    @Test
    void percentEncodesQueryNamesAndValues() {
        client(config())
                .send(
                        SERVICE,
                        XRoadRestRequest.of("GET", "Patient")
                                .withQuery("identifier", "https://fhir.ee/sid/pid/est/ni|39001011234")
                                .withQuery("name", "Mari Mets & Co=1+1")
                                .withQuery("_summary", null)
                                .withQuery("name", "Õie"));

        assertThat(seen.get(0).rawQuery())
                .isEqualTo("identifier=https%3A%2F%2Ffhir.ee%2Fsid%2Fpid%2Fest%2Fni%7C39001011234"
                        + "&name=Mari%20Mets%20%26%20Co%3D1%2B1"
                        + "&_summary"
                        + "&name=%C3%95ie");
        // ...and it decodes back to what the caller passed.
        assertThat(seen.get(0).query())
                .isEqualTo("identifier=https://fhir.ee/sid/pid/est/ni|39001011234"
                        + "&name=Mari Mets & Co=1+1&_summary&name=Õie");
    }

    // ---- headers ----

    @Test
    void sendsANewXRoadIdOnEveryCallAndReturnsIt() {
        XRoadRestClient client = client(config());

        XRoadRestResponse first = client.send(SERVICE, XRoadRestRequest.of("GET", "metadata"));
        XRoadRestResponse second = client.send(SERVICE, XRoadRestRequest.of("GET", "metadata"));

        assertThat(first.xRoadId()).isEqualTo(seen.get(0).headers().getFirst("X-Road-Id"));
        assertThat(second.xRoadId()).isEqualTo(seen.get(1).headers().getFirst("X-Road-Id"));
        assertThat(first.xRoadId()).isNotEqualTo(second.xRoadId());
        assertThat(UUID.fromString(first.xRoadId())).isNotNull();
    }

    @Test
    void aCallerCannotChooseTheXRoadId() {
        XRoadRestResponse response = client(config())
                .send(SERVICE, XRoadRestRequest.of("GET", "metadata").withHeader("x-road-id", "chosen-by-caller"));

        assertThat(seen.get(0).headers().get("X-Road-Id")).containsExactly(response.xRoadId());
        assertThat(response.xRoadId()).isNotEqualTo("chosen-by-caller");
    }

    @Test
    void sendsTheClientHeaderWhenConfigured() {
        client(config().withSendClientHeader(true)).send(SERVICE, XRoadRestRequest.of("GET", "metadata"));

        assertThat(seen.get(0).headers().getFirst("X-Road-Client")).isEqualTo("ee-dev/COM/10000000/APP");
    }

    @Test
    void leavesTheClientHeaderOutWhenConfiguredOff() {
        client(config().withSendClientHeader(false)).send(SERVICE, XRoadRestRequest.of("GET", "metadata"));

        assertThat(seen.get(0).headers().containsKey("X-Road-Client")).isFalse();
    }

    @Test
    void sendsTheBearerTokenInAuthorizationByDefault() {
        client(config().withBearerToken(TOKEN)).send(SERVICE, XRoadRestRequest.of("GET", "metadata"));

        assertThat(seen.get(0).headers().getFirst("Authorization")).isEqualTo("Bearer " + TOKEN);
    }

    @Test
    void sendsTheBearerTokenInTheConfiguredHeader() {
        client(config().withBearerToken(TOKEN, "X-Proxy-Authorization"))
                .send(SERVICE, XRoadRestRequest.of("GET", "metadata").withHeader("Authorization", "Bearer tis-token"));

        assertThat(seen.get(0).headers().getFirst("X-Proxy-Authorization")).isEqualTo("Bearer " + TOKEN);
        // The default header stays free for the caller's own token.
        assertThat(seen.get(0).headers().getFirst("Authorization")).isEqualTo("Bearer tis-token");
    }

    @Test
    void sendsNoBearerHeaderWithoutAToken() {
        client(config()).send(SERVICE, XRoadRestRequest.of("GET", "metadata"));

        assertThat(seen.get(0).headers().containsKey("Authorization")).isFalse();
    }

    @Test
    void passesExtraHeadersThrough() {
        client(config())
                .send(
                        SERVICE,
                        XRoadRestRequest.of("GET", "metadata")
                                .withHeader("X-Road-Issue", "patient lookup")
                                .withHeader("Accept", "application/fhir+json"));

        assertThat(seen.get(0).headers().getFirst("Accept")).isEqualTo("application/fhir+json");
        assertThat(seen.get(0).headers().getFirst("X-Road-Issue")).isEqualTo("patient lookup");
    }

    // ---- body and status ----

    @Test
    void roundTripsTheBodyBothWays() {
        String requestJson = "{\"user\":{\"personalCode\":\"39001011234\"},\"role\":\"õde\"}";
        responseBody = "{\"accessToken\":\"abc\",\"note\":\"käes\"}";
        responder = exchange -> {
            exchange.getResponseHeaders().add("Content-Type", "application/json");
            exchange.getResponseHeaders().add("X-Road-Request-Hash", "hash-1");
            answer(exchange);
        };

        XRoadRestResponse response = client(config())
                .send(
                        SERVICE,
                        XRoadRestRequest.of("post", "v2/token")
                                .withHeader("Content-Type", "application/json")
                                .withBody(requestJson));

        assertThat(seen.get(0).method()).isEqualTo("POST");
        assertThat(seen.get(0).bodyText()).isEqualTo(requestJson);
        assertThat(seen.get(0).headers().getFirst("Content-Type")).isEqualTo("application/json");
        assertThat(response.status()).isEqualTo(200);
        assertThat(response.isSuccessful()).isTrue();
        assertThat(response.body()).isEqualTo(responseBody.getBytes(StandardCharsets.UTF_8));
        assertThat(response.bodyText()).isEqualTo(responseBody);
        assertThat(response.header("content-type")).isEqualTo("application/json");
        assertThat(response.header("x-road-request-hash")).isEqualTo("hash-1");
        assertThat(response.header("X-Absent")).isNull();
    }

    @Test
    void sendsBinaryBodiesUntouched() {
        byte[] bytes = {0, (byte) 0xFF, 0x10, (byte) 0x80};

        client(config()).send(SERVICE, XRoadRestRequest.of("PUT", "Binary/1").withBody(bytes));

        assertThat(seen.get(0).body()).isEqualTo(bytes);
        assertThat(seen.get(0).headers().getFirst("Content-Length")).isEqualTo("4");
    }

    @Test
    void returnsANon2xxAnswerInsteadOfThrowing() {
        status = 404;
        responseBody = "{\"resourceType\":\"OperationOutcome\"}";
        XRoadRestResponse notFound = client(config()).send(SERVICE, XRoadRestRequest.of("GET", "Patient/x"));

        status = 500;
        responseBody = "{\"type\":\"Server.ServerProxy.AccessDenied\"}";
        XRoadRestResponse fault = client(config()).send(SERVICE, XRoadRestRequest.of("GET", "Patient/x"));

        assertThat(notFound.status()).isEqualTo(404);
        assertThat(notFound.isSuccessful()).isFalse();
        assertThat(notFound.bodyText()).isEqualTo("{\"resourceType\":\"OperationOutcome\"}");
        assertThat(fault.status()).isEqualTo(500);
        assertThat(fault.bodyText()).contains("AccessDenied");
        assertThat(logged).extracting(Logged::ok).containsExactly(false, false);
    }

    // ---- transport failures ----

    @Test
    void reportsAReadTimeoutAsTimeout() {
        responder = exchange -> awaitRelease();
        XRoadRestClient client = client(config().withTimeouts(Duration.ofSeconds(5), Duration.ofMillis(300)));

        XRoadRestException thrown = catchThrowableOfType(
                XRoadRestException.class, () -> client.send(SERVICE, XRoadRestRequest.of("GET", "metadata")));

        assertThat(thrown).isNotNull();
        assertThat(thrown.failure()).isEqualTo(Failure.TIMEOUT);
        assertThat(thrown.xRoadId()).isEqualTo(seen.get(0).headers().getFirst("X-Road-Id"));
        assertThat(thrown.faultCode()).isNull();
    }

    @Test
    void reportsAStalledBodyAsTimeout() {
        responder = exchange -> {
            exchange.sendResponseHeaders(200, 100);
            OutputStream out = exchange.getResponseBody();
            out.write("{\"partial\":".getBytes(StandardCharsets.UTF_8));
            out.flush();
            awaitRelease();
        };
        XRoadRestClient client = client(config().withTimeouts(Duration.ofMillis(200), Duration.ofMillis(300)));

        XRoadRestException thrown = catchThrowableOfType(
                XRoadRestException.class, () -> client.send(SERVICE, XRoadRestRequest.of("GET", "metadata")));

        assertThat(thrown).isNotNull();
        assertThat(thrown.failure()).isEqualTo(Failure.TIMEOUT);
    }

    @Test
    void reportsARefusedConnectionAsUnreachable() throws IOException {
        int closedPort;
        try (ServerSocket socket = new ServerSocket(0)) {
            closedPort = socket.getLocalPort();
        }
        XRoadRestConfig config = new XRoadRestConfig(URI.create("http://127.0.0.1:" + closedPort), CLIENT);
        XRoadRestClient client = client(config);

        XRoadRestException thrown = catchThrowableOfType(
                XRoadRestException.class, () -> client.send(SERVICE, XRoadRestRequest.of("GET", "metadata")));

        assertThat(thrown).isNotNull();
        assertThat(thrown.failure()).isEqualTo(Failure.UNREACHABLE);
        assertThat(UUID.fromString(thrown.xRoadId())).isNotNull();
        assertThat(seen).isEmpty();
        // The failed exchange is still logged: request text, no response, not ok.
        assertThat(logged).hasSize(1);
        assertThat(logged.get(0).xRoadId()).isEqualTo(thrown.xRoadId());
        assertThat(logged.get(0).request()).startsWith("GET http://127.0.0.1:" + closedPort + "/r1/");
        assertThat(logged.get(0).response()).isNull();
        assertThat(logged.get(0).ok()).isFalse();
    }

    @Test
    void reportsATricklingBodyAsTimeoutAtTheOverallDeadline() {
        // Every byte arrives well inside the read timeout, so only the overall deadline
        // (connect + read = 500 ms) can end this call.
        responder = exchange -> {
            exchange.sendResponseHeaders(200, 10_000);
            OutputStream out = exchange.getResponseBody();
            try {
                while (release.getCount() > 0) {
                    out.write('x');
                    out.flush();
                    Thread.sleep(50);
                }
            } catch (IOException clientGaveUp) {
                // expected: the transport drops the connection at the deadline
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        };
        XRoadRestClient client = client(config().withTimeouts(Duration.ofMillis(200), Duration.ofMillis(300)));

        long started = System.nanoTime();
        XRoadRestException thrown = catchThrowableOfType(
                XRoadRestException.class, () -> client.send(SERVICE, XRoadRestRequest.of("GET", "metadata")));
        Duration took = Duration.ofNanos(System.nanoTime() - started);

        assertThat(thrown).isNotNull();
        assertThat(thrown.failure()).isEqualTo(Failure.TIMEOUT);
        assertThat(took).isGreaterThanOrEqualTo(Duration.ofMillis(500)).isLessThan(Duration.ofSeconds(10));
        assertThat(logged).hasSize(1);
        assertThat(logged.get(0).response()).isNull();
    }

    @Test
    void sendsThroughAnInjectedHttpClient() throws IOException {
        // Its own connect timeout applies; the config's is only used for the client built by default.
        try (CloseableHttpClient injected = HttpClients.custom()
                .setConnectionManager(PoolingHttpClientConnectionManagerBuilder.create()
                        .setConnectionFactory(XRoadRestClient.utf8ConnectionFactory())
                        .setDefaultConnectionConfig(ConnectionConfig.custom()
                                .setConnectTimeout(org.apache.hc.core5.util.Timeout.ofSeconds(2))
                                .build())
                        .build())
                .setUserAgent("injected-by-the-test")
                .build()) {

            XRoadRestResponse response = new XRoadRestClient(config(), MessageLogSink.NOOP, injected)
                    .send(SERVICE, XRoadRestRequest.of("GET", "metadata"));

            assertThat(response.status()).isEqualTo(200);
            assertThat(seen).hasSize(1);
            // ...and it is that client, not one built by default, that sent the request.
            assertThat(seen.get(0).headers().getFirst("User-Agent")).isEqualTo("injected-by-the-test");
        }
    }

    // ---- nothing done on the caller's behalf ----

    @Test
    void returnsARedirectInsteadOfFollowingIt() {
        status = 302;
        responder = exchange -> {
            exchange.getResponseHeaders().add("Location", base() + "/elsewhere");
            answer(exchange);
        };

        XRoadRestResponse response = client(config()).send(SERVICE, XRoadRestRequest.of("GET", "metadata"));

        assertThat(response.status()).isEqualTo(302);
        assertThat(response.header("Location")).isEqualTo(base() + "/elsewhere");
        assertThat(seen).hasSize(1);
    }

    @Test
    void doesNotRepeatACallTheServerRefused() {
        // A second attempt would go out under the same X-Road-Id.
        status = 503;
        responder = exchange -> {
            exchange.getResponseHeaders().add("Retry-After", "0");
            answer(exchange);
        };

        XRoadRestResponse response = client(config()).send(SERVICE, XRoadRestRequest.of("GET", "metadata"));

        assertThat(response.status()).isEqualTo(503);
        assertThat(seen).hasSize(1);
    }

    @Test
    void doesNotAskForOrDecodeACompressedAnswer() {
        byte[] notReallyGzip = {0x1f, (byte) 0x8b, 0x08, 0x00};
        responder = exchange -> {
            exchange.getResponseHeaders().add("Content-Encoding", "gzip");
            exchange.sendResponseHeaders(200, notReallyGzip.length);
            exchange.getResponseBody().write(notReallyGzip);
        };

        XRoadRestResponse response = client(config()).send(SERVICE, XRoadRestRequest.of("GET", "metadata"));

        assertThat(seen.get(0).headers().containsKey("Accept-Encoding")).isFalse();
        assertThat(response.header("Content-Encoding")).isEqualTo("gzip");
        assertThat(response.body()).isEqualTo(notReallyGzip);
    }

    @Test
    void opensAConnectionPerCall() {
        XRoadRestClient client = client(config());

        client.send(SERVICE, XRoadRestRequest.of("GET", "metadata"));
        client.send(SERVICE, XRoadRestRequest.of("GET", "metadata"));

        assertThat(remotePorts).hasSize(2).doesNotHaveDuplicates();
    }

    @Test
    void refusesAHeaderTheHttpLayerWouldMisread() {
        XRoadRestClient client = client(config());
        XRoadRestRequest request = XRoadRestRequest.of("GET", "metadata");

        assertThatThrownBy(() -> client.send(SERVICE, request.withHeader("X-Road-Issue", "reason\r\nX-Injected: 1")))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("X-Road-Issue")
                .hasMessageNotContaining("X-Injected");
        assertThatThrownBy(() -> client.send(SERVICE, request.withHeader("X Road Issue", "reason")))
                .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> client.send(SERVICE, request.withHeader("content-length", "4")))
                .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> client.send(SERVICE, request.withHeader("Host", "elsewhere.example")))
                .isInstanceOf(IllegalArgumentException.class);
        assertThat(seen).isEmpty();
        assertThat(logged).isEmpty();
    }

    // ---- integration log ----

    @Test
    void handsTheExchangeToTheSinkAsText() {
        responseBody = "{\"resourceType\":\"Patient\"}";
        responder = exchange -> {
            exchange.getResponseHeaders().add("Content-Type", "application/fhir+json");
            answer(exchange);
        };

        XRoadRestResponse response = client(config())
                .send(
                        SERVICE,
                        XRoadRestRequest.of("POST", "Patient/$lookup")
                                .withQuery("source", "rr")
                                .withHeader("Content-Type", "application/fhir+json")
                                .withBody("{\"resourceType\":\"Parameters\"}"));

        assertThat(logged).hasSize(1);
        Logged entry = logged.get(0);
        assertThat(entry.service()).isEqualTo(SERVICE);
        assertThat(entry.xRoadId()).isEqualTo(response.xRoadId());
        assertThat(entry.ok()).isTrue();
        assertThat(entry.request())
                .isEqualTo("POST " + base() + "/r1/ee-dev/GOV/70009770/tis/mpi/Patient/$lookup?source=rr\n"
                        + "Content-Type: application/fhir+json\n"
                        + "X-Road-Client: ee-dev/COM/10000000/APP\n"
                        + "X-Road-Id: " + response.xRoadId() + "\n"
                        + "\n"
                        + "{\"resourceType\":\"Parameters\"}");
        assertThat(entry.response()).startsWith("HTTP 200\n");
        assertThat(entry.response()).containsIgnoringCase("\ncontent-type: application/fhir+json\n");
        assertThat(entry.response()).endsWith("\n\n{\"resourceType\":\"Patient\"}");
    }

    @Test
    void hidesTheTransportBearerTokenFromTheSink() {
        client(config().withBearerToken(TOKEN)).send(SERVICE, XRoadRestRequest.of("GET", "metadata"));
        client(config().withBearerToken(TOKEN, "X-Proxy-Authorization"))
                .send(SERVICE, XRoadRestRequest.of("GET", "metadata"));

        // The token did go out on the wire...
        assertThat(seen.get(0).headers().getFirst("Authorization")).isEqualTo("Bearer " + TOKEN);
        assertThat(seen.get(1).headers().getFirst("X-Proxy-Authorization")).isEqualTo("Bearer " + TOKEN);
        // ...and the log names the header without its value.
        assertThat(logged).hasSize(2);
        assertThat(logged.get(0).request()).contains("\nAuthorization: [REDACTED]");
        assertThat(logged.get(1).request()).contains("\nX-Proxy-Authorization: [REDACTED]");
        assertThat(logged).allSatisfy(entry -> {
            assertThat(entry.request()).doesNotContain(TOKEN);
            assertThat(entry.response()).doesNotContain(TOKEN);
        });
    }

    @Test
    void hidesHeadersTheCallerNamesFromTheSink() {
        responder = exchange -> {
            exchange.getResponseHeaders().add("X-Tis-Token", "tis-token-echoed");
            answer(exchange);
        };

        client(config().withBearerToken(TOKEN, "X-Proxy-Authorization"))
                .send(
                        SERVICE,
                        XRoadRestRequest.of("GET", "metadata")
                                .withHeader("X-Tis-Token", "tis-token-sent")
                                .withHeader("Authorization", "Bearer caller-token")
                                .withHeader("X-Road-Issue", "reason")
                                .withRedactedHeader("x-tis-token"));

        assertThat(seen.get(0).headers().getFirst("X-Tis-Token")).isEqualTo("tis-token-sent");
        Logged entry = logged.get(0);
        assertThat(entry.request()).contains("\nX-Tis-Token: [REDACTED]");
        // Authorization is hidden even when it is the caller's, not the transport's.
        assertThat(entry.request()).contains("\nAuthorization: [REDACTED]");
        assertThat(entry.request()).contains("\nX-Road-Issue: reason");
        assertThat(entry.request()).doesNotContain("tis-token-sent").doesNotContain("caller-token");
        assertThat(entry.response()).containsIgnoringCase("\nx-tis-token: [REDACTED]");
        assertThat(entry.response()).doesNotContain("tis-token-echoed");
    }

    @Test
    void aFourArgumentSinkStillReceivesRestExchanges() {
        List<String> requests = new ArrayList<>();
        MessageLogSink soapStyle = (service, request, response, ok) -> requests.add(request);

        new XRoadRestClient(config(), soapStyle).send(SERVICE, XRoadRestRequest.of("GET", "metadata"));

        assertThat(requests).hasSize(1);
        assertThat(requests.get(0)).startsWith("GET " + base() + "/r1/ee-dev/GOV/70009770/tis/mpi/metadata");
    }

    // ---- config ----

    @Test
    void configDefaultsAndValidation() {
        XRoadRestConfig config = new XRoadRestConfig(URI.create("https://ss.example"), CLIENT);

        assertThat(config.connectTimeout()).isEqualTo(Duration.ofSeconds(10));
        assertThat(config.readTimeout()).isEqualTo(Duration.ofSeconds(30));
        assertThat(config.bearerHeader()).isEqualTo("Authorization");
        assertThat(config.bearerToken()).isNull();
        assertThat(config.hasBearerToken()).isFalse();
        assertThat(config.sendClientHeader()).isTrue();
        assertThat(config.withBearerToken(TOKEN, " ").bearerHeader()).isEqualTo("Authorization");
        assertThat(config.withBearerToken(TOKEN).toString()).doesNotContain(TOKEN);

        assertThatThrownBy(() -> new XRoadRestConfig(null, CLIENT)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new XRoadRestConfig(URI.create("/relative"), CLIENT))
                .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new XRoadRestConfig(URI.create("https://ss.example?x=1"), CLIENT))
                .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new XRoadRestConfig(URI.create("https://ss.example"), null))
                .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> config.withTimeouts(Duration.ZERO, null)).isInstanceOf(IllegalArgumentException.class);
    }

    // ---- stub ----

    private String base() {
        return "http://127.0.0.1:" + server.getAddress().getPort();
    }

    private XRoadRestConfig config() {
        return new XRoadRestConfig(URI.create(base()), CLIENT);
    }

    private XRoadRestClient client(XRoadRestConfig config) {
        return new XRoadRestClient(config, new MessageLogSink() {
            @Override
            public void record(XRoadServiceId service, String requestXml, String responseXml, boolean ok) {
                throw new AssertionError("the REST transport reports through the five-argument record");
            }

            @Override
            public void record(XRoadServiceId service, String xRoadId, String request, String response, boolean ok) {
                logged.add(new Logged(service, xRoadId, request, response, ok));
            }
        });
    }

    private void answer(HttpExchange exchange) throws IOException {
        byte[] body = responseBody.getBytes(StandardCharsets.UTF_8);
        exchange.sendResponseHeaders(status, body.length);
        exchange.getResponseBody().write(body);
    }

    /** Holds the exchange open until the test ends, so the client is the one to give up. */
    private void awaitRelease() {
        try {
            release.await();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}
