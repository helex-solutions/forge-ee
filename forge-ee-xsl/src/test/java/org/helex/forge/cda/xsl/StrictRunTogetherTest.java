package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.List;
import java.util.function.Consumer;
import java.util.stream.Stream;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.jsoup.parser.Parser;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

/**
 * HTML policy rule 22: two values that the published page writes with nothing between them are never shown as one. The
 * published page does the same, so comparing with it cannot find this.
 */
class StrictRunTogetherTest {
    static final String LAB = "procedure > entryRelationship > observation > entryRelationship > observation";
    private static final String DRUG = "substanceAdministration > entryRelationship:has(> substanceAdministration)";
    private static final String NAME = "manufacturedLabeledDrug > name";
    private static final String SIZE = "entryRelationship:has(> observation > code[code=255506008])";

    static final String GRID = "section:has(> code[code=ANA]) > entry > " + LAB + " > value[value]";

    private static StrictPages pages;

    private static synchronized StrictPages pages() throws Exception {
        if (pages == null) {
            Path root = Path.of(StrictRunTogetherTest.class
                    .getResource("/org/helex/forge/cda/xsl/strict-pages")
                    .toURI());
            pages = new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root);
        }
        return pages;
    }

    static Stream<String> entries(StrictCatalogue.Action action) throws Exception {
        return pages().pages.stream()
                .map(StrictPages.Page::entry)
                .distinct()
                .sorted()
                .filter(entry -> StrictCatalogue.pinned().entry(entry).records().values().stream()
                        .anyMatch(r -> r.action() == action));
    }

    static Stream<String> oldLabTables() throws Exception {
        return entries(StrictCatalogue.Action.SINGLE).filter(e -> e.contains("vastusSaatekirjale"));
    }

    static Stream<String> devices() throws Exception {
        return entries(StrictCatalogue.Action.SINGLE).filter(e -> e.matches("[89].*"));
    }

    /** The pages of 4.0 to 7.0 that draw a table with a row for each analysis and a column for each time. */
    static Stream<String> grids() throws Exception {
        return entries(StrictCatalogue.Action.REFERENCE);
    }

    static Stream<String> medicines() throws Exception {
        return entries(StrictCatalogue.Action.APART);
    }

    @ParameterizedTest
    @MethodSource("oldLabTables")
    void twoResultsInOneCellAreRefused(String entry) throws Exception {
        refused(entry, LAB + " > value[value]", "572", value -> {
            twin(value).attr("value", "72");
            value.attr("value", "5");
        });
        refused(entry, LAB + ":has(> value[value])", "572", result -> {
            twin(result.parent()).selectFirst("value").attr("value", "72");
            result.selectFirst("value").attr("value", "5");
        });
        // One result and an empty one read as the one.
        shown(entry, LAB + " > value[value]", "777", value -> {
            twin(value).removeAttr("value").removeAttr("unit");
            value.attr("value", "777");
        });
    }

    @ParameterizedTest
    @MethodSource("oldLabTables")
    void twoReferencesInOneCellAreRefused(String entry) throws Exception {
        String holder = "observation:has(> entryRelationship > observation > value) > referenceRange";
        refused(entry, holder, "10*93 - 7", range -> {
            range.children().remove();
            range.append("<observationRange><value unit=\"10*9\"><low value=\"3\"/><high value=\"7\"/></value>"
                    + "</observationRange>");
            twin(range);
        });
    }

    /** One row, one reference and one unit for all results: a result in another unit would be read in the first one. */
    @ParameterizedTest
    @MethodSource("grids")
    void aRowOfResultsHasOneReference(String entry) throws Exception {
        Consumer<Element> same = value -> {
            Element first = value.closest("entry");
            first.select("referenceRange").remove();
            value.parent().parent().parent().appendChild(range(3, 9, "g/L"));
            value.attr("value", "777");
            Element next = twin(first);
            next.select("value[value=777]").attr("value", "888");
            // Of another time: 4.0 has one cell for each time and shows one result in it.
            for (Element e : next.getAllElements())
                if (e.normalName().endsWith("effectivetime") && e.hasAttr("value")) e.attr("value", "20200102");
        };
        String shown = drawn(entry, 5, GRID, same);
        assertTrue(shown.contains("3 - 9 g/L") && shown.contains("777") && shown.contains("888"), entry);
        for (Consumer<Element> other : List.<Consumer<Element>>of(
                v -> v.attr("unit", "mg/L"), v -> v.selectFirst("high").attr("value", "8"), v -> {
                    v.selectFirst("high").remove();
                    v.selectFirst("low").attr("value", "3.0");
                })) {
            Consumer<Element> change = same.andThen(value ->
                    other.accept(value.closest("entry").nextElementSibling().selectFirst("referenceRange value")));
            // 4.0 gives other bounds a row of their own.
            if (entry.startsWith("4.")
                    && !new String(at(entry, 5, GRID, change), StandardCharsets.UTF_8).contains("mg/L")) continue;
            refusedAt(entry, 5, GRID, change);
        }
        // 5 and 5.0 are one number, and a result without a reference says nothing against that of the row.
        drawn(
                entry,
                5,
                GRID,
                same.andThen(value -> value.closest("entry")
                        .nextElementSibling()
                        .selectFirst("referenceRange low")
                        .attr("value", "3.0")));
        drawn(
                entry,
                5,
                GRID,
                same.andThen(value -> value.closest("entry")
                        .nextElementSibling()
                        .select("referenceRange")
                        .remove()));
    }

    @ParameterizedTest
    @MethodSource("grids")
    void aSecondResultOfOneAnalysisIsNotLeftOut(String entry) throws Exception {
        refusedAt(entry, 5, GRID, value -> twin(value).attr("value", "72"));
        refusedAt(
                entry,
                5,
                GRID,
                value -> twin(value.parent().parent()).selectFirst("value").attr("value", "72"));
    }

    /** From one reference the lower bound and from the next the upper one: a range nobody wrote. */
    @ParameterizedTest
    @MethodSource("grids")
    void aReferenceIsNeverMadeOfTwo(String entry) throws Exception {
        refusedAt(entry, 5, GRID, value -> {
            Element analysis = value.parent().parent().parent();
            analysis.select("> referenceRange").remove();
            Element low = range(3, 9, "g/L");
            low.selectFirst("high").remove();
            Element high = range(3, 7, "g/L");
            high.selectFirst("low").remove();
            analysis.appendChild(low);
            analysis.appendChild(high);
        });
    }

    /** Documents of the first versions: a result of the analysis and one below it, both of one time. */
    @ParameterizedTest
    @MethodSource("grids")
    void twoResultsOfOneTimeAreRefusedInTheFirstVersions(String entry) throws Exception {
        if (entry.contains("saatekiri")) return; // They show the table of the narrative.
        Consumer<Element> below = value -> {
            value.parent().select("> effectiveTime").remove();
            value.before("<effectiveTime value=\"20200102\"/>");
            value.text("5");
            StrictDatedTest.date(value.ownerDocument());
        };
        assertTrue(drawn(entry, 2, GRID, below).contains("02.01.2020"), entry);
        refusedAt(
                entry,
                2,
                GRID,
                below.andThen(value ->
                        twin(value.parent().parent()).selectFirst("value").text("72")));
        if (entry.matches("[67].*")) {
            refusedAt(entry, 2, GRID, below.andThen(value -> {
                Element analysis = value.parent().parent().parent();
                analysis.select("> effectiveTime, > value").remove();
                analysis.selectFirst("> code").after("<effectiveTime value=\"20200102\"/><value>72</value>");
            }));
        }
    }

    @ParameterizedTest
    @MethodSource("devices")
    void twoSizesOfADeviceAreRefused(String entry) throws Exception {
        refused(entry, SIZE, "1820", size -> {
            size.selectFirst("value").attr("value", "18").removeAttr("unit");
            twin(size).selectFirst("value").attr("value", "20");
        });
    }

    @ParameterizedTest
    @MethodSource("medicines")
    void preparationsAreRefusedOnlyWhenTheirNumbersTouch(String entry) throws Exception {
        refused(entry, DRUG, "Naatriumkloriid 0.95-FU", drug -> {
            twin(drug).selectFirst(NAME).text("5-FU 250 mg");
            drug.selectFirst(NAME).text("Naatriumkloriid 0.9");
        });
        shown(entry, DRUG, "Amoxin 500 mgNaatriumkloriid 0.9%", drug -> {
            twin(drug).selectFirst(NAME).text("Naatriumkloriid 0.9%");
            drug.selectFirst(NAME).text("Amoxin 500 mg");
        });
    }

    /** The stylesheets from 8.0 on write the instructions one after the other, the earlier ones only the first. */
    @ParameterizedTest
    @MethodSource("medicines")
    void instructionsForADoseAreRefusedWhenTheirNumbersTouch(String entry) throws Exception {
        if (entry.startsWith("6.") || entry.startsWith("7.")) return;
        String kind = "<entryRelationship typeCode=\"SUBJ\"><act classCode=\"ACT\" moodCode=\"INT\">"
                + "<code code=\"PINSTRUCT\"/><text>%s</text></act></entryRelationship>";
        String medicine =
                "section > entry > substanceAdministration:has(> entryRelationship > substanceAdministration)";
        refused(entry, medicine, "1 tbl x 32 tbl x 2", m -> {
            m.append(kind.formatted("1 tbl x 3") + kind.formatted("2 tbl x 2"));
        });
        refused(entry, medicine, "1 tbl x 32 tbl x 2", m -> {
            m.select("> text").remove();
            m.selectFirst("> code").after("<text>1 tbl x 3</text>");
            m.append(kind.formatted("2 tbl x 2"));
        });
        shown(entry, medicine, "1 tbl x 3.Rohke veega.", m -> {
            m.append(kind.formatted("1 tbl x 3.") + kind.formatted("Rohke veega."));
        });
    }

    /** The number is of one element and the unit of the next: the page would read 777 mmHg where nobody wrote it. */
    @Test
    void aNumberNeverGetsTheUnitOfAnother() throws Exception {
        for (String entry : List.of("5.1/ambulatoorne.xsl", "7.0/saatekiri.xsl", "8.2/oendusepikriis.xsl")) {
            String pressure = "section observation > value[unit=mmHg]";
            String read = "777 mmHg";
            refused(entry, pressure, entry.startsWith("5.") ? "777mmHg" : read, value -> {
                twin(value);
                value.attr("value", "777").removeAttr("unit");
            });
            shown(entry, pressure, read, value -> value.attr("value", "777"));
        }
    }

    /** Of two values of one finding the page shows the first alone, and nothing says that there is another. */
    @Test
    void aSecondValueOfAFindingIsNotLeftOut() throws Exception {
        for (String entry : List.of(
                "5.1/ambulatoorne.xsl",
                "5.2/ambulatoorne.xsl",
                "6.0/ambulatoorne.xsl",
                "7.0/ambulatoorne.xsl",
                "6.1/tsk.xsl",
                "7.0/tsk.xsl",
                "7.0/saatekiri.xsl",
                "8.2/oendusepikriis.xsl")) {
            // Weight, height and waist, of the entries that have them, and a pressure.
            for (String finding : List.of(
                    "section observation:has(> code[code=363809009]) > value[value]",
                    "section observation:has(> code[code=50373000]) > value[value]",
                    "section observation:has(> code[code=276361009]) > value[value]",
                    "section observation > value[unit=mmHg]")) {
                if (!has(entry, finding)) {
                    assertTrue(!entry.startsWith("5."), entry + " has no " + finding);
                    continue;
                }
                shown(entry, finding, "777", value -> value.attr("value", "777"));
                refused(entry, finding, "777", value -> {
                    value.attr("value", "777");
                    twin(value).attr("value", "888");
                });
            }
        }
        for (String entry : List.of("5.1/ambulatoorne.xsl", "5.2/ambulatoorne.xsl"))
            refused(entry, "section observation > value:has(> numerator[unit])", "kg", StrictRunTogetherTest::twin);
    }

    /** Two results of one parameter and one time, in one document entry or in two: both are shown, or none. */
    @ParameterizedTest
    @MethodSource("grids")
    void aSecondResultOfOneTimeIsNotLeftOut(String entry) throws Exception {
        for (int version : new int[] {2, 5}) {
            if (version == 2 && entry.contains("saatekiri")) continue; // They show the table of the narrative.
            for (String again : List.of("parameter", "entry")) {
                byte[] cda = at(entry, version, GRID, value -> {
                    value.closest("entry").select("referenceRange").remove();
                    if (version == 2) {
                        value.parent().select("> effectiveTime").remove();
                        value.before("<effectiveTime value=\"20200102\"/>");
                        value.text("777");
                    } else value.attr("value", "777");
                    Element whole = again.equals("entry")
                            ? value.closest("entry")
                            : value.parent().parent().parent().parent();
                    Element second =
                            twin(whole).selectFirst(version == 2 ? "value:containsOwn(777)" : "value[value=777]");
                    if (version == 2) second.text("888");
                    else second.attr("value", "888");
                });
                String text;
                try {
                    text = Jsoup.parse(CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS)
                                    .html())
                            .text();
                } catch (CdaXmlException refusal) {
                    assertEquals("UNSAFE_FIDELITY", refusal.getMessage());
                    continue;
                }
                assertTrue(
                        text.contains("777") && text.contains("888"),
                        entry + " " + version + ": a second " + again + " is left out");
            }
        }
    }

    /** The unit of the published sample: pulse 65 and 1/min read 651/min on the published page (rule 25). */
    @Test
    void aPulseReadsAsItsNumberAndItsUnit() throws Exception {
        for (String entry : List.of("5.1/ambulatoorne.xsl", "5.2/ambulatoorne.xsl")) {
            byte[] cda = changed(entry, "section observation > value[unit=1/min]", value -> {});
            String published = Jsoup.parse(CdaStylesheets.render(cda, CdaStylesheets.Scripts.KEEP)
                            .html())
                    .text();
            assertTrue(published.contains("löögisagedus: 651/min"), entry);
            String strict = Jsoup.parse(CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS)
                            .html())
                    .text();
            assertTrue(strict.contains("löögisagedus: 65 1/min"), entry);
            // Without a unit there is no space to put.
            shown(entry, "section observation > value[unit=1/min]", "löögisagedus: 65", v -> v.removeAttr("unit"));
        }
    }

    /** Every unit of every document begins with digits of its own here: none may stand directly after a digit. */
    @Test
    void noUnitThatBeginsWithADigitRunsIntoItsNumber() throws Exception {
        var found = new java.util.TreeSet<String>();
        int units = 0;
        for (var page : pages().pages) {
            Document doc = Jsoup.parse(new String(page.cda(), StandardCharsets.UTF_8), "", Parser.xmlParser());
            doc.outputSettings().prettyPrint(false);
            for (Element e : doc.select("[unit]"))
                if (!e.attr("unit").equals("1") && !e.attr("unit").isBlank()) {
                    e.attr("unit", "4321" + e.attr("unit"));
                    units++;
                }
            String text = Jsoup.parse(CdaStylesheets.renderStrict(
                                    doc.outerHtml().getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS)
                            .html())
                    .text();
            var run = java.util.regex.Pattern.compile(".{0,30}[0-9]4321\\S*").matcher(text);
            while (run.find()) found.add(page.entry() + ": " + run.group());
        }
        assertTrue(units > 1000, "units: " + units);
        // The health certificate has a repair of its own.
        found.removeIf(place -> place.matches("[67]\\.[01]/tsk\\.xsl: .*"));
        assertEquals(java.util.Set.of(), found);
    }

    /** The same in the stylesheets, where no document reaches the place. */
    @Test
    void everyUnitWrittenDirectlyAfterItsNumberHasASpace() throws Exception {
        String xsl = "http://www.w3.org/1999/XSL/Transform";
        int spaced = 0;
        var without = new java.util.TreeSet<String>();
        for (var entry : StrictCatalogue.pinned().entries().values()) {
            if (entry.name().endsWith("/tsk.xsl")) continue; // It has a repair of its own.
            for (String file : entry.resources().keySet()) {
                if (!file.endsWith(".xsl") || file.startsWith("strict/")) continue;
                byte[] bytes = CdaStylesheets.class
                        .getResourceAsStream(CdaStylesheets.XSL_ROOT + file)
                        .readAllBytes();
                var values = StrictInstrumenter.instrument(bytes, entry.recordsFor(file), true, false)
                        .getElementsByTagNameNS(xsl, "value-of");
                for (int i = 0; i < values.getLength(); i++) {
                    var unit = (org.w3c.dom.Element) values.item(i);
                    String select = unit.getAttribute("select").trim();
                    if (!select.endsWith("/@unit")) continue;
                    boolean space = false;
                    var before = unit.getPreviousSibling();
                    // The checks and the space that strict puts there stand between the two.
                    while (before != null
                            && (before.getNodeType() == org.w3c.dom.Node.COMMENT_NODE
                                    || before instanceof org.w3c.dom.Text text
                                            && text.getData().isBlank()
                                    || "if".equals(before.getLocalName()))) {
                        if (" ".equals(before.getTextContent())
                                && before.getFirstChild() instanceof org.w3c.dom.Element) space = true;
                        before = before.getPreviousSibling();
                    }
                    if (!(before instanceof org.w3c.dom.Element number)
                            || !number.getAttribute("select").trim().equals(select.replaceFirst("/@unit$", "/@value")))
                        continue;
                    if (space) spaced++;
                    else without.add(entry.name() + " " + file + " " + select);
                }
            }
        }
        assertEquals(java.util.Set.of(), without);
        assertEquals(92, spaced);
    }

    private static boolean has(String entry, String selector) throws Exception {
        for (var page : pages().pages)
            if (page.entry().equals(entry)
                    && Jsoup.parse(new String(page.cda(), StandardCharsets.UTF_8), "", Parser.xmlParser())
                                    .selectFirst(selector)
                            != null) return true;
        return false;
    }

    private static Element range(int low, int high, String unit) {
        return Jsoup.parse(
                        "<referenceRange><observationRange><value unit=\"" + unit
                                + "\"><low inclusive=\"true\" value=\"" + low
                                + "\"/><high inclusive=\"true\" value=\"" + high
                                + "\"/></value></observationRange></referenceRange>",
                        "",
                        Parser.xmlParser())
                .selectFirst("referenceRange");
    }

    private static Element twin(Element e) {
        Element copy = e.clone();
        e.after(copy);
        return copy;
    }

    private static void refused(String entry, String selector, String misread, Consumer<Element> change)
            throws Exception {
        byte[] cda = changed(entry, selector, change);
        String published = Jsoup.parse(
                        CdaStylesheets.render(cda, CdaStylesheets.Scripts.KEEP).html())
                .text();
        assertTrue(published.contains(misread), entry + ": the published page does not read " + misread);
        var refusal = assertThrows(
                CdaXmlException.class, () -> CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS), entry);
        assertEquals("UNSAFE_FIDELITY", refusal.getMessage());
    }

    private static void shown(String entry, String selector, String text, Consumer<Element> change) throws Exception {
        String html = CdaStylesheets.renderStrict(changed(entry, selector, change), StrictEvidence.OPTIONS)
                .html();
        assertTrue(Jsoup.parse(html).text().contains(text), entry + ": " + text);
    }

    private static String drawn(String entry, int version, String selector, Consumer<Element> change) throws Exception {
        return Jsoup.parse(CdaStylesheets.renderStrict(at(entry, version, selector, change), StrictEvidence.OPTIONS)
                        .html())
                .text();
    }

    private static void refusedAt(String entry, int version, String selector, Consumer<Element> change)
            throws Exception {
        byte[] cda = at(entry, version, selector, change);
        var refusal = assertThrows(
                CdaXmlException.class, () -> CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS), entry);
        assertEquals("UNSAFE_FIDELITY", refusal.getMessage());
    }

    static byte[] at(String entry, int version, String selector, Consumer<Element> change) throws Exception {
        String cda = new String(changed(entry, selector, change), StandardCharsets.UTF_8);
        return StrictVisitsAndAnswersTest.versioned(Jsoup.parse(cda, "", Parser.xmlParser()), entry, version);
    }

    /** A page of the entry that has such an element, with the first one changed; else one of version 8.0. */
    static byte[] changed(String entry, String selector, Consumer<Element> change) throws Exception {
        // A page without a sample of its own that has one: that of 8.0, whose templates are the same.
        String other = "8.0" + entry.substring(entry.indexOf('/'));
        for (boolean own : new boolean[] {true, false}) {
            for (var page : pages().pages) {
                if (own ? !page.entry().equals(entry) : !page.entry().equals(other)) continue;
                Document doc = Jsoup.parse(new String(page.cda(), StandardCharsets.UTF_8), "", Parser.xmlParser());
                doc.outputSettings().prettyPrint(false);
                Element found = doc.selectFirst(selector);
                if (found == null) continue;
                change.accept(found);
                return own
                        ? doc.outerHtml().getBytes(StandardCharsets.UTF_8)
                        : StrictVisitsAndAnswersTest.versioned(doc, entry, 9);
            }
        }
        throw new AssertionError(entry + " has no " + selector);
    }
}
