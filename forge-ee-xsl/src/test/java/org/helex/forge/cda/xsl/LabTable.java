package org.helex.forge.cda.xsl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import org.jsoup.nodes.Element;
import org.jsoup.nodes.Node;
import org.jsoup.nodes.TextNode;
import tools.jackson.databind.JsonNode;

/**
 * The logical lab table a reader sees, read from either side of the equivalence: the strict view (forge's lab module)
 * and the published page as headless Chrome drew it (strict-labs/baseline). Text is compared as it is seen: white
 * space collapsed, line breaks only where the page keeps them.
 */
final class LabTable {
    private LabTable() {}

    /** One {@code div.analyseList}: its sample groups in order, or not drawn at all. */
    record Block(boolean drawn, List<Group> groups) {}

    /** A sample group under its heading: its date, or on an answer's page the lines about its specimen. */
    record Group(String date, List<Row> rows) {}

    /** An analysis row (shape 1–3) or a remark row (shape 0, text in {@code name}). */
    record Row(int level, int shape, String name, List<Result> results, String unit, String reference, String time) {
        static Row remark(int level, String text) {
            return new Row(level, 0, text, List.of(), null, null, null);
        }
    }

    record Result(String value, boolean abnormal, boolean bold) {}

    /** What the renderer writes for a part that cannot be shown; every document of these tests is Estonian. */
    static final String WORDS = StrictParts.Words.EST.part;

    private static final String MARKER = " (!)";
    /** The results of the published samples that stand beside them. */
    private static final List<String> UNCOMPARED_BY_CODE = List.of("7.68", "<20");

    /** The ranges that the published samples give another code than that of the normal one. */
    private static final java.util.regex.Pattern CODED_RANGE = java.util.regex.Pattern.compile("(>=7\\.0|<41)\\b");

    private static final String INDENT = "    ";
    static final List<String> HEADER = List.of("Analüüs", "Tulemus", "Ühik", "Ref.väärtus", "Kinnitamise aeg");
    /** The answers' lab table (strict/labs-answer.xsl): one per specimen, without a confirmation time. */
    static final List<String> ANSWER_HEADER = HEADER.subList(0, 4);

    private static final String LINES = " | ";

    // ===== The published page, as Chrome drew it =====

    static List<Block> fromBaseline(JsonNode page) {
        List<Block> blocks = new ArrayList<>();
        for (JsonNode block : page.get("blocks")) {
            if (!block.get("drawn").asBoolean()) {
                blocks.add(new Block(false, List.of()));
                continue;
            }
            List<Group> groups = new ArrayList<>();
            for (JsonNode group : block.get("groups")) {
                List<Row> rows = new ArrayList<>();
                for (JsonNode row : group.get("rows")) {
                    int level = row.get("level").asInt();
                    if (row.has("remark")) {
                        rows.add(Row.remark(level, seen(row.get("remark"))));
                        continue;
                    }
                    if (row.has("unknown")) throw new IllegalStateException("unrecognised row " + row);
                    List<Result> results = new ArrayList<>();
                    for (JsonNode result : row.get("results")) {
                        results.add(new Result(
                                seen(result.get("value")),
                                result.get("abnormal").asBoolean(),
                                result.get("bold").asBoolean()));
                    }
                    // An answer's cell stands also without a result; nothing is shown in it.
                    if (row.has("box")) results.removeIf(r -> r.value().isBlank());
                    rows.add(new Row(
                            level,
                            row.get("shape").asInt(),
                            seen(row.get("name")),
                            results,
                            seen(row.get("unit")),
                            seen(row.get("reference")),
                            seen(row.get("time"))));
                    if (row.has("box")) box(level, row.get("box")).ifPresent(rows::add);
                }
                groups.add(new Group(
                        group.has("specimen") ? specimen(group.get("specimen")) : seen(group.get("date")), rows));
            }
            blocks.add(new Block(true, groups));
        }
        return blocks;
    }

    private static String specimen(JsonNode lines) {
        List<String> out = new ArrayList<>();
        for (JsonNode line : lines) out.add(seen(line));
        return String.join(LINES, out);
    }

    /**
     * What the answers' page shows in a box when a row is pointed at, as the line the strict view gives the row. The
     * specimen of a first-level analysis stands above its table, so the line does not repeat it.
     */
    private static java.util.Optional<Row> box(int level, JsonNode box) {
        List<String> out = new ArrayList<>();
        for (JsonNode line : box.get("lines")) {
            String text = normalize(line.asString().replaceAll("[\\t\\n\\r\\f]", " "));
            if (level > 1 || text.startsWith("Analüüsi kinnitamise aeg:") || text.startsWith("Teostanud:"))
                out.add(text);
        }
        return out.isEmpty()
                ? java.util.Optional.empty()
                : java.util.Optional.of(Row.remark(level, String.join(", ", out)));
    }

    private static String seen(JsonNode field) {
        return field == null || field.isNull()
                ? null
                : normalize(field.get("text").asString());
    }

    // ===== The strict view =====

    /**
     * The lab tables of a page: tables whose header is the lab view's. In {@code preline} cells (the version's CSS
     * keeps their line breaks) a line break in text counts; elsewhere only a {@code br} breaks a line. The strict
     * renderer has already turned kept line breaks into {@code br}, so it passes no classes here.
     */
    static List<Block> fromStrict(Element page, List<String> prelineClasses) {
        List<Block> blocks = new ArrayList<>();
        Element answer = null;
        for (Element table : page.select("table")) {
            Element head = table.selectFirst("> thead > tr");
            if (head == null) continue;
            List<String> header = head.children().eachText();
            if (header.equals(ANSWER_HEADER)) {
                // A table for each specimen, in a block of its own under the section's one.
                Element section = table.parent().parent();
                if (section != answer) blocks.add(new Block(true, new ArrayList<>()));
                answer = section;
                List<String> lines = new ArrayList<>();
                for (Element line : table.parent().select("> p")) lines.add(seen(line, preline(line, prelineClasses)));
                Element tbody = table.selectFirst("> tbody");
                blocks.get(blocks.size() - 1)
                        .groups()
                        .add(new Group(String.join(LINES, lines), rows(tbody, 0, 4, prelineClasses)));
                continue;
            }
            if (!header.equals(HEADER)) continue;
            List<Group> groups = new ArrayList<>();
            for (Element tbody : table.select("> tbody")) {
                String date = seen(tbody.child(0).child(0), false);
                if (!date.startsWith("Proovi kuupäev:")) throw new IllegalStateException("group without a header row");
                groups.add(new Group(
                        date.substring("Proovi kuupäev:".length()).strip(), rows(tbody, 1, 5, prelineClasses)));
            }
            blocks.add(new Block(true, groups));
        }
        return blocks;
    }

    /** The rows of a table of so many columns, the fifth being the confirmation time. */
    private static List<Row> rows(Element tbody, int from, int columns, List<String> prelineClasses) {
        Element[] rows = tbody.select("> tr").toArray(Element[]::new);
        List<Row> out = new ArrayList<>();
        int level = 0;
        for (int i = from; i < rows.length; i++) {
            Element[] cells = rows[i].children().toArray(Element[]::new);
            if (cells.length == 2
                    && cells[0].text().isEmpty()
                    && !cells[1].hasClass("analyse-result-3")
                    && cells[1].selectFirst("> i") != null
                    && cells[1].attr("colspan").equals(String.valueOf(columns - 1))) {
                out.add(Row.remark(level, seen(cells[1], preline(cells[1], prelineClasses))));
                continue;
            }
            level = 1;
            String raw = cells[0].wholeText();
            while (raw.startsWith(INDENT)) {
                level++;
                raw = raw.substring(INDENT.length());
            }
            String name = normalize(raw.replaceAll("[\\t\\n\\r\\f]", " "));
            Element result = cells[1];
            int shape = result.hasAttr("colspan") ? Integer.parseInt(result.attr("colspan")) : 1;
            boolean preline = preline(result, prelineClasses);
            List<Result> results = new ArrayList<>();
            if (level == 3 || seen(result, preline).equals(WORDS)) {
                results.add(result(result, preline));
            } else {
                for (Element div : result.children()) {
                    if (!div.tagName().equals("div")) throw new IllegalStateException("result outside a div");
                    results.add(result(div, preline));
                }
            }
            if (columns == 4) results.removeIf(r -> r.value().isBlank());
            String unit = shape == 1 ? seen(cells[2], false) : null;
            String reference = shape <= 2 ? seen(cells[shape == 1 ? 3 : 2], false) : null;
            String time = columns == 5 ? seen(cells[cells.length - 1], false) : null;
            out.add(new Row(level, shape, name, results, unit, reference, time));
        }
        return out;
    }

    private static boolean preline(Element cell, List<String> prelineClasses) {
        return cell.classNames().stream().anyMatch(prelineClasses::contains);
    }

    private static Result result(Element cell, boolean preline) {
        boolean abnormal = cell.selectFirst("strong") != null;
        boolean bold = cell.selectFirst("b") != null;
        String value = seen(cell, preline);
        if (abnormal) {
            // The page shows nothing for a result that is not given, whatever its class.
            if (value.isBlank()) return new Result(value, abnormal, bold);
            if (!value.endsWith(MARKER.strip())) throw new IllegalStateException("abnormal result without its marker");
            value = normalize(value.substring(0, value.length() - MARKER.strip().length()));
        }
        return new Result(value, abnormal, bold);
    }

    // ===== Seen text =====

    /** What innerText reads: block children on their own lines, br a line break, other white space one space. */
    static String seen(Element cell, boolean preline) {
        StringBuilder out = new StringBuilder();
        walk(cell, out, preline);
        return normalize(out.toString());
    }

    private static void walk(Node node, StringBuilder out, boolean preline) {
        for (Node child : node.childNodes()) {
            if (child instanceof TextNode text) {
                String s = text.getWholeText();
                out.append(preline ? s.replace("\r\n", "\n").replace('\r', '\n') : s.replaceAll("[\\t\\n\\r\\f]", " "));
            } else if (child instanceof Element element) {
                switch (element.tagName()) {
                    case "br" -> out.append('\n');
                    case "div", "p", "table", "tr" -> {
                        out.append('\u0001');
                        walk(element, out, preline);
                        out.append('\u0001');
                    }
                    default -> walk(element, out, preline);
                }
            }
        }
    }

    /** Collapses spaces, removes them around line breaks, and joins block boundaries into single line breaks. */
    static String normalize(String s) {
        String t = s.replaceAll("[ \\t\\f]+", " ");
        t = t.replaceAll("\u0001(\\s*\u0001)*", "\u0001");
        t = t.replaceAll(" *([\n\u0001]) *", "$1");
        t = t.replaceAll("^\u0001|\u0001$", "").replace('\u0001', '\n');
        return t.strip();
    }

    /**
     * The published table with a declared correction: in each block, the results the page shows as {@code undefined}
     * become the given ones, in order, not bold. There must be exactly as many such results as corrections.
     */
    static List<Block> corrected(List<Block> blocks, List<Result> corrections) {
        List<Block> out = new ArrayList<>();
        for (Block block : blocks) {
            int[] next = {0};
            List<Group> groups = new ArrayList<>();
            for (Group group : block.groups()) {
                List<Row> rows = new ArrayList<>();
                for (Row row : group.rows()) {
                    List<Result> results = new ArrayList<>();
                    for (Result result : row.results()) {
                        if (!"undefined".equals(result.value())) {
                            results.add(result);
                            continue;
                        }
                        if (next[0] >= corrections.size())
                            throw new IllegalStateException("more undefined results than corrections");
                        results.add(corrections.get(next[0]++));
                    }
                    rows.add(new Row(
                            row.level(), row.shape(), row.name(), results, row.unit(), row.reference(), row.time()));
                }
                groups.add(new Group(group.date(), rows));
            }
            if (block.drawn() && next[0] != corrections.size()) {
                throw new IllegalStateException(
                        next[0] + " undefined results for " + corrections.size() + " corrections");
            }
            out.add(new Block(block.drawn(), groups));
        }
        return out;
    }

    /** The page's table after {@link #unwrapped}, and how many of its line breaks were taken as spaces. */
    record Unwrapped(List<Block> blocks, int breaks) {}

    /**
     * The published table with each line break the serializer put in taken as the space the module draws. The page as
     * forge-ee renders it (Saxon-HE, {@code indent="yes"}, whose indenter wraps a long text line at a space and has no
     * setting to stop) embeds a wrapped copy of the document, and a 9.0 {@code pre-line} cell shows the wrap as a break.
     * Only a result or remark text the same length as the module's, differing only where the page has a line break and
     * the module a space, is changed: never a break the module draws and the page does not, and nothing whose
     * structure differs (the comparison reports that).
     */
    static Unwrapped unwrapped(List<Block> page, List<Block> module) {
        int[] breaks = {0};
        List<Block> out = new ArrayList<>();
        for (int b = 0; b < page.size(); b++) {
            Block pb = page.get(b);
            if (b >= module.size()
                    || pb.groups().size() != module.get(b).groups().size()) {
                out.add(pb);
                continue;
            }
            List<Group> groups = new ArrayList<>();
            for (int g = 0; g < pb.groups().size(); g++) {
                Group pg = pb.groups().get(g), mg = module.get(b).groups().get(g);
                if (pg.rows().size() != mg.rows().size()) {
                    groups.add(pg);
                    continue;
                }
                List<Row> rows = new ArrayList<>();
                for (int r = 0; r < pg.rows().size(); r++) {
                    Row pr = pg.rows().get(r), mr = mg.rows().get(r);
                    String name = pr.shape() == 0 ? unwrap(pr.name(), mr.name(), breaks) : pr.name();
                    List<Result> results = new ArrayList<>(pr.results());
                    if (pr.results().size() == mr.results().size()) {
                        for (int i = 0; i < results.size(); i++) {
                            Result p = results.get(i);
                            results.set(
                                    i,
                                    new Result(
                                            unwrap(
                                                    p.value(),
                                                    mr.results().get(i).value(),
                                                    breaks),
                                            p.abnormal(),
                                            p.bold()));
                        }
                    }
                    rows.add(new Row(pr.level(), pr.shape(), name, results, pr.unit(), pr.reference(), pr.time()));
                }
                groups.add(new Group(pg.date(), rows));
            }
            out.add(new Block(pb.drawn(), groups));
        }
        return new Unwrapped(out, breaks[0]);
    }

    private static String unwrap(String page, String module, int[] breaks) {
        if (page == null || module == null || page.length() != module.length() || page.equals(module)) return page;
        int taken = 0;
        for (int i = 0; i < page.length(); i++) {
            char p = page.charAt(i), m = module.charAt(i);
            if (p == m) continue;
            if (p != '\n' || m != ' ') return page;
            taken++;
        }
        breaks[0] += taken;
        return module;
    }

    /** Field edits a correction may declare: {@code FIELD: FROM => TO}. */
    static final List<String> FIELDS = List.of(
            "date",
            "time",
            "result",
            "results",
            "flag",
            "remark",
            "name",
            "reference",
            "unit",
            "unshown",
            "added",
            "noted");

    /** One declared edit of the published table. */
    record Edit(String field, String from, String to) {}

    /**
     * A {@code correct} line's declaration, {@code ;}-separated: {@code TEXT normal|abnormal} replaces the next
     * {@code undefined} result; {@code base: NAME} draws on another baseline; {@code FIELD: FROM => TO} edits a field.
     */
    record Correction(String base, List<Result> undefined, List<Edit> edits) {}

    static Correction correction(String declared) {
        String base = null;
        List<Result> undefined = new ArrayList<>();
        List<Edit> edits = new ArrayList<>();
        for (String raw : declared.split(";")) {
            String item = raw.strip();
            int colon = item.indexOf(": ");
            String field = colon < 0 ? "" : item.substring(0, colon);
            if (item.equals("unshown table")) {
                edits.add(new Edit("table", "", ""));
                continue;
            }
            if (field.equals("base")) {
                base = item.substring(colon + 2).strip();
            } else if (FIELDS.contains(field)) {
                String[] parts = item.substring(colon + 2).split(" => ", -1);
                if (parts.length != 2) throw new IllegalArgumentException("malformed edit: " + item);
                if (field.equals("flag") && !List.of("normal", "abnormal").contains(parts[1])) {
                    throw new IllegalArgumentException("a flag edit sets normal or abnormal: " + item);
                }
                if (field.equals("results")
                        && !parts[1].matches("-|\\S+ (normal|abnormal)(, \\S+ (normal|abnormal))*")) {
                    throw new IllegalArgumentException("a results edit lists VALUE normal|abnormal: " + item);
                }
                edits.add(new Edit(field, parts[0], parts[1].replace("\\n", "\n")));
            } else {
                String[] parts = item.split(" ");
                if (parts.length != 2 || !List.of("normal", "abnormal").contains(parts[1])) {
                    throw new IllegalArgumentException("malformed correction: " + item);
                }
                undefined.add(new Result(parts[0], parts[1].equals("abnormal"), false));
            }
        }
        return new Correction(base, undefined, edits);
    }

    /**
     * The table with each edit applied to every field equal to its {@code from}: a group date, a row time, a result
     * value, all results of a row whose only one it is, a result's flag (by its value), a remark ({@code -} removes the
     * row) or a row name. An edit that matches nothing is an error, so a stale declaration cannot pass. {@code unshown:
     * ROW => result, reference, time} puts the words into those cells of the row with that name, without a mark;
     * {@code unshown: DATE => date} into the heading of a group; {@code unshown table} takes the tables away. {@code added: ROW => TEXT} puts a remark after those of the row with
     * that name. {@code unit: ROW => UNIT} puts the unit of its reference after the bounds of the row with that name, whose
     * result has none. {@code noted: ROW => TEXT} puts a remark before those of that row, and with {@code ROW (2)}
     * before those of the second row of that name.
     */
    static List<Block> edited(List<Block> blocks, List<Edit> edits) {
        List<Block> out = blocks;
        for (Edit edit : edits) {
            if (edit.field().equals("table")) {
                out = List.of();
                continue;
            }
            int[] hits = {0};
            Map<String, Integer> seen = new HashMap<>();
            List<Block> next = new ArrayList<>();
            for (Block block : out) {
                List<Group> groups = new ArrayList<>();
                for (Group group : block.groups()) {
                    String date = group.date();
                    boolean unshown =
                            edit.field().equals("unshown") && edit.to().equals("date");
                    if ((edit.field().equals("date") || unshown) && edit.from().equals(date)) {
                        date = unshown ? WORDS : edit.to();
                        hits[0]++;
                    }
                    List<Row> rows = new ArrayList<>();
                    int remarkLevel = 0;
                    for (Row row : group.rows()) {
                        if (row.shape() != 0) {
                            if (remarkLevel > 0) rows.add(Row.remark(remarkLevel, edit.to()));
                            remarkLevel =
                                    edit.field().equals("added") && edit.from().equals(row.name()) ? row.level() : 0;
                            if (remarkLevel > 0) hits[0]++;
                        }
                        if (row.shape() == 0) {
                            if (edit.field().equals("remark") && edit.from().equals(row.name())) {
                                hits[0]++;
                                if (!edit.to().equals("-"))
                                    rows.add(new Row(
                                            row.level(),
                                            0,
                                            edit.to(),
                                            row.results(),
                                            row.unit(),
                                            row.reference(),
                                            row.time()));
                            } else {
                                rows.add(row);
                            }
                            continue;
                        }
                        String name = row.name(), time = row.time(), reference = row.reference();
                        if (edit.field().equals("reference") && edit.from().equals(reference)) {
                            reference = edit.to();
                            hits[0]++;
                        }
                        if (edit.field().equals("unit")
                                && edit.from().equals(name)
                                && (row.unit() == null || row.unit().isEmpty())
                                && !row.results().isEmpty()) {
                            reference += " " + edit.to();
                            hits[0]++;
                        }
                        if (edit.field().equals("name") && edit.from().equals(name)) {
                            name = edit.to();
                            hits[0]++;
                        }
                        if (edit.field().equals("time") && edit.from().equals(time)) {
                            time = edit.to();
                            hits[0]++;
                        }
                        List<Result> results = new ArrayList<>();
                        for (Result r : row.results()) {
                            if (edit.field().equals("results")
                                    && row.results().size() == 1
                                    && edit.from().equals(r.value())) {
                                for (String result : edit.to().equals("-")
                                        ? new String[0]
                                        : edit.to().split(", ")) {
                                    String[] parts = result.split(" ");
                                    results.add(new Result(parts[0], parts[1].equals("abnormal"), false));
                                }
                                hits[0]++;
                                continue;
                            }
                            if (edit.field().equals("result")
                                    && edit.from().equals(r.value())
                                    // One left uncompared beside a normal range must still differ.
                                    && (!UNCOMPARED_BY_CODE.contains(edit.from())
                                            || reference != null
                                                    && CODED_RANGE
                                                            .matcher(reference)
                                                            .lookingAt())) {
                                r = new Result(edit.to(), r.abnormal(), r.bold());
                                hits[0]++;
                            } else if (edit.field().equals("flag")
                                    && edit.from().equals(r.value())) {
                                r = new Result(r.value(), edit.to().equals("abnormal"), r.bold());
                                hits[0]++;
                            }
                            results.add(r);
                        }
                        if (edit.field().equals("unshown") && edit.from().equals(row.name())) {
                            for (String cell : edit.to().split(", ")) {
                                hits[0]++;
                                switch (cell) {
                                    case "result" -> results = List.of(new Result(WORDS, false, false));
                                    case "reference" -> reference = WORDS;
                                    case "time" -> time = WORDS;
                                    default -> throw new IllegalArgumentException("no such cell: " + cell);
                                }
                            }
                        }
                        rows.add(new Row(row.level(), row.shape(), name, results, row.unit(), reference, time));
                        if (edit.field().equals("noted")
                                && (edit.from().equals(name)
                                        || edit.from().equals(name + " (" + seen.merge(name, 1, Integer::sum) + ")"))) {
                            rows.add(Row.remark(row.level(), edit.to()));
                            hits[0]++;
                        }
                    }
                    if (remarkLevel > 0) rows.add(Row.remark(remarkLevel, edit.to()));
                    groups.add(new Group(date, rows));
                }
                next.add(new Block(block.drawn(), groups));
            }
            if (hits[0] == 0) throw new IllegalStateException("the edit matches nothing: " + edit);
            out = next;
        }
        return out;
    }

    /** How many cells hold the words. */
    static int unshown(List<Block> blocks) {
        int count = 0;
        for (Block block : blocks)
            for (Group group : block.groups()) {
                if (WORDS.equals(group.date())) count++;
                for (Row row : group.rows())
                    for (String cell : new String[] {
                        row.results().isEmpty() ? null : row.results().get(0).value(), row.reference(), row.time()
                    }) if (WORDS.equals(cell)) count++;
            }
        return count;
    }

    static String describe(List<Block> blocks) {
        StringBuilder out = new StringBuilder();
        for (int b = 0; b < blocks.size(); b++) {
            Block block = blocks.get(b);
            out.append("block ")
                    .append(b)
                    .append(block.drawn() ? "" : " NOT DRAWN")
                    .append('\n');
            for (Group group : block.groups()) {
                out.append("  group ").append(group.date()).append('\n');
                for (Row row : group.rows()) out.append("    ").append(row).append('\n');
            }
        }
        return out.toString();
    }

    /** The first difference, with all rows of its group that differ, or null when the two read the same. */
    static String difference(List<Block> expected, List<Block> actual) {
        if (expected.size() != actual.size()) return "blocks: " + expected.size() + " expected, " + actual.size();
        for (int b = 0; b < expected.size(); b++) {
            Block e = expected.get(b), a = actual.get(b);
            if (e.drawn() != a.drawn()) return "block " + b + " drawn: " + e.drawn() + " expected";
            if (e.groups().size() != a.groups().size()) {
                return "block " + b + " groups: " + e.groups().size() + " expected, "
                        + a.groups().size();
            }
            for (int g = 0; g < e.groups().size(); g++) {
                Group eg = e.groups().get(g), ag = a.groups().get(g);
                if (!Objects.equals(eg.date(), ag.date()))
                    return "group " + g + " date " + eg.date() + " / " + ag.date();
                if (eg.rows().size() != ag.rows().size()) {
                    return "group " + g + " (" + eg.date() + ") rows: "
                            + eg.rows().size() + " expected, " + ag.rows().size() + "\n expected " + eg.rows()
                            + "\n actual   " + ag.rows();
                }
                StringBuilder rows = new StringBuilder();
                for (int r = 0; r < eg.rows().size(); r++) {
                    if (!eg.rows().get(r).equals(ag.rows().get(r))) {
                        rows.append(rows.isEmpty() ? "" : "\n")
                                .append("group " + g + " row " + r + "\n expected "
                                        + eg.rows().get(r) + "\n actual   "
                                        + ag.rows().get(r));
                    }
                }
                if (!rows.isEmpty()) return rows.toString();
            }
        }
        return null;
    }
}
