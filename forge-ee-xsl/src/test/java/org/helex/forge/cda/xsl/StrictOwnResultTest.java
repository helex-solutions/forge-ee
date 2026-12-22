package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import java.util.TreeSet;
import java.util.function.Consumer;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.jsoup.parser.Parser;
import org.junit.jupiter.api.Test;

/**
 * HTML policy rule 27: the lab tables of 4.0 to 5.2 show a result one level below its analysis alone. One that the
 * analysis has itself is refused; the published page leaves its row empty, and comparing with it cannot find this.
 */
class StrictOwnResultTest {
    private static final String RESULT = "section:has(> code[code=ANA]) > entry > procedure > entryRelationship"
            + " > observation > entryRelationship > observation > value[value]";

    /** A document of 8.0 has the structure of all later ones, and each entry is given one of its own kind. */
    private static byte[] document(String entry, int version, Consumer<Element> change) throws Exception {
        Path root = Path.of(StrictOwnResultTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
        var pages = new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root).pages;
        String kind = entry.substring(entry.indexOf('/'));
        for (boolean own : new boolean[] {true, false})
            for (var page : pages) {
                if (!(own ? page.entry().equals(entry) : page.entry().endsWith(kind))) continue;
                Document doc = Jsoup.parse(new String(page.cda(), StandardCharsets.UTF_8), "", Parser.xmlParser());
                Element value = doc.selectFirst(RESULT);
                if (value == null) continue;
                Element first = value.closest("entry");
                first.siblingElements()
                        .select("> procedure")
                        .forEach(p -> p.parent().remove());
                Element analysis = value.closest("observation").parent().parent();
                for (Element e : List.copyOf(analysis.parent().siblingElements()))
                    if (e.normalName().equals("entryrelationship")) e.remove();
                for (Element e : List.copyOf(analysis.children()))
                    if (e.normalName().matches("entryrelationship|value|effectivetime|referencerange")) e.remove();
                Element procedure = first.selectFirst("> procedure");
                for (Element e : List.copyOf(procedure.children()))
                    if (e.normalName().matches("effectivetime|ext:specimen")) e.remove();
                procedure.append("<effectiveTime value=\"20200403\"/><ext:specimen><ext:productOf><ext:process>"
                        + "<ext:effectiveTime value=\"20200403\"/></ext:process></ext:productOf></ext:specimen>");
                analysis.append("<effectiveTime value=\"20200403\"/>");
                change.accept(analysis);
                byte[] cda = StrictVisitsAndAnswersTest.versioned(doc, entry, version);
                return StrictEvidence.naming(cda, entry);
            }
        throw new AssertionError(entry + " has no document with a lab result");
    }

    private static Consumer<Element> own(String value) {
        return analysis -> analysis.append(value);
    }

    private static Consumer<Element> below(String value) {
        return own("<entryRelationship typeCode=\"COMP\"><observation classCode=\"OBS\" moodCode=\"EVN\">"
                + "<effectiveTime value=\"20200403\"/>" + value + "</observation></entryRelationship>");
    }

    private static final String TEXT = "<value>777</value>", BOTH = "<value value=\"777\">777</value>";

    /** What becomes of the result: shown, refused or lost. */
    private static String outcome(String entry, int version, Consumer<Element> change) throws Exception {
        byte[] cda = document(entry, version, change);
        try {
            var page = Jsoup.parse(
                    CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html());
            return page.select("td").eachText().stream().anyMatch(cell -> cell.contains("777")) ? "shown" : "lost";
        } catch (CdaXmlException refusal) {
            return refusal.getMessage();
        }
    }

    private static List<String> entries() {
        return StrictCatalogue.pinned().entries().keySet().stream()
                .filter(e -> e.matches("[45].*/(epikriis|ambulatoorne|vastusSaatekirjale)\\.xsl"))
                .toList();
    }

    @Test
    void aResultOfTheAnalysisItselfIsRefused() throws Exception {
        assertEquals(9, entries().size());
        for (String entry : entries())
            for (int version : new int[] {2, 5}) {
                String where = entry + " " + version;
                assertEquals("shown", outcome(entry, version, below(BOTH)), where);
                for (String value : List.of(
                        TEXT,
                        "<value value=\"777\" unit=\"g/L\"/>",
                        "<value code=\"POS\"/>",
                        "<value displayName=\"positiivne\"/>",
                        "<value><low value=\"777\"/></value>"))
                    assertEquals("UNSAFE_FIDELITY", outcome(entry, version, own(value)), where + value);
                // Beside one that is shown it is missing just the same.
                assertEquals(
                        "UNSAFE_FIDELITY", outcome(entry, version, below(BOTH).andThen(own(TEXT))), where);
                // One that says nothing is not missing.
                for (String nothing :
                        List.of("<value/>", "<value nullFlavor=\"NI\"/>", "<value unit=\"g/L\"> </value>"))
                    assertEquals("shown", outcome(entry, version, below(BOTH).andThen(own(nothing))), where + nothing);
            }
    }

    /**
     * By what the pages show and not by what their stylesheets say: which entries lose a result of the analysis itself,
     * for which versions of the document.
     */
    @Test
    void theOtherTablesThatLoseSuchAResultAreKnown() throws Exception {
        Map<String, TreeSet<Integer>> lost = new TreeMap<>();
        int shown = 0;
        for (String entry : StrictCatalogue.pinned().entries().keySet()) {
            if (!entry.matches(".*/(epikriis|ambulatoorne|paevaravi|saatekiri|vastusSaatekirjale)\\.xsl")) continue;
            for (int version = 1; version <= 10; version++) {
                String outcome = outcome(entry, version, own(BOTH));
                if (outcome.equals("lost"))
                    lost.computeIfAbsent(entry, k -> new TreeSet<>()).add(version);
                else if (outcome.equals("shown")) shown++;
            }
        }
        // Two kinds are known. The tables of 6.0 to 7.0 lose it as those of 5.x do and are not refused yet. The oldest
        // referrals, and 10 read as 0, have the table of their narrative, which this test does not write 777 into.
        assertEquals(
                """
                6.0/ambulatoorne.xsl [5, 6, 7, 8, 9]
                6.0/epikriis.xsl [4, 5, 6, 7, 8, 9]
                6.0/saatekiri.xsl [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                6.0/vastusSaatekirjale.xsl [3, 4, 5, 6, 7, 8, 9]
                6.1/saatekiri.xsl [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                7.0/ambulatoorne.xsl [5, 6, 7, 8, 9]
                7.0/epikriis.xsl [4, 5, 6, 7, 8, 9]
                7.0/saatekiri.xsl [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                7.0/vastusSaatekirjale.xsl [3, 4, 5, 6, 7, 8, 9]
                8.0/saatekiri.xsl [1, 2, 10]
                8.1/saatekiri.xsl [1, 2, 10]
                8.2/saatekiri.xsl [1, 2, 10]""",
                lost.entrySet().stream()
                        .map(e -> e.getKey() + " " + e.getValue())
                        .collect(java.util.stream.Collectors.joining("\n")));
        assertTrue(shown > 100, "shown: " + shown);
    }

    @Test
    void onlyTheTemplateOfALabTableIsGuarded() throws Exception {
        for (String name :
                List.of("Analüüsid", "AnalüüsidVana", "LaboratoorsedUuringud", "AnalüüsidSisu", "Epikriis")) {
            String xsl = "{http://www.w3.org/1999/XSL/Transform}";
            var record = new StrictCatalogue.Record(
                    "R000000000001",
                    "t/m.xsl",
                    "b".repeat(64),
                    "/" + xsl + "stylesheet[1]/" + xsl + "template[1]",
                    "template",
                    StrictCatalogue.Action.BELOW,
                    "test",
                    null,
                    null,
                    java.util.Set.of(),
                    false,
                    java.util.Set.of());
            byte[] module = ("<xsl:stylesheet version=\"1.0\" xmlns:xsl=\"http://www.w3.org/1999/XSL/Transform\">"
                            + "<xsl:template name=\"" + name + "\"><xsl:param name=\"a\"/><p/></xsl:template>"
                            + "</xsl:stylesheet>")
                    .getBytes(StandardCharsets.UTF_8);
            if (name.equals("AnalüüsidSisu") || name.equals("Epikriis")) {
                assertThrows(
                        IllegalStateException.class,
                        () -> StrictInstrumenter.instrument(module, List.of(record), true, true),
                        name);
                continue;
            }
            var template = StrictInstrumenter.instrument(module, List.of(record), true, true)
                    .getElementsByTagNameNS(StrictInstrumenter.XSL, "template")
                    .item(0);
            assertEquals("param", template.getFirstChild().getLocalName());
            assertEquals("if", template.getFirstChild().getNextSibling().getLocalName());
        }
    }
}
