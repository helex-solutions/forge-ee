package org.helex.forge.cda.xsl;

import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.IdentityHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.function.Function;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.nodes.Element;
import org.jsoup.nodes.Node;
import org.jsoup.nodes.TextNode;

/**
 * Finds the smallest part of a page that holds a whole problem, and puts the place of the unprocessable words there
 * (HTML policy rule 20). It works on the result of the stylesheet before that is written as HTML, and again on the page
 * as a browser reads it: one rule for two trees.
 *
 * <p>Nothing of the part stays: no text, and no attribute but the spans of a cell, by which the other cells of its table
 * keep their headings, and the marker of a reviewed site, which the output never has.
 */
final class StrictParts {
    /** The name after the nonce in the marker of an element that stands for the words. No catalogue record has it. */
    static final String PLACE = "part";

    /** More parts than any page a reader could use has; each one costs time. */
    static final int MAX_PARTS = 10_000;

    /** How often a page is read again after a replacement: once in practice. */
    static final int MAX_PASSES = 20;

    /** How far a problem reaches. */
    enum Reach {
        /** The smallest part round it. */
        PART,
        /** Its line alone, where that part has another line without a problem. */
        LINE,
        /** The table: what is wrong decides where its cells stand. */
        TABLE,
        /** The table or list, where the document has something on it that the page would act on. */
        GROUP,
        /** The element alone, where a rule names it: an answer beside its question. */
        ELEMENT
    }

    /** Something that cannot be shown faithfully, and where. */
    record Problem(Node node, Reach reach) {}

    /** The unprocessable words and the line at the top, in the language of the document. */
    enum Words {
        EST(
                "[ei saa töödelda]",
                "Osa sellest dokumendist ei saanud töödelda. Need kohad on märgitud tekstiga [ei saa töödelda].",
                "katkestatud",
                "planeeritud",
                "Selles jaotises on eitatud või tühistatud kanne.",
                "Tekst on esitatud nii, nagu see on dokumendis."),
        ENG(
                "[cannot be processed]",
                "Parts of this document could not be processed. They are marked [cannot be processed].",
                "stopped",
                "planned",
                "This section has a denied or cancelled entry.",
                "The text is shown as it is in the document."),
        RUS(
                "[не может быть обработано]",
                "Часть этого документа не удалось обработать. Такие места отмечены текстом [не может быть обработано].",
                "прервано",
                "запланировано",
                "В этом разделе есть отрицаемая или отменённая запись.",
                "Текст показан так, как он записан в документе.");

        final String part;
        final String topLine;
        /** What stands in place of a stopped result; {@code strict/status.xsl} has the same word. */
        final String stopped;
        /** What follows the name of an operation, an examination or an analysis that was only planned. */
        final String planned;
        /** What stands above the text of a section with a denied or cancelled entry, before the next sentence. */
        final String deniedHere;
        /** What stands above the text of a section with an entry that gives way. */
        final String asWritten;

        Words(String part, String topLine, String stopped, String planned, String deniedHere, String asWritten) {
            this.part = part;
            this.topLine = topLine;
            this.stopped = stopped;
            this.planned = planned;
            this.deniedHere = deniedHere;
            this.asWritten = asWritten;
        }

        /**
         * Russian for {@code RUS}, English for {@code ENG}, in upper or lower case and with the white space of XML round
         * it, as every module reads the code; Estonian for all else.
         */
        static Words of(String languageCode) {
            String code = languageCode == null
                    ? ""
                    : StrictHtmlReconstructor.asciiLower(languageCode.replaceAll("^[ \\t\\r\\n]+|[ \\t\\r\\n]+$", ""));
            return code.equals("rus") ? RUS : code.equals("eng") ? ENG : EST;
        }
    }

    private static final Set<String> CELLS = Set.of("td", "th");
    private static final Set<String> HEADINGS = Set.of("h1", "h2", "h3", "h4", "h5", "h6");
    private static final Set<String> TABLE_PARTS = Set.of("thead", "tbody", "tfoot", "tr", "col", "colgroup");
    private static final Set<String> LISTS = Set.of("ul", "ol", "dl");

    /** What makes a cell one of the layout, which holds parts and is none. */
    private static final Set<String> CONTENT_BLOCKS =
            Set.of("table", "ul", "ol", "dl", "p", "pre", "h1", "h2", "h3", "h4", "h5", "h6");

    /** The start tags at which an HTML parser ends an open paragraph. */
    private static final Set<String> END_A_PARAGRAPH = Set.of(
            "address",
            "article",
            "aside",
            "blockquote",
            "center",
            "dd",
            "dir",
            "div",
            "dl",
            "dt",
            "fieldset",
            "figcaption",
            "figure",
            "footer",
            "form",
            "h1",
            "h2",
            "h3",
            "h4",
            "h5",
            "h6",
            "header",
            "hgroup",
            "hr",
            "li",
            "main",
            "menu",
            "nav",
            "ol",
            "p",
            "pre",
            "search",
            "section",
            "summary",
            "table",
            "ul");

    private static final Set<String> OTHER_BLOCKS = Set.of("li", "div", "dt", "dd", "caption", "blockquote", "hr");

    /** Elements that keep their name when their content gives way; any other one becomes a {@code div}. */
    private static final Set<String> STAYS = Set.of(
            "td",
            "th",
            "li",
            "p",
            "pre",
            "h1",
            "h2",
            "h3",
            "h4",
            "h5",
            "h6",
            "dt",
            "dd",
            "caption",
            "blockquote",
            "div");

    private final String nonce;
    private final boolean parsed;
    private final Function<Element, String> marker;
    private final Map<Element, Boolean> ended = new IdentityHashMap<>();
    private final Map<Element, Boolean> layout = new IdentityHashMap<>();
    private final Map<Element, Boolean> divided = new IdentityHashMap<>();
    private final Map<Element, Boolean> broken = new IdentityHashMap<>();
    private final Map<Element, Boolean> mixed = new IdentityHashMap<>();
    private final Set<Node> lines = Collections.newSetFromMap(new IdentityHashMap<>());
    private final Set<Node> gone = Collections.newSetFromMap(new IdentityHashMap<>());

    private StrictParts(String nonce, boolean parsed, Function<Element, String> marker) {
        this.nonce = nonce;
        this.parsed = parsed;
        this.marker = marker;
    }

    /** The element that stands for the words, inside whatever element it is put. */
    private Element place() {
        return place(nonce);
    }

    static Element place(String nonce) {
        return new Element("span").attr(StrictInstrumenter.MARKER, nonce + ":" + PLACE);
    }

    static boolean isPlace(Element element, String nonce) {
        return element.attr(StrictInstrumenter.MARKER).equals(nonce + ":" + PLACE);
    }

    /** Whether the element stands in a table and in none of its cells: a browser moves its text out of the table. */
    static boolean isBesideCells(Element element) {
        for (Element e = element.parent(); e != null; e = e.parent()) {
            String name = e.normalName();
            if (name.equals("table") || TABLE_PARTS.contains(name)) return true;
            if (isBound(e)) return false;
        }
        return false;
    }

    /**
     * Whether this element has given way: it holds the place of the words and nothing else. One with a style has not: that
     * is an element of a module which writes the words in it.
     */
    static boolean isReplaced(Element element, String nonce) {
        return !element.hasAttr("style")
                && element.childNodeSize() == 1
                && element.childNode(0) instanceof Element e
                && isPlace(e, nonce);
    }

    /** What gives way to the words: one element, or the nodes of a text run with the node the words stand before. */
    private record Part(Element element, boolean alone, List<Node> run, Node before) {}

    /**
     * Replaces the part round each problem; of two parts that overlap, the larger one.
     *
     * @param parsed whether an HTML parser made the tree
     * @param marker the marker of a reviewed site that a replaced element keeps, or null for none
     */
    static void replace(Collection<Problem> problems, String nonce, boolean parsed, Function<Element, String> marker) {
        if (problems.size() > MAX_PARTS) throw new CdaXmlException("LIMIT_EXCEEDED");
        new StrictParts(nonce, parsed, marker).replace(problems);
    }

    private void replace(Collection<Problem> problems) {
        List<Part> parts = new ArrayList<>();
        for (Problem problem : problems)
            for (Node n = problem.node(); n != null; n = n.childNodeSize() > 0 ? n.childNode(0) : null) lines.add(n);
        for (Problem problem : problems) {
            // A neighbour in the same text run, or a second problem of the same element, is the same part.
            if (gone.contains(firstLeaf(problem.node()))) continue;
            Part part = part(problem);
            if (part.element() != null ? gone.add(part.element()) : gone.addAll(part.run())) parts.add(part);
        }
        List<Part> runs = new ArrayList<>();
        for (Part part : parts) {
            Node node = part.element() != null ? part.element() : part.before();
            if (within(node.parent())) continue;
            if (part.element() == null) runs.add(part);
            else if (part.alone()) part.element().replaceWith(place());
            else replaceElement(part.element());
        }
        replaceRuns(runs);
    }

    private static Node firstLeaf(Node node) {
        Node leaf = node;
        while (leaf.childNodeSize() > 0) leaf = leaf.childNode(0);
        return leaf;
    }

    /** Whether the node stands in something that gives way as a whole. */
    private boolean within(Node node) {
        for (Node n = node; n != null; n = n.parent()) if (gone.contains(n)) return true;
        return false;
    }

    private static Part whole(Element element) {
        return new Part(element, false, null, null);
    }

    private Part part(Problem problem) {
        Node node = problem.node();
        if (problem.reach() == Reach.ELEMENT) return new Part((Element) node, true, null, null);
        if (problem.reach() == Reach.TABLE) {
            Element table = table(node);
            if (table != null) return whole(table);
        }
        if (problem.reach() == Reach.GROUP) {
            for (Node n = node; n instanceof Element || n == node; n = n.parent())
                if (n instanceof Element e && (e.normalName().equals("table") || LISTS.contains(e.normalName())))
                    return whole(e);
        }
        boolean line = problem.reach() == Reach.LINE;
        for (Node n = node; n != null; n = n.parent()) {
            if (!(n instanceof Element e)) continue;
            String name = e.normalName();
            if (isPage(e)) break;
            if (line && n != node && HOLD_LINES.contains(name) && mixed.computeIfAbsent(e, this::isMixed)) break;
            if (CELLS.contains(name)) {
                if (n == node || !layout.computeIfAbsent(e, cell -> holds(cell, CONTENT_BLOCKS))) return whole(e);
                break;
            }
            // A browser ends a paragraph where such a block starts: before it reads the page, one is not one paragraph.
            if (name.equals("p") && !parsed && n != node && ended.computeIfAbsent(e, p -> holds(p, END_A_PARAGRAPH)))
                break;
            if (name.equals("li")
                    || name.equals("p")
                    || name.equals("pre")
                    || HEADINGS.contains(name)
                    || LISTS.contains(name)
                    || name.equals("table")) return whole(e);
            if (name.equals("tr") && n == node && rowStandsAlone(e)) return whole(e);
            if (TABLE_PARTS.contains(name)) {
                // Beside the cells of a table, or in a part of its structure.
                Element table = table(e);
                return whole(table == null ? e : table);
            }
            if (n != node && isBound(e)) break;
        }
        if (node instanceof Element e && isBound(e)) return whole(e);
        return run(node, line);
    }

    /** Elements whose text can have several lines. */
    private static final Set<String> HOLD_LINES = Set.of("td", "th", "li", "p");

    /** Whether the element has a line with a text and without a problem. */
    private boolean isMixed(Element element) {
        boolean said = false, problem = false;
        List<Node> leaves = new ArrayList<>();
        for (Element e : element.getAllElements()) if (e != element && isBound(e)) return false;
        leaves(element, leaves);
        for (Node leaf : leaves) {
            if (isBreak(leaf)) {
                if (said && !problem) return true;
                said = problem = false;
            } else {
                said |= !(leaf instanceof TextNode text) || !text.isBlank();
                problem |= lines.contains(leaf);
            }
        }
        return said && !problem;
    }

    private static void leaves(Node node, List<Node> into) {
        if (node.childNodeSize() == 0) into.add(node);
        for (Node child : node.childNodes()) leaves(child, into);
    }

    private static boolean isBreak(Node node) {
        return node instanceof Element e && e.normalName().equals("br");
    }

    private static Element table(Node node) {
        for (Node n = node; n != null; n = n.parent())
            if (n instanceof Element e && e.normalName().equals("table")) return e;
        return null;
    }

    /** Whether no cell of the row reaches into the next one, which would lose its columns with it. */
    private static boolean rowStandsAlone(Element row) {
        for (Element cell : row.children())
            if (cell.hasAttr("rowspan") && !cell.attr("rowspan").strip().equals("1")) return false;
        return true;
    }

    /** Whether the text before this element is another text than the one after it. */
    private static boolean isBound(Element e) {
        String name = e.normalName();
        return CELLS.contains(name)
                || CONTENT_BLOCKS.contains(name)
                || TABLE_PARTS.contains(name)
                || OTHER_BLOCKS.contains(name)
                || StrictHtmlReconstructor.BLOCKS.contains(name)
                || isPage(e);
    }

    /** The body of the page. A browser ignores the tag of any other one, so that is no block. */
    private static boolean isPage(Element e) {
        return e.normalName().equals("body")
                && e.parent() != null
                && e.parent().normalName().equals("html");
    }

    private static boolean holds(Element element, Set<String> names) {
        for (Element e : element.getAllElements()) if (e != element && names.contains(e.normalName())) return true;
        return false;
    }

    /** Whether a block stands in the element and divides its text. */
    private boolean divided(Element element) {
        return divided.computeIfAbsent(element, holder -> {
            for (Element e : holder.getAllElements()) if (e != holder && isBound(e)) return true;
            return false;
        });
    }

    private boolean broken(Element element) {
        return broken.computeIfAbsent(element, holder -> holds(holder, Set.of("br")));
    }

    /** All that stands between two blocks round this node, or between two line breaks. */
    private Part run(Node node, boolean line) {
        List<Node> run = new ArrayList<>();
        run.add(node);
        run.add(firstLeaf(node));
        gather(node, false, line, run);
        gather(node, true, line, run);
        // Before the outermost inline element round it, which could reverse the words or make them small.
        Node before = node;
        while (before.parent() instanceof Element e && !isBound(e) && !divided(e) && !(line && broken(e))) before = e;
        return new Part(null, false, run, before);
    }

    /** Adds the texts and empty elements on one side of the node up to the next block. */
    private static void gather(Node node, boolean forward, boolean line, List<Node> run) {
        for (Node n = node; ; ) {
            Node next = forward ? n.nextSibling() : n.previousSibling();
            if (next == null) {
                if (!(n.parent() instanceof Element e) || isBound(e)) return;
                n = e;
            } else {
                if (!take(next, forward, line, run)) return;
                n = next;
            }
        }
    }

    private static boolean take(Node node, boolean forward, boolean line, List<Node> run) {
        if (node instanceof Element e && isBound(e) || line && isBreak(node)) return false;
        int size = node.childNodeSize();
        if (size == 0) run.add(node);
        for (int i = 0; i < size; i++)
            if (!take(node.childNode(forward ? i : size - 1 - i), forward, line, run)) return false;
        return true;
    }

    /**
     * Puts the words in the place of each run, and takes out each inline element that this leaves empty: its attributes
     * were part of the text. The children of an element are written anew once for all its runs; taking them out one by one
     * costs time by the square of their number.
     */
    private void replaceRuns(List<Part> runs) {
        Set<Node> before = Collections.newSetFromMap(new IdentityHashMap<>());
        Set<Node> out = Collections.newSetFromMap(new IdentityHashMap<>());
        Map<Element, Integer> left = new IdentityHashMap<>();
        for (Part part : runs) {
            before.add(part.before());
            if (part.before().parent() instanceof Element parent) left.merge(parent, 1, Integer::sum);
        }
        for (Part part : runs)
            for (Node node : part.run())
                for (Node n = node; n.parent() instanceof Element parent && out.add(n); n = parent) {
                    // One more for each place of the words that comes in.
                    left.putIfAbsent(parent, 0);
                    if (left.merge(parent, -1, Integer::sum) + parent.childNodeSize() > 0 || isBound(parent)) break;
                }
        for (Element parent : left.keySet()) {
            List<Node> children = new ArrayList<>(parent.childNodes());
            parent.empty();
            for (Node child : children) {
                if (before.contains(child)) parent.appendChild(place());
                if (!out.contains(child)) parent.appendChild(child);
            }
        }
    }

    private void replaceElement(Element element) {
        String name = element.normalName();
        Element next;
        if (name.equals("tr")) {
            next = new Element("tr");
            int columns = 0;
            for (Element cell : element.children()) {
                String span = cell.attr("colspan").strip();
                columns += span.matches("[1-9][0-9]?") ? Integer.parseInt(span) : 1;
            }
            Element cell = next.appendElement("td");
            if (columns > 1) cell.attr("colspan", Integer.toString(Math.min(columns, 100)));
            cell.appendChild(place());
        } else if (STAYS.contains(name)) {
            next = new Element(name);
            String kept = marker.apply(element);
            if (kept != null) next.attr(StrictInstrumenter.MARKER, kept);
            // As written: one that is not valid is a problem of its own, and then the table gives way.
            if (CELLS.contains(name))
                for (String span : new String[] {"colspan", "rowspan"})
                    if (element.hasAttr(span)) next.attr(span, element.attr(span));
            next.appendChild(place());
        } else {
            next = new Element("div");
            next.appendChild(place());
        }
        element.replaceWith(next);
    }
}
