package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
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
 * HTML policy rule 27: most of the older lab tables show a result one level below its analysis alone, and those of the
 * first answers one of the analysis itself alone. For the other one the words stand after the table; the published page
 * leaves its row empty or out, and comparing with it cannot find this.
 */
class StrictOwnResultTest {
    private static final String RESULT = "section:has(> code[code=ANA]) > entry > procedure > entryRelationship"
            + " > observation > entryRelationship > observation > value[value]";

    /** A document of 8.0 has the structure of all later ones, and each entry is given one of its own kind. */
    static byte[] document(String entry, int version, Consumer<Element> change) throws Exception {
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

    /** What becomes of the result: shown, refused, lost, or the words in its place: after the table, or in a row. */
    private static String outcome(String entry, int version, Consumer<Element> change) throws Exception {
        byte[] cda = document(entry, version, change);
        try {
            var page = Jsoup.parse(
                    CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html());
            boolean shown = page.select("td").eachText().stream().anyMatch(cell -> cell.contains("777"));
            boolean words =
                    page.select("p, td").eachText().stream().anyMatch(text -> text.endsWith("[ei saa töödelda]"));
            return shown ? words ? "shown, and words" : "shown" : words ? "words" : "lost";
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
    void theWordsStandForAResultOfTheAnalysisItself() throws Exception {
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
                    assertEquals("words", outcome(entry, version, own(value)), where + value);
                // Beside one that is shown it is missing just the same.
                assertEquals(
                        "shown, and words",
                        outcome(entry, version, below(BOTH).andThen(own("<value>nähtud</value>"))),
                        where);
                // One that says nothing is not missing.
                for (String nothing :
                        List.of("<value/>", "<value nullFlavor=\"NI\"/>", "<value unit=\"g/L\"> </value>"))
                    assertEquals("shown", outcome(entry, version, below(BOTH).andThen(own(nothing))), where + nothing);
            }
    }

    /** The first answers have the result on the analysis itself, and in 6.0 and 7.0 a table that shows only that one. */
    @Test
    void theWordsStandForAResultBelowTheAnalysisInTheTableOfTheFirstAnswers() throws Exception {
        for (String entry : List.of("6.0/vastusSaatekirjale.xsl", "7.0/vastusSaatekirjale.xsl"))
            for (int version : new int[] {1, 2, 10}) {
                assertEquals("shown", outcome(entry, version, own(BOTH)), entry + version);
                assertEquals("words", outcome(entry, version, below(BOTH)), entry + version);
            }
    }

    /** Nor one a level deeper still, or in a sub-analysis, an act or an organizer, or in no analysis at all. */
    @Test
    void noTableLosesAResultThatStandsElsewhere() throws Exception {
        String result = "<observation classCode=\"OBS\" moodCode=\"EVN\"><effectiveTime value=\"20200403\"/>" + BOTH
                + "</observation>";
        String deeper = "<entryRelationship>" + result + "</entryRelationship>";
        Map<String, Consumer<Element>> places = new TreeMap<>();
        places.put("a level deeper", below(deeper));
        for (String kind : List.of("procedure", "act", "organizer", "observation")) {
            String part = "<" + kind + "><code code=\"P\" displayName=\"osa\"/>%s</" + kind + ">";
            places.put(
                    "a " + kind + " of the analysis",
                    analysis -> analysis.parent()
                            .after("<entryRelationship>" + part.formatted(deeper) + "</entryRelationship>"));
            places.put(
                    "a " + kind + " of its parameter",
                    analysis ->
                            analysis.append("<entryRelationship>" + part.formatted(deeper) + "</entryRelationship>"));
            places.put(
                    "a " + kind + " in no analysis",
                    analysis -> analysis.closest("entry")
                            .after("<entry>"
                                    + part.formatted(
                                            kind.equals("organizer") ? "<component>" + result + "</component>" : deeper)
                                    + "</entry>"));
        }
        places.put("no analysis", analysis -> analysis.closest("entry").after("<entry>" + result + "</entry>"));
        // Here a second analysis, which is no other place.
        places.remove("a procedure in no analysis");
        var lost = new TreeSet<String>();
        int shown = 0, words = 0;
        for (String entry : StrictCatalogue.pinned().entries().keySet())
            if (entry.matches(".*/(epikriis|ambulatoorne|saatekiri|vastusSaatekirjale)\\.xsl"))
                for (int version : new int[] {entry.contains("saatekiri.xsl") ? 3 : 2, 5})
                    for (var place : places.entrySet()) {
                        String outcome = outcome(entry, version, place.getValue());
                        if (outcome.equals("shown")) shown++;
                        else if (outcome.equals("words")) words++;
                        else lost.add(entry + " " + version + " " + place.getKey() + ": " + outcome);
                    }
        assertEquals(new TreeSet<String>(), lost);
        assertTrue(shown > 50 && words > 300, shown + " shown, " + words + " words");
    }

    /** No older table leaves out a result below the analysis without a word. */
    @Test
    void noTableLosesAResultBelowTheAnalysis() throws Exception {
        var lost = new TreeSet<String>();
        for (String entry : StrictCatalogue.pinned().entries().keySet())
            if (entry.matches("[4-7].*/(epikriis|ambulatoorne|saatekiri|vastusSaatekirjale)\\.xsl"))
                for (int version = entry.contains("saatekiri.xsl") ? 3 : 1; version <= 9; version++)
                    if (outcome(entry, version, below(BOTH)).equals("lost")) lost.add(entry + " " + version);
        assertEquals(new TreeSet<String>(), lost);
    }

    /**
     * By what the pages show and not by what their stylesheets say: which entries lose a result of the analysis itself,
     * for which versions of the document.
     */
    @Test
    void noTableLosesAResultOfTheAnalysisItself() throws Exception {
        Map<String, TreeSet<Integer>> lost = new TreeMap<>();
        int shown = 0;
        for (String entry : StrictCatalogue.pinned().entries().keySet()) {
            if (!entry.matches(".*/(epikriis|ambulatoorne|paevaravi|saatekiri|vastusSaatekirjale)\\.xsl")) continue;
            for (int version = 1; version <= 10; version++) {
                String outcome = outcome(entry, version, own(BOTH));
                if (outcome.equals("lost"))
                    lost.computeIfAbsent(entry, k -> new TreeSet<>()).add(version);
                else if (outcome.matches("shown|words")) shown++;
            }
        }
        // These draw the table of their narrative, which this test does not write 777 into.
        assertEquals(
                """
                6.0/saatekiri.xsl [1, 2, 10]
                6.1/saatekiri.xsl [1, 2, 10]
                7.0/saatekiri.xsl [1, 2, 10]
                8.0/saatekiri.xsl [1, 2, 10]
                8.1/saatekiri.xsl [1, 2, 10]
                8.2/saatekiri.xsl [1, 2, 10]""",
                lost.entrySet().stream()
                        .map(e -> e.getKey() + " " + e.getValue())
                        .collect(java.util.stream.Collectors.joining("\n")));
        assertTrue(shown > 100, "shown: " + shown);
    }
}
