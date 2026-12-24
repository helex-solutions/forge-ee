package org.helex.forge.cda.xsl;

import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.BitSet;
import java.util.Deque;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.xml.sax.Attributes;

/**
 * What a text of a section loses when a page takes only its words (HTML policy rule 33): {@code 10<sup>9</sup>/L} reads
 * {@code 109/L}, and two lines or two cells run together.
 *
 * <p>This class finds these places in a document. {@link StrictMarkedDocument} then writes a character for private use
 * at each of them, and {@link StrictResultTree} takes it out again: only there can it be seen whether the page kept the
 * mark or the line. So no list of stylesheets or sections is needed.
 */
final class StrictLostMarks {
    /** What may be raised or lowered, and what it is then. Both signs for minus read the same. */
    private static final String PLAIN = "0123456789+-\u2212";

    private static final String RAISED = "⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻⁻";
    private static final String LOWERED = "₀₁₂₃₄₅₆₇₈₉₊₋₋";

    /** Signs that read the same without the mark. */
    private static final String SAME = "®™©℠°º";

    private static final Set<String> MARKS = Set.of("sup", "sub");

    /** The parts of a table that hold no text themselves, so a character between their children changes no cell. */
    private static final Set<String> ROWS = Set.of("table", "thead", "tbody", "tfoot", "tr");

    /** The elements that start and end a line of their own, and a footnote, which is no part of the line that it stands in. */
    private static final Set<String> BLOCKS = Set.of(
            "paragraph",
            "list",
            "item",
            "caption",
            "table",
            "thead",
            "tbody",
            "tfoot",
            "tr",
            "td",
            "th",
            "colgroup",
            "col",
            "footnote");

    /** The elements that a page leaves out or unwraps, so that a number before them and one in or after them are one. */
    private static final Set<String> UNSEEN = Set.of("linkHtml", "renderMultiMedia");

    /**
     * The characters that stand for these places in one document; it has none of them itself.
     *
     * @param chars the raised ones, the lowered ones, the one for a mark that cannot be written, the one between two
     *     lines, the one at the end of a text that goes on in a mark, the one at the start of that mark, and the one for
     *     a text that the document marks as deleted
     * @param sections one for the text of each section above which a sentence stands, written twice where the text starts;
     *     then for each of them the one that its cells have
     */
    record Signs(String chars, String sections) {
        private static final int COUNT = 2 * PLAIN.length() + 5;
        private static final char FIRST = '\uE000';
        private static final char LAST = '\uF8FF';

        /** The signs, or null when the document leaves too few characters for private use. */
        static Signs notIn(BitSet privateUse, StrictMarkedDocument.Mark mark, int sections) {
            StringBuilder chars = new StringBuilder();
            for (int i = privateUse.nextClearBit(0);
                    chars.length() < COUNT + 2 * sections;
                    i = privateUse.nextClearBit(i + 1)) {
                if (i > LAST - FIRST) return null;
                char c = (char) (FIRST + i);
                if (!mark.in(String.valueOf(c))) chars.append(c);
            }
            return new Signs(chars.substring(0, COUNT), chars.substring(COUNT));
        }

        char lost() {
            return chars.charAt(COUNT - 5);
        }

        char line() {
            return chars.charAt(COUNT - 4);
        }

        char goesOn() {
            return chars.charAt(COUNT - 3);
        }

        char joins() {
            return chars.charAt(COUNT - 2);
        }

        char deleted() {
            return chars.charAt(COUNT - 1);
        }

        /** The text of a mark with each character that can be raised or lowered as its sign. */
        String of(boolean raised, String text) {
            StringBuilder out = new StringBuilder(text);
            for (int i = 0; i < out.length(); i++) {
                int at = PLAIN.indexOf(out.charAt(i));
                if (at >= 0) out.setCharAt(i, chars.charAt(raised ? at : PLAIN.length() + at));
            }
            return out.toString();
        }

        boolean in(String text) {
            for (int i = 0; i < text.length(); i++)
                if (chars.indexOf(text.charAt(i)) >= 0 || sections.indexOf(text.charAt(i)) >= 0) return true;
            return false;
        }

        /**
         * What the reader sees for a raised or lowered sign: the plain character where the page kept the mark, the
         * raised or lowered one elsewhere. Any other character stays.
         */
        char shown(char c, boolean inSup, boolean inSub) {
            int at = chars.indexOf(c);
            if (at < 0 || at >= COUNT - 5) return c;
            boolean raised = at < PLAIN.length();
            int which = raised ? at : at - PLAIN.length();
            return (raised ? inSup ? PLAIN : RAISED : inSub ? PLAIN : LOWERED).charAt(which);
        }
    }

    /**
     * The places in one document, by their element, counted from 0.
     *
     * @param raised the marks whose text can be written raised or lowered, each with whether it is raised
     * @param lost the marks whose text cannot
     * @param before the elements before which a line ends
     * @param after the elements at whose end a line ends
     * @param joined the marks that a text of the same element goes on in. A page that takes only the first text of the
     *     element stops there: {@code 10<sup>9</sup>/L} reads {@code 10}
     * @param deleted the elements whose text the document marks as deleted
     */
    record Places(
            Map<Integer, Boolean> raised,
            Set<Integer> lost,
            Set<Integer> before,
            Set<Integer> after,
            Set<Integer> joined,
            Set<Integer> deleted) {
        boolean isEmpty() {
            return raised.isEmpty()
                    && lost.isEmpty()
                    && before.isEmpty()
                    && after.isEmpty()
                    && joined.isEmpty()
                    && deleted.isEmpty();
        }
    }

    private record Open(int ordinal, String name) {}

    private final Places places = new Places(
            new HashMap<>(), new HashSet<>(), new HashSet<>(), new HashSet<>(), new HashSet<>(), new HashSet<>());

    /** The open elements, from the text of the section on. */
    private final List<Open> path = new ArrayList<>();
    /** Those that were open at the last text. */
    private List<Open> last = List.of();
    /** The last character of the line, or a space at its start. */
    private char previous = ' ';
    /** The first element since the last text that ends its line, or -1 for none. */
    private int lineBreak = -1;

    private boolean block;
    /** The unseen element that starts or ends since the last character, or -1; and whether it ends. */
    private int unseen = -1;

    private boolean unseenEnds;

    /** The outermost open mark, its text, and what stood before it. */
    private int mark = -1;

    private boolean raised;
    private boolean nested;
    /** Whether a text of the same element stands before it. */
    private boolean goesOn;

    private int marksOpen;
    private char beforeMark;
    private final StringBuilder marked = new StringBuilder();
    /** Marks that are lost when something stands directly after them. */
    private final Deque<Integer> waiting = new ArrayDeque<>();

    /**
     * Whether the document marks what this element holds as deleted. CDA has the attribute for {@code content} alone. In any
     * other spelling than its own it still says so to a reader.
     */
    static boolean isDeleted(String name, Attributes attributes) {
        String revised = attributes.getValue("", "revised");
        return name.equals("content") && revised != null && revised.strip().equalsIgnoreCase("delete");
    }

    /** An element of the text of a section, the text itself first. */
    void start(int ordinal, String name, boolean deleted) {
        if (deleted) places.deleted().add(ordinal);
        if (path.isEmpty()) {
            last = List.of();
            lineEnds();
            lineBreak = -1;
            block = false;
        }
        if (name.equals("br") || BLOCKS.contains(name)) {
            if (lineBreak < 0) lineBreak = ordinal;
            block |= !name.equals("br");
            lineEnds();
        }
        if (UNSEEN.contains(name) && unseen < 0) {
            unseen = ordinal;
            unseenEnds = false;
        }
        path.add(new Open(ordinal, name));
        if (MARKS.contains(name)) {
            if (marksOpen++ > 0) nested = true;
            else {
                mark = ordinal;
                raised = name.equals("sup");
                nested = false;
                goesOn = !last.isEmpty()
                        && lineBreak < 0
                        && !block
                        && last.getLast().ordinal() == path.get(path.size() - 2).ordinal();
                beforeMark = previous;
                marked.setLength(0);
            }
        }
    }

    void text(char[] ch, int start, int length) {
        if (path.isEmpty()) return;
        if (length > 0) {
            // A raised or lowered number is apart already.
            if (unseen >= 0 && marksOpen == 0 && Character.isDigit(previous) && Character.isDigit(ch[start]))
                (unseenEnds ? places.after() : places.before()).add(unseen);
            unseen = -1;
        }
        if (marksOpen > 0) marked.append(ch, start, length);
        boolean blank = true;
        for (int i = start; i < start + length && blank; i++) blank = isSpace(ch[i]);
        if (!blank) {
            if (!last.isEmpty() && (block || lineBreak >= 0)) separate();
            last = List.copyOf(path);
            lineBreak = -1;
            block = false;
        }
        for (int i = start; i < start + length; i++) {
            if (marksOpen == 0 && !waiting.isEmpty()) {
                if (!isSpace(ch[i])) places.lost().addAll(waiting);
                waiting.clear();
            }
            previous = ch[i];
        }
    }

    void end() {
        if (path.isEmpty()) return;
        Open closed = path.removeLast();
        String name = closed.name();
        if (UNSEEN.contains(name) && unseen < 0) {
            unseen = closed.ordinal();
            unseenEnds = true;
        }
        if (BLOCKS.contains(name)) {
            block = true;
            lineEnds();
        } else if (MARKS.contains(name) && --marksOpen == 0) markEnds();
    }

    private void lineEnds() {
        previous = ' ';
        waiting.clear();
    }

    private static boolean isSpace(char c) {
        return Character.isWhitespace(c) || Character.isSpaceChar(c);
    }

    private void markEnds() {
        String text = marked.toString();
        boolean other = nested;
        boolean any = false;
        for (int i = 0; i < text.length(); i++) {
            char c = text.charAt(i);
            if (isSpace(c)) continue;
            any = true;
            other |= PLAIN.indexOf(c) < 0;
        }
        if (!any) return;
        if (goesOn) places.joined().add(mark);
        if (!other) places.raised().put(mark, raised);
        else if (!text.chars().allMatch(c -> isSpace((char) c) || SAME.indexOf(c) >= 0)) {
            if (nested || !isSpace(beforeMark) && !isSpace(text.charAt(0)))
                places.lost().add(mark);
            else if (!isSpace(text.charAt(text.length() - 1))) waiting.add(mark);
        }
    }

    /**
     * Notes that a line ended between the last text and this one. The place is chosen so that it changes no answer of a
     * stylesheet: whether an element is empty, or has a text of its own. So it is at the end of the last text, or
     * between two parts of a table or at the end of a row, since some pages compare a cell with a name.
     */
    private void separate() {
        int same = 0;
        while (same < last.size()
                && same < path.size()
                && last.get(same).ordinal() == path.get(same).ordinal()) same++;
        if (block && ROWS.contains(path.get(same - 1).name()) && same < path.size())
            places.before().add(path.get(same).ordinal());
        else if (last.size() > same) places.after().add(endOf(last, same));
        else if (lineBreak >= 0) places.before().add(lineBreak);
    }

    /** The element at whose end the line ends: the one that holds the text, or for a cell its row, by the same rule. */
    private static int endOf(List<Open> text, int from) {
        for (int i = text.size() - 1; i >= from; i--)
            if (text.get(i).name().equals("tr")) return text.get(i).ordinal();
        return text.getLast().ordinal();
    }

    Places places() {
        return places;
    }
}
