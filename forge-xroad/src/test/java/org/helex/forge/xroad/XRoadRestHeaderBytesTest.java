package org.helex.forge.xroad;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.InetAddress;
import java.net.ServerSocket;
import java.net.Socket;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HexFormat;
import java.util.List;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;
import org.apache.hc.client5.http.impl.classic.CloseableHttpClient;
import org.apache.hc.client5.http.impl.classic.HttpClients;
import org.apache.hc.client5.http.impl.io.PoolingHttpClientConnectionManagerBuilder;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Timeout;

/**
 * The bytes {@link XRoadRestClient} puts on the wire for a header value, and what it makes of the
 * bytes of a response header — against a raw socket, so nothing between the transport and the
 * assertion decodes them. An HTTP server stub would hand over a {@code String} it decoded itself,
 * and prove nothing about the charset.
 *
 * <p>Why it matters: X-Road carries the request reason as free text in {@code X-Road-Issue}, and
 * Estonian is not ASCII. The JDK client the transport used before wrote every such character as
 * {@code ?}; Apache HttpClient writes Latin-1 and {@code ?} unless its connections are told UTF-8.
 */
@Timeout(30)
class XRoadRestHeaderBytesTest {

    private static final XRoadClientId CLIENT = new XRoadClientId("ee-dev", "COM", "10000000", "APP");
    private static final XRoadServiceId SERVICE = new XRoadServiceId("ee-dev", "GOV", "70009770", "tis", "mpi", null);

    /** Three widths: {@code p} is one UTF-8 byte, {@code ä} is Latin-1 but two bytes, {@code š} is outside Latin-1. */
    private static final String SHORT = "päš";

    private static final String REASON = "Patsiendi üldandmete päring õe töölaualt – Šmidt, Žanna";

    private ServerSocket server;
    private CompletableFuture<byte[]> requestHead;

    /** Raw bytes of the header lines the stub answers with, after the status line. */
    private byte[] responseHeaders = new byte[0];

    @BeforeEach
    void startRawStub() throws IOException {
        server = new ServerSocket(0, 1, InetAddress.getLoopbackAddress());
        requestHead = CompletableFuture.supplyAsync(() -> {
            try (Socket socket = server.accept()) {
                byte[] head = readHead(socket.getInputStream());
                OutputStream out = socket.getOutputStream();
                out.write(ascii("HTTP/1.1 200 OK\r\nContent-Length: 2\r\nConnection: close\r\n"));
                out.write(responseHeaders);
                out.write(ascii("\r\n{}"));
                out.flush();
                return head;
            } catch (IOException e) {
                throw new IllegalStateException(e);
            }
        });
    }

    @AfterEach
    void stopRawStub() throws IOException {
        server.close();
    }

    @Test
    void writesAHeaderValueAsItsUtf8Bytes() throws Exception {
        client().send(SERVICE, XRoadRestRequest.of("GET", "Patient").withHeader("X-Road-Issue", SHORT));

        assertThat(hex(headerValue(sentHead(), "X-Road-Issue"))).isEqualTo("70c3a4c5a1");
    }

    @Test
    void writesAnEstonianRequestReasonUnchanged() throws Exception {
        List<String> logged = new ArrayList<>();
        MessageLogSink sink = (service, request, response, ok) -> logged.add(request);

        new XRoadRestClient(config(), sink)
                .send(SERVICE, XRoadRestRequest.of("GET", "Patient").withHeader("X-Road-Issue", REASON));

        assertThat(headerValue(sentHead(), "X-Road-Issue")).isEqualTo(REASON.getBytes(StandardCharsets.UTF_8));
        // The integration log shows the reason as the caller wrote it.
        assertThat(logged).singleElement().asString().contains("\nX-Road-Issue: " + REASON);
    }

    @Test
    void readsAResponseHeaderValueAsUtf8() throws Exception {
        responseHeaders = concat(ascii("X-Road-Error: "), SHORT.getBytes(StandardCharsets.UTF_8), ascii("\r\n"));

        XRoadRestResponse response = client().send(SERVICE, XRoadRestRequest.of("GET", "Patient"));

        assertThat(response.header("X-Road-Error")).isEqualTo(SHORT);
        assertThat(response.bodyText()).isEqualTo("{}");
    }

    @Test
    void aResponseHeaderThatIsNotUtf8DoesNotFailTheCall() throws Exception {
        // 0xE4 is "ä" in Latin-1 and a broken sequence in UTF-8.
        responseHeaders = concat(ascii("X-Road-Error: p"), new byte[] {(byte) 0xE4}, ascii("s\r\n"));

        XRoadRestResponse response = client().send(SERVICE, XRoadRestRequest.of("GET", "Patient"));

        assertThat(response.status()).isEqualTo(200);
        assertThat(response.header("X-Road-Error")).isEqualTo("p�s");
    }

    @Test
    void anInjectedClientBuiltWithTheFactoryWritesUtf8Too() throws Exception {
        try (CloseableHttpClient injected = HttpClients.custom()
                .setConnectionManager(PoolingHttpClientConnectionManagerBuilder.create()
                        .setConnectionFactory(XRoadRestClient.utf8ConnectionFactory())
                        .build())
                .build()) {
            new XRoadRestClient(config(), MessageLogSink.NOOP, injected)
                    .send(SERVICE, XRoadRestRequest.of("GET", "Patient").withHeader("X-Road-Issue", SHORT));
        }

        assertThat(hex(headerValue(sentHead(), "X-Road-Issue"))).isEqualTo("70c3a4c5a1");
    }

    // ---- stub ----

    private XRoadRestConfig config() {
        return new XRoadRestConfig(URI.create("http://127.0.0.1:" + server.getLocalPort()), CLIENT);
    }

    private XRoadRestClient client() {
        return new XRoadRestClient(config());
    }

    private byte[] sentHead() throws Exception {
        return requestHead.get(10, TimeUnit.SECONDS);
    }

    /** The bytes up to and including the blank line that ends the request head. */
    private static byte[] readHead(InputStream in) throws IOException {
        ByteArrayOutputStream bytes = new ByteArrayOutputStream();
        byte[] end = ascii("\r\n\r\n");
        int matched = 0;
        int b;
        while (matched < end.length && (b = in.read()) >= 0) {
            bytes.write(b);
            matched = b == end[matched] ? matched + 1 : (b == end[0] ? 1 : 0);
        }
        return bytes.toByteArray();
    }

    /** The raw value bytes of the named header line in a request head. */
    private static byte[] headerValue(byte[] head, String name) {
        byte[] marker = ascii("\r\n" + name + ": ");
        for (int i = 0; i + marker.length <= head.length; i++) {
            if (Arrays.equals(head, i, i + marker.length, marker, 0, marker.length)) {
                int start = i + marker.length;
                int end = start;
                while (end < head.length && head[end] != '\r') end++;
                return Arrays.copyOfRange(head, start, end);
            }
        }
        throw new AssertionError("no " + name + " header in: " + new String(head, StandardCharsets.ISO_8859_1));
    }

    private static String hex(byte[] bytes) {
        return HexFormat.of().formatHex(bytes);
    }

    private static byte[] ascii(String text) {
        return text.getBytes(StandardCharsets.US_ASCII);
    }

    private static byte[] concat(byte[]... parts) {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        for (byte[] part : parts) out.writeBytes(part);
        return out.toByteArray();
    }
}
