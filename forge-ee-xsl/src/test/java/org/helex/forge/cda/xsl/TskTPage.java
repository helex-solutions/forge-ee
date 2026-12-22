package org.helex.forge.cda.xsl;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.jsoup.nodes.Node;
import org.jsoup.nodes.TextNode;

/**
 * The strict page of {@code tsk_t.xsl} as lines, in the form {@code scripts/cda/tsk-t-baseline.py} records the published
 * one: headings, rows of column headings, each cell under its heading, and any other line. Without the laboratory table,
 * which {@link LabTskTable} reads.
 */
final class TskTPage {
    private static final List<String> INLINE =
            List.of("b", "strong", "i", "em", "u", "s", "span", "sub", "sup", "small", "wbr");

    private final List<String> lines;
    private final StringBuilder line = new StringBuilder();

    private TskTPage(List<String> lines) {
        this.lines = lines;
    }

    static List<String> lines(Document page) {
        Document copy = page.clone();
        for (Element table : LabTskTable.tables(copy)) table.remove();
        var out = new TskTPage(new ArrayList<>());
        out.walk(copy.body());
        out.flush();
        return out.lines;
    }

    private static String clean(String text) {
        return text.replaceAll("[\\s\\u00a0]+", " ").replace("( ", "(").strip();
    }

    private void flush() {
        if (!clean(line.toString()).isEmpty()) lines.add(clean(line.toString()));
        line.setLength(0);
    }

    private void walk(Element element) {
        for (Node node : element.childNodes()) {
            if (node instanceof TextNode text) line.append(text.getWholeText());
            if (!(node instanceof Element child)) continue;
            String tag = child.normalName();
            if (INLINE.contains(tag)) {
                walk(child);
                continue;
            }
            flush();
            if (tag.equals("table")) rows(child);
            else if (tag.matches("h[1-6]")) lines.add("#".repeat(tag.charAt(1) - '0') + " " + clean(child.text()));
            else walk(child);
            flush();
        }
    }

    private static boolean own(Element table, Element element) {
        return element.closest("table") == table;
    }

    private void rows(Element table) {
        for (Element caption : table.select("caption")) {
            if (own(table, caption)) walk(caption);
            flush();
        }
        int width = 0;
        for (Element row : table.select("tr"))
            if (own(table, row))
                width = Math.max(
                        width,
                        row.children().stream()
                                .mapToInt(c -> span(c, "colspan"))
                                .sum());
        String[] heads = {};
        int[] taken = new int[200];
        for (Element row : table.select("tr")) {
            if (!own(table, row)) continue;
            if (row.childrenSize() > 1 && row.child(0).normalName().equals("th")) {
                List<String> names =
                        row.children().stream().map(th -> clean(th.text())).toList();
                lines.add("[" + String.join(" | ", names) + "]");
                heads = names.toArray(String[]::new);
                continue;
            }
            int column = 0;
            for (Element cell : row.children()) {
                while (taken[column] > 0) taken[column++]--;
                int at = column;
                for (int i = 0; i < span(cell, "colspan"); i++) taken[column++] = span(cell, "rowspan") - 1;
                if (cell.selectFirst("table, h1, h2, h3, h4") != null) {
                    walk(cell);
                    flush();
                    continue;
                }
                var inside = new TskTPage(new ArrayList<>());
                inside.walk(cell);
                inside.flush();
                if (!inside.lines.isEmpty())
                    lines.add(
                            (at < heads.length && !(at == 0 && span(cell, "colspan") >= width) ? heads[at] + ": " : "")
                                    + String.join(" / ", inside.lines));
            }
            for (; column < taken.length; column++) if (taken[column] > 0) taken[column]--;
        }
        if (Arrays.stream(taken).anyMatch(t -> t > 0)) throw new AssertionError("a cell spans rows the table has not");
    }

    private static int span(Element cell, String name) {
        return cell.hasAttr(name) ? Integer.parseInt(cell.attr(name)) : 1;
    }

    /** What turns one list of lines into the other: {@code "- "} a line only the first has, {@code "+ "} the second. */
    static List<String> difference(List<String> a, List<String> b) {
        int[][] common = new int[a.size() + 1][b.size() + 1];
        for (int i = a.size() - 1; i >= 0; i--)
            for (int j = b.size() - 1; j >= 0; j--)
                common[i][j] = a.get(i).equals(b.get(j))
                        ? common[i + 1][j + 1] + 1
                        : Math.max(common[i + 1][j], common[i][j + 1]);
        List<String> out = new ArrayList<>();
        int i = 0, j = 0;
        while (i < a.size() || j < b.size()) {
            if (i < a.size() && j < b.size() && a.get(i).equals(b.get(j))) {
                i++;
                j++;
            } else if (j == b.size() || i < a.size() && common[i + 1][j] >= common[i][j + 1])
                out.add("- " + a.get(i++));
            else out.add("+ " + b.get(j++));
        }
        return out;
    }
}
