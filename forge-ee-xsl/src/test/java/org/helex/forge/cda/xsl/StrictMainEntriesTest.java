package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentSkipListSet;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.stream.IntStream;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.jsoup.parser.Parser;
import org.junit.jupiter.api.Test;

/**
 * HTML policy rule 30, over every entry of every document of main.xsl and of the dental pages: one entry is denied, unknown, cancelled or in a
 * denied relation. Then it is named once with the words, nothing else of it is shown, and the rest of the page is what
 * it was, each cell in its own column.
 */
class StrictMainEntriesTest {
    private static final String WORDS = "[ei saa töödelda]";
    private static final String STATEMENTS = java.util.stream.Stream.of(
                    "observation", "procedure", "act", "substanceAdministration", "supply", "encounter", "organizer")
            .map(name -> "structuredBody " + name)
            .collect(java.util.stream.Collectors.joining(", "));
    /** What the entry has and nothing else in the document: a word, a number and a date. */
    private static final String SIGNS = "Qq7|7497|17\\.11\\.1937";

    private static final List<String> WAYS = List.of("denied", "unknown", "cancelled", "denied relation");

    /** A question whose yes or no is its negationInd; the lists of the published samples, read one by one. */
    private static final String ANSWERS = "SNOR|TIRED|BRHALTS|VMR|REACH_CECUM|168395004|163151002|278651003|251333000"
            + "|228366006|432415000|762988003|18629005|51481005|278430006|159828007|129429009|69840006|289908002"
            + "|427314002|171074006|416234007|90910008";

    static Document parsed(byte[] cda) {
        var document = Jsoup.parse(new String(cda, StandardCharsets.UTF_8), "", Parser.xmlParser());
        document.outputSettings().prettyPrint(false);
        return document;
    }

    private static Document strict(Document cda) {
        return Jsoup.parse(
                CdaStylesheets.renderStrict(cda.outerHtml().getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS)
                        .html());
    }

    private static Document published(Document cda) {
        return Jsoup.parse(StrictPages.published(cda.outerHtml().getBytes(StandardCharsets.UTF_8)));
    }

    private static Element code(Element e) {
        return e.selectFirst("> code");
    }

    private static String attribute(Element e, String name) {
        return e == null ? "" : e.attr(name).trim();
    }

    /** A yes or no that belongs to the question, on the page or in the list. */
    static boolean answer(Element e) {
        String code = attribute(code(e), "code"), section = attribute(code(e.closest("section")), "code");
        return code.matches(ANSWERS)
                || attribute(code(e), "codeSystem").startsWith("1.3.6.1.4.1.28284.6.2.1.37")
                || e.normalName().equals("procedure") && section.equals("304250009")
                || code.matches("276396009") && e.selectFirst("> methodCode") != null
                || e.selectFirst("> targetSiteCode[code~=36262[67]00]") != null
                        && e.selectFirst("> methodCode") != null;
    }

    /** What an allergy, a contraindication or a vaccination is about: without it the entry above is withheld. */
    private static boolean substance(Element e) {
        return e.normalName().equals("substanceadministration")
                && attribute(code(e.closest("section")), "code").matches("ALL|CIND|IMM")
                && e.parent().parent().is("entry > observation, entry > procedure");
    }

    /** Names, texts, numbers and dates of the entry, each made one that nothing else has; its own name stays. */
    private static void sign(Element statement) {
        for (Element e : statement.getAllElements()) {
            String tag = e.normalName();
            if (tag.equals("code") && e.parent() != statement && e.parent().is("observation, act, procedure, material")
                    || tag.matches("value|width|originaltext|text|name|lotnumbertext|dosequantity|methodcode")) {
                if (e.parent().normalName().equals("code") && e.parent().parent() == statement) continue;
                // A medicine and a vaccine are named by what is given.
                if (e.closest("consumable") != null && e.closest("consumable").parent() == statement) continue;
                if (e.hasAttr("displayName")) e.attr("displayName", "Qq7 " + e.attr("displayName"));
                if (e.hasAttr("value") && !e.attr("value").matches("true|false")) e.attr("value", "7497");
                if (e.childrenSize() == 0 && !e.text().isBlank()) e.text("Qq7 " + e.text());
            }
            if (tag.equals("effectivetime")
                    || tag.matches("low|high") && e.parent().normalName().equals("effectivetime"))
                if (e.attr("value").matches("\\d{4,}([+-]\\d+)?")) e.attr("value", "19371117");
        }
    }

    /** The innermost cells with text, each with its column and the top cell of that column; how often each stands. */
    private static Map<String, Integer> cells(Document page, boolean signed) {
        Document drawn = page.clone();
        drawn.select("div:has(> h3:containsOwn(Dokumendi ülejäänud andmed))").remove();
        chart(drawn).forEach(Element::empty);
        var found = new HashMap<String, Integer>();
        for (Element table : drawn.select("table")) {
            var top = new HashMap<Integer, String>();
            var taken = new HashMap<Integer, Integer>();
            for (Element row : table.select("> tr, > tbody > tr, > thead > tr, > tfoot > tr, > body > tr")) {
                int column = 0;
                boolean mine = row.text().matches(".*(" + SIGNS + ").*");
                for (Element cell : row.select("> td, > th")) {
                    while (taken.getOrDefault(column, 0) > 0) column++;
                    int down = number(cell.attr("rowspan")), wide = number(cell.attr("colspan"));
                    for (int c = column; c < column + wide; c++) taken.put(c, down);
                    String text = cell.selectFirst("table") == null
                            ? cell.text().replace('\u00a0', ' ').trim()
                            : "";
                    // A date that does not exist is on the published page and is words on the strict one.
                    text = text.replaceAll(
                            "\\d\\d\\.(1[3-9]|[2-9]\\d)\\.\\d{4}( \\d\\d:[\\d:]+)?|\\[ei saa töödelda\\]", "?");
                    // The sentence above the text of a section with such an entry.
                    text = text.replace(StrictParts.Words.EST.deniedHere, "")
                            .replace(StrictParts.Words.EST.asWritten, "")
                            .trim();
                    // Words that the strict page has for a vocabulary that was never published.
                    text = text.replaceAll(" ?\\((UNK|NA|NI)\\)", "")
                            .replace("Ei ole riiklikult määratletud", "")
                            .replaceFirst("^(27)? 8\\.0 \\[h\\]$", "8.0 [h]")
                            .trim();
                    String heading = top.getOrDefault(column, "");
                    for (int c = column; c < column + wide; c++) top.putIfAbsent(c, text);
                    // A heading of the entry itself goes with it; the published page of 4.0 has bare numbers for
                    // labels.
                    if (heading.matches(".*(" + SIGNS + ").*|\\d{1,3}|\\?")) heading = "";
                    if (!text.isEmpty() && (signed || !mine || down > 1) && !text.matches(".*(" + SIGNS + ").*"))
                        found.merge(heading + " | " + text, 1, Integer::sum);
                    column += wide;
                }
                taken.replaceAll((c, left) -> left - 1);
            }
        }
        return found;
    }

    /** The 32 places of the chart of the teeth on a dental page, which has the words in the place of a tooth too. */
    private static List<Element> chart(Document page) {
        return page.select("table").stream()
                .filter(table -> table.select("> tbody > tr").size() == 2
                        && table.select("> tbody > tr > td").size() == 32)
                .flatMap(table -> table.select("> tbody > tr > td").stream())
                .toList();
    }

    /** What the chart loses without the words, and whether it has the words for a tooth that the entry names. */
    private static String chart(Document whole, Document page, Element entry) {
        var before = chart(whole);
        var after = chart(page);
        if (before.size() != after.size()) return "a chart of " + after.size();
        Element named = entry;
        while (named != null && named.selectFirst("> targetSiteCode[code~=^L?[1-8][1-8]$]") == null)
            named = named.parent();
        boolean marked = after.isEmpty() || named == null;
        for (int i = 0; i < after.size(); i++) {
            String was = before.get(i).html(), is = after.get(i).html();
            if (!was.equals(is) && !after.get(i).text().contains(WORDS))
                return "the place " + after.get(i).text();
            marked |= !was.equals(is);
        }
        return marked ? "" : "no place for " + named.select("> targetSiteCode").eachAttr("code");
    }

    private static int number(String span) {
        return span.matches("[1-9]\\d*") ? Integer.parseInt(span) : 1;
    }

    /** What the first has more of than the second. */
    private static List<String> more(Map<String, Integer> first, Map<String, Integer> second) {
        var left = new ArrayList<String>();
        first.forEach((cell, count) -> {
            if (count > second.getOrDefault(cell, 0)) left.add(cell);
        });
        return left;
    }

    /** Whether the words of the cell stand in this order in the text. */
    private static boolean within(String cell, String text) {
        int at = 0;
        String[] words = cell.replaceFirst("^.*? \\| /?", "").split("[ ;,/]+");
        for (String word : text.split("[ ;,/]+")) if (at < words.length && words[at].equals(word)) at++;
        return at == words.length || words.length == 0;
    }

    /** How often the page says that there is no information, or no allergy: it may not say so of a denied entry. */
    private static int nothing(Document page) {
        Document drawn = page.clone();
        drawn.select("div:has(> h3:containsOwn(Dokumendi ülejäänud andmed))").remove();
        return drawn.text().split("(?iu)puudu").length;
    }

    private static Element list(Document page) {
        return page.selectFirst("div:has(> h3:containsOwn(Dokumendi ülejäänud andmed))");
    }

    /** The items with the words, by the name before them. */
    private static Map<String, Integer> named(Document page) {
        var names = new LinkedHashMap<String, Integer>();
        Element list = list(page);
        if (list != null)
            for (Element item : list.select("li"))
                if (item.ownText().contains(WORDS)
                        || item.select("> span").text().contains(WORDS))
                    names.merge(item.select("> b").text(), 1, Integer::sum);
        return names;
    }

    private static boolean change(Element e, String way) {
        switch (way) {
            case "denied" -> e.attr("negationInd", "true");
            case "unknown" -> e.removeAttr("negationInd").attr("nullFlavor", "UNK");
            case "cancelled" -> {
                e.select("> statusCode").remove();
                e.appendElement("statusCode").attr("code", "cancelled");
            }
            default -> {
                if (!e.parent().normalName().equals("entryrelationship")) return false;
                e.parent().attr("negationInd", "true");
            }
        }
        return true;
    }

    /** What is wrong with the pages of this document when each of its entries in turn is no fact. */
    static List<String> wrong(String entry, String name, byte[] document, AtomicInteger seen) {
        return wrong(entry, name, document, seen, null);
    }

    /** Every entry in every way; or, with the kinds that were taken before, one of each new kind: denied, and in one other way. */
    private static List<String> wrong(
            String entry, String name, byte[] document, AtomicInteger seen, Set<String> taken) {
        byte[] cda;
        try {
            cda = StrictEvidence.naming(document, entry);
        } catch (Exception failure) {
            return List.of(name + " " + failure);
        }
        int count = parsed(cda).select(STATEMENTS).size();
        var wrong = new ConcurrentSkipListSet<String>();
        var kinds = new LinkedHashMap<String, Integer>();
        var entries = parsed(cda).select(STATEMENTS);
        for (int i = 0; i < count; i++) {
            Element e = entries.get(i), over = e.parent().parent();
            String kind = entry + " " + attribute(code(e.closest("section")), "code") + " " + e.normalName() + " "
                    + attribute(code(e), "code") + " " + attribute(code(over), "code");
            if (taken == null || taken.add(kind)) kinds.put(i + "", i);
        }
        // An ambulance card has two hundred kinds. All of all published samples were run once for the review.
        int step = taken == null ? 1 : Math.ceilDiv(Math.max(1, kinds.size()), 40);
        var chosen = new ArrayList<>(kinds.values());
        IntStream.iterate(0, n -> n < chosen.size(), n -> n + step)
                .parallel()
                .mapToObj(chosen::get)
                .forEach(i -> {
                    Document before = parsed(cda);
                    Element e = before.select(STATEMENTS).get(i);
                    if (answer(e)
                            || attribute(code(e), "code").equals("171258008")
                            || e.attr("negationInd").equals("true")
                            || e.parents().stream()
                                    .anyMatch(p -> p.attr("negationInd").equals("true"))) return;
                    sign(e);
                    // The samples of 1.0 have a vaccination on a day that does not exist, which has the words already.
                    if (substance(e))
                        e.parent().parent().select("> effectiveTime[value]").attr("value", "19371117");
                    Document whole = strict(before);
                    var mixed = whole.select("td, th").stream()
                            .map(cell -> cell.text().replace('\u00a0', ' '))
                            .filter(text -> text.matches(".*(" + SIGNS + ").*"))
                            .toList();
                    for (String way : taken == null ? WAYS : List.of(WAYS.get(0), WAYS.get(1 + i % 3))) {
                        Document after = parsed(before.outerHtml().getBytes(StandardCharsets.UTF_8));
                        Element changed = after.select(STATEMENTS).get(i);
                        if (!change(changed, way)) continue;
                        seen.incrementAndGet();
                        String where = entry + " " + name + " " + i + " "
                                + attribute(code(e.closest("section")), "code") + " " + e.normalName() + " "
                                + attribute(code(e), "code") + " " + way + ": ";
                        try {
                            Document page = strict(after);
                            var shown = java.util.regex.Pattern.compile(".{0,40}(" + SIGNS + ").{0,40}")
                                    .matcher(page.text());
                            // The words stand beside the date of a vaccination.
                            boolean vaccination =
                                    code(e.closest("section")).attr("code").equals("IMM");
                            while (shown.find())
                                if (!(vaccination && shown.group().contains("17.11.1937: [")))
                                    wrong.add(where + "shown: " + shown.group());
                            String place = chart(whole, page, e);
                            if (!place.isEmpty()) wrong.add(where + "in the chart: " + place);
                            var names = named(page);
                            var old = named(whole);
                            int
                                    now =
                                            names.values().stream()
                                                    .mapToInt(Integer::intValue)
                                                    .sum(),
                                    then =
                                            old.values().stream()
                                                    .mapToInt(Integer::intValue)
                                                    .sum();
                            if (now != then + 1) wrong.add(where + "named " + (now - then) + " times " + names);
                            if (names.getOrDefault("", 0) > old.getOrDefault("", 0))
                                wrong.add(where + "words without a name");
                            String own = attribute(code(e), "displayName").replaceAll("\\s+", " ");
                            var fresh = more(names, old);
                            // An assessment or a decision is named by its kind, a result by its analysis.
                            if (!own.isEmpty()
                                    && !substance(e)
                                    && !attribute(code(e), "code").equals("ANA")
                                    && !attribute(code(e), "codeSystem").endsWith(".6.2.2.5.2")
                                    && fresh.stream().noneMatch(n -> n.contains(own)))
                                wrong.add(where + "named " + fresh + " and not " + own);
                            var added = more(cells(page, true), cells(whole, true));
                            // A cell with several entries has lost the one.
                            added.removeIf(cell -> mixed.stream().anyMatch(text -> within(cell, text)));
                            var lost = more(cells(whole, false), cells(page, true));
                            // The words stand in the cells that had something of the entry, and in no others.
                            if (added.stream()
                                            .filter(cell -> cell.endsWith(" | ?"))
                                            .count()
                                    <= mixed.size() + lost.size()) added.removeIf(cell -> cell.endsWith(" | ?"));
                            // Without its only dose all of a vaccination is withheld.
                            String all = page.text(),
                                    itself = (substance(e) ? e.parent().parent() : e).outerHtml();
                            for (String cell : lost)
                                // The page counts the index from the two numbers of the entry itself.
                                for (String number : cell.replaceFirst("^.*? \\| ", "")
                                        // The number of an analysis stands beside its name, by which the list has it.
                                        .replaceAll("\\b\\d+-\\d - |[\\d.]+ kg/m²", "")
                                        .split("[^\\d.]+")) {
                                    String plain = number.replaceAll("^\\.+|\\.+$", "");
                                    String date = plain.replaceFirst("^(\\d\\d)\\.(\\d\\d)\\.(\\d{4})$", "$3$2$1");
                                    if (!plain.isEmpty() && !itself.contains(date) && !all.contains(plain))
                                        wrong.add(where + "neither on the page nor in the list: " + plain + " of "
                                                + cell);
                                }
                            var texts = cells(page, true).keySet().stream()
                                    .map(cell -> cell.replaceFirst("^.*? \\| ", ""))
                                    .collect(java.util.stream.Collectors.toSet());
                            lost.removeIf(cell -> cell.startsWith(" | ") && texts.contains(cell.substring(3)));
                            if (!added.isEmpty() || !lost.isEmpty()) {
                                // The rest may change only as the published page does for a document without the entry.
                                Document without = parsed(before.outerHtml().getBytes(StandardCharsets.UTF_8));
                                Element gone = without.select(STATEMENTS).get(i);
                                if (substance(gone)) gone = gone.parent().parent();
                                while (gone.parent().is("entry, entryRelationship, component")) gone = gone.parent();
                                gone.remove();
                                Document with = published(before), rest = published(without);
                                added.removeAll(more(cells(rest, true), cells(with, true)));
                                lost.removeAll(more(cells(with, false), cells(rest, true)));
                            }
                            if (!added.isEmpty()) wrong.add(where + "new on the page: " + added);
                            if (!lost.isEmpty()) wrong.add(where + "lost from the page: " + lost);
                            if (nothing(page) > nothing(whole))
                                wrong.add(where + "the page says that there is nothing");
                        } catch (Exception failure) {
                            wrong.add(where + failure);
                        }
                    }
                });
        return List.copyOf(wrong);
    }

    @Test
    void anEntryThatIsNoFactIsNamedOnceAndLeavesTheRest() throws Exception {
        Path root = Path.of(StrictMainEntriesTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
        // Each document once, with the last version that draws it.
        var documents = new LinkedHashMap<String, StrictPages.Page>();
        for (var page : new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root).pages)
            if (page.entry().matches("(1\\.0/[\\d.]+|[2-9]\\.\\d)/(main|hambakaart|hambastaatus)\\.xsl"))
                documents.put(page.document().toString(), page);
        assertTrue(documents.size() > 12, "documents: " + documents.size());
        // A consent has rules of its own, in StrictMainTest.
        documents.keySet().removeIf(document -> document.contains("Tahteavaldus_isikuandmete"));
        var taken = new HashSet<String>();
        var seen = new AtomicInteger();
        var wrong = new ArrayList<String>();
        for (var page : documents.values()) wrong.addAll(wrong(page.entry(), page.name(), page.cda(), seen, taken));
        assertTrue(seen.get() > 400, "entries: " + seen);
        assertEquals("", String.join("\n", wrong));
    }
}
