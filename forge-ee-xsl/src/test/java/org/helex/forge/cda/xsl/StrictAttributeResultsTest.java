package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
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
    private static final String NONE = "[ei ole märgitud]";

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
        forms.put("<value xsi:type=\"PQ\" nullFlavor=\"NI\"/>", NONE);
        forms.put("<value xsi:type=\"PQ\" value=\"\" unit=\"g/L\"/>", NONE);
        forms.put("", "");
        return forms;
    }

    /** The section of the laboratory; a birth summary has one of the mother and one of the child. */
    private static final String LAB = "section:has(> code[code~=^[MB]?ANA$])";

    private static final String BOTH = "itself and below";
    private static final String BELOW = "below";

    @Test
    void aResultInAttributesStandsInItsCell() throws Exception {
        var lost = new TreeMap<String, TreeSet<Integer>>();
        var documents = new TreeMap<String, Document>();
        for (StrictPages.Page page : pages()) {
            var document = document(page);
            // A document without a type of its own has no versions; the general stylesheet draws it.
            if (!document.select(LAB).isEmpty() && document.selectFirst("ClinicalDocument > templateId") != null)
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
                8.1/synniepikriis, itself and below [1, 2, 3, 10]
                9.0/paevaravi, itself and below [1, 2, 3, 10]
                9.0/synniepikriis, itself and below [1, 2, 3, 10]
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

    /** The entries with a table that leaves out a result in attributes, and the last version of a document that has it. */
    private static final Map<String, Integer> OLDEST = Map.ofEntries(
            Map.entry("4.0/epikriis.xsl", 3),
            Map.entry("5.0/epikriis.xsl", 3),
            Map.entry("5.1/epikriis.xsl", 3),
            Map.entry("5.2/epikriis.xsl", 3),
            Map.entry("5.1/ambulatoorne.xsl", 4),
            Map.entry("5.2/ambulatoorne.xsl", 4),
            Map.entry("5.0/vastusSaatekirjale.xsl", 2),
            Map.entry("5.1/vastusSaatekirjale.xsl", 2),
            Map.entry("5.2/vastusSaatekirjale.xsl", 2),
            Map.entry("6.0/epikriis.xsl", 3),
            Map.entry("7.0/epikriis.xsl", 3),
            Map.entry("6.0/ambulatoorne.xsl", 4),
            Map.entry("7.0/ambulatoorne.xsl", 4),
            Map.entry("8.1/paevaravi.xsl", 3),
            Map.entry("9.0/paevaravi.xsl", 3),
            Map.entry("8.1/synniepikriis.xsl", 3),
            Map.entry("9.0/synniepikriis.xsl", 3));

    private static final String TIME = "<effectiveTime value=\"201405161030\"/>";
    private static final String LATER = "<effectiveTime value=\"201405171030\"/>";

    /** A document with a lab section for each entry. */
    static Map<String, Document> laboratories() throws Exception {
        var documents = new TreeMap<String, Document>();
        for (StrictPages.Page page : pages()) {
            var document = document(page);
            if (!document.select(LAB).isEmpty() && document.selectFirst("ClinicalDocument > templateId") != null)
                documents.putIfAbsent(page.entry(), document);
        }
        return documents;
    }

    private static String strict(byte[] cda) {
        return CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html();
    }

    /** Two results of one time: 3 and 500 would read as 3500, or the second be lost. The words, in every such table. */
    @Test
    void twoResultsOfOneTimeHaveTheWords() throws Exception {
        String text = "<value xsi:type=\"ST\">%s</value>", number = "<value xsi:type=\"PQ\" value=\"%s\"/>";
        var seen = new TreeSet<String>();
        for (var one : laboratories().entrySet()) {
            String entry = one.getKey();
            if (!OLDEST.containsKey(entry)) continue;
            seen.add(entry);
            boolean itself = entry.compareTo("6") > 0;
            for (String first : List.of(text, number))
                for (String second : List.of(text, number)) {
                    String a = first.formatted("3"), b = second.formatted("500");
                    var pairs = new ArrayList<>(
                            List.of(observation(TIME + a) + observation(TIME + b), observation(TIME + a + b)));
                    if (itself) pairs.add(TIME + b + observation(TIME + a));
                    for (String pair : pairs) {
                        var cells = cells(strict(versioned(
                                one.getValue(),
                                parameter("Naatrium", pair + observation(LATER + number.formatted("7376"))),
                                entry,
                                1)));
                        String where = entry + pair + cells;
                        assertTrue(cells.contains(WORDS) && cells.contains("7376"), where);
                        for (String wrong : List.of("3", "500", "3500", "3 500", "5003", "500 3"))
                            assertTrue(!cells.contains(wrong), where);
                    }
                    // One that says nothing hides no other.
                    var cells = cells(strict(versioned(
                            one.getValue(),
                            parameter(
                                    "Naatrium",
                                    observation(TIME + "<value xsi:type=\"PQ\" nullFlavor=\"NI\"/>")
                                            + observation(TIME + b)
                                            + observation(LATER + "<value xsi:type=\"PQ\" value=\"\u00a0\"/>")),
                            entry,
                            1)));
                    assertTrue(cells.contains("500") && !cells.contains(WORDS), entry + cells);
                }
        }
        assertEquals(new TreeSet<>(OLDEST.keySet()), seen);
    }

    /**
     * The tables for the oldest versions write the text of a reference alone. Its bounds stand beside it, but once when the
     * text says the same; a text that contradicts them hides nothing.
     */
    @Test
    void aReferenceShowsItsTextAndItsBounds() throws Exception {
        String bounds = "<value xsi:type=\"IVL_PQ\" unit=\"g/L\"><low value=\"3.5\"/><high value=\"7.5\"/></value>";
        var wants = new LinkedHashMap<String, String>();
        wants.put("<text>meestel</text>" + bounds, "meestel; 3.5 - 7.5 g/L");
        wants.put("<text>4 - 8 g/L</text>" + bounds, "4 - 8 g/L; 3.5 - 7.5 g/L");
        wants.put("<text>3.5 - 7.5</text>" + bounds, "3.5 - 7.5; 3.5 - 7.5 g/L");
        wants.put("<text>3,5-7,5 g/L</text>" + bounds, "3,5-7,5 g/L");
        wants.put("<text>meestel</text>", "meestel");
        wants.put("<text>meestel</text><value xsi:type=\"IVL_PQ\" nullFlavor=\"UNK\"/>", "meestel");
        wants.put(bounds, "3.5 - 7.5 g/L");
        wants.put("<text>100</text><value xsi:type=\"PQ\" value=\"10\"/>", "100; 10");
        wants.put("<text>1.05</text><value xsi:type=\"PQ\" value=\"1.5\"/>", "1.05; 1.5");
        // A comma before three digits can stand for thousands, and "3 5" is not 35.
        wants.put("<text>3,500</text><value xsi:type=\"PQ\" value=\"3.500\"/>", "3,500; 3.500");
        wants.put("<text>3 5</text><value xsi:type=\"PQ\" value=\"35\"/>", "3 5; 35");
        String next = "</observationRange></referenceRange><referenceRange typeCode=\"REFV\"><observationRange>";
        wants.put("<text>meestel</text>" + next + bounds, WORDS);
        wants.put(bounds + next + "<text>meestel</text>", WORDS);
        wants.put("<text>meestel</text>" + next + "<text>naistel</text>", WORDS);
        wants.put(
                "<text>meestel</text><value xsi:type=\"RTO\"><numerator value=\"1\"/><denominator><high value=\"20\"/>"
                        + "</denominator></value>",
                "meestel; " + WORDS);
        var seen = new TreeSet<String>();
        var wrong = new ArrayList<String>();
        for (var one : laboratories().entrySet()) {
            if (!OLDEST.containsKey(one.getKey())) continue;
            seen.add(one.getKey());
            for (var want : wants.entrySet()) {
                var cells = cells(strict(versioned(
                        one.getValue(),
                        parameter(
                                "Naatrium",
                                observation(TIME + "<value xsi:type=\"PQ\" value=\"7376\"/>")
                                        + "<referenceRange typeCode=\"REFV\"><observationRange>" + want.getKey()
                                        + "</observationRange></referenceRange>"),
                        one.getKey(),
                        1)));
                if (!cells.contains(want.getValue()) || cells.stream().noneMatch(c -> c.startsWith("7376")))
                    wrong.add(one.getKey() + " " + want.getValue() + ": " + cells);
            }
        }
        assertEquals("", String.join("\n", wrong));
        assertEquals(new TreeSet<>(OLDEST.keySet()), seen);
    }

    /** These tables are drawn from a copy of a part of the document, and their words follow its language all the same. */
    @Test
    void theWordsOfTheOldestTablesFollowTheLanguage() throws Exception {
        var seen = new TreeSet<String>();
        var wrong = new ArrayList<String>();
        for (var one : laboratories().entrySet()) {
            String entry = one.getKey();
            boolean answer = entry.endsWith("/vastusSaatekirjale.xsl") && entry.matches("[6-9].*");
            if (!OLDEST.containsKey(entry) && !answer) continue;
            for (var words : Map.of(
                            "ENG", List.of("[not recorded]", "[not compared]"),
                            "RUS", List.of("[не указано]", "[не сравнивалось]"))
                    .entrySet()) {
                Document document = one.getValue().clone();
                document.select("ClinicalDocument > languageCode").attr("code", words.getKey());
                String range =
                        "<referenceRange typeCode=\"REFV\"><observationRange><value xsi:type=\"IVL_PQ\"><low value=\"%s\"/>"
                                + "</value></observationRange></referenceRange>";
                String page = body(versioned(
                        document,
                        parameter(
                                "Naatrium",
                                observation(TIME + "<value xsi:type=\"PQ\" nullFlavor=\"UNK\"/>")
                                        + observation(
                                                LATER + "<value xsi:type=\"PQ\" value=\"7376\"/>" + range.formatted(3))
                                        + range.formatted(9)),
                        entry,
                        1));
                if (page.contains("[ei ole märgitud]") || page.contains("[võrdlemata"))
                    wrong.add(entry + " " + words + ": " + page);
                if (!answer && !page.contains(words.getValue().get(0)))
                    wrong.add(entry + " lacks " + words + ": " + page);
            }
            seen.add(entry);
        }
        assertEquals("", String.join("\n", wrong));
        assertTrue(seen.containsAll(OLDEST.keySet()), seen + "");
    }

    /**
     * A result that the first answers do not read, below its parameter, and that has nothing in it: a line says so. One
     * that is a text stands in the row of 5.0 to 5.2; the later tables have the words for it, as for any result there.
     */
    @Test
    void anEmptyResultThatIsNotReadHasALine() throws Exception {
        var wrong = new ArrayList<String>();
        int seen = 0;
        for (var one : laboratories().entrySet()) {
            String entry = one.getKey();
            if (!entry.endsWith("/vastusSaatekirjale.xsl")) continue;
            seen++;
            for (String[] want : new String[][] {
                {"<value xsi:type=\"PQ\" nullFlavor=\"UNK\"/>", NONE},
                {"<text>hemolüüs</text><value xsi:type=\"PQ\" nullFlavor=\"UNK\"/>", WORDS},
                {"<value xsi:type=\"PQ\" nullFlavor=\"MSK\"/>", WORDS}
            }) {
                String page =
                        body(versioned(one.getValue(), parameter("Naatrium", observation(TIME + want[0])), entry, 1));
                if (!page.contains(want[1])) wrong.add(entry + " " + want[0] + ": " + page);
            }
        }
        assertEquals("", String.join("\n", wrong));
        assertTrue(seen > 5, seen + " answers");
    }

    /** A result without anything in it, in the tables for the oldest versions of a document. */
    @Test
    void anEmptyResultSaysThatItIsNotRecorded() throws Exception {
        var seen = new TreeSet<String>();
        var wrong = new ArrayList<String>();
        for (var one : laboratories().entrySet()) {
            String entry = one.getKey();
            if (!OLDEST.containsKey(entry)) continue;
            seen.add(entry);
            for (String empty : List.of(
                    "<value xsi:type=\"PQ\" value=\"\"/>",
                    "<value xsi:type=\"PQ\" nullFlavor=\"UNK\"/>",
                    "<value xsi:type=\"ST\"/>",
                    "<value xsi:type=\"IVL_PQ\"><low value=\"\"/><high nullFlavor=\"UNK\"/></value>",
                    "<value xsi:type=\"RTO\"><numerator value=\"\"/><denominator value=\"\"/></value>")) {
                var cells = cells(strict(versioned(
                        one.getValue(),
                        parameter(
                                "Naatrium",
                                observation(TIME + empty)
                                        + observation(LATER + "<value xsi:type=\"PQ\" value=\"7376\"/>")),
                        entry,
                        1)));
                if (!cells.contains("[ei ole märgitud]") || !cells.contains("7376"))
                    wrong.add(entry + " " + empty + ": " + cells);
            }
        }
        assertEquals("", String.join("\n", wrong));
        assertEquals(new TreeSet<>(OLDEST.keySet()), seen);
    }

    /**
     * A withdrawn result, at every level, in every form, for every entry with a lab section and every version of its
     * document: a page can draw a table for some versions that says nothing of a status (rule 32). Each is compared with
     * the same document in which nothing is withdrawn, so that what a page never reads does not count as left out.
     */
    @Test
    void aWithdrawnResultIsNeverValid() throws Exception {
        var faults = new java.util.concurrent.ConcurrentSkipListSet<String>();
        var narrative = new java.util.concurrent.ConcurrentSkipListSet<String>();
        var documents = laboratories();
        documents.entrySet().parallelStream().forEach(one -> {
            String entry = one.getKey();
            // The general page does not look at the version.
            for (int version = 1; version <= (entry.endsWith("/main.xsl") ? 1 : 10); version++) {
                String where = entry + " " + version;
                String valid = body(withdrawn(one.getValue(), entry, version, false));
                String page = body(withdrawn(one.getValue(), entry, version, true));
                int read = 0;
                for (int number = 88101; number <= 88100 + SHAPES * 2; number++) {
                    boolean kept = (number - 88101) / 2 >= SHAPES - 2;
                    if (!valid.contains("" + number)) continue;
                    read++;
                    if (page.contains("" + number) != kept)
                        faults.add(where + ": " + number + (kept ? " lost" : " valid"));
                }
                if (read == 0) narrative.add(where);
                else if (!page.contains(WORDS) && !page.contains("tühistatud")) faults.add(where + " without a word");
            }
        });
        assertTrue(documents.keySet().containsAll(OLDEST.keySet()) && documents.size() > 25, documents.keySet() + "");
        assertEquals("", String.join("\n", faults));
        // These print the table of the narrative instead, see the next test.
        var expected = new TreeSet<String>();
        for (String version : List.of("6.0", "6.1", "7.0", "8.0", "8.1", "8.2"))
            for (int last : new int[] {1, 2, 10}) expected.add(version + "/saatekiri.xsl " + last);
        for (int last = 1; last <= 10; last++) expected.add("9.0/saatekiri.xsl " + last);
        assertEquals(expected, new TreeSet<>(narrative));
    }

    private static final int SHAPES = 8;

    /** Each shape in an analysis of its own, once as attributes and once as a text; the last two are not withdrawn. */
    private static byte[] withdrawn(Document document, String entry, int version, boolean withdrawn) {
        String status = withdrawn ? "<statusCode code=\"nullified\"/>" : "";
        var copy = document.clone();
        boolean sampled = document.selectFirst("ClinicalDocument").hasAttr("xmlns:ext");
        var sections = copy.select(LAB);
        sections.forEach(section -> section.select("> entry").remove());
        for (int shape = 0; shape < SHAPES; shape++)
            for (int form = 0; form < 2; form++) {
                String number = "" + (88101 + shape * 2 + form);
                String value = form == 0
                        ? "<value xsi:type=\"PQ\" value=\"" + number + "\" unit=\"g/L\"/>"
                        : "<value xsi:type=\"ST\">" + number + "</value>";
                String part = "Osa " + shape + form;
                String below = observation(TIME + value);
                String content = switch (shape) {
                    case 0, 6 -> parameter(part, TIME + below);
                    case 1, 7 -> parameter(part, TIME + value);
                    case 2 -> parameter(part, status + TIME + below);
                    case 3 -> parameter(part, status + TIME + value);
                    case 4 -> parameter(part, TIME + observation(status + TIME + value));
                    default ->
                        parameter(
                                part,
                                TIME
                                        + (withdrawn
                                                ? below.replace("<observation ", "<observation negationInd=\"true\" ")
                                                : below));
                };
                content = content.replace("code=\"P1\"", "code=\"" + part + "\"");
                boolean whole = withdrawn && shape < 2;
                sections.get(0)
                        .append("<entry typeCode=\"COMP\"><procedure classCode=\"PROC\" moodCode=\"EVN\"><code code=\"A"
                                + shape + form + "\" codeSystem=\"2.16.840.1.113883.6.1\" displayName=\"Paneel " + shape
                                + form
                                + "\"/><statusCode code=\"" + (whole ? "nullified" : "completed") + "\"/>" + TIME
                                + (sampled
                                        ? "<ext:specimen><ext:productOf><ext:process>"
                                                + TIME.replace("<effective", "<ext:effective")
                                                + "</ext:process></ext:productOf></ext:specimen>"
                                        : "")
                                + content + "</procedure></entry>");
            }
        return StrictVisitsAndAnswersTest.versioned(copy, entry, version);
    }

    private static String body(byte[] cda) {
        return Jsoup.parse(strict(cda)).body().text();
    }

    /** A template without an extension before the usual one: the stylesheets pass it over, and so must the renderer. */
    @Test
    void aTemplateWithoutAnExtensionSaysNothingOfTheVersion() throws Exception {
        for (var one : laboratories().entrySet())
            for (int version : new int[] {1, 3, 9}) {
                String cda = new String(withdrawn(one.getValue(), one.getKey(), version, true), StandardCharsets.UTF_8);
                String usual = body(cda.getBytes(StandardCharsets.UTF_8));
                for (String first : List.of("<templateId root=\"1.2.3\"/>", "<templateId/>"))
                    assertEquals(
                            usual,
                            body(cda.replaceFirst("(<templateId\\b)", first + "$1")
                                    .getBytes(StandardCharsets.UTF_8)),
                            one.getKey() + " " + version);
            }
    }

    /**
     * What stands beside a result in every table of 4.0 to 7.0: a unit in a value of its own, and the words where the
     * result has another reference than its parameter, which is the one that the table reads (rules 21 and 28).
     */
    @Test
    void aUnitApartAndAReferenceOfItsOwnAreNotPassedOver() throws Exception {
        String number = "<value xsi:type=\"PQ\" value=\"5\" unit=\"g/L\"/>",
                text = "<value xsi:type=\"ST\">81002</value>",
                unit = "<value xsi:type=\"PQ\" unit=\"%s\"/>",
                range =
                        reference(
                                "<value xsi:type=\"IVL_PQ\"><low value=\"100\" inclusive=\"true\"/><high value=\"200\" inclusive=\"true\"/></value>");
        String uncompared = "5 g/L [võrdlemata]";
        var seen = new TreeSet<String>();
        for (var one : laboratories().entrySet()) {
            String entry = one.getKey();
            boolean oldest = OLDEST.containsKey(entry);
            for (int version : new int[] {1, 6}) {
                // The referrals print the narrative, and the first answers have another table.
                if (entry.contains("main") || !(version == 1 ? oldest : entry.compareTo("8") < 0)) continue;
                seen.add(entry + " " + version);
                String where = entry + " " + version + ": ";
                var pages = new LinkedHashMap<String, String>();
                for (String content : List.of(
                        text + unit.formatted("mmol/L"),
                        unit.formatted("mg") + text + unit.formatted("kg"),
                        number + reference("<value xsi:type=\"ST\">kuni 9</value>"),
                        number + reference("<text>kuni 9</text>"),
                        number + reference("<value xsi:type=\"ST\">100 - 200,0</value>"),
                        number,
                        number + reference("<text>100 - 200 g/L</text>"),
                        number + reference(bounds("mg/L"))))
                    pages.put(
                            content,
                            sampled(
                                    one.getValue(),
                                    parameter(
                                            "Naatrium",
                                            TIME
                                                    + observation(TIME + content)
                                                    + (content.startsWith(number) ? range : "")),
                                    entry,
                                    version));
                var page = new ArrayList<>(pages.values());
                assertTrue(page.get(0).contains("81002 mmol/L"), where + page.get(0));
                assertTrue(page.get(1).contains(WORDS) && !page.get(1).contains("81002"), where + page.get(1));
                // The first page has no reference for this result, so no mark either.
                for (int i : new int[] {2, 3})
                    assertTrue(
                            page.get(i).contains(uncompared) && marks(page.get(i)) == marks(page.get(0)),
                            where + page.get(i));
                boolean marked = version == 6 && entry.compareTo("6") < 0;
                assertEquals(marks(page.get(0)) + (marked ? 1 : 0), marks(page.get(5)), where + page.get(5));
                // The same reference, written as a text: as if the result had none of its own.
                assertEquals(page.get(5), page.get(4), where);
                assertTrue(page.get(5).contains("5 g/L") && !page.get(5).contains(uncompared), where + page.get(5));
                assertEquals(page.get(5), page.get(6), where);
                // The same numbers in another unit than the result.
                assertTrue(
                        page.get(7).contains("5 g/L [võrdlemata: erinev ühik]")
                                && marks(page.get(7)) == marks(page.get(0)),
                        where + page.get(7));
            }
            // In the first answers the reference of the result is the one that the table reads.
            if (entry.matches("[67].0/vastusSaatekirjale.xsl"))
                assertTrue(
                        answer(one.getValue(), observation(TIME + number + reference("<text>kuni 9</text>")), entry, 1)
                                .contains("5 g/L"));
        }
        assertTrue(
                seen.contains("4.0/epikriis.xsl 6") && seen.contains("9.0/paevaravi.xsl 1") && seen.size() > 28,
                seen + "");
    }

    /**
     * The tables of 8.0 to 9.0 read the reference of the result, but not one that is a text alone. That of the parameter
     * then decided on the mark of a result which has another, and stood beside it (HTML policy rule 28).
     */
    @Test
    void aReferenceOfItsOwnAsATextIsNotPassedOver() throws Exception {
        String number = "<value xsi:type=\"PQ\" value=\"5\" unit=\"g/L\"/>",
                range =
                        reference("<value xsi:type=\"IVL_PQ\"><low value=\"100\" inclusive=\"true\"/>"
                                + "<high value=\"200\" inclusive=\"true\"/></value>");
        var seen = new TreeSet<String>();
        for (var one : laboratories().entrySet()) {
            String entry = one.getKey();
            if (!entry.matches("[89].*/(epikriis|ambulatoorne|saatekiri|paevaravi|vastusSaatekirjale).xsl")) continue;
            seen.add(entry);
            // A referral to an analysis has the table of the narrative.
            Document document = one.getValue().clone();
            if (entry.contains("saatekiri"))
                document.selectFirst("ClinicalDocument > code").attr("code", "63.1");
            var pages = new ArrayList<String>();
            for (String own : List.of(
                    "",
                    "<text>kuni 9</text>",
                    "<text>100 - 200,0</text>",
                    "<text>Vt lisa</text>",
                    "<value/><text>kuni 9</text>",
                    "<value xsi:type=\"IVL_PQ\"><high value=\"9\" unit=\"g/L\"/></value>"))
                pages.add(sampled(
                        document,
                        parameter(
                                "Naatrium",
                                TIME + observation(TIME + number + (own.isEmpty() ? "" : reference(own))) + range),
                        entry,
                        9));
            for (int i = 0; i < pages.size(); i++) {
                String page = pages.get(i), where = entry + " " + i + ": " + page;
                // A text that says the same, or has no number, leaves the reference of the parameter as it is.
                boolean other = i == 1 || i == 4;
                assertEquals(other, page.contains("[võrdlemata]"), where);
                // By its own upper bound of 9 the result is normal.
                assertEquals(marks(pages.get(0)) - (other || i == 5 ? 1 : 0), marks(page), where);
                // The reference of the result stands alone.
                assertEquals(!other && i != 5, page.contains("100 - 200"), where);
                assertEquals(other, page.contains("kuni 9"), where);
            }
            // Only that result has it: the one beside it has the reference of the parameter, and its mark.
            String two = sampled(
                    document,
                    parameter(
                            "Naatrium",
                            TIME
                                    + observation(TIME + number + reference("<text>kuni 9</text>"))
                                    + observation(TIME + number.replace("5", "6"))
                                    + range),
                    entry,
                    9);
            assertTrue(two.contains("5 [võrdlemata]") || two.contains("5 g/L [võrdlemata]"), entry + two);
            assertEquals(2, two.split("100 - 200", -1).length, entry + two);
            assertEquals(2, two.split("kuni 9", -1).length, entry + two);
            assertEquals(marks(pages.get(0)), marks(two), entry + two);
            // A result of the parameter itself, one below it, and the reference of a third place: a row for each.
            String shared = sampled(
                    document,
                    parameter(
                            "Naatrium",
                            TIME
                                    + number
                                    + reference("<text>kuni 9</text>")
                                    + observation(TIME + number.replace("5", "6"))
                                    + observation(range)),
                    entry,
                    9);
            assertTrue(shared.matches(".*\\b5( g/L)? \\[võrdlemata\\].*"), entry + shared);
            assertTrue(shared.matches(".*\\b6( g/L)? \\(!\\).*"), entry + shared);
            assertEquals(marks(pages.get(0)), marks(shared), entry + shared);
            // By its own upper bound, by that of the parameter, and by a reference that says nothing or the same.
            String high = number.replace("\"5\"", "\"150\""),
                    none = "<value xsi:type=\"IVL_PQ\" nullFlavor=\"UNK\"/>",
                    nine = "<value xsi:type=\"IVL_PQ\"><high value=\"9\" unit=\"g/L\"/></value>";
            int unmarked = marks(own(document, entry, high, "", range));
            String above = own(document, entry, high, reference(nine), range);
            assertEquals(unmarked + 1, marks(above), entry + above);
            assertTrue(above.matches(".*\\b150( g/L)? \\(!\\).*"), entry + above);
            assertEquals(unmarked, marks(own(document, entry, high, reference(none), "")), entry);
            assertEquals(unmarked, marks(own(document, entry, high, reference(none), range)), entry);
            assertEquals(pages.get(0), own(document, entry, number, reference(none), range), entry);
            String same = own(document, entry, number, reference("<text>100 - 200 g/L</text>"), range);
            assertFalse(same.contains("[võrdlemata]"), entry + same);
            assertEquals(marks(pages.get(0)), marks(same), entry + same);
            assertTrue(marks(pages.get(0)) > 1, entry + pages.get(0));
        }
        assertEquals(15, seen.size(), seen + "");
    }

    /** The page of one result with this reference of its own, whose parameter has that one. */
    private static String own(Document document, String entry, String result, String own, String range) {
        return sampled(document, parameter("Naatrium", TIME + observation(TIME + result + own) + range), entry, 9);
    }

    private static String bounds(String unit) {
        return "<value xsi:type=\"IVL_PQ\"><low value=\"100\" unit=\"" + unit + "\"/><high value=\"200\" unit=\"" + unit
                + "\"/></value>";
    }

    private static int marks(String page) {
        return page.split("\\(!\\)", -1).length;
    }

    private static String reference(String content) {
        return "<referenceRange><observationRange>" + content + "</observationRange></referenceRange>";
    }

    /** The page of a document whose analysis has a sample, by whose time some tables go. */
    private static String sampled(Document document, String content, String entry, int version) {
        String sample = "<ext:specimen xmlns:ext=\"urn:hl7-EE-DL-Ext:v1\"><ext:productOf><ext:process>"
                + "<ext:effectiveTime value=\"201405091030\"/></ext:process></ext:productOf></ext:specimen>";
        return body(versioned(document, sample + content, entry, version));
    }

    /** The answers of the first versions: a second result of one analysis or parameter is not lost (rule 22). */
    @Test
    void aSecondResultInAnAnswerHasTheWords() throws Exception {
        String text = "<value xsi:type=\"ST\">%s</value>",
                number = "<value xsi:type=\"PQ\" value=\"%s\"/>",
                nothing = "<value xsi:type=\"PQ\" nullFlavor=\"NI\"/>";
        var seen = new TreeSet<String>();
        for (var one : laboratories().entrySet()) {
            String entry = one.getKey();
            if (!entry.matches("[6-9].[01]/vastusSaatekirjale.xsl")) continue;
            // From 8.0 on the page reads the whole number of the version, so 10 has the newer table.
            for (int version : entry.compareTo("8") < 0 ? new int[] {1, 2, 10} : new int[] {1, 2})
                for (String form : List.of(text, number)) {
                    String a = TIME + form.formatted("88101"), b = form.formatted("88102");
                    for (String two : List.of(
                            observation(a) + observation(TIME + b), observation(a + b), parameter("Naatrium", a + b))) {
                        var cells = answer(one.getValue(), two, entry, version);
                        String where = entry + version + two + cells;
                        assertTrue(cells.contains(WORDS), where);
                        assertTrue(!cells.contains("88101") && !cells.contains("88102"), where);
                    }
                    // One alone, also after one that says nothing.
                    var cells = answer(one.getValue(), observation(a), entry, version);
                    assertTrue(cells.contains("88101") && !cells.contains(WORDS), entry + version + cells);
                    cells = answer(one.getValue(), observation(TIME + nothing) + observation(a), entry, version);
                    assertTrue(cells.contains("88101") && !cells.contains(WORDS), entry + version + cells);
                    seen.add(entry);
                }
        }
        assertEquals(5, seen.size(), seen.toString());
    }

    /** The cells of an answer whose analysis has the time of its result, by which its table goes. */
    private static List<String> answer(Document document, String content, String entry, int version) {
        String cda = new String(versioned(document, content, entry, version), StandardCharsets.UTF_8);
        return cells(strict(cda.replace("201405091030", "201405161030").getBytes(StandardCharsets.UTF_8)));
    }

    /** The table of the narrative of a referral: what only a withdrawn analysis refers to gives way there as well. */
    @Test
    void aWithdrawnAnalysisGivesWayInTheTableOfTheNarrative() throws Exception {
        var seen = new TreeSet<String>();
        for (var one : laboratories().entrySet()) {
            String entry = one.getKey();
            if (!entry.endsWith("/saatekiri.xsl")) continue;
            for (String status : List.of("completed", "nullified"))
                for (int version : new int[] {2, 10}) {
                    var copy = one.getValue().clone();
                    var section = copy.selectFirst(LAB);
                    section.select("> entry, > text").remove();
                    section.append("<text><table><thead><tr><th>Analüüs</th></tr></thead><tbody>"
                            + "<tr><td><content ID=\"a1\">88101</content></td><td><content ID=\"a2\">88102</content></td></tr>"
                            + "</tbody></table></text>");
                    for (int i = 1; i < 3; i++)
                        section.append(
                                "<entry typeCode=\"COMP\"><procedure classCode=\"PROC\" moodCode=\"EVN\"><code code=\"A"
                                        + i + "\"/><text><reference value=\"#a" + i + "\"/></text><statusCode code=\""
                                        + (i == 1 ? status : "completed") + "\"/>" + TIME
                                        + parameter(
                                                "P" + i,
                                                TIME
                                                        + observation(TIME + "<value xsi:type=\"PQ\" value=\"8810" + i
                                                                + "\"/>"))
                                        + "</procedure></entry>");
                    String page = body(StrictVisitsAndAnswersTest.versioned(copy, entry, version));
                    String where = entry + version + status + page;
                    assertEquals(status.equals("completed"), page.contains("88101"), where);
                    assertTrue(page.contains("88102"), where);
                    assertEquals(!status.equals("completed"), page.contains(WORDS), where);
                    seen.add(entry);
                }
        }
        assertEquals(7, seen.size(), seen.toString());
    }

    /** The reference of a row, which these tables print only as a text (rule 21). */
    @Test
    void aReferenceWrittenAsBoundsStandsInItsRow() throws Exception {
        var references = new LinkedHashMap<String, String>();
        references.put("<value xsi:type=\"IVL_PQ\"><low value=\"3.5\"/><high value=\"7.5\"/></value>", "3.5 - 7.5");
        references.put(
                "<value xsi:type=\"IVL_PQ\"><low value=\"3.5\" unit=\"g/L\"/><high value=\"7.5\" unit=\"g/L\"/></value>",
                "3.5 - 7.5 g/L");
        references.put("<value xsi:type=\"IVL_PQ\" unit=\"g/L\"><high value=\"5\"/></value>", "< 5 g/L");
        references.put(
                "<value xsi:type=\"IVL_PQ\"><low nullFlavor=\"NI\"/><high value=\"5\" unit=\"1\"/></value>", "< 5");
        references.put("<value xsi:type=\"IVL_PQ\"><low value=\"60\"/><high nullFlavor=\"PINF\"/></value>", "> 60");
        references.put("<value xsi:type=\"IVL_PQ\"><low value=\"60\" inclusive=\"true\"/></value>", ">= 60");
        references.put(
                "<value xsi:type=\"IVL_PQ\"><low value=\"1\" unit=\"g/L\"/><high value=\"900\" unit=\"mg/L\"/></value>",
                "1 g/L - 900 mg/L");
        references.put("<value xsi:type=\"ST\">negatiivne</value>", "negatiivne");
        references.put("<value xsi:type=\"CD\" code=\"N\" displayName=\"puudub\"/>", "puudub");
        references.put("<value xsi:type=\"IVL_PQ\"><low value=\"1\"/></value><text>tekstina</text>", "tekstina; > 1");
        references.put(
                "<value xsi:type=\"RTO\"><numerator value=\"1\"/><denominator><high value=\"80\"/></denominator></value>",
                WORDS);
        references.put(
                "<value xsi:type=\"IVL_PQ\"><low value=\"1\"/></value><value xsi:type=\"IVL_PQ\"><low value=\"2\"/></value>",
                WORDS);
        references.put(
                "<value xsi:type=\"RTO\"><numerator><high value=\"1\"/></numerator><denominator><high value=\"100\"/></denominator></value>",
                "< 1:100");
        references.put(
                "<value xsi:type=\"RTO\"><numerator><low value=\"1\"/></numerator><denominator><high value=\"100\"/></denominator></value>",
                WORDS);
        references.put("<value xsi:type=\"IVL_PQ\" nullFlavor=\"NI\"/>", "");
        var seen = new TreeSet<String>();
        for (var one : laboratories().entrySet()) {
            Integer last = OLDEST.get(one.getKey());
            if (last == null) continue;
            for (int version : new int[] {1, last})
                for (var reference : references.entrySet()) {
                    String content = observation(TIME + "<value xsi:type=\"PQ\" value=\"7375\"/>")
                            + "<referenceRange><observationRange>" + reference.getKey()
                            + "</observationRange></referenceRange>";
                    var page = Jsoup.parse(
                            strict(versioned(one.getValue(), parameter("Naatrium", content), one.getKey(), version)));
                    var row = page.select("tr:has(> td:containsOwn(7375)), tr:has(> td > *:containsOwn(7375))")
                            .first();
                    String where = one.getKey() + version + reference.getKey() + row;
                    assertTrue(row != null, where + cells(page.html()));
                    assertEquals(reference.getValue(), row.child(3).text(), where);
                    seen.add(one.getKey());
                }
        }
        assertEquals(new TreeSet<>(OLDEST.keySet()), seen);
    }

    static List<StrictPages.Page> pages() throws Exception {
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
                // Up to 5.2 the table has no place for a result in the parameter itself: a line names an empty one too.
                itself.append(parameter(
                        "Kaalium " + day,
                        time.formatted("06")
                                + (twin && form.getValue().equals(NONE) && entry.matches("[45].*")
                                        ? "<value xsi:type=\"PQ\" nullFlavor=\"UNK\"/>"
                                        : value)));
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
        var sections = new ArrayList<>(copy.select(LAB));
        sections.forEach(section -> section.select("> entry").remove());
        sections.get(0)
                .append("<entry typeCode=\"COMP\"><procedure classCode=\"PROC\" moodCode=\"EVN\"><code code=\"A1\""
                        + " codeSystem=\"2.16.840.1.113883.6.1\" displayName=\"Paneel\"/>"
                        + "<statusCode code=\"completed\"/><effectiveTime value=\"201405091030\"/>" + parameters
                        + "</procedure></entry>");
        return StrictVisitsAndAnswersTest.versioned(copy, entry, version);
    }
}
