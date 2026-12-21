package org.helex.forge.cda.xsl;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.URI;
import java.net.URISyntaxException;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.HexFormat;
import java.util.Map;
import javax.xml.parsers.ParserConfigurationException;
import javax.xml.transform.Source;
import javax.xml.transform.TransformerException;
import javax.xml.transform.URIResolver;
import javax.xml.transform.sax.SAXSource;
import org.xml.sax.InputSource;
import org.xml.sax.SAXException;

/** Resolves only explicitly pinned classpath resources. Never delegates a denied request. */
final class StrictResourceResolver implements URIResolver {
    private static final int MAX_RESOURCE_BYTES = 16 * 1024 * 1024;
    private static final String SCHEME = "forge-strict";
    private static final String PREFIX = "forge-strict:/";

    @FunctionalInterface
    interface Loader {
        InputStream open(String path) throws IOException;
    }

    /**
     * Turns a verified, dialect-mapped resource into the source Saxon compiles, or {@code null} for the plain parse.
     * The strict renderer instruments catalogued modules here; anything it throws denies the resource.
     */
    @FunctionalInterface
    interface Adapter {
        Source adapt(String path, byte[] bytes, String systemId) throws Exception;
    }

    private final Map<String, String> hashes;
    private final Loader loader;
    private final Adapter adapter;
    private final Runnable onDenied;

    StrictResourceResolver(Map<String, String> hashes, Loader loader) {
        this(hashes, loader, (path, bytes, systemId) -> null, () -> {});
    }

    /** @param onDenied told of each denial before it is thrown, so a caller can name the failure */
    StrictResourceResolver(Map<String, String> hashes, Loader loader, Adapter adapter, Runnable onDenied) {
        this.hashes = Map.copyOf(hashes);
        this.loader = java.util.Objects.requireNonNull(loader);
        this.adapter = java.util.Objects.requireNonNull(adapter);
        this.onDenied = java.util.Objects.requireNonNull(onDenied);
        hashes.forEach((path, digest) -> {
            if (!validPath(path) || !digest.matches("[0-9a-f]{64}")) {
                throw new IllegalArgumentException("invalid resource manifest");
            }
        });
    }

    @Override
    public Source resolve(String href, String base) throws TransformerException {
        try {
            return resolvePinned(href, base);
        } catch (TransformerException ex) {
            onDenied.run();
            throw ex;
        }
    }

    private Source resolvePinned(String href, String base) throws TransformerException {
        String path = resolvePath(href, base);
        String expected = path == null ? null : hashes.get(path);
        if (expected == null) throw denied();
        byte[] bytes;
        try (InputStream input = loader.open(path)) {
            if (input == null) throw denied();
            bytes = input.readNBytes(MAX_RESOURCE_BYTES + 1);
            if (bytes.length > MAX_RESOURCE_BYTES) throw denied();
        } catch (IOException ex) {
            throw denied();
        }
        try {
            if (!HexFormat.of()
                    .formatHex(MessageDigest.getInstance("SHA-256").digest(bytes))
                    .equals(expected)) {
                throw denied();
            }
            // The approved dialect adaptation is applied only after the original bytes match their digest.
            bytes = CdaStylesheets.dialect(bytes, path);
            Source adapted;
            try {
                adapted = adapter.adapt(path, bytes, PREFIX + path);
            } catch (Exception ex) {
                throw denied();
            }
            if (adapted != null) return adapted;
            var reader = StrictXml.reader("RESOURCE_DENIED");
            InputSource input = new InputSource(new ByteArrayInputStream(bytes));
            input.setSystemId(PREFIX + path);
            return new SAXSource(reader, input);
        } catch (NoSuchAlgorithmException
                | ParserConfigurationException
                | SAXException
                | UnsupportedOperationException ex) {
            throw denied();
        }
    }

    private static String resolvePath(String href, String base) {
        if (href == null
                || base == null
                || !base.startsWith(PREFIX)
                || href.isEmpty()
                || href.startsWith("/")
                || href.indexOf('%') >= 0
                || href.indexOf('\\') >= 0
                || !href.matches("[A-Za-z0-9._/-]+")
                || !validPath(base.substring(PREFIX.length()))) return null;
        try {
            URI result = new URI(base).resolve(new URI(href)).normalize();
            if (!SCHEME.equals(result.getScheme())
                    || result.getRawAuthority() != null
                    || result.getRawQuery() != null
                    || result.getRawFragment() != null) return null;
            String raw = result.getRawPath();
            if (raw == null || !raw.startsWith("/")) return null;
            String path = raw.substring(1);
            return validPath(path) ? path : null;
        } catch (URISyntaxException | IllegalArgumentException ex) {
            return null;
        }
    }

    private static boolean validPath(String path) {
        if (path == null
                || path.isEmpty()
                || !path.matches("[A-Za-z0-9._/-]+")
                || path.startsWith("/")
                || path.endsWith("/")
                || path.contains("//")) return false;
        for (String part : path.split("/")) if (part.equals(".") || part.equals("..")) return false;
        return true;
    }

    private static TransformerException denied() {
        return new TransformerException("RESOURCE_DENIED");
    }
}
