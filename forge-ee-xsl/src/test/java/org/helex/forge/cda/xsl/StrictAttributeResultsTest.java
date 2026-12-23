package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import java.util.TreeSet;
import java.util.stream.Collectors;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.junit.jupiter.api.Test;

/**
 * A lab result written as attributes ({@code value="75" unit="g/L"}), which the older lab tables leave out without a
 * word (HTML policy rule 21). Every entry with a lab section is drawn for every version of its document, next to a twin
 * that has the expected text of each result as its text: the two pages must read alike.
 */
class StrictAttributeResultsTest {
    private static final String WORDS = StrictParts.Words.EST.part;
    private static final String HOLE = "KOHT";

    /** What the document writes, and the text a reader must find in its cell. */
    private static final Map<String, String> FORMS = forms();

    private static Map<String, String> forms() {
        var forms = new LinkedHashMap<String, String>();
        forms.put("<value xsi:type=\"PQ\" value=\"75\" unit=\"g/L\"/>", "75 g/L");
        forms.put("<value xsi:type=\"PQ\" value=\"76\"/>", "76");
        forms.put("<value xsi:type=\"PQ\" value=\"77\" unit=\"1\"/>", "77");
        forms.put("<value xsi:type=\"PQ\" value=\"78\" unit=\"g/L\">78,0 tekstina</value>", "78,0 tekstina");
        forms.put("<value xsi:type=\"CD\" code=\"NEG\" displayName=\"negatiivne\"/>", HOLE);
        forms.put("<value xsi:type=\"IVL_PQ\">\n<low value=\"4\" unit=\"g/L\"/>\n<high value=\"6\"/>\n</value>", HOLE);
        forms.put("<value xsi:type=\"RTO\"><numerator value=\"1\"/><denominator value=\"80\"/></value>", HOLE);
        forms.put("<value xsi:type=\"PQ\" nullFlavor=\"NI\"/>", "");
        forms.put("<value xsi:type=\"PQ\" value=\"\" unit=\"g/L\"/>", "");
        forms.put("", "");
        return forms;
    }

    private static final String BOTH = "itself and below";
    private static final String BELOW = "below";

    @Test
    void aResultInAttributesStandsInItsCell() throws Exception {
        var lost = new TreeMap<String, TreeSet<Integer>>();
        var documents = new TreeMap<String, Document>();
        for (StrictPages.Page page : pages()) {
            var document = document(page);
            // A document without a type of its own has no versions; the general stylesheet draws it.
            if (!document.select("section:has(> code[code=ANA])").isEmpty()
                    && document.selectFirst("ClinicalDocument > templateId") != null)
                documents.putIfAbsent(page.entry(), document);
        }
        var drawn = documents.entrySet().parallelStream()
                .collect(Collectors.toConcurrentMap(Map.Entry::getKey, e -> places(e.getKey(), e.getValue())));
        drawn.forEach((entry, places) -> places.forEach(
                (version, place) -> lost.computeIfAbsent(entry.replace(".xsl", "") + ", " + place, k -> new TreeSet<>())
                        .add(version)));
        assertEquals(
                """
                4.0/epikriis, below [1, 2, 3]
                5.0/epikriis, below [1, 2, 3]
                5.0/vastusSaatekirjale, below [1, 2]
                5.1/ambulatoorne, below [1, 2, 3, 4]
                5.1/epikriis, below [1, 2, 3]
                5.1/vastusSaatekirjale, below [1, 2]
                5.2/ambulatoorne, below [1, 2, 3, 4]
                5.2/epikriis, below [1, 2, 3]
                5.2/vastusSaatekirjale, below [1, 2]
                6.0/ambulatoorne, itself and below [1, 2, 3, 4, 10]
                6.0/epikriis, itself and below [1, 2, 3, 10]
                7.0/ambulatoorne, itself and below [1, 2, 3, 4, 10]
                7.0/epikriis, itself and below [1, 2, 3, 10]
                8.1/paevaravi, itself and below [1, 2, 3, 10]
                9.0/paevaravi, itself and below [1, 2, 3, 10]
                """,
                lost.entrySet().stream()
                        .map(e -> e.getKey() + " " + e.getValue() + "\n")
                        .collect(Collectors.joining()));
        assertTrue(documents.containsKey("9.0/epikriis.xsl"), "entries without such a table are drawn too");
    }

    /** The versions for which the published page loses such a result, and where its table looks for one. */
    private static Map<Integer, String> places(String entry, Document document) {
        var places = new TreeMap<Integer, String>();
        for (int version = 1; version <= 10; version++) {
            String where = entry + ", version " + version;
            byte[] cda = lab(document, entry, version, false);
            byte[] twin = lab(document, entry, version, true);
            // The table that is drawn loses a result when its text would be in a cell and its attribute is not.
            var published = cells(StrictPages.published(cda));
            var texts = cells(StrictPages.published(twin));
            boolean below = texts.contains("75 g/L") && !published.contains("75") && !published.contains("75 g/L");
            if (!below) continue;
            places.put(version, texts.stream().filter("75 g/L"::equals).count() == 2 ? BOTH : BELOW);
            var strict = CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS);
            var expected = CdaStylesheets.renderStrict(twin, StrictEvidence.OPTIONS);
            // Up to 5.2 the table has no place for a result in the parameter itself: a line after it names each.
            int named = places.get(version).equals(BOTH) ? 0 : 7;
            assertEquals(named, expected.unprocessedParts(), where);
            assertEquals(named + 3 * (named == 0 ? 2 : 1), strict.unprocessedParts(), where);
            var shown = Jsoup.parse(strict.html());
            var alike = Jsoup.parse(expected.html());
            assertEquals(StrictParts.Words.EST.topLine, shown.body().child(0).text(), where);
            shown.body().child(0).remove();
            if (named > 0) alike.body().child(0).remove();
            assertEquals(
                    String.join("\n", cells(expected.html())).replace(HOLE, WORDS),
                    String.join("\n", cells(shown.html())),
                    where);
            assertEquals(alike.body().text().replace(HOLE, WORDS), shown.body().text(), where);
            assertEquals(
                    1, shown.select("p:containsOwn(esile tõstetud) + table").size(), where);
        }
        return places;
    }

    /** Two results of one time share a cell. Joined, 75 and 80 would read as 7580. */
    @Test
    void twoResultsInOneCellStayApart() throws Exception {
        for (StrictPages.Page page : pages()) {
            if (!page.entry().equals("7.0/epikriis.xsl")) continue;
            var document = document(page);
            if (document.select("section:has(> code[code=ANA])").isEmpty()) continue;
            String number = "<value xsi:type=\"PQ\" value=\"%s\"/>";
            for (String[] pair : new String[][] {
                {number.formatted("75"), number.formatted("80")},
                {"<value xsi:type=\"ST\">75</value>", number.formatted("80")},
                {number.formatted("75"), "<value xsi:type=\"ST\">80</value>"}
            }) {
                String time = "<effectiveTime value=\"201405161030\"/>";
                String parameter = parameter("Naatrium", time + pair[1] + observation(time + pair[0]));
                assertTrue(
                        cells(CdaStylesheets.renderStrict(
                                                versioned(document, parameter, page.entry(), 1), StrictEvidence.OPTIONS)
                                        .html())
                                .contains("75 80"),
                        String.join(" ", pair));
            }
            return;
        }
        throw new AssertionError("no page with a lab section");
    }

    /** The value of a denied or cancelled result is not read from its attributes again (rule 32). */
    @Test
    void aWithdrawnResultHasTheWords() throws Exception {
        var seen = new TreeSet<String>();
        for (StrictPages.Page page : pages()) {
            var document = document(page);
            if (!List.of("4.0/epikriis.xsl", "5.2/ambulatoorne.xsl", "7.0/epikriis.xsl", "9.0/paevaravi.xsl")
                            .contains(page.entry())
                    || document.select("section:has(> code[code=ANA])").isEmpty()
                    || !seen.add(page.entry())) continue;
            String result = observation(
                    "<effectiveTime value=\"201405161030\"/>" + "<value xsi:type=\"PQ\" value=\"7375\" unit=\"g/L\"/>");
            String other =
                    observation("<effectiveTime value=\"201405171030\"/><value xsi:type=\"PQ\" value=\"7376\"/>");
            for (String mark : new String[] {
                result.replace("<observation ", "<observation negationInd=\"true\" "),
                result.replace("<effectiveTime", "<statusCode code=\"nullified\"/><effectiveTime"),
            }) {
                String html = CdaStylesheets.renderStrict(
                                versioned(document, parameter("Naatrium", mark + other), page.entry(), 1),
                                StrictEvidence.OPTIONS)
                        .html();
                assertTrue(!html.contains("7375") && cells(html).contains(WORDS), page.entry() + html);
                assertTrue(cells(html).contains("7376"), page.entry() + html);
            }
        }
        assertEquals(4, seen.size(), seen.toString());
    }

    private static List<StrictPages.Page> pages() throws Exception {
        Path root = Path.of(StrictAttributeResultsTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
        return new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root).pages;
    }

    private static Document document(StrictPages.Page page) throws Exception {
        return Jsoup.parse(new String(page.cda(), StandardCharsets.UTF_8), "", org.jsoup.parser.Parser.xmlParser());
    }

    private static List<String> cells(String html) {
        return Jsoup.parse(html).select("td, th").eachText();
    }

    /** One analysis: every form below its parameter, each on a day of its own, and every form in a parameter itself. */
    private static byte[] lab(Document document, String entry, int version, boolean twin) {
        var below = new StringBuilder();
        var itself = new StringBuilder();
        int day = 10;
        for (var form : FORMS.entrySet()) {
            String value = !twin
                    ? form.getKey()
                    : form.getValue().isEmpty() ? "" : "<value xsi:type=\"ST\">" + form.getValue() + "</value>";
            String time = "<effectiveTime value=\"2014%s" + day++ + "1030\"/>";
            below.append(observation(time.formatted("05") + value));
            // A unit alone is no result, but a line after the older tables names it, for it may be what is left of one.
            if (!form.getKey().contains("value=\"\""))
                itself.append(parameter("Kaalium " + day, time.formatted("06") + value));
        }
        return versioned(document, parameter("Naatrium", below.toString()) + itself, entry, version);
    }

    private static String observation(String content) {
        return "<entryRelationship typeCode=\"COMP\"><observation classCode=\"OBS\" moodCode=\"EVN\">"
                + "<code code=\"ANA\" codeSystem=\"1.3.6.1.4.1.28284.6.2.2.5.1\"/>" + content
                + "</observation></entryRelationship>";
    }

    private static String parameter(String name, String content) {
        return "<entryRelationship typeCode=\"COMP\"><observation classCode=\"OBS\" moodCode=\"EVN\">"
                + "<code code=\"P1\" codeSystem=\"2.16.840.1.113883.6.1\" displayName=\"" + name + "\"/>" + content
                + "<specimen typeCode=\"SPC\"><specimenRole><specimenPlayingEntity><code code=\"S1\" displayName=\""
                + name + "\"/></specimenPlayingEntity></specimenRole></specimen></observation></entryRelationship>";
    }

    private static byte[] versioned(Document document, String parameters, String entry, int version) {
        var copy = document.clone();
        var sections = new ArrayList<>(copy.select("section:has(> code[code=ANA])"));
        sections.forEach(section -> section.select("> entry").remove());
        sections.get(0)
                .append("<entry typeCode=\"COMP\"><procedure classCode=\"PROC\" moodCode=\"EVN\"><code code=\"A1\""
                        + " codeSystem=\"2.16.840.1.113883.6.1\" displayName=\"Paneel\"/>"
                        + "<statusCode code=\"completed\"/><effectiveTime value=\"201405091030\"/>" + parameters
                        + "</procedure></entry>");
        return StrictVisitsAndAnswersTest.versioned(copy, entry, version);
    }
}
