package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.io.ByteArrayInputStream;
import java.io.StringWriter;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.TreeSet;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import javax.xml.transform.OutputKeys;
import javax.xml.transform.Templates;
import javax.xml.transform.dom.DOMSource;
import javax.xml.transform.stream.StreamResult;
import javax.xml.transform.stream.StreamSource;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;

/** What the tests of the strict entries share: the sample documents, and the strict page against its published one. */
final class StrictEvidence {
    private StrictEvidence() {}

    static final CdaStylesheets.StrictOptions OPTIONS =
            new CdaStylesheets.StrictOptions(10_485_760, 25_165_824, 25_165_824);

    static byte[] read(String sample) throws Exception {
        return Files.readAllBytes(
                Path.of(System.getProperty("forge.cda.samples")).resolve(sample));
    }

    /** The document, naming the same stylesheet of another version. */
    static byte[] renamed(byte[] cda, String from, String to) {
        String xml = new String(cda, StandardCharsets.UTF_8);
        String old = "Standards/" + from.replace("/", "/XSL/");
        assertTrue(xml.contains(old), from);
        return xml.replace(old, "Standards/" + to.replace("/", "/XSL/")).getBytes(StandardCharsets.UTF_8);
    }

    private static final Pattern STYLESHEET_OR_COMMENT =
            Pattern.compile("<!--.*?-->|<\\?xml-stylesheet[^>]*\\?>", Pattern.DOTALL);

    /** The root element itself: a comment or instruction before it may hold its name too. */
    private static final Pattern ROOT = Pattern.compile(
            "\\A\uFEFF?(?:\\s++|<!--.*?-->|<\\?.*?\\?>)*+(<(?:[\\w.-]+:)?ClinicalDocument\\b)", Pattern.DOTALL);

    /** The document, naming this entry's published address in its one live stylesheet instruction. */
    static byte[] naming(byte[] cda, String entry) {
        String xml = new String(cda, StandardCharsets.UTF_8);
        Matcher start = ROOT.matcher(xml);
        assertTrue(start.find(), "a ClinicalDocument");
        int root = start.start(1);
        int[] seen = {0};
        String prolog = STYLESHEET_OR_COMMENT.matcher(xml.substring(0, root)).replaceAll(m -> {
            if (m.group().startsWith("<!--")) return Matcher.quoteReplacement(m.group());
            seen[0]++;
            return Matcher.quoteReplacement("<?xml-stylesheet type=\"text/xsl\" href=\"http://pub.e-tervis.ee/"
                    + "standards2/Standards/" + entry.replaceFirst("/", "/XSL/") + "\"?>");
        });
        assertEquals(1, seen[0], "live stylesheet instructions");
        return (prolog + xml.substring(root)).getBytes(StandardCharsets.UTF_8);
    }

    /** Writes a table that is the published one unless a unit or a second result differs, so it is read as the page. */
    private static final String UNITS = "strict/controls-tsk-units.xsl";

    /** Likewise, unless a colonoscopy has several findings. */
    private static final String COLONOSCOPY = "strict/controls-tsk-colonoscopy.xsl";

    /** Likewise, unless an operation has further codes or a site. */
    private static final String OPERATIONS = "strict/controls-tsk-operations.xsl";

    /** The published blood pressure and pulse but for a space before the unit, which strict adds to the page. */
    private static final String PULSE = "strict/repair-tsk-pulse.xsl";

    /** Draws the published page without what the document denies or cancels, and names that after the page. */
    private static final String WITHHELD = "strict/controls-withheld.xsl";

    /** HTML policy rule 31: the document the page is drawn from. A nullified analysis is all that the documents have. */
    private static byte[] withoutNullified(String name, byte[] cda) {
        String xml = new String(cda, StandardCharsets.UTF_8);
        if (!StrictCatalogue.pinned().entry(name).modules().contains(WITHHELD) || !xml.contains("\"nullified\""))
            return cda;
        var document = Jsoup.parse(xml, "", org.jsoup.parser.Parser.xmlParser());
        document.outputSettings().prettyPrint(false);
        document.select("entry:has(> procedure > statusCode[code=nullified])").remove();
        return document.outerHtml().getBytes(StandardCharsets.UTF_8);
    }

    /** What stands after the page by HTML policy rule 31; {@link StrictWithheldTest} reads it. */
    static void removeRest(Document strict) {
        var rest = strict.selectFirst("h3:matchesOwn(^Dokumendi ülejäänud andmed$)");
        if (rest == null) return;
        rest.parent().remove();
        // The note before the page is there for these parts, unless the page has some of its own.
        var body = strict.body();
        Element note = body.child(0);
        if (note.text().equals(StrictParts.Words.EST.topLine)
                && !body.text().replace(note.text(), "").contains(StrictParts.Words.EST.part)) note.remove();
    }

    /** Functions that replace nothing of the page; the instrumented stylesheet calls them. */
    private static final String FUNCTIONS = "strict/units.xsl";

    /** The published page stops, or shows numbers for words, where a file it looks up was never published. */
    private static final String VOCABULARIES = "strict/vocabularies";

    /** The instrumented stylesheet with nothing emptied, serialized as the published render is. */
    static Document audit(String name, byte[] cda, String nonce) throws Exception {
        return audit(name, cda, nonce, true, true);
    }

    /** Without what strict adds (HTML policy rules 17 to 19, 21 and 24), this is the published page. */
    private static Document audit(String name, byte[] cda, String nonce, boolean always, boolean attributes)
            throws Exception {
        var transformer = auditTemplates(name, always, attributes).newTransformer();
        transformer.setParameter(StrictInstrumenter.NONCE_PARAM, nonce);
        transformer.setOutputProperty(OutputKeys.METHOD, "html");
        transformer.setOutputProperty(OutputKeys.VERSION, "5.0");
        StringWriter out = new StringWriter();
        transformer.transform(new StreamSource(new ByteArrayInputStream(cda)), new StreamResult(out));
        // A text straight in a row, which a parser would move out of the table: strict gives it a cell (rule 30).
        Document page =
                Jsoup.parse(out.toString().replaceAll("(<tr\\b[^>]*>)([^<]*[^<\\s][^<]*)(</tr>)", "$1<td>$2</td>$3"));
        // The lines after a lab table for the results that the page leaves out (rule 26): StrictLabRowsTest reads them.
        page.select("p:has(> [" + StrictInstrumenter.MARKER + "=" + nonce + ":" + StrictParts.PLACE + "])")
                .remove();
        removeLineOfTheNarrative(page);
        return page;
    }

    /** Writes the words where a cell has a place for them; whether there was one. */
    private static boolean writePlaces(Document page, String nonce) {
        var places = page.select("[" + StrictInstrumenter.MARKER + "=" + nonce + ":" + StrictParts.PLACE + "]");
        places.forEach(place -> place.replaceWith(new org.jsoup.nodes.TextNode(StrictParts.Words.EST.part)));
        // The reference of a row is written as a text first, and so are the words for it.
        var cells = page.select("td:contains(" + nonce + "):not(:has(td))");
        cells.forEach(cell -> cell.text(StrictParts.Words.EST.part));
        return !places.isEmpty() || !cells.isEmpty();
    }

    /** The line for results that the table of the narrative may lack (rule 21): StrictNarrativeResultsTest reads it. */
    private static void removeLineOfTheNarrative(Document page) {
        page.select("p:containsOwn(" + MORE + ")").remove();
    }

    static final String MORE = "Dokumendis võib olla laborianalüüside tulemusi, mida see tabel ei näita.";

    /** Takes these lines from the strict page, with the line at the top that tells of them. */
    private static void removeLinesOfResults(Document strict) {
        removeLineOfTheNarrative(strict);
        for (var words : StrictParts.Words.values()) {
            var lines = strict.select("p").stream()
                    .filter(p -> p.childrenSize() == 0 && p.text().endsWith(": " + words.part))
                    .toList();
            if (lines.isEmpty()) continue;
            lines.forEach(Element::remove);
            strict.select("p").stream()
                    .filter(p -> p.text().equals(words.topLine))
                    .toList()
                    .forEach(Element::remove);
        }
    }

    /** The last few compiled audits: many tests draw one page after another with the same entry. */
    private static final Map<String, Templates> AUDITS = new java.util.LinkedHashMap<>(8, 0.75f, true) {
        @Override
        protected boolean removeEldestEntry(Map.Entry<String, Templates> eldest) {
            return size() > 4;
        }
    };

    /** The published page leaves a result written as attributes out (HTML policy rule 21). */
    private static StrictCatalogue.Record withoutAttributeResult(StrictCatalogue.Record r) {
        return new StrictCatalogue.Record(
                r.id(),
                r.file(),
                r.fileSha256(),
                r.path(),
                r.tag(),
                r.action(),
                r.reason(),
                r.style(),
                r.before(),
                r.follows(),
                r.ownRow(),
                r.results(),
                false);
    }

    private static synchronized Templates auditTemplates(String name, boolean always, boolean attributes)
            throws Exception {
        Templates known = AUDITS.get(name + always + attributes);
        if (known != null) return known;
        StrictCatalogue.Entry entry = StrictCatalogue.pinned().entry(name);
        var resolver = new StrictResourceResolver(
                entry.resources(),
                path -> CdaStylesheets.class.getResourceAsStream(CdaStylesheets.XSL_ROOT + path),
                (path, bytes, systemId) -> {
                    var records = entry.recordsFor(path).stream()
                            .filter(r -> always
                                    || !r.action().addsToThePage()
                                    // The columns are compared with what these write in them.
                                    || attributes && r.action() == StrictCatalogue.Action.UNITS)
                            .map(r -> attributes ? r : withoutAttributeResult(r))
                            .toList();
                    boolean entryModule = path.equals(name);
                    if (records.isEmpty() && !entryModule) return null;
                    return new DOMSource(StrictInstrumenter.instrument(bytes, records, entryModule, false), systemId);
                },
                () -> {});
        var factory = StrictSaxonFactory.create(resolver);
        String file = name.substring(name.lastIndexOf('/') + 1);
        List<String> modules = entry.modules().stream()
                .filter(module -> List.of(UNITS, COLONOSCOPY, FUNCTIONS).contains(module)
                        || always && List.of(PULSE, OPERATIONS).contains(module)
                        || module.startsWith(VOCABULARIES))
                .toList();
        String includes = modules.stream()
                .map(module -> "<xsl:include href=\"../" + module + "\"/>")
                .collect(java.util.stream.Collectors.joining());
        Templates templates = factory.newTemplates(
                modules.isEmpty()
                        ? resolver.resolve(file, "forge-strict:/" + name)
                        : new StreamSource(
                                new java.io.StringReader("<xsl:stylesheet version=\"3.0\""
                                        + " xmlns:xsl=\"http://www.w3.org/1999/XSL/Transform\"><xsl:import href=\""
                                        + file + "\"/>" + includes + "</xsl:stylesheet>"),
                                "forge-strict:/" + name.substring(0, name.lastIndexOf('/') + 1) + "modules.xsl"));
        AUDITS.put(name + always + attributes, templates);
        return templates;
    }

    /** How {@link #compare} brings the published page's text to the strict page's at one marked site. */
    @FunctionalInterface
    interface SiteText {
        void apply(Element site, StrictCatalogue.Record record);
    }

    /** HTML policy rule 14: a value in a cell the note names or, where it names none, in any cell. */
    private static boolean showsAResult(Element table, StrictCatalogue.Record note, String nonce) {
        return table.select("td").stream()
                .filter(cell -> note.results().isEmpty()
                        || note.results()
                                .contains(cell.attr(StrictInstrumenter.MARKER).replace(nonce + ":", "")))
                .anyMatch(cell -> !cell.text().isBlank());
    }

    /** What each action does to the text; an action absent here changes nothing. */
    private static final Map<StrictCatalogue.Action, SiteText> SITE_TEXT = Map.of(
            StrictCatalogue.Action.DROP,
            (site, record) -> site.remove(),
            StrictCatalogue.Action.UNSUPPORTED,
            (site, record) -> {
                // The published lab block, its placeholders unfilled: the lab module draws it instead, and
                // LabViewEquivalenceTest compares the two tables.
                if (isLabView(record)) site.remove();
            });

    static void compare(String name, byte[] cda) throws Exception {
        compare(name, cda, Map.of());
    }

    /**
     * Asserts that instrumentation changes nothing a reader sees, and that the strict text is the published text with
     * each site's action applied. It cannot see a site that should not have been dropped: {@link StrictPageTextTest}
     * compares the strict text with the page as a browser draws it.
     *
     * @param siteText what an action does to the text, in place of or beside the defaults ({@code CONTROL})
     */
    static void compare(String name, byte[] cda, Map<StrictCatalogue.Action, SiteText> siteText) throws Exception {
        String nonce = StrictRender.nonce();
        byte[] drawn = withoutNullified(name, cda);
        Document audit = audit(name, drawn, nonce);
        String published = Jsoup.parse(CdaStylesheets.render(drawn, CdaStylesheets.Scripts.KEEP)
                        .html())
                .body()
                .text();
        assertEquals(published, audit(name, drawn, nonce, false, false).body().text(), name);

        StrictCatalogue.Entry entry = StrictCatalogue.pinned().entry(name);
        int dropped = 0;
        // A result that is no number stands in its cell as the words (HTML policy rule 21).
        boolean places = writePlaces(audit, nonce);
        for (var marked : audit.select("[" + StrictInstrumenter.MARKER + "]")) {
            String value = marked.attr(StrictInstrumenter.MARKER);
            assertTrue(value.startsWith(nonce + ":"), value);
            var record = entry.records().get(value.substring(nonce.length() + 1));
            assertNotNull(record, value);
            if (record.action() == StrictCatalogue.Action.DROP) dropped++;
            SiteText text = siteText.getOrDefault(record.action(), SITE_TEXT.get(record.action()));
            if (text != null) text.apply(marked, record);
            if (entry.flagClasses().stream().anyMatch(marked::hasClass) && showsAMark(marked)) {
                // HTML policy rule 12.
                marked.appendText(StrictHtmlReconstructor.ABNORMAL_MARKER);
            }
            // HTML policy rules 13 and 14.
            if (record.before() != null && (!record.isNote() || showsAResult(marked, record, nonce)))
                marked.before(new Element(record.isNote() ? "p" : "h2").text(record.before()));
        }
        assertTrue(dropped > 0, name);
        var result = CdaStylesheets.renderStrict(cda, OPTIONS);
        assertEquals(name, result.entry());
        var strict = Jsoup.parse(result.html());
        removeLabTables(name, strict);
        removeLinesOfResults(strict);
        // The general page has its own list, and no note before the page.
        if (StrictCatalogue.pinned().entry(name).modules().contains(WITHHELD)) removeRest(strict);
        if (places)
            strict.select("p").stream()
                    .filter(p -> p.text().equals(StrictParts.Words.EST.topLine))
                    .toList()
                    .forEach(Element::remove);
        assertEquals(audit.body().text(), strict.body().text(), name);
    }

    /**
     * Asserts that each table cell the published screen view shows stands under the same heading on the strict page.
     * Strict also shows the columns the screen hides, and a row that lacks a cell of such a column would move its later
     * values under a wrong heading; no comparison of text sees that.
     */
    static void compareColumns(String name, byte[] cda) throws Exception {
        String nonce = StrictRender.nonce();
        // With the results written as attributes: each has a cell that stands under a heading too (rule 21).
        Document page = audit(name, withoutNullified(name, cda), nonce, false, true);
        writePlaces(page, nonce);
        StrictCatalogue.Entry entry = StrictCatalogue.pinned().entry(name);
        for (var marked : page.select("[" + StrictInstrumenter.MARKER + "]")) {
            var record =
                    entry.records().get(marked.attr(StrictInstrumenter.MARKER).substring(nonce.length() + 1));
            if (record.action() == StrictCatalogue.Action.DROP || isLabView(record)) marked.remove();
        }
        var strict = Jsoup.parse(CdaStylesheets.renderStrict(cda, OPTIONS).html());
        removeLabTables(name, strict);
        removeLinesOfResults(strict);
        // The general page has its own list, and no note before the page.
        if (StrictCatalogue.pinned().entry(name).modules().contains(WITHHELD)) removeRest(strict);
        // A part that the page leaves out without a word has a cell of its own, with its name and the words for it.
        strict.select("td").stream()
                .filter(cell -> java.util.Arrays.stream(StrictParts.Words.values())
                        .anyMatch(words -> cell.text().endsWith(": " + words.part)))
                .toList()
                .forEach(Element::remove);
        // The recorded decision of a declaration of will has a cell of its own too.
        strict.select("td").stream()
                .filter(cell -> cell.text().matches("Otsus: (nõusolek|keeldumine)( \\(keht(is|iv) kuni [^)]*\\))?"))
                .toList()
                .forEach(Element::remove);
        // HTML policy rules 17 to 19: without the columns strict adds, the rest of the table is the published one.
        if (entry.records().values().stream().anyMatch(r -> r.action().addsToThePage()))
            for (String heading : java.util.List.of(RESULT, EXAMINATION, ADEQUACY)) {
                if (!pathologyHeading(page, heading).isEmpty()) continue;
                for (var value : pathologyValues(strict, heading)) value.empty();
                pathologyHeading(strict, heading).forEach(Element::empty);
            }
        if (entry.modules().contains("strict/dental.xsl")) {
            removeChart(strict, name);
            removeToothWithoutWork(strict);
        }
        if (name.equals("4.0/epikriis.xsl")) removeAddedResults(page, strict);
        number(page);
        number(strict);
        assertEquals(
                page.select("[data-cell]").size(), strict.select("[data-cell]").size(), name + ": cells");
        for (String hidden : entry.hiddenClasses()) page.select("." + hidden).remove();
        for (String hidden : entry.hiddenIds())
            page.select("[id=" + hidden + "]").remove();
        var onScreen = headings(page);
        var inStrict = headings(strict);
        for (var cell : onScreen.entrySet()) {
            Element heading = inStrict.get(cell.getKey());
            assertEquals(
                    cell.getValue() == null ? "" : cell.getValue().attr("data-cell"),
                    heading == null ? "" : heading.attr("data-cell"),
                    () -> name + ": \""
                            + strict.selectFirst("[data-cell=" + cell.getKey() + "]")
                                    .text()
                            + "\" stands under \"" + (heading == null ? "" : heading.text())
                            + "\", on the screen under \""
                            + (cell.getValue() == null ? "" : cell.getValue().text()) + "\"");
        }
    }

    /**
     * The chart of the teeth is a table on the strict page alone (HTML policy rule 7): the published page sets the same
     * places by coordinates, so it has no cells to compare. {@code StrictDentalTest} checks what stands in each place.
     */
    private static void removeChart(Document strict, String name) {
        var charts = strict.select("table").stream()
                .filter(table -> table.select("> tbody > tr").size() == 2
                        && table.select("> tbody > tr").stream()
                                .allMatch(row -> row.select("> td").size() == 16))
                .toList();
        assertEquals(1, charts.size(), name + ": charts");
        charts.get(0).remove();
    }

    /**
     * The published page gives a diagnosis without work the picture of the whole mouth, also when it names a tooth. The
     * strict page has the number of the tooth there, so that cell alone has no counterpart.
     */
    private static void removeToothWithoutWork(Document strict) {
        for (var row : strict.select("table:has(> tbody > tr > th:containsOwn(Visiidi kuupäev)) > tbody > tr")) {
            var cells = row.select("> td");
            int work = cells.size() - 2;
            if (work >= 2 && !cells.get(work).hasText()) cells.get(work - 2).empty();
        }
    }

    /** The rows for results that are no number, which the page of 4.0 leaves out (HTML policy rule 28). */
    private static void removeAddedResults(Document page, Document strict) {
        java.util.function.Function<Element, String> analysis = row -> String.join(
                "|", row.select("> td").stream().limit(3).map(Element::text).toList());
        String rows = "tr:has(> td:nth-child(4))";
        var published = page.select(rows).stream().map(analysis).toList();
        for (Element row : strict.select(rows)) if (!published.contains(analysis.apply(row))) row.remove();
    }

    static final String PATHOLOGY = "h2:containsOwn(Patoloogia uuringud) ~ table";

    static final String RESULT = "Tulemus";
    static final String EXAMINATION = "Uuring LOINC järgi";
    static final String ADEQUACY = "Proovimaterjali adekvaatsus";

    /** The headings of the pathology table with exactly this text. */
    static java.util.List<Element> pathologyHeading(Document html, String text) {
        return html.select(PATHOLOGY + " th").stream()
                .filter(th -> th.text().equals(text))
                .toList();
    }

    /** The cells of the pathology table that hold text and stand under this heading, in document order. */
    static java.util.List<Element> pathologyValues(Document html, String heading) {
        number(html);
        var out = new ArrayList<Element>();
        for (var cell : headings(html).entrySet())
            if (cell.getValue() != null && cell.getValue().text().equals(heading)) {
                Element value = html.selectFirst("[data-cell=" + cell.getKey() + "]");
                if (html.select(PATHOLOGY).stream()
                        .anyMatch(table -> value.parents().contains(table))) out.add(value);
            }
        return out;
    }

    /** The columns each row of this table fills, with the cells that reach into it from above, in order. */
    static java.util.List<Integer> widths(Element table) {
        var out = new ArrayList<Integer>();
        var above = new java.util.HashMap<Integer, Integer>();
        for (var row : table.select("> tr, > thead > tr, > tbody > tr")) {
            int width = (int) above.values().stream().filter(left -> left > 0).count();
            var next = new java.util.HashMap<Integer, Integer>();
            above.forEach((c, left) -> next.put(c, left - 1));
            int column = 0;
            for (var cell : row.children())
                for (int i = 0; i < span(cell, "colspan"); i++) {
                    while (above.getOrDefault(column, 0) > 0) column++;
                    next.put(column++, span(cell, "rowspan") - 1);
                    width++;
                }
            above.clear();
            above.putAll(next);
            out.add(width);
        }
        return out;
    }

    /** Numbers the cells that hold text, which are the same ones, in the same order, on both pages. */
    private static void number(Document html) {
        int n = 0;
        html.select("[data-cell]").removeAttr("data-cell");
        for (var cell : html.select("td, th"))
            if (!cell.text().replace('\u00a0', ' ').isBlank()) cell.attr("data-cell", String.valueOf(n++));
    }

    /** Each numbered value cell with the nearest heading above it in its column, or null. */
    private static Map<String, Element> headings(Document html) {
        var out = new java.util.LinkedHashMap<String, Element>();
        for (var table : html.select("table")) {
            var taken = new java.util.HashMap<Integer, Integer>();
            var above = new java.util.HashMap<Integer, Element>();
            for (var row : table.select("> tr, > thead > tr, > tbody > tr, > tfoot > tr")) {
                int column = 0;
                var next = new java.util.HashMap<Integer, Integer>();
                taken.forEach((c, left) -> {
                    if (left > 1) next.put(c, left - 1);
                });
                for (var cell : row.children()) {
                    while (taken.getOrDefault(column, 0) > 0) column++;
                    if (cell.hasAttr("data-cell") && cell.normalName().equals("td"))
                        out.put(cell.attr("data-cell"), above.get(column));
                    int across = span(cell, "colspan");
                    for (int c = column; c < column + across; c++) {
                        if (cell.normalName().equals("th")) above.put(c, cell);
                        if (span(cell, "rowspan") > 1) next.put(c, span(cell, "rowspan") - 1);
                    }
                    column += across;
                }
                taken.clear();
                taken.putAll(next);
            }
        }
        return out;
    }

    private static int span(Element cell, String attribute) {
        String value = cell.attr(attribute).strip();
        return value.matches("[1-9][0-9]{0,3}") ? Integer.parseInt(value) : 1;
    }

    /**
     * Asserts that a document's strict page is its draft reference, byte for byte, or writes the reference under
     * {@code -Pforge.cda.reference.update}. A reference shows that the output is stable; it is not approved as right.
     */
    static void compareReference(String file, byte[] cda) throws Exception {
        Path reference = Path.of(System.getProperty("forge.cda.reference")).resolve(file);
        String html = CdaStylesheets.renderStrict(cda, OPTIONS).html();
        if (Boolean.getBoolean("forge.cda.reference.update")) {
            Files.createDirectories(reference.getParent());
            Files.writeString(reference, html);
            return;
        }
        assertTrue(Files.exists(reference), file + " is missing; run with -Pforge.cda.reference.update");
        assertEquals(Files.readString(reference), html, file);
    }

    /**
     * Asserts that the strict page marks exactly the values the published page marks as abnormal by a class alone, and
     * returns how many. Compared by their text, so a mark on the wrong value fails even when the number is right.
     * {@code onlyStrict} names the values the published page leaves unmarked and the strict page has to mark.
     */
    static int compareMarks(String name, byte[] cda, String flaggedOnThePage, String... onlyStrict) throws Exception {
        var published = new ArrayList<String>();
        for (var value : Jsoup.parse(
                        CdaStylesheets.render(cda, CdaStylesheets.Scripts.KEEP).html())
                .select(flaggedOnThePage)) if (showsAMark(value)) published.add(value.text());
        var result = CdaStylesheets.renderStrict(cda, OPTIONS);
        assertEquals(name, result.entry());
        var page = Jsoup.parse(result.html());
        removeLabTables(name, page);
        var strict = new ArrayList<String>();
        for (var value : page.select("td, th, span")) {
            if (!value.ownText().endsWith(StrictHtmlReconstructor.ABNORMAL_MARKER.strip())) continue;
            String text = value.text();
            strict.add(text.substring(
                            0,
                            text.length()
                                    - StrictHtmlReconstructor.ABNORMAL_MARKER
                                            .strip()
                                            .length())
                    .strip());
        }
        for (String value : onlyStrict) {
            assertFalse(published.contains(value), name + ": the published page marks " + value);
            assertTrue(strict.remove(value), name + ": no mark on " + value);
        }
        assertEquals(published, strict, name);
        return published.size();
    }

    /** The page's red border shows on an empty cell; its red letters need a letter. */
    private static boolean showsAMark(Element value) {
        return value.hasClass("red-left-border")
                || !value.text().replace('\u00a0', ' ').isBlank();
    }

    /** Takes out what a lab module drew, which the published page holds only once its script ran. */
    private static void removeLabTables(String name, Document strict) {
        // The general page copies tables with such headings from the text itself.
        if (StrictCatalogue.pinned().entry(name).modules().stream().noneMatch(m -> m.startsWith("strict/labs"))) return;
        for (var table : strict.select("table")) {
            var head = table.selectFirst("> thead > tr");
            if (head == null) continue;
            var names = head.children().eachText();
            // The table of tsk.xsl has the same heading as that of an answer, and a line with the day over each group.
            if (names.equals(LabTskTable.HEADER) && table.selectFirst("> tbody > tr > th[colspan]") != null) {
                table.parent().remove();
                continue;
            }
            if (!names.equals(LabTable.HEADER) && !names.equals(LabTable.ANSWER_HEADER)) continue;
            // An answer has a table for each specimen in one block, which goes with the first.
            Element block = table.parent().parent();
            if (block.hasParent()) block.remove();
        }
    }

    /** The record of the vendored template the lab module overrides: the script-filled lab block. */
    static boolean isLabView(StrictCatalogue.Record record) {
        if (record.action() == StrictCatalogue.Action.UNSUPPORTED
                && record.reason()
                        .matches("lab table the published page fills with its script; strict/labs[a-z0-9.-]*\\.xsl"
                                + " overrides this template, so the site is reached only without that module"))
            return true;
        String block = "/{http://www.w3.org/1999/XSL/Transform}for-each[1]/div[1]";
        return record.file().endsWith("/common/templates/analysis-template.xsl")
                        && record.path().contains("template[5]" + block)
                || record.file().endsWith("/tsk.xsl")
                        && record.action() == StrictCatalogue.Action.UNSUPPORTED
                        && record.path().endsWith("template[25]" + block + "/div[1]");
    }

    /**
     * The KEEP and CONTROL sites of an entry that none of these documents reaches, as {@code id reason} with a
     * tab between: what its tests say nothing about.
     */
    static TreeSet<String> unreached(String name, Iterable<byte[]> documents) throws Exception {
        StrictCatalogue.Entry entry = StrictCatalogue.pinned().entry(name);
        var open = new TreeSet<String>();
        for (var record : entry.records().values()) {
            if (record.action() == StrictCatalogue.Action.KEEP || record.action() == StrictCatalogue.Action.CONTROL)
                open.add(record.id());
        }
        for (byte[] cda : documents) {
            String nonce = StrictRender.nonce();
            for (var marked : audit(name, cda, nonce).select("[" + StrictInstrumenter.MARKER + "]"))
                open.remove(marked.attr(StrictInstrumenter.MARKER).substring(nonce.length() + 1));
        }
        var out = new TreeSet<String>();
        for (String id : open) out.add(id + "\t" + entry.records().get(id).reason());
        return out;
    }
}
