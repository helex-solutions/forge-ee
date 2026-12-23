package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.List;
import java.util.TreeSet;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.junit.jupiter.api.Test;

/**
 * Every value stands under the heading it has on the published screen, also where the document has no alternative code or
 * more than one: strict shows that column, which the screen hides (HTML policy rule 15).
 */
class StrictColumnsTest {
    /** The start of an element name; some documents write a prefix before every name. */
    private static final String PREFIX = "(?:[\\w.-]+:)?";

    private static final String TRANSLATION =
            "(?s)<" + PREFIX + "translation\\b[^>]*?(/>|>.*?</" + PREFIX + "translation>)";
    private static final Pattern EXAMINATIONS =
            Pattern.compile("(?s)\"PAT_PROC\".*?(<" + PREFIX + "entry\\b.*?)</" + PREFIX + "section>");

    @Test
    void everyValueStandsUnderTheHeadingItHasOnTheScreen() throws Exception {
        for (StrictPages.Page page : pages()) {
            String cda = new String(page.cda(), StandardCharsets.UTF_8);
            for (String variant :
                    List.of(cda, cda.replaceAll(TRANSLATION, ""), cda.replaceAll("(" + TRANSLATION + ")", "$1$1")))
                StrictEvidence.compareColumns(page.entry(), variant.getBytes(StandardCharsets.UTF_8));
        }
    }

    /**
     * The pages of many versions give the cells of a pathology examination with neither an alternative code nor a coded
     * result a rowspan of 0, which spans every later row and pushes the next examination out of the table. Strict gives
     * the examination a row of its own (HTML policy rule 16), and its other values stand where the screen has them.
     */
    @Test
    void aPathologyExaminationWithoutCodeAndResultHasARowOfItsOwn() throws Exception {
        var withZero = new TreeSet<String>();
        for (StrictPages.Page page : pages()) {
            String cda = new String(page.cda(), StandardCharsets.UTF_8);
            if (!cda.contains("\"PAT_PROC\"")) continue;
            Matcher section = EXAMINATIONS.matcher(cda);
            assertTrue(section.find(), page.name());
            int start = section.start(1);
            int end = section.end(1);
            byte[] bare = (cda.substring(0, start)
                            + cda.substring(start, end)
                                    .replaceAll(TRANSLATION, "")
                                    .replaceAll("<" + PREFIX + "value xsi:type=\"CD\"[^>]*/>", "")
                            + cda.substring(end))
                    .getBytes(StandardCharsets.UTF_8);
            StrictEvidence.compareColumns(page.entry(), bare);
            StrictEvidence.compare(page.entry(), bare, StrictCertificatesTest.corrections(page.entry()));
            if (StrictPages.published(bare).contains("rowspan=\"0\"")) withZero.add(page.entry());
        }
        // The tsk pages have such a row in their lab table alone, which no document here reaches. If their pathology
        // table wrote a 0 too, they would be in the other set and this test would fail.
        var listed = new TreeSet<String>();
        for (String entry : StrictCatalogue.pinned().entries().keySet())
            if (!entry.endsWith("/tsk.xsl")
                    && StrictCatalogue.pinned().entry(entry).records().values().stream()
                            .anyMatch(StrictCatalogue.Record::ownRow)) listed.add(entry);
        assertEquals(listed, withZero);
    }

    /** The versions of the document for which each page leaves out the result and the name of the examination. */
    private static List<Integer> lost(String entry) {
        String version = entry.substring(0, 3);
        String page = entry.substring(4, entry.length() - 4);
        return switch (page) {
            case "epikriis" -> version.compareTo("8.0") < 0 ? List.of(7, 8, 9) : versions(1, 10);
            case "paevaravi" -> List.of(7, 8, 9);
            case "ambulatoorne" -> version.compareTo("8.0") < 0 ? List.of(8, 9) : List.of(8, 9, 10);
            // From 8.0 on the answers read the whole number of the version.
            case "vastusSaatekirjale" -> version.compareTo("8.0") < 0 ? List.of(6, 7, 8, 9) : versions(6, 10);
            default -> version.equals("9.0") ? versions(1, 10) : versions(3, 9);
        };
    }

    private static List<Integer> versions(int first, int last) {
        return java.util.stream.IntStream.rangeClosed(first, last).boxed().toList();
    }

    /**
     * For some versions of the document these pages leave out the coded result of a pathology examination and its name.
     * The product owner decided that strict shows the result for every version, and the name where the row would not say
     * it (HTML policy rules 17 and 18). The examinations have 0 to 3 alternative codes and 1 to 4 results; the first and
     * the last have neither, and are named all the same.
     */
    @Test
    void theCodedPathologyResultAndItsExaminationAreShownForEveryVersionOfTheDocument() throws Exception {
        String examinations = examinations();
        String bare = bare(examinations);
        var results = java.util.regex.Pattern.compile("tulemus [0-9]\\.[0-9]")
                .matcher(examinations)
                .results()
                .map(java.util.regex.MatchResult::group)
                .toList();
        assertEquals(14, results.size());
        var samples = pathologySamples();
        assertEquals(24, samples.size(), samples.keySet().toString());
        var compared = new java.util.HashSet<String>();
        for (var sample : samples.entrySet()) {
            String entry = sample.getKey();
            for (int version = 1; version <= 10; version++) {
                String where = entry + ", version " + version;
                byte[] cda = with(sample.getValue(), bare + examinations + bare, entry, version);
                boolean lost = lost(entry).contains(version);
                var published = org.jsoup.Jsoup.parse(StrictPages.published(cda));
                for (String heading : List.of(StrictEvidence.RESULT, StrictEvidence.EXAMINATION))
                    assertEquals(
                            lost ? 0 : 1,
                            StrictEvidence.pathologyHeading(published, heading).size(),
                            where + ": " + heading);
                var strict = strict(cda);
                assertEquals(results, texts(strict, StrictEvidence.RESULT), where);
                if (lost)
                    assertEquals(
                            java.util.Collections.nCopies(4, "Günekotsütoloogiline uuring"),
                            texts(strict, StrictEvidence.EXAMINATION),
                            where);
                var table = strict.selectFirst(StrictEvidence.PATHOLOGY);
                var widths = StrictEvidence.widths(table);
                var rows = table.select("> tr, > thead > tr, > tbody > tr");
                for (int i = 1; i < rows.size(); i++)
                    if (!rows.get(i).children().hasAttr("colspan"))
                        assertEquals(widths.get(0), widths.get(i), where + ": " + rows.get(i));
                // The rest of the page is the same for every such version: compared once for each kind.
                if (!compared.add(entry + lost)) continue;
                // The oldest lab table of these answers names a result that it does not read (HTML policy rule 26).
                if (entry.matches("[89].*/vastusSaatekirjale\\.xsl") && version < 3) cda = withoutLab(cda);
                StrictEvidence.compareColumns(entry, cda);
                StrictEvidence.compare(entry, cda);
            }
        }
    }

    private static byte[] withoutLab(byte[] cda) {
        var document = org.jsoup.Jsoup.parse(
                new String(cda, java.nio.charset.StandardCharsets.UTF_8), "", org.jsoup.parser.Parser.xmlParser());
        document.outputSettings().prettyPrint(false);
        document.select("component:has(> section > code[code=ANA])").remove();
        return document.outerHtml().getBytes(java.nio.charset.StandardCharsets.UTF_8);
    }

    /** A table whose results all stand in a row that names the examination gets no column for the name. */
    @Test
    void theNameOfTheExaminationHasNoColumnWhereNoneIsNeeded() throws Exception {
        String examinations = examinations();
        String named = examinations.substring(examinations.indexOf("<entry", examinations.indexOf("tulemus 2.1")));
        for (var sample : pathologySamples().entrySet()) {
            String entry = sample.getKey();
            for (String entries : List.of(named, bare(examinations) + named)) {
                var strict = strict(with(sample.getValue(), entries, entry, 8));
                assertEquals(
                        1,
                        StrictEvidence.pathologyHeading(strict, StrictEvidence.RESULT)
                                .size(),
                        entry);
                assertEquals(
                        lost(entry).contains(8) ? 0 : 1,
                        StrictEvidence.pathologyHeading(strict, StrictEvidence.EXAMINATION)
                                .size(),
                        entry);
            }
            // An alternative code without a name does not say what the result is of.
            var strict = strict(with(
                    sample.getValue(),
                    named.replaceAll("(<translation\\b[^>]*?) displayName=\"[^\"]*\"", "$1"),
                    entry,
                    8));
            assertEquals(5, texts(strict, StrictEvidence.EXAMINATION).size(), entry);
        }
    }

    /**
     * The referrals have a switched-off column that says whether the specimen was adequate. The product owner decided
     * that strict shows it when a specimen has the value (HTML policy rule 19).
     */
    @Test
    void theAdequacyOfTheSpecimenIsShownInEveryReferralThatHasIt() throws Exception {
        String event = "(?s)<ext:subjectOf1>.*?</ext:subjectOf1>";
        String examinations = examinations();
        String mixed = examinations.replaceFirst(event, "").replaceFirst("=\"adekvaatne\"", "=\"mitteadekvaatne\"");
        int referrals = 0;
        for (var sample : pathologySamples().entrySet()) {
            String entry = sample.getKey();
            if (!entry.endsWith("/saatekiri.xsl")) continue;
            referrals++;
            for (int version : List.of(1, 2, 3, 9, 10)) {
                String where = entry + ", version " + version;
                byte[] cda = with(sample.getValue(), mixed, entry, version);
                var strict = strict(cda);
                assertEquals(
                        List.of(
                                "mitteadekvaatne",
                                "adekvaatne",
                                "adekvaatne",
                                "adekvaatne",
                                "adekvaatne",
                                "adekvaatne"),
                        texts(strict, StrictEvidence.ADEQUACY),
                        where);
                var headings = strict.select(StrictEvidence.PATHOLOGY + " th").eachText();
                int at = headings.indexOf(StrictEvidence.ADEQUACY);
                assertEquals(
                        List.of("Proovimaterjal", StrictEvidence.ADEQUACY, StrictEvidence.RESULT),
                        headings.subList(at - 1, at + 2),
                        where);
                assertEquals(14, texts(strict, StrictEvidence.RESULT).size(), where);
                StrictEvidence.compareColumns(entry, cda);
                StrictEvidence.compare(entry, cda);
                var other = strict(with(
                        sample.getValue(), mixed.replaceAll("6\\.2\\.1\\.271\\.[0-9]+", "6.2.9.9.1"), entry, version));
                assertEquals(6, texts(other, StrictEvidence.ADEQUACY).size(), where + ", another code list");
                var none = strict(with(sample.getValue(), examinations.replaceAll(event, ""), entry, version));
                assertEquals(List.of(), StrictEvidence.pathologyHeading(none, StrictEvidence.ADEQUACY), where);
            }
        }
        assertEquals(7, referrals);
    }

    /**
     * A result, an adequacy or an examination that the document gives as a code without a name: an empty cell would read
     * as none given, so the unprocessable words stand there (HTML policy rules 17 to 20). Each is counted once.
     */
    @Test
    void aValueWithoutANameIsNotAnEmptyCell() throws Exception {
        String words = StrictParts.Words.EST.part;
        String examinations = examinations();
        String unnamed = examinations
                .replaceAll(" displayName=\"tulemus [1-9]\\.1\"", "")
                .replaceAll("displayName=\"tulemus 4\\.2\"", "displayName=\" \"");
        long results = java.util.regex.Pattern.compile("tulemus [1-9]\\.1|tulemus 4\\.2")
                .matcher(examinations)
                .results()
                .count();
        assertTrue(results >= 4, "results on a first row, a middle row and a last one");
        String bare = bare(examinations);
        String nameless = bare.replace(" displayName=\"Günekotsütoloogiline uuring\"", "");
        assertTrue(!nameless.equals(bare));
        String unknown = examinations.replaceFirst(" displayName=\"adekvaatne\"", "");
        assertTrue(!unknown.equals(examinations));
        for (var sample : pathologySamples().entrySet()) {
            String entry = sample.getKey();
            for (int version : List.of(2, 5, 8)) {
                String where = entry + ", version " + version;
                var whole = strict(with(sample.getValue(), examinations + bare, entry, version));
                var page = CdaStylesheets.renderStrict(
                        with(sample.getValue(), unnamed + bare, entry, version), StrictEvidence.OPTIONS);
                // The page of an old answer has more parts that cannot be shown, whatever the names are.
                long others = CdaStylesheets.renderStrict(
                                with(sample.getValue(), examinations + bare, entry, version), StrictEvidence.OPTIONS)
                        .unprocessedParts();
                assertTrue(others == 0 || version == 2 && entry.matches("[89].*/vastusSaatekirjale.xsl"), where);
                assertEquals(results + others, page.unprocessedParts(), where);
                var expected = texts(whole, StrictEvidence.RESULT).stream()
                        .map(text -> text.matches("tulemus ([1-9]\\.1|4\\.2)") ? words : text)
                        .toList();
                var shown = org.jsoup.Jsoup.parse(page.html());
                assertEquals(expected, texts(shown, StrictEvidence.RESULT), where);
                shown.body().child(0).remove();
                if (others > 0) whole.body().child(0).remove();
                assertEquals(
                        whole.body()
                                .text()
                                .replaceAll(
                                        "tulemus ([1-9]\\.1|4\\.2)", java.util.regex.Matcher.quoteReplacement(words)),
                        shown.body().text(),
                        where);

                if (lost(entry).contains(version)) {
                    var names = strict(with(sample.getValue(), examinations + nameless, entry, version));
                    var column = texts(names, StrictEvidence.EXAMINATION);
                    assertEquals(words, column.get(column.size() - 1), where);
                    assertEquals(1, java.util.Collections.frequency(column, words), where);
                }
                if (entry.endsWith("/saatekiri.xsl")) {
                    var adequacy =
                            texts(strict(with(sample.getValue(), unknown, entry, version)), StrictEvidence.ADEQUACY);
                    assertEquals(words, adequacy.get(0), where);
                    assertEquals(1, java.util.Collections.frequency(adequacy, words), where);
                }
            }
        }
    }

    private static org.jsoup.nodes.Document strict(byte[] cda) throws Exception {
        return org.jsoup.Jsoup.parse(
                CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html());
    }

    private static List<String> texts(org.jsoup.nodes.Document html, String heading) {
        return StrictEvidence.pathologyValues(html, heading).stream()
                .map(org.jsoup.nodes.Element::text)
                .toList();
    }

    /** The document as one of this version, with these examinations in place of its own. */
    private static String withoutLab(String cda) {
        int code = cda.indexOf("code=\"ANA\" codeSystem=\"1.3.6.1.4.1.28284.6.2.2.11.");
        if (code < 0) return cda;
        String end = "</component>";
        return cda.substring(0, cda.lastIndexOf("<component", cda.lastIndexOf("<section", code)))
                + cda.substring(cda.indexOf(end, cda.indexOf("</section>", code)) + end.length());
    }

    private static byte[] with(String cda, String examinations, String entry, int version) {
        // Pathology is meant here. The lab tables of the first documents and answers do not read all results of the
        // newer ones, and say so.
        if (entry.matches("[67]\\.0/vastusSaatekirjale\\.xsl|.*/paevaravi\\.xsl")) cda = withoutLab(cda);
        var document =
                org.jsoup.Jsoup.parse(cda.replace(entries(cda), examinations), "", org.jsoup.parser.Parser.xmlParser());
        // The 9.0 referral means to choose by the type of the document, so its versions take turns as each type.
        if (entry.equals("9.0/saatekiri.xsl"))
            document.selectFirst("ClinicalDocument > code")
                    .attr("code", List.of("63.1", "63.5", "63.6", "63.7").get(version % 4));
        // The older pages read the last digit alone, so version 10 is drawn as an old one too.
        if (version % 10 < 5) StrictDatedTest.date(document);
        return StrictVisitsAndAnswersTest.versioned(document, entry, version);
    }

    /** The first examination without its codes and results. */
    private static String bare(String examinations) {
        return examinations
                .substring(0, examinations.indexOf("</entry>") + 8)
                .replaceAll(TRANSLATION, "")
                .replaceAll("<value xsi:type=\"CD\"[^>]*/>", "");
    }

    private static String examinations() throws Exception {
        for (StrictPages.Page page : pages())
            if (page.name().endsWith("synthetic_answer_pathology"))
                return entries(new String(page.cda(), StandardCharsets.UTF_8));
        throw new AssertionError("no synthetic pathology examinations");
    }

    /** One document with a pathology section for each page that does not show its result for every version. */
    private static java.util.Map<String, String> pathologySamples() throws Exception {
        var samples = new java.util.TreeMap<String, String>();
        for (StrictPages.Page page : pages()) {
            if (page.name().endsWith("synthetic_answer_pathology")) continue;
            String cda = new String(page.cda(), StandardCharsets.UTF_8);
            if (cda.contains("\"PAT_PROC\"")
                    && StrictCatalogue.pinned().entry(page.entry()).records().values().stream()
                            .anyMatch(r -> r.action() == StrictCatalogue.Action.ALWAYS))
                samples.putIfAbsent(page.entry(), cda);
        }
        // No published sample of the 9.0 referral has a pathology section.
        String older = samples.get("8.2/saatekiri.xsl");
        samples.put(
                "9.0/saatekiri.xsl",
                new String(
                        StrictEvidence.naming(older.getBytes(StandardCharsets.UTF_8), "9.0/saatekiri.xsl"),
                        StandardCharsets.UTF_8));
        return samples;
    }

    /** The examinations of the document's pathology section. */
    private static String entries(String cda) {
        int start = cda.indexOf("<entry", cda.indexOf("\"PAT_PROC\""));
        return cda.substring(start, cda.lastIndexOf("</entry>", cda.indexOf("</section>", start)) + 8);
    }

    private static List<StrictPages.Page> pages() throws Exception {
        Path root = Path.of(StrictColumnsTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
        // The module of elustamine.xsl adds cells the published page lacks: StrictResuscitationTest compares its rows.
        // Before its script runs, tsk_t.xsl holds templates and no value: StrictTskTTest has the drawn page.
        return new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root)
                .pages.stream()
                        .filter(page -> !page.entry().endsWith("/tsk_t.xsl"))
                        .filter(page -> !page.entry().endsWith("/elustamine.xsl"))
                        .toList();
    }
}
