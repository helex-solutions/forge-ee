package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.io.ByteArrayInputStream;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.HexFormat;
import java.util.Map;
import java.util.concurrent.atomic.AtomicInteger;
import javax.xml.transform.TransformerException;
import javax.xml.transform.sax.SAXSource;
import org.junit.jupiter.api.Test;
import org.xml.sax.SAXException;
import org.xml.sax.helpers.DefaultHandler;

class StrictResourceResolverTest {
    private static String hash(byte[] bytes) throws Exception {
        return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(bytes));
    }

    @Test
    void permitsOnlyPinnedRelativeResourcesAndNeverLoadsDeniedRequests() throws Exception {
        byte[] content = "<root/>".getBytes(StandardCharsets.UTF_8);
        AtomicInteger reads = new AtomicInteger();
        var resolver = new StrictResourceResolver(Map.of("8.1/common/a.xsl", hash(content)), path -> {
            reads.incrementAndGet();
            return new ByteArrayInputStream(content);
        });
        SAXSource source = (SAXSource) resolver.resolve("../common/a.xsl", "forge-strict:/8.1/sub/main.xsl");
        assertEquals("forge-strict:/8.1/common/a.xsl", source.getSystemId());
        assertNotNull(source.getXMLReader());
        assertEquals(1, reads.get());
        for (String href : new String[] {
            "http://example.test/a",
            "file:///tmp/a",
            "/etc/passwd",
            "../../../../etc/passwd",
            "%2e%2e/common/a.xsl",
            "../common/missing.xsl",
            "a.xsl?x",
            "a.xsl#fragment",
            "a\\b"
        }) {
            assertEquals(
                    "RESOURCE_DENIED",
                    assertThrows(
                                    TransformerException.class,
                                    () -> resolver.resolve(href, "forge-strict:/8.1/sub/main.xsl"))
                            .getMessage());
        }
        assertEquals(1, reads.get());
    }

    @Test
    void rejectsTamperedOrMissingBytesWithoutLeakingPaths() throws Exception {
        byte[] expected = "<root/>".getBytes(StandardCharsets.UTF_8);
        var changed = new StrictResourceResolver(
                Map.of("8.1/a.xsl", hash(expected)),
                path -> new ByteArrayInputStream("<changed/>".getBytes(StandardCharsets.UTF_8)));
        assertEquals(
                "RESOURCE_DENIED",
                assertThrows(TransformerException.class, () -> changed.resolve("a.xsl", "forge-strict:/8.1/main.xsl"))
                        .getMessage());
        var missing = new StrictResourceResolver(Map.of("8.1/a.xsl", hash(expected)), path -> null);
        assertEquals(
                "RESOURCE_DENIED",
                assertThrows(TransformerException.class, () -> missing.resolve("a.xsl", "forge-strict:/8.1/main.xsl"))
                        .getMessage());
    }

    @Test
    void rejectsResourceLargerThanTheBound() throws Exception {
        byte[] content = "<root/>".getBytes(StandardCharsets.UTF_8);
        var resolver = new StrictResourceResolver(
                Map.of("8.1/a.xsl", hash(content)), path -> new ByteArrayInputStream(new byte[16 * 1024 * 1024 + 1]));
        assertEquals(
                "RESOURCE_DENIED",
                assertThrows(TransformerException.class, () -> resolver.resolve("a.xsl", "forge-strict:/8.1/main.xsl"))
                        .getMessage());
    }

    @Test
    void returnedSourceRejectsDoctype() throws Exception {
        byte[] xml = "<!DOCTYPE x [<!ENTITY x SYSTEM 'file:///secret'>]><x>&x;</x>".getBytes(StandardCharsets.UTF_8);
        var resolver =
                new StrictResourceResolver(Map.of("8.1/a.xsl", hash(xml)), path -> new ByteArrayInputStream(xml));
        SAXSource source = (SAXSource) resolver.resolve("a.xsl", "forge-strict:/8.1/main.xsl");
        source.getXMLReader().setErrorHandler(new DefaultHandler() {
            @Override
            public void fatalError(org.xml.sax.SAXParseException ex) throws SAXException {
                throw ex;
            }
        });
        assertThrows(SAXException.class, () -> source.getXMLReader().parse(source.getInputSource()));
    }

    @Test
    void compilesCandidateUsingOnlyDigestCheckedLocalDependencies() throws Exception {
        // Research inventory only: compilation does not approve the candidate for rendering.
        var hashes = Map.ofEntries(
                Map.entry(
                        "8.1/common/css/print_style.css.xsl",
                        "01e028c5fe072fea073ef9fcc404615e51760d5b72ba8238c7ec85bca4582b89"),
                Map.entry(
                        "8.1/common/css/print_style_analysis.css.xsl",
                        "44178a08c88589958eddb7b8b7e9a68b24c32f4e8cab86ab1a7c8b31be28f168"),
                Map.entry(
                        "8.1/common/css/style.css.xsl",
                        "b2d935aa0a843228ebbc1c1b466824be746642b467b194f5525d9330899c8a7d"),
                Map.entry(
                        "8.1/common/css/style_analysis.css.xsl",
                        "772cdd63a4d71a32d22c23c9ea8af5b81b67e476108c356c849fefc73d3dd8c6"),
                Map.entry(
                        "8.1/common/js/analysis.js.xsl",
                        "5901bfd47828e1d5a74ac2dba12708ed22fcb3a640a10498d6d44b0ab5c112dd"),
                Map.entry(
                        "8.1/common/js/common.js.xsl",
                        "c00a3dfe6a3fd3df3a8808ca4487d0afb0206b5fb5f1c7fdcd727180a9e26649"),
                Map.entry(
                        "8.1/common/js/jquery-3.3.1.min.js.xsl",
                        "c83b9d1157877771b1847d24cb8de213ec6d6bb0e135f7f68db6048cbabccbd7"),
                Map.entry(
                        "8.1/common/js/jquery.ba-floatingscrollbar.min.js.xsl",
                        "f43709c3b8dba3d92b18c8c19b227d333803b337d4c0b0969312e42316ffcfce"),
                Map.entry(
                        "8.1/common/templates/analysis-template.xsl",
                        "0ec10fd1da1667b083ee68cb4987f098310dbc076aae92e71b91b72ced92d57a"),
                Map.entry(
                        "8.1/common/templates/tools-template.xsl",
                        "f4c83a0dc28595ec6402afac6428ffed2a1ae1fd6c5bba4b8dcd0c6653318ab7"),
                Map.entry("8.1/epikriis.xsl", "6dbe115ca531f40eaf1c14be131d293ad1a25694feb0f238b344d0e572a82124"));
        var resolver = new StrictResourceResolver(
                hashes, path -> CdaStylesheets.class.getResourceAsStream(CdaStylesheets.XSL_ROOT + path));
        var factory = new net.sf.saxon.TransformerFactoryImpl();
        factory.setFeature(javax.xml.XMLConstants.FEATURE_SECURE_PROCESSING, true);
        factory.setURIResolver(resolver);
        assertNotNull(factory.newTemplates(resolver.resolve("epikriis.xsl", "forge-strict:/8.1/root.xsl")));
    }
}
