package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.util.HexFormat;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.Jsoup;
import org.junit.jupiter.api.Test;

/** The strict pipeline end to end over a synthetic entry with one site per catalogue action. */
class StrictRenderTest {
    private static final String ENTRY = "strict-test/fixture.xsl";
    private static final String X = "{http://www.w3.org/1999/XSL/Transform}";
    private static final String BODY = "/" + X + "stylesheet[1]/" + X + "template[1]/html[1]/body[1]";
    private static final String HEAD = "/" + X + "stylesheet[1]/" + X + "template[1]/html[1]/head[1]";
    private static final int LIMIT = 1 << 20;

    private static StrictCatalogue.Entry entry(String digest) {
        String[][] records = {
            {HEAD + "/style[1]", "style", "DROP"},
            {BODY + "/div[1]", "div", "DROP"},
            {BODY + "/div[2]", "div", "KEEP"},
            {BODY + "/input[1]", "input", "CONTROL"},
            {BODY + "/img[1]", "img", "IMAGE"},
            {BODY + "/" + X + "element[1]", "element", "KEEP"},
            {BODY + "/" + X + "if[1]/div[1]", "div", "UNSUPPORTED"}
        };
        StringBuilder text = new StringBuilder("entry\t" + ENTRY + "\tpilot\ttest\n")
                .append("resource\t")
                .append(ENTRY)
                .append('\t')
                .append(ENTRY)
                .append('\t')
                .append(digest)
                .append('\n')
                .append("hide\t")
                .append(ENTRY)
                .append("\tclass\tui\n")
                .append("preline\t")
                .append(ENTRY)
                .append("\tclass\tpre\n");
        for (int i = 0; i < records.length; i++) {
            text.append(String.join(
                            "\t",
                            "record",
                            String.format("R%012x", i + 1),
                            ENTRY,
                            digest,
                            records[i][0],
                            records[i][1],
                            records[i][2],
                            "test"))
                    .append('\n');
        }
        return StrictCatalogue.parse(text.toString().getBytes(StandardCharsets.UTF_8))
                .entry(ENTRY);
    }

    private static StrictCatalogue.Entry entry() throws Exception {
        try (InputStream in = CdaStylesheets.class.getResourceAsStream(CdaStylesheets.XSL_ROOT + ENTRY)) {
            return entry(StrictCatalogue.sha256(in.readAllBytes()));
        }
    }

    private static byte[] cda(String extra, String narrative) {
        return ("<?xml version='1.0' encoding='UTF-8'?><ClinicalDocument xmlns='urn:hl7-org:v3'><title>T1</title>"
                        + "<note>line one\nline two</note><answer value='true'/>" + extra + "<text>" + narrative
                        + "</text>"
                        + "</ClinicalDocument>")
                .getBytes(StandardCharsets.UTF_8);
    }

    private static String render(StrictCatalogue.Entry entry, byte[] cda) {
        String nonce = StrictRender.nonce();
        byte[] intermediate = StrictRender.transform(entry, cda, nonce, LIMIT);
        return StrictHtmlReconstructor.reconstruct(intermediate, LIMIT, LIMIT, nonce, entry);
    }

    private static String failure(byte[] cda) throws Exception {
        StrictCatalogue.Entry entry = entry();
        return assertThrows(CdaXmlException.class, () -> render(entry, cda)).getMessage();
    }

    @Test
    void rendersEachActionFromTheInstrumentedStylesheet() throws Exception {
        String html = render(entry(), cda("", "Narrative <content>text</content>"));
        var doc = Jsoup.parse(html);
        assertEquals("Fixture", doc.title());
        assertEquals(
                "Shown on click: T1 line one line two [x] Answer Dynamic element Narrative text",
                doc.body().text());
        assertEquals(1, doc.select("p br").size(), "a pre-line class keeps its line break");
        assertTrue(doc.selectFirst("img").attr("src").startsWith("data:image/png;base64,"));
        assertFalse(html.contains("Menu text"));
        assertFalse(html.contains("display"));
        assertFalse(html.contains("data-forge-strict"));
    }

    @Test
    void anUncheckedClinicalCheckboxRendersEmpty() throws Exception {
        byte[] source = new String(cda("", "x"), StandardCharsets.UTF_8)
                .replace("value='true'", "value='false'")
                .getBytes(StandardCharsets.UTF_8);
        assertTrue(Jsoup.parse(render(entry(), source)).body().text().contains("[ ] Answer"));
    }

    @Test
    void eachRenderUsesAFreshNonce() {
        assertNotEquals(StrictRender.nonce(), StrictRender.nonce());
        assertEquals(32, StrictRender.nonce().length());
    }

    @Test
    void aSectionTheCatalogueMarksUnsupportedFailsTheWholeDocument() throws Exception {
        assertEquals("UNSAFE_FIDELITY", failure(cda("<lab/>", "x")));
    }

    @Test
    void outputWrittenWithoutEscapingFailsEvenFromAConstant() throws Exception {
        assertEquals("UNSAFE_FIDELITY", failure(cda("<raw/>", "x")));
    }

    @Test
    void theDoctypeOfTheStylesheetIsAcceptedOnceBeforeTheRoot() throws Exception {
        String plain = render(entry(), cda("", "x"));
        assertEquals(plain, render(entry(), cda("<doctype/>", "x")), "the renderer writes its own doctype");
        assertTrue(plain.startsWith("<!DOCTYPE html>") || plain.startsWith("<!doctype html>"), plain);
        for (String refused : new String[] {
            "<doctype/><doctype/>",
            "<doctype-in-body/>",
            "<doctype-at-end/>",
            "<doctype/><doctype-at-end/>",
            "<other-doctype/>",
            "<more-than-doctype/>",
            "<lower-case-doctype/>",
            "<spaced-doctype/>",
            "<two-doctypes/>",
            // Any other raw output, also after a doctype that is accepted.
            "<doctype/><raw/>",
            "<doctype/><raw-before-root/>",
            "<raw-before-root/>",
            // The same text, but the document's own: written before the root and without escaping.
            "<own-doctype>&lt;!DOCTYPE html&gt;</own-doctype>",
            "<doctype/><own-doctype>&lt;!DOCTYPE html&gt;</own-doctype>"
        }) {
            assertEquals("UNSAFE_FIDELITY", failure(cda(refused, "x")), refused);
        }
        // In the narrative it is text, and the instruction that stands for it says nothing without the nonce.
        assertTrue(Jsoup.parse(render(entry(), cda("<doctype/>", "&lt;!DOCTYPE html&gt;<?forge-strict-doctype x?>")))
                .body()
                .text()
                .contains("<!DOCTYPE html>"));
    }

    @Test
    void narrativeCannotForgeHideOrSmuggleContent() throws Exception {
        for (String narrative : new String[] {
            "<content data-forge-strict='00000000000000000000000000000000:R000000000003'>forged</content>",
            "<content style='display:none'>hidden finding</content>",
            "<content class='ui'>hidden finding</content>",
            "<content hidden='hidden'>hidden finding</content>",
            "<input type='checkbox' checked='checked'/>",
            "<img src='data:image/png;base64,AAAA'/>",
            "<plaintext>swallows the rest</plaintext>",
            // Written self-closed, these stay open in HTML5 parsing and would swallow the content after them.
            "<object/>",
            "<template/>",
            "<title/>",
            "<template><plaintext/></template>",
            // A no-namespace style is written without escaping, so its text becomes markup.
            "<style xmlns=''>x&lt;/style&gt;&lt;b&gt;injected&lt;/b&gt;</style>"
        }) {
            assertEquals("UNSAFE_FIDELITY", failure(cda("", narrative)), narrative);
        }
        // Escaped markup stays text.
        String html = render(entry(), cda("", "&lt;input type='checkbox'&gt;"));
        assertTrue(Jsoup.parse(html).body().text().contains("<input type='checkbox'>"));
    }

    @Test
    void aNarrativeElementNamedLikeTheDocumentShellFails() throws Exception {
        // Written into the page, its end tag ends the body and the line feed after it leaves the body: "1" and "0"
        // would join as "10". In the HL7 namespace, in none, and in any letter case, it fails instead.
        for (String element : new String[] {
            "<body>1</body>",
            "<html>1</html>",
            "<head>1</head>",
            "<body xmlns=''/>",
            "<html xmlns=''>1</html>",
            "<BODY>1</BODY>",
            "<x:body xmlns:x='urn:x'>1</x:body>"
        }) {
            assertEquals("UNSAFE_FIDELITY", failure(cda("", "Kaalium " + element + "\n0 mmol/l")), element);
        }
        // The same text without the element keeps the two numbers apart.
        assertTrue(Jsoup.parse(render(entry(), cda("", "Kaalium 1\n0 mmol/l")))
                .body()
                .text()
                .contains("Kaalium 1 0 mmol/l"));
    }

    @Test
    void aNarrativeBlockElementKeepsItsLine() throws Exception {
        // An HL7-namespace section is read by the page as a block: 1 and 0 on lines of their own, never "10".
        for (String block : new String[] {
            "<section>1</section><section>0</section>",
            "<center xmlns=''>1</center><center xmlns=''>0</center>",
            "<header>1</header><footer>0</footer>"
        }) {
            var doc = Jsoup.parse(render(entry(), cda("", "Kaalium " + block + " mmol")));
            assertFalse(doc.body().text().contains("10"), block);
            assertTrue(doc.body().select("div").eachText().containsAll(java.util.List.of("1", "0")), block);
        }
    }

    @Test
    void aChangedStylesheetOrAnUnlistedRuntimeTargetIsDenied() throws Exception {
        StrictCatalogue.Entry stale = entry("c".repeat(64));
        assertEquals(
                "RESOURCE_DENIED",
                assertThrows(CdaXmlException.class, () -> render(stale, cda("", "x")))
                        .getMessage());
        assertEquals("RESOURCE_DENIED", failure(cda("<fetch/>", "x")));
    }

    @Test
    void enforcesTheIntermediateLimitWhileWriting() throws Exception {
        StrictCatalogue.Entry entry = entry();
        assertEquals(
                "LIMIT_EXCEEDED",
                assertThrows(
                                CdaXmlException.class,
                                () -> StrictRender.transform(entry, cda("", "x"), StrictRender.nonce(), 64))
                        .getMessage());
    }

    @Test
    void transformReadsTheDocumentWithTheHardenedParser() throws Exception {
        // spec C5: the transform parses the CDA again; a default parser would expand this internal entity and render.
        StrictCatalogue.Entry entry = entry();
        byte[] doctype = ("<?xml version='1.0' encoding='UTF-8'?><!DOCTYPE ClinicalDocument [<!ENTITY x 'expanded'>]>"
                        + "<ClinicalDocument xmlns='urn:hl7-org:v3'><title>&x;</title><text>x</text></ClinicalDocument>")
                .getBytes(StandardCharsets.UTF_8);
        assertEquals(
                "RENDER_FAILED",
                assertThrows(
                                CdaXmlException.class,
                                () -> StrictRender.transform(entry, doctype, StrictRender.nonce(), LIMIT))
                        .getMessage());
    }

    @Test
    void namesTheBuildAndPolicy() throws Exception {
        String version = StrictRender.rendererVersion();
        assertTrue(version.matches("[^+\\s]+\\+[0-9a-f]{64}"), version);
        // spec C1: the policy half is the SHA-256 of HTML-POLICY.md, a NUL byte, then PROVENANCE-AND-FIDELITY.md.
        Path spec = Path.of(System.getProperty("forge.cda.reference")).getParent();
        MessageDigest digest = MessageDigest.getInstance("SHA-256");
        digest.update(Files.readAllBytes(spec.resolve("HTML-POLICY.md")));
        digest.update((byte) 0);
        digest.update(Files.readAllBytes(spec.resolve("PROVENANCE-AND-FIDELITY.md")));
        assertEquals(HexFormat.of().formatHex(digest.digest()), version.substring(version.indexOf('+') + 1));
    }
}
