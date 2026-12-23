package org.helex.forge.cda.xsl;

import java.io.IOException;
import java.io.InputStream;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HexFormat;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;

/**
 * The pinned strict-rendering catalogue: which entries the strict path renders, the exact bytes of every resource
 * each entry may read, and the reviewed structural records that classify trusted stylesheet output. Its SHA-256 is
 * the {@code resourceManifestSha256} of every strict result, so any change to an entry, digest or record changes the
 * identity a caller records.
 *
 * <p>Tab-separated lines, {@code #} comments:
 *
 * <pre>
 * entry     ENTRY  STATUS  NOTE
 * resource  ENTRY  PATH  SHA256
 * hide      ENTRY  class|id  TOKEN
 * preline   ENTRY  class  TOKEN
 * flag      ENTRY  class  TOKEN  text|box
 * select    ENTRY  id|id-prefix  TOKEN
 * module    ENTRY  PATH
 * record    ID  FILE  FILE_SHA256  ELEMENT_PATH  TAG  ACTION  REASON  [STYLE  [EXPLANATION]]
 * heading   ID  TEXT
 * note      ID  TEXT  [ID...]
 * </pre>
 *
 * A record applies to every entry whose resources include its file with the same digest. Only {@code pilot}
 * entries render; any other status is unsupported. A module is a forge-owned stylesheet under {@code strict/}, pinned
 * as one of the entry's resources, that the renderer compiles over the entry: the entry is imported and the modules
 * included, so a module's templates take precedence over the vendored ones. A {@code select} line names an id the
 * entry's page acts on (its CSS selects it, its scripts name it, or its own markup writes it), or the literal start of
 * one a template or script builds; a document that carries such an id fails the render (HTML policy rule 8). A
 * {@code flag} line names a class by which alone the page marks an abnormal finding (HTML policy rule 12). A
 * {@code KEEP} record may name the inline style a reviewer accepted at its site ({@link StrictPlaceStyle}).
 * A {@code heading} line puts a heading the product owner decided before the table a {@code KEEP} record names (HTML
 * policy rule 13), a {@code note} line a note (rule 14), which stands there when one of
 * the cells it names, or without any a cell of the table, shows a value.
 */
final class StrictCatalogue {
    static final String RESOURCE = CdaStylesheets.XSL_ROOT + "strict/catalogue.tsv";

    /** The instructions only a record that guards or spaces may name; none is an element of HTML the pages write. */
    private static final Set<String> INSTRUCTIONS = Set.of("for-each", "value-of", "variable");

    /** What reconstruction does with an element a record marks as trusted stylesheet output. */
    enum Action {
        /** UI-only chrome, controls or a raw source copy: dropped with its content. */
        DROP,
        /** Content the published screen view hides until a click or print: shown. */
        KEEP,
        /** A clinical checkbox or radio: replaced by the text {@code [x]} or {@code [ ]}. */
        CONTROL,
        /** A stylesheet image: kept only as a validated PNG/JPEG data URI. */
        IMAGE,
        /** A section the published view fills with JavaScript: the whole document is unsupported. */
        UNSUPPORTED,
        /**
         * Not an element of the page but an {@code xsl:if} on the document's version ({@link StrictInstrumenter#VERSION}):
         * what the stylesheet draws in it for older documents is drawn for every document (HTML policy rule 17).
         */
        ALWAYS,
        /**
         * Such an {@code xsl:if} too, round the heading or the cell with the name of a pathology examination: where the
         * stylesheet leaves it out and a result would not say of what, one of ours stands there (rule 18).
         */
        NAME,
        /**
         * The heading or the cell of a pathology specimen: one with its adequacy stands after it, when a specimen of the
         * table has it (rule 19).
         */
        ADEQUACY,
        /**
         * An {@code xsl:for-each} that writes each value directly after the one before, where only one is expected: a
         * document with a second is refused, or 5 and 72 would read 572 (rule 22). Also an {@code xsl:value-of}, with
         * the one directly before it, and an {@code xsl:param} of which the template shows only the first element.
         */
        SINGLE,
        /**
         * Such an {@code xsl:for-each} over names or instructions: several may stand there, but a document is refused
         * when a digit would touch a digit, or "1 tbl x 3" and "2 tbl x 2" would read "1 tbl x 32 tbl x 2" (rule 22).
         */
        APART,
        /**
         * The {@code xsl:variable} with the reference of a row that shows several lab results, or the {@code xsl:param}
         * a reference is written from: refused when the numbers or units of two references would meet (rule 22).
         */
        REFERENCE,
        /**
         * The {@code xsl:variable} with the reference that an older lab table compares a result with: refused when the
         * page would leave a result unmarked because it cannot compare the two (rule 24).
         */
        COMPARED,
        /**
         * An {@code xsl:for-each}, or the {@code xsl:value-of} of a unit, where the unit follows its number with nothing
         * between them: a space stands there, or 65 and 1/min would read 651/min (rule 25).
         */
        SPACE,
        /**
         * The {@code xsl:variable} an older lab table takes its analyses or its times from. It has a column for each time
         * and a result stands under its own, so one without that time would be missing: refused (rule 26).
         */
        DATED,
        /**
         * The {@code xsl:variable} with the laboratory section of a referral whose table is that of the narrative: a line
         * after it names each analysis that the narrative does not have (rule 21).
         */
        NARRATIVE,
        /**
         * Where a lab table that marks by comparing writes a result or the unit of a reference: the {@code
         * xsl:call-template} or {@code xsl:value-of}. The unit of the result and that of the reference stand there when
         * they differ, and words when the two are not compared (rule 28).
         */
        UNITS;

        /** The instructions a record that marks no element may name; none for any other record. */
        Set<String> guarded() {
            return switch (this) {
                case SINGLE -> Set.of("for-each", "value-of", "param");
                case APART -> Set.of("for-each");
                case REFERENCE -> Set.of("variable", "param");
                case COMPARED, DATED, NARRATIVE -> Set.of("variable");
                case SPACE -> Set.of("for-each", "value-of");
                case UNITS -> Set.of("call-template", "value-of");
                default -> Set.of();
            };
        }

        /** Whether the record names a place in the stylesheet and marks no element of the page. */
        boolean addsToThePage() {
            return this == ALWAYS || this == NAME || this == ADEQUACY || this == SPACE || this == UNITS;
        }
    }

    /**
     * {@code style} is the inline style accepted at this site, as the stylesheet writes it, or null; {@code before} the
     * decided heading or note put before it, or null; {@code follows} the ids of the cells one of which must stand
     * directly before this one, or empty (HTML policy rule 15); {@code ownRow} that a {@code rowspan} of 0 in this row
     * is one row (rule 16); {@code results} the ids of the cells a note is about, or empty (rule 14); {@code
     * attributeResult} that this cell also shows a result that has no text but stands in attributes (rule 21).
     */
    record Record(
            String id,
            String file,
            String fileSha256,
            String path,
            String tag,
            Action action,
            String reason,
            String style,
            String before,
            Set<String> follows,
            boolean ownRow,
            Set<String> results,
            boolean attributeResult) {
        /** A note is about the results of its table: without one it is left out ({@code results}, or any cell). */
        boolean isNote() {
            return before != null && NOTES.contains(before);
        }
    }

    record Entry(
            String name,
            String status,
            Map<String, String> resources,
            Set<String> hiddenClasses,
            Set<String> hiddenIds,
            Set<String> prelineClasses,
            Set<String> flagClasses,
            Set<String> boxFlagClasses,
            List<String> modules,
            Map<String, Record> records,
            Set<String> selectedIds,
            Set<String> selectedIdPrefixes) {
        boolean renders() {
            return "pilot".equals(status);
        }

        /**
         * Whether the entry's page acts on an element with this id: a hidden or selected id, or one with a selected
         * prefix. Compared case-insensitively, wider than a standards-mode page matches, so a quirks-mode reading is
         * covered too.
         */
        boolean selectsId(String id) {
            String lower = StrictHtmlReconstructor.asciiLower(id);
            for (String s : hiddenIds) if (StrictHtmlReconstructor.asciiLower(s).equals(lower)) return true;
            for (String s : selectedIds)
                if (StrictHtmlReconstructor.asciiLower(s).equals(lower)) return true;
            for (String prefix : selectedIdPrefixes) {
                if (lower.startsWith(StrictHtmlReconstructor.asciiLower(prefix))) return true;
            }
            return false;
        }

        /** The records instrumenting one resource of this entry. */
        List<Record> recordsFor(String file) {
            List<Record> result = new ArrayList<>();
            for (Record r : records.values()) if (r.file().equals(file)) result.add(r);
            return result;
        }
    }

    /**
     * The headings the product owner decided (HTML policy rule 13). A catalogue line with any other text is refused, so
     * nobody words a clinical page by editing it. The catalogue builder holds the same set.
     */
    static final Set<String> HEADINGS = Set.of("Täiendvaade");

    /** The notes the product owner decided (rule 14), held the same way. */
    static final Set<String> NOTES =
            Set.of("Selles dokumendi versioonis ei ole normist kõrvalekalduvad analüüside tulemused esile tõstetud.");

    private static final Pattern SHA = Pattern.compile("[0-9a-f]{64}");
    private static final Pattern ID = Pattern.compile("R[0-9a-f]{12}");
    private static final Pattern TOKEN = Pattern.compile("[A-Za-z0-9_-]+");
    /**
     * An id as the published markup writes it: 4.0 numbers its blocks {@code div[1]}, and the health certificates
     * name theirs in Estonian ({@code part-Töövõimetuslehed}).
     */
    private static final Pattern SELECTED = Pattern.compile("[\\p{L}\\p{N}_\\[\\]-]+");

    private final String sha256;
    private final Map<String, Entry> entries;

    private StrictCatalogue(String sha256, Map<String, Entry> entries) {
        this.sha256 = sha256;
        this.entries = entries;
    }

    String sha256() {
        return sha256;
    }

    Entry entry(String name) {
        return entries.get(name);
    }

    Map<String, Entry> entries() {
        return entries;
    }

    private static final class Holder {
        static final StrictCatalogue INSTANCE = loadPinned();
    }

    /** The catalogue shipped in this jar; a malformed catalogue makes every strict render fail. */
    static StrictCatalogue pinned() {
        return Holder.INSTANCE;
    }

    private static StrictCatalogue loadPinned() {
        try (InputStream in = CdaStylesheets.class.getResourceAsStream(RESOURCE)) {
            if (in == null) throw new IllegalStateException("strict catalogue missing");
            return parse(in.readAllBytes());
        } catch (IOException ex) {
            throw new IllegalStateException("strict catalogue unreadable", ex);
        }
    }

    static StrictCatalogue parse(byte[] bytes) {
        String text;
        try {
            text = java.nio.charset.StandardCharsets.UTF_8
                    .newDecoder()
                    .decode(java.nio.ByteBuffer.wrap(bytes))
                    .toString();
        } catch (java.nio.charset.CharacterCodingException ex) {
            throw new IllegalStateException("strict catalogue is not UTF-8");
        }
        Map<String, String> status = new LinkedHashMap<>();
        Map<String, Map<String, String>> resources = new LinkedHashMap<>();
        Map<String, Set<String>> classes = new LinkedHashMap<>();
        Map<String, Set<String>> ids = new LinkedHashMap<>();
        Map<String, Set<String>> prelines = new LinkedHashMap<>();
        Map<String, Set<String>> flags = new LinkedHashMap<>();
        Map<String, Set<String>> boxFlags = new LinkedHashMap<>();
        Map<String, Set<String>> selected = new LinkedHashMap<>();
        Map<String, Set<String>> selectedPrefixes = new LinkedHashMap<>();
        Map<String, List<String>> modules = new LinkedHashMap<>();
        Map<String, Record> records = new LinkedHashMap<>();
        Set<String> sites = new LinkedHashSet<>();
        int lineNo = 0;
        for (String line : text.split("\n", -1)) {
            lineNo++;
            if (line.isEmpty() || line.startsWith("#")) continue;
            String[] f = line.split("\t", -1);
            switch (f[0]) {
                case "entry" -> {
                    require(
                            f.length == 4
                                    && validPath(f[1])
                                    && TOKEN.matcher(f[2]).matches(),
                            lineNo);
                    require(status.putIfAbsent(f[1], f[2]) == null, lineNo);
                }
                case "resource" -> {
                    require(
                            f.length == 4
                                    && status.containsKey(f[1])
                                    && validPath(f[2])
                                    && SHA.matcher(f[3]).matches(),
                            lineNo);
                    require(
                            resources
                                            .computeIfAbsent(f[1], k -> new LinkedHashMap<>())
                                            .putIfAbsent(f[2], f[3])
                                    == null,
                            lineNo);
                }
                case "hide" -> {
                    require(
                            f.length == 4
                                    && status.containsKey(f[1])
                                    && ("id".equals(f[2]) ? SELECTED : TOKEN)
                                            .matcher(f[3])
                                            .matches(),
                            lineNo);
                    switch (f[2]) {
                        case "class" ->
                            classes.computeIfAbsent(f[1], k -> new LinkedHashSet<>())
                                    .add(f[3]);
                        case "id" ->
                            ids.computeIfAbsent(f[1], k -> new LinkedHashSet<>())
                                    .add(f[3]);
                        default -> require(false, lineNo);
                    }
                }
                case "preline", "flag" -> {
                    boolean flag = "flag".equals(f[0]);
                    require(
                            f.length == (flag ? 5 : 4)
                                    && (!flag || "box".equals(f[4]) || "text".equals(f[4]))
                                    && status.containsKey(f[1])
                                    && "class".equals(f[2])
                                    && TOKEN.matcher(f[3]).matches(),
                            lineNo);
                    (flag ? flags : prelines)
                            .computeIfAbsent(f[1], k -> new LinkedHashSet<>())
                            .add(f[3]);
                    if (flag && "box".equals(f[4]))
                        boxFlags.computeIfAbsent(f[1], k -> new LinkedHashSet<>())
                                .add(f[3]);
                }
                case "select" -> {
                    require(
                            f.length == 4
                                    && status.containsKey(f[1])
                                    && SELECTED.matcher(f[3]).matches(),
                            lineNo);
                    switch (f[2]) {
                        case "id" ->
                            selected.computeIfAbsent(f[1], k -> new LinkedHashSet<>())
                                    .add(f[3]);
                        case "id-prefix" ->
                            selectedPrefixes
                                    .computeIfAbsent(f[1], k -> new LinkedHashSet<>())
                                    .add(f[3]);
                        default -> require(false, lineNo);
                    }
                }
                case "module" -> {
                    require(
                            f.length == 3
                                    && status.containsKey(f[1])
                                    && validPath(f[2])
                                    && f[2].startsWith("strict/")
                                    && f[2].endsWith(".xsl"),
                            lineNo);
                    List<String> list = modules.computeIfAbsent(f[1], k -> new ArrayList<>());
                    require(!list.contains(f[2]), lineNo);
                    list.add(f[2]);
                }
                case "record" -> {
                    require(
                            f.length >= 8
                                    && f.length <= 10
                                    && ID.matcher(f[1]).matches()
                                    && validPath(f[2])
                                    && SHA.matcher(f[3]).matches()
                                    && f[4].startsWith("/")
                                    && TOKEN.matcher(f[5]).matches()
                                    && !f[7].isBlank(),
                            lineNo);
                    Action action;
                    try {
                        action = Action.valueOf(f[6]);
                    } catch (IllegalArgumentException ex) {
                        throw new IllegalStateException("strict catalogue line " + lineNo + " is malformed");
                    }
                    require((action == Action.ALWAYS || action == Action.NAME) == "if".equals(f[5]), lineNo);
                    require(
                            action.guarded().isEmpty()
                                    ? !INSTRUCTIONS.contains(f[5])
                                    : action.guarded().contains(f[5]),
                            lineNo);
                    require(action != Action.ADEQUACY || "th".equals(f[5]) || "td".equals(f[5]), lineNo);
                    String style = f.length > 8 ? f[8] : null;
                    require(
                            style == null
                                    || (action == Action.KEEP
                                            && !style.isBlank()
                                            && !"element".equals(f[5])
                                            && (f.length == 9 || !f[9].isBlank())
                                            && StrictPlaceStyle.acceptable(style, f.length == 10)),
                            lineNo);
                    require(
                            records.putIfAbsent(
                                            f[1],
                                            new Record(
                                                    f[1], f[2], f[3], f[4], f[5], action, f[7], style, null, Set.of(),
                                                    false, Set.of(), false))
                                    == null,
                            lineNo);
                    require(sites.add(f[2] + "\t" + f[3] + "\t" + f[4]), lineNo);
                }
                case "heading", "note" -> {
                    boolean note = "note".equals(f[0]);
                    require((note ? f.length >= 3 : f.length == 3) && (note ? NOTES : HEADINGS).contains(f[2]), lineNo);
                    Set<String> results = new LinkedHashSet<>(List.of(f).subList(3, f.length));
                    Record r = records.get(f[1]);
                    require(
                            r != null && r.action() == Action.KEEP && "table".equals(r.tag()) && r.before() == null,
                            lineNo);
                    require(results.size() == f.length - 3, lineNo);
                    for (String result : results)
                        require(
                                isKeptCell(records.get(result))
                                        && records.get(result).file().equals(r.file()),
                                lineNo);
                    records.put(
                            f[1],
                            new Record(
                                    r.id(),
                                    r.file(),
                                    r.fileSha256(),
                                    r.path(),
                                    r.tag(),
                                    r.action(),
                                    r.reason(),
                                    r.style(),
                                    f[2],
                                    r.follows(),
                                    r.ownRow(),
                                    Collections.unmodifiableSet(results),
                                    r.attributeResult()));
                }
                case "follows" -> {
                    require(f.length >= 3, lineNo);
                    Set<String> others = new LinkedHashSet<>(List.of(f).subList(2, f.length));
                    Record r = records.get(f[1]);
                    require(
                            isKeptCell(r)
                                    && r.follows().isEmpty()
                                    && others.size() == f.length - 2
                                    && !others.contains(r.id()),
                            lineNo);
                    for (String other : others)
                        require(
                                isKeptCell(records.get(other))
                                        && records.get(other).file().equals(r.file()),
                                lineNo);
                    records.put(
                            f[1],
                            new Record(
                                    r.id(),
                                    r.file(),
                                    r.fileSha256(),
                                    r.path(),
                                    r.tag(),
                                    r.action(),
                                    r.reason(),
                                    r.style(),
                                    r.before(),
                                    Collections.unmodifiableSet(others),
                                    r.ownRow(),
                                    r.results(),
                                    r.attributeResult()));
                }
                case "own-row" -> {
                    Record r = f.length == 2 ? records.get(f[1]) : null;
                    require(r != null && r.action() == Action.KEEP && "tr".equals(r.tag()) && !r.ownRow(), lineNo);
                    records.put(
                            f[1],
                            new Record(
                                    r.id(),
                                    r.file(),
                                    r.fileSha256(),
                                    r.path(),
                                    r.tag(),
                                    r.action(),
                                    r.reason(),
                                    r.style(),
                                    r.before(),
                                    r.follows(),
                                    true,
                                    r.results(),
                                    r.attributeResult()));
                }
                case "attribute-result" -> {
                    Record r = f.length == 2 ? records.get(f[1]) : null;
                    require(isKeptCell(r) && !r.attributeResult(), lineNo);
                    records.put(
                            f[1],
                            new Record(
                                    r.id(),
                                    r.file(),
                                    r.fileSha256(),
                                    r.path(),
                                    r.tag(),
                                    r.action(),
                                    r.reason(),
                                    r.style(),
                                    r.before(),
                                    r.follows(),
                                    r.ownRow(),
                                    r.results(),
                                    true));
                }
                default -> require(false, lineNo);
            }
        }
        Map<String, Entry> entries = new LinkedHashMap<>();
        status.forEach((name, state) -> {
            Map<String, String> res = resources.getOrDefault(name, Map.of());
            if (!res.containsKey(name)) {
                throw new IllegalStateException("strict catalogue entry " + name + " does not pin itself");
            }
            List<String> own = modules.getOrDefault(name, List.of());
            for (String module : own) {
                if (!res.containsKey(module)) {
                    throw new IllegalStateException("strict catalogue module " + module + " is not pinned for " + name);
                }
            }
            Map<String, Record> applicable = new LinkedHashMap<>();
            for (Record r : records.values()) {
                if (r.fileSha256().equals(res.get(r.file()))) applicable.put(r.id(), r);
            }
            entries.put(
                    name,
                    new Entry(
                            name,
                            state,
                            Collections.unmodifiableMap(res),
                            Collections.unmodifiableSet(classes.getOrDefault(name, Set.of())),
                            Collections.unmodifiableSet(ids.getOrDefault(name, Set.of())),
                            Collections.unmodifiableSet(prelines.getOrDefault(name, Set.of())),
                            Collections.unmodifiableSet(flags.getOrDefault(name, Set.of())),
                            Collections.unmodifiableSet(boxFlags.getOrDefault(name, Set.of())),
                            List.copyOf(own),
                            Collections.unmodifiableMap(applicable),
                            Collections.unmodifiableSet(selected.getOrDefault(name, Set.of())),
                            Collections.unmodifiableSet(selectedPrefixes.getOrDefault(name, Set.of()))));
        });
        return new StrictCatalogue(sha256(bytes), Collections.unmodifiableMap(entries));
    }

    static String sha256(byte[] bytes) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(bytes));
        } catch (NoSuchAlgorithmException ex) {
            throw new IllegalStateException(ex);
        }
    }

    private static boolean validPath(String path) {
        if (path.isEmpty()
                || !path.matches("[A-Za-z0-9._/-]+")
                || path.startsWith("/")
                || path.endsWith("/")
                || path.contains("//")) return false;
        for (String part : path.split("/")) if (part.equals(".") || part.equals("..")) return false;
        return true;
    }

    private static boolean isKeptCell(Record r) {
        return r != null && r.action() == Action.KEEP && "td".equals(r.tag());
    }

    private static void require(boolean condition, int lineNo) {
        if (!condition) throw new IllegalStateException("strict catalogue line " + lineNo + " is malformed");
    }
}
