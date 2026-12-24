package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.Jsoup;
import org.junit.jupiter.api.Test;

class StrictHtmlReconstructorTest {
    private static final String NONCE = "0123456789abcdef0123456789abcdef";
    private static final String SHA = "a".repeat(64);
    private static final StrictCatalogue.Entry ENTRY = StrictCatalogue.parse(String.join(
                            "\n",
                            "entry\tt/e.xsl\tpilot\ttest",
                            "resource\tt/e.xsl\tt/e.xsl\t" + SHA,
                            "hide\tt/e.xsl\tclass\tshow-in-print",
                            "hide\tt/e.xsl\tid\tprint-select",
                            "preline\tt/e.xsl\tclass\ttext-content",
                            "flag\tt/e.xsl\tclass\tred-left-border\tbox",
                            "flag\tt/e.xsl\tclass\tabnormal\ttext",
                            "record\tR000000000001\tt/e.xsl\t" + SHA + "\t/a[1]\tdiv\tDROP\tmenu",
                            "record\tR000000000002\tt/e.xsl\t" + SHA + "\t/a[2]\tp\tKEEP\tprint-only text",
                            "record\tR000000000003\tt/e.xsl\t" + SHA + "\t/a[3]\tinput\tCONTROL\tclinical checkbox",
                            "record\tR000000000004\tt/e.xsl\t" + SHA + "\t/a[4]\timg\tIMAGE\ttooth image",
                            "record\tR000000000005\tt/e.xsl\t" + SHA + "\t/a[5]\tdiv\tUNSUPPORTED\tscript-filled",
                            "record\tR000000000006\tt/e.xsl\t" + SHA + "\t/a[6]\telement\tKEEP\tdynamic element",
                            "record\tR000000000007\tt/e.xsl\t" + SHA + "\t/a[7]\tstyle\tDROP\tstylesheet",
                            "record\tR000000000008\tt/e.xsl\t" + SHA
                                    + "\t/a[8]\tiframe\tKEEP\tframe a KEEP may not show",
                            "record\tR000000000009\tt/e.xsl\t" + SHA + "\t/a[9]\ttitle\tDROP\ta title not to show",
                            "record\tR00000000000a\tt/e.xsl\t" + SHA + "\t/a[10]\ttitle\tKEEP\tthe page title",
                            "record\tR00000000000b\tt/e.xsl\t" + SHA + "\t/a[11]\ttd\tKEEP\tfinding cell",
                            "record\tR00000000000c\tt/e.xsl\t" + SHA + "\t/a[12]\tspan\tKEEP\tlab result",
                            "record\tR00000000000d\tt/e.xsl\t" + SHA + "\t/a[13]\ttable\tKEEP\tsecond table",
                            "record\tR00000000000e\tt/e.xsl\t" + SHA
                                    + "\t/a[14]\tspan\tKEEP\ta module's words\twidth:15px",
                            "heading\tR00000000000d\tTäiendvaade",
                            "")
                    .getBytes(StandardCharsets.UTF_8))
            .entry("t/e.xsl");
    private static final String PNG =
            "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==";

    private static String mark(String record) {
        return " data-forge-strict='" + NONCE + ":" + record + "'";
    }

    private static String reconstruct(String input) {
        return page(input).html();
    }

    private static StrictHtmlReconstructor.Page page(String input) {
        return StrictHtmlReconstructor.reconstruct(
                input.getBytes(StandardCharsets.UTF_8), 1 << 16, 1 << 16, NONCE, ENTRY, StrictParts.Words.EST);
    }

    /** What {@link #failure} answers when a part of the page gave way and the rest is shown. */
    private static final String PART = "PART";

    /** Why a page was refused, or {@link #PART}. Most problems of a page are found before this step (StrictRenderTest). */
    private static String failure(String input) {
        StrictHtmlReconstructor.Page page;
        try {
            page = page(input);
        } catch (CdaXmlException ex) {
            return ex.getMessage();
        }
        assertTrue(page.parts() > 0, () -> "shown: " + page.html());
        String text = Jsoup.parse(page.html()).body().text();
        assertTrue(text.startsWith(StrictParts.Words.EST.topLine), text);
        assertEquals(page.parts() + 2, text.split(java.util.regex.Pattern.quote("[ei saa töödelda]"), -1).length, text);
        return PART;
    }

    @Test
    void reconstructsTextAndTablesWithoutActiveContentNavigationOrStyling() {
        String html = reconstruct("<html><head><title>T</title><style" + mark("R000000000007") + ">.x{}</style>"
                + "<meta charset='utf-8'></head><body><p class='rowValue other' id='x' style='text-align:left'>õäö <a href='https://example.test/x' "
                + "onclick='steal()'>important</a></p>"
                + "<form action='/x'><b>kept</b></form><table><tr><td rowspan='2' colspan='99'>"
                + "A &amp; B</td></tr></table></body></html>");
        assertTrue(html.startsWith("<!DOCTYPE html>"));
        var doc = Jsoup.parse(html);
        assertEquals("T", doc.title());
        assertEquals("õäö important kept A & B", doc.body().text());
        assertEquals("2", doc.selectFirst("td").attr("rowspan"));
        assertEquals("99", doc.selectFirst("td").attr("colspan"));
        assertEquals("rowValue", doc.selectFirst("p").attr("class"));
        assertTrue(doc.select("script,style,svg,iframe,form,a,[onclick],[href],[id],[style]")
                .isEmpty());
    }

    @Test
    void appliesEachCatalogueActionOnlyToThisRendersMarkers() {
        String html = reconstruct("<div" + mark("R000000000001") + ">Menu<input type=checkbox></div>"
                + "<p class='show-in-print'" + mark("R000000000002") + ">print only</p>"
                + "<input type=checkbox checked" + mark("R000000000003") + "> yes "
                + "<input type=radio" + mark("R000000000003") + "> no "
                + "<img alt=tooth src='data:image/png;base64," + PNG + "'" + mark("R000000000004") + ">"
                + "<div" + mark("R000000000006") + ">dynamic</div>");
        var doc = Jsoup.parse(html);
        assertEquals("print only [x] yes [ ] no dynamic", doc.body().text());
        assertEquals("data:image/png;base64," + PNG, doc.selectFirst("img").attr("src"));
        assertFalse(html.contains("data-forge-strict"));
        assertFalse(html.contains(NONCE));
        assertEquals("UNSAFE_FIDELITY", failure("<div" + mark("R000000000005") + ">{analyse.value}</div>"));
    }

    @Test
    void rejectsForgedMovedOrUnknownMarkers() {
        for (String forged : new String[] {
            "<p data-forge-strict='" + "f".repeat(32) + ":R000000000002' class='show-in-print'>x</p>",
            "<p data-forge-strict='R000000000002'>x</p>",
            "<p" + mark("R00000000000f") + ">x</p>",
            // a record moved to another tag
            "<span" + mark("R000000000002") + ">x</span>"
        }) {
            assertEquals("UNSAFE_FIDELITY", failure(forged), forged);
        }
        for (String other : new String[] {
            // a CONTROL record on something other than a checkbox or radio
            "<input type=text" + mark("R000000000003") + ">",
            "<img alt=x src='data:image/png;base64,AAAA'" + mark("R000000000004") + ">",
            "<img alt=x src='https://example.test/x.png'" + mark("R000000000004") + ">"
        }) {
            assertEquals(PART, failure(other), other);
        }
    }

    @Test
    void rejectsUnclassifiedControlsImagesAndHiddenContent() {
        for (String value : new String[] {
            "<input type='checkbox'>",
            "<img src='data:image/png;base64," + PNG + "'>",
            "<details>clinical text</details>",
            "<select><option>a</select>",
            "<p>before<plaintext>after</p>",
            "<textarea>clinical text</textarea>"
        }) {
            assertEquals("UNSAFE_FIDELITY", failure(value), value);
        }
        for (String hidden : new String[] {
            "<p class='show-in-print'>clinical text</p>",
            "<p style='display: NONE'>clinical text</p>",
            "<p style='visibility:hidden'>clinical text</p>",
            "<p id='print-select'>clinical text</p>",
            "<p hidden>clinical text</p>",
            // A CSS comment or escape hides as well as the plain declaration: such a style counts as hiding.
            "<p style='display:/**/none'>clinical text</p>",
            "<p style='display:\\6e one'>clinical text</p>",
            "<p style='content-visibility:\thidden'>clinical text</p>"
        }) {
            assertEquals(PART, failure(hidden), hidden);
            assertFalse(reconstruct(hidden).contains("clinical text"), hidden);
        }
    }

    @Test
    void aTableSpanIsCarriedExactlyOrTheTableGivesWay() {
        var cell = Jsoup.parse(reconstruct("<table><tr><td rowspan=' 3 ' colspan='02'>x</td></tr></table>"))
                .selectFirst("td");
        assertEquals("3", cell.attr("rowspan"));
        assertEquals("2", cell.attr("colspan"));
        // Leading zeros and HTML (ASCII) white space are normalized, however many zeros (rule 2).
        for (String[] span : new String[][] {{"0001", "1"}, {"\t007\n", "7"}, {"0100", "100"}}) {
            assertEquals(
                    span[1],
                    Jsoup.parse(reconstruct("<table><tr><td colspan='" + span[0] + "'>x</td></tr></table>"))
                            .selectFirst("td")
                            .attr("colspan"),
                    span[0]);
        }
        for (String span : new String[] {"0", "000", "101", "0101", "1000", "", "2x", "-1", "1e2", "\u20032"}) {
            // Which column a later value stands under depends on it, so no cell of the table can stay.
            assertEquals(PART, failure("<table><tr><td rowspan='" + span + "'>x</td></tr></table>"), span);
        }
    }

    @Test
    void theHeadKeepsTheTitleOfAKeptOrUnmarkedTitleAndNothingOfADroppedOne() {
        // Rule 1: of the head only the title's text is kept; a title at a DROP site leaves nothing behind.
        assertEquals(
                "",
                Jsoup.parse(reconstruct("<html><head><title" + mark("R000000000009") + ">Dropped</title></head>"
                                + "<body><p>ok</p></body></html>"))
                        .title());
        assertEquals(
                "Kept",
                Jsoup.parse(reconstruct("<html><head><title" + mark("R00000000000a") + ">Kept</title></head>"
                                + "<body><p>ok</p></body></html>"))
                        .title());
        assertEquals(
                "Shown",
                Jsoup.parse(reconstruct("<html><head><title" + mark("R000000000009") + ">Dropped</title>"
                                + "<title>Shown</title></head><body><p>ok</p></body></html>"))
                        .title());
        // Outside the head a title is a container either way.
        assertEquals("UNSAFE_FIDELITY", failure("<p>a</p><title" + mark("R00000000000a") + ">x</title><p>b</p>"));
    }

    @Test
    void anUnmarkedContainerFailsInsteadOfSwallowingWhatFollows() {
        // An empty namespaced element is written self-closed and stays open in HTML5 parsing; a raw-text element can
        // run to the end of the input. Dropping either would drop the clinical content after it without a trace.
        for (String value : new String[] {
            "<object xmlns='urn:hl7-org:v3'/><p>after</p>",
            "<template xmlns='urn:hl7-org:v3'/><p>after</p>",
            "<p>a</p><title xmlns='urn:hl7-org:v3'/><p>b</p>",
            "<script>evil()</script>",
            "<style>p{}</style><p>after</p>",
            "<svg><text>drawn</text></svg>",
            "<iframe>frame</iframe>",
            "<noscript><p>after</p></noscript>",
            "<template><plaintext></template><p>after</p>"
        }) {
            assertEquals("UNSAFE_FIDELITY", failure(value), value);
        }
    }

    @Test
    void aStrayBodyOrHtmlEndTagFailsInsteadOfJoiningTheTextAroundIt() {
        // The parser moves the line feed after the stray end tag out of the body: "1" and "0" would read as "10".
        for (String stray : new String[] {"</body>", "</html>", "<body>1</body>", "</body></html>"}) {
            String input = "<html><head></head><body><p>dose 1" + stray + "\n0 mg</p></body></html>";
            assertEquals("UNSAFE_FIDELITY", failure(input), stray);
        }
        // White space after the shell's own end tags is a node after the body as well; nothing else is.
        assertEquals("UNSAFE_FIDELITY", failure("<html><head></head><body><p>x</p></body>\n</html>"));
        assertEquals("UNSAFE_FIDELITY", failure("<html><head></head><body><p>x</p></body></html>\n"));
        assertEquals(
                "dose 1 0 mg",
                Jsoup.parse(reconstruct("<html><head></head>\n<body><p>dose 1\n0 mg</p></body></html>"))
                        .body()
                        .text());
    }

    @Test
    void anUnlistedBlockElementIsRebuiltAsADivSoItsTextDoesNotJoinTheNext() {
        // Unwrapped, "1" and "0" on two lines of the page would read as "10".
        for (String name : StrictHtmlReconstructor.BLOCKS) {
            var doc = Jsoup.parse(reconstruct("<html><head></head><body><p>Kaalium <" + name + ">1</" + name + "><"
                    + name + ">0</" + name + "> mmol</p></body></html>"));
            if (name.equals("legend")) {
                // The one that does not close an open paragraph: its lines are drawn with breaks inside it.
                assertEquals("<p>Kaalium <br>1<br>0<br> mmol</p>", body(doc), name);
            } else {
                assertEquals(
                        java.util.List.of("1", "0"), doc.body().select("div").eachText(), name);
            }
        }
        var nested = Jsoup.parse(reconstruct("<html><head></head><body><p>1<section>0</section></p></body></html>"));
        assertEquals(java.util.List.of("0"), nested.body().select("div").eachText());
        var centred =
                Jsoup.parse(reconstruct("<html><head></head><body><center>1</center><center>0</center></body></html>"));
        assertEquals(java.util.List.of("1", "0"), centred.body().select("div").eachText());
        // An unlisted inline element is still unwrapped: a browser draws it in the line, so nothing changes.
        assertEquals(
                "<p>a 1 b</p>",
                compact(reconstruct("<html><head></head><body><p>a <cite>1</cite> b</p></body></html>"))
                        .body()
                        .html());
    }

    @Test
    void reversedTextQuotationsAndRubyKeepTheirPresentation() {
        assertEquals(
                "<p><bdo dir=\"rtl\">123</bdo> <q>x</q> <ruby>漢<rp>(</rp><rt>kan</rt><rp>)</rp></ruby></p>",
                compact(reconstruct("<html><head></head><body><p><bdo dir='rtl' onclick='x()'>123</bdo> <q>x</q> "
                                + "<ruby>漢<rp>(</rp><rt>kan</rt><rp>)</rp></ruby></p></body></html>"))
                        .body()
                        .html());
    }

    @Test
    void marksAnAbnormalFindingInTextOnlyAtAReviewedCell() throws Exception {
        String cell = "<table><tr><td class='red-left-border'" + mark("R00000000000b") + ">Süda</td></tr></table>";
        assertTrue(reconstruct(cell).contains("<td>Süda (!)</td>"));
        assertTrue(reconstruct(cell.replace("red-left-border", "x")).contains("<td>Süda</td>"));
        assertEquals(PART, failure(cell.replace(mark("R00000000000b"), "")));
        // The older epicrises mark a lab result on a span inside its cell.
        String span = "<table><tr><td>1 <span class='red-left-border'" + mark("R00000000000c")
                + "><b>361</b></span></td></tr></table>";
        assertEquals(
                "1 361 (!)", Jsoup.parse(reconstruct(span)).selectFirst("td").text());
        assertEquals(PART, failure(span.replace(mark("R00000000000c"), "")));
        assertEquals(PART, failure("<p class='red-left-border'" + mark("R000000000002") + ">x</p>"));
        // The lab module writes the same marker.
        try (var in = CdaStylesheets.class.getResourceAsStream(CdaStylesheets.XSL_ROOT + "strict/labs.xsl")) {
            assertTrue(new String(in.readAllBytes(), StandardCharsets.UTF_8)
                    .contains("select=\"'" + StrictHtmlReconstructor.ABNORMAL_MARKER + "'\""));
        }
    }

    @Test
    void keepsPreLineBreaksAsBreaks() {
        var doc = Jsoup.parse(reconstruct("<p class='text-content'>one\ntwo\r\nthree</p><p>four\nfive</p>"));
        assertEquals(2, doc.select("p").first().select("br").size());
        assertTrue(doc.select("p").last().select("br").isEmpty());
        // Rule 10: an empty line stays a further break, and a lone CR is a break too.
        var empty = compact(reconstruct("<p class='text-content'>a\n\nb</p>")).selectFirst("p");
        assertEquals(2, empty.select("br").size());
        assertEquals("a<br><br>b", empty.html());
        var cr = compact(reconstruct("<p class='text-content'>a\rb</p>")).selectFirst("p");
        assertEquals("a<br>b", cr.html());
    }

    private static org.jsoup.nodes.Document compact(String html) {
        var doc = Jsoup.parse(html);
        doc.outputSettings().prettyPrint(false);
        return doc;
    }

    @Test
    void anImageSiteKeepsAPngOrJpegUpToTheDecodedCeiling() {
        // Rule 4: PNG or JPEG by signature, canonical Base64, at most 262144 decoded bytes.
        byte[] jpeg = {(byte) 0xff, (byte) 0xd8, (byte) 0xff, (byte) 0xe0, 0, 0x10, 'J', 'F', 'I', 'F', 0};
        String kept = reconstruct("<p><img alt=jpeg src='data:image/jpeg;base64,"
                + java.util.Base64.getEncoder().encodeToString(jpeg) + "'" + mark("R000000000004") + "></p>");
        assertTrue(Jsoup.parse(kept).selectFirst("img").attr("src").startsWith("data:image/jpeg;base64,/9j/"), kept);
        for (int size : new int[] {262_144, 262_145}) {
            byte[] png = new byte[size];
            System.arraycopy(new byte[] {(byte) 0x89, 'P', 'N', 'G', '\r', '\n', 0x1a, '\n'}, 0, png, 0, 8);
            byte[] input = ("<p><img alt=x src='data:image/png;base64,"
                            + java.util.Base64.getEncoder().encodeToString(png) + "'" + mark("R000000000004") + "></p>")
                    .getBytes(StandardCharsets.UTF_8);
            if (size == 262_144) {
                String html = StrictHtmlReconstructor.reconstruct(
                                input, 1 << 20, 1 << 20, NONCE, ENTRY, StrictParts.Words.EST)
                        .html();
                assertEquals(1, Jsoup.parse(html).select("img").size());
            } else {
                assertEquals(
                        1,
                        StrictHtmlReconstructor.reconstruct(
                                        input, 1 << 20, 1 << 20, NONCE, ENTRY, StrictParts.Words.EST)
                                .parts());
            }
        }
        // A JPEG signature under a PNG type, and a PNG with non-canonical Base64 padding, give way.
        for (String src : new String[] {
            "data:image/png;base64," + java.util.Base64.getEncoder().encodeToString(jpeg),
            "data:image/png;base64," + PNG.replace("==", "=")
        }) {
            assertEquals(PART, failure("<p><img alt=x src='" + src + "'" + mark("R000000000004") + "></p>"), src);
        }
    }

    @Test
    void enforcesBothByteLimitsAndRejectsMalformedUtf8() {
        byte[] source = "<p>õäö</p>".getBytes(StandardCharsets.UTF_8);
        assertEquals(
                "LIMIT_EXCEEDED",
                assertThrows(
                                CdaXmlException.class,
                                () -> StrictHtmlReconstructor.reconstruct(
                                        source, source.length - 1, 8192, NONCE, ENTRY, StrictParts.Words.EST))
                        .getMessage());
        assertEquals(
                "LIMIT_EXCEEDED",
                assertThrows(
                                CdaXmlException.class,
                                () -> StrictHtmlReconstructor.reconstruct(
                                        source, 8192, 20, NONCE, ENTRY, StrictParts.Words.EST))
                        .getMessage());
        assertEquals(
                "RENDER_FAILED",
                assertThrows(
                                CdaXmlException.class,
                                () -> StrictHtmlReconstructor.reconstruct(
                                        new byte[] {(byte) 0xc3}, 8192, 8192, NONCE, ENTRY, StrictParts.Words.EST))
                        .getMessage());
        assertEquals("LIMIT_EXCEEDED", failure("<div>".repeat(300) + "deep"));
    }

    @Test
    void aStylesheetDropSiteMayHoldAnythingButAKeepSiteMayNotBeAContainer() {
        String result =
                reconstruct("<p>before</p><style" + mark("R000000000007") + ">p{display:none}</style><p>after</p>");
        assertEquals("before after", Jsoup.parse(result).body().text());
        // Only DROP may take a container: a KEEP would show its raw text, or the content it swallowed.
        assertEquals("UNSAFE_FIDELITY", failure("<iframe" + mark("R000000000008") + ">x</iframe><p>after</p>"));
        assertEquals("UNSAFE_FIDELITY", failure("<script" + mark("R000000000006") + ">x()</script>"));
        assertEquals("UNSAFE_FIDELITY", failure("<template" + mark("R000000000006") + "><p>x</p></template>"));
    }

    @Test
    void theNursingEpicrisisStylesPassAndTheirNeighboursDoNot() {
        var doc = Jsoup.parse(reconstruct("<h2 style='padding-top: 0px'>Algus</h2><p style='color:brown'>"
                + "<b>KINNITAMATA EPIKRIIS - TEENUS JÄTKUB!</b></p>"));
        assertEquals("Algus", doc.selectFirst("h2").text());
        assertEquals(
                "KINNITAMATA EPIKRIIS - TEENUS JÄTKUB!",
                doc.selectFirst("p > b").text());
        assertTrue(doc.select("[style]").isEmpty());
        for (String style : new String[] {"padding-top:-20px", "padding:0px", "color:brown;background:brown"})
            assertEquals(PART, failure("<p style='" + style + "'>1</p>"), style);
    }

    /** A missing result compared with a reference "differs" from it, but a red colour on no text shows nothing. */
    @Test
    void anEmptyElementIsMarkedOnlyWhereThePageShowsTheMarkWithoutText() {
        String text = "<p>a<span class=abnormal" + mark("R00000000000c") + ">%s</span>b</p>";
        assertEquals("a7 (!)b", reconstructText(text.formatted("7")));
        for (String nothing : new String[] {"", " ", "&nbsp;", "\u200b\u2060", "<b></b>"})
            assertFalse(reconstructText(text.formatted(nothing)).contains("!"), nothing);
        String cell = "<table><tr><td class=red-left-border" + mark("R00000000000b") + ">%s</td></tr></table>";
        assertEquals("x (!)", reconstructText(cell.formatted("x")));
        assertEquals("(!)", reconstructText(cell.formatted("")));
    }

    @Test
    void aDecidedHeadingStandsBeforeItsTableEachTimeAndNowhereElse() {
        String second = "<table" + mark("R00000000000d") + "><tr><td>2</td></tr></table>";
        var doc = Jsoup.parse(reconstruct("<table><tr><td>1</td></tr></table>" + second + "<p>x</p>" + second));
        assertEquals("1 Täiendvaade 2 x Täiendvaade 2", doc.body().text());
        assertEquals(2, doc.select("h2 + table").size());
        assertEquals("1", reconstructText("<table><tr><td>1</td></tr></table>"));
        // In quirks mode a table stays in an open paragraph, which the heading would close.
        assertEquals("UNSAFE_FIDELITY", failure("<!DOCTYPE><p>x" + second));
    }

    /** It lets a long run wrap; the characters a reader reads or copies stay the document's. */
    @Test
    void aBreakOpportunityIsKeptAndAddsNoCharacter() {
        String html = reconstruct("<p>1234567<wbr>89012<b>AB<wbr>CD</b></p>");
        assertTrue(html.contains("1234567<wbr>89012<b>AB<wbr>CD</b>"), html);
        assertEquals("123456789012ABCD", Jsoup.parse(html).body().text());
    }

    private static String reconstructText(String input) {
        return Jsoup.parse(reconstruct(input)).body().text();
    }

    /** What Chrome draws: "10" for the first; the refused ones read as 10, 10 and 109 on the page itself. */
    @Test
    void onlyContentIsUnwrappedUnderAPrefix() {
        assertEquals("a 10 b", reconstructText("<p>a <ns:content styleCode='Bold'>1</ns:content>0 b</p>"));
        assertEquals("a b", reconstructText("<p>a <x:content/>b</p>"));
        for (String joined : new String[] {
            "1<ns:br></ns:br>0",
            "<ns:paragraph>1</ns:paragraph><ns:paragraph>0</ns:paragraph>",
            "10<ns:sup>9</ns:sup>",
            "H<ns:sub>2</ns:sub>O",
            "<ns:table>1</ns:table>",
            "<a:b:content>1</a:b:content>"
        }) assertEquals("UNSAFE_FIDELITY", failure("<p>" + joined + "</p>"), joined);
        assertEquals(PART, failure("<p><ns:content style='display:none'>1</ns:content></p>"));
    }

    @Test
    void theOldAnswersTextSizePassesAndNoOtherDoes() {
        var doc = Jsoup.parse(reconstruct("<table style='font-size: 12px;line-height: 17px;'><tr><td><b>Sugu: </b>"
                + "<span>naine</span></td></tr></table>"));
        assertEquals("Sugu: naine", doc.selectFirst("table td").text());
        assertTrue(doc.select("[style]").isEmpty());
        for (String style : new String[] {"font-size:1px", "font-size:12%", "line-height:0", "line-height:1px"})
            assertEquals(PART, failure("<p style='" + style + "'>1</p>"), style);
    }

    @Test
    void aPartWithAnInlineStyleOutsideTheAllowlistGivesWay() {
        for (String style : new String[] {
            "font-size:0",
            "opacity:0",
            "color:transparent",
            "color:red",
            "display:list-item",
            "display:table-cell",
            "display:flex",
            "display:inline-block",
            "unicode-bidi:bidi-override;direction:rtl",
            "direction:rtl",
            "float:right",
            "position:absolute",
            "display:block!important",
            "display:bl\\6f ck",
            "display:/**/block",
            "content:x",
            "font-size:calc(0px)",
            "Bold;font-size:0",
            "display:\u0000block",
            "@import x",
            // U+212A KELVIN SIGN folds to k under Unicode case folding; a browser folds ASCII only and ignores this.
            "display:bloc\u212A",
            "display:BLOC\u212A",
            // A CSS simple block holds the semicolons: a browser reads one invalid declaration and ignores it.
            "x[;display:block;]",
            "display:block;x]"
        }) {
            assertEquals(PART, failure("<p>1<span style='" + style + "'>0</span></p>"), style);
            // On a KEEP site as well: a template-built style reaches the page there.
            assertEquals(PART, failure("<p" + mark("R000000000002") + " style='" + style + "'>1</p>"), style);
        }
    }

    @Test
    void aNeutralStyleOrABareStyleCodeTokenIsReadAndDropped() {
        for (String style : new String[] {
            "",
            "Bold",
            "Bold Italics",
            "Bold;Italics",
            "text-align : LEFT ;",
            "border: 0px;",
            "line-height: 1.6",
            "word-wrap:break-word"
        }) {
            var doc = Jsoup.parse(reconstruct("<p>1<span style='" + style + "'>0</span></p>"));
            assertEquals("10", doc.body().text(), style);
            assertTrue(doc.select("[style]").isEmpty(), style);
        }
    }

    @Test
    void aCarriedDisplayBlockPutsItsTextOnALineOfItsOwn() {
        // Inside a paragraph the line is drawn with breaks (a div would close the paragraph when parsed); elsewhere it
        // is a div.
        assertEquals("<p>1<br><span>0</span><br>2</p>", body("<p>1<span style='display:block'>0</span>2</p>"));
        assertEquals("<p>1<br><b>0</b><br>2</p>", body("<p>1<b style='display: BLOCK;'>0</b>2</p>"));
        assertEquals("<p>1<br>0<br>2</p>", body("<p>1<cite style='display:block'>0</cite>2</p>"));
        assertEquals("<div>1<div>0</div>2</div>", body("<div>1<content style='Bold;display:block'>0</content>2</div>"));
        assertEquals("<div>1<div><b>0</b></div></div>", body("<div>1<b style='display:block'>0</b></div>"));
        // Already a block: nothing changes.
        assertEquals(
                "<p>1</p>",
                Jsoup.parse(reconstruct("<p style='display:block'>1</p>"))
                        .body()
                        .html());
        // A list item would lose its marker, a cell would leave its row: these give way.
        for (String input : new String[] {
            "<ul><li style='display:block'>1</li></ul>",
            "<table><tr><td style='display:block'>1</td></tr></table>",
            "<p>1<br style='display:block'>0</p>",
            "<ruby>a<rt style='display:block'>b</rt></ruby>"
        }) {
            assertEquals(PART, failure(input), input);
        }
    }

    @Test
    void aPopoverIsHiddenAndItsPartGivesWay() {
        assertEquals(PART, failure("<p>1<span popover>0</span></p>"));
        assertEquals(PART, failure("<p>1<span popover='manual'>0</span></p>"));
    }

    @Test
    void directionAndScopeAreReadAsABrowserReadsThem() {
        assertEquals(
                "<p><bdo dir=\"rtl\">123</bdo></p>",
                Jsoup.parse(reconstruct("<p><bdo dir='RTL'>123</bdo></p>"))
                        .body()
                        .html());
        // An unlisted element's direction is kept on a span; without a valid one it is unwrapped as before.
        assertEquals(
                "<p><span dir=\"rtl\">123</span></p>",
                Jsoup.parse(reconstruct("<p><cite dir='Rtl'>123</cite></p>"))
                        .body()
                        .html());
        assertEquals(
                "<p>123</p>",
                Jsoup.parse(reconstruct("<p><cite dir=' rtl'>123</cite></p>"))
                        .body()
                        .html());
        assertEquals(
                "<p><bdi>123</bdi></p>",
                Jsoup.parse(reconstruct("<p><bdi>123</bdi></p>")).body().html());
        assertEquals(
                "col",
                Jsoup.parse(reconstruct("<table><tr><th scope='COL'>a</th></tr></table>"))
                        .selectFirst("th")
                        .attr("scope"));
    }

    @Test
    void anUnmarkedVoidElementIsDroppedInTheHeadAndFailsInTheBody() {
        // Saxon writes its own content-type meta into the head; in the body a void element can only be the document's,
        // and the page acts on it (a link loads its CSS, an embed draws).
        // (A frame in the body never reaches the page: the HTML parser drops it, here as in a browser.)
        assertEquals(
                "T",
                Jsoup.parse(
                                reconstruct(
                                        "<html><head><title>T</title><meta charset='utf-8'>"
                                                + "<meta http-equiv='Content-Type' content='text/html'></head><body><p>x</p></body></html>"))
                        .title());
        for (String element : new String[] {
            "<link rel='stylesheet' href='data:text/css,p{display:none}'>",
            "<embed src='x'>",
            "<meta http-equiv='refresh' content='0'>",
            "<base href='x'>",
            "<param name='x'>",
            "<LINK rel='stylesheet'>"
        }) {
            assertEquals("UNSAFE_FIDELITY", failure("<p>1</p>" + element + "<p>0</p>"), element);
        }
    }

    @Test
    void caseIsFoldedForAsciiLettersOnly() {
        assertEquals("display:block", StrictHtmlReconstructor.asciiLower("DISPLAY:Block"));
        assertEquals("display:bloc\u212A", StrictHtmlReconstructor.asciiLower("DISPLAY:BLOC\u212A"));
        assertEquals(
                "<p><bdo>1</bdo></p>",
                Jsoup.parse(reconstruct("<p><bdo dir='\u212Atr'>1</bdo></p>"))
                        .body()
                        .html());
    }

    @Test
    void anUnlistedElementFailsUnlessItIsKnownToDrawInline() {
        // A browser draws these without their content (Chrome 159); a later one may add more names.
        for (String tag : new String[] {"fencedframe", "geolocation", "usermedia", "install", "permission", "foo"}) {
            assertEquals("UNSAFE_FIDELITY", failure("<p>Kaalium <" + tag + ">MITTE </" + tag + ">usaldusv</p>"), tag);
        }
        assertEquals(
                "<p>Kaalium MITTE <i>1</i> usaldusv</p>",
                body("<p>Kaalium <abbr>MITTE</abbr> <content><i>1</i></content> usaldusv</p>"));
    }

    @Test
    void aLineInsideAnOpenParagraphIsDrawnWithBreaksSoTheInlineElementsAroundItStayOpen() {
        // On the page a block span or legend inside a q leaves the q open, so 34 is still quoted; a div in its place
        // would close the paragraph and the q with it when parsed.
        assertEquals(
                "<p>K <q>12<br><span>0</span><br>34</q> mmol</p>",
                body("<p>K <q>12<span style='display:block'>0</span>34</q> mmol</p>"));
        assertEquals("<p>K <q>12<br>0<br>34</q> mmol</p>", body("<p>K <q>12<legend>0</legend>34</q> mmol</p>"));
        assertEquals(
                "<p>10<sup>1<br>0<br>12</sup></p>",
                body("<p>10<sup>1<content style='display:block'>0</content>12</sup></p>"));
        // Outside a paragraph it is still a div.
        assertEquals(
                "<div><div><span>1</span></div><div>0</div></div>",
                body("<div><span style='display:block'>1</span><content style='display:block'>0</content></div>"));
    }

    @Test
    void aParagraphWithALineInsideABdoGivesWay() {
        // On the page the line is a block, which the bdo does not reverse (56); between breaks inside the bdo strict
        // would reverse it (65).
        for (String line : new String[] {
            "<content style='display:block'>56</content>",
            "<legend>56</legend>",
            "<content><content style='display:block'>56</content></content>",
            "<span style='display:block'>AB</span>"
        }) {
            assertEquals(PART, failure("<p>Kaalium <bdo dir='rtl'>12" + line + "34</bdo> mmol</p>"), line);
        }
        // Outside a paragraph the line is a div inside the bdo, a block as on the page.
        assertEquals(
                "<div><bdo dir=\"rtl\">12<div>56</div>34</bdo></div>",
                body("<div><bdo dir='rtl'>12<legend>56</legend>34</bdo></div>"));
    }

    @Test
    void aPartWithASizeResetInsideSmallerTextGivesWay() {
        // small, sub and sup are kept and shrink the text at every level; big and a font size, which undo that on
        // the page, are unwrapped, so strict would draw MITTE at 6px where the page draws it at 16px.
        String small = "<small>".repeat(10);
        String closed = "</small>".repeat(10);
        assertEquals(PART, failure("<p>Kaalium " + small + "<font size='3'>MITTE</font>" + closed + " 1 mmol</p>"));
        assertEquals(PART, failure("<p>Kaalium <small><big>MITTE</big></small> 1 mmol</p>"));
        assertEquals(PART, failure("<p>Kaalium <sub><sup><font size='3'>MITTE</font></sup></sub></p>"));
        // Outside smaller text, or a font without a size, it is unwrapped as before.
        assertEquals(
                "<p>Kaalium MITTE <small>1</small> mmol</p>",
                body("<p>Kaalium <font size='3'>MITTE</font> <small><font>1</font></small> mmol</p>"));
        assertEquals("<p>Kaalium MITTE</p>", body("<p>Kaalium <big>MITTE</big></p>"));
    }

    @Test
    void outputABrowserWouldRebuildFails() {
        org.jsoup.nodes.Document built = org.jsoup.nodes.Document.createShell("");
        built.outputSettings().prettyPrint(false);
        built.body()
                .appendElement("p")
                .appendElement("bdo")
                .attr("dir", "rtl")
                .appendText("12")
                .appendElement("div")
                .appendText("0");
        assertThrows(
                CdaXmlException.class,
                () -> StrictHtmlReconstructor.requireStable("<!DOCTYPE html>" + built.outerHtml(), built));
        org.jsoup.nodes.Document stable = Jsoup.parse("<p>K <bdo dir=\"rtl\">12</bdo></p>");
        stable.outputSettings().prettyPrint(false);
        StrictHtmlReconstructor.requireStable("<!DOCTYPE html>" + stable.outerHtml(), stable);
    }

    /** The body of the strict output as a browser parses it, without pretty-printing. */
    /** The words that a module writes in a reviewed place of its own, which has a style: only they, and no more, stand. */
    @Test
    void theWordsOfAModuleStandInAPlaceWithAStyle() {
        String place = "<span" + mark(StrictParts.PLACE) + "></span>";
        String cell = "<table><tr><td>Otsus: <span" + mark("R00000000000e") + " style='%s'>" + place
                + "</span></td></tr></table>";
        assertTrue(reconstructText(cell.formatted("width:15px")).endsWith("Otsus: [ei saa töödelda]"));
        // Another style is not the reviewed one: then the cell gives way.
        assertFalse(reconstructText(cell.formatted("width:16px")).contains("Otsus"));
    }

    private static String body(String input) {
        return body(Jsoup.parse(reconstruct(input)));
    }

    private static String body(org.jsoup.nodes.Document doc) {
        doc.outputSettings().prettyPrint(false);
        return doc.body().html();
    }
}
