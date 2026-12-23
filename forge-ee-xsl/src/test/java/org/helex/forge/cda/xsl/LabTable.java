package org.helex.forge.cda.xsl;

import java.util.ArrayList;
import java.util.List;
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
    private static final String INDENT = "    ";
    static final List<String> HEADER = List.of("Analüüs", "Tulemus", "Ühik", "Ref.väärtus", "Kinnitamise aeg");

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
                    rows.add(new Row(
                            level,
                            row.get("shape").asInt(),
                            seen(row.get("name")),
                            results,
                            seen(row.get("unit")),
                            seen(row.get("reference")),
                            seen(row.get("time"))));
                }
                groups.add(new Group(seen(group.get("date")), rows));
            }
            blocks.add(new Block(true, groups));
        }
        return blocks;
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
        for (Element table : page.select("table")) {
            Element head = table.selectFirst("> thead > tr");
            if (head == null || !head.children().eachText().equals(HEADER)) continue;
            List<Group> groups = new ArrayList<>();
            for (Element tbody : table.select("> tbody")) {
                Element[] rows = tbody.select("> tr").toArray(Element[]::new);
                String date = seen(rows[0].child(0), false);
                if (!date.startsWith("Proovi kuupäev:")) throw new IllegalStateException("group without a header row");
                List<Row> out = new ArrayList<>();
                int level = 0;
                for (int i = 1; i < rows.length; i++) {
                    Element[] cells = rows[i].children().toArray(Element[]::new);
                    if (cells.length == 2 && cells[1].attr("colspan").equals("4")) {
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
                    String unit = shape == 1 ? seen(cells[2], false) : null;
                    String reference = shape <= 2 ? seen(cells[shape == 1 ? 3 : 2], false) : null;
                    String time = seen(cells[cells.length - 1], false);
                    out.add(new Row(level, shape, name, results, unit, reference, time));
                }
                groups.add(new Group(date.substring("Proovi kuupäev:".length()).strip(), out));
            }
            blocks.add(new Block(true, groups));
        }
        return blocks;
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
    static final List<String> FIELDS =
            List.of("date", "time", "result", "flag", "remark", "name", "reference", "unshown");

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
                edits.add(new Edit(field, parts[0], parts[1]));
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
     * value, a result's flag (by its value), a remark ({@code -} removes the row) or a row name. An edit that matches
     * nothing is an error, so a stale declaration cannot pass. {@code unshown: ROW => result, reference, time} puts the
     * words into those cells of the row with that name, without a mark; {@code unshown: DATE => date} into the heading of a group; {@code unshown table} takes the tables away.
     */
    static List<Block> edited(List<Block> blocks, List<Edit> edits) {
        List<Block> out = blocks;
        for (Edit edit : edits) {
            if (edit.field().equals("table")) {
                out = List.of();
                continue;
            }
            int[] hits = {0};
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
                    for (Row row : group.rows()) {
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
                            if (edit.field().equals("result") && edit.from().equals(r.value())) {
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
                    }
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

    /** The first difference, or null when the two read the same. */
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
                for (int r = 0; r < eg.rows().size(); r++) {
                    if (!eg.rows().get(r).equals(ag.rows().get(r))) {
                        return "group " + g + " row " + r + "\n expected "
                                + eg.rows().get(r) + "\n actual   " + ag.rows().get(r);
                    }
                }
            }
        }
        return null;
    }
}
