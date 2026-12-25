package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.TreeMap;
import java.util.TreeSet;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentSkipListSet;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.junit.jupiter.api.Test;

/**
 * A laboratory result that was stopped (status {@code aborted}) says so in place of its value in the older tables too,
 * whose published pages show it like a finished one (product owner, 2026-12-24).
 */
class StrictStoppedLabTest {
    private static final String WORD = "katkestatud", LOST = "[ei saa töödelda]";
    private static final String STOP = "<statusCode code=\"aborted\"/>";
    private static final String TIME = "<effectiveTime value=\"201405161030\"/>";
    private static final String RANGE = reference("<value xsi:type=\"IVL_PQ\"><low value=\"100\" inclusive=\"true\"/>"
            + "<high value=\"400\" inclusive=\"true\"/></value>");
    private static final String ANA = "code=\"ANA\"";

    private static String reference(String value) {
        return "<referenceRange><observationRange>" + value + "</observationRange></referenceRange>";
    }

    private static String observation(String code, String content) {
        return "<entryRelationship typeCode=\"COMP\"><observation classCode=\"OBS\" moodCode=\"EVN\"><code " + code
                + "/>" + content + "</observation></entryRelationship>";
    }

    private static String number(int number) {
        return TIME + "<value xsi:type=\"PQ\" value=\"" + number + "\" unit=\"g/L\"/>";
    }

    private static String of(String name) {
        return "code=\"" + name + "\" displayName=\"" + name + "\"";
    }

    private static String analysis(String name, String content) {
        return "<entry typeCode=\"COMP\"><procedure classCode=\"PROC\" moodCode=\"EVN\"><code " + of(name) + "/>" + TIME
                + "<ext:specimen><ext:productOf><ext:process>" + TIME.replace("<eff", "<ext:eff")
                + "</ext:process></ext:productOf></ext:specimen>" + content + "</procedure></entry>";
    }

    /** What is stopped, by its name on the page; the numbers from 88301 are stopped and those from 88351 are not. */
    private static final String SHAPES = analysis(
                    "Aresult",
                    observation(of("Aone"), observation(ANA, STOP + number(88301)) + RANGE)
                            + observation(of("Atwo"), observation(ANA, number(88351)) + RANGE))
            + analysis("Bparameter", observation(of("Bone"), STOP + observation(ANA, number(88302)) + RANGE))
            + analysis("Citself", observation(ANA, observation(ANA, STOP + number(88303)) + RANGE))
            + analysis("Dwhole", STOP + observation(ANA, observation(ANA, number(88304)) + RANGE))
            + analysis("Epanel", STOP + observation(of("Eone"), observation(ANA, number(88352)) + RANGE))
            + analysis(
                    "Fempty",
                    observation(of("Fone"), STOP + RANGE)
                            + observation(of("Ftwo"), observation(ANA, number(88353)) + RANGE))
            + analysis("Gnothing", STOP)
            + analysis("Hflat", observation(ANA, STOP + number(88305) + RANGE));

    /** What has a line after an older table, because no row shows it, or none with a result. */
    private static final List<String> NEVER_IN_A_ROW = List.of("Epanel: ", "Fempty: Fone: ", "Gnothing: ");

    private enum Kind {
        NARRATIVE,
        OLDER,
        NEWER
    }

    private static Kind kind(String entry, int version) {
        int digit = version % 10;
        boolean eight = entry.compareTo("8") > 0;
        if (entry.equals("9.0/saatekiri.xsl") || entry.contains("/saatekiri") && digit < 3) return Kind.NARRATIVE;
        if (!eight) return Kind.OLDER;
        int newer = entry.contains("vastus") ? 3 : entry.contains("paevaravi") || entry.contains("synni") ? 4 : 0;
        // These answers read the whole number, all other pages its last digit.
        return (entry.contains("vastus") ? version : digit) < newer ? Kind.OLDER : Kind.NEWER;
    }

    private static Document page(Document document, String entries, String entry, int version) {
        var copy = document.clone();
        copy.selectFirst("ClinicalDocument").attr("xmlns:ext", "urn:hl7-EE-DL-Ext:v1");
        var sections = copy.select("section:has(> code[code~=^[MB]?ANA$])");
        sections.forEach(section -> section.select("> entry").remove());
        sections.get(0).append(entries);
        return Jsoup.parse(CdaStylesheets.renderStrict(
                        StrictVisitsAndAnswersTest.versioned(copy, entry, version), StrictEvidence.OPTIONS)
                .html());
    }

    private static List<String> cells(Document page) {
        return page.select("td").stream()
                .filter(c -> c.select("table").isEmpty())
                .map(e -> e.text())
                .toList();
    }

    /** The lines after a table for what was stopped. */
    private static List<String> lines(Document page) {
        return page.select("p").eachText().stream()
                .filter(line -> line.endsWith(": " + WORD))
                .sorted()
                .toList();
    }

    @Test
    void everyTableSaysThatAResultWasStopped() throws Exception {
        var faults = new ConcurrentSkipListSet<String>();
        var seen = new ConcurrentHashMap<String, Kind>();
        var documents = new TreeMap<>(StrictAttributeResultsTest.laboratories());
        // The general page draws a table of its own.
        documents.keySet().removeIf(entry -> entry.endsWith("/main.xsl"));
        documents.entrySet().parallelStream().forEach(one -> {
            String entry = one.getKey();
            for (int version = 1; version <= 10; version++) {
                String where = entry + " " + version + ": ";
                Kind kind = kind(entry, version);
                seen.put(where, kind);
                Document page = page(one.getValue(), SHAPES, entry, version);
                Document finished = page(one.getValue(), SHAPES.replace(STOP, ""), entry, version);
                String text = page.body().text(), was = finished.body().text();
                for (int number = 88301; number <= 88305; number++)
                    if (text.contains(number + "")) faults.add(where + number + " stands there");
                for (int number = 88351; number <= 88353; number++)
                    if (text.contains(number + "") != was.contains(number + "")) faults.add(where + number + " lost");
                if (was.contains(WORD)) faults.add(where + "the word for a finished result");
                var cells = cells(page);
                var before = cells(finished);
                var lines = lines(page);
                if (kind == Kind.NEWER) {
                    // It reads the status itself. The word is no value, so it has no mark either.
                    if (cells.stream().filter(WORD::equals).count() != 8) faults.add(where + "with a mark: " + cells);
                    if (cells.stream().filter(c -> c.contains("g/L")).count()
                            != before.stream().filter(c -> c.contains("g/L")).count())
                        faults.add(where + "without a unit: " + cells);
                    if (!lines.isEmpty()
                            || cells.stream().filter(c -> c.startsWith(WORD)).count() != 8)
                        faults.add(where + cells + lines);
                    continue;
                }
                // Nothing else changes in the table, and neither a mark nor a unit stands beside the word.
                if (cells.size() != before.size()) {
                    faults.add(where + "other cells " + cells + before);
                    continue;
                }
                for (String line : page.select("p").eachText())
                    if (kind == Kind.OLDER && line.endsWith(LOST) && line.matches("(Aresult: Aone|[BCDH]).*"))
                        faults.add(where + line);
                int inCells = 0;
                for (int i = 0; i < cells.size(); i++)
                    if (!cells.get(i).equals(before.get(i))) {
                        inCells++;
                        if (kind == Kind.NARRATIVE
                                || !cells.get(i).equals(WORD)
                                || !before.get(i).matches("8830[1-5].*"))
                            faults.add(where + before.get(i) + " > " + cells.get(i));
                    }
                var expected = new TreeSet<>(NEVER_IN_A_ROW);
                for (var stopped : new TreeMap<>(java.util.Map.of(
                                "Aresult: Aone: ", 88301,
                                "Bparameter: Bone: ", 88302,
                                "Citself: ", 88303,
                                "Dwhole: ", 88304,
                                "Hflat: ", 88305))
                        .entrySet())
                    if (kind == Kind.NARRATIVE || before.stream().noneMatch(c -> c.startsWith("" + stopped.getValue())))
                        expected.add(stopped.getKey());
                if (kind == Kind.OLDER && inCells == 0) faults.add(where + "no cell with the word");
                if (!lines.equals(expected.stream().map(name -> name + WORD).toList()))
                    faults.add(where + lines + " for " + expected);
            }
        });
        assertEquals("", String.join("\n", faults));
        assertEquals(35, documents.size(), documents.keySet() + "");
        assertEquals(new TreeSet<>(List.of(Kind.values())), new TreeSet<>(seen.values()));
    }

    /** The description of the state of health has an older table of its own, with a row for each result (6.1 and 7.0). */
    @Test
    void theStateOfHealthSaysItToo() throws Exception {
        String xml = java.nio.file.Files.readString(java.nio.file.Path.of(StrictStoppedLabTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages/cases/synthetic/state_of_health_units.xml")
                .toURI()));
        // Neither stands in an analysis, so the table has no row for them.
        String lost = "<entry>" + observation(of("Ione"), STOP + number(88306)).replaceAll("</?entryRel[^>]*>", "")
                + "</entry><entry>" + observation(of("Itwo"), number(88354)).replaceAll("</?entryRel[^>]*>", "")
                + "</entry>";
        for (String entry : List.of("6.1/tsk.xsl", "7.0/tsk.xsl"))
            for (String language : List.of("EST", "ENG")) {
                var pages = new java.util.ArrayList<Document>();
                for (String entries : List.of(SHAPES + lost, (SHAPES + lost).replace(STOP, ""))) {
                    String cda = xml.replaceFirst(
                                    "(?s)(<section><code code=\"ANA\".*?<text/>).*?</section>",
                                    "$1" + entries + "</section>")
                            .replaceFirst("(languageCode code=\")[^\"]*", "$1" + language);
                    pages.add(Jsoup.parse(CdaStylesheets.renderStrict(
                                    StrictEvidence.naming(cda.getBytes(java.nio.charset.StandardCharsets.UTF_8), entry),
                                    StrictEvidence.OPTIONS)
                            .html()));
                }
                String word = language.equals("EST") ? WORD : "stopped";
                List<String> cells = cells(pages.get(0)), before = cells(pages.get(1));
                assertEquals(before.size(), cells.size(), entry);
                int inCells = 0;
                for (int i = 0; i < cells.size(); i++)
                    if (!cells.get(i).equals(before.get(i))) {
                        // The unit stands in the next cell and goes with the number.
                        if (before.get(i).equals("g/L")) assertEquals("", cells.get(i), entry);
                        else {
                            assertTrue(before.get(i).matches("8830[1-5]"), entry + " " + before.get(i));
                            assertEquals(word, cells.get(i), entry);
                            inCells++;
                        }
                    }
                assertEquals(5, inCells, entry + " " + cells);
                for (int number = 88351; number <= 88353; number++)
                    assertTrue(cells.contains("" + number), entry + " " + number);
                assertEquals(
                        new TreeSet<>(List.of(
                                "Epanel: " + word, "Fempty: Fone: " + word, "Gnothing: " + word, "Ione: " + word)),
                        new TreeSet<>(pages.get(0).select("p").eachText().stream()
                                .filter(line -> line.endsWith(": " + word))
                                .toList()),
                        entry);
                assertEquals(
                        List.of("Itwo: " + (language.equals("EST") ? LOST : "[cannot be processed]")),
                        pages.get(0).select("p").eachText().stream()
                                .filter(line -> line.matches("I(one|two): \\[.*"))
                                .toList(),
                        entry);
            }
    }

    /**
     * The published samples keep a result in an observation of its own inside another one with its reference. A status says
     * the same on either.
     */
    @Test
    void aStatusRoundTheResultCountsLikeItsOwn() throws Exception {
        var faults = new ConcurrentSkipListSet<String>();
        var documents = new TreeMap<>(StrictAttributeResultsTest.laboratories());
        // The general page draws a table of its own.
        documents.keySet().removeIf(entry -> entry.endsWith("/main.xsl"));
        // What was denied or withdrawn first: it takes the reference with it when it stands round both.
        int withheld = 4;
        var states = List.of(
                " moodCode=\"EVN\"><statusCode code=\"nullified\"/>",
                " moodCode=\"EVN\"><statusCode code=\"cancelled\"/>",
                " moodCode=\"EVN\" negationInd=\"true\">",
                " moodCode=\"EVN\" nullFlavor=\"UNK\">",
                " moodCode=\"EVN\">" + STOP,
                " moodCode=\"EVN\"><statusCode code=\"active\"/>",
                " moodCode=\"EVN\"><statusCode code=\"new\"/>",
                " moodCode=\"INT\">");
        documents.entrySet().parallelStream().forEach(one -> {
            String entry = one.getKey();
            for (int version : new int[] {2, 5})
                for (String beside : List.of("", nested(PLAIN, PLAIN, 88351))) {
                    String where = entry + " " + version + (beside.isEmpty() ? "" : " beside a finished one") + ": ";
                    var round = new StringBuilder();
                    var own = new StringBuilder();
                    for (int i = 0; i < states.size(); i++) {
                        round.append(analysis("Aone" + i, nested(states.get(i), PLAIN, 88301 + i) + beside));
                        own.append(analysis("Aone" + i, nested(PLAIN, states.get(i), 88301 + i) + beside));
                    }
                    String outer = page(one.getValue(), round + "", entry, version)
                            .body()
                            .text();
                    String inner = page(one.getValue(), own + "", entry, version)
                            .body()
                            .text();
                    for (int i = 0; i < states.size(); i++) {
                        if (i < withheld
                                ? outer.contains("" + (88301 + i))
                                : !told(outer, i).equals(told(inner, i)))
                            faults.add(where + states.get(i) + told(outer, i) + " and " + told(inner, i));
                    }
                    // Some of the older tables cannot show two results in one cell and say so of both.
                    boolean room = beside.isEmpty() || kind(entry, version) == Kind.NEWER;
                    if (outer.contains("88305") || room && !outer.contains(WORD)) faults.add(where + "does not say it");
                }
        });
        assertEquals("", String.join("\n", faults));
        assertEquals(35, documents.size());
    }

    private static final String PLAIN = " moodCode=\"EVN\">";

    /** A result in an observation of its own, each of the two with what it says of itself. */
    private static String nested(String round, String own, int number) {
        String start = "<entryRelationship typeCode=\"COMP\"><observation classCode=\"OBS\"";
        String code = "<code " + ANA + "/>", end = "</observation></entryRelationship>";
        // The code stands right after the start tag, before the status.
        return start
                + round.replaceFirst(">", ">" + code)
                + start
                + own.replaceFirst(">", ">" + code)
                + number(number)
                + end
                + RANGE
                + end;
    }

    /** What the page says from the name of an analysis to the next one. */
    private static String told(String text, int analysis) {
        int at = text.indexOf("Aone" + analysis), next = text.indexOf("Aone", at + 1);
        return at < 0 ? "nothing" : text.substring(at, Math.min(next < at ? text.length() : next, at + 60));
    }

    /** A finished result of the same name stands in the table, and the line may not seem to speak of that one. */
    @Test
    void theLineTellsAStoppedResultFromAFinishedOne() throws Exception {
        var documents = StrictAttributeResultsTest.laboratories();
        String finished = observation(ANA, number(88351)), nothing = observation(ANA, STOP);
        String undated = analysis("Aresult", observation(of("Aone"), observation(ANA, STOP + number(88301))))
                .replace(TIME, "");
        for (String entry : documents.keySet())
            for (int version : new int[] {2, 5}) {
                if (entry.endsWith("/main.xsl") || kind(entry, version) == Kind.NEWER) continue;
                boolean byAnalysis = entry.matches("[67].*(epikriis|ambulatoorne|saatekiri).xsl")
                        && kind(entry, version) == Kind.OLDER
                        && version == 5;
                for (var one : cases(
                                // One parameter has both, or two of one name do.
                                analysis("Aresult", observation(of("Aone"), finished + nothing)),
                                "Aresult: Aone: veel üks tulemus, ",
                                analysis("Aresult", observation(of("Aone"), finished) + observation(of("Aone"), STOP)),
                                "Aresult: Aone: veel üks tulemus, ",
                                analysis("Aresult", observation(of("Aone"), finished) + observation(of("Atwo"), STOP)),
                                "Aresult: Atwo: ",
                                analysis("Aresult", observation(of("Aone"), finished))
                                        + analysis("Bother", observation(of("Aone"), STOP)),
                                "Bother: Aone: ",
                                analysis("Aresult", STOP + observation(of("Aone"), finished)),
                                "Aresult: ",
                                // The same analysis twice, once with its result and once stopped.
                                analysis("Aresult", observation(ANA, finished)) + analysis("Aresult", STOP),
                                "Aresult: veel üks tulemus, ",
                                // A panel that was stopped and done again, and one whose name only begins alike.
                                analysis("Apanel", STOP) + analysis("Apanel", observation(of("Aone"), finished)),
                                "Apanel: veel üks tulemus, ",
                                analysis("Apanel", STOP + observation(of("Atwo"), finished))
                                        + analysis("Apanel", observation(of("Aone"), finished)),
                                "Apanel: veel üks tulemus, ",
                                analysis("Apa", STOP) + analysis("Apanel", observation(of("Aone"), finished)),
                                "Apa: ",
                                // A second one that was stopped too, and a finished result of its own without a name.
                                analysis("Apanel", STOP) + analysis("Apanel", STOP + observation(of("Aone"), finished)),
                                "Apanel: ",
                                analysis("Apanel", STOP + observation("code=\"X\"", finished)),
                                "Apanel: ",
                                // A result that is only planned is no finished one.
                                analysis("Apanel", STOP)
                                        + analysis("Apanel", observation(of("Aone"), finished))
                                                .replace("moodCode=\"EVN\"", "moodCode=\"INT\""),
                                "Apanel: ",
                                analysis("Apanel", STOP)
                                        + analysis(
                                                "Apanel",
                                                "<statusCode code=\"new\"/>" + observation(of("Aone"), finished)),
                                "Apanel: ",
                                analysis("Apanel", STOP)
                                        + analysis(
                                                "Apanel",
                                                observation(
                                                        of("Aone"),
                                                        finished.replace("moodCode=\"EVN\"", "moodCode=\"INT\""))),
                                "Apanel: ",
                                analysis("Apanel", STOP)
                                        + analysis(
                                                "Apanel",
                                                observation(
                                                        of("Aone"),
                                                        finished.replace(
                                                                "<value", "<statusCode code=\"new\"/><value"))),
                                "Apanel: ",
                                // What is stopped or withdrawn too is no finished one.
                                analysis(
                                        "Aresult",
                                        observation(of("Aone"), STOP + finished) + observation(of("Aone"), STOP)),
                                "Aresult: Aone: ",
                                analysis(
                                        "Aresult",
                                        observation(
                                                        of("Aone"),
                                                        finished.replace(
                                                                "<value", "<statusCode code=\"cancelled\"/><value"))
                                                + observation(of("Aone"), STOP)),
                                "Aresult: Aone: ",
                                byAnalysis ? analysis("Aresult", observation(of("Aone"), finished)) + undated : "",
                                "Aresult: Aone: veel üks tulemus, ")
                        .entrySet()) {
                    if (one.getKey().isEmpty()) continue;
                    var page = page(documents.get(entry), one.getKey(), entry, version);
                    var lines = page.select("p").eachText().stream()
                            .filter(line -> line.endsWith(WORD))
                            .toList();
                    assertEquals(
                            List.of(one.getValue() + WORD),
                            lines,
                            entry + " " + version
                                    + one.getKey().replaceAll("<[^>]*(code|value)=\"([^\"]*)\"[^>]*>|<[^>]*>", " $2"));
                }
            }
    }

    /** The words for a status follow the document, also where the renderer writes them; its general page has none yet. */
    @Test
    void theWordsFollowTheLanguageOfTheDocument() throws Exception {
        var documents = StrictAttributeResultsTest.laboratories();
        String finished = observation(ANA, number(88351));
        String shapes = SHAPES
                + analysis("Iboth", observation(of("Ione"), finished + observation(ANA, STOP)))
                + analysis("Jay", STOP.replace("aborted", "nullified") + finished)
                + analysis("Kay", STOP.replace("aborted", "active") + observation(ANA, ""));
        String plain = shapes.replaceAll("<statusCode[^>]*>", "");
        var forms = java.util.Map.of(
                "ENG", List.of("stopped", "another result, stopped", "cancelled", "ordered"),
                " eng ", List.of("stopped", "another result, stopped", "cancelled", "ordered"),
                "RUS", List.of("прервано", "ещё один результат, прервано", "отменено", "заказано"),
                "FIN", List.of(WORD, "veel üks tulemus, " + WORD, "tühistatud", "tellitud"));
        var faults = new ConcurrentSkipListSet<String>();
        var seen = new ConcurrentSkipListSet<String>();
        documents.entrySet().parallelStream().forEach(one -> {
            String entry = one.getKey();
            if (entry.endsWith("/main.xsl")) return;
            for (int version : new int[] {2, 5}) {
                var expected = said(one.getValue(), "EST", shapes, plain, entry, version, forms.get("FIN"));
                for (int i = 0; i < 4; i++)
                    if (expected.get(i) > 0) seen.add(forms.get("FIN").get(i));
                forms.forEach((language, words) -> {
                    var said = said(one.getValue(), language, shapes, plain, entry, version, words);
                    if (!said.equals(expected)) faults.add(entry + version + language + said + expected);
                    if (language.equals("FIN")) return;
                    said = said(one.getValue(), language, shapes, plain, entry, version, forms.get("FIN"));
                    if (!said.equals(List.of(0, 0, 0, 0))) faults.add(entry + version + language + " Estonian " + said);
                });
            }
        });
        assertEquals("", String.join("\n", faults));
        assertEquals(4, seen.size(), seen + "");
    }

    /** A finished result can have the word as its own text. The page says of it what it says of one with another text. */
    @Test
    void aFinishedResultThatReadsLikeAStoppedOneIsNotLost() throws Exception {
        var documents = StrictAttributeResultsTest.laboratories();
        var faults = new ConcurrentSkipListSet<String>();
        var named = new ConcurrentSkipListSet<String>();
        documents.entrySet().parallelStream().forEach(one -> {
            String entry = one.getKey();
            if (entry.endsWith("/main.xsl")) return;
            String result = TIME + "<value xsi:type=\"ST\">abcdef</value>";
            for (int version : new int[] {2, 5})
                for (String shape : List.of(
                        // In no analysis, a level too deep, and in its row.
                        "<entry typeCode=\"COMP\"><observation classCode=\"OBS\" moodCode=\"EVN\"><code " + of("Alone")
                                + "/>" + result + "</observation></entry>",
                        analysis("Apanel", observation(of("Aone"), observation(ANA, observation(of("Adeep"), result)))),
                        analysis("Apanel", observation(of("Aone"), observation(ANA, result) + RANGE)))) {
                    String other =
                            page(one.getValue(), shape, entry, version).body().text();
                    String same = page(one.getValue(), shape.replace("abcdef", WORD), entry, version)
                            .body()
                            .text();
                    if (!same.equals(other.replace("abcdef", WORD))) faults.add(entry + version + shape);
                    if (other.contains("Alone: " + LOST)) named.add(entry);
                }
        });
        assertEquals("", String.join("\n", faults));
        assertTrue(named.size() > 20, named + "");
    }

    /** How often a page has each of these words more than it has without the statuses. */
    private static List<Integer> said(
            Document document,
            String language,
            String shapes,
            String plain,
            String entry,
            int version,
            List<String> words) {
        var copy = document.clone();
        copy.select("ClinicalDocument > languageCode").remove();
        copy.selectFirst("ClinicalDocument > effectiveTime")
                .after("<languageCode code=\"" + language + "\"></languageCode>");
        // The sentence above the text of a section has a word of its own for what was cancelled.
        String with = page(copy, shapes, entry, version).body().text();
        for (var said : StrictParts.Words.values()) with = with.replace(said.deniedHere, "");
        String page = with;
        String without = page(copy, plain, entry, version).body().text();
        return words.stream()
                .map(word -> page.split(word, -1).length - without.split(word, -1).length)
                .toList();
    }

    /** More pairs than {@code Map.of} takes. */
    private static java.util.Map<String, String> cases(String... pairs) {
        var cases = new java.util.LinkedHashMap<String, String>();
        for (int i = 0; i < pairs.length; i += 2) assertNull(cases.put(pairs[i], pairs[i + 1]), pairs[i]);
        return cases;
    }

    /** One entry for each way in which the older tables compare. */
    private static final List<String> TABLES =
            List.of("4.0/epikriis.xsl", "5.2/epikriis.xsl", "5.2/vastusSaatekirjale.xsl", "7.0/ambulatoorne.xsl");

    /** A word is not compared: not with a text, a name or a number, nor with a reference of its own. */
    @Test
    void theWordHasNoMarkAndNoRemark() throws Exception {
        var documents = StrictAttributeResultsTest.laboratories();
        String text = reference("<value xsi:type=\"ST\">negatiivne</value>"),
                words = reference("<value xsi:type=\"ST\">alla 5</value>"),
                name = reference("<value xsi:type=\"CD\" code=\"N\" displayName=\"Normis\"/>"),
                own = reference("<value xsi:type=\"IVL_PQ\"><low value=\"1\"/><high value=\"2\"/></value>");
        String written = TIME + "<value xsi:type=\"PQ\" unit=\"%\"/><value xsi:type=\"ST\">88301</value>";
        for (String entry : TABLES)
            for (String range : List.of(text, words, name, RANGE))
                for (String result : List.of(
                        number(88301), written, number(88301) + own, TIME + "<value xsi:type=\"ST\">88301</value>"))
                    for (String status : List.of("aborted", " Aborted\u200b")) {
                        String stop = STOP.replace("aborted", status);
                        var page = page(
                                documents.get(entry),
                                analysis("Aresult", observation(of("Aone"), observation(ANA, stop + result) + range)),
                                entry,
                                6);
                        String all = page.body().text(), where = entry + range + result + all;
                        assertEquals(
                                1, cells(page).stream().filter(WORD::equals).count(), where);
                        assertTrue(!all.contains("88301"), where);
                        for (String cell : page.select(
                                        "tr:containsOwn(" + WORD + "), tr:has(td:containsOwn(" + WORD + "))")
                                .eachText())
                            assertTrue(!cell.contains("(!)") && !cell.contains("[võrdlemata"), cell + where);
                    }
    }

    /** What the document withdraws or only plans, and what it stopped below that, keeps the words of rule 26. */
    @Test
    void aWithdrawnOrPlannedResultIsNotCalledStopped() throws Exception {
        var documents = StrictAttributeResultsTest.laboratories();
        String result = observation(ANA, STOP + number(88301));
        for (String entry : TABLES)
            for (String one : List.of(
                    observation(of("Aone"), result.replace("EVN", "RQO") + RANGE),
                    observation(of("Aone"), "<statusCode code=\"nullified\"/>" + result + RANGE),
                    observation(
                            of("Aone"), result.replace("<observation ", "<observation negationInd=\"true\" ") + RANGE),
                    observation(of("Aone"), result.replace(STOP, STOP + "<statusCode code=\"cancelled\"/>") + RANGE))) {
                String all = page(documents.get(entry), analysis("Aresult", one), entry, 6)
                        .body()
                        .text();
                assertTrue(all.contains(LOST) && !all.contains(WORD) && !all.contains("88301"), entry + one + all);
            }
    }

    /** In the oldest documents "ANA" has the name of its parameter in the sample; such a result stays. */
    @Test
    void aNamedResultOfAStoppedAnalysisStays() throws Exception {
        String named = observation(
                ANA,
                number(88351)
                        + "<specimen><specimenRole><specimenPlayingEntity><code " + of("Aone")
                        + "/></specimenPlayingEntity></specimenRole></specimen>" + RANGE);
        String entry = "7.0/ambulatoorne.xsl";
        for (String status : List.of("aborted", " Aborted\u200b")) {
            var page = page(
                    StrictAttributeResultsTest.laboratories().get(entry),
                    analysis("Aresult", STOP.replace("aborted", status) + named),
                    entry,
                    2);
            assertTrue(cells(page).contains("88351 g/L"), page.body().text());
            assertEquals(List.of("Aresult: " + WORD), lines(page));
        }
    }
}
