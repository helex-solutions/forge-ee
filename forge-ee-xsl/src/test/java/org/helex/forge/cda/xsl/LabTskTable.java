package org.helex.forge.cda.xsl;

import java.util.ArrayList;
import java.util.List;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import tools.jackson.databind.JsonNode;

/**
 * The laboratory table of the state of health description (tsk.xsl, 8.0 to 9.0), read as {@link LabTable} reads that of
 * the other pages. It has a material beside the date of a group, read here as {@code date | material}, and no
 * confirmation time.
 */
final class LabTskTable {
    private LabTskTable() {}

    static final List<String> HEADER = List.of("Analüüs", "Tulemus", "Ühik", "Ref.väärtus");

    /** The table as Chrome drew it on the published page ({@code scripts/cda/lab-tsk-baseline.py}). */
    static List<LabTable.Block> published(JsonNode page) {
        return timeless(LabTable.fromBaseline(page));
    }

    /** The table of the strict page. */
    static List<LabTable.Block> strict(Document page) {
        Document copy = page.clone();
        for (Element table : tables(copy)) {
            table.selectFirst("> thead > tr").appendElement("th").text(LabTable.HEADER.getLast());
            for (Element tbody : table.select("> tbody")) {
                List<Element> rows = tbody.select("> tr");
                Element group = rows.getFirst().child(0);
                String text = group.text();
                if (!text.startsWith("Kuupäev:")) throw new IllegalStateException("group without a header row");
                String[] parts = text.substring("Kuupäev:".length()).strip().split(", Materjal: ", 2);
                group.text("Proovi kuupäev: " + parts[0] + " | " + (parts.length > 1 ? parts[1] : ""));
                for (Element row : rows.subList(1, rows.size())) {
                    Element second = row.child(1);
                    if (row.childrenSize() == 2 && row.child(0).text().isEmpty() && second.selectFirst("> i") != null)
                        second.attr("colspan", "4");
                    else row.appendElement("td");
                }
            }
        }
        return timeless(LabTable.fromStrict(copy.body(), List.of()));
    }

    static List<Element> tables(Document page) {
        return page.select("table").stream()
                .filter(table -> {
                    var head = table.selectFirst("> thead > tr");
                    return head != null && head.children().eachText().equals(HEADER);
                })
                .toList();
    }

    private static List<LabTable.Block> timeless(List<LabTable.Block> blocks) {
        List<LabTable.Block> out = new ArrayList<>();
        for (var block : blocks) {
            List<LabTable.Group> groups = new ArrayList<>();
            for (var group : block.groups()) {
                List<LabTable.Row> rows = new ArrayList<>();
                for (var r : group.rows())
                    rows.add(new LabTable.Row(
                            r.level(), r.shape(), r.name(), r.results(), r.unit(), r.reference(), null));
                groups.add(new LabTable.Group(group.date(), rows));
            }
            out.add(new LabTable.Block(block.drawn(), groups));
        }
        return out;
    }

    /**
     * A table as lines a person can read: {@code # date | material}, then per analysis its level, name, results, unit
     * and reference, an abnormal result with {@code (!)}, and per remark its text after {@code +}.
     */
    static List<String> lines(List<LabTable.Block> blocks) {
        List<String> out = new ArrayList<>();
        for (var block : blocks) {
            if (!block.drawn()) out.add("not drawn");
            for (var group : block.groups()) {
                out.add("# " + group.date());
                for (var row : group.rows()) {
                    if (row.shape() == 0) {
                        out.add("+ " + row.name());
                        continue;
                    }
                    var line =
                            new StringBuilder().append(row.level()).append(' ').append(row.name());
                    String mark = ": ";
                    for (var result : row.results()) {
                        line.append(mark).append(result.value()).append(result.abnormal() ? " (!)" : "");
                        mark = "; ";
                    }
                    if (row.unit() != null) line.append(", ").append(row.unit());
                    if (row.reference() != null && !row.reference().isEmpty())
                        line.append(", ").append(row.reference());
                    out.add(line.toString());
                }
            }
        }
        return out;
    }
}
