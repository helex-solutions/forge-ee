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
    private static final String LAB = "procedure > entryRelationship > observation > entryRelationship > observation";
    private static final String DRUG = "substanceAdministration > entryRelationship:has(> substanceAdministration)";
    private static final String NAME = "manufacturedLabeledDrug > name";
    private static final String SIZE = "entryRelationship:has(> observation > code[code=255506008])";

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

    private static Stream<String> entries(StrictCatalogue.Action action) throws Exception {
        return pages().pages.stream()
                .map(StrictPages.Page::entry)
                .distinct()
                .filter(entry -> StrictCatalogue.pinned().entry(entry).records().values().stream()
                        .anyMatch(r -> r.action() == action));
    }

    static Stream<String> oldLabTables() throws Exception {
        return entries(StrictCatalogue.Action.SINGLE).filter(e -> e.contains("vastusSaatekirjale"));
    }

    static Stream<String> devices() throws Exception {
        return entries(StrictCatalogue.Action.SINGLE).filter(e -> !e.contains("vastusSaatekirjale"));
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
            String read = entry.startsWith("5.") ? "777mmHg" : "777 mmHg";
            refused(entry, pressure, read, value -> {
                twin(value);
                value.attr("value", "777").removeAttr("unit");
            });
            shown(entry, pressure, read, value -> value.attr("value", "777"));
        }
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

    /** A page of the entry that has such an element, with the first one changed; else one of version 8.0. */
    private static byte[] changed(String entry, String selector, Consumer<Element> change) throws Exception {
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
