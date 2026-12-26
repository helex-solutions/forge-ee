package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.TreeSet;
import java.util.concurrent.ConcurrentSkipListSet;
import java.util.function.Consumer;
import java.util.function.Predicate;
import java.util.regex.Pattern;
import java.util.stream.IntStream;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.jsoup.nodes.TextNode;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.ValueSource;

/** An operation, an examination or an analysis that is only planned says so after its name (HTML policy rule 34). */
class StrictPlannedTest {
    private static final String WORD = " (planeeritud)";
    private static final Set<String> LABORATORY = Set.of("ANA", "MANA", "BANA");
    private static final Set<String> TO_COME =
            Set.of("DIR", "DIR_SERVICE", "REF", "BKG", "INT_SUR", "REGIME", "NURSE_SUM");
    private static final Set<String> EXAMINATIONS =
            Set.of("PROC", "RG_PROC", "PAT_PROC", "KOLO", "ENDO", "TTPROC", "RX", "PHYS", "MANTOUX");

    static List<StrictPages.Page> samples() throws Exception {
        return new StrictPages(
                        Path.of(System.getProperty("forge.cda.samples")),
                        Path.of(StrictPlannedTest.class
                                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                                .toURI()))
                .pages;
    }

    /** Some samples write every element with a prefix, by which no selector here would find it. */
    static Document parsed(byte[] cda) {
        String xml = new String(cda, StandardCharsets.UTF_8);
        return StrictMainEntriesTest.parsed(xml.replaceAll("(</?)(?:ns|n1|cda|urn):", "$1")
                .replaceAll("xmlns:(?:ns|n1|cda|urn)=", "xmlns=")
                .getBytes(StandardCharsets.UTF_8));
    }

    static Document page(Document cda) {
        return Jsoup.parse(
                CdaStylesheets.renderStrict(cda.outerHtml().getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS)
                        .html());
    }

    /** The cells, paragraphs and items of a page, each with its own words. */
    static List<String> parts(Document cda) {
        var page = page(cda);
        page.select("br").forEach(e -> e.replaceWith(new TextNode(" ")));
        return page.select("td:not(:has(td)), th, p, h4, li").stream()
                .map(e -> e.normalName().equals("li") ? e.select("> b").text() + " " + e.ownText() : e.text())
                .filter(text -> !text.isBlank())
                .toList();
    }

    static String section(Element statement) {
        for (Element round : statement.parents())
            if (round.normalName().equals("section"))
                return round.select("> code").attr("code");
        return "";
    }

    private static boolean holds(Element statement) {
        for (Element e = statement; e != null && !e.normalName().equals("section"); e = e.parent())
            if (!e.attr("nullFlavor").isBlank()
                    || Set.of("true", "1").contains(e.attr("negationInd"))
                    || e.select("> statusCode").attr("code").matches("(?i)cancelled|nullified|aborted")) return false;
        return true;
    }

    /** What the rule is for: each procedure that is not planned by nature, and the examinations that are observations. */
    private static List<Element> examinations(Document cda) {
        return cda.select("structuredBody procedure, structuredBody observation").stream()
                .filter(e -> e.closest("text") == null && holds(e))
                .filter(e -> {
                    String in = section(e);
                    return !in.equals("IMM")
                            && !in.equals("11369-6")
                            && !TO_COME.contains(in)
                            && (e.normalName().equals("procedure")
                                    || e.parent().normalName().equals("entry") && EXAMINATIONS.contains(in));
                })
                .toList();
    }

    private static void name(Element holder, String name) {
        if (holder != null && !holder.attr("displayName").isBlank()) holder.attr("displayName", name);
    }

    /**
     * Every operation, examination and analysis of every sample at once, each with a name of its own. Each name that the
     * page has is followed by the word at least once, no other name is, and nothing else on the page changes.
     */
    static Set<String> faults(String how, String word, Predicate<Element> which, Set<String> entries) throws Exception {
        var faults = new ConcurrentSkipListSet<String>();
        samples().parallelStream().forEach(sample -> {
            try {
                var done = parsed(sample.cda());
                // The words follow the language of the document; StrictStoppedStatementsTest looks at the others.
                done.select("ClinicalDocument > languageCode").attr("code", "EST");
                var all = examinations(done).stream().filter(which).toList();
                if (all.isEmpty()) return;
                int number = 0;
                for (Element e : all) {
                    String name = "Zq" + ++number + "qZ";
                    Element code = e.selectFirst("> code");
                    name(code, name);
                    if (code != null) code.select("> translation").forEach(t -> name(t, name + "t"));
                    name(e.selectFirst("> methodCode"), name + "m");
                }
                var planned = parsed(done.outerHtml().getBytes(StandardCharsets.UTF_8));
                examinations(planned).stream().filter(which).forEach(e -> {
                    if (how.equals("INT")) e.attr("moodCode", how);
                    else status(e, how);
                });
                var before = parts(done);
                var after = parts(planned);
                String page = String.join("\n", before), marked = String.join("\n", after);
                String at = sample.entry() + " " + sample.name() + " " + how + ": ";
                // These pages have words of their own beside a name: the text of the work, how often, without
                // success.
                boolean own = sample.entry().matches(".*/(hamba.*|elustamine)\\.xsl");
                for (int i = 1; i <= number; i++) {
                    if (!page.matches("(?s).*Zq" + i + "qZ.*")) continue;
                    entries.add(sample.entry());
                    if (!Pattern.compile("Zq" + i + "qZ[tm]?"
                                    + (own ? "\\b[^\n]*[( ]" + word : Pattern.quote(" (" + word + ")")))
                            .matcher(marked)
                            .find())
                        faults.add(
                                at + "no word after " + all.get(i - 1).normalName() + " in " + section(all.get(i - 1)));
                    if (!own
                            && Pattern.compile("Zq" + i + "qZ(?![tm\\d]|" + Pattern.quote(" (" + word + ")") + ")")
                                    .matcher(marked)
                                    .find()) faults.add(at + "a name without the word, " + section(all.get(i - 1)));
                }
                if (Pattern.compile("Zq\\d+qZ[^Z;\n]*" + word + "[^Z;\n]*" + word)
                        .matcher(marked)
                        .find()) faults.add(at + "the word twice");
                var rest = new ArrayList<>(before);
                after.forEach(
                        part -> rest.remove(part.replace(" (" + word + ")", "").replace(", " + word + ")", ")")));
                // Of what was stopped the page of a resuscitation has the word at the end of the item, after the facts.
                if (!rest.isEmpty() && !(own && how.equals("aborted"))) faults.add(at + "gone " + rest);
                if (!sample.entry().endsWith("main.xsl") && !own && before.size() != after.size())
                    faults.add(at + "more parts");
            } catch (Exception ex) {
                faults.add(sample.entry() + " " + sample.name() + " " + ex);
            }
        });
        return faults;
    }

    @Test
    void onEveryPageAPlannedExaminationHasTheWordAfterItsName() throws Exception {
        var entries = new ConcurrentSkipListSet<String>();
        for (String how : List.of("INT", "new")) assertEquals(Set.of(), faults(how, "planeeritud", e -> true, entries));
        // Every version of every page but these four, whose documents have no operation, examination or analysis.
        var left = new TreeSet<String>();
        samples().forEach(sample -> left.add(sample.entry()));
        left.removeAll(entries);
        left.removeIf(entry -> entry.matches(".*/(hambastaatus|immuniseerimispass|oendusepikriis|surmateatis)\\.xsl"));
        assertEquals(Set.of(), left);
        assertTrue(entries.size() > 70, entries.toString());
    }

    /** Bookings, referrals, orders, an operation to come, and what a vaccination or a medicine has of a plan. */
    @Test
    void whatIsPlannedByNatureHasNoWord() throws Exception {
        var faults = new ConcurrentSkipListSet<String>();
        var kinds = new ConcurrentSkipListSet<String>();
        samples().parallelStream()
                .filter(sample -> !sample.entry().contains("/hamba"))
                .forEach(sample -> {
                    try {
                        var cda = parsed(sample.cda());
                        var examinations = new HashSet<>(examinations(cda));
                        for (Element e : cda.select(
                                "structuredBody act, structuredBody encounter, structuredBody procedure, structuredBody observation")) {
                            String in = section(e);
                            if (examinations.contains(e)
                                    || LABORATORY.contains(in)
                                    || e.closest("text") != null
                                    || !holds(e)) continue;
                            if (in.equals("IMM") && e.parent().normalName().equals("entry")) continue;
                            if (sample.entry().endsWith("main.xsl")
                                    && !cda.select("section > code[code^=DENT]").isEmpty()) continue;
                            // The card says it of every observation: eachObservationOfTheAmbulanceCardSaysIt.
                            if (sample.entry().endsWith("elustamine.xsl")
                                    && e.normalName().equals("observation")) continue;
                            e.attr("moodCode", "INT");
                            kinds.add(in);
                        }
                        // Some of these names stand in no cell.
                        if (page(cda).text().contains("(planeeritud)"))
                            faults.add(sample.entry() + " " + sample.name());
                    } catch (Exception ex) {
                        faults.add(sample.entry() + " " + sample.name() + " " + ex);
                    }
                });
        assertEquals(Set.of(), faults);
        assertTrue(
                kinds.containsAll(List.of("DIR", "DIR_SERVICE", "INT_SUR", "IMM", "DRUGSCH", "NURSE_SUM", "REGIME")),
                kinds.toString());
    }

    /** The same where no sample has the case: a plan within a vaccination, and what an ambulance card orders. */
    @Test
    void aPlanWithinAVaccinationOrAnOrderHasNoWord() throws Exception {
        var cda = sample("9.0/main.xsl", "SUR");
        Element surgery = first(cda, "SUR");
        surgery.attr("moodCode", "INT")
                .selectFirst("> code")
                .attr("displayName", "Ztegevus")
                .select("> originalText")
                .remove();
        assertTrue(String.join("\n", parts(cda)).contains("Ztegevus" + WORD));
        Element vaccination = sample("9.0/immuniseerimispass.xsl", "IMM").selectFirst("section:has(> code[code=IMM])");
        vaccination
                .selectFirst("procedure")
                .append("<entryRelationship typeCode=\"COMP\">" + surgery.outerHtml() + "</entryRelationship>");
        surgery.closest("section").replaceWith(vaccination);
        String page = String.join("\n", parts(cda));
        assertTrue(page.contains("Ztegevus") && !page.contains(WORD), page);

        for (String section : List.of("AMBULANCEPROC", "DIR")) {
            var card = sample("9.0/elustamine.xsl", "AMBULANCEPROC");
            Element procedure = first(card, "AMBULANCEPROC");
            procedure.attr("moodCode", "INT").selectFirst("> code").attr("displayName", "Ztegevus");
            procedure.closest("section").selectFirst("> code").attr("code", section);
            page = String.join("\n", parts(card));
            assertTrue(page.contains("Ztegevus"), page);
            assertEquals(!section.equals("DIR"), page.contains("Ztegevus" + WORD), page);
        }
    }

    static void status(Element statement, String status) {
        statement.select("> statusCode").remove();
        var code = new Element("statusCode").attr("code", status);
        if (statement.selectFirst("> code") == null) statement.prependChild(code);
        else statement.selectFirst("> code").after(code);
    }

    private static Document sample(String name) throws Exception {
        for (var sample : samples()) if (sample.name().equals(name)) return parsed(sample.cda());
        throw new AssertionError(name);
    }

    static Document sample(String entry, String section) throws Exception {
        for (var sample : samples())
            if (sample.entry().equals(entry)) {
                var cda = parsed(sample.cda());
                if (first(cda, section) != null) return cda;
            }
        throw new AssertionError(entry + " " + section);
    }

    static Element first(Document cda, String section) {
        return examinationsOf(cda, section).stream().findFirst().orElse(null);
    }

    static List<Element> examinationsOf(Document cda, String section) {
        return cda.select("section:has(> code[code=" + section + "]) > entry > *").stream()
                .filter(StrictPlannedTest::holds)
                .toList();
    }

    static String surgery(String entry, Consumer<Element> change) throws Exception {
        var cda = sample(entry, "SUR");
        Element surgery = first(cda, "SUR");
        surgery.selectFirst("> code")
                .attr("displayName", "Zoperatsioon")
                .select("> originalText")
                .remove();
        change.accept(surgery);
        return String.join("\n", parts(cda));
    }

    /** The mark as systems may write it; without a mood, and with the usual one, an operation was done. */
    @ParameterizedTest
    @CsvSource(
            ignoreLeadingAndTrailingWhitespace = false,
            value = {
                "INT,completed,true", "RQO,completed,true", "PRP,active,true", "int,completed,true",
                        " INT ,completed,true",
                "XYZ,completed,true", "EVN,new,true", "EVN, New\u200b,true", "INT,new,true", "EVN,completed,false",
                "EVN,active,false", "evn,completed,false", "Evn,completed,false", " EVN ,completed,false",
                        "'',completed,false",
                // The spaces and the invisible characters in it count as little as those in a status.
                "EVN\u200b,completed,false", "EVN\u00a0,completed,false", "\u200bINT,completed,true"
            })
    void theMoodAndTheStatusSayIt(String mood, String status, boolean planned) throws Exception {
        for (String entry : List.of("9.0/main.xsl", "8.1/epikriis.xsl", "8.1/tsk.xsl")) {
            String page = surgery(entry, e -> {
                if (mood.isEmpty()) e.removeAttr("moodCode");
                else e.attr("moodCode", mood);
                status(e, status);
            });
            assertTrue(page.contains("Zoperatsioon"), entry);
            assertEquals(planned, page.contains("Zoperatsioon" + WORD), entry + " " + mood + " " + status);
            assertFalse(page.contains(WORD + WORD), entry);
        }
    }

    /** What was planned and then cancelled or stopped does not hold at all, so the words stand and not the name. */
    @ParameterizedTest
    @ValueSource(strings = {"cancelled", "nullified", "aborted"})
    void aPlanThatWasWithdrawnHasTheWords(String status) throws Exception {
        String page = surgery("8.1/epikriis.xsl", e -> {
            e.attr("moodCode", "INT");
            status(e, status);
        });
        assertFalse(page.contains("Zoperatsioon") || page.contains("planeeritud"), page);
        assertTrue(page.contains("[ei saa töödelda]"), page);
    }

    /** The original text stands beside the name only where it differs, so the word may not make a difference. */
    @Test
    void theOriginalTextIsNotToldApartByTheWord() throws Exception {
        for (String own : List.of("Zuuring", " zuuring\n", "Muu tekst"))
            for (String entry : List.of("8.1/epikriis.xsl", "7.0/vastusSaatekirjale.xsl")) {
                String page = colonoscopy(entry, "INT", own);
                assertTrue(page.contains("Zuuring" + WORD), page);
                assertEquals(colonoscopy(entry, "EVN", own), page.replace(WORD, ""), entry + own);
            }
        // The general page also has both only when they differ.
        for (String own : List.of("Zoperatsioon", " zoperatsioon\n")) {
            String page = surgery(
                    "9.0/main.xsl",
                    e -> e.attr("moodCode", "INT")
                            .selectFirst("> code")
                            .prependElement("originalText")
                            .text(own));
            assertEquals(1, page.toLowerCase(Locale.ROOT).split("zoperatsioon").length - 1, page);
            assertTrue(page.contains("Zoperatsioon" + WORD), page);
        }
    }

    /** One without a name: the general page has its original text, another page the word alone. */
    @Test
    void anExaminationWithoutANameHasTheWord() throws Exception {
        for (String entry : List.of("9.0/main.xsl", "8.1/epikriis.xsl"))
            for (String own : List.of("", "Vaid tekst")) {
                String page = surgery(entry, e -> {
                    e.attr("moodCode", "INT").selectFirst("> code").removeAttr("displayName");
                    if (!own.isEmpty())
                        e.selectFirst("> code").prependElement("originalText").text(own);
                });
                assertTrue(page.contains("(planeeritud)"), entry + " " + page);
                if (entry.endsWith("main.xsl") && !own.isEmpty())
                    assertTrue(page.contains(own + WORD) && !page.contains("(planeeritud): "), page);
            }
    }

    private static String colonoscopy(String entry, String mood, String own) throws Exception {
        var cda = sample(entry, "KOLO");
        for (Element e : examinationsOf(cda, "KOLO")) {
            e.attr("moodCode", mood).select("> code > originalText").remove();
            e.selectFirst("> code")
                    .attr("displayName", "Zuuring")
                    .prependElement("originalText")
                    .text(own);
        }
        return String.join("\n", parts(cda));
    }

    /** A finished and a planned analysis of one code: each has its own line, and the finished one stays as it is. */
    @Test
    void aFinishedAnalysisBesideAPlannedOneIsNotPlanned() throws Exception {
        int seen = 0;
        for (String entry : List.of(
                "3.0/main.xsl",
                "6.0/main.xsl",
                "9.0/main.xsl",
                "5.1/epikriis.xsl",
                "8.1/epikriis.xsl",
                "8.1/tsk.xsl",
                "9.0/tsk_t.xsl",
                "7.0/vastusSaatekirjale.xsl",
                "9.0/vastusSaatekirjale.xsl",
                "9.0/paevaravi.xsl")) {
            var cda = sample(entry, "ANA");
            Element done = first(cda, "ANA");
            done.selectFirst("> code")
                    .attr("displayName", "Zanalüüs")
                    .select("> originalText")
                    .remove();
            Element entryOf = done.parent();
            Element copy = entryOf.clone();
            copy.selectFirst("> *").attr("moodCode", "INT");
            entryOf.after(copy);
            String page = String.join("\n", parts(cda));
            assertTrue(page.contains("Zanalüüs" + WORD), entry + " " + page);
            assertTrue(
                    Pattern.compile("Zanalüüs(?!" + Pattern.quote(WORD) + ")")
                            .matcher(page)
                            .find(),
                    entry + " " + page);
            seen++;
        }
        assertEquals(10, seen);
    }

    /** A result has no name of its own, so its analysis has the word, and in the oldest documents its parameter. */
    @ParameterizedTest
    @ValueSource(strings = {"3.0/main.xsl", "9.0/main.xsl", "5.1/epikriis.xsl", "8.1/epikriis.xsl", "9.0/tsk_t.xsl"})
    void aPlannedResultMarksTheNameAboveIt(String entry) throws Exception {
        var cda = sample(entry, "ANA");
        Element result = first(cda, "ANA")
                .select("observation:not(:has(observation)):has(> value)")
                .first();
        result.attr("moodCode", "INT");
        String page = String.join("\n", parts(cda));
        assertTrue(page.contains(WORD), entry + " " + page);
        result.attr("moodCode", "EVN");
        assertEquals(page.replace(WORD, ""), String.join("\n", parts(cda)), entry);
        // A planned result that was cancelled says nothing about its analysis, which was done.
        result.attr("moodCode", "INT");
        status(result, "cancelled");
        assertFalse(String.join("\n", parts(cda)).contains(WORD), entry);
    }

    /** Its parameter was stopped and the result itself only ordered: both are said, and no number stands there. */
    @ParameterizedTest
    @ValueSource(strings = {"5.1/main.xsl", "5.1/epikriis.xsl", "7.0/epikriis.xsl"})
    void aPlannedResultOfAStoppedParameterHasNoNumber(String entry) throws Exception {
        var cda = sample(entry, "ANA");
        Element result = cda.selectFirst(
                "section:has(> code[code=ANA]) observation:has(> code[displayName]) > entryRelationship > observation:has(> value)");
        Element parameter = result.parent().parent();
        result.select("> value").forEach(e -> {
            if (e.hasAttr("value")) e.attr("value", "98765");
            else e.text("98765");
        });
        assertTrue(String.join("\n", parts(cda)).contains("98765"), entry);
        result.attr("moodCode", "RQO").select("> statusCode").remove();
        status(parameter, "aborted");
        String page = String.join("\n", parts(cda));
        assertTrue(page.contains(WORD) && page.contains("katkestatud"), entry + " " + page);
        assertFalse(page.contains("98765"), entry + " " + page);
    }

    /** In the oldest documents the name of the parameter stands with its sample. */
    @Test
    void aPlannedResultMarksTheNameWithItsSample() throws Exception {
        int seen = 0;
        for (var sample : samples()) {
            var cda = parsed(sample.cda());
            for (Element code : cda.select("observation > specimen specimenPlayingEntity > code[displayName]")) {
                Element result = code.closest("observation");
                if (!LABORATORY.contains(section(result)) || !holds(result)) continue;
                code.attr("displayName", "Zproov");
                result.attr("moodCode", "INT");
                String page = String.join("\n", parts(cda));
                if (!page.contains("Zproov")) break;
                assertTrue(page.contains("Zproov" + WORD), sample.name() + " " + page);
                seen++;
                break;
            }
        }
        assertTrue(seen > 0);
    }

    /** The dental pages have the word themselves, and the general page has it once. */
    @Test
    void theWordStandsOnce() throws Exception {
        for (var sample : samples()) {
            var cda = parsed(sample.cda());
            Element work = cda.selectFirst("section:has(> code[code=DENTDISE]) procedure");
            if (work == null) continue;
            work.attr("moodCode", "INT")
                    .selectFirst("> code")
                    .attr("displayName", "Ztöö")
                    .select("> originalText")
                    .remove();
            for (String entry : List.of(sample.entry(), "9.0/main.xsl")) {
                String page = String.join(
                        "\n",
                        parts(parsed(StrictEvidence.naming(cda.outerHtml().getBytes(StandardCharsets.UTF_8), entry))));
                assertTrue(page.contains("Ztöö" + WORD), entry + " " + page);
                assertFalse(
                        page.contains(WORD + WORD) || page.matches("(?s).*Ztöö(?! \\(planeeritud\\)).*"),
                        entry + " " + page);
            }
            return;
        }
    }

    private static final String CARD = "structuredBody section:has(> code:not([code=DIR]):not([code=REF])) observation";

    /**
     * On the ambulance card each observation says it, on the page or in the list after it. Without that a way of transport
     * that was only planned reads as the one that was used.
     */
    @ParameterizedTest
    @CsvSource({"INT, (planeeritud)", "new, (planeeritud)", "aborted, katkestatud"})
    void eachObservationOfTheAmbulanceCardSaysIt(String how, String word) throws Exception {
        for (String entry : List.of("6.1/elustamine.xsl", "9.0/elustamine.xsl")) {
            Document sample = sample(entry, "AMBULANCEPROC");
            String published = page(sample).text();
            assertFalse(published.contains("planeeritud") || published.contains("katkestatud"), entry);
            int number = sample.select(CARD).size();
            assertTrue(number > 80, entry + " " + number);
            var wrong = new ConcurrentSkipListSet<String>();
            IntStream.range(0, number).parallel().forEach(i -> {
                try {
                    Document cda = sample.clone();
                    Element observation = cda.select(CARD).get(i);
                    if (!holds(observation)) return;
                    if (how.equals("INT")) observation.attr("moodCode", how);
                    else status(observation, how);
                    String text = page(cda).text();
                    int times = text.split(Pattern.quote(word), -1).length - 1;
                    // The advice to a patient who stays at home is a request in every document.
                    boolean advice = observation
                            .select("> interpretationCode")
                            .attr("code")
                            .equals("21.1");
                    if (advice ? times > 0 && !how.equals("aborted") : times < 1)
                        wrong.add(times + " " + section(observation) + " "
                                + observation
                                        .select("> interpretationCode, > code")
                                        .eachAttr("displayName"));
                } catch (Exception failure) {
                    wrong.add(failure.toString());
                }
            });
            assertEquals("", String.join("\n", wrong), entry);
        }
    }

    /** The word stands beside the way of transport that it is about. A plan that was then stopped is withheld (rule 32). */
    @Test
    void aPlannedWayOfTransportHasTheWordBesideIt() throws Exception {
        Document cda = sample("9.0/elustamine.xsl", "AMBULANCEPROC");
        Element way = cda.selectFirst("section:has(> code[code=TRANSP]) observation:has(> interpretationCode)");
        String name = way.selectFirst("> interpretationCode").attr("displayName");
        way.attr("moodCode", "INT");
        assertTrue(page(cda).text().contains(name + " (planeeritud): "));
        status(way, "aborted");
        assertTrue(
                page(cda).text().contains(name + ": [ei saa töödelda]"),
                page(cda).text());
    }
}
