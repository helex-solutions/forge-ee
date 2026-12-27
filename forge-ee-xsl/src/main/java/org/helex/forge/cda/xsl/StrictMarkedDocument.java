package org.helex.forge.cda.xsl;

import java.util.BitSet;
import java.util.Map;
import java.util.Set;
import java.util.function.Predicate;
import org.xml.sax.Attributes;
import org.xml.sax.SAXException;
import org.xml.sax.XMLReader;
import org.xml.sax.helpers.AttributesImpl;
import org.xml.sax.helpers.XMLFilterImpl;

/**
 * The document as the stylesheet reads it when an element of its narrative has an attribute the page would act on, an
 * {@code id} for one (HTML policy rules 8 and 20). Which text such an attribute hides or moves cannot be seen in the
 * result, so the element gives way here, before anything is drawn: each text in it is replaced by one character that the
 * document has nowhere. Wherever the page draws that character, the part round it gives way to the unprocessable words
 * ({@link StrictResultTree}).
 *
 * <p>The elements in it stay, with every attribute the page does not act on: it finds some texts by their {@code ID}
 * ({@code REFCAUSE}) or {@code styleCode}, and without them it would leave the part out and not say so.
 *
 * <p>Of the narrative only the texts are changed. In a statement that the document denies or cancels (HTML policy rule
 * 26) each name, code, value, unit and text has the mark. A code that the stylesheet names stays, since the page decides by
 * it whether it draws the statement at all; so do dates, authors and sources. An element of the header is never changed.
 *
 * <p>A laboratory result that was stopped has the word for it in place of its value, where the page has an older table,
 * which does not look at the status. A result that the document has as a text alone gets it as its value, and a reference
 * that is one number gets that number as a text, since no table reads either as it is written.
 *
 * <p>In a text of a section it also writes the signs of {@link StrictLostMarks}. A text that the document marks as deleted
 * is one of them alone, so no page can draw it, copy it or read it for an entry that refers to it. Above the text of a
 * section with an entry that gives way stands a sentence, so there it writes a sign for that section: at the start of the
 * text and of each of its paragraphs, items and cells, since a page can take one of them alone.
 */
final class StrictMarkedDocument extends XMLFilterImpl {
    /**
     * The characters that mark a part. One each, so that a page that cuts a long text cannot cut it in two.
     *
     * @param part for the smallest part round it
     * @param group for the table or list round it
     * @param line for its line alone, where the part has other lines: a denied finding stands beside others that hold
     */
    record Mark(char part, char group, char line) {
        private static final char FIRST = '\uE000';
        private static final char LAST = '\uF8FF';

        /** Three characters for private use that the document does not have, or null when it has them all. */
        static Mark notIn(BitSet privateUse) {
            int part = privateUse.nextClearBit(0);
            int group = privateUse.nextClearBit(part + 1);
            int line = privateUse.nextClearBit(group + 1);
            return line > LAST - FIRST
                    ? null
                    : new Mark((char) (FIRST + part), (char) (FIRST + group), (char) (FIRST + line));
        }

        /** Notes the characters for private use in a text. */
        static void note(char[] ch, int start, int length, BitSet privateUse) {
            for (int i = start; i < start + length; i++)
                if (ch[i] >= FIRST && ch[i] <= LAST) privateUse.set(ch[i] - FIRST);
        }

        boolean in(String text) {
            return text.indexOf(part) >= 0 || isGroup(text) || isLine(text);
        }

        boolean isLine(String text) {
            return text.indexOf(line) >= 0;
        }

        boolean isGroup(String text) {
            return text.indexOf(group) >= 0;
        }
    }

    /** Parts of a table: what an attribute does to one of them can move the others. */
    static final Set<String> TABLE_PARTS = Set.of("table", "thead", "tbody", "tfoot", "tr", "col", "colgroup");

    /** Elements that can hold a text of their own, so one without any gets the mark inside. */
    private static final Set<String> HOLD_TEXT = Set.of("td", "th", "item", "paragraph", "caption", "content", "text");

    private static final Set<String> CELLS = Set.of("td", "th", "caption");
    private static final Set<String> LINES = Set.of("paragraph", "list", "item", "content");

    private final Mark mark;
    private final Map<Integer, Boolean> elements;
    private final Map<Integer, Boolean> denied;
    private final Set<Integer> unanswered;
    private final Map<Integer, String> verdicts;
    private final Map<Integer, String> instead;
    private final Map<Integer, Boolean> results;
    /** Of these texts, those that are open or were written as a value. */
    private final Set<Integer> asValue = new java.util.HashSet<>();

    private final Map<Integer, String> named;
    private final Set<String> codes;
    private final Predicate<String> selected;
    private final StrictLostMarks.Places lost;
    private final StrictLostMarks.Signs signs;
    private final Map<Integer, Integer> texts;
    /** The number of the section whose text is open, or -1; and how many cells of it are open. */
    private int section = -1;

    private int cells;
    /** Whether the next text has the sign before it. */
    private boolean due;
    /** The open elements, by their place in the document. */
    private final java.util.Deque<Integer> ordinals = new java.util.ArrayDeque<>();
    /** The open mark whose text can be written raised or lowered, or -1; and whether it is raised. */
    private int written = -1;

    private boolean raised;
    /** How many elements are open from one whose text is deleted, itself included. */
    private int deleted;

    private int ordinal = -1;
    /** How many elements are open from the one that gives way, itself included. */
    private int inside;

    private char character;
    private boolean marked;

    /** How many elements are open from a denied statement, itself included. */
    private int statement;
    /** From which of them on the date and the source give way too; 0 for none. */
    private int all;
    /** How many are open in it from one that says who, when or where from, itself included. */
    private int source;
    /** How many are open from a value that has another text in its place, itself included, and whether it has one. */
    private int halted;

    private boolean word;
    /** How many are open from a result or a reference of the laboratory in it, itself included. */
    private int result;

    private final java.util.Deque<String> open = new java.util.ArrayDeque<>();
    /** The codes of the sections that are open. */
    private final java.util.Deque<String> sections = new java.util.ArrayDeque<>();

    /**
     * @param marked which elements and statements give way, by their place in the document, counted from 0
     * @param selected whether the page acts on an id
     */
    StrictMarkedDocument(XMLReader reader, StrictRender.Marked marked, Predicate<String> selected) {
        super(reader);
        this.mark = marked.mark();
        this.elements = marked.elements();
        this.denied = marked.denied();
        this.unanswered = marked.unanswered();
        this.verdicts = marked.verdicts();
        this.instead = marked.instead();
        this.results = marked.results();
        this.named = marked.named();
        this.codes = marked.codes();
        this.selected = selected;
        this.lost = marked.lost();
        this.signs = marked.signs();
        this.texts = marked.texts();
    }

    @Override
    public void startElement(String uri, String localName, String qName, Attributes attributes) throws SAXException {
        ordinal++;
        if (lost.before().contains(ordinal)) sign(signs.line());
        if (deleted > 0 || lost.deleted().contains(ordinal)) deleted++;
        boolean marks = deleted == 0;
        if (marks && lost.joined().contains(ordinal)) sign(signs.goesOn());
        ordinals.push(ordinal);
        boolean asItStands =
                halted + statement + inside == 0 && !denied.containsKey(ordinal) && !elements.containsKey(ordinal);
        if (asItStands && results.getOrDefault(ordinal, false)) {
            asValue.add(ordinal);
            localName = "value";
            qName = "value";
            attributes = told();
        } else if (asItStands && results.containsKey(ordinal)) {
            AttributesImpl unread = new AttributesImpl();
            unread.addAttribute("", "nullFlavor", "nullFlavor", "CDATA", "OTH");
            super.startElement(uri, "value", "value", unread);
            super.endElement(uri, "value", "value");
        }
        String verdict = verdicts.get(ordinal);
        if (verdict != null) attributes = with(verdict, attributes);
        boolean question = unanswered.contains(ordinal);
        if (question && statement == 0) attributes = negation(attributes, UNANSWERED);
        if (localName.equals("section")) sections.push("");
        if (localName.equals("code")
                && "section".equals(open.peek())
                && sections.peek().isEmpty()) {
            sections.pop();
            sections.push(String.valueOf(attributes.getValue("", "code")));
        }
        open.push(localName);
        if (section >= 0 && CELLS.contains(localName)) cells++;
        if (halted > 0 || statement == 0 && instead.containsKey(ordinal)) {
            if (halted++ == 0) {
                char[] text = instead.get(ordinal).toCharArray();
                word = text.length > 0;
                if (word) super.startElement(uri, localName, qName, told());
                if (word) super.characters(text, 0, text.length);
            }
            return;
        }
        if (statement > 0 || denied.containsKey(ordinal)) {
            if (denied.getOrDefault(ordinal, false) && all == 0) all = statement + 1;
            statement++;
            if (source > 0 || localName.equals("templateId") || all == 0 && SOURCE.contains(localName)) source++;
            if (result > 0) result++;
            else if (source == 0 && localName.equals("value") && "ANA".equals(sections.peek())) {
                // The tables compare a number with its reference and refuse one they cannot read. A text they only
                // write.
                result = 1;
                super.startElement(uri, localName, qName, new AttributesImpl());
                super.characters(new char[] {mark.line()}, 0, 1);
            } else
                super.startElement(
                        uri,
                        localName,
                        qName,
                        source > 0 ? attributes : unsaid(localName, attributes, question && statement == 1));
            return;
        }
        if (named.containsKey(ordinal) && !localName.equals("originalText"))
            attributes = after(named.get(ordinal), attributes);
        Boolean group = elements.get(ordinal);
        if (inside == 0 && group == null) {
            super.startElement(uri, localName, qName, attributes);
            if (texts.containsKey(ordinal)) {
                section = texts.get(ordinal);
                sign(signs.sections().charAt(section));
                sign(signs.sections().charAt(section));
            } else if (section >= 0) due |= LINES.contains(localName) || CELLS.contains(localName);
            if (marks && lost.joined().contains(ordinal)) sign(signs.joins());
            if (marks && lost.lost().contains(ordinal)) sign(signs.lost());
            if (marks && lost.raised().containsKey(ordinal)) {
                written = ordinal;
                raised = lost.raised().get(ordinal);
            }
            return;
        }
        if (inside++ == 0) {
            character = group ? mark.group() : mark.part();
            marked = false;
        }
        super.startElement(uri, localName, qName, kept(localName, attributes));
    }

    /** The attributes with these words after the name; they are the name where there is none. */
    private static Attributes after(String words, Attributes attributes) {
        AttributesImpl with = new AttributesImpl(attributes);
        int name = with.getIndex("", "displayName");
        if (name < 0) with.addAttribute("", "displayName", "displayName", "CDATA", words.strip());
        else with.setValue(name, (with.getValue(name) + words).strip());
        return with;
    }

    /** The attributes of a value that has another text than the document: nothing is compared with it. */
    private static AttributesImpl told() {
        AttributesImpl told = new AttributesImpl();
        told.addAttribute(StrictDenied.NAMESPACE, "told", "forge-strict:told", "CDATA", "true");
        return told;
    }

    /** The attributes with this verdict in place of any that the document gives, or with none for an empty one. */
    private static Attributes with(String verdict, Attributes attributes) {
        AttributesImpl with = new AttributesImpl(attributes);
        for (int i = with.getLength() - 1; i >= 0; i--)
            if (with.getURI(i).equals(StrictDenied.NAMESPACE)) with.removeAttribute(i);
        if (!verdict.isEmpty())
            with.addAttribute(StrictDenied.NAMESPACE, "verdict", "forge-strict:verdict", "CDATA", verdict);
        return with;
    }

    /** What a statement has of its author, its source and its place; these stay when it gives way. */
    private static final Set<String> SOURCE = Set.of("author", "performer", "informant", "reference");

    /** The parts of a time that are a date. */
    private static final Set<String> DATES = Set.of("effectiveTime", "low", "high", "center", "time");

    /** The attributes of an element in a denied statement, with the mark in all that says something. */
    private Attributes unsaid(String localName, Attributes attributes, boolean question) {
        AttributesImpl unsaid = new AttributesImpl(attributes);
        for (int i = 0; i < unsaid.getLength(); i++) {
            if (!unsaid.getURI(i).isEmpty()) continue;
            String value = unsaid.getValue(i);
            if (value.isBlank()) continue;
            switch (unsaid.getLocalName(i)) {
                case "displayName" -> unsaid.setValue(i, mark.line() + value);
                case "code" -> {
                    if (localName.equals("priorityCode") || !codes.contains(value) && !localName.equals("statusCode"))
                        unsaid.setValue(i, mark.line() + value);
                }
                case "value" -> {
                    if (!(value.startsWith("#")
                            || all == 0 && DATES.contains(localName) && value.matches("[0-9]{4}[0-9.+-]*")))
                        unsaid.setValue(i, String.valueOf(mark.line()));
                }
                case "extension" -> unsaid.setValue(i, mark.line() + value);
                case "unit" -> unsaid.setValue(i, String.valueOf(mark.line()));
                default -> {}
            }
        }
        // For the places where the page writes a word of its own by this attribute.
        if (StrictDenied.STATEMENTS.contains(localName)) {
            return negation(unsaid, question ? UNANSWERED : String.valueOf(mark.line()));
        }
        return unsaid;
    }

    /** The {@code negationInd} of a question whose answer is not known; one that the document writes so is denied. */
    static final String UNANSWERED = "unanswered";

    private static Attributes negation(Attributes attributes, String value) {
        AttributesImpl with = new AttributesImpl(attributes);
        int negation = with.getIndex("", "negationInd");
        if (negation >= 0) with.setValue(negation, value);
        else with.addAttribute("", "negationInd", "negationInd", "CDATA", value);
        return with;
    }

    private Attributes kept(String localName, Attributes attributes) {
        AttributesImpl kept = new AttributesImpl(attributes);
        for (int i = kept.getLength() - 1; i >= 0; i--) {
            if (!kept.getURI(i).isEmpty()) continue;
            String name = StrictHtmlReconstructor.asciiLower(kept.getQName(i));
            if (refused(localName, name) || name.equals("id") && selected.test(kept.getValue(i)))
                kept.removeAttribute(i);
        }
        return kept;
    }

    /**
     * Whether a copied element with this attribute is acted on by any page (HTML policy rule 8). CDA has none of them.
     * A form's name becomes a property of the page's document and replaces what its scripts call
     * ({@code name="createElement"} stops every script); align on a table floats it, and on a caption moves it below the
     * table.
     *
     * @param name in lower case, as an HTML parser reads it
     */
    static boolean refused(String element, String name) {
        String lower = StrictHtmlReconstructor.asciiLower(element);
        return CdaStylesheets.REFUSED_ATTRIBUTES.contains(name)
                || name.equals("name") && lower.equals("form")
                || name.equals("align") && (lower.equals("table") || lower.equals("caption"));
    }

    @Override
    public void endElement(String uri, String localName, String qName) throws SAXException {
        int place = ordinals.pop();
        if (asValue.contains(place)) {
            localName = "value";
            qName = "value";
        }
        if (lost.after().contains(place)) sign(signs.line());
        if (place == written) written = -1;
        if (deleted > 0) deleted--;
        open.pop();
        if (section >= 0 && CELLS.contains(localName)) cells--;
        if (texts.containsKey(place)) {
            section = -1;
            due = false;
        }
        if (localName.equals("section")) sections.pop();
        if (halted > 0) {
            if (--halted == 0 && word) super.endElement(uri, localName, qName);
            return;
        }
        if (statement > 0) {
            if (all == statement) all = 0;
            statement--;
            if (source > 0) source--;
            if (result == 0 || --result == 0) super.endElement(uri, localName, qName);
            return;
        }
        if (inside == 0 && localName.equals("originalText") && named.containsKey(place)) {
            char[] words = named.get(place).toCharArray();
            super.characters(words, 0, words.length);
        }
        boolean last = inside == 1;
        if (last && !marked && HOLD_TEXT.contains(localName)) mark();
        super.endElement(uri, localName, qName);
        if (inside > 0) inside--;
        if (last && !marked) mark();
    }

    /** Writes a sign of a lost mark or line, but not where the text gives way anyway. */
    private void sign(char sign) throws SAXException {
        if (inside == 0 && statement == 0) super.characters(new char[] {sign}, 0, 1);
    }

    private void mark() throws SAXException {
        marked = true;
        super.characters(new char[] {character}, 0, 1);
    }

    @Override
    public void characters(char[] ch, int start, int length) throws SAXException {
        if (halted > 0) return;
        if (due && !new String(ch, start, length).isBlank()) {
            due = false;
            sign(signs.sections().charAt(section + (cells == 0 ? 0 : texts.size())));
        }
        if (statement > 0) {
            if (result > 0) return;
            if (source > 0 || new String(ch, start, length).isBlank()) super.characters(ch, start, length);
            else super.characters(new char[] {mark.line()}, 0, 1);
        } else if (inside == 0 && deleted > 0 && !new String(ch, start, length).isBlank()) {
            sign(signs.deleted());
        } else if (inside == 0 && written >= 0) {
            char[] signed = signs.of(raised, new String(ch, start, length)).toCharArray();
            super.characters(signed, 0, signed.length);
        } else if (inside == 0 || new String(ch, start, length).isBlank()) super.characters(ch, start, length);
        else mark();
    }

    @Override
    public void processingInstruction(String target, String data) throws SAXException {
        if (inside == 0) super.processingInstruction(target, data);
    }
}
