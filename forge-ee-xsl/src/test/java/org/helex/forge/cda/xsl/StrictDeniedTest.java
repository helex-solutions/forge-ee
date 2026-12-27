package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.*;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentSkipListSet;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.junit.jupiter.api.Test;

/** HTML policy rule 32: nothing that a document denies or cancels stands on its page as a fact. */
class StrictDeniedTest {
    private static final String WORDS = "[ei saa töödelda]";
    private static final String KIND =
            "act, observation, substanceAdministration, procedure, supply, encounter, organizer";

    private static Document cda(String sample) throws Exception {
        return parse(StrictEvidence.read(sample));
    }

    private static Document parse(byte[] cda) {
        // Some documents write each element with a prefix, which a selector would have to name.
        String xml = new String(cda, StandardCharsets.UTF_8)
                .replaceAll("(</?)ns:", "$1")
                .replace("xmlns:ns=", "xmlns=");
        Document doc = Jsoup.parse(xml, "", org.jsoup.parser.Parser.xmlParser());
        doc.outputSettings().prettyPrint(false);
        return doc;
    }

    private static Document page(Document cda) throws Exception {
        return Jsoup.parse(
                CdaStylesheets.renderStrict(cda.outerHtml().getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS)
                        .html());
    }

    private static List<Element> statements(Document cda) {
        return cda.select("structuredBody").select(KIND);
    }

    /** The first statement in this section with this code. */
    private static Element statement(Document cda, String section, String code) {
        for (Element e : statements(cda)) {
            Element own = e.selectFirst("> code");
            if (own == null || !own.attr("code").equals(code)) continue;
            for (Element p : e.parents())
                if (p.normalName().equals("section")) {
                    if (p.select("> code").attr("code").equals(section)) return e;
                    break;
                }
        }
        throw new AssertionError(section + " has no " + code);
    }

    private static void status(Element statement, String code) {
        statement.select("> statusCode").remove();
        Element own = statement.selectFirst("> code");
        Element status = new Element("statusCode").attr("code", code);
        if (own == null) statement.prependChild(status);
        else own.after(status);
    }

    /** Every name, text, number and unit in the statements is another one, in the same order. Who made them, where and when stays. */
    private static void sayOtherwise(Document cda) {
        for (Element statement : statements(cda))
            for (Element e : statement.getAllElements()) {
                // What says why it was not done stays, unless it is cancelled.
                if (statement.parents().stream().anyMatch(StrictDeniedTest::stays) || stays(statement)) continue;
                if (e.closest("author, performer, informant, reference, templateId") != null) continue;
                if (e.hasAttr("displayName")) e.attr("displayName", e.attr("displayName") + " muudetud");
                if (e.hasAttr("unit")) e.attr("unit", "xyz");
                if (!timed(e)
                        && !e.attr("value").startsWith("#")
                        && !e.attr("value").isBlank()) e.attr("value", "777.5");
                for (var text : e.textNodes()) if (!text.isBlank()) text.text(text.getWholeText() + " muudetud");
            }
    }

    private static boolean timed(Element e) {
        return e.normalName().endsWith("time")
                || e.parent() != null && e.parent().normalName().endsWith("time");
    }

    static List<Path> documents() throws Exception {
        List<Path> files = new ArrayList<>();
        for (Path root : List.of(Path.of(System.getProperty("forge.cda.samples")), Path.of("src/test/resources")))
            try (var all = Files.walk(root)) {
                all.filter(p -> p.toString().endsWith(".xml") && !p.toString().contains("strict-labs"))
                        .forEach(files::add);
            }
        return files;
    }

    private static final Set<String> OWN_WAY = Set.of("elustamine.xsl", "tsk_t.xsl");

    /** The modules of these pages place the words themselves, and have tests of their own. */
    private static boolean ownWay(String entry) {
        return OWN_WAY.contains(entry.substring(entry.indexOf('/') + 1))
                || StrictCatalogue.pinned().entry(entry).modules().stream()
                        .anyMatch(m -> m.contains("controls-main") || m.equals("strict/dental.xsl"));
    }

    /** What the marking writes into a stylesheet must be read by its prefixes, which are not the same everywhere. */
    @Test
    void theMarkingFitsEveryPrefixOfTheStylesheets() throws Exception {
        Map<String, List<String>> entries = new java.util.TreeMap<>();
        for (Path file : documents()) {
            byte[] cda = Files.readAllBytes(file);
            String entry;
            try {
                entry = CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).entry();
            } catch (org.helex.forge.cda.CdaXmlException refused) {
                assertTrue(!String.valueOf(refused).contains("RENDER_FAILED"), file + ": " + refused);
                continue;
            }
            String sheet = new String(
                    CdaStylesheets.class
                            .getResourceAsStream(CdaStylesheets.XSL_ROOT + entry)
                            .readAllBytes(),
                    StandardCharsets.UTF_8);
            var bound = java.util.regex.Pattern.compile("xmlns:(\\w+)=[\"']urn:hl7-org:v3[\"']")
                    .matcher(sheet);
            var prefixes = new java.util.TreeSet<String>();
            while (bound.find()) prefixes.add(bound.group(1));
            entries.computeIfAbsent(prefixes.toString(), p -> new ArrayList<>()).add(entry);
        }
        assertTrue(
                entries.containsKey("[ns]") && entries.containsKey("[urn]"),
                entries.keySet().toString());
        assertTrue(
                entries.get("[ns]").contains("8.0/hambakaart.xsl"),
                entries.get("[ns]").toString());
    }

    /** The laboratory table of tsk_t.xsl is the shared one, so this definition decides there and nowhere else on the page. */
    @Test
    void aDeniedLabResultGivesWayOnThePageForAHealthProfessional() throws Exception {
        var seen = new java.util.TreeSet<String>();
        for (Path file : documents()) {
            if (!file.toString().contains("strict-tsk-t") && !file.toString().contains("Tervishoiutootaja")) continue;
            for (String mark : List.of("denied", "UNK", "cancelled", "nullified")) {
                Document cda = parse(Files.readAllBytes(file));
                var results = new ArrayList<Element>();
                for (Element result : cda.select("section:has(> code[code=ANA]) observation:has(> value[value])")) {
                    result.selectFirst("> value").attr("value", "" + (70001 + results.size()));
                    results.add(result);
                }
                if (results.isEmpty()) continue;
                var page = CdaStylesheets.renderStrict(
                        cda.outerHtml().getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS);
                if (!page.entry().endsWith("/tsk_t.xsl") || !page.html().contains("70001")) continue;
                Element result = results.get(0);
                if (mark.equals("denied")) result.attr("negationInd", "true");
                else if (mark.equals("UNK")) result.attr("nullFlavor", "UNK");
                else status(result, mark);
                String html = page(cda).html();
                assertTrue(!html.contains("70001"), file.getFileName() + " " + mark);
                if (results.size() > 1)
                    assertEquals(
                            page.html().contains("70002"), html.contains("70002"), file.getFileName() + " " + mark);
                seen.add(page.entry() + " " + mark);
            }
        }
        assertTrue(seen.size() >= 8, seen.toString());
    }

    private interface Drawn {
        void accept(Path file, String entry, byte[] bytes);
    }

    private record Page(Path file, byte[] bytes) {}

    /** The documents that a page shows and for which this definition decides, by their entry. */
    private static Map<String, List<Page>> drawn;

    /**
     * One entry after the other in each thread, and fewer threads than the renderer keeps compiled stylesheets: else
     * nearly every page compiles its own again, and these tests take many times as long.
     */
    private static void eachDrawn(Drawn test) throws Exception {
        synchronized (StrictDeniedTest.class) {
            if (drawn == null) {
                Map<String, List<Page>> found = new java.util.TreeMap<>();
                for (Path file : documents()) {
                    byte[] bytes = Files.readAllBytes(file);
                    try {
                        String entry = CdaStylesheets.renderStrict(bytes, StrictEvidence.OPTIONS)
                                .entry();
                        if (!ownWay(entry) && !consent(bytes))
                            found.computeIfAbsent(entry, e -> new ArrayList<>()).add(new Page(file, bytes));
                    } catch (org.helex.forge.cda.CdaXmlException ex) {
                        // No page, so nothing to compare.
                    }
                }
                drawn = found;
            }
        }
        try (var pool = new java.util.concurrent.ForkJoinPool(StrictRender.CACHED - 1)) {
            pool.submit(() -> drawn.entrySet().parallelStream()
                            .forEach(entry -> entry.getValue()
                                    .forEach(page -> test.accept(page.file(), entry.getKey(), page.bytes()))))
                    .get();
        }
    }

    /** With every statement of a document denied, cancelled or unknown, its page is the same whatever they say. */
    @Test
    void nothingOnThePageDependsOnWhatADeniedStatementSays() throws Exception {
        Set<String> left = new ConcurrentSkipListSet<>();
        Set<String> entries = new ConcurrentSkipListSet<>();
        eachDrawn((file, entry, bytes) -> {
            try {
                for (String how : new String[] {"1", "cancelled", "unknown", "relation"}) {
                    Document cda = parse(bytes);
                    for (Element e : statements(cda)) {
                        if (e.parent().closest(KIND) != null) continue;
                        switch (how) {
                            case "1" -> e.attr("negationInd", how);
                            case "cancelled" -> status(e, how);
                            case "unknown" -> e.attr("nullFlavor", "UNK");
                            default -> e.parent().attr("negationInd", "true");
                        }
                    }
                    String said = beforeTheRest(cda);
                    sayOtherwise(cda);
                    String otherwise = beforeTheRest(cda);
                    // One exception: the line after the text table of a referral names the analysis (rule 21).
                    if (entry.contains("/saatekiri"))
                        for (Element code :
                                cda.select("section:has(> code[code=ANA]) > entry > procedure > code[displayName]")) {
                            String name = code.attr("displayName").strip();
                            otherwise = otherwise.replace(
                                    name + ": " + WORDS, name.replaceFirst(" muudetud$", "") + ": " + WORDS);
                        }
                    entries.add(entry);
                    if (!said.equals(otherwise))
                        left.add(entry + " " + file.getFileName() + " " + how + ": " + difference(said, otherwise));
                }
            } catch (Exception ex) {
                left.add(file.getFileName() + ": " + ex);
            }
        });
        assertEquals("", String.join("\n", left));
        assertTrue(entries.size() > 30, entries.toString());
    }

    /** A statement that the page shows does not go from it without the words, when it alone is denied. */
    @Test
    void noStatementGoesWithoutAWord() throws Exception {
        Set<String> left = new ConcurrentSkipListSet<>();
        eachDrawn((file, entry, bytes) -> {
            try {
                Document plain = parse(bytes);
                String before = text(plain);
                int count = statements(plain).size();
                for (int i = 0; i < count; i++) {
                    Document cda = parse(bytes);
                    Element one = statements(cda).get(i);
                    if (System.getenv("FORGE_CDA_DENIED_ALL") == null
                            && one.parent().closest(KIND) != null) continue;
                    // That the vaccinations have ended is written as a plan that is denied: no denial.
                    if (one.select("> code").attr("code").equals("171258008") || undone(one)) continue;
                    String what = one.closest("section").select("> code").attr("code") + " " + one.normalName() + " "
                            + one.select("> code").attr("code");
                    one.attr("negationInd", "1");
                    String denied = text(cda);
                    if (words(denied) > words(before)) continue;
                    one.removeAttr("negationInd");
                    for (Element e : one.getAllElements())
                        if (e.closest("author, performer, informant, reference, templateId") == null) {
                            if (e.hasAttr("displayName")) e.attr("displayName", e.attr("displayName") + " muudetud");
                            // A number, such as the age, is as much of a fact as a name.
                            if (e.normalName().matches("value|width|dosequantity")
                                    && e.attr("value").matches("[0-9.]+")) e.attr("value", "7" + e.attr("value"));
                            for (var text : e.textNodes())
                                if (!text.isBlank()) text.text(text.getWholeText() + " muudetud");
                        }
                    if (!text(cda).equals(before))
                        left.add(entry + " " + what + (denied.equals(before) ? " same" : " gone") + " "
                                + file.getFileName());
                }
            } catch (Exception ex) {
                left.add(file.getFileName() + ": " + ex);
            }
        });
        assertEquals("", String.join("\n", left));
    }

    /** A label that the page writes whatever follows has the words after it when its number or time has given way. */
    @Test
    void noLabelStandsWithoutItsValue() throws Exception {
        Path root = Path.of(StrictDeniedTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
        Map<String, String> labels = Map.of(
                "immuniseerimiseTeatis", "section:has(> code[code=AGE]) > entry > observation -> Vanus:",
                "oendusepikriis",
                        "section:has(> code[code=370775006]) > entry > observation -> Kasutamise ajaline kestvus:",
                "vastusSaatekirjale",
                        "section:has(> code[code=ANA]) procedure:has(*|specimenObservationEvent > *|value)"
                                + " -> Proovimaterjali mitteadekvaatsuse põhjus:");
        Set<String> seen = new java.util.TreeSet<>();
        for (var one : new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root).pages) {
            String[] entry = one.entry().split("[/.]");
            String[] label = labels.getOrDefault(entry[entry.length - 2], "").split(" -> ");
            if (label.length < 2) continue;
            String plain = page(parse(one.cda())).body().text();
            if (!plain.contains(label[1])) continue;
            assertFalse(plain.contains(label[1] + " " + WORDS), one.name());
            for (String how : List.of("negationInd=1", "negationInd=true", "nullFlavor=NI", "cancelled")) {
                Document cda = parse(one.cda());
                var found = cda.select(label[0]);
                if (found.isEmpty()) continue;
                for (Element e : found) {
                    if (how.equals("cancelled")) status(e, how);
                    else e.attr(how.split("=")[0], how.split("=")[1]);
                }
                String text = page(cda).body().text();
                assertTrue(text.contains(label[1] + " " + WORDS), one.name() + " " + how + ": " + text);
                seen.add(one.entry() + " " + label[1]);
            }
        }
        assertTrue(seen.size() >= 10, seen.toString());
    }

    private static boolean stays(Element e) {
        return STATEMENT_NAMES.contains(e.normalName())
                && undone(e)
                && !e.select("> statusCode").attr("code").matches("cancelled|nullified")
                && !e.parent().attr("negationInd").equals("true");
    }

    /** An examination that says why it was not done stays. */
    private static boolean undone(Element statement) {
        return statement.closest("section").select("> code").attr("code").equals("KOLO")
                && !statement.select("observation:has(> code[code=416237000])").isEmpty();
    }

    private static final Set<String> STATEMENT_NAMES = Set.of("procedure", "observation", "act", "encounter");

    private static int words(String text) {
        return text.split("\\[(ei saa töödelda|cannot be processed|не может быть обработано)]", -1).length;
    }

    private static boolean consent(byte[] cda) {
        return new String(cda, StandardCharsets.UTF_8)
                .matches("(?s).*28284\\.6\\.1\\.1\\.(265|266|267|270|298)[^0-9].*");
    }

    private static String text(Document cda) throws Exception {
        return String.join(
                "\n",
                page(cda).body().getAllElements().stream().map(Element::ownText).toList());
    }

    /** Without what stands after the page, where some pages name what they leave out (HTML policy rule 31). */
    private static String beforeTheRest(Document cda) throws Exception {
        Document page = page(cda);
        StrictEvidence.removeRest(page);
        return String.join(
                "\n",
                page.body().getAllElements().stream().map(Element::ownText).toList());
    }

    private static String difference(String one, String other) {
        String[] a = one.split("\n"), b = other.split("\n");
        int i = 0;
        while (i < Math.min(a.length, b.length) && a[i].equals(b[i])) i++;
        return i == Math.min(a.length, b.length) ? "length" : "[" + a[i] + "] [" + b[i] + "]";
    }

    /** The values that count, and those that do not. */
    @Test
    void aStatementGivesWayByItsOwnMark() throws Exception {
        String sample = SAMPLE;
        String published = page(cda(sample)).body().html();
        for (String no : new String[] {"false", "0", " false "}) {
            Document cda = cda(sample);
            statement(cda, "SUR", "DJD20").attr("negationInd", no);
            assertEquals(published, page(cda).body().html(), no);
        }
        for (String open : new String[] {"completed", "active", "held"}) {
            Document cda = cda(sample);
            status(statement(cda, "SUR", "DJD20"), open);
            assertEquals(published, page(cda).body().html(), open);
        }
        // What was stopped has the word after its name (HTML policy rule 34), and nothing else changes.
        Document stopped = cda(sample);
        status(statement(stopped, "SUR", "DJD20"), "aborted");
        String page = page(stopped).body().html();
        assertEquals(2, page.split(" \\(katkestatud\\)", -1).length, page);
        assertEquals(published, page.replace(" (katkestatud)", ""));
        for (String mark : new String[] {"true", "1", "TRUE", "cancelled", "nullified", "Cancelled"}) {
            Document cda = cda(sample);
            Element operation = statement(cda, "SUR", "DJD20");
            String name = operation.selectFirst("> code").attr("displayName");
            assertTrue(page(cda).text().contains(name));
            if (mark.toLowerCase().endsWith("led") || mark.equals("nullified")) status(operation, mark);
            else operation.attr("negationInd", mark);
            String text = page(cda).text();
            assertFalse(text.contains(name), mark);
            assertTrue(text.contains(WORDS), mark);
            assertTrue(text.contains(StrictParts.Words.EST.topLine), mark);
        }
    }

    /** A character that nobody sees may not bring a cancelled diagnosis back. */
    @Test
    void aDiagnosisCancelledWithAnInvisibleCharacterIsNotShown() throws Exception {
        String name = "Söögitoruummistus";
        for (String mark : new String[] {"completed\u200b", "cancelled\u200b", "\ufeffcancelled", "can\u00adcelled"}) {
            Document cda = cda(SAMPLE);
            Element diagnosis = statements(cda).stream()
                    .filter(e -> e.select("> value").attr("displayName").equals(name))
                    .findFirst()
                    .orElseThrow();
            status(diagnosis, mark);
            assertEquals(mark.startsWith("completed"), page(cda).text().contains(name), mark);
        }
    }

    private static final String SAMPLE = "CDA_Ambulatoorne.xml";

    /** What a page writes of its own by the denial, the code or a text of a statement. */
    private static final Set<String> OWN_WORDS = Set.of(
            "jah",
            "ei",
            "ei ole",
            "on",
            "puudub",
            "positiivne",
            "negatiivne",
            "määramata",
            "ei ole teada",
            "vaccination completed",
            "tuberculosis",
            "diphtheria, tetanus, pertussis",
            "surm");

    /** Rule 26: with every statement denied by a value that no page reads, no page answers one with a word of its own. */
    @Test
    void noPageAnswersADeniedStatementItself() throws Exception {
        Set<String> left = new ConcurrentSkipListSet<>();
        Set<String> written = new ConcurrentSkipListSet<>();
        eachDrawn((file, entry, bytes) -> {
            try {
                Document cda = parse(bytes);
                for (String line : text(cda).toLowerCase().split("\n")) if (OWN_WORDS.contains(line)) written.add(line);
                for (Element e : statements(cda)) if (e.parent().closest(KIND) == null) e.attr("negationInd", "1");
                for (String line : text(cda).toLowerCase().split("\n"))
                    if (OWN_WORDS.contains(line)) left.add(entry + " " + file.getFileName() + ": " + line);
            } catch (Exception ex) {
                left.add(file.getFileName() + ": " + ex);
            }
        });
        assertEquals("", String.join("\n", left));
        assertTrue(written.size() > 5, written.toString());
    }

    /**
     * A question that a page answers with yes or no: without the answer it has "not recorded" there and never yes, for
     * every mark of an unknown one, with the mark of a denial or without. Two risks of nursing keep "ei ole teada".
     */
    @Test
    void aQuestionWithoutAnAnswerIsNotAnsweredWithYes() throws Exception {
        Set<String> wrong = new ConcurrentSkipListSet<>();
        Set<String> asked = new ConcurrentSkipListSet<>();
        eachDrawn((file, entry, bytes) -> {
            try {
                int count = statements(parse(bytes)).size();
                for (int i = 0; i < count; i++) {
                    Document cda = parse(bytes);
                    Element e = statements(cda).get(i);
                    var kind = kind(e);
                    if (!StrictDenied.READ.contains(kind) || kind.section().equals("REASON")) continue;
                    boolean known = Set.of("432415000", "762988003").contains(kind.code());
                    String before = text(cda);
                    int words = words(before);
                    for (String denial : new String[] {null, "true", "false"})
                        for (String unknown : new String[] {"NI", "UNK"}) {
                            if (known && denial != null) continue;
                            if (denial == null) e.removeAttr("negationInd");
                            else e.attr("negationInd", denial);
                            if (known) {
                                e.removeAttr("nullFlavor");
                                before = text(cda);
                            }
                            e.attr("nullFlavor", unknown);
                            String page = text(cda);
                            String where = entry + " " + kind + " " + denial + " " + unknown;
                            if (known
                                    ? !page.equals(before) // A medicine has its own place, where the words stand.
                                    : !page.contains("[ei ole märgitud]")
                                            && !(kind.section().equals("DRUGSCH") && words(page) > words))
                                wrong.add(where);
                            asked.add(kind.section() + " " + kind.code());
                        }
                }
            } catch (Exception ex) {
                wrong.add(file.getFileName() + ": " + ex);
            }
        });
        assertEquals("", String.join("\n", wrong));
        assertTrue(asked.size() > 12, asked.toString());
    }

    /** Where an oedema is says that there is one, so the place goes with an answer that is not known. */
    @Test
    void thePlaceOfAFindingThatIsNotKnownIsNotSaid() throws Exception {
        Set<String> seen = new ConcurrentSkipListSet<>();
        eachDrawn((file, entry, bytes) -> {
            for (Element e : parse(bytes).select("observation:has(> code[code=267038008]):has(> targetSiteCode)")) {
                try {
                    Document cda = parse(bytes);
                    Element finding = cda.select("observation:has(> code[code=267038008]):has(> targetSiteCode)")
                            .get(0);
                    finding.selectFirst("> targetSiteCode").html("<originalText>PAHKLUUD</originalText>");
                    if (!text(cda).contains("PAHKLUUD")) return;
                    finding.attr("nullFlavor", "UNK");
                    assertTrue(!text(cda).contains("PAHKLUUD"), entry + " " + file.getFileName());
                    assertTrue(text(cda).contains("[ei ole märgitud]"), entry + " " + file.getFileName());
                    // The words follow the language of the document, however its code is written.
                    int before = text(cda).split("\\[ei ole märgitud]", -1).length;
                    cda.selectFirst("ClinicalDocument > languageCode").attr("code", " eng ");
                    assertTrue(text(cda).contains("[not recorded]"), entry + " " + file.getFileName());
                    assertTrue(
                            text(cda).split("\\[ei ole märgitud]", -1).length < before,
                            entry + " " + file.getFileName());
                    seen.add(entry);
                    return;
                } catch (Exception ex) {
                    throw new AssertionError(file.toString(), ex);
                }
            }
        });
        assertTrue(seen.contains("8.0/oendusepikriis.xsl") && seen.contains("8.2/oendusepikriis.xsl"), seen.toString());
    }

    /** Every question of the list has its own answer on the page: "no" is no denial, and is not the answer for yes. */
    @Test
    void thePageAnswersEveryQuestionOfTheListItself() throws Exception {
        Set<String> wrong = new ConcurrentSkipListSet<>();
        Set<StrictDenied.Read> asked = java.util.concurrent.ConcurrentHashMap.newKeySet();
        eachDrawn((file, entry, bytes) -> {
            try {
                Document plain = parse(bytes);
                List<Integer> places = new ArrayList<>();
                List<Element> all = statements(plain);
                for (int i = 0; i < all.size(); i++) if (StrictDenied.question(kind(all.get(i)))) places.add(i);
                if (places.isEmpty()) return;
                for (int place : places) {
                    Document cda = parse(bytes);
                    Element one = statements(cda).get(place);
                    one.removeAttr("nullFlavor");
                    one.attr("negationInd", "false");
                    String yes = text(cda);
                    one.attr("negationInd", "true");
                    String no = text(cda);
                    if (yes.equals(no)) continue;
                    asked.add(kind(one));
                    if (words(no) > words(yes)) wrong.add(entry + " " + kind(one));
                }
            } catch (Exception ex) {
                wrong.add(file.getFileName() + ": " + ex);
            }
        });
        assertEquals("", String.join("\n", wrong));
        // What is in no sample cannot tell a wrong code from a right one. The page reads this one in both notices of a
        // death, and the sample of one has it.
        Set<String> untold = new java.util.TreeSet<>();
        for (var one : StrictDenied.READ)
            if (StrictDenied.question(one) && !asked.contains(one)) untold.add(one.section() + " " + one.code());
        assertEquals("DEATH 198901003", String.join("\n", untold));
    }

    /** Whatever the published page writes otherwise for a denied statement is in the list, or is known here. */
    @Test
    void theListHasEveryStatementWhoseDenialThePublishedPageReads() throws Exception {
        Set<StrictDenied.Read> seen = java.util.concurrent.ConcurrentHashMap.newKeySet();
        Set<String> missing = new ConcurrentSkipListSet<>(), tried = new ConcurrentSkipListSet<>();
        eachDrawn((file, entry, bytes) -> {
            try {
                List<Element> all = statements(parse(bytes));
                for (int i = 0; i < all.size(); i++) {
                    var kind = kind(all.get(i));
                    if (!tried.add(entry + kind)) continue;
                    String[] page = new String[2];
                    for (int no = 0; no < 2; no++) {
                        Document cda = parse(bytes);
                        statements(cda).get(i).attr("negationInd", no == 1 ? "true" : "false");
                        byte[] said = cda.outerHtml().getBytes(StandardCharsets.UTF_8);
                        page[no] =
                                Jsoup.parse(CdaStylesheets.render(said).html()).text();
                    }
                    if (page[0].equals(page[1])) continue;
                    seen.add(kind);
                    if (!StrictDenied.READ.contains(kind)) missing.add(entry + " " + kind);
                }
            } catch (Exception ex) {
                missing.add(file.getFileName() + ": " + ex);
            }
        });
        assertEquals("", String.join("\n", missing));
        assertTrue(seen.size() > 15, seen.toString());
    }

    /** One denied finding does not take the others of its block with it. */
    @Test
    void theLinesBesideADeniedFindingStay() throws Exception {
        for (String how : new String[] {"negationInd", "nullFlavor", "status"}) {
            Document cda = cda("CDA_Ambulatoorne.xml");
            List<Element> findings = statements(cda).stream()
                    .filter(e ->
                            e.closest("section").select("> code").attr("code").equals("OBJFIND"))
                    .filter(e -> e.select("> value[value]").size() == 1)
                    .toList();
            for (Element e : findings) e.selectFirst("> value").attr("value", number(findings.indexOf(e)));
            String before = page(cda).text();
            // The systolic pressure of the right arm; beside it stand the diastolic one and those of the left.
            Element one = findings.stream()
                    .filter(e -> e.select("> code").attr("code").equals("271649006"))
                    .findFirst()
                    .orElseThrow();
            int denied = findings.indexOf(one);
            for (int i = denied; i < denied + 4; i++) assertTrue(before.contains(number(i)), before);
            if (how.equals("status")) status(one, "cancelled");
            else one.attr(how, how.equals("negationInd") ? "true" : "UNK");
            String page = page(cda).text();
            assertTrue(page.contains(WORDS), how);
            for (int i = 0; i < findings.size(); i++)
                assertEquals(i != denied && before.contains(number(i)), page.contains(number(i)), how + " " + i);
        }
    }

    private static String number(int of) {
        return "78" + (100 + of);
    }

    /** "No pressure ulcers" is a block that the page leaves out; with another mark its heading does not stand alone. */
    @Test
    void theHeadingOfADeniedBlockHasTheWordsBelowIt() throws Exception {
        String heading = "Teenuse käigus tekkinud lamatised";
        Set<String> entries = new java.util.TreeSet<>();
        for (Path file : documents()) {
            byte[] bytes = Files.readAllBytes(file);
            if (!new String(bytes, StandardCharsets.UTF_8).contains("446262006")) continue;
            String entry;
            try {
                entry = CdaStylesheets.renderStrict(bytes, StrictEvidence.OPTIONS)
                        .entry();
            } catch (org.helex.forge.cda.CdaXmlException ex) {
                continue;
            }
            if (!entry.endsWith("oendusepikriis.xsl")) continue;
            entries.add(entry);
            for (String[] one : new String[][] {
                {"true", null, null, null},
                {"true", "cancelled", null, WORDS},
                {"1", null, null, WORDS},
                {"true", null, "UNK", "[ei ole märgitud]"},
                {null, null, "UNK", "[ei ole märgitud]"}
            }) {
                Document cda = parse(bytes);
                Element ulcers = statement(cda, "446262006", "446262006");
                ulcers.select("> entryRelationship").remove();
                ulcers.removeAttr("negationInd");
                if (one[0] != null) ulcers.attr("negationInd", one[0]);
                if (one[1] != null) status(ulcers, one[1]);
                if (one[2] != null) ulcers.attr("nullFlavor", one[2]);
                String page = page(cda).text(), where = entry + String.join(" ", one[0], one[1], one[2]);
                if (one[3] == null) assertFalse(page.contains(heading), where);
                else assertTrue(page.contains(heading + " " + one[3]), where);
            }
        }
        assertFalse(entries.isEmpty());
    }

    private static StrictDenied.Read kind(Element statement) {
        Element section = statement.closest("section");
        return new StrictDenied.Read(
                section.select("> code").attr("code"),
                statement.normalName(),
                statement.select("> code").attr("code"));
    }

    /**
     * Rule 31: a vaccination that was not given has the words for what was given, on every page with vaccinations, and
     * its date stays. One that is given but marked as {@code active}, as the publisher's samples have it, is drawn as is.
     */
    @Test
    void aVaccinationThatWasNotGivenDoesNotReadAsGiven() throws Exception {
        Set<String> entries = new ConcurrentSkipListSet<>();
        for (Path file : documents()) {
            byte[] bytes = Files.readAllBytes(file);
            String entry;
            try {
                entry = CdaStylesheets.renderStrict(bytes, StrictEvidence.OPTIONS)
                        .entry();
            } catch (org.helex.forge.cda.CdaXmlException ex) {
                continue;
            }
            if (entry.equals("8.2/tsk.xsl")) bytes = withVaccinations(bytes);
            Document plain = parse(bytes);
            Element given = vaccination(plain);
            if (given == null || ownWay(entry)) continue;
            entries.add(entry);
            String batch = "PARTII-77";
            for (String how : new String[] {"active", "INT", "aborted", "held", "dose"}) {
                Document cda = parse(bytes);
                Element vaccination = vaccination(cda);
                Element dose = vaccination.selectFirst("substanceAdministration");
                if (dose == null) continue;
                dose.select("lotNumberText").forEach(e -> e.text(batch));
                boolean drawn = page(cda).text().contains(batch);
                if (how.equals("INT")) vaccination.attr("moodCode", how);
                else status(how.equals("dose") ? dose : vaccination, how.equals("dose") ? "aborted" : how);
                Document page = page(cda);
                String at = entry + " " + file.getFileName() + " " + how;
                assertEquals(drawn && how.equals("active"), page.text().contains(batch), at);
                if (!how.equals("active"))
                    assertTrue(words(page.text()) > words(page(plain).text()), at);
            }
        }
        assertTrue(entries.size() > 12, entries.toString());
        for (String page :
                new String[] {"tsk.xsl", "immuniseerimispass.xsl", "immuniseerimiseTeatis.xsl", "epikriis.xsl"})
            assertTrue(entries.stream().anyMatch(e -> e.endsWith("/" + page)), page + " " + entries);
    }

    /** No published certificate of this form has vaccinations; these are of the one for professionals. */
    private static byte[] withVaccinations(byte[] certificate) throws Exception {
        Document cda = parse(certificate);
        Document other = parse(Files.readAllBytes(Path.of(
                "src/test/resources/org/helex/forge/cda/xsl/strict-pages/cases/8.2/CDA_TSK_Tervishoiutootajale.xml")));
        Element section = other.selectFirst("section:has(> code[code=IMM])");
        cda.select("structuredBody > component").last().after(section.parent().clone());
        return cda.outerHtml().getBytes(StandardCharsets.UTF_8);
    }

    private static Element vaccination(Document cda) {
        for (Element section : cda.select("section"))
            if (section.select("> code").attr("code").equals("IMM")) {
                Element first = section.selectFirst("> entry > procedure");
                if (first != null) return first;
            }
        return null;
    }

    /** The verdict reaches the stylesheet as an attribute, and one that the document has itself does not. */
    @Test
    void theStylesheetReadsTheVerdictAndNoneOfTheDocument() throws Exception {
        String cda = "<a xmlns='urn:hl7-org:v3' xmlns:v='urn:forge-strict'>"
                + "<act/><act v:verdict='denied' v:other='x'/><act v:verdict='unknown'/></a>";
        var marked = new StrictRender.Marked(
                StrictMarkedDocument.Mark.notIn(new java.util.BitSet()),
                java.util.Map.of(),
                java.util.Map.of(),
                Set.of(),
                java.util.Map.of(1, StrictDenied.CANCELLED, 2, "", 3, StrictDenied.DENIED),
                java.util.Map.of(),
                java.util.Map.of(),
                java.util.Map.of(),
                Set.of(),
                new StrictLostMarks().places(),
                null,
                java.util.Map.of(),
                List.of());
        var reader = new StrictMarkedDocument(StrictXml.reader(null), marked, id -> false);
        List<String> read = new ArrayList<>();
        reader.setContentHandler(new org.xml.sax.helpers.DefaultHandler() {
            @Override
            public void startElement(String uri, String name, String qName, org.xml.sax.Attributes attributes) {
                if (name.equals("act"))
                    read.add(attributes.getLength() + " " + attributes.getValue(StrictDenied.NAMESPACE, "verdict"));
            }
        });
        reader.parse(new org.xml.sax.InputSource(new java.io.StringReader(cda)));
        assertEquals(List.of("1 cancelled", "0 null", "1 denied"), read);
    }
}
