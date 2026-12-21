package org.helex.forge.cda.xsl;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

@DisplayName("the national stylesheets render a national CDA document, from the vendored copy")
class CdaStylesheetsTest {

    private static byte[] sample() throws Exception {
        try (InputStream in = CdaStylesheetsTest.class.getResourceAsStream("/org/helex/forge/cda/xsl/epikriis.xml")) {
            return in.readAllBytes();
        }
    }

    private static byte[] withStylesheet(byte[] cda, String href) {
        String xml = new String(cda, StandardCharsets.UTF_8)
                .replaceFirst(
                        "<\\?xml-stylesheet[^?]*\\?>", "<?xml-stylesheet type=\"text/xsl\" href=\"" + href + "\"?>");
        return xml.getBytes(StandardCharsets.UTF_8);
    }

    @Test
    @DisplayName("the stylesheet the document names (8.1/epikriis.xsl) renders it")
    void declared() throws Exception {
        CdaStylesheets.Rendered r = CdaStylesheets.render(sample());
        assertThat(r.declared()).isEqualTo("http://pub.e-tervis.ee/standards2/Standards/8.1/XSL/epikriis.xsl");
        assertThat(r.version()).isEqualTo("8.1");
        assertThat(r.html()).contains("<html").containsIgnoringCase("epikriis");
    }

    @Test
    @DisplayName("a path with a dot segment renders with 7.0: it cannot reach another version's file")
    void aDotSegmentFallsBackTo70() throws Exception {
        String seven = CdaStylesheets.render(
                        withStylesheet(sample(), "http://pub.e-tervis.ee/standards2/Standards/7.0/XSL/main.xsl"))
                .html();
        for (String path : java.util.List.of(
                "8.1/XSL/../1.0/0.9/main.xsl",
                "8.1/XSL/./main.xsl",
                "8.1/XSL//main.xsl",
                "8.1/XSL/..\\1.0\\0.9\\main.xsl")) {
            CdaStylesheets.Rendered r = CdaStylesheets.render(
                    withStylesheet(sample(), "http://pub.e-tervis.ee/standards2/Standards/" + path));
            assertThat(r.version()).as(path).isEqualTo(CdaStylesheets.DEFAULT_VERSION);
            assertThat(r.html()).as(path).isEqualTo(seven);
        }
    }

    @Test
    @DisplayName("a 1.0 document of any variant renders with 7.0: the vendored 1.0 collection is not selected")
    void historical10FallsBackTo70() throws Exception {
        for (String variant : java.util.List.of("0.9", "0.91", "1.0")) {
            String href = "http://pub.e-tervis.ee/standards2/Standards/1.0/XSL/" + variant + "/main.xsl";
            assertThat(CdaStylesheets.class.getResource(CdaStylesheets.XSL_ROOT + "1.0/" + variant + "/main.xsl"))
                    .as("vendored " + variant)
                    .isNotNull();
            CdaStylesheets.Rendered r = CdaStylesheets.render(withStylesheet(sample(), href));
            assertThat(r.declared()).as(variant).isEqualTo(href);
            assertThat(r.version()).as(variant).isEqualTo(CdaStylesheets.DEFAULT_VERSION);
            assertThat(r.html())
                    .as(variant)
                    .isEqualTo(CdaStylesheets.render(withStylesheet(
                                    sample(), "http://pub.e-tervis.ee/standards2/Standards/7.0/XSL/main.xsl"))
                            .html());
        }
    }

    @Test
    @DisplayName("every vendored main.xsl compiles and renders the sample")
    void everyMain() throws Exception {
        for (String v : CdaStylesheets.VERSIONS) {
            if (CdaStylesheets.class.getResource(CdaStylesheets.XSL_ROOT + v + "/main.xsl") == null) {
                continue;
            }
            CdaStylesheets.Rendered r = CdaStylesheets.render(
                    withStylesheet(sample(), "http://pub.e-tervis.ee/standards2/Standards/" + v + "/XSL/main.xsl"));
            assertThat(r.version()).as(v).isEqualTo(v);
            assertThat(r.html()).as(v).contains("<html");
        }
    }

    @Test
    @DisplayName("every entry stylesheet the site serves compiles and renders the sample")
    void everyEntry() throws Exception {
        java.util.List<String> failed = new java.util.ArrayList<>();
        int rendered = 0;
        for (String v : CdaStylesheets.VERSIONS) {
            java.net.URL dir = CdaStylesheets.class.getResource(CdaStylesheets.XSL_ROOT + v + "/");
            java.io.File[] files = new java.io.File(dir.toURI()).listFiles((d, n) -> n.endsWith(".xsl"));
            for (java.io.File f : files) {
                String text = java.nio.file.Files.readString(f.toPath());
                // An entry: a stylesheet with a template for the document root (fragments only hold named blocks).
                if (!text.contains("match=\"/\"")) {
                    continue;
                }
                String href = "http://pub.e-tervis.ee/standards2/Standards/" + v + "/XSL/" + f.getName();
                try {
                    CdaStylesheets.Rendered r = CdaStylesheets.render(withStylesheet(sample(), href));
                    assertThat(r.version()).isEqualTo(v);
                    rendered++;
                } catch (RuntimeException ex) {
                    failed.add(v + "/" + f.getName() + ": " + ex.getMessage());
                }
            }
        }
        assertThat(failed).isEmpty();
        assertThat(rendered).isGreaterThan(13);
    }

    @Test
    @DisplayName("a version or a stylesheet not vendored, or none named, renders with 7.0")
    void fallback() throws Exception {
        assertThat(CdaStylesheets.render(withStylesheet(
                                sample(), "http://pub.e-tervis.ee/standards2/Standards/99.0/XSL/main.xsl"))
                        .version())
                .isEqualTo(CdaStylesheets.DEFAULT_VERSION);
        String none = new String(sample(), StandardCharsets.UTF_8).replaceFirst("<\\?xml-stylesheet[^?]*\\?>", "");
        CdaStylesheets.Rendered r = CdaStylesheets.render(none.getBytes(StandardCharsets.UTF_8));
        assertThat(r.declared()).isNull();
        assertThat(r.version()).isEqualTo("7.0");
    }

    @Test
    @DisplayName("a commented-out or misplaced xml-stylesheet instruction names nothing; the live one is used")
    void commentedStylesheet() throws Exception {
        String live =
                "<?xml-stylesheet type=\"text/xsl\" href=\"http://pub.e-tervis.ee/standards2/Standards/5.1/XSL/epikriis.xsl\"?>";
        String old =
                "<!--<?xml-stylesheet type=\"text/xsl\" href=\"http://pub.e-tervis.ee/standards2/Standards/5.0/XSL/main.xsl\"?>-->";
        String xml = new String(sample(), StandardCharsets.UTF_8)
                .replaceFirst("<\\?xml-stylesheet[^?]*\\?>", old + "\n" + live);
        CdaStylesheets.Rendered r = CdaStylesheets.render(xml.getBytes(StandardCharsets.UTF_8));
        assertThat(r.declared()).isEqualTo("http://pub.e-tervis.ee/standards2/Standards/5.1/XSL/epikriis.xsl");
        assertThat(r.version()).isEqualTo("5.1");

        assertThat(CdaStylesheets.declaredStylesheet(
                        ("<?xml version=\"1.0\"?>\n" + old + "\n<ClinicalDocument/>").getBytes(StandardCharsets.UTF_8)))
                .isEmpty();
        assertThat(CdaStylesheets.declaredStylesheet(
                        ("<ClinicalDocument>" + live.replace("5.1", "6.0") + "</ClinicalDocument>")
                                .getBytes(StandardCharsets.UTF_8)))
                .isEmpty();
        // A comment the 4 KB head cuts off hides what follows it.
        assertThat(CdaStylesheets.prolog("<!-- " + live)).isEmpty();
    }

    @Test
    @DisplayName("a path cannot leave the vendored set")
    void normalize() {
        assertThat(CdaStylesheets.normalize("7.0/PS/../includes.xsl")).isEqualTo("7.0/includes.xsl");
        assertThat(CdaStylesheets.normalize("../../etc/passwd")).isNull();
        assertThat(CdaStylesheets.normalize("file:/etc/passwd")).isNull();
    }

    @Test
    @DisplayName("by default the rendered document carries no scripts or event handlers; KEEP is the published HTML")
    void scriptsRemovedByDefault() throws Exception {
        String kept =
                CdaStylesheets.render(sample(), CdaStylesheets.Scripts.KEEP).html();
        String removed = CdaStylesheets.render(sample()).html();
        // The published 8.1 set does embed scripts, so the default really removes something.
        assertThat(kept).containsIgnoringCase("<script");
        assertThat(removed)
                .doesNotContainIgnoringCase("<script")
                .doesNotContainPattern("(?i)\\son[a-z]+\\s*=")
                .doesNotContainIgnoringCase("javascript:")
                .contains("<html")
                .containsIgnoringCase("epikriis");
    }

    @Test
    @DisplayName("the filter removes active content in any spelling and keeps the document, links and embedded images")
    void removeActiveContent() {
        String html = CdaStylesheets.removeActiveContent("""
                <html><head><SCRIPT>alert(1)</SCRIPT><meta http-equiv=" Refresh " content="0;url=https://x.test/"/>
                <base href="https://x.test/"/></head>
                <body ONLOAD="alert(2)"><p onClick="alert(3)">Epikriis</p>
                <a href="java&#9;script:alert(4)">a</a><a href=" JavaScript:alert(5)">b</a>
                <a href="data:text/html,&lt;script&gt;alert(6)&lt;/script&gt;">c</a>
                <a href="https://example.org/doc">ok</a><img src="data:image/png;base64,iVBORw0KGgo="/>
                <iframe src="https://x.test/"></iframe><object data="x.swf"></object>
                <svg xmlns="http://www.w3.org/2000/svg"><script>alert(7)</script></svg>
                <div xmlns="http://www.w3.org/1999/xhtml"><script>alert(8)</script>text</div></body></html>
                """);
        assertThat(html)
                .doesNotContainPattern("alert\\([0-9]\\)")
                .doesNotContainIgnoringCase("<iframe")
                .doesNotContainIgnoringCase("<object")
                .doesNotContainIgnoringCase("<base")
                .doesNotContainIgnoringCase("refresh")
                .contains("Epikriis", "https://example.org/doc", "data:image/png;base64,iVBORw0KGgo=", "text");
    }

    /**
     * One payload per vector the {@link CdaStylesheets.Scripts#REMOVE} filter must stop, each tagged with its own
     * {@code alert(N)} so a survivor is named in the failure. The {@code kept-*} text must survive.
     */
    private static final String PAYLOAD = """
            <svg xmlns="http://www.w3.org/2000/svg"><a><animate attributeName="href" values="javascript:alert(101)"/>\
            <text>svg-link</text></a></svg>\
            <svg xmlns="http://www.w3.org/2000/svg"><set attributeName="onmouseover" to="alert(102)"/>\
            <rect width="9" height="9"/></svg>\
            <svg xmlns="http://www.w3.org/2000/svg"><animateMotion path="M0 0" values="javascript:alert(103)"/>\
            <animateTransform attributeName="href" to="javascript:alert(104)"/><animateColor to="alert(105)"/>\
            <discard begin="alert(106)"/><handler type="application/ecmascript">alert(107)</handler></svg>\
            <svg xmlns="http://www.w3.org/2000/svg"><image href="javascript:alert(108)"/>\
            <use href="data:image/svg+xml;base64,alert(109)"/><foreignObject><div>alert(110)</div></foreignObject></svg>\
            <math xmlns="http://www.w3.org/1998/Math/MathML"><maction actiontype="toggle" href="javascript:alert(111)">\
            <mi>m</mi></maction></math>\
            <animate attributeName="href" values="https://example.org/;javascript:alert(112)"/>\
            <set attributeName="onclick" to="alert(113)"/><foreignObject>alert(114)</foreignObject>\
            <a values="javascript:alert(115)" to="data:text/html,alert(116)" from="vbscript:alert(117)" \
            by=" JavaScript:alert(118)" attributeName="onclick">kept-anchor</a>\
            <form action="javascript:alert(119)"><input value="kept-form-field"/>\
            <button formaction="javascript:alert(120)">kept-button</button></form>\
            <style>p { background: url(javascript:alert(121)) }</style>\
            <style>p { width: expression(alert(122)) }</style>\
            <span style="width: expression(alert(123))">kept-styled</span>\
            <span style="-moz-binding: url(https://x.test/alert(124))">kept-bound</span>\
            <link rel="stylesheet" href="javascript:alert(125)"/><link rel="import" href="https://x.test/alert(126)"/>\
            <meta http-equiv="Set-Cookie" content="alert(127)=1"/>\
            <meta http-equiv="refresh" content="0;url=javascript:alert(128)"/>\
            <span xml:base="javascript:alert(129)//">kept-based</span>\
            """;

    private static final java.util.regex.Pattern ALERT = java.util.regex.Pattern.compile("alert\\(1[0-9]{2}\\)");

    /**
     * Markers that are the text of a dropped element ({@code handler}, {@code foreignObject}, {@code style}). A
     * stylesheet that prints a narrative block with {@code xsl:value-of} elsewhere writes them out as plain, escaped
     * text, which is inert: only those may survive, and never inside an element that runs or styles.
     */
    private static final java.util.Set<String> TEXT_ONLY =
            java.util.Set.of("alert(107)", "alert(110)", "alert(114)", "alert(121)", "alert(122)");

    /** Shapes that would make the output active, whatever the payload's marker. */
    private static final java.util.List<java.util.regex.Pattern> ACTIVE = java.util.stream.Stream.of(
                    "<(svg|math|form|link|handler|listener|foreignobject|animate\\w*|set|discard|script|iframe)[\\s/>]",
                    "\\s(on[a-z]+|attributename|formaction|xml:base|values|to|from|by)\\s*=",
                    "\\s(href|src|action)\\s*=\\s*[\"']?\\s*(javascript|vbscript|data:(?!image/))",
                    "http-equiv\\s*=\\s*[\"']?(set-cookie|refresh)",
                    "<style[^>]*>[^<]*(alert|expression\\(|javascript:)",
                    "\\sstyle\\s*=\\s*\"[^\"]*(expression\\(|-moz-binding|javascript:)")
            .map(r -> java.util.regex.Pattern.compile(r, java.util.regex.Pattern.CASE_INSENSITIVE))
            .toList();

    private static void assertInert(String html) {
        assertThat(ALERT.matcher(html).results().map(java.util.regex.MatchResult::group))
                .as("surviving payload markers")
                .allMatch(TEXT_ONLY::contains);
        for (java.util.regex.Pattern p : ACTIVE) {
            assertThat(p.matcher(html).find()).as("active shape " + p).isFalse();
        }
    }

    private static final String[] KEPT = {
        "kept-anchor", "kept-form-field", "kept-button", "kept-styled", "kept-bound", "kept-based"
    };

    /** The vectors, one by one: no {@code alert(N)} survives, the harmless content does. */
    @Test
    @DisplayName(
            "the filter removes SVG/MathML, SMIL animation, forms, script-bearing styles, links, meta and xml:base")
    void removeActiveContentVectors() {
        String html = CdaStylesheets.removeActiveContent(
                "<html><head><meta http-equiv=\"Content-Type\" content=\"text/html\"/></head><body><p>Epikriis</p>"
                        + PAYLOAD + "</body></html>");
        assertThat(ALERT.matcher(html).results().map(java.util.regex.MatchResult::group))
                .as(html)
                .isEmpty();
        assertInert(html);
        assertThat(html)
                .doesNotContainIgnoringCase("<svg")
                .doesNotContainIgnoringCase("<math")
                .doesNotContainIgnoringCase("<form")
                .doesNotContainIgnoringCase("<link")
                .doesNotContainIgnoringCase("<style")
                .doesNotContainIgnoringCase("set-cookie")
                .doesNotContainIgnoringCase("attributename")
                .doesNotContainIgnoringCase("formaction")
                .doesNotContainIgnoringCase("xml:base")
                .doesNotContainIgnoringCase("expression(")
                .contains("Epikriis")
                .contains(KEPT);
    }

    /** {@code CDA_Epikriis.xml}, 8.1/epikriis.xsl. */
    private static byte[] epikriis81() throws Exception {
        return sample();
    }

    /** {@code saatekiri_uuringule.xml} from forge-ee's CDA samples, 9.0/saatekiri.xsl. */
    private static byte[] saatekiri90() throws Exception {
        java.nio.file.Path samples = java.nio.file.Path.of(System.getProperty("forge.cda.samples"));
        return java.nio.file.Files.readAllBytes(samples.resolve("referral/saatekiri_uuringule.xml"));
    }

    /**
     * The payload put into every narrative {@code <content>} of the document: the 7.0+ sets {@code xsl:copy-of} the
     * content of the narrative blocks they show (8.1/epikriis.xsl the anamnesis, 9.0/saatekiri.xsl the referral text).
     */
    private static byte[] withPayload(byte[] cda) {
        String xml = new String(cda, StandardCharsets.UTF_8);
        assertThat(xml).as("a narrative content block").contains("<content>");
        return xml.replace("<content>", "<content>" + PAYLOAD).getBytes(StandardCharsets.UTF_8);
    }

    @org.junit.jupiter.params.ParameterizedTest(name = "{0}")
    @org.junit.jupiter.params.provider.ValueSource(strings = {"8.1", "9.0"})
    @DisplayName("a payload in the document's narrative reaches the published HTML, and the default render removes it")
    void narrativePayloadEndToEnd(String version) throws Exception {
        byte[] cda = withPayload(version.equals("8.1") ? epikriis81() : saatekiri90());
        CdaStylesheets.Rendered kept = CdaStylesheets.render(cda, CdaStylesheets.Scripts.KEEP);
        CdaStylesheets.Rendered removed = CdaStylesheets.render(cda);
        assertThat(kept.version()).isEqualTo(version);
        assertThat(removed.version()).isEqualTo(version);
        // The vectors are real: the published stylesheet copies the narrative, payload and all, into its HTML.
        assertThat(kept.html())
                .contains("alert(101)", "alert(102)", "alert(108)", "alert(119)", "alert(127)")
                .containsIgnoringCase("<svg")
                .containsIgnoringCase("<math");
        org.assertj.core.api.Assertions.assertThatThrownBy(() -> assertInert(kept.html()))
                .as("the inertness check sees the published HTML as active")
                .isInstanceOf(AssertionError.class);
        assertInert(removed.html());
        assertThat(removed.html())
                .doesNotContainIgnoringCase("<svg")
                .doesNotContainIgnoringCase("<math")
                .doesNotContainIgnoringCase("<form")
                .doesNotContainIgnoringCase("attributename")
                .doesNotContainIgnoringCase("xml:base")
                .contains(KEPT)
                .contains("<html");
    }
}
