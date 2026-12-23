package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.TreeMap;
import java.util.TreeSet;
import java.util.concurrent.ConcurrentSkipListSet;
import java.util.function.Consumer;
import java.util.stream.IntStream;
import java.util.stream.Stream;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.jsoup.parser.Parser;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

/**
 * HTML policy rule 31, for the birth summaries and the referral answers 8.0 to 9.0: what the document denies, cancels or
 * does not say never reads as a fact, and a lab result the page loses is named.
 */
class StrictWithheldTest {
    private static final String WORDS = "[ei saa töödelda]";
    private static final String REST = "Dokumendi ülejäänud andmed";
    private static final String STATEMENTS =
            "structuredBody observation, structuredBody procedure, structuredBody act, structuredBody substanceAdministration,"
                    + " structuredBody supply, structuredBody encounter, structuredBody organizer";
    private static final String COLONOSCOPY = "section:has(> code[code=KOLO]) > entry > procedure";

    private static final List<String> BIRTHS = List.of("8.1/synniepikriis.xsl", "9.0/synniepikriis.xsl");
    private static final List<String> ANSWERS =
            List.of("8.0/vastusSaatekirjale.xsl", "8.1/vastusSaatekirjale.xsl", "9.0/vastusSaatekirjale.xsl");

    static Stream<String> births() {
        return BIRTHS.stream();
    }

    static Stream<String> answers() {
        return ANSWERS.stream();
    }

    private static Document parsed(byte[] cda) {
        var document = Jsoup.parse(new String(cda, StandardCharsets.UTF_8), "", Parser.xmlParser());
        document.outputSettings().prettyPrint(false);
        return document;
    }

    private static Document strict(Document cda) throws Exception {
        return Jsoup.parse(
                CdaStylesheets.renderStrict(cda.outerHtml().getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS)
                        .html());
    }

    private static List<StrictPages.Page> pages() throws Exception {
        Path root = Path.of(StrictWithheldTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
        return new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root)
                .pages.stream()
                        .filter(p -> BIRTHS.contains(p.entry()) || ANSWERS.contains(p.entry()))
                        .toList();
    }

    /** The first document of the entry with such an element, and the element. */
    private static Element first(String entry, String selector) throws Exception {
        for (var page : pages()) {
            if (!page.entry().equals(entry)) continue;
            Element found = parsed(page.cda()).selectFirst(selector);
            if (found != null) return found;
        }
        throw new AssertionError(entry + " has no " + selector);
    }

    /** The same with the document of another version. */
    private static Document changed(String entry, int version, String selector, Consumer<Element> change)
            throws Exception {
        Element element = first(entry, selector);
        change.accept(element);
        return strict(parsed(StrictVisitsAndAnswersTest.versioned(element.ownerDocument(), entry, version)));
    }

    private static Document changed(String entry, String selector, Consumer<Element> change) throws Exception {
        Element element = first(entry, selector);
        Document document = element.ownerDocument();
        change.accept(element);
        return strict(document);
    }

    /** The items after the page. */
    private static List<String> rest(Document page) {
        return page.select("h3:containsOwn(" + REST + ") ~ ul > li").eachText();
    }

    /** The entries after the page that are not shown. */
    private static List<String> words(Document page) {
        return rest(page).stream().filter(item -> item.contains(WORDS)).toList();
    }

    private static boolean ownMark(Element e) {
        return e.closest("section").selectFirst("> code").attr("code").equals("KOLO")
                && e.parent().normalName().equals("entryrelationship")
                && (e.normalName().equals("act") || e.selectFirst("> code[code=REACH_CECUM]") != null);
    }

    /** The page itself says why this colonoscopy was not done. */
    private static boolean explained(Element e) {
        return e.normalName().equals("procedure")
                && e.selectFirst("> entryRelationship > observation > code[code=416237000]") != null;
    }

    /** Names, texts and numbers below the entry, each made one that nothing else has. */
    private static void sign(Element statement) {
        for (Element e : statement.getAllElements()) {
            if (e.normalName().matches("value|originaltext|text|name|lotnumbertext|dosequantity|methodcode")) {
                if (e.hasAttr("displayName")) e.attr("displayName", "Qq7 " + e.attr("displayName"));
                if (e.hasAttr("value")) e.attr("value", "7497");
                if (e.childrenSize() == 0 && !e.text().isBlank()) e.text("Qq7 " + e.text());
            }
        }
    }

    /** Every entry of every document, denied and then cancelled: nothing of it is on the page but its name. */
    @Test
    void noDeniedOrCancelledEntryReadsAsAFact() throws Exception {
        var wrong = new ConcurrentSkipListSet<String>();
        var seen = new java.util.concurrent.atomic.AtomicInteger();
        for (var page : pages()) {
            int count = parsed(page.cda()).select(STATEMENTS).size();
            IntStream.range(0, count).parallel().forEach(i -> {
                for (String how :
                        List.of("denied", "denied as 1", "denied relation", "unclear", "unknown", "cancelled")) {
                    try {
                        Document cda = parsed(page.cda());
                        Element e = cda.select(STATEMENTS).get(i);
                        if (ownMark(e) || explained(e)) continue;
                        String section =
                                e.closest("section").selectFirst("> code").attr("code");
                        boolean old = page.document().toString().endsWith("birth_old.xml");
                        // The lab module marks a cancelled result itself.
                        if (how.equals("cancelled") && section.matches("[MB]?ANA") && !old) continue;
                        sign(e);
                        switch (how) {
                            case "denied" -> e.attr("negationInd", "true");
                            case "denied as 1" -> e.attr("negationInd", "1");
                            case "unclear" -> e.attr("negationInd", "ehk");
                            case "unknown" -> e.attr("nullFlavor", "UNK");
                            case "denied relation" -> {
                                if (!e.parent().normalName().matches("entry|entryrelationship|component")) continue;
                                e.parent().attr("negationInd", "true");
                            }
                            default -> {
                                e.select("> statusCode").remove();
                                e.appendElement("statusCode").attr("code", "cancelled");
                            }
                        }
                        seen.incrementAndGet();
                        Document strict = strict(cda);
                        String where = page.entry() + " " + page.name() + " " + section + " " + e.normalName() + " " + i
                                + " " + how;
                        if (strict.text().contains("Qq7") || strict.text().contains("7497")) wrong.add(where);
                        if (rest(strict).stream().noneMatch(item -> item.contains(WORDS)))
                            wrong.add(where + ": no words");
                    } catch (Exception failure) {
                        wrong.add(page.entry() + " " + i + " " + how + " " + failure);
                    }
                }
            });
        }
        assertTrue(seen.get() > 1000, "entries: " + seen);
        assertEquals("", String.join("\n", wrong));
    }

    /** What the published documents deny and cancel is all that stands after their pages; most have nothing there. */
    @Test
    void anOrdinaryDocumentIsDrawnAsItIs() throws Exception {
        var after = new TreeSet<String>();
        for (var page : pages()) {
            for (String item : rest(strict(parsed(page.cda())))) after.add(page.name() + " " + item);
        }
        // An old answer: one analysis is nullified, which its table does not say, and the table does not read the
        // others.
        assertEquals(
                java.util.Set.of(),
                after.stream()
                        .filter(item -> !item.matches("[89]\\.[01]-vastusSaatekirjale__synthetic_answer_pathology .*"))
                        .collect(java.util.stream.Collectors.toSet()));
        for (String entry : ANSWERS)
            assertTrue(after.contains(
                    entry.substring(0, 3) + "-vastusSaatekirjale__synthetic_answer_pathology Kaalium: " + WORDS));
    }

    @ParameterizedTest
    @MethodSource("births")
    void aVaccinationThatWasNotGivenIsNotShownAsGiven(String entry) throws Exception {
        String selector = "section:has(> code[code=IMM]) > entry > procedure";
        String lot = first(entry, selector).selectFirst("lotNumberText").text(),
                name = first(entry, selector).selectFirst("> code").attr("displayName");
        assertFalse(lot.isBlank() || name.isBlank());
        for (int version : new int[] {6, 8})
            assertTrue(changed(entry, version, selector, e -> {}).text().contains(lot));
        for (int version : new int[] {6, 8})
            for (String given : List.of("active", "completed", "normal"))
                assertTrue(
                        changed(entry, version, selector, e -> status(e, given))
                                .text()
                                .contains(lot),
                        given);
        var ways = new TreeMap<String, Consumer<Element>>();
        for (String mood : List.of("INT", "RQO", "PRMS")) ways.put(mood, e -> e.attr("moodCode", mood));
        for (String status : List.of("aborted", "held", "suspended", "new", "cancelled", "nullified", "CANCELLED"))
            ways.put(status, e -> status(e, status));
        ways.put("denied", e -> e.attr("negationInd", "true"));
        ways.put("unknown", e -> e.attr("nullFlavor", "UNK"));
        ways.put("denied entry", e -> e.parent().attr("negationInd", "true"));
        ways.put("planned dose", e -> e.selectFirst("substanceAdministration").attr("moodCode", "INT"));
        ways.put("unknown dose", e -> e.selectFirst("substanceAdministration").attr("nullFlavor", "UNK"));
        ways.put("denied dose", e -> e.selectFirst("substanceAdministration").attr("negationInd", "true"));
        ways.put("cancelled dose", e -> status(e.selectFirst("substanceAdministration"), "cancelled"));
        ways.put(
                "denied relation",
                e -> e.selectFirst("substanceAdministration").parent().attr("negationInd", "true"));
        for (int version : new int[] {6, 8})
            for (var way : ways.entrySet()) {
                Document page = changed(entry, version, selector, e -> {
                    way.getValue().accept(e);
                    e.select("> effectiveTime").attr("value", "20200403");
                    e.append("<entryRelationship typeCode=\"RSON\"><observation classCode=\"OBS\" moodCode=\"EVN\">"
                            + "<value code=\"X\" displayName=\"vanem keeldus\"/></observation></entryRelationship>");
                });
                assertFalse(page.text().contains(lot), way.getKey());
                assertEquals(
                        List.of(name + " 03.04.2020: " + WORDS + "; vanem keeldus"),
                        rest(page).stream()
                                .filter(x -> x.contains("03.04.2020"))
                                .toList(),
                        way.getKey());
            }
    }

    private static void status(Element e, String code) {
        e.select("> statusCode").remove();
        e.appendElement("statusCode").attr("code", code);
    }

    /** Of several doses only the one that was not given is withheld, by its own name, and the others stay. */
    @ParameterizedTest
    @MethodSource("births")
    void ofSeveralDosesOnlyTheOneNotGivenIsWithheld(String entry) throws Exception {
        String selector =
                "section:has(> code[code=IMM]) > entry > procedure > entryRelationship:has(> substanceAdministration)";
        var ways = new TreeMap<String, Consumer<Element>>();
        ways.put("none", dose -> {});
        ways.put("denied", dose -> dose.attr("negationInd", "true"));
        ways.put("planned", dose -> dose.attr("moodCode", "INT"));
        ways.put("held", dose -> status(dose, "held"));
        ways.put("unknown", dose -> dose.attr("nullFlavor", "UNK"));
        for (int version : new int[] {6, 8})
            for (boolean first : new boolean[] {true, false})
                for (var way : ways.entrySet()) {
                    Document page = changed(entry, version, selector, one -> {
                        Element other = one.clone();
                        one.after(other);
                        for (Element dose : List.of(one, other)) {
                            dose.select("substanceAdministration > code").remove();
                            dose.select("manufacturedMaterial > name").remove();
                            dose.selectFirst("manufacturedMaterial")
                                    .prependElement("name")
                                    .text("Vaktsiin 7");
                        }
                        one.selectFirst("lotNumberText").text("PARTII1");
                        other.selectFirst("lotNumberText").text("PARTII2");
                        way.getValue().accept((first ? one : other).selectFirst("substanceAdministration"));
                    });
                    String where = version + " " + first + " " + way.getKey(), text = page.text();
                    if (way.getKey().equals("none")) {
                        // The later page has the first dose alone, so the other one is named.
                        assertEquals(version < 7 ? 0 : 1, words(page).size(), where + words(page));
                        assertTrue(text.contains("PARTII1") && text.contains("PARTII2") == version < 7, where);
                        continue;
                    }
                    assertEquals(1, words(page).size(), where + words(page));
                    assertEquals("Vaktsiin 7: " + WORDS, words(page).getFirst(), where);
                    assertFalse(text.contains(first ? "PARTII1" : "PARTII2"), where);
                    assertEquals(2, text.split(first ? "PARTII2" : "PARTII1", -1).length, where + text);
                }
    }

    /** NA and NI also stand on entries without a value, whose text the page shows. */
    @ParameterizedTest
    @MethodSource("births")
    void anEntryWithoutAValueMayGiveNoInformation(String entry) throws Exception {
        String selector = "section:has(> code[code=BIRTH]) observation:has(> value)";
        for (String reason : List.of("NA", "NI", "UNK", "ASKU"))
            for (boolean value : new boolean[] {true, false}) {
                Document page = changed(entry, selector, e -> {
                    e.attr("nullFlavor", reason);
                    if (!value) e.select("> value").remove();
                });
                assertEquals(
                        value || !reason.startsWith("N") ? 1 : 0,
                        words(page).size(),
                        reason + " " + value + words(page));
            }
    }

    /** That the vaccinations have ended is written as planned and denied; without the no it says the contrary. */
    @ParameterizedTest
    @MethodSource("births")
    void theEndOfTheVaccinationsStays(String entry) throws Exception {
        String selector = "section:has(> code[code=IMM]) > entry > procedure > entryRelationship > procedure";
        for (String mark : List.of("true", "1", "false")) {
            Document page = changed(entry, 8, selector, e -> {
                e.select("> *").remove();
                e.attr("moodCode", "INT").attr("negationInd", mark);
                e.append(
                        "<code code=\"171258008\" displayName=\"Immuniseerimine lõpetatud\"/><text>lõpetatud 7</text>");
            });
            assertEquals(mark.equals("false") ? 1 : 0, words(page).size(), mark);
        }
    }

    /** The page finds the next vaccination by its place: it must not take the place of a denied one. */
    @ParameterizedTest
    @MethodSource("births")
    void thePartsOfAVaccinationKeepTheirPlace(String entry) throws Exception {
        String selector = "section:has(> code[code=IMM]) > entry > procedure > entryRelationship > procedure";
        Document page = changed(entry, 8, selector, next -> {
            next.select("> text").remove();
            next.select("> effectiveTime").attr("value", "20310203");
        });
        assertTrue(page.text().contains("03.02.2031"));
        Document denied = changed(entry, 8, selector, next -> {
            next.select("> effectiveTime").attr("value", "20310203");
            next.attr("negationInd", "true");
        });
        assertFalse(denied.text().contains("03.02.2031"));
        String lot = first(entry, selector)
                .closest("entry")
                .selectFirst("lotNumberText")
                .text();
        assertTrue(denied.text().contains(lot));
        assertEquals(1, words(denied).size());
    }

    /** The page writes "jah" unless the document denies that the caecum was reached, also when it says nothing of it. */
    @ParameterizedTest
    @MethodSource("colonoscopies")
    void whetherTheCaecumWasReachedIsNeverInvented(String entry) throws Exception {
        var answers = new TreeMap<String, Consumer<Element>>();
        answers.put("ei true", e -> e.attr("negationInd", "true"));
        answers.put("ei 1", e -> e.attr("negationInd", "1"));
        answers.put("jah false", e -> e.attr("negationInd", "false"));
        answers.put("jah 0", e -> e.attr("negationInd", "0"));
        answers.put("jah none", e -> e.removeAttr("negationInd"));
        answers.put(WORDS + " missing", e -> e.parent().remove());
        answers.put(WORDS + " unknown", e -> e.removeAttr("negationInd").attr("nullFlavor", "UNK"));
        answers.put(WORDS + " unclear", e -> e.attr("negationInd", ""));
        answers.put(WORDS + " cancelled", e -> status(e.attr("negationInd", "false"), "cancelled"));
        answers.put(WORDS + " two", e -> {
            Element other = e.parent().clone();
            e.attr("negationInd", "true");
            other.selectFirst("observation").attr("negationInd", "false");
            e.parent().after(other);
        });
        for (boolean minutes : new boolean[] {true, false})
            for (var answer : answers.entrySet()) {
                Document page = changed(entry, COLONOSCOPY + " observation:has(> code[code=REACH_CECUM])", e -> {
                    Element time = e.parent().parent().selectFirst("observation:has(> code[code=REM_OF_COLO])");
                    if (minutes) time.selectFirst("> value").attr("value", "9");
                    else time.parent().remove();
                    answer.getValue().accept(e);
                });
                Element table = page.selectFirst("table:has(th:containsOwn(Umbsoolde jõudmine))");
                int column = table.select("thead th").eachText().indexOf("Umbsoolde jõudmine");
                var row = table.select("> tbody > tr").first().select("> td");
                assertEquals(
                        answer.getKey().replaceAll(" [a-z0-9]+$", ""),
                        row.get(column).text(),
                        answer.getKey());
                assertEquals(minutes ? "9" : "", row.get(column + 1).text(), answer.getKey());
            }
    }

    static Stream<String> colonoscopies() throws Exception {
        var entries = new TreeSet<String>();
        for (var page : pages())
            if (parsed(page.cda()).selectFirst(COLONOSCOPY + " observation:has(> code[code=REACH_CECUM])") != null)
                entries.add(page.entry());
        assertEquals(new TreeSet<>(ANSWERS), entries);
        return entries.stream();
    }

    /** The page finds the shape, the size and the removal of a further finding by their place. */
    @ParameterizedTest
    @MethodSource("colonoscopies")
    void thePartsOfAFindingKeepTheirPlace(String entry) throws Exception {
        String finding = COLONOSCOPY
                + " > entryRelationship > observation > entryRelationship[typeCode=COMP]:has(> observation > entryRelationship)";
        for (int denied = 0; denied < 4; denied++) {
            int which = denied;
            Document page = changed(entry, finding, first -> {
                Element second = first.clone();
                first.after(second);
                var parts = second.select("> observation > entryRelationship");
                assertEquals(3, parts.size());
                parts.get(0).selectFirst("value").attr("displayName", "kuju 7");
                parts.get(1).selectFirst("value").attr("value", "7497");
                parts.get(2).selectFirst("methodCode").attr("displayName", "viis 7");
                second.selectFirst("> observation > value").attr("displayName", "hinnang 7");
                if (which < 3) parts.get(which).child(0).attr("negationInd", "true");
            });
            var expected = new ArrayList<>(List.of("7497", "kuju 7", "hinnang 7", "viis 7"));
            if (denied < 3) expected.set(new int[] {1, 0, 3}[denied], "");
            assertEquals(
                    expected,
                    page.selectFirst("tr:has(> td:containsOwn(hinnang 7))").select("> td").stream()
                            .map(Element::text)
                            .toList());
            assertEquals(denied < 3 ? 1 : 0, words(page).size());
        }
    }

    /** An examination that was not done, of which the page itself gives the reason, stays. */
    @ParameterizedTest
    @MethodSource("colonoscopies")
    void theReasonWhyAColonoscopyWasNotDoneIsShown(String entry) throws Exception {
        for (boolean denied : new boolean[] {false, true}) {
            Document page = changed(entry, COLONOSCOPY, e -> {
                e.select("> entryRelationship").remove();
                if (denied) e.attr("negationInd", "true");
                else status(e, "cancelled");
                e.append("<entryRelationship typeCode=\"RSON\"><observation classCode=\"OBS\" moodCode=\"EVN\">"
                        + "<code code=\"416237000\"/><value code=\"X\" displayName=\"patsient loobus\"/></observation>"
                        + "</entryRelationship>");
            });
            assertTrue(page.select("td").eachText().contains("patsient loobus"));
            assertEquals(List.of(), words(page));
        }
    }

    @ParameterizedTest
    @MethodSource("colonoscopies")
    void aDeniedPartOfADeniedEntryIsNotNamedAgain(String entry) throws Exception {
        Document page = changed(entry, COLONOSCOPY, e -> {
            e.attr("negationInd", "true");
            e.select("observation").attr("negationInd", "true");
        });
        assertEquals(1, words(page).size());
    }

    /** An order that was stopped was never done; an examination that was stopped was done in part. */
    @ParameterizedTest
    @MethodSource("colonoscopies")
    void aStoppedOrderIsWithheldAndAStoppedExaminationIsNot(String entry) throws Exception {
        for (String mood : List.of("EVN", "INT", "RQO", "APT"))
            for (String status : List.of("aborted", "held"))
                assertEquals(
                        mood.equals("EVN") ? 0 : 1,
                        words(changed(entry, COLONOSCOPY, e -> status(e.attr("moodCode", mood), status)))
                                .size(),
                        mood + " " + status);
    }

    /** Whether tissue was sent for histology: the page writes "jah" unless the document denies it. */
    @ParameterizedTest
    @MethodSource("colonoscopies")
    void whetherTissueWasSentIsNeverInvented(String entry) throws Exception {
        String act = COLONOSCOPY + " act:has(> code[code=168395004])";
        var answers = new TreeMap<String, Consumer<Element>>();
        answers.put("ei true", e -> e.attr("negationInd", "true"));
        answers.put("ei 1", e -> e.attr("negationInd", "1"));
        answers.put("jah false", e -> e.attr("negationInd", "false"));
        answers.put("- cancelled", e -> status(e.attr("negationInd", "false"), "cancelled"));
        answers.put("- unknown", e -> e.removeAttr("negationInd").attr("nullFlavor", "UNK"));
        answers.put("- unclear", e -> e.attr("negationInd", "ehk"));
        for (var answer : answers.entrySet()) {
            Document page = changed(entry, act, answer.getValue()::accept);
            var cells = page.select("table:has(th:containsOwn(histoloogia)) td").eachText();
            for (String word : List.of("ei", "jah"))
                assertEquals(answer.getKey().startsWith(word + " "), cells.contains(word), answer.getKey() + cells);
            assertEquals(answer.getKey().startsWith("- ") ? 1 : 0, words(page).size(), answer.getKey());
        }
    }

    /** A denied result is named by its analysis, and does not take the results of the next one with it. */
    @ParameterizedTest
    @MethodSource("answers")
    void aDeniedResultLeavesTheOthersOfItsAnalysis(String entry) throws Exception {
        String result = "section:has(> code[code=ANA]) > entry > procedure > entryRelationship > observation";
        for (int version : new int[] {2, 9}) {
            Document page = changed(entry, version, result, e -> {
                e.selectFirst("> code").attr("code", "ANA").attr("displayName", "Analüüs");
                Element item = e.closest("entry"), next = item.clone();
                item.after(next);
                item.selectFirst("procedure > code").attr("displayName", "Analüüs 7");
                e.attr("negationInd", "true");
                next.select("value").remove();
                next.selectFirst("procedure > entryRelationship > observation")
                        .append("<value unit=\"g/L\" value=\"7497\"/>");
                for (Element more : List.copyOf(next.select("procedure > entryRelationship")))
                    if (more != next.selectFirst("procedure > entryRelationship")) more.remove();
                e.parent()
                        .siblingElements()
                        .select("> observation")
                        .forEach(o -> o.parent().remove());
            });
            assertEquals(
                    1,
                    words(page).stream().filter(("Analüüs 7: " + WORDS)::equals).count(),
                    words(page).toString());
            assertTrue(page.select("td").eachText().stream().anyMatch(cell -> cell.startsWith("7497")), "" + version);
        }
    }

    /** The table for the oldest documents leaves the cell empty when a result stands where it does not look. */
    @Test
    void aResultThatTheOldestTableDoesNotReadIsNamed() throws Exception {
        String result =
                "<observation><code code=\"ANA\" displayName=\"Analüüs\"/><effectiveTime value=\"20200403\"/>%s</observation>";
        String deeper = "<observation><code code=\"ANA\"/><effectiveTime value=\"20200403\"/><entryRelationship>"
                + result + "</entryRelationship></observation>";
        String number = "<value value=\"7497\" unit=\"g/L\"/>", text = "<value>7497</value>", none = "<value/>";
        String coded = "<value code=\"7497\" displayName=\"7497\"/>";
        var read = java.util.Map.of(
                "answer", List.of(result.formatted(number), result.formatted(text), result.formatted(coded)),
                "birth", List.of(result.formatted(text), deeper.formatted(text)));
        var unread = java.util.Map.of(
                "answer", List.of(deeper.formatted(number), deeper.formatted(text), deeper.formatted(coded)),
                "birth",
                        List.of(
                                result.formatted(number),
                                result.formatted(coded),
                                deeper.formatted(number),
                                deeper.formatted(
                                        "<entryRelationship>" + result.formatted(text) + "</entryRelationship>")));
        for (String entry : Stream.concat(BIRTHS.stream(), ANSWERS.stream()).toList()) {
            boolean birth = BIRTHS.contains(entry);
            String kind = birth ? "birth" : "answer";
            for (int version : birth ? new int[] {3, 8} : new int[] {2, 8})
                for (boolean shown : new boolean[] {true, false})
                    for (String observation : (shown ? read : unread).get(kind)) {
                        Document page = oneResult(entry, version, observation);
                        String where = entry + " " + version + " " + observation;
                        boolean inTable =
                                page.select("td").eachText().stream().anyMatch(cell -> cell.startsWith("7497"));
                        // The lab module, which draws the later versions, reads every place.
                        if (version < 8) {
                            assertEquals(shown, inTable, where);
                            assertEquals(shown ? List.of() : List.of("Kaalium 7: " + WORDS), words(page), where);
                        } else assertTrue(inTable || page.text().contains(WORDS), where);
                    }
            assertEquals(List.of(), words(oneResult(entry, 2, deeper.formatted(none))));
        }
    }

    /** The document with this as the one result of its lab sections. */
    private static Document oneResult(String entry, int version, String observation) throws Exception {
        String section = BIRTHS.contains(entry) ? "BANA" : "ANA";
        return changed(entry, version, "section:has(> code[code=" + section + "])", lab -> {
            for (Element other :
                    List.copyOf(lab.ownerDocument().select("section:has(> code[code~=^[MB]?ANA$]) > entry")))
                other.remove();
            lab.append(
                    "<entry><procedure classCode=\"PROC\" moodCode=\"EVN\"><code code=\"K7\" displayName=\"Kaalium 7\"/>"
                            + "<statusCode code=\"completed\"/><effectiveTime value=\"20200403\"/><entryRelationship>"
                            + observation
                            + "</entryRelationship></procedure></entry>");
        });
    }
}
