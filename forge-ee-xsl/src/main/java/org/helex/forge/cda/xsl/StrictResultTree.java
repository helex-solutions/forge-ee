package org.helex.forge.cda.xsl;

import java.util.ArrayList;
import java.util.Collections;
import java.util.IdentityHashMap;
import java.util.List;
import java.util.Set;
import javax.xml.transform.Result;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.nodes.Element;
import org.jsoup.nodes.Node;
import org.jsoup.nodes.TextNode;
import org.xml.sax.Attributes;
import org.xml.sax.ContentHandler;
import org.xml.sax.Locator;
import org.xml.sax.SAXException;
import org.xml.sax.ext.DefaultHandler2;
import org.xml.sax.helpers.AttributesImpl;

/**
 * What the stylesheet wrote, before it is HTML. Here each element still holds exactly its own content, so a problem has
 * a place. Written as HTML it may have none: an empty {@code object} of another namespace stays open and takes the rest
 * of the page, a raw-text element runs to its end tag, a second {@code body} ends the page.
 *
 * <p>The part round each such problem gives way ({@link StrictParts}), and the tree then goes to the serializer with the
 * names, namespaces and attributes it came with.
 */
final class StrictResultTree extends DefaultHandler2 {
    /** Deeper than any page the reconstruction takes. */
    private static final int MAX_DEPTH = 2048;

    /** An element with what the serializer needs and jsoup does not keep. */
    private static final class Named extends Element {
        private final String uri;
        private final String localName;
        private final String qName;
        private final AttributesImpl attributes;
        private final List<String[]> prefixes;

        Named(String uri, String localName, String qName, Attributes attributes, List<String[]> prefixes) {
            super(name(localName, qName));
            this.uri = uri;
            this.localName = localName;
            this.qName = qName;
            this.attributes = new AttributesImpl(attributes);
            this.prefixes = prefixes;
            for (int i = 0; i < attributes.getLength(); i++)
                if (attributes.getURI(i).isEmpty()) attr(attributes.getQName(i), attributes.getValue(i));
        }

        void change(int attribute, String value) {
            if (attributes.getURI(attribute).isEmpty()) attr(attributes.getQName(attribute), value);
            attributes.setValue(attribute, value);
        }

        void dropTitle() {
            removeAttr("title");
            int title = attributes.getIndex("", "title");
            if (title >= 0) attributes.removeAttribute(title);
        }

        /** As an HTML parser reads it: with its prefix, in lower case. */
        private static String name(String localName, String qName) {
            return StrictHtmlReconstructor.asciiLower(qName == null || qName.isEmpty() ? localName : qName);
        }
    }

    private final String nonce;
    private final StrictCatalogue.Entry entry;
    private final StrictMarkedDocument.Mark mark;
    private final StrictLostMarks.Signs signs;
    private final List<String> sentences;
    private final int limit;
    private final Element root = new Element("html-result");
    private final List<StrictParts.Problem> problems = new ArrayList<>();
    private List<String[]> prefixes = new ArrayList<>();
    private Element current = root;
    private int depth;
    private long size;
    private boolean raw;
    /** The texts written as markup. */
    private final Set<Node> written = Collections.newSetFromMap(new IdentityHashMap<>());

    private boolean doctype;
    private boolean exceeded;

    /**
     * @param mark how the document's own parts that cannot be shown are marked in its text, or null when none is
     * @param signs what stands for a mark or a line that a page may lose, or null when none does
     * @param sentences what stands above the texts of sections, by the number of their sign
     * @param limit the most bytes the result may have; the names and texts alone are never more than it as HTML
     */
    StrictResultTree(
            String nonce,
            StrictCatalogue.Entry entry,
            StrictMarkedDocument.Mark mark,
            StrictLostMarks.Signs signs,
            List<String> sentences,
            int limit) {
        this.nonce = nonce;
        this.entry = entry;
        this.mark = mark;
        this.signs = signs;
        this.sentences = sentences;
        this.limit = limit;
    }

    boolean exceeded() {
        return exceeded;
    }

    private void count(long more) throws SAXException {
        size += more;
        if (size > limit || depth > MAX_DEPTH) {
            exceeded = true;
            throw new SAXException("LIMIT_EXCEEDED");
        }
    }

    @Override
    public void setDocumentLocator(Locator locator) {}

    @Override
    public void startPrefixMapping(String prefix, String uri) {
        prefixes.add(new String[] {prefix, uri});
    }

    @Override
    public void startElement(String uri, String localName, String qName, Attributes attributes) throws SAXException {
        depth++;
        long length = localName.length() + 2L;
        for (int i = 0; i < attributes.getLength(); i++)
            length += attributes.getQName(i).length() + attributes.getValue(i).length() + 1L;
        count(length);
        Named element = new Named(uri, localName, qName, attributes, prefixes);
        prefixes = new ArrayList<>();
        current.appendChild(element);
        current = element;
    }

    @Override
    public void endElement(String uri, String localName, String qName) {
        depth--;
        current = current.parent();
    }

    @Override
    public void characters(char[] ch, int start, int length) throws SAXException {
        if (length == 0) return;
        count(length);
        TextNode text = new TextNode(new String(ch, start, length));
        current.appendChild(text);
        if (raw) written.add(text);
        note(text);
    }

    /** Notes a text that cannot be shown. */
    private void note(TextNode text) {
        // Text written as markup becomes markup only when it is serialized: nothing here could vouch for it.
        if (mark != null && mark.isGroup(text.getWholeText()))
            problems.add(new StrictParts.Problem(text, StrictParts.Reach.GROUP));
        else if (!written.contains(text) && mark != null && isLine(text.getWholeText()))
            problems.add(new StrictParts.Problem(text, StrictParts.Reach.LINE));
        else if (written.contains(text) || mark != null && mark.in(text.getWholeText())) problem(text);
        // A check of the renderer itself found that what stands here cannot be read.
        else if (text.getWholeText().contains(nonce)) problem(roundText(text));
    }

    @Override
    public void ignorableWhitespace(char[] ch, int start, int length) throws SAXException {
        characters(ch, start, length);
    }

    /**
     * Other instructions are dropped; the reconstruction would drop them anyway.
     *
     * <p>The doctype {@code <!DOCTYPE html>} of the stylesheet itself, which the instrumenter turns into an instruction
     * with the nonce, is dropped once and before the root element, since the reconstruction writes its own. Anywhere
     * else it is output written without escaping like any other.
     */
    @Override
    public void processingInstruction(String target, String data) {
        if (StrictInstrumenter.DOCTYPE.equals(target) && nonce.equals(data)) {
            if (doctype || !root.children().isEmpty()) {
                TextNode text = new TextNode("<!DOCTYPE html>");
                current.appendChild(text);
                problem(text);
            }
            doctype = true;
        } else if (Result.PI_DISABLE_OUTPUT_ESCAPING.equals(target)) raw = true;
        else if (Result.PI_ENABLE_OUTPUT_ESCAPING.equals(target)) raw = false;
    }

    /** The row, for a text of ours directly in one: it is about the whole row. */
    private static Node roundText(TextNode text) {
        return text.parent() instanceof Element e && e.normalName().equals("tr") ? e : text;
    }

    private void problem(Node node) {
        problems.add(new StrictParts.Problem(node, StrictParts.Reach.PART));
    }

    /** Whether the text is one of a denied statement, and nothing else is wrong with it. */
    private boolean isLine(String text) {
        return mark.isLine(text) && text.indexOf(mark.part()) < 0 && !text.contains(nonce);
    }

    /**
     * Elements that do not end a line; the text goes on through them. The names of the narrative that a page copies are
     * among them: they are unwrapped, and a browser draws them in the line, a footnote or a paragraph too.
     */
    private static final Set<String> IN_A_LINE = Set.of(
            "a",
            "abbr",
            "b",
            "bdi",
            "bdo",
            "big",
            "code",
            "content",
            "em",
            "font",
            "footnote",
            "footnoteref",
            "i",
            "item",
            "label",
            "linkhtml",
            "list",
            "paragraph",
            "q",
            "rendermultimedia",
            "s",
            "small",
            "span",
            "strong",
            "sub",
            "sup",
            "text",
            "tt",
            "u");

    /** The last character of the line so far and the last that is no space, or a space at its start. */
    private char previous = ' ';

    private char visible = ' ';
    /** Where a line of the document ended in the text since then, or null. */
    private TextNode ended;
    /** Whether nothing but a line break stands between a deleted text and here, so that one place of the words is enough. */
    private boolean deleted;
    /** Whether a word that follows directly needs a space. */
    private boolean apart;
    /** Where a text goes on in a mark, until the mark is seen, or null. */
    private TextNode open;

    /**
     * Takes the signs of {@link StrictLostMarks} out of the page. Where the page kept the mark, its text is as it was.
     * Elsewhere the character is written raised or lowered, or the part gives way; and where two lines or cells run
     * together, a line break stands between them.
     */
    void settleLostMarks() {
        if (signs == null) return;
        settle(root, false, false);
        stops();
        for (Told told : tells) told.write();
        for (TextNode at : repeated)
            if (at.parent() instanceof Element line
                    && line.normalName().equals("li")
                    && line.childrenSize() == 0
                    && !line.hasText()) line.remove();
    }

    /** A sentence above the text of a section: in its line, or before the table that its first cell stands in. */
    private static final class Told {
        private final TextNode at;
        private final Element table;
        private final String sentence;
        /** Whether the page draws any of the text. A page can take its start and then draw the entries alone. */
        private boolean drawn;

        Told(TextNode at, Element table, String sentence) {
            this.at = at;
            this.table = table;
            this.sentence = sentence;
        }

        void write() {
            if (!drawn) return;
            if (table != null) table.before(new Element("div").text(sentence));
            else {
                at.before(new TextNode(sentence));
                at.before(new Element("br"));
            }
        }
    }

    private final List<Told> tells = new ArrayList<>();
    /** Where the list after the page has it already, some of them alone in a line of that list. */
    private final List<TextNode> repeated = new ArrayList<>();
    /** The number of the last text of a section, or -1; and the cell or the page that it stands in. */
    private int told = -1;

    private Element toldIn;
    /** The last of the sentences, or null where the page says it itself; and whether its line goes on. */
    private Told last;

    private boolean near;
    /** Whether the last sign can be the first of the two at the start of a text. */
    private boolean twice;

    /**
     * Notes where the sentence above the text of a section stands. The text has a sign in each of its parts, of which a page
     * can draw one alone, and two at its start. Another start in another place is the same text once more.
     */
    private void tell(char sign, TextNode at) {
        int which = signs.sections().indexOf(sign);
        boolean cell = which >= sentences.size();
        if (cell) which -= sentences.size();
        boolean same = which == told;
        boolean start = twice && same && !cell;
        // A cell of the document that is one on the page: the sentence stands above its table.
        Element table = cell ? at.parent() instanceof Element parent ? parent.closest("table") : null : null;
        Element in = table == null ? at.parent() : table.parent();
        while (in != null && in.parent() != null && !Set.of("td", "th", "body").contains(in.normalName()))
            in = in.parent();
        twice = !start && !cell;
        // Each part of the text has a sign, so one after the start is a part that the page draws.
        if (same && !start && last != null) last.drawn = true;
        if (same && (!start || in == toldIn)) return;
        last = null;
        near = false;
        told = which;
        toldIn = in;
        String sentence = sentences.get(which);
        // The list after a dental page says it itself, above the lines of the text.
        for (Element e = at.parent(); e != null; e = e.parent())
            if (e.normalName().equals("li") && e.ownText().contains(sentence)) {
                repeated.add(at);
                return;
            }
        last = new Told(at, table, sentence);
        near = true;
        tells.add(last);
    }

    private void settle(Element element, boolean inSup, boolean inSub) {
        String name = element.normalName();
        String local = name.substring(name.indexOf(':') + 1);
        // A browser drops the tag of a caption that stands in no table.
        boolean line = !IN_A_LINE.contains(local)
                && !(local.equals("caption")
                        && !(element.parent() != null
                                && element.parent().normalName().endsWith("table")));
        if (line) lineEnds();
        if (line && !local.equals("br")) deleted = near = false;
        inSup |= local.equals("sup");
        inSub |= local.equals("sub");
        if (element instanceof Named named) settleAttributes(named);
        for (Node child : List.copyOf(element.childNodes())) {
            if (child instanceof Element e) settle(e, inSup, inSub);
            else if (child instanceof TextNode text) settle(text, inSup, inSub);
        }
        if (line) lineEnds();
        if (line && !local.equals("br")) deleted = near = false;
    }

    /** The page took a text without the mark that it goes on in, and maybe without all that follows. */
    private void stops() {
        if (open == null) return;
        open.text(String.valueOf(mark.part()));
        note(open);
        open = null;
    }

    /** Puts an empty text after this one, for what follows in it. */
    private TextNode divided(TextNode part, String before) {
        TextNode rest = new TextNode("");
        part.text(before);
        part.after(rest);
        if (written.contains(part)) written.add(rest);
        note(part);
        return rest;
    }

    private void lineEnds() {
        previous = ' ';
        visible = ' ';
        ended = null;
    }

    private void settleAttributes(Named element) {
        for (int i = 0; i < element.attributes.getLength(); i++) {
            String value = element.attributes.getValue(i);
            if (!signs.in(value)) continue;
            StringBuilder out = new StringBuilder();
            for (int at = 0; at < value.length(); at++) {
                char c = value.charAt(at);
                if (c == signs.joins() || signs.sections().indexOf(c) >= 0) continue;
                if (c == signs.goesOn()) {
                    if (at + 1 == value.length() || value.charAt(at + 1) != signs.joins()) out.append(mark.part());
                } else
                    out.append(
                            c == signs.line()
                                    ? ' '
                                    : c == signs.lost() || c == signs.deleted()
                                            ? mark.part()
                                            : signs.shown(c, false, false));
            }
            element.change(i, out.toString().strip());
        }
    }

    private void settle(TextNode text, boolean inSup, boolean inSub) {
        String whole = text.getWholeText();
        boolean signed = signs.in(whole);
        if (signed) problems.removeIf(problem -> problem.node() == text);
        boolean spaced = false;
        TextNode part = text;
        StringBuilder out = new StringBuilder();
        for (char c : whole.toCharArray()) {
            if (signs.sections().indexOf(c) >= 0) {
                part = divided(part, out.toString());
                out.setLength(0);
                tell(c, part);
                continue;
            }
            twice = false;
            if (near
                    && !Character.isWhitespace(c)
                    && !Character.isSpaceChar(c)
                    && c != signs.line()
                    && c != signs.joins()) last.drawn = true;
            if (c == signs.line()) {
                // A module that breaks the lines of a text itself took the sign for one more line.
                if (out.toString().isBlank()
                        && part.previousSibling() instanceof Element br
                        && br.normalName().equals("br")) br.remove();
                // The rest of the text becomes one of its own, so that a line break can stand before it.
                part = divided(part, out.toString());
                out.setLength(0);
                if (ended == null) ended = part;
                continue;
            }
            if (c == signs.goesOn()) {
                stops();
                open = divided(part, out.toString());
                out.setLength(0);
                part = divided(open, "");
                continue;
            }
            if (c == signs.joins()) {
                open = null;
                continue;
            }
            if (mark.in(String.valueOf(c))) open = null;
            else stops();
            if (c == signs.lost()) {
                if (!inSup && !inSub) out.append(mark.part());
                continue;
            }
            if (c == signs.deleted()) {
                if (deleted) continue;
                if (!breakLine('[') && !Character.isWhitespace(previous) && !Character.isSpaceChar(previous))
                    out.append(' ');
                part = divided(part, out.toString());
                out.setLength(0);
                part.before(StrictParts.place(nonce));
                previous = ']';
                visible = ']';
                deleted = true;
                apart = true;
                continue;
            }
            char shown = signs.shown(c, inSup, inSub);
            boolean space = Character.isWhitespace(shown) || Character.isSpaceChar(shown);
            if (!space) {
                boolean broken = breakLine(shown);
                if (apart && !broken && previous == ']' && !CLOSES.contains(shown)) {
                    out.append(' ');
                    spaced = true;
                }
                apart = false;
                deleted = false;
            }
            out.append(shown);
            previous = shown;
            if (!space) visible = shown;
        }
        if (signed) {
            part.text(out.toString());
            note(part);
        } else if (spaced) text.text(out.toString());
    }

    /** A page closes a bracket, or ends a sentence, after the last line; no line starts so. */
    private static final Set<Character> CLOSES = Set.of(')', '.', ',', ';', ':', ']');

    /** Writes the line break that is due before this character, and says whether it did. */
    private boolean breakLine(char shown) {
        if (ended == null || CLOSES.contains(shown)) return false;
        boolean joined = !Character.isWhitespace(previous) && !Character.isSpaceChar(previous);
        boolean breaks = joined || Character.isDigit(visible) && Character.isDigit(shown);
        if (breaks) ended.before(new Element("br"));
        ended = null;
        return breaks;
    }

    /** Puts the place of the words where a part cannot be shown, until every part can be. */
    void replaceProblems() {
        for (int pass = 0; ; pass++) {
            Shell shell = new Shell();
            for (Node child : root.childNodes()) check(child, shell, 0, false);
            if (problems.isEmpty()) return;
            if (pass == StrictParts.MAX_PASSES) throw new CdaXmlException("UNSAFE_FIDELITY");
            for (StrictParts.Problem problem : problems)
                if (!inBody(problem.node())) throw new CdaXmlException("UNSAFE_FIDELITY");
            StrictParts.replace(problems, nonce, false, this::markerKept);
            problems.clear();
        }
    }

    /** The one root {@code html}, with one {@code head} and one {@code body} directly in it (HTML policy rule 1). */
    private static final class Shell {
        private Element html;
        private Element head;
        private Element body;

        boolean takes(Element element, String name, int depth) {
            if (name.equals("html")) {
                if (depth != 0 || html != null) return false;
                html = element;
                return true;
            }
            if (depth != 1 || html == null || body != null) return false;
            if (name.equals("body")) {
                body = element;
                return true;
            }
            if (!name.equals("head") || head != null) return false;
            head = element;
            return true;
        }
    }

    /** Whether the node stands on the page: in the body of the shell, and not the body itself. */
    private static boolean inBody(Node node) {
        Node n = node.parent();
        while (n instanceof Element e && !(e.normalName().equals("body") && isShell(e))) n = n.parent();
        return n instanceof Element;
    }

    private static boolean isShell(Element body) {
        return body.parent() != null
                && body.parent().normalName().equals("html")
                && body.parent().parent() != null
                && body.parent().parent().normalName().equals("html-result");
    }

    private void check(Node node, Shell shell, int depth, boolean inHead) {
        if (!(node instanceof Element element)) return;
        String name = element.normalName();
        String local = name.substring(name.indexOf(':') + 1);
        if (local.equals("html") || local.equals("head") || local.equals("body")) {
            if (!shell.takes(element, name, depth)) {
                problem(element);
                return;
            }
            inHead = local.equals("head");
        } else if (StrictParts.isPlace(element, nonce)) {
            // A module's element for the words stands for them alone.
            element.empty();
            if (inHead) problem(element);
            else if (StrictParts.isBesideCells(element))
                problems.add(new StrictParts.Problem(element, StrictParts.Reach.TABLE));
            return;
        } else {
            dropRepeatedTitle(element, name);
            if (!fits(element, name, inHead)) {
                problem(element);
                return;
            }
        }
        for (int i = 0; i < element.childNodeSize(); i++) check(element.childNode(i), shell, depth + 1, inHead);
    }

    /**
     * The title of an empty cell, when another cell of its row has the words for the same text: the lab tables write the
     * reference of a row as the title of every day. Words in the cell of a day without a result would say that one was
     * lost there.
     */
    private void dropRepeatedTitle(Element element, String name) {
        if (!name.equals("td")
                || !(element instanceof Named cell)
                || element.childrenSize() > 0
                || element.hasText()
                || !isProblem(element.attr("title"))
                || !(element.parent() instanceof Element row)) return;
        for (Element other : row.children())
            if (other != element && isProblem(other.wholeText())) {
                cell.dropTitle();
                return;
            }
    }

    private boolean isProblem(String text) {
        return text.contains(nonce) || mark != null && mark.in(text);
    }

    /** Whether the reconstruction can take the element, as far as its name and its marker say. */
    private boolean fits(Element element, String name, boolean inHead) {
        for (var attribute : element.attributes()) {
            if (mark != null && mark.in(attribute.getValue())) return false;
            if (!attribute.getKey().equals(StrictInstrumenter.MARKER)
                    && attribute.getValue().contains(nonce)) return false;
        }
        boolean unsafe = StrictHtmlReconstructor.UNSAFE.contains(name)
                || StrictHtmlReconstructor.CONTAINERS.contains(name)
                || StrictHtmlReconstructor.VOID_DROPPED.contains(name);
        if (element.hasAttr(StrictInstrumenter.MARKER)) {
            StrictCatalogue.Record record = record(element);
            if (record == null) return false;
            return switch (record.action()) {
                case DROP, CONTROL, IMAGE -> true;
                case KEEP -> name.equals("title") && inHead || !unsafe && StrictHtmlReconstructor.isKnown(name);
                case UNSUPPORTED,
                        ALWAYS,
                        NAME,
                        ADEQUACY,
                        SINGLE,
                        APART,
                        REFERENCE,
                        COMPARED,
                        SPACE,
                        DATED,
                        NARRATIVE,
                        UNITS -> false;
            };
        }
        if (inHead && (name.equals("title") || StrictHtmlReconstructor.VOID_DROPPED.contains(name))) return true;
        return !unsafe && StrictHtmlReconstructor.isKnown(name);
    }

    /** The record this element's marker names, or null when the marker is not one of this render. */
    private StrictCatalogue.Record record(Element element) {
        String value = element.attr(StrictInstrumenter.MARKER);
        if (!value.startsWith(nonce + ":")) return null;
        StrictCatalogue.Record record = entry.records().get(value.substring(nonce.length() + 1));
        boolean named = record != null
                && ("element".equals(record.tag())
                        || StrictHtmlReconstructor.asciiLower(record.tag()).equals(element.normalName()));
        return named ? record : null;
    }

    private String markerKept(Element element) {
        StrictCatalogue.Record record = record(element);
        return record == null || record.action() != StrictCatalogue.Action.KEEP
                ? null
                : element.attr(StrictInstrumenter.MARKER);
    }

    void writeTo(ContentHandler out) throws SAXException {
        out.startDocument();
        for (Node child : root.childNodes()) write(child, out);
        out.endDocument();
    }

    private static void write(Node node, ContentHandler out) throws SAXException {
        if (node instanceof TextNode text) {
            char[] chars = text.getWholeText().toCharArray();
            out.characters(chars, 0, chars.length);
        } else if (node instanceof Named e) {
            for (String[] prefix : e.prefixes) out.startPrefixMapping(prefix[0], prefix[1]);
            out.startElement(e.uri, e.localName, e.qName, e.attributes);
            for (Node child : e.childNodes()) write(child, out);
            out.endElement(e.uri, e.localName, e.qName);
            for (String[] prefix : e.prefixes) out.endPrefixMapping(prefix[0]);
        } else if (node instanceof Element e) {
            // Put here by StrictParts: a plain HTML element.
            AttributesImpl attributes = new AttributesImpl();
            for (var attribute : e.attributes())
                attributes.addAttribute("", attribute.getKey(), attribute.getKey(), "CDATA", attribute.getValue());
            out.startElement("", e.normalName(), e.normalName(), attributes);
            for (Node child : e.childNodes()) write(child, out);
            out.endElement("", e.normalName(), e.normalName());
        }
    }
}
