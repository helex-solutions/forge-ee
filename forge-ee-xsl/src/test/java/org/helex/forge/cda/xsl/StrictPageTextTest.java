package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;
import java.util.stream.Stream;
import org.jsoup.Jsoup;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

/**
 * Everything a reader can see on the published page is on the strict page. The page is what headless Chrome drew
 * ({@code scripts/cda/page-text-baseline.py}): the text on screen after the page's scripts ran, and the text it hides
 * until a click or in print, without its print and navigation controls. The catalogue has no part in it, so a site
 * wrongly classified DROP fails here. What an entry does leave out is declared in {@code strict-pages/*.tsv}; such a line
 * excuses every occurrence of its text.
 *
 * <p>It compares pieces of text and nothing else. It does not see titles, tooltips, line breaks, order or place: a value
 * moved to another row passes. {@link StrictEvidence#compare} sees order, and the draft references place.
 */
class StrictPageTextTest {
    /** Stands where a piece was found, so that one place on the strict page answers for one place on the page. */
    private static final String FOUND = "\u0000";

    private static Path root() throws Exception {
        return Path.of(StrictPageTextTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
    }

    private static StrictPages pages() throws Exception {
        return new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root());
    }

    @Test
    void everythingThePublishedPageShowsIsOnTheStrictPage() throws Exception {
        var json = new ObjectMapper();
        StrictPages pages = pages();
        List<String> failures = new ArrayList<>();
        Map<String, Set<String>> stale = new java.util.TreeMap<>();
        pages.missing.forEach((entry, texts) -> stale.put(entry, new TreeSet<>(texts.keySet())));
        pages.spaced.forEach((entry, texts) ->
                stale.computeIfAbsent(entry, k -> new TreeSet<>()).addAll(texts.keySet()));
        for (StrictPages.Page page : pages.pages) {
            JsonNode baseline = json.readTree(
                    root().resolve("baseline/" + page.name() + ".json").toFile());
            byte[] cda = page.cda();
            if (!StrictPages.digest(StrictPages.published(cda))
                    .equals(baseline.get("pageTextSha256").asString())) {
                failures.add(page.name() + ": the published page changed since its baseline was captured");
                continue;
            }
            var result = CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS);
            assertEquals(page.entry(), result.entry());
            List<String> pieces = new ArrayList<>();
            for (String part : new String[] {"text", "hidden"})
                for (JsonNode piece : baseline.get(part)) {
                    String text = piece.asString();
                    String withSpace =
                            pages.spaced.getOrDefault(page.entry(), Map.of()).get(text);
                    if (withSpace != null) stale.get(page.entry()).remove(text);
                    pieces.add(withSpace == null ? text : withSpace);
                }
            assertTrue(pieces.size() > 20, page.name() + ": the baseline holds a page");
            Map<String, String> declared = pages.missing.getOrDefault(page.entry(), Map.of());
            for (String piece :
                    absent(pieces, unraised(Jsoup.parse(result.html()).body().text(), pieces))) {
                String line = declared.keySet().stream()
                        .filter(text -> covers(text, piece))
                        .findFirst()
                        .orElse(null);
                if (line != null) stale.get(page.entry()).remove(line);
                else failures.add(page.name() + ": " + piece);
            }
        }
        stale.forEach((entry, texts) -> {
            for (String text : texts) failures.add(entry + ": declared missing, but is not: " + text);
        });
        assertTrue(failures.isEmpty(), failures.size() + " difference(s):\n" + String.join("\n", failures));
    }

    /**
     * The text with the raised and lowered characters that stand for a lost mark (HTML policy rule 33) as the published
     * page has them. Those that the published page has itself stay, so that neither can stand for the other there.
     */
    static String unraised(String text, List<String> published) {
        String raised = "⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻₀₁₂₃₄₅₆₇₈₉₊₋", plain = "0123456789+-0123456789+-";
        StringBuilder out = new StringBuilder(text);
        for (int i = 0; i < out.length(); i++) {
            int at = raised.indexOf(out.charAt(i));
            if (at >= 0 && published.stream().noneMatch(p -> p.indexOf(raised.charAt(at)) >= 0))
                out.setCharAt(i, plain.charAt(at));
        }
        return out.toString();
    }

    @Test
    void onlyARaisedOrLoweredCharacterOfOursIsTheSameText() {
        assertEquals("109/L H2O", unraised("10⁹/L H₂O", List.of("109/L")));
        assertEquals("10⁹/L", unraised("10⁹/L", List.of("10⁹/L")));
        assertEquals(List.of("109/L"), absent(List.of("109/L"), unraised("108/L 10½/L", List.of("109/L"))));
    }

    private static boolean covers(String declared, String piece) {
        return declared.endsWith("*")
                ? piece.startsWith(declared.substring(0, declared.length() - 1))
                : piece.equals(declared);
    }

    /**
     * The pieces the text does not hold, each place in the text answering for one piece. The longest are looked for
     * first, so that a short one ("1") cannot take a place out of a longer one.
     */
    static List<String> absent(List<String> pieces, String text) {
        String left = spaced(text);
        List<String> out = new ArrayList<>();
        List<String> longestFirst = new ArrayList<>(pieces);
        longestFirst.sort(Comparator.comparingInt(String::length).reversed());
        for (String piece : longestFirst) {
            int at = find(left, spaced(piece));
            if (at < 0) out.add(piece);
            else
                left = left.substring(0, at)
                        + FOUND
                        + left.substring(at + spaced(piece).length());
        }
        return out;
    }

    /** The first place of the piece that does not start or end inside a word or a number. */
    private static int find(String text, String piece) {
        for (int at = text.indexOf(piece); at >= 0; at = text.indexOf(piece, at + 1)) {
            int end = at + piece.length();
            boolean starts = at == 0
                    || !Character.isLetterOrDigit(text.charAt(at - 1))
                    || !Character.isLetterOrDigit(piece.charAt(0));
            boolean ends = end == text.length()
                    || !Character.isLetterOrDigit(text.charAt(end))
                    || !Character.isLetterOrDigit(piece.charAt(piece.length() - 1));
            if (starts && ends) return at;
        }
        return -1;
    }

    /**
     * White space as the capture writes it: Python's split() takes a no-break space for a space, as here. The parser
     * that reads the strict page leaves out soft hyphens, which the page itself keeps.
     */
    private static String spaced(String text) {
        return text.replace("\u00ad", "").replaceAll("[\\s\\p{Z}]+", " ").strip();
    }

    @Test
    void aMissingRepeatedOrPartialPieceIsAbsent() {
        assertEquals(List.of(), absent(List.of("Kaalium", "4,1", "mmol/L"), "Kaalium 4,1\u00a0(!) mmol/L"));
        assertEquals(List.of("Naatrium"), absent(List.of("Kaalium", "Naatrium"), "Kaalium 4,1"));
        // Shown twice on the page and once here.
        assertEquals(List.of("negatiivne"), absent(List.of("negatiivne", "negatiivne"), "A negatiivne B"));
        // Inside another word or number, or inside a longer piece, is not there.
        assertEquals(List.of("1"), absent(List.of("1"), "11 x1"));
        assertEquals(List.of("12"), absent(List.of("12", "Digoksiin 12 mg"), "Digoksiin 12 mg"));
    }

    @Test
    void everyListedPageHasABaselineAndNoOtherDoes() throws Exception {
        StrictPages pages = pages();
        Set<String> listed = new TreeSet<>();
        Set<String> entries = new HashSet<>();
        for (StrictPages.Page page : pages.pages) {
            assertTrue(listed.add(page.name()), page.name() + " is listed twice");
            entries.add(page.entry());
        }
        Set<String> recorded = new TreeSet<>();
        try (Stream<Path> files = Files.list(root().resolve("baseline"))) {
            files.forEach(f -> recorded.add(f.getFileName().toString().replaceFirst("\\.json$", "")));
        }
        assertEquals(listed, recorded);
        assertEquals(
                new TreeSet<>(StrictCatalogue.pinned().entries().keySet()),
                new TreeSet<>(entries),
                "every catalogued entry has a page to compare");
        assertTrue(entries.containsAll(pages.missing.keySet()), "a missing line names an entry without a page");
    }
}
