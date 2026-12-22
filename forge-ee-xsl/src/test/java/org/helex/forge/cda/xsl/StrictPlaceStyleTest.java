package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.nio.charset.StandardCharsets;
import javax.xml.transform.dom.DOMSource;
import javax.xml.transform.stream.StreamResult;
import javax.xml.transform.stream.StreamSource;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.junit.jupiter.api.Test;

/** HTML policy rule 8: a style is accepted at the place it was reviewed at, and nowhere else. */
class StrictPlaceStyleTest {
    private static final String NONCE = "0123456789abcdef0123456789abcdef";
    private static final String SHA = "a".repeat(64);
    private static final String X = "{http://www.w3.org/1999/XSL/Transform}";
    private static final String TEMPLATE = "/" + X + "stylesheet[1]/" + X + "template[1]";
    private static final String COMPUTED = "width: {$Mass*30+$LasteArv*15}%";

    /** A table and a paragraph, then what the document holds, copied as the narrative is. */
    private static byte[] stylesheet(String table, String paragraph) {
        return ("<xsl:stylesheet version='1.0' xmlns:xsl='http://www.w3.org/1999/XSL/Transform'>"
                        + "<xsl:output method='html'/><xsl:template match='/'>"
                        + "<xsl:variable name='Mass' select='string(/d/@mass)'/>"
                        + "<xsl:variable name='LasteArv' select='count(/d/child)'/>"
                        + "<table style=\"" + table + "\"><tr><td>Mass</td></tr></table>"
                        + "<p style=\"" + paragraph + "\">Tekst</p><xsl:copy-of select='/d/*'/>"
                        + "</xsl:template></xsl:stylesheet>")
                .getBytes(StandardCharsets.UTF_8);
    }

    private static StrictCatalogue.Entry entry(String style) {
        return StrictCatalogue.parse(String.join(
                                "\n",
                                "entry\tt/e.xsl\tpilot\ttest",
                                "resource\tt/e.xsl\tt/e.xsl\t" + SHA,
                                "record\tR000000000001\tt/e.xsl\t" + SHA + "\t" + TEMPLATE
                                        + "/table[1]\ttable\tKEEP\tstyled table\t" + style + "\tlayout only",
                                "")
                        .getBytes(StandardCharsets.UTF_8))
                .entry("t/e.xsl");
    }

    /** Through the instrumenter, a transform and the reconstruction, as a render goes. */
    private static String render(byte[] stylesheet, String recorded, String document) throws Exception {
        var entry = entry(recorded);
        var instrumented = StrictInstrumenter.instrument(stylesheet, entry.recordsFor("t/e.xsl"), true, true);
        var transformer = new net.sf.saxon.TransformerFactoryImpl().newTransformer(new DOMSource(instrumented));
        transformer.setParameter(StrictInstrumenter.NONCE_PARAM, NONCE);
        var out = new ByteArrayOutputStream();
        transformer.transform(
                new StreamSource(new ByteArrayInputStream(document.getBytes(StandardCharsets.UTF_8))),
                new StreamResult(out));
        return StrictHtmlReconstructor.reconstruct(
                        out.toByteArray(), 1 << 16, 1 << 16, NONCE, entry, StrictParts.Words.EST)
                .html();
    }

    /** The part with the style gives way to the words, and nothing of it is left. */
    private static void refused(byte[] stylesheet, String recorded, String document) {
        String html = org.junit.jupiter.api.Assertions.assertDoesNotThrow(
                () -> render(stylesheet, recorded, document), document);
        assertTrue(html.contains(StrictParts.Words.EST.topLine), html);
        assertFalse(html.contains("style"), html);
    }

    @Test
    void theReviewedStyleIsAcceptedAtItsPlaceAndLeftOut() throws Exception {
        Document page = Jsoup.parse(render(stylesheet("width: 291px;", "text-align:left"), "width: 291px;", "<d/>"));
        assertEquals("Mass", page.selectFirst("table td").text());
        assertEquals("Tekst", page.selectFirst("p").text());
        assertTrue(page.select("[style]").isEmpty());
    }

    @Test
    void theSameStyleElsewhereGivesWay() {
        refused(stylesheet("width: 291px;", "width: 291px;"), "width: 291px;", "<d/>");
        // In the document's own markup too, where nothing was reviewed.
        refused(stylesheet("width: 291px;", ""), "width: 291px;", "<d><p style='width: 291px;'>x</p></d>");
    }

    @Test
    void anotherStyleAtTheReviewedPlaceGivesWay() {
        var record = entry("width: 291px;").recordsFor("t/e.xsl");
        for (String changed : new String[] {"width:291px;", "width: 292px;", "display:none", "text-align:left", ""}) {
            assertThrows(
                    IllegalStateException.class,
                    () -> StrictInstrumenter.instrument(stylesheet(changed, ""), record, true, true),
                    changed);
            // And in the page, whatever wrote it there.
            String page = "<table data-forge-strict='" + NONCE + ":R000000000001' style='" + changed
                    + "'><tr><td>x</td></tr></table>";
            assertEquals(
                    1,
                    StrictHtmlReconstructor.reconstruct(
                                    page.getBytes(StandardCharsets.UTF_8),
                                    8192,
                                    8192,
                                    NONCE,
                                    entry("width: 291px;"),
                                    StrictParts.Words.EST)
                            .parts(),
                    changed);
        }
    }

    @Test
    void aStyleThatHidesMovesOrBlursTextCannotBeRecorded() {
        for (String style : new String[] {
            "display:none",
            "width:75px;display:none",
            "visibility:hidden",
            "opacity:0",
            "opacity:0.9",
            "position:absolute",
            "clip:rect(0,0,0,0)",
            "clip-path:inset(50%)",
            "text-indent:-999px",
            "margin-left:-10px",
            "margin-left:999px",
            "margin:-1px",
            "width:0",
            "width:0px",
            "width:1px",
            "width:0%",
            "height:0px",
            "height:1px",
            "max-width:0px",
            "font-size:0",
            "font-size:1px",
            "font-size:7px",
            "overflow:hidden",
            "width:50px;overflow:hidden",
            "transform:scale(0)",
            "color:transparent",
            "color:white",
            "color:#ffffff",
            "background-color:black",
            "color:snow",
            "color:#fefefe",
            "color:canvas",
            "background-color:navy",
            "background-color:#111",
            "background-color:#EBF1DF",
            "color:red;background-color:red",
            "vertical-align:super",
            "direction:rtl",
            "display:list-item",
            "width:50px/*x*/",
            "wid\\74h:50px",
            "width:expression(1)",
            "content",
            "width:50px !important"
        }) {
            assertFalse(StrictPlaceStyle.acceptable(style, true), style);
            assertThrows(IllegalStateException.class, () -> entry(style), style);
        }
    }

    /** Styles of the vendored certificates, notices and ambulance cards. */
    @Test
    void theLayoutStylesOfThePublishedPagesCanBeRecorded() {
        for (String style : new String[] {
            "width:75px",
            "width: 35%",
            "width='15%'",
            "padding:0px;",
            "padding:0",
            "margin-left:25px;word-break:break-all;",
            "text-align:left; padding-bottom: 5px; margin-top: 15px;",
            "border-top:1px solid #000",
            "width:25px;display:inline-block;",
            "width:300px;display:inline-table",
            "vertical-align:top;",
            "min-height:45px;",
            "max-width:300px"
        }) assertTrue(StrictPlaceStyle.acceptable(style, false), style);
    }

    @Test
    void aColourASizeOrAFloatNeedsAnExplanation() {
        for (String style : new String[] {
            "background-color:#EBF1DE",
            "margin-top:5px;color:red",
            "color:brown",
            "width:35px;height:14px !important;",
            "width:286px;display:inline-block;height:12px",
            "float:right;height:12px",
            "font-size: 18px"
        }) {
            assertTrue(StrictPlaceStyle.acceptable(style, true), style);
            assertFalse(StrictPlaceStyle.acceptable(style, false), style);
        }
    }

    /** The death notices write five widths as an attribute inside the style, which a browser ignores. */
    @Test
    void aWidthThatIsNotCssIsAcceptedAsWritten() throws Exception {
        Document page = Jsoup.parse(render(stylesheet("width='30%'", ""), "width='30%'", "<d/>"));
        assertEquals("Mass", page.selectFirst("table td").text());
        assertTrue(page.select("[style]").isEmpty());
        refused(stylesheet("width='30%'", "width='30%'"), "width='30%'", "<d/>");
        for (String style : new String[] {
            "display='none'",
            "display='0%'",
            "opacity='0%'",
            "visibility='0%'",
            "visibility",
            "width='30%' display:none",
            "width='30%';display:none",
            "width='30%'display",
            "width='display'"
        }) assertFalse(StrictPlaceStyle.acceptable(style, true), style);
    }

    @Test
    void aComputedWidthIsAcceptedOnlyAsANumber() throws Exception {
        byte[] stylesheet = stylesheet(COMPUTED, "");
        String html = render(stylesheet, COMPUTED, "<d mass='1'/>");
        assertEquals("Mass", Jsoup.parse(html).selectFirst("td").text());
        // Not a number, and a number no width may be.
        refused(stylesheet, COMPUTED, "<d mass='x'/>");
        refused(stylesheet, COMPUTED, "<d mass='0'/>");
        refused(stylesheet, COMPUTED, "<d mass='-1'/>");
        refused(stylesheet, COMPUTED, "<d mass='1000'/>");
        for (String actual : new String[] {"width: 45%;display:none", "width: %", "width: 4 5%", "width: 45px", "45"})
            assertFalse(StrictPlaceStyle.matches(COMPUTED, actual), actual);
        assertTrue(StrictPlaceStyle.matches(COMPUTED, "width: 33.5%"));
    }

    /** A width of zero hides whatever stands there. Where nothing does, no word of a problem may appear. */
    @Test
    void aComputedWidthOfZeroIsAcceptedOnlyRoundNothing() throws Exception {
        java.util.function.BiFunction<String, String, byte[]> with =
                (style, cells) -> new String(stylesheet(style, ""), StandardCharsets.UTF_8)
                        .replace("<td>Mass</td>", cells)
                        .getBytes(StandardCharsets.UTF_8);
        for (String empty : new String[] {"", "<td/>", "<td> </td><th/>"}) {
            String html = render(with.apply(COMPUTED, empty), COMPUTED, "<d mass='0'/>");
            assertFalse(html.contains(StrictParts.Words.EST.part), html);
            assertEquals(1, Jsoup.parse(html).select("table").size(), html);
        }
        for (String something : new String[] {"<td>0</td>", "<td>\u00a0</td>", "<td><br/></td>", "<td><input/></td>"})
            refused(with.apply(COMPUTED, something), COMPUTED, "<d mass='0'/>");
        refused(with.apply(COMPUTED, "<td/>"), COMPUTED, "<d mass='-1'/>");
    }

    @Test
    void onlyAWidthMayBeComputedAndOnlyFromArithmetic() {
        assertTrue(StrictPlaceStyle.acceptable(COMPUTED, false));
        for (String style : new String[] {
            "{$x}",
            "{$x}:50px",
            "width:50px;{$x}",
            "padding:{$x}px",
            "display:{$x}",
            "color:{$x}",
            "width:{@w}px",
            "width:{w/x}px",
            "width:{concat($a, $b)}px",
            "width:{'50'}px",
            "width:{{50}}px",
            "width:{$x}"
        }) assertFalse(StrictPlaceStyle.acceptable(style, true), style);
    }

    @Test
    void onlyAKeptLiteralElementMayNameAStyle() {
        String entry = "entry\tv/one.xsl\tpilot\tn\nresource\tv/one.xsl\tv/one.xsl\t" + SHA + "\n";
        String record = "record\tR000000000001\tv/one.xsl\t" + SHA + "\t/x[1]\t";
        StrictCatalogue.parse((entry + record + "td\tKEEP\tr\twidth:75px\n").getBytes(StandardCharsets.UTF_8));
        for (String bad : new String[] {
            "td\tDROP\tr\twidth:75px",
            "element\tKEEP\tr\twidth:75px",
            "td\tKEEP\tr\t",
            "td\tKEEP\tr\twidth:75px\t ",
            "td\tKEEP\tr\tcolor:red",
            "td\tKEEP\tr\tcolor:red\twhy\tmore"
        })
            assertThrows(
                    IllegalStateException.class,
                    () -> StrictCatalogue.parse((entry + record + bad + "\n").getBytes(StandardCharsets.UTF_8)),
                    bad);
    }
}
