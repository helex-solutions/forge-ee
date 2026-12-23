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
 * <p>Only the narrative is changed this way. A coded value or an element of the header never is.
 */
final class StrictMarkedDocument extends XMLFilterImpl {
    /**
     * The characters that mark a part. One each, so that a page that cuts a long text cannot cut it in two.
     *
     * @param part for the smallest part round it
     * @param group for the table or list round it
     */
    record Mark(char part, char group) {
        private static final char FIRST = '\uE000';
        private static final char LAST = '\uF8FF';

        /** Two characters for private use that the document does not have, or null when it has them all. */
        static Mark notIn(BitSet privateUse) {
            int part = privateUse.nextClearBit(0);
            int group = privateUse.nextClearBit(part + 1);
            return group > LAST - FIRST ? null : new Mark((char) (FIRST + part), (char) (FIRST + group));
        }

        /** Notes the characters for private use in a text. */
        static void note(char[] ch, int start, int length, BitSet privateUse) {
            for (int i = start; i < start + length; i++)
                if (ch[i] >= FIRST && ch[i] <= LAST) privateUse.set(ch[i] - FIRST);
        }

        boolean in(String text) {
            return text.indexOf(part) >= 0 || isGroup(text);
        }

        boolean isGroup(String text) {
            return text.indexOf(group) >= 0;
        }
    }

    /** Parts of a table: what an attribute does to one of them can move the others. */
    static final Set<String> TABLE_PARTS = Set.of("table", "thead", "tbody", "tfoot", "tr", "col", "colgroup");

    /** Elements that can hold a text of their own, so one without any gets the mark inside. */
    private static final Set<String> HOLD_TEXT = Set.of("td", "th", "item", "paragraph", "caption", "content", "text");

    private final Mark mark;
    private final Map<Integer, Boolean> elements;
    private final Predicate<String> selected;
    private int ordinal = -1;
    /** How many elements are open from the one that gives way, itself included. */
    private int inside;

    private char character;
    private boolean marked;

    /**
     * @param elements which elements give way, by their place in the document, counted from 0; and for each whether it is
     *     a table or a list, which gives way as a whole
     * @param selected whether the page acts on an id
     */
    StrictMarkedDocument(XMLReader reader, Mark mark, Map<Integer, Boolean> elements, Predicate<String> selected) {
        super(reader);
        this.mark = mark;
        this.elements = elements;
        this.selected = selected;
    }

    @Override
    public void startElement(String uri, String localName, String qName, Attributes attributes) throws SAXException {
        ordinal++;
        Boolean group = elements.get(ordinal);
        if (inside == 0 && group == null) {
            super.startElement(uri, localName, qName, attributes);
            return;
        }
        if (inside++ == 0) {
            character = group ? mark.group() : mark.part();
            marked = false;
        }
        super.startElement(uri, localName, qName, kept(localName, attributes));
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
        boolean last = inside == 1;
        if (last && !marked && HOLD_TEXT.contains(localName)) mark();
        super.endElement(uri, localName, qName);
        if (inside > 0) inside--;
        if (last && !marked) mark();
    }

    private void mark() throws SAXException {
        marked = true;
        super.characters(new char[] {character}, 0, 1);
    }

    @Override
    public void characters(char[] ch, int start, int length) throws SAXException {
        if (inside == 0 || new String(ch, start, length).isBlank()) super.characters(ch, start, length);
        else mark();
    }

    @Override
    public void processingInstruction(String target, String data) throws SAXException {
        if (inside == 0) super.processingInstruction(target, data);
    }
}
