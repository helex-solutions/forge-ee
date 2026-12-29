package org.helex.forge.cda.xsl;

import java.io.ByteArrayInputStream;
import java.io.InputStream;
import java.io.StringReader;
import java.io.StringWriter;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import javax.xml.XMLConstants;
import javax.xml.transform.Source;
import javax.xml.transform.Templates;
import javax.xml.transform.TransformerConfigurationException;
import javax.xml.transform.TransformerException;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.URIResolver;
import javax.xml.transform.sax.SAXResult;
import javax.xml.transform.sax.SAXTransformerFactory;
import javax.xml.transform.sax.TransformerHandler;
import javax.xml.transform.stream.StreamResult;
import javax.xml.transform.stream.StreamSource;
import org.helex.forge.cda.CdaXmlException;

/**
 * The national CDA documents rendered for reading with the national health IT centre's own stylesheets, as the national portal shows them.
 * A document from TIS names its stylesheet in an {@code xml-stylesheet} processing instruction
 * ({@code http://pub.e-tervis.ee/standards2/Standards/7.0/XSL/main.xsl}); the published set is vendored under
 * {@value #XSL_ROOT} (every published version, 2.0 to 9.0 with 5.2, 6.1, 8.1 and 8.2, in this module so only a consumer that renders carries
 * them), and the instruction resolves to that copy — nothing is fetched (the site
 * refuses hosts outside Estonia). A version that is not vendored, or a document naming none, renders with
 * {@value #DEFAULT_VERSION}.
 *
 * <p>The stylesheets are compiled once per version. Includes and {@code document()} resolve on the classpath only;
 * an unknown {@code document()} target is an empty document.
 *
 * <p>By default the output carries no active content ({@link Scripts#REMOVE}): the published stylesheets embed old
 * jQuery builds (1.5.2 to 3.4.1) with known XSS flaws, and a document's own links reach the page. With
 * {@link Scripts#KEEP} the output is the national health IT centre's HTML exactly as published. Either way a caller
 * shows it in a sandboxed frame (no {@code allow-scripts}, no {@code allow-same-origin}) under a restrictive
 * Content-Security-Policy, never inline in its own page: removing active content is a second line of defence, not a
 * replacement for the sandbox.
 */
public final class CdaStylesheets {

    static final String XSL_ROOT = "/org/helex/forge/cda/xsl/";

    /**
     * The set a document naming no stylesheet, or one this renderer does not select ({@link #VERSIONS}), renders
     * with: 7.0, the version TIS documents were seen to name (ee-test, 2026-11-24).
     */
    public static final String DEFAULT_VERSION = "7.0";

    /**
     * The published versions this renderer selects (pub.e-tervis.ee/standards2/Standards/{version}/XSL/, 2026-11-24).
     * The 1.0 collection is vendored as well, for the strict renderer's research inventory only. This renderer does not
     * select it: a 1.0 document renders with {@link #DEFAULT_VERSION}, as before that collection was vendored.
     */
    public static final java.util.List<String> VERSIONS = java.util.List.of(
            "2.0", "3.0", "4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.1", "8.2", "9.0");

    private static final Pattern PI = Pattern.compile("<\\?xml-stylesheet\\s[^?]*?href\\s*=\\s*[\"']([^\"']+)[\"']");

    private static final Pattern PUBLISHED =
            Pattern.compile("https?://pub\\.e-tervis\\.ee/standards2/Standards/([0-9]+(?:\\.[0-9]+)*)/XSL/(.+)");

    private static final String SCHEME = "forge-xsl:";

    /**
     * Compiled entry stylesheets, the last {@value #CACHED} used. A document set names one or two versions; every
     * version compiled at once is hundreds of MB (the dental sets embed images), so the cache is bounded.
     */
    static final int CACHED = 4;

    private static final Map<String, Templates> COMPILED =
            java.util.Collections.synchronizedMap(new java.util.LinkedHashMap<>(8, 0.75f, true) {
                @Override
                protected boolean removeEldestEntry(Map.Entry<String, Templates> eldest) {
                    return size() > CACHED;
                }
            });

    private CdaStylesheets() {}

    /** What {@link #render(byte[], Scripts)} does with the active content of the published HTML. */
    public enum Scripts {
        /**
         * Removes it. The document reads the same; only the stylesheets' scripted extras (a floating scrollbar,
         * expanding sections) are gone. Elements are matched by local name in any namespace and in any case, and
         * attribute values after entity decoding with whitespace and control characters removed:
         *
         * <ul>
         *   <li>dropped with their content: {@code script}, {@code iframe}, {@code frame}, {@code frameset},
         *       {@code object}, {@code embed}, {@code applet}, {@code portal}, {@code base} and {@code link};
         *       whole {@code svg} and {@code math} subtrees; and, wherever they stand, the SVG animation and
         *       embedding elements ({@code animate}, {@code set}, {@code animateMotion}, {@code animateTransform},
         *       {@code animateColor}, {@code discard}, {@code handler}, {@code listener}, {@code foreignObject});
         *   <li>a {@code form} is unwrapped: its content stays, the element (and so its submission) goes;
         *   <li>a {@code meta} whose {@code http-equiv} is anything but {@code content-type},
         *       {@code content-language} or {@code x-ua-compatible} (a refresh, {@code set-cookie}, a policy);
         *   <li>a {@code style} element or attribute carrying script ({@code expression(}, {@code javascript:},
         *       {@code vbscript:}, {@code behavior:}, {@code -moz-binding});
         *   <li>every {@code on*} event attribute, {@code formaction} and {@code xml:base};
         *   <li>a link or source attribute ({@code href} in any namespace, {@code src}, {@code action},
         *       {@code data}, {@code background}, {@code poster}, {@code srcset}, {@code codebase},
         *       {@code dynsrc}, {@code lowsrc}, {@code longdesc}, {@code cite}, {@code icon}, {@code manifest},
         *       {@code archive}, {@code classid}) whose target is a {@code javascript:} or {@code vbscript:} URL or a
         *       {@code data:} URL that is not a raster image, and every {@code srcdoc};
         *   <li>an animation value ({@code to}, {@code from}, {@code values}, {@code by}) carrying such a URL, and an
         *       {@code attributeName} naming an event handler or a link.
         * </ul>
         *
         * <p>{@code svg} and {@code math} go whole rather than element by element because none of the published
         * stylesheets writes either: every vendored sample rendered with its own stylesheet and with every version's
         * {@code main.xsl} (946 renders, 2026-11-26) contains neither. They can only arrive from a document's own
         * narrative, which the 7.0 and later sets copy through with {@code xsl:copy-of}, and SVG is where scripts hide
         * in attributes a blocklist does not know ({@code <set attributeName="onmouseover" to="…">}).
         *
         * <p>This is a blocklist, and it leaves external stylesheets, images and links that do not run code (they can
         * still reveal that the document was opened): the sandbox and Content-Security-Policy the class documentation
         * asks for remain the first line of defence.
         */
        REMOVE,
        /** Keeps the HTML exactly as the published stylesheets produce it. */
        KEEP
    }

    /**
     * The filter behind {@link Scripts#REMOVE}: an identity transform over the rendered tree that drops active content.
     * It works on the tree, not the text, so an attribute value is matched after entity decoding, and whitespace and
     * control characters a browser ignores inside a URL scheme ({@code java&#9;script:}) are removed before matching.
     */
    static final String SCRIPT_FREE = """
            <xsl:stylesheet version="3.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                            xmlns:f="urn:forge:script-free" exclude-result-prefixes="f">
              <xsl:mode on-no-match="shallow-copy"/>

              <!-- An attribute value as a browser reads a URL in it: no whitespace or control characters, lower case. -->
              <xsl:function name="f:norm">
                <xsl:param name="v"/>
                <xsl:sequence select="lower-case(replace(string($v), '[\\s\\p{Cc}]', ''))"/>
              </xsl:function>
              <!-- A javascript:/vbscript: URL, or a data: URL that is not a raster image. -->
              <xsl:function name="f:active-url">
                <xsl:param name="v"/>
                <xsl:variable name="u" select="f:norm($v)"/>
                <xsl:sequence select="matches($u, '^(javascript|vbscript):')
                                      or (starts-with($u, 'data:')
                                          and not(matches($u, '^data:image/(png|jpe?g|gif|webp|bmp)([;,]|$)')))"/>
              </xsl:function>
              <!-- An animation value list (values="a;b;c") with such a URL in any item. -->
              <xsl:function name="f:active-list">
                <xsl:param name="v"/>
                <xsl:sequence select="some $item in tokenize(string($v), ';') satisfies f:active-url($item)"/>
              </xsl:function>

              <xsl:template match="*[lower-case(local-name()) = ('script', 'iframe', 'frame', 'frameset', 'object',
                                   'embed', 'applet', 'portal', 'base', 'link', 'svg', 'math',
                                   'animate', 'set', 'animatemotion', 'animatetransform', 'animatecolor', 'discard',
                                   'handler', 'listener', 'foreignobject')]"/>
              <xsl:template match="*[lower-case(local-name()) = 'form']">
                <xsl:apply-templates/>
              </xsl:template>
              <xsl:template match="*[lower-case(local-name()) = 'meta'][@*[lower-case(local-name()) = 'http-equiv']]
                                   [not(lower-case(normalize-space(@*[lower-case(local-name()) = 'http-equiv'][1]))
                                        = ('content-type', 'content-language', 'x-ua-compatible'))]"/>
              <xsl:template match="*[lower-case(local-name()) = 'style'][matches(f:norm(.),
                                   'expression\\(|javascript:|vbscript:|behavior:|-moz-binding')]"/>
              <xsl:template match="@*[lower-case(local-name()) = 'style'][matches(f:norm(.),
                                   'expression\\(|javascript:|vbscript:|behavior:|-moz-binding')]"/>

              <xsl:template match="@*[starts-with(lower-case(local-name()), 'on')]"/>
              <xsl:template match="@*[lower-case(local-name()) = ('formaction', 'srcdoc')]"/>
              <xsl:template match="@xml:base | @*[lower-case(name()) = 'xml:base']"/>
              <xsl:template match="@*[lower-case(local-name()) = ('href', 'src', 'action', 'data', 'background', 'poster',
                                    'srcset', 'codebase', 'dynsrc', 'lowsrc', 'longdesc', 'cite', 'icon', 'manifest',
                                    'archive', 'classid')][f:active-url(.)]"/>
              <xsl:template match="@*[lower-case(local-name()) = ('to', 'from', 'values', 'by')][f:active-list(.)]"/>
              <xsl:template match="@*[lower-case(local-name()) = 'attributename']
                                   [matches(f:norm(.), '^(on|(xlink:)?href$|src$|action$|formaction$|style$)')]"/>
            </xsl:stylesheet>
            """;

    /** Compiled on first use, after the class's static state (the resolver) is set up. */
    private static final class ScriptFree {
        static final Templates TEMPLATES = compileFilter();
    }

    /**
     * A rendered document.
     *
     * @param html the national health IT centre's HTML for the document
     * @param version the stylesheet version it was rendered with
     * @param declared the stylesheet the document named, {@code null} when it named none
     */
    public record Rendered(String html, String version, String declared) {}

    /** Limits for the strict rendering path, measured in UTF-8 bytes for both outputs. */
    public record StrictOptions(int maxInputBytes, int maxIntermediateBytes, int maxHtmlBytes) {
        public StrictOptions {
            if (maxInputBytes <= 0 || maxIntermediateBytes <= 0 || maxHtmlBytes <= 0) {
                throw new IllegalArgumentException("limits must be positive");
            }
        }
    }

    /**
     * Strict output and the identities of the rules and resources used to produce it.
     *
     * @param unprocessedParts how many parts of the page give way to the words {@code [ei saa töödelda]}, in the
     *     language of the document; when there is one, a line at the top of the page says so
     */
    public record StrictRendered(
            String html,
            String version,
            String entry,
            String declared,
            String resourceManifestSha256,
            String rendererVersion,
            int unprocessedParts) {
        /** A page on which every part is shown. */
        public StrictRendered(
                String html,
                String version,
                String entry,
                String declared,
                String resourceManifestSha256,
                String rendererVersion) {
            this(html, version, entry, declared, resourceManifestSha256, rendererVersion, 0);
        }
    }

    /**
     * Renders a national CDA document for reading under the strict policy (forge-ee-xsl/strict-policy): only an
     * entry the pinned catalogue approves renders, every resource it reads must match its pinned digest, the
     * stylesheet's output is reparsed as HTML and rebuilt from an allowlist. A part that cannot be shown safely gives
     * way to fixed words, and the rest is shown; a problem that has no place on the page fails the whole render. The
     * result is a complete page or an exception, and it is still untrusted: show it in a sandboxed frame under a restrictive Content-Security-Policy.
     *
     * @throws NullPointerException when {@code cda} or {@code options} is null
     * @throws CdaXmlException with one of the fixed categories {@code INVALID_XML}, {@code UNSUPPORTED_DOCUMENT},
     *     {@code UNSUPPORTED_STYLESHEET}, {@code RESOURCE_DENIED}, {@code UNSAFE_FIDELITY}, {@code LIMIT_EXCEEDED} or
     *     {@code RENDER_FAILED} as its whole message
     */
    public static StrictRendered renderStrict(byte[] cda, StrictOptions options) {
        java.util.Objects.requireNonNull(cda, "cda");
        java.util.Objects.requireNonNull(options, "options");
        if (cda.length > options.maxInputBytes()) {
            throw new CdaXmlException("LIMIT_EXCEEDED");
        }
        // One private copy: what is selected is exactly what is transformed, whatever the caller does with its array.
        cda = cda.clone();
        StrictInput input = strictSelection(cda);
        StrictStylesheetSelector.Selection selection = input.selection();
        StrictCatalogue catalogue;
        try {
            catalogue = StrictCatalogue.pinned();
        } catch (RuntimeException | ExceptionInInitializerError ex) {
            throw new CdaXmlException("RENDER_FAILED");
        }
        StrictCatalogue.Entry entry = catalogue.entry(selection.entry());
        if (entry == null || !entry.renders()) {
            throw new CdaXmlException("UNSUPPORTED_STYLESHEET");
        }
        // Rule 8: the page's own CSS and scripts act on classes and ids, and a copied narrative element keeps its
        // attributes, presentational ones included. None of REFUSED_ATTRIBUTES is a CDA attribute, so any is refused;
        // an ID only when the page acts on it. An element of the narrative with one gives way (rule 20); any other
        // element
        // belongs to no place on the page.
        StrictRender.Marked marked = marked(input, entry);
        // C3 and rule 8: the lab pages copy the document into an HTML comment, and a processing instruction whose data
        // ends in "--" ends that comment early, so the page's lab script fails and what follows becomes live markup.
        // Strict replaces that copy, so it would draw what the page does not: any instruction after the root's start
        // fails.
        if (input.bodyInstruction()) throw new CdaXmlException("UNSAFE_FIDELITY");
        String nonce = StrictRender.nonce();
        byte[] intermediate = StrictRender.transform(entry, cda, marked, nonce, options.maxIntermediateBytes());
        StrictHtmlReconstructor.Page page = StrictHtmlReconstructor.reconstruct(
                intermediate,
                options.maxIntermediateBytes(),
                options.maxHtmlBytes(),
                nonce,
                entry,
                StrictParts.Words.of(input.language()));
        if (marked != null && (marked.mark().in(page.html()) || marked.signs().in(page.html()))
                || page.html().contains(nonce)) throw new CdaXmlException("UNSAFE_FIDELITY");
        String version = entry.name().substring(0, entry.name().indexOf('/'));
        return new StrictRendered(
                page.html(),
                version,
                entry.name(),
                selection.href(),
                catalogue.sha256(),
                StrictRender.rendererVersion(),
                page.parts());
    }

    /** What the renderer changes in this document before the page is drawn, or null for nothing. */
    static StrictRender.Marked marks(byte[] cda, StrictCatalogue.Entry entry) {
        return marked(strictSelection(cda), entry);
    }

    /** The elements of the narrative that give way because of an attribute the page acts on, or null for none. */
    private static StrictRender.Marked marked(StrictInput input, StrictCatalogue.Entry entry) {
        var elements = new java.util.HashMap<Integer, Boolean>();
        for (Suspect suspect : input.suspects()) {
            if (suspect.id() != null && !entry.selectsId(suspect.id())) continue;
            if (suspect.element() < 0) throw new CdaXmlException("UNSAFE_FIDELITY");
            elements.put(suspect.element(), suspect.group());
        }
        java.util.Map<Integer, Boolean> denied = input.denied().givingWay(entry);
        for (String id : input.denied().ids(denied.keySet())) {
            Integer place = input.narrativeIds().get(id);
            if (place != null) elements.putIfAbsent(place, false);
        }
        var verdicts = input.denied().verdicts();
        var instead = input.denied().instead(entry, StrictParts.Words.of(input.language()).stopped);
        var unread = input.denied().unread();
        var named = input.denied().named(entry, StrictParts.Words.of(input.language()));
        var texts = input.denied().texts(entry);
        if (elements.isEmpty()
                && verdicts.isEmpty()
                && named.isEmpty()
                && instead.isEmpty()
                && unread.isEmpty()
                && input.lost().isEmpty()) return null;
        var mark = StrictMarkedDocument.Mark.notIn(input.privateUse());
        var signs = mark == null ? null : StrictLostMarks.Signs.notIn(input.privateUse(), mark, texts.size());
        if (signs == null) throw new CdaXmlException("UNSAFE_FIDELITY");
        // The sign for a deleted text puts the words where it stands and leaves what is round it.
        instead.replaceAll(
                (value, text) -> text.equals(StrictDenied.UNREADABLE) ? String.valueOf(signs.deleted()) : text);
        var words = StrictParts.Words.of(input.language());
        var numbers = new java.util.HashMap<Integer, Integer>();
        var sentences = new java.util.ArrayList<String>();
        texts.forEach((place, refused) -> {
            numbers.put(place, sentences.size());
            sentences.add((refused ? words.deniedHere + " " : "") + words.asWritten);
        });
        return new StrictRender.Marked(
                mark,
                elements,
                denied,
                input.denied().unanswered(entry),
                verdicts,
                instead,
                unread,
                named,
                denied.isEmpty() ? Set.of() : StrictDenied.literals(entry),
                input.lost(),
                signs,
                numbers,
                sentences);
    }

    /**
     * An attribute the page may act on.
     *
     * @param id the id it gives, or null for an attribute refused in every entry
     * @param element the element of the narrative that gives way for it, counted from 0 in the order of the document,
     *     or -1 when it stands outside the narrative
     * @param group whether that element is a table or a list
     */
    private record Suspect(String id, int element, boolean group) {}

    /** What the selection parse found: the stylesheet, and what in the document the page could act on. */
    private record StrictInput(
            StrictStylesheetSelector.Selection selection,
            java.util.List<Suspect> suspects,
            boolean bodyInstruction,
            String language,
            java.util.BitSet privateUse,
            StrictDenied denied,
            java.util.Map<String, Integer> narrativeIds,
            StrictLostMarks.Places lost) {}

    /**
     * HTML policy rule 8: attributes a copied narrative element would carry into the page, where they hide, move or
     * restyle text the strict page shows plainly: a class the page's CSS selects, a text or background colour (white
     * on white), a background image, a font face that draws other glyphs. None is a CDA attribute.
     */
    static final Set<String> REFUSED_ATTRIBUTES = Set.of("class", "color", "bgcolor", "background", "face");

    /**
     * C2/C3: a hardened parse of the document that also finds its single stylesheet instruction, and the attributes
     * a browser would read as a class, an id or a presentational attribute once copied into the page (no namespace, any case: HTML attribute names
     * are case-insensitive).
     */
    private static StrictInput strictSelection(byte[] cda) {
        try {
            var reader = StrictXml.reader(null);
            var handler = new org.xml.sax.helpers.DefaultHandler() {
                private org.xml.sax.Locator locator;

                @Override
                public void setDocumentLocator(org.xml.sax.Locator locator) {
                    this.locator = locator;
                }

                @Override
                public void startElement(String uri, String localName, String qName, org.xml.sax.Attributes attributes)
                        throws org.xml.sax.SAXException {
                    if (!rootSeen) {
                        if (!(locator instanceof org.xml.sax.ext.Locator2 l) || !"1.0".equals(l.getXMLVersion())) {
                            throw new org.xml.sax.SAXException();
                        }
                        String encoding = l.getEncoding();
                        if (encoding == null
                                || !(encoding.equalsIgnoreCase("UTF-8")
                                        || encoding.equalsIgnoreCase("UTF-16")
                                        || encoding.equalsIgnoreCase("UTF-16LE")
                                        || encoding.equalsIgnoreCase("UTF-16BE"))) {
                            throw new org.xml.sax.SAXException();
                        }
                        rootSeen = true;
                        if (!"urn:hl7-org:v3".equals(uri) || !"ClinicalDocument".equals(localName)) {
                            throw new org.xml.sax.SAXException();
                        }
                    } else if ("urn:hl7-org:v3".equals(uri) && "nonXMLBody".equals(localName)) {
                        nonXmlBody = true;
                    }
                    int ordinal = ++elements;
                    boolean hl7 = "urn:hl7-org:v3".equals(uri);
                    denied.start(ordinal, uri, localName, attributes);
                    if (narrative < 0 && hl7 && localName.equals("text") && "section".equals(open.peek())) {
                        narrative = open.size();
                    }
                    if (narrative >= 0)
                        lost.start(ordinal, localName, hl7 && StrictLostMarks.isDeleted(localName, attributes));
                    if (open.size() == 1 && hl7 && localName.equals("languageCode") && language == null) {
                        language = attributes.getValue("", "code");
                    }
                    int table = tables.isEmpty() ? -1 : tables.peek();
                    if (hl7 && localName.equals("table")) table = ordinal;
                    tables.push(table);
                    open.push(hl7 ? localName : "");
                    // A part of a table gives way with its table.
                    int place = narrative < 0
                            ? -1
                            : table >= 0 && StrictMarkedDocument.TABLE_PARTS.contains(localName) ? table : ordinal;
                    boolean group = place >= 0 && (place == table && table >= 0 || localName.equals("list"));
                    for (int i = 0; i < attributes.getLength(); i++) {
                        note(attributes.getValue(i));
                        if (!attributes.getURI(i).isEmpty()) continue;
                        String name = StrictHtmlReconstructor.asciiLower(attributes.getQName(i));
                        if (narrative >= 0 && name.equals("id"))
                            narrativeIds.putIfAbsent(attributes.getValue(i), ordinal);
                        if (StrictMarkedDocument.refused(localName, name))
                            suspects.add(new Suspect(null, place, group));
                        else if (name.equals("id")) suspects.add(new Suspect(attributes.getValue(i), place, group));
                    }
                }

                @Override
                public void endElement(String uri, String localName, String qName) {
                    denied.end();
                    lost.end();
                    open.pop();
                    tables.pop();
                    if (open.size() == narrative) narrative = -1;
                }

                @Override
                public void characters(char[] ch, int start, int length) {
                    StrictMarkedDocument.Mark.note(ch, start, length, privateUse);
                    denied.text(ch, start, length);
                    lost.text(ch, start, length);
                }

                private void note(String value) {
                    StrictMarkedDocument.Mark.note(value.toCharArray(), 0, value.length(), privateUse);
                }

                private boolean bodyInstruction;
                private int elements = -1;
                private int narrative = -1;
                private String language;
                private final java.util.Deque<String> open = new java.util.ArrayDeque<>();
                private final java.util.Deque<Integer> tables = new java.util.ArrayDeque<>();
                private final java.util.List<Suspect> suspects = new java.util.ArrayList<>();
                private final java.util.BitSet privateUse = new java.util.BitSet();
                private final StrictDenied denied = new StrictDenied();
                private final StrictLostMarks lost = new StrictLostMarks();
                private final java.util.Map<String, Integer> narrativeIds = new java.util.HashMap<>();
                private boolean rootSeen;
                private boolean nonXmlBody;
                private int stylesheetCount;
                private String stylesheet;

                @Override
                public void processingInstruction(String target, String data) {
                    if (rootSeen) bodyInstruction = true;
                    if (!rootSeen && "xml-stylesheet".equals(target)) {
                        stylesheetCount++;
                        if (stylesheetCount == 1) stylesheet = data;
                    }
                }

                @Override
                public void error(org.xml.sax.SAXParseException ex) throws org.xml.sax.SAXException {
                    throw ex;
                }

                @Override
                public void fatalError(org.xml.sax.SAXParseException ex) throws org.xml.sax.SAXException {
                    throw ex;
                }
            };
            reader.setContentHandler(handler);
            reader.setErrorHandler(handler);
            reader.parse(new org.xml.sax.InputSource(new ByteArrayInputStream(cda)));
            // C7: a Base64 PDF body has no HTML view here; the host may route it to a PDF viewer.
            if (handler.nonXmlBody) throw new CdaXmlException("UNSUPPORTED_DOCUMENT");
            handler.lost.places().deleted().addAll(handler.denied.deleted());
            StrictStylesheetSelector.Selection selection =
                    handler.stylesheetCount == 1 ? StrictStylesheetSelector.select(handler.stylesheet) : null;
            if (selection == null) throw new CdaXmlException("UNSUPPORTED_STYLESHEET");
            return new StrictInput(
                    selection,
                    handler.suspects,
                    handler.bodyInstruction,
                    handler.language,
                    handler.privateUse,
                    handler.denied,
                    handler.narrativeIds,
                    handler.lost.places());
        } catch (javax.xml.parsers.ParserConfigurationException
                | org.xml.sax.SAXNotRecognizedException
                | org.xml.sax.SAXNotSupportedException
                | UnsupportedOperationException ex) {
            throw new CdaXmlException("RENDER_FAILED");
        } catch (org.xml.sax.SAXException | java.io.IOException ex) {
            throw new CdaXmlException("INVALID_XML");
        }
    }

    /**
     * The stylesheet a document names in its {@code xml-stylesheet} instruction, if any. Only a live instruction in
     * the prolog counts: one inside a comment ({@code <!--<?xml-stylesheet href="…5.0…"?>-->}, as documents that
     * changed stylesheet carry) or after the root element's start tag names nothing.
     */
    public static Optional<String> declaredStylesheet(byte[] cda) {
        String head = new String(cda, 0, Math.min(cda.length, 4096), StandardCharsets.UTF_8);
        Matcher m = PI.matcher(prolog(head));
        return m.find() ? Optional.of(m.group(1)) : Optional.empty();
    }

    /** A comment, or one the 4 KB head cuts off. */
    private static final Pattern COMMENT = Pattern.compile("<!--.*?(?:-->|\\z)", Pattern.DOTALL);

    /** The start of the root element: {@code <} and a name character. */
    private static final Pattern ELEMENT = Pattern.compile("<[\\p{L}_:]");

    /** The document's prolog without its comments: what precedes the root element. */
    static String prolog(String head) {
        String text = COMMENT.matcher(head).replaceAll("");
        Matcher root = ELEMENT.matcher(text);
        return root.find() ? text.substring(0, root.start()) : text;
    }

    /**
     * Renders a national CDA document with the stylesheet it names (its vendored copy), without active content
     * ({@link Scripts#REMOVE}).
     *
     * @throws CdaXmlException when the document cannot be transformed
     */
    public static Rendered render(byte[] cda) {
        return render(cda, Scripts.REMOVE);
    }

    /**
     * Renders a national CDA document with the stylesheet it names (its vendored copy).
     *
     * @param scripts whether the active content of the published HTML is removed or kept
     * @throws CdaXmlException when the document cannot be transformed
     */
    public static Rendered render(byte[] cda, Scripts scripts) {
        String declared = declaredStylesheet(cda).orElse(null);
        String version = DEFAULT_VERSION;
        String entry = "main.xsl";
        if (declared != null) {
            Matcher m = PUBLISHED.matcher(declared.trim());
            if (m.matches()
                    && VERSIONS.contains(m.group(1))
                    && plainPath(m.group(2))
                    && exists(m.group(1) + "/" + m.group(2))) {
                version = m.group(1);
                entry = m.group(2);
            }
        }
        return render(cda, scripts, version, entry, declared);
    }

    /** As {@link #render(byte[], Scripts)} with this stylesheet, whether or not that method selects it. */
    static Rendered render(byte[] cda, Scripts scripts, String version, String entry, String declared) {
        String key = version + "/" + entry;
        Templates templates = COMPILED.get(key);
        if (templates == null) {
            templates = compile(key);
            COMPILED.put(key, templates);
        }
        try {
            StringWriter out = new StringWriter();
            var transformer = templates.newTransformer();
            transformer.setURIResolver(RESOLVER);
            // Shown as HTML whatever a set declares (2.0 declares HTML version 1.0, which Saxon refuses).
            transformer.setOutputProperty(javax.xml.transform.OutputKeys.METHOD, "html");
            transformer.setOutputProperty(javax.xml.transform.OutputKeys.VERSION, "5.0");
            StreamSource source = new StreamSource(new ByteArrayInputStream(cda));
            if (scripts == Scripts.KEEP) {
                transformer.transform(source, new StreamResult(out));
            } else {
                // The published stylesheet's tree goes through the filter as SAX events; the filter serializes it
                // with the published stylesheet's own output settings (doctype, encoding, indentation).
                TransformerHandler filter =
                        ((SAXTransformerFactory) factory()).newTransformerHandler(ScriptFree.TEMPLATES);
                filter.getTransformer().setOutputProperties(transformer.getOutputProperties());
                filter.setResult(new StreamResult(out));
                transformer.transform(source, new SAXResult(filter));
            }
            return new Rendered(out.toString(), version, declared);
        } catch (TransformerException ex) {
            throw new CdaXmlException(
                    "cannot render the document with the " + version + " stylesheets: " + ex.getMessageAndLocation());
        }
    }

    private static Templates compile(String path) {
        try {
            return factory().newTemplates(RESOLVER.resolve(path, SCHEME));
        } catch (TransformerException ex) {
            throw new CdaXmlException("cannot compile the vendored stylesheets " + path + ": " + ex.getMessage());
        }
    }

    /** The {@link Scripts#REMOVE} filter on its own, over a well-formed (X)HTML string. */
    static String removeActiveContent(String xhtml) {
        try {
            StringWriter out = new StringWriter();
            var transformer = ScriptFree.TEMPLATES.newTransformer();
            transformer.setOutputProperty(javax.xml.transform.OutputKeys.METHOD, "html");
            transformer.setOutputProperty(javax.xml.transform.OutputKeys.VERSION, "5.0");
            transformer.transform(new StreamSource(new StringReader(xhtml)), new StreamResult(out));
            return out.toString();
        } catch (TransformerException ex) {
            throw new CdaXmlException("cannot filter the HTML: " + ex.getMessageAndLocation());
        }
    }

    private static Templates compileFilter() {
        try {
            return factory().newTemplates(new StreamSource(new StringReader(SCRIPT_FREE), SCHEME + "script-free.xsl"));
        } catch (TransformerException ex) {
            throw new IllegalStateException("cannot compile the script-free filter: " + ex.getMessage(), ex);
        }
    }

    private static TransformerFactory factory() throws TransformerConfigurationException {
        // Saxon-HE, named explicitly so the JDK's XSLTC is never picked (see build.gradle.kts).
        TransformerFactory f = new net.sf.saxon.TransformerFactoryImpl();
        f.setFeature(XMLConstants.FEATURE_SECURE_PROCESSING, true);
        // Everything resolves through RESOLVER from the classpath; nothing else is reachable.
        setIfSupported(f, XMLConstants.ACCESS_EXTERNAL_DTD, "");
        setIfSupported(f, XMLConstants.ACCESS_EXTERNAL_STYLESHEET, "");
        f.setURIResolver(RESOLVER);
        return f;
    }

    private static void setIfSupported(TransformerFactory f, String name, String value) {
        try {
            f.setAttribute(name, value);
        } catch (IllegalArgumentException ex) {
            // An older or other JAXP implementation without the limit: nothing to lift.
        }
    }

    /**
     * Whether a stylesheet path names a file inside its version's folder: no {@code .} or {@code ..} segment, no empty
     * segment and no backslash. Otherwise {@code 8.1/XSL/../1.0/0.9/main.xsl} would reach another version's file from
     * a directory classpath, and the render would report 8.1 for it.
     */
    private static boolean plainPath(String path) {
        if (path.indexOf('\\') >= 0) return false;
        for (String segment : path.split("/", -1)) {
            if (segment.isEmpty() || segment.equals(".") || segment.equals("..")) return false;
        }
        return true;
    }

    private static boolean exists(String path) {
        return CdaStylesheets.class.getResource(XSL_ROOT + path) != null;
    }

    /** Includes, imports and document() inside the vendored set, resolved against the vendored copy only. */
    private static final URIResolver RESOLVER = new URIResolver() {
        @Override
        public Source resolve(String href, String base) throws TransformerConfigurationException {
            String dir = base == null || !base.startsWith(SCHEME) ? "" : base.substring(SCHEME.length());
            int slash = dir.lastIndexOf('/');
            dir = slash < 0 ? "" : dir.substring(0, slash + 1);
            Matcher published = PUBLISHED.matcher(href.trim());
            String path = published.matches()
                    ? normalize(published.group(1) + "/" + published.group(2))
                    : normalize(href.startsWith(SCHEME) ? href.substring(SCHEME.length()) : dir + href);
            InputStream in = path == null ? null : CdaStylesheets.class.getResourceAsStream(XSL_ROOT + path);
            if (in == null) {
                if (href.endsWith(".xml")) {
                    // A document() target the publication does not serve (PS/voc.xml …): an empty document.
                    StreamSource empty = new StreamSource(new StringReader("<empty/>"));
                    empty.setSystemId(SCHEME + (path == null ? href : path));
                    return empty;
                }
                throw new TransformerConfigurationException("not in the vendored stylesheets: " + href);
            }
            StreamSource source;
            try (in) {
                source = new StreamSource(new ByteArrayInputStream(dialect(in.readAllBytes(), path)));
            } catch (java.io.IOException ex) {
                throw new TransformerConfigurationException("cannot read the vendored stylesheet " + path, ex);
            }
            source.setSystemId(SCHEME + path);
            return source;
        }
    };

    /** Microsoft's XSLT extension namespace: the national 8.x stylesheets call its {@code node-set()}. */
    static final String MSXSL = "urn:schemas-microsoft-com:xslt";

    static final String EXSLT_COMMON = "http://exslt.org/common";

    /**
     * The vendored stylesheet as the JDK's processor reads it. the national 8.x sets use {@code msxsl:node-set()}, which
     * the JDK does not know; its EXSLT {@code node-set()} is the same function, so the namespace is mapped to EXSLT's.
     * The files themselves stay as published.
     */
    static byte[] dialect(byte[] xsl, String path) {
        if (!path.endsWith(".xsl")) {
            return xsl;
        }
        String text = new String(xsl, StandardCharsets.UTF_8);
        return text.contains(MSXSL) ? text.replace(MSXSL, EXSLT_COMMON).getBytes(StandardCharsets.UTF_8) : xsl;
    }

    /** {@code a/b/../c.xsl} to {@code a/c.xsl}; {@code null} for a path leaving the set or naming a protocol. */
    static String normalize(String path) {
        if (path.contains(":")) {
            return null;
        }
        java.util.Deque<String> parts = new java.util.ArrayDeque<>();
        for (String p : path.split("/")) {
            if (p.isEmpty() || p.equals(".")) {
                continue;
            }
            if (p.equals("..")) {
                if (parts.isEmpty()) {
                    return null;
                }
                parts.removeLast();
            } else {
                parts.addLast(p);
            }
        }
        return String.join("/", parts);
    }
}
