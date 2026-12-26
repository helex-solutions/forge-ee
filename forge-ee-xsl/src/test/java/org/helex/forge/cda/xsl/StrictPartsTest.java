package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.junit.jupiter.api.Test;

/** HTML policy rule 20: how much of a page gives way to a problem in it, and that nothing else changes. */
class StrictPartsTest {
    private static final String NONCE = "0123456789abcdef0123456789abcdef";
    private static final StrictCatalogue.Entry ENTRY = StrictCatalogue.parse(
                    ("entry\tt/e.xsl\tpilot\ttest\n" + "resource\tt/e.xsl\tt/e.xsl\t" + "0".repeat(64) + "\n")
                            .getBytes(StandardCharsets.UTF_8))
            .entry("t/e.xsl");
    private static final String BAD = "<span style='display:none'>SALA</span>";
    private static final String WORDS = "[ei saa töödelda]";

    private static StrictHtmlReconstructor.Page page(String html, StrictParts.Words words) {
        return StrictHtmlReconstructor.reconstruct(
                html.getBytes(StandardCharsets.UTF_8), 1 << 20, 1 << 20, NONCE, ENTRY, words);
    }

    /** The body with its line at the top taken off, for a page with this many parts. */
    private static String body(int parts, String html) {
        var page = page(html, StrictParts.Words.EST);
        assertEquals(parts, page.parts(), html);
        assertFalse(page.html().contains("SALA"), page.html());
        assertFalse(page.html().contains(NONCE), page.html());
        Document doc = Jsoup.parse(page.html());
        doc.outputSettings().prettyPrint(false);
        if (parts > 0) {
            Element top = doc.body().child(0);
            assertEquals("p", top.normalName());
            assertEquals(StrictParts.Words.EST.topLine, top.text());
            top.remove();
        }
        assertFalse(doc.body().text().contains("Osa sellest"), "one line however many parts");
        return doc.body().html();
    }

    /** Each case: how many parts, the markup, and the same markup as it is shown. */
    @Test
    void theSmallestPartThatHoldsTheProblemGivesWay() {
        String[][] cases = {
            {"0", "<p>a</p>", "<p>a</p>"},
            // A cell, whole, with its spans, and the other cells of its row.
            {
                "1",
                "<table><tbody><tr><td>K</td><td>4 " + BAD + "</td><td>g</td></tr></tbody></table>",
                "<table><tbody><tr><td>K</td><td>" + WORDS + "</td><td>g</td></tr></tbody></table>"
            },
            {
                "1",
                "<table><tbody><tr><td rowspan='2'>4" + BAD + "</td><td>1</td></tr><tr><td>2</td></tr></tbody></table>",
                "<table><tbody><tr><td rowspan=\"2\">" + WORDS
                        + "</td><td>1</td></tr><tr><td>2</td></tr></tbody></table>"
            },
            {
                "1",
                "<table><tbody><tr><td colspan='2' title='SALA'>4" + BAD + "</td></tr></tbody></table>",
                "<table><tbody><tr><td colspan=\"2\">" + WORDS + "</td></tr></tbody></table>"
            },
            // The cell itself hidden.
            {
                "1",
                "<table><tbody><tr><td style='display:none'>SALA</td><td>g</td></tr></tbody></table>",
                "<table><tbody><tr><td>" + WORDS + "</td><td>g</td></tr></tbody></table>"
            },
            // An item, a heading, a paragraph with the problem deep in it, a preformatted text.
            {"1", "<ol><li>1</li><li>2" + BAD + "</li></ol>", "<ol><li>1</li><li>" + WORDS + "</li></ol>"},
            {"1", "<h2>A" + BAD + "</h2><p>b</p>", "<h2>" + WORDS + "</h2><p>b</p>"},
            {"1", "<p>EI <b>ole <i>x" + BAD + "</i></b> luba</p><p>b</p>", "<p>" + WORDS + "</p><p>b</p>"},
            {"1", "<pre>1 " + BAD + "</pre>", "<pre>" + WORDS + "</pre>"},
            // A row, and a row a cell of which reaches into the next one.
            {
                "1",
                "<table><tbody><tr style='display:none'><td>SALA</td><td colspan='2'>SALA</td></tr><tr><td>1</td>"
                        + "<td>2</td><td>3</td></tr></tbody></table>",
                "<table><tbody><tr><td colspan=\"3\">" + WORDS
                        + "</td></tr><tr><td>1</td><td>2</td><td>3</td></tr></tbody></table>"
            },
            {
                "1",
                "<p>a</p><table><tbody><tr hidden><td rowspan='2'>SALA</td><td>SALA</td></tr><tr><td>SALA</td></tr>"
                        + "</tbody></table><p>b</p>",
                "<p>a</p><div>" + WORDS + "</div><p>b</p>"
            },
            // A span no cell can have, a row group, a list.
            {
                "1",
                "<h2>L</h2><table><tbody><tr><td colspan='0'>SALA</td><td>SALA</td></tr></tbody></table>",
                "<h2>L</h2><div>" + WORDS + "</div>"
            },
            {
                "1",
                "<table><thead hidden><tr><th>SALA</th></tr></thead><tbody><tr><td>SALA</td></tr></tbody></table>",
                "<div>" + WORDS + "</div>"
            },
            {"1", "<ul hidden><li>SALA</li></ul><p>b</p>", "<div>" + WORDS + "</div><p>b</p>"},
            // A text between two headings, with inline elements on both sides.
            {
                "1",
                "<h2>A</h2>SALA <b title='SALA'>SALA</b>" + BAD + "<br>SALA<h2>B</h2>c",
                "<h2>A</h2>" + WORDS + "<h2>B</h2>c"
            },
            // Inside an inline element that reaches over a block.
            {
                "1",
                "<div>SALA <b>SALA " + BAD + "<div>x</div>y</b> z</div>",
                "<div><b>" + WORDS + "<div>x</div>y</b> z</div>"
            },
            // The words are never inside what reverses or shrinks them.
            {"1", "<div><bdo dir='rtl'><small>1" + BAD + "</small></bdo></div>", "<div>" + WORDS + "</div>"},
            // A cell of the layout: only the text run.
            {
                "1",
                "<table><tbody><tr><td><p>a</p>SALA " + BAD
                        + "<table><tbody><tr><td>1</td></tr></tbody></table><p>b</p></td></tr></tbody></table>",
                "<table><tbody><tr><td><p>a</p>" + WORDS
                        + "<table><tbody><tr><td>1</td></tr></tbody></table><p>b</p></td></tr></tbody></table>"
            },
            {
                "1",
                "<table><tbody><tr><td><p>a</p><p>1" + BAD + "</p></td></tr></tbody></table>",
                "<table><tbody><tr><td><p>a</p><p>" + WORDS + "</p></td></tr></tbody></table>"
            },
            // A block that is itself the problem, beside others.
            {
                "1",
                "<div>a</div><div hidden><p>SALA</p></div><div>b</div>",
                "<div>a</div><div>" + WORDS + "</div><div>b</div>"
            },
            // Two problems in one part are one part; in two they are two; the larger of two that overlap.
            {"1", "<p>1" + BAD + " og " + BAD + "</p>", "<p>" + WORDS + "</p>"},
            {"1", "<div>1" + BAD + " og <b>" + BAD + "</b></div>", "<div>" + WORDS + "</div>"},
            {"2", "<p>1" + BAD + "</p><p>a</p><p>" + BAD + "</p>", "<p>" + WORDS + "</p><p>a</p><p>" + WORDS + "</p>"},
            {
                "1",
                "<table><tbody><tr><td>" + BAD + "</td><td rowspan='x'>SALA</td></tr></tbody></table>",
                "<div>" + WORDS + "</div>"
            },
        };
        for (String[] c : cases) assertEquals(c[2], body(Integer.parseInt(c[0]), c[1]), c[1]);
    }

    /** The words themselves in a document are text like any other: they are no replaced part. */
    @Test
    void theWordsInADocumentAreNotCounted() {
        assertEquals("<p>" + WORDS + "</p>", body(0, "<p>" + WORDS + "</p>"));
        assertEquals("<p><span>a</span></p>", body(0, "<p><span class='part'>a</span></p>"));
    }

    @Test
    void theWordsAreInTheLanguageOfTheDocument() {
        for (var c : java.util.Map.of(
                        "EST", "EST", "RUS", "RUS", "rus", "RUS", "ENG", "ENG", "Eng", "ENG", "FIN", "EST", "", "EST")
                .entrySet()) assertEquals(StrictParts.Words.valueOf(c.getValue()), StrictParts.Words.of(c.getKey()));
        assertEquals(StrictParts.Words.EST, StrictParts.Words.of(null));
        assertEquals(StrictParts.Words.ENG, StrictParts.Words.of(" \t\r\nENG\n "));
        // No white space of XML, so the modules do not take it away either.
        assertEquals(StrictParts.Words.EST, StrictParts.Words.of("\u2003ENG"));
        assertEquals(StrictParts.Words.EST, StrictParts.Words.of("en"));
        for (var words : StrictParts.Words.values()) {
            String text =
                    Jsoup.parse(page("<p>" + BAD + "</p>", words).html()).body().text();
            assertEquals(words.topLine + " " + words.part, text);
            assertTrue(words.topLine.contains(words.part));
        }
    }

    /** One pass finds every problem, so a page with many of them is not read once for each. */
    @Test
    void aPageWithManyProblemsIsReadTwice() {
        String html = "<div><h3>x</h3>y" + BAD + "</div>";
        long start = System.nanoTime();
        assertEquals(2000, page(html.repeat(2000), StrictParts.Words.EST).parts());
        assertTrue(System.nanoTime() - start < 20_000_000_000L);
    }

    /** Many texts in one run, each in an element of its own, take time by their number and not by its square. */
    @Test
    void aLongRunGivesWayInTime() {
        long start = System.nanoTime();
        assertEquals(
                "<h3>x</h3>" + WORDS + "<h3>y</h3>",
                body(1, "<div><h3>x</h3>" + "<b>a</b>c".repeat(60_000) + BAD + "<h3>y</h3></div>")
                        .replaceAll("</?div>|</?span>", ""));
        assertTrue(System.nanoTime() - start < 10_000_000_000L);
    }

    /** The other cells of each table stand in the same row and column as without the problem. */
    @Test
    void everyOtherCellStaysUnderItsHeading() {
        String table = "<table><thead><tr><th>1</th><th>2</th><th>3</th></tr></thead><tbody>"
                + "<tr><td rowspan='2'>a</td><td>b</td><td>c</td></tr><tr><td colspan='2'>d</td></tr>"
                + "<tr><td>e</td><td>f</td><td>g</td></tr></tbody></table>";
        List<String> grid = grid(page(table, StrictParts.Words.EST).html());
        assertEquals(12, grid.size());
        for (String cell : new String[] {"1", "2", "3", "a", "b", "c", "d", "e", "f", "g"}) {
            String html = page(table.replace(">" + cell + "<", ">" + cell + BAD + "<"), StrictParts.Words.EST)
                    .html();
            List<String> expected = new ArrayList<>(grid);
            expected.replaceAll(text -> text.equals(cell) ? WORDS : text);
            assertEquals(expected, grid(html), cell);
        }
    }

    /** What stands in each row and column of the first table. */
    private static List<String> grid(String html) {
        String[][] grid = new String[4][3];
        int row = 0;
        for (Element tr : Jsoup.parse(html).select("table tr")) {
            int column = 0;
            for (Element cell : tr.children()) {
                while (grid[row][column] != null) column++;
                int rows = cell.hasAttr("rowspan") ? Integer.parseInt(cell.attr("rowspan")) : 1;
                int columns = cell.hasAttr("colspan") ? Integer.parseInt(cell.attr("colspan")) : 1;
                for (int r = 0; r < rows; r++)
                    for (int c = 0; c < columns; c++) grid[row + r][column + c] = cell.text();
            }
            row++;
        }
        List<String> all = new ArrayList<>();
        for (String[] r : grid) all.addAll(java.util.Arrays.asList(r));
        return all;
    }

    /** A denied finding (rule 32) takes its line, and a part only when no line of it is without a problem. */
    @Test
    void aDeniedFindingTakesItsLine() {
        String[][] cases = {
            {"<div>a<br><b>Rõhk:</b> X<br>b</div>", "<div>a<br>#<br>b</div>"},
            {"<div><span>a<br>X<br>b</span></div>", "<div><span>a<br>#<br>b</span></div>"},
            {"<div>X<br>X</div>", "<div>#<br>#</div>"},
            {
                "<table><tbody><tr><td>a<br>1 X</td></tr></tbody></table>",
                "<table><tbody><tr><td>a<br>#</td></tr></tbody></table>"
            },
            {
                "<table><tbody><tr><td>X<br> <br>1 X</td></tr></tbody></table>",
                "<table><tbody><tr><td>#</td></tr></tbody></table>"
            },
            {"<p>EI <b>X</b> luba</p>", "<p>#</p>"},
            {"<h2>a<br>X</h2>", "<h2>#</h2>"},
        };
        for (String[] one : cases) {
            Document doc = Jsoup.parseBodyFragment(one[0]);
            doc.outputSettings().prettyPrint(false);
            List<StrictParts.Problem> problems = new ArrayList<>();
            for (var text : doc.selectXpath("//text()", org.jsoup.nodes.TextNode.class))
                if (text.text().contains("X")) problems.add(new StrictParts.Problem(text, StrictParts.Reach.LINE));
            StrictParts.replace(problems, NONCE, false, e -> null);
            for (Element place : doc.select("span"))
                if (StrictParts.isPlace(place, NONCE)) place.replaceWith(new org.jsoup.nodes.TextNode("#"));
            assertEquals(one[1], doc.body().html(), one[0]);
        }
    }

    /** The title of an empty cell goes only when the row has the words for it; a cell that says something has them. */
    @Test
    void theTitleOfAnEmptyCellGoesWhenTheRowHasTheWords() throws Exception {
        String[][] cases = {
            {"<td>X</td><td title='X'/><td title='X'>1</td>", "td # | td | td #"},
            {"<td>a</td><td title='X'/>", "td a | td #"},
            {"<td title='X'/><td title='X'/>", "td # | td #"},
            {"<td>X</td><td title='X'><hr/></td>", "td # | td #"},
            {"<th>X</th><th title='X'/>", "th # | th #"},
            {"<td>X</td><td title='b'/>", "td # | td title=b"},
        };
        for (String[] one : cases) {
            var tree = new StrictResultTree(NONCE, ENTRY, null, null, List.of(), 10_000);
            var reader = StrictXml.reader(null);
            reader.setContentHandler(tree);
            reader.parse(new org.xml.sax.InputSource(new java.io.StringReader("<html><head/><body><table><tbody><tr>"
                    + one[0].replace("X", NONCE) + "</tr></tbody></table></body></html>")));
            tree.replaceProblems();
            List<String> cells = new ArrayList<>();
            tree.writeTo(new org.xml.sax.helpers.DefaultHandler() {
                @Override
                public void startElement(String uri, String name, String qName, org.xml.sax.Attributes attributes) {
                    if (qName.equals("td") || qName.equals("th")) {
                        String title = attributes.getValue("title");
                        cells.add(qName + (title == null ? "" : " title=" + title));
                    } else if (qName.equals("span")) cells.add(cells.removeLast() + " #");
                }

                @Override
                public void characters(char[] ch, int start, int length) {
                    cells.add(cells.removeLast() + " " + new String(ch, start, length));
                }
            });
            assertEquals(one[1], String.join(" | ", cells), one[0]);
        }
    }
}
