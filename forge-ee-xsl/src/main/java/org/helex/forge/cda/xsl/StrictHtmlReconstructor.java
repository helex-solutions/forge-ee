package org.helex.forge.cda.xsl;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.io.OutputStreamWriter;
import java.nio.ByteBuffer;
import java.nio.charset.CodingErrorAction;
import java.nio.charset.StandardCharsets;
import java.util.Base64;
import java.util.Set;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.jsoup.nodes.Node;
import org.jsoup.nodes.TextNode;
import org.jsoup.parser.Parser;

/**
 * Builds the strict output: parses the transformation's serialized HTML as a browser would, then builds a new tree
 * from an allowlist (HTML-POLICY.md). Trust comes only from the per-render markers the instrumented stylesheet wrote
 * on catalogued sites; a class, id or marker a document carries is never trusted. A part that cannot be shown safely gives
 * way to the unprocessable words ({@link StrictParts}); what has no place on the page fails the whole render.
 */
final class StrictHtmlReconstructor {
    private static final Set<String> TABLE_FRAME = Set.of("table", "thead", "tbody", "tfoot", "tr", "th", "td");

    static final Set<String> ALLOWED = Set.of(
            "p",
            "div",
            "span",
            "br",
            "hr",
            "b",
            "strong",
            "i",
            "em",
            "u",
            "s",
            "sub",
            "sup",
            "small",
            "h1",
            "h2",
            "h3",
            "h4",
            "h5",
            "h6",
            "ul",
            "ol",
            "li",
            "dl",
            "dt",
            "dd",
            "table",
            "caption",
            "thead",
            "tbody",
            "tfoot",
            "tr",
            "th",
            "td",
            "pre",
            "code",
            "blockquote",
            "bdo",
            "bdi",
            "q",
            "ruby",
            "rt",
            "rp",
            "wbr");
    /**
     * Unlisted elements a browser draws as a block, each on its own line (HTML policy rule 1). Unwrapped, their text
     * would join the text beside them ({@code 1} and {@code 0} on two lines reading as {@code 10}), so each is rebuilt as
     * a {@code div}. Any other unlisted element a browser draws inline, so unwrapping it changes nothing a reader sees.
     */
    static final Set<String> BLOCKS = Set.of(
            "address",
            "article",
            "aside",
            "center",
            "dir",
            "fieldset",
            "figcaption",
            "figure",
            "footer",
            "form",
            "header",
            "hgroup",
            "legend",
            "main",
            "menu",
            "nav",
            "search",
            "section",
            "summary");
    /**
     * The policy's rule-1 subtrees and metadata: dropped with their content when the stylesheet wrote them (a
     * catalogued DROP site). Unmarked, the containers among them fail the render instead of being dropped: Saxon writes
     * an empty namespaced element self-closed ({@code <object xmlns="urn:hl7-org:v3"/>}), which an HTML5 parser leaves
     * open, and a raw-text element can run to the end of the input, so either can swallow the clinical content after
     * it into a subtree the policy would drop without a trace.
     */
    static final Set<String> CONTAINERS = Set.of(
            "script",
            "style",
            "template",
            "noscript",
            "iframe",
            "frameset",
            "object",
            "applet",
            "svg",
            "math",
            "title",
            "noembed",
            "noframes");
    /** Void metadata and embedding elements: nothing inside them to lose, so unmarked ones are simply dropped. */
    static final Set<String> VOID_DROPPED = Set.of("meta", "link", "base", "param", "embed", "frame");
    /**
     * Elements whose effect on what a reader sees cannot be known without a reviewed record: a control, an image or
     * media, a disclosure widget, raw-text markup that swallows what follows.
     */
    static final Set<String> UNSAFE = Set.of(
            "input",
            "select",
            "textarea",
            "button",
            "img",
            "image",
            "portal",
            "details",
            "dialog",
            "video",
            "audio",
            "canvas",
            "map",
            "area",
            "picture",
            "source",
            "track",
            "plaintext",
            "xmp",
            "listing",
            "option",
            "optgroup",
            "datalist",
            "meter",
            "progress",
            "output",
            "marquee",
            "slot");
    /**
     * Rule 8's inline-style reading: what is removed from a style before it is read (white space and control
     * characters), the declarations that hide, and what this reading cannot follow and so counts as hiding (a CSS
     * escape or comment). scripts/cda/build-strict-catalogue.py reads styles the same way (StrictRuleSyncTest).
     */
    static final String STYLE_SPACE = "[\\s\\p{Cc}]";

    static final java.util.List<String> HIDING_STYLES =
            java.util.List.of("display:none", "visibility:hidden", "visibility:collapse", "content-visibility:hidden");
    static final java.util.List<String> UNREADABLE_STYLES = java.util.List.of("\\", "/*");
    /**
     * Rule 8's allowlist: the inline-style declarations that change nothing a reader reads, each as
     * {@code property:value} with white space around both trimmed and lowercased. Every other declaration on an element
     * the render keeps fails it, except {@code display:block}, which is carried ({@link #CARRIED_BLOCK}). A piece with
     * no colon is not a declaration and a browser ignores it, as it ignores an HL7 styleCode token such as
     * {@code Bold} copied into a style. {@code text-align:left} and {@code line-height:1.6} move no text;
     * {@code border:0px} draws nothing; {@code word-wrap:break-word} only breaks a word too long for its box, which
     * on the published page can split a long number across two lines and in strict output never does.
     * {@code padding-top:0px} takes space away above a line. {@code color:brown} is the colour of a warning whose
     * words say what it warns of; strict output shows the words and not the colour. {@code font-size:12px} and
     * {@code line-height:17px} are the text of one table, readable at that size with space between its lines.
     */
    static final Set<String> NEUTRAL_STYLES = Set.of(
            "text-align:left",
            "word-wrap:break-word",
            "border:0px",
            "line-height:1.6",
            "padding:8px",
            "font-size:12px",
            "line-height:17px",
            "min-width:220px",
            "max-width:300px",
            "padding-top:0px",
            "color:brown");

    static final String CARRIED_BLOCK = "display:block";
    /**
     * Characters a style must not contain at all: what would need CSS grammar to read (blocks, functions, strings,
     * escapes, priorities, at-rules, comments). The allowlisted declarations use none of them.
     */
    static final java.util.List<String> STYLE_FORBIDDEN =
            java.util.List.of("{", "}", "(", ")", "[", "]", "\"", "'", "\\", "!", "@", "<", "/*");
    /** Allowlisted elements a browser already draws as a block: a carried {@code display:block} changes nothing. */
    private static final Set<String> BLOCK_ALREADY = Set.of(
            "p",
            "div",
            "h1",
            "h2",
            "h3",
            "h4",
            "h5",
            "h6",
            "ul",
            "ol",
            "dl",
            "dt",
            "dd",
            "table",
            "pre",
            "blockquote",
            "hr");
    /**
     * The only unlisted elements unwrapped, keeping their children in order (HTML policy rule 1): phrasing elements a
     * browser draws inline with their content, table column elements, and the CDA narrative names a stylesheet may copy
     * (lowercase, as the HTML parser names them). Any other unlisted element fails the render: a browser may draw it
     * without its content ({@code fencedframe}, {@code geolocation}), and a later browser may add more such names.
     * scripts/cda/build-strict-catalogue.py holds the same list (StrictRuleSyncTest).
     */
    static final Set<String> UNWRAPPED = Set.of(
            "a",
            "abbr",
            "acronym",
            "cite",
            "dfn",
            "kbd",
            "samp",
            "var",
            "tt",
            "big",
            "mark",
            "time",
            "data",
            "ins",
            "del",
            "strike",
            "font",
            "label",
            "nobr",
            "rb",
            "rtc",
            "col",
            "colgroup",
            "text",
            "content",
            "paragraph",
            "list",
            "item",
            "footnote",
            "footnoteref",
            "linkhtml",
            "rendermultimedia");
    /**
     * The one CDA narrative name also unwrapped with a namespace prefix, as a document written under a prefix holds it
     * ({@code ns:content}). A browser draws every prefixed name in the line and nothing else: right for {@code content},
     * but the page itself joins the lines or the exponent of {@code ns:br}, {@code ns:paragraph} and {@code ns:sup}, so
     * those still fail.
     */
    private static final java.util.regex.Pattern PREFIXED_CONTENT = java.util.regex.Pattern.compile("[^:]+:content");
    /** Kept elements that draw their text smaller than their parent's (rule 8). */
    private static final Set<String> SHRINKING = Set.of("small", "sub", "sup");

    /** Allowlisted inline elements: a carried {@code display:block} puts the element in a {@code div} of its own. */
    private static final Set<String> INLINE =
            Set.of("span", "b", "strong", "i", "em", "u", "s", "sub", "sup", "small", "code", "bdo", "bdi", "q");
    /** The approved class tokens (HTML-POLICY.md rule 2); every other token is dropped. */
    private static final Set<String> CLASSES = Set.of(
            "tableBlock", "mainTitle", "header", "blockLabel", "rowValue", "spacerCell", "rowTitle", "dataTableCell");

    /** The text put after an abnormal finding (HTML policy rule 12), the same as {@code strict/labs.xsl} writes. */
    static final String ABNORMAL_MARKER = " (!)";

    private static final int MAX_DEPTH = 256;
    private static final int MAX_IMAGE_BYTES = 262_144;

    private StrictHtmlReconstructor() {}

    /** The strict HTML, and the number of parts in it that gave way to the unprocessable words. */
    record Page(String html, int parts) {}

    /**
     * The strict HTML for one render.
     *
     * @param nonce the render's marker secret, as passed to the instrumented stylesheet
     * @param entry the catalogue entry the stylesheet was instrumented from
     * @param words the words for a part that cannot be shown, in the language of the document
     */
    static Page reconstruct(
            byte[] intermediate,
            int maxIntermediateBytes,
            int maxHtmlBytes,
            String nonce,
            StrictCatalogue.Entry entry,
            StrictParts.Words words) {
        if (maxIntermediateBytes <= 0 || maxHtmlBytes <= 0)
            throw new IllegalArgumentException("limits must be positive");
        if (nonce == null || nonce.length() < 32 || entry == null)
            throw new IllegalArgumentException("no render context");
        if (intermediate.length > maxIntermediateBytes) throw new CdaXmlException("LIMIT_EXCEEDED");
        String input;
        try {
            input = StandardCharsets.UTF_8
                    .newDecoder()
                    .onMalformedInput(CodingErrorAction.REPORT)
                    .onUnmappableCharacter(CodingErrorAction.REPORT)
                    .decode(ByteBuffer.wrap(intermediate))
                    .toString();
        } catch (java.nio.charset.CharacterCodingException ex) {
            throw new CdaXmlException("RENDER_FAILED");
        }
        Document parsed = Jsoup.parse(input, "", Parser.htmlParser());
        // plaintext turns the rest of the input into its own text, wherever it stands, even inside a dropped subtree.
        if (!parsed.getElementsByTag("plaintext").isEmpty()) throw new CdaXmlException("UNSAFE_FIDELITY");
        // A node after the body, even white space, means the input closed the body early: the parser moves the white
        // space after a stray body or html end tag out of the body, so the text on either side would join. Where that
        // white space stood cannot be recovered, so the document fails (HTML policy rule 1).
        if (parsed.body().nextSibling() != null || parsed.body().parent().nextSibling() != null) {
            throw new CdaXmlException("UNSAFE_FIDELITY");
        }
        Walk walk;
        Document out;
        for (int pass = 0; ; pass++) {
            walk = new Walk(nonce, entry, words);
            out = Document.createShell("");
            out.outputSettings().prettyPrint(false).charset(StandardCharsets.UTF_8);
            // The head is classified like the body so an unmarked style there fails too; only its title is kept: the
            // text of the first title the walk keeps, never one at a DROP site. Nothing in it has a place on the page.
            Element discard = new Element("div");
            for (Node node : parsed.head().childNodes()) walk.copy(node, discard, 0, false, true);
            if (!walk.problems.isEmpty()) throw new CdaXmlException("UNSAFE_FIDELITY");
            if (!walk.titles.isEmpty() && !walk.titles.get(0).isEmpty()) out.title(walk.titles.get(0));
            for (Node node : parsed.body().childNodes()) walk.copy(node, out.body(), 0, false, false);
            if (walk.problems.isEmpty()) break;
            if (pass == StrictParts.MAX_PASSES) throw new CdaXmlException("UNSAFE_FIDELITY");
            StrictParts.replace(walk.problems, nonce, true, walk::markerKept);
        }
        if (walk.parts > 0) out.body().prependElement("p").text(words.topLine);
        String html;
        try {
            LimitedBytes bytes = new LimitedBytes(maxHtmlBytes);
            try (var writer = new OutputStreamWriter(bytes, StandardCharsets.UTF_8)) {
                writer.write("<!DOCTYPE html>");
                out.outerHtml(writer);
            }
            html = bytes.content.toString(StandardCharsets.UTF_8);
        } catch (IOException | org.jsoup.SerializationException ex) {
            throw new CdaXmlException("LIMIT_EXCEEDED");
        }
        if (html.contains(nonce)) throw new CdaXmlException("RENDER_FAILED");
        requireStable(html, out);
        return new Page(html, walk.parts);
    }

    /**
     * The page a reader sees is what a browser builds from the bytes, not the tree they were written from. Parsed
     * again, the body must come back as built: a construct the parser would rebuild (a block start tag closing an open
     * paragraph, and every inline element around the text after it) fails rather than reading differently (rule 1).
     */
    static void requireStable(String html, Document built) {
        Document again = Jsoup.parse(html, "", Parser.htmlParser());
        again.outputSettings().prettyPrint(false).charset(StandardCharsets.UTF_8);
        if (!again.body().html().equals(built.body().html())) throw new CdaXmlException("UNSAFE_FIDELITY");
    }

    /**
     * Rule 8: reads an inline style against the allowlist. Returns whether it carries {@code display:block}; any
     * declaration outside {@link #NEUTRAL_STYLES} and any forbidden character is a problem of its element.
     */
    static boolean blockStyle(String style) {
        String lowered = asciiLower(style);
        for (String forbidden : STYLE_FORBIDDEN) if (lowered.contains(forbidden)) throw problem();
        boolean block = false;
        for (String piece : lowered.split(";", -1)) {
            int colon = piece.indexOf(':');
            if (colon < 0) continue;
            String declaration = cssTrim(piece.substring(0, colon)) + ":" + cssTrim(piece.substring(colon + 1));
            if (declaration.equals(CARRIED_BLOCK)) block = true;
            else if (!NEUTRAL_STYLES.contains(declaration)) throw problem();
        }
        return block;
    }

    /** Rule 1: whether an element of this name is listed, or known to draw its content in the line. */
    static boolean isKnown(String tag) {
        return ALLOWED.contains(tag)
                || BLOCKS.contains(tag)
                || UNWRAPPED.contains(tag)
                || PREFIXED_CONTENT.matcher(tag).matches();
    }

    /** Whether this is a table, row or cell with nothing in it: no text and no element but its own empty rows and cells. */
    private static boolean holdsNothing(Element element) {
        return TABLE_FRAME.contains(element.normalName())
                && element.wholeText().isBlank()
                && element.getAllElements().stream().allMatch(e -> TABLE_FRAME.contains(e.normalName()));
    }

    /**
     * Folds ASCII letters only, as HTML and CSS fold names and keywords. Unicode case folding would also turn U+212A
     * KELVIN SIGN into {@code k}, so {@code display:bloc\u212A} would read as {@code display:block}, which a browser
     * ignores.
     */
    static String asciiLower(String s) {
        StringBuilder out = null;
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (c >= 'A' && c <= 'Z') {
                if (out == null) out = new StringBuilder(s);
                out.setCharAt(i, (char) (c + 32));
            }
        }
        return out == null ? s : out.toString();
    }

    /** Trims CSS white space (space, tab, line feed, carriage return, form feed) and nothing else. */
    static String cssTrim(String s) {
        return s.replaceAll("^[ \\t\\n\\r\\f]+|[ \\t\\n\\r\\f]+$", "");
    }

    /** Thrown at the element with the problem, and caught where that element is copied. */
    private static final class PartProblem extends RuntimeException {
        private final StrictParts.Reach reach;

        PartProblem(StrictParts.Reach reach) {
            super(null, null, false, false);
            this.reach = reach;
        }
    }

    private static PartProblem problem() {
        return new PartProblem(StrictParts.Reach.PART);
    }

    /** One copy of the page. It collects its problems; a page with any is copied again without those parts. */
    private static final class Walk {
        private final String nonce;
        private final StrictCatalogue.Entry entry;
        private final StrictParts.Words words;
        private final java.util.List<String> titles = new java.util.ArrayList<>();
        private final java.util.List<StrictParts.Problem> problems = new java.util.ArrayList<>();
        private int parts;

        Walk(String nonce, StrictCatalogue.Entry entry, StrictParts.Words words) {
            this.nonce = nonce;
            this.entry = entry;
            this.words = words;
        }

        void copy(Node source, Element target, int depth, boolean preline, boolean inHead) {
            try {
                copyNode(source, target, depth, preline, inHead);
            } catch (PartProblem ex) {
                problems.add(new StrictParts.Problem(source, ex.reach));
            }
        }

        /** The marker a replaced element keeps: that of a reviewed site which is shown. */
        private String markerKept(Element element) {
            StrictCatalogue.Record record = record(element);
            return record == null || record.action() != StrictCatalogue.Action.KEEP
                    ? null
                    : element.attr(StrictInstrumenter.MARKER);
        }

        private void copyNode(Node source, Element target, int depth, boolean preline, boolean inHead) {
            if (depth > MAX_DEPTH) throw new CdaXmlException("LIMIT_EXCEEDED");
            if (source instanceof TextNode text) {
                appendText(target, text.getWholeText(), preline);
                return;
            }
            if (!(source instanceof Element element)) return; // comments, doctypes, processing instructions
            String tag = element.normalName();
            if (StrictParts.isPlace(element, nonce)) {
                target.appendChild(new TextNode(words.part));
                parts++;
                return;
            }
            // What follows up to the inline styles is also checked before the page is written as HTML, where the part
            // still has its place (StrictResultTree). Found only here, it may have taken more with it: the page fails.
            StrictCatalogue.Record record = record(element);
            if (record != null) {
                switch (record.action()) {
                    case DROP -> {
                        return;
                    }
                    case UNSUPPORTED, ALWAYS, NAME, ADEQUACY -> throw new CdaXmlException("UNSAFE_FIDELITY");
                    case CONTROL -> {
                        control(element, target);
                        return;
                    }
                    case IMAGE -> {
                        image(element, target);
                        return;
                    }
                    case KEEP -> {
                        if (inHead && tag.equals("title")) {
                            titles.add(element.text());
                            return;
                        }
                        if (UNSAFE.contains(tag) || CONTAINERS.contains(tag) || VOID_DROPPED.contains(tag)) {
                            throw new CdaXmlException("UNSAFE_FIDELITY");
                        }
                    }
                }
            } else {
                // Rule 1: Saxon writes its own content-type meta into the head, so an unmarked void element there is
                // dropped. In the body one can only come from the document (a link loading its own CSS, an embed
                // drawing text), and the page would act on it: it fails.
                if (VOID_DROPPED.contains(tag)) {
                    if (inHead) return;
                    throw new CdaXmlException("UNSAFE_FIDELITY");
                }
                if (inHead && tag.equals("title")) {
                    titles.add(element.text());
                    return;
                }
                if (UNSAFE.contains(tag) || CONTAINERS.contains(tag)) throw new CdaXmlException("UNSAFE_FIDELITY");
                if (hidden(element)) throw problem();
            }
            if (!isKnown(tag)) throw new CdaXmlException("UNSAFE_FIDELITY");
            boolean flagged = element.classNames().stream().anyMatch(entry.flagClasses()::contains);
            // Rule 12: only a reviewed site may say that a finding is abnormal.
            if (flagged && (record == null || !(tag.equals("td") || tag.equals("th") || tag.equals("span")))) {
                throw problem();
            }
            boolean childPreline = preline || element.classNames().stream().anyMatch(entry.prelineClasses()::contains);
            boolean block = false;
            if (record != null && record.style() != null && !StrictParts.isReplaced(element, nonce)) {
                // Rule 8: the style reviewed at this site and no other; it is left out like every style.
                String actual = element.attr("style");
                if (!StrictPlaceStyle.matches(record.style(), actual)
                        && !(holdsNothing(element) && StrictPlaceStyle.matchesEmpty(record.style(), actual)))
                    throw problem();
            } else block = blockStyle(element.attr("style"));
            boolean rebuilt = (block && !(BLOCK_ALREADY.contains(tag) || BLOCKS.contains(tag)))
                    || (BLOCKS.contains(tag) && !ALLOWED.contains(tag));
            if (block && ALLOWED.contains(tag) && !INLINE.contains(tag) && !BLOCK_ALREADY.contains(tag)) {
                // A list item would lose its marker and a table part would leave its row.
                throw problem();
            }
            if ((tag.equals("big") || (tag.equals("font") && element.hasAttr("size"))) && shrunk(target)) {
                // Rule 8: small, sub and sup are kept and each shrinks the text again; big and a font size, which undo
                // that on the page, are unwrapped, so strict would draw the text smaller than the page, down to 6px.
                throw problem();
            }
            if (record != null
                    && record.before() != null
                    && (!record.isNote() || hasResult(element, record.results()))) {
                // Rules 13 and 14. A heading or paragraph would close an open paragraph when a browser parses the
                // output.
                if (inParagraph(target)) throw problem();
                target.appendElement(record.isNote() ? "p" : "h2").text(record.before());
            }
            Element next;
            boolean lineAfter = false;
            if (rebuilt && inParagraph(target)) {
                // Rule 1: on the page the line is a block, which a bdo around it does not reverse; between breaks
                // inside the bdo strict would reverse it.
                if (inBdo(target)) throw problem();
                // Rules 1 and 8: a line of its own inside an open paragraph. A div there would close the paragraph when
                // a browser parses the output, and with it every inline element around the text that follows (a bdo
                // would stop reversing it), so the line is drawn with breaks and the element keeps its place.
                // Two lines in a row share one break, as two blocks on the page leave no empty line between them.
                Node last = target.childNodeSize() == 0 ? null : target.childNode(target.childNodeSize() - 1);
                if (!(last instanceof Element e && e.normalName().equals("br"))) target.appendElement("br");
                lineAfter = true;
                if (INLINE.contains(tag)) next = allowed(element, tag, target);
                else if (direction(element) != null) next = allowed(element, "span", target);
                else next = target;
            } else if (rebuilt) {
                // Rule 8: a carried display:block puts an inline element in a div of its own; an unlisted element a
                // browser draws as a block, or one carrying display:block, is rebuilt as the div (rule 1).
                if (INLINE.contains(tag)) next = allowed(element, tag, target.appendElement("div"));
                else next = allowed(element, "div", target);
            } else if (ALLOWED.contains(tag)) {
                next = allowed(element, tag, target);
            } else if (direction(element) != null) {
                // An unwrapped element's direction would be lost with it: kept on a span.
                next = allowed(element, "span", target);
            } else {
                next = target;
            }
            if (record != null && !record.follows().isEmpty() && !followsOneOf(element, record.follows())) {
                // Rule 15: the page leaves this cell out of a row without a value for it, in a column its screen hides.
                // Strict shows the column, so every later value of the row would stand under a wrong heading.
                Element empty = new Element("td");
                if (next.hasAttr("rowspan")) empty.attr("rowspan", next.attr("rowspan"));
                next.before(empty);
            }
            for (Node child : element.childNodes()) copy(child, next, depth + 1, childPreline, inHead);
            // Rule 12: a colour on an element without text shows nothing on the page, so strict says nothing either; a
            // border shows without text too.
            if (flagged
                    && (hasVisibleText(element)
                            || element.classNames().stream().anyMatch(entry.boxFlagClasses()::contains)))
                next.appendChild(new TextNode(ABNORMAL_MARKER));
            if (lineAfter) target.appendElement("br");
        }

        /** Whether the table shows a result: in one of these cells or, where the catalogue names none, in any. */
        private boolean hasResult(Element table, Set<String> cells) {
            for (Element cell : table.select("td")) {
                StrictCatalogue.Record record = cells.isEmpty() ? null : record(cell);
                if ((cells.isEmpty() || (record != null && cells.contains(record.id()))) && hasVisibleText(cell))
                    return true;
            }
            return false;
        }

        /** Whether the page has a character to colour here: not only white space, no-break spaces or joiners. */
        private static boolean hasVisibleText(Element element) {
            return element.wholeText()
                    .codePoints()
                    .anyMatch(c -> !Character.isWhitespace(c)
                            && !Character.isSpaceChar(c)
                            && !Character.isISOControl(c)
                            && Character.getType(c) != Character.FORMAT);
        }

        /** Inside a bdo of the output, below the paragraph a carried line is drawn in. */
        private static boolean inBdo(Element target) {
            for (Element e = target; e != null && !e.normalName().equals("p"); e = e.parent())
                if (e.normalName().equals("bdo")) return true;
            return false;
        }

        /** Inside a kept element that makes the text smaller. */
        private static boolean shrunk(Element target) {
            for (Element e = target; e != null; e = e.parent()) if (SHRINKING.contains(e.normalName())) return true;
            return false;
        }

        /** Inside a paragraph of the output, where a div start tag would close it when parsed. */
        private static boolean inParagraph(Element target) {
            for (Element e = target; e != null; e = e.parent())
                if (e.normalName().equals("p")) return true;
            return false;
        }

        /** Whether the page's own row holds this cell, and the catalogue says that its rowspan of 0 is one row. */
        private boolean inOwnRow(Element cell) {
            StrictCatalogue.Record row = cell.parent() == null ? null : record(cell.parent());
            return row != null && row.ownRow();
        }

        private boolean followsOneOf(Element cell, Set<String> ids) {
            Element previous = cell.previousElementSibling();
            StrictCatalogue.Record record = previous == null ? null : record(previous);
            return record != null && ids.contains(record.id());
        }

        /** The record a marker on this element names; a marker that is not this render's fails the render. */
        private StrictCatalogue.Record record(Element element) {
            if (!element.hasAttr(StrictInstrumenter.MARKER)) return null;
            String value = element.attr(StrictInstrumenter.MARKER);
            String prefix = nonce + ":";
            if (!value.startsWith(prefix)) throw new CdaXmlException("UNSAFE_FIDELITY");
            StrictCatalogue.Record record = entry.records().get(value.substring(prefix.length()));
            if (record == null) throw new CdaXmlException("UNSAFE_FIDELITY");
            if (!"element".equals(record.tag()) && !asciiLower(record.tag()).equals(element.normalName())) {
                throw new CdaXmlException("UNSAFE_FIDELITY");
            }
            return record;
        }

        /**
         * Hidden on the published screen by inline style, the hidden attribute, or a class or id its CSS hides. A style
         * with a CSS comment or escape in it ({@code display:/**}{@code /none}, {@code display:\6e one}) cannot be read
         * this simply, so it counts as hiding: unmarked, the element fails.
         */
        private boolean hidden(Element element) {
            String style = asciiLower(element.attr("style").replaceAll(STYLE_SPACE, ""));
            for (String declaration : HIDING_STYLES) if (style.contains(declaration)) return true;
            for (String unreadable : UNREADABLE_STYLES) if (style.contains(unreadable)) return true;
            if (element.hasAttr("hidden") || element.hasAttr("popover")) return true;
            if (entry.hiddenIds().contains(element.attr("id"))) return true;
            for (String token : element.classNames()) if (entry.hiddenClasses().contains(token)) return true;
            return false;
        }

        /** The element's valid {@code dir}, lowercase, or null: a browser matches the keywords case-insensitively. */
        private static String direction(Element element) {
            String dir = asciiLower(element.attr("dir"));
            return Set.of("ltr", "rtl", "auto").contains(dir) ? dir : null;
        }

        private Element allowed(Element element, String tag, Element target) {
            Element next = target.appendElement(tag);
            for (String name : new String[] {"title", "lang"}) {
                if (element.hasAttr(name)) next.attr(name, element.attr(name));
            }
            String dir = direction(element);
            if (dir != null) next.attr("dir", dir);
            String classes = String.join(
                    " ", element.classNames().stream().filter(CLASSES::contains).toList());
            if (!classes.isEmpty()) next.attr("class", classes);
            if (tag.equals("td") || tag.equals("th")) {
                // A span decides which column a value sits under; one we cannot carry over exactly is a failure,
                // never a silent 1 that would shift every later cell of the row.
                for (String name : new String[] {"colspan", "rowspan"}) {
                    if (!element.hasAttr(name)) continue;
                    // HTML's own integer parsing skips ASCII white space only; leading zeros are normalized.
                    String value = element.attr(name).replaceAll("^[ \\t\\n\\f\\r]+|[ \\t\\n\\f\\r]+$", "");
                    if (name.equals("rowspan") && value.equals("0") && inOwnRow(element)) continue; // Rule 16.
                    if (!value.matches("0*[1-9][0-9]{0,2}")) throw new PartProblem(StrictParts.Reach.TABLE);
                    int span = Integer.parseInt(value.replaceFirst("^0+", ""));
                    if (span > 100) throw new PartProblem(StrictParts.Reach.TABLE);
                    next.attr(name, Integer.toString(span));
                }
            }
            // Enumerated attributes match ASCII case-insensitively, as a browser reads them; written lowercase.
            String scope = asciiLower(element.attr("scope"));
            if (tag.equals("th") && Set.of("row", "col", "rowgroup", "colgroup").contains(scope)) {
                next.attr("scope", scope);
            }
            return next;
        }

        /** A reviewed clinical checkbox or radio: its state as text, never a control. The words stand for one with another. */
        private static void control(Element element, Element target) {
            String type = asciiLower(element.attr("type"));
            if (!element.normalName().equals("input") || !(type.equals("checkbox") || type.equals("radio"))) {
                throw new PartProblem(StrictParts.Reach.ELEMENT);
            }
            target.appendChild(new TextNode(element.hasAttr("checked") ? "[x]" : "[ ]"));
        }

        /** A reviewed stylesheet image: kept only as a bounded, canonical PNG or JPEG data URI. */
        private static void image(Element element, Element target) {
            if (!element.normalName().equals("img")) throw problem();
            String src = element.attr("src");
            String base64;
            byte[] signature;
            if (src.startsWith("data:image/png;base64,")) {
                base64 = src.substring("data:image/png;base64,".length());
                signature = new byte[] {(byte) 0x89, 'P', 'N', 'G', '\r', '\n', 0x1a, '\n'};
            } else if (src.startsWith("data:image/jpeg;base64,")) {
                base64 = src.substring("data:image/jpeg;base64,".length());
                signature = new byte[] {(byte) 0xff, (byte) 0xd8, (byte) 0xff};
            } else {
                throw problem();
            }
            if (base64.length() > (MAX_IMAGE_BYTES + 2) / 3 * 4) throw problem();
            byte[] bytes;
            try {
                bytes = Base64.getDecoder().decode(base64);
            } catch (IllegalArgumentException ex) {
                throw problem();
            }
            if (bytes.length > MAX_IMAGE_BYTES
                    || bytes.length < signature.length
                    || !Base64.getEncoder().encodeToString(bytes).equals(base64)
                    || !java.util.Arrays.equals(java.util.Arrays.copyOf(bytes, signature.length), signature)) {
                throw problem();
            }
            Element img = target.appendElement("img");
            img.attr("src", src);
            if (element.hasAttr("alt")) img.attr("alt", element.attr("alt"));
        }

        /** Text, with each line break a {@code br} inside a class the published CSS renders {@code pre-line}. */
        private static void appendText(Element target, String text, boolean preline) {
            if (!preline || text.indexOf('\n') < 0 && text.indexOf('\r') < 0) {
                target.appendChild(new TextNode(text));
                return;
            }
            String[] lines = text.replace("\r\n", "\n").replace('\r', '\n').split("\n", -1);
            for (int i = 0; i < lines.length; i++) {
                if (i > 0) target.appendElement("br");
                if (!lines[i].isEmpty()) target.appendChild(new TextNode(lines[i]));
            }
        }
    }

    private static final class LimitedBytes extends OutputStream {
        private final ByteArrayOutputStream content = new ByteArrayOutputStream();
        private final int limit;

        LimitedBytes(int limit) {
            this.limit = limit;
        }

        @Override
        public void write(int b) throws IOException {
            if (content.size() >= limit) throw new IOException("limit");
            content.write(b);
        }

        @Override
        public void write(byte[] b, int off, int len) throws IOException {
            if (len > limit - content.size()) throw new IOException("limit");
            content.write(b, off, len);
        }
    }
}
