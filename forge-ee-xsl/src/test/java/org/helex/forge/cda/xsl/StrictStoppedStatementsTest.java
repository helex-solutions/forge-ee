package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Set;
import java.util.concurrent.ConcurrentSkipListSet;
import java.util.regex.Pattern;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

/**
 * What was begun and not finished, status {@code aborted}, says so after its name (HTML policy rule 34). A medicine that was
 * stopped was taken for some time, so it stays. The laboratory tables have the word themselves
 * ({@code StrictStoppedResultsTest}).
 */
class StrictStoppedStatementsTest {
    private static final String WORD = " (katkestatud)";
    private static final Set<String> LABORATORY = Set.of("ANA", "MANA", "BANA");

    private static String page(Document cda) {
        return String.join("\n", StrictPlannedTest.parts(cda));
    }

    private static Element coded(Element statement, String name) {
        statement
                .selectFirst("> code")
                .attr("displayName", name)
                .select("> originalText")
                .remove();
        return statement;
    }

    @Test
    void onEveryPageAStoppedExaminationHasTheWordAfterItsName() throws Exception {
        var entries = new ConcurrentSkipListSet<String>();
        assertEquals(
                Set.of(),
                StrictPlannedTest.faults(
                        "aborted", "katkestatud", e -> !LABORATORY.contains(StrictPlannedTest.section(e)), entries));
        assertTrue(entries.size() > 60, entries.toString());
        assertTrue(entries.containsAll(Set.of("8.0/epikriis.xsl", "8.0/ambulatoorne.xsl")), entries.toString());
    }

    /**
     * Every page of a document in English or Russian is the page in Estonian, but for the words that the renderer adds:
     * with statements that are stopped, planned, paused, both of the first two, denied or cancelled, one after the other.
     */
    @Test
    void theWordsFollowTheLanguageOfTheDocument() throws Exception {
        var table = new java.util.LinkedHashMap<String, List<String>>();
        String policy = Files.readString(
                Path.of(System.getProperty("forge.cda.reference")).resolveSibling("HTML-POLICY.md"));
        var row = Pattern.compile("(?m)^ +\\| `([^`]+)` \\| `([^`]+)` \\| `([^`]+)` \\|$")
                .matcher(policy);
        while (row.find()) table.put(row.group(1), List.of(row.group(2), row.group(3)));
        assertEquals(12, table.size(), table.toString());
        // The words of the line for a country are too short to be sought in a whole page: one is a single Russian
        // letter.
        // Its own tests read them on the page; here the policy says the same.
        assertEquals(List.of("Coding missing", "Код отсутствует"), table.remove("Kood puudub"));
        assertEquals(List.of("from", "с"), table.remove("alates"));
        assertEquals(List.of("until", "до"), table.remove("kuni"));
        // Beside a result whose range is not the normal one.
        table.put("[võrdlemata]", List.of("[not compared]", "[не сравнивалось]"));
        var faults = new ConcurrentSkipListSet<String>();
        var seen = new ConcurrentSkipListSet<String>();
        // Three documents of each page. The certificates have a published page for each language.
        var number = new HashMap<String, Integer>();
        var samples = StrictPlannedTest.samples().stream()
                .filter(sample -> !sample.entry().endsWith("/certificatemain.xsl"))
                .filter(sample -> number.merge(sample.entry(), 1, Integer::sum) <= 3)
                .toList();
        samples.parallelStream().forEach(sample -> {
            var ways = List.of("aborted", "INT", "held", "INT aborted", "cancelled", "", "denied", "INT");
            try {
                var cda = StrictPlannedTest.parsed(sample.cda());
                if (cda.select("ClinicalDocument > languageCode").isEmpty()) return;
                int place = 0;
                for (Element e : cda.select("structuredBody :is(act, encounter, procedure, observation)")) {
                    if (e.closest("text") != null) continue;
                    String how = ways.get(place++ % ways.size());
                    if (how.startsWith("INT")) e.attr("moodCode", "INT");
                    if (how.equals("denied")) e.attr("negationInd", "true");
                    else if (!how.isEmpty() && !how.equals("INT")) StrictPlannedTest.status(e, how.replace("INT ", ""));
                }
                var pages = new ArrayList<String>();
                for (String language : List.of("EST", "ENG", "RUS")) {
                    cda.select("ClinicalDocument > languageCode").attr("code", language);
                    pages.add(page(cda).replaceAll(OF_THE_LANGUAGE, ""));
                }
                for (int i = 1; i < 3; i++) {
                    String page = pages.get(i);
                    for (var line : table.entrySet().stream()
                            .sorted(Comparator.comparing(l -> -l.getKey().length()))
                            .toList()) {
                        String word = line.getValue().get(i - 1);
                        // A whole sentence never comes from the document.
                        if (line.getKey().endsWith(".") && page.contains(line.getKey()))
                            faults.add(sample.entry() + " " + sample.name() + " " + i + " has " + line.getKey());
                        if (page.contains(word)) seen.add(word + " " + family(sample.entry()));
                        page = page.replace(word, line.getKey());
                    }
                    var words = i == 1 ? StrictParts.Words.ENG : StrictParts.Words.RUS;
                    page = page.replace(words.topLine, StrictParts.Words.EST.topLine)
                            .replace(words.part, StrictParts.Words.EST.part);
                    if (!page.equals(pages.get(0)))
                        faults.add(sample.entry() + " " + sample.name() + " " + i + " " + first(pages.get(0), page));
                }
            } catch (Exception ex) {
                faults.add(sample.entry() + " " + sample.name() + " " + ex);
            }
        });
        assertEquals(Set.of(), faults);
        for (String family : List.of("general", "dental", "ambulance", "other"))
            for (String word : List.of("stopped", "planned", "прервано", "запланировано"))
                assertTrue(seen.contains(word + " " + family), word + " " + family + " " + seen);
        for (String word : List.of(
                "suspended dental",
                "The text is shown as it is in the document. general",
                "The text is shown as it is in the document. ambulance"))
            assertTrue(seen.contains(word), word + " " + seen);
    }

    /** The language itself, and two sentences of other rules, which have tests of their own. */
    private static final String OF_THE_LANGUAGE = "(?m)(?<=Dokumendi keel:?\\s)\\s*\\S+$"
            + "|Ei ole riiklikult määratletud|Not defined nationally|Не определено на национальном уровне"
            + "|^(Dokumendis võib olla|The document may have|В документе могут быть) .*$";

    private static String family(String entry) {
        return entry.contains("/hamba")
                ? "dental"
                : entry.endsWith("/elustamine.xsl") ? "ambulance" : entry.endsWith("/main.xsl") ? "general" : "other";
    }

    private static String first(String one, String other) {
        int i = 0;
        while (i < Math.min(one.length(), other.length()) && one.charAt(i) == other.charAt(i)) i++;
        int from = Math.max(0, i - 60);
        return "[" + one.substring(from, Math.min(one.length(), i + 60)) + "] ["
                + other.substring(from, Math.min(other.length(), i + 60)) + "]";
    }

    /** Every visit, finding, diagnosis and act of every document of the general page, except the ones with rules of their own. */
    @Test
    void theGeneralPageSaysItOfEveryStatement() throws Exception {
        var faults = new ConcurrentSkipListSet<String>();
        var kinds = new ConcurrentSkipListSet<String>();
        StrictPlannedTest.samples().parallelStream()
                .filter(sample ->
                        sample.entry().endsWith("main.xsl") && !sample.entry().endsWith("certificatemain.xsl"))
                .forEach(sample -> {
                    try {
                        var cda = StrictPlannedTest.parsed(sample.cda());
                        String type = cda.select("ClinicalDocument > code").attr("code");
                        if (!cda.select("section > code[code^=DENT]").isEmpty()
                                || type.equals("57016-8")
                                || type.equals("88")
                                || type.startsWith("18")) return;
                        int number = 0;
                        for (Element e : cda.select("structuredBody :is(act, encounter, procedure, observation)")) {
                            String in = StrictPlannedTest.section(e);
                            Element code = e.selectFirst("> code");
                            if (LABORATORY.contains(in)
                                    || Set.of("IMM", "11369-6", "DIR", "REF", "ALL")
                                            .contains(in)
                                    || e.closest("text") != null
                                    || e.closest("substanceAdministration") != null
                                    || code == null
                                    || code.attr("displayName").isBlank()
                                    || code.attr("code").equals("171074006")
                                    || !e.select("> value[codeSystem^=1.3.6.1.4.1.28284.6.2.1.13.]")
                                            .isEmpty()
                                    || !e.attr("moodCode").equals("EVN")
                                    || !e.attr("nullFlavor").isBlank()
                                    || e.hasAttr("negationInd")
                                    || !e.select("> value[nullFlavor]").isEmpty()
                                    || !e.parents()
                                            .select("[negationInd], [nullFlavor]")
                                            .isEmpty()) continue;
                            coded(e, "Zq" + ++number + "qZ");
                            StrictPlannedTest.status(e, "aborted");
                            kinds.add(e.normalName());
                        }
                        String page = page(cda);
                        for (int i = 1; i <= number; i++)
                            if (!Pattern.compile("Zq" + i + "qZ" + Pattern.quote(WORD))
                                    .matcher(page)
                                    .find())
                                faults.add(sample.entry() + " " + sample.name() + " " + i + " of " + number + " "
                                        + cda.select("[displayName=Zq" + i + "qZ]")
                                                .parents()
                                                .first()
                                                .normalName() + " in "
                                        + StrictPlannedTest.section(cda.selectFirst("[displayName=Zq" + i + "qZ]")));
                        if (page.contains(WORD + WORD)) faults.add(sample.entry() + " " + sample.name() + " twice");
                    } catch (Exception ex) {
                        faults.add(sample.entry() + " " + sample.name() + " " + ex);
                    }
                });
        assertEquals(Set.of(), faults);
        assertEquals(Set.of("act", "encounter", "observation", "procedure"), kinds);
    }

    /** A diagnosis has the word after its name, and a stopped diagnosis does not lend it to the next one. */
    @ParameterizedTest
    @ValueSource(
            strings = {"9.0/main.xsl", "5.1/epikriis.xsl", "8.1/epikriis.xsl", "9.0/ambulatoorne.xsl", "8.0/tsk_t.xsl"})
    void aStoppedDiagnosisHasTheWord(String entry) throws Exception {
        for (var sample : StrictPlannedTest.samples()) {
            if (!sample.entry().equals(entry)) continue;
            var cda = StrictPlannedTest.parsed(sample.cda());
            var diagnoses = cda.select(
                    "structuredBody observation > value[codeSystem=1.3.6.1.4.1.28284.6.2.1.13.3][displayName]");
            if (diagnoses.size() < 2) continue;
            for (int i = 0; i < diagnoses.size(); i++)
                diagnoses
                        .get(i)
                        .attr("displayName", "Zq" + i + "qZ")
                        .select("originalText")
                        .remove();
            StrictPlannedTest.status(diagnoses.get(0).parent(), "aborted");
            String page = page(cda);
            assertTrue(page.contains("Zq0qZ" + WORD), entry + " " + page);
            assertFalse(
                    page.matches("(?s).*Zq0qZ(?! \\(katkestatud\\)).*") || page.contains(WORD + WORD),
                    entry + " " + page);
            assertFalse(page.contains("Diagnoos" + WORD), entry + " " + page);
            assertFalse(page.matches("(?s).*Zq[1-9]\\d*qZ \\(katkestatud.*"), entry + " " + page);
            return;
        }
        throw new AssertionError(entry);
    }

    /** One that is paused may go on, and the page never said so either. */
    @ParameterizedTest
    @ValueSource(strings = {"held", "suspended", "active", "completed"})
    void whatIsNotStoppedStays(String status) throws Exception {
        for (String entry : List.of("9.0/main.xsl", "8.1/epikriis.xsl")) {
            String page = StrictPlannedTest.surgery(entry, e -> StrictPlannedTest.status(e, status));
            assertTrue(
                    page.contains("Zoperatsioon") && !page.matches("(?s).*(katkestatud|peatatud).*"),
                    entry + " " + page);
        }
    }

    /** By a mood that is no plan of its own; a plan (INT) that was stopped has the words of rule 32. */
    @Test
    void whatWasPlannedAndStoppedHasBothWordsInOneBracket() throws Exception {
        for (String entry : List.of("9.0/main.xsl", "8.1/epikriis.xsl")) {
            String page = StrictPlannedTest.surgery(entry, e -> {
                e.attr("moodCode", "DEF");
                StrictPlannedTest.status(e, "aborted");
            });
            assertTrue(page.contains("Zoperatsioon (planeeritud, katkestatud)"), entry + " " + page);
            assertFalse(page.contains(") ("), entry + " " + page);
        }
    }

    /** A stopped medicine was taken for some time. */
    @Test
    void aStoppedMedicineStays() throws Exception {
        int medicines = 0;
        for (var sample : StrictPlannedTest.samples()) {
            // The ambulance card says it of a medicine too: there it is one injection.
            if (sample.entry().endsWith("elustamine.xsl")) continue;
            var cda = StrictPlannedTest.parsed(sample.cda());
            var doses = cda.select("section:not(:has(> code[code=IMM], > code[code=11369-6])) substanceAdministration");
            if (!cda.select("section > code[code^=DENT]").isEmpty() || doses.isEmpty()) continue;
            medicines += doses.size();
            doses.forEach(e -> StrictPlannedTest.status(e, "aborted"));
            assertFalse(page(cda).contains("(katkestatud)"), sample.entry() + " " + sample.name());
        }
        assertTrue(medicines > 500, "" + medicines);
    }

    /** The page of an infection says itself that the preventive treatment was stopped. */
    @Test
    void aStoppedPreventiveTreatmentIsAsPublished() throws Exception {
        byte[] notice = Files.readAllBytes(
                Path.of(System.getProperty("forge.cda.samples"), "notice", "CDA_NAKIS_Nakkushaige_teatis.xml"));
        for (String entry : List.of("8.0/main.xsl", "9.0/main.xsl")) {
            var cda = StrictPlannedTest.parsed(StrictEvidence.naming(notice, entry));
            Element treatment = cda.selectFirst("procedure:has(> code[code=171074006])");
            assertFalse(page(cda).contains("atkesta"), entry);
            StrictPlannedTest.status(treatment, "aborted");
            String page = page(cda);
            assertTrue(page.contains("Katkestas") && !page.contains("katkestatud"), entry + " " + page);
        }
    }
}
