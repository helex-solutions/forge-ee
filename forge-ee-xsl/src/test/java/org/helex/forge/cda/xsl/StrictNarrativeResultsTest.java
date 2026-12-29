package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.TreeMap;
import java.util.function.Consumer;
import java.util.stream.Stream;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.jsoup.parser.Parser;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

/**
 * The oldest referrals show the laboratory table of the narrative and never look at the results in the entries. A result
 * that only these have may not be lost without a sign (HTML policy rule 21).
 */
class StrictNarrativeResultsTest {
    private static final String WORDS = StrictParts.Words.EST.part;
    private static final String MORE = StrictEvidence.MORE;
    private static final String LAB = "section:has(> code[code=ANA])";

    static Stream<String> entries() {
        return StrictRunTogetherTest.entries(StrictCatalogue.Action.NARRATIVE).filter(e -> e.contains("saatekiri"));
    }

    private static List<StrictPages.Page> pages(String entry) throws Exception {
        var pages = new ArrayList<StrictPages.Page>();
        Path root = Path.of(StrictNarrativeResultsTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
        for (StrictPages.Page page : new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root).pages)
            if (page.entry().equals(entry) && !document(page).select(LAB).isEmpty()) pages.add(page);
        assertTrue(!pages.isEmpty(), entry);
        return pages;
    }

    private static Document document(StrictPages.Page page) throws Exception {
        return Jsoup.parse(new String(page.cda(), StandardCharsets.UTF_8), "", Parser.xmlParser());
    }

    /** What stands below the table of the narrative, for the first page of this entry with this section. */
    private static String below(String entry, String section, Consumer<Document> change) throws Exception {
        Document document = document(pages(entry).get(0));
        // Version 2, and a referral to an analysis: the stylesheets draw this table for them.
        document.selectFirst("ClinicalDocument > code").attr("code", "63.6");
        Element type = document.selectFirst("ClinicalDocument > templateId[extension]");
        type.attr("extension", type.attr("extension").replaceAll("[0-9]+$", "2"));
        Element lab = document.selectFirst(LAB);
        for (Element other : document.select(LAB))
            if (other != lab) other.parent().remove();
        lab.select("> entry, > text").remove();
        lab.append(section);
        change.accept(document);
        var strict = CdaStylesheets.renderStrict(
                document.outerHtml().getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS);
        var html = Jsoup.parse(strict.html());
        Element table = tableOf(html);
        assertTrue(
                table != null,
                entry + " draws another table "
                        + html.select("h2:containsOwn(Analüüsid)").parents().first());
        String lines = String.join(" / ", table.nextElementSiblings().eachText());
        // The words count as a part that is missing, and the page says so at its top.
        assertEquals(
                lines.split(java.util.regex.Pattern.quote(WORDS), -1).length - 1, strict.unprocessedParts(), entry);
        return lines;
    }

    /** The lab table, whose heading and note stand before it. */
    private static Element tableOf(Document html) {
        return html.selectFirst("h2:containsOwn(Analüüsid) ~ table, h2:containsOwn(Analüüsid) ~ * table");
    }

    private static String below(String entry, String section) throws Exception {
        return below(entry, section, document -> {});
    }

    private static final String HEAD = "<thead><tr><th>Analüüs</th><th>Parameeter</th><th>Referentsväärtus</th>"
            + "<th>01.05.2006</th><th>12.05.2006</th><th>Ühik</th></tr></thead>";

    private static String table(String... rows) {
        return "<text><table>" + HEAD + "<tbody>" + String.join("", rows) + "</tbody></table></text>";
    }

    private static String row(String... cells) {
        return "<tr><td>" + String.join("</td><td>", cells) + "</td></tr>";
    }

    private static String analysis(String name, String... results) {
        return "<entry><procedure><code code=\"X-" + name.length() + "\" displayName=\"" + name + "\"/>"
                + "<effectiveTime value=\"20060501\"/>" + String.join("", results) + "</procedure></entry>";
    }

    private static String result(String parameter, String value) {
        return "<entryRelationship><observation><code code=\"ANA\"/><statusCode code=\"completed\"/>" + value
                + "<specimen><specimenRole><specimenPlayingEntity><code code=\"P-" + parameter + "\" displayName=\""
                + parameter + "\"/></specimenPlayingEntity></specimenRole></specimen>"
                + "<referenceRange><observationRange><text>18 - 20 %</text></observationRange></referenceRange>"
                + "</observation></entryRelationship>";
    }

    private static String text(String value) {
        return "<value xsi:type=\"ED\"> " + value + " </value>";
    }

    private static final String GASES = row("Vere gaasid", "FIO2", "18 - 20 %", "21,0", "", "%");
    private static final String FIO2 = result("FIO2", text("21.0"));

    /** The narrative shows a stopped result like a finished one. It has the result, so the line says that it was stopped. */
    @ParameterizedTest
    @MethodSource("entries")
    void aStoppedResultInTheNarrativeIsNamed(String entry) throws Exception {
        String stopped = FIO2.replace("completed", "aborted");
        assertEquals(
                "Vere gaasid: FIO2: katkestatud", below(entry, table(GASES) + analysis("Vere gaasid", stopped)), entry);
        assertEquals("", below(entry, table(GASES) + analysis("Vere gaasid", FIO2)), entry);
    }

    @ParameterizedTest
    @MethodSource("entries")
    void aResultThatTheNarrativeLacksIsNamed(String entry) throws Exception {
        String sodium = analysis("Naatrium", result("S-Na", text("140")), result("S-Na2", text("141")));
        // Nothing of the analysis is in the narrative, or there is no table at all.
        assertEquals("Naatrium: " + WORDS, below(entry, table(GASES) + analysis("Vere gaasid", FIO2) + sodium), entry);
        for (String none : new String[] {"", "<text>Vaata lisa</text>", table()})
            assertEquals(
                    "Vere gaasid: " + WORDS + " / Naatrium: " + WORDS,
                    below(entry, none + analysis("Vere gaasid", FIO2) + sodium + sodium),
                    entry + none);
        // The analysis is there and this result is not to be seen, or its value stands under another name.
        for (String unsure : new String[] {
            analysis("Vere gaasid", FIO2, result("tO2", text("9.2"))),
            analysis("Vere gaasid", FIO2, result("FIO2", text("22"))),
            // Two alike need two places.
            analysis("Vere gaasid", FIO2, FIO2),
            analysis("Hapnik", result("Osakaal", text("21")))
        }) assertEquals(MORE, below(entry, table(GASES) + unsure), entry + unsure);
        // One that the document has withdrawn, though the narrative still shows it as if it were valid (rule 32).
        String withdrawn = analysis("Vere gaasid", FIO2);
        for (String whole : new String[] {
            withdrawn.replace("<effectiveTime", "<statusCode code=\"nullified\"/><effectiveTime"),
            withdrawn.replace("<effectiveTime", "<statusCode code=\"cancelled\"/><effectiveTime"),
            withdrawn.replace("<procedure", "<procedure negationInd=\"true\""),
            withdrawn.replace("<procedure", "<procedure nullFlavor=\"UNK\"")
        }) {
            assertNotEquals(withdrawn, whole);
            assertEquals("Vere gaasid: " + WORDS, below(entry, table(GASES) + whole), entry + whole);
            // One line for each name, and nothing of its results.
            assertEquals(
                    "Vere gaasid: " + WORDS + " / Naatrium: " + WORDS,
                    below(entry, table(GASES) + whole + whole + whole.replace("Vere gaasid", "Naatrium")),
                    entry + whole);
            // Without a name its code says which it is.
            assertEquals(
                    "X-11: " + WORDS,
                    below(entry, table(GASES) + whole.replace("displayName=\"Vere gaasid\"", "")),
                    entry + whole);
        }
        for (String result : new String[] {
            withdrawn.replace("completed", "cancelled"),
            withdrawn.replace("completed", "nullified"),
            withdrawn.replace("completed", "canc\u200Belled"),
            withdrawn.replaceFirst("(<observation\\b)(?=[^<]*>(?:(?!<observation).)*21\\.0)", "$1 negationInd=\"true\"")
        }) {
            assertNotEquals(withdrawn, result);
            assertEquals("Vere gaasid: " + WORDS, below(entry, table(GASES) + result), entry + result);
        }
        // Both at once.
        assertEquals(
                "Naatrium: " + WORDS + " / " + MORE,
                below(entry, table(GASES) + analysis("Vere gaasid", FIO2, FIO2) + sodium),
                entry);
    }

    @ParameterizedTest
    @MethodSource("entries")
    void aResultOfTheNarrativeIsNotNamedAgain(String entry) throws Exception {
        String first = "<tr><td rowspan=\"2\">Vere gaasid</td><td>FIO2</td><td>18 - 20 %</td><td><list>"
                + "<item>12:31 - 21.0</item><item>13:41 - 22</item></list></td><td/><td>%</td></tr>";
        String second = "<tr><td>Kasv</td><td/><td>puudub</td><td>&lt; 5</td><td/></tr>";
        assertEquals(
                "",
                below(
                        entry,
                        table(first, second, row("Vere gaasid", "Kasv2", "", "", "< 5,0".replace("<", "&lt;"), ""))
                                + analysis(
                                        "Vere gaasid",
                                        FIO2,
                                        result("FIO2", "<value xsi:type=\"PQ\" value=\"22.0\" unit=\"%\"/>"),
                                        result("Kasv", "<value xsi:type=\"CD\" code=\"N\" displayName=\"Puudub\"/>"),
                                        result("Kasv", text("&lt;5")),
                                        result(
                                                        "Kasv",
                                                        "<value xsi:type=\"IVL_PQ\"><high value=\"5\" inclusive=\"false\"/></value>")
                                                .replace("Kasv", "Kasv2"))),
                entry);
        // Another value than that of the cell, and one that stands in the column of the references alone.
        for (String value : new String[] {"5", "2", "31", "18", "20", "1.0"})
            assertEquals(
                    MORE,
                    below(entry, table(first, second) + analysis("Vere gaasid", result("FIO2", text(value)))),
                    entry + " " + value);
        // Without a heading for the references nobody can tell their column.
        assertEquals(
                MORE,
                below(
                        entry,
                        table(first, second).replace("Referentsväärtus", "Märkus") + analysis("Vere gaasid", FIO2)),
                entry);
        assertEquals("", below(entry, table(GASES)), entry);
        // The renderer writes signs of its own at a raised or lowered digit and at the end of a line (rule 33).
        String lowered = row("Vere gaasid", "CO<sub>2</sub>", "", "5<br/>6", "", "");
        assertEquals(
                "",
                below(
                        entry,
                        table(lowered) + analysis("Vere gaasid", result("CO2", text("5")), result("CO2", text("6")))),
                entry);
        // The same value under another name of the analysis is another result.
        for (String other : new String[] {"CO", "CO22", "COX"})
            assertEquals(
                    MORE,
                    below(entry, table(lowered) + analysis("Vere gaasid", result(other, text("5")))),
                    entry + " " + other);
    }

    @ParameterizedTest
    @MethodSource("entries")
    void theLineIsInTheLanguageOfTheDocument(String entry) throws Exception {
        String section = table(GASES) + analysis("Vere gaasid", FIO2, FIO2);
        for (var words : java.util.Map.of(
                        "ENG", "The document may have laboratory results that this table does not show.",
                        "RUS", "В документе могут быть результаты лабораторных анализов, которых нет в этой таблице.")
                .entrySet())
            assertEquals(
                    words.getValue(),
                    below(entry, section, d -> {
                        d.select("ClinicalDocument > languageCode").remove();
                        d.selectFirst("ClinicalDocument > code")
                                .after("<languageCode code=\"" + words.getKey() + "\"/>");
                    }),
                    entry);
    }

    /** In the published samples every result of the entries stands in the narrative, so no line may stand there. */
    @Test
    void noPublishedSampleGetsALine() throws Exception {
        var drawn = new TreeMap<String, Integer>();
        int asPublished = 0;
        for (String entry : entries().toList())
            for (StrictPages.Page page : pages(entry))
                for (int version = 1; version <= 9; version++) {
                    Document document = document(page);
                    Element type = document.selectFirst("ClinicalDocument > templateId[extension]");
                    String own = type.attr("extension").replaceAll(".*\\.", "");
                    type.attr("extension", type.attr("extension").replaceAll("[0-9]+$", "" + version));
                    var html = Jsoup.parse(CdaStylesheets.renderStrict(
                                    document.outerHtml().getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS)
                            .html());
                    Element table = tableOf(html);
                    if (table == null) continue;
                    drawn.merge(entry, 1, Integer::sum);
                    boolean narrative = version < 3
                            || entry.startsWith("9")
                                    && html.select("th").eachText().stream().anyMatch(t -> t.startsWith("Vastus ("));
                    if (!narrative) continue;
                    var lines = table.nextElementSiblings().eachText();
                    // A later document drawn as if it were of version 1 or 2 is no page of the publisher, and the
                    // narratives of some lack a result of the entries or write it otherwise.
                    if (!Integer.toString(version).equals(own)) lines.remove(MORE);
                    else asPublished++;
                    assertEquals(List.of(), lines, page.name() + " " + version);
                }
        assertEquals(entries().toList(), List.copyOf(drawn.keySet()));
        assertTrue(asPublished > 0);
    }
}
