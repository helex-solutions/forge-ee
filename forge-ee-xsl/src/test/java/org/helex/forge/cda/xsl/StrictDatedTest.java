package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.function.Consumer;
import java.util.stream.Stream;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Element;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

/**
 * HTML policy rule 26: a lab result without the time that its table has a column for has a line after the table, or in
 * the oldest tables the date of the document or no page. The published page leaves it out, and comparing with it cannot
 * find this.
 */
class StrictDatedTest {
    private static final String SAMPLE = "sample";
    private static final String ANALYSIS = "analysis";
    private static final String RESULT = "result";

    /** How a result is written: the tables for the oldest documents show its text, the others its number. */
    private enum Form {
        TEXT,
        NUMBER,
        BOTH
    }

    /** A lab table: the entry, the version of a document drawn in it, and the time its columns go by. */
    record Table(String entry, int version, String time) {}

    static Stream<Table> tables() throws Exception {
        var tables = new ArrayList<Table>();
        for (String entry :
                StrictRunTogetherTest.entries(StrictCatalogue.Action.DATED).toList()) {
            boolean answer = entry.contains("vastusSaatekirjale"), five = entry.startsWith("5.");
            // The day care epicrisis and the birth summary have such a table for their oldest documents alone.
            if (entry.contains("paevaravi") || entry.contains("synniepikriis")) {
                tables.add(new Table(entry, 2, RESULT));
                continue;
            }
            // Others of 8.1 and 9.0 share its file and never draw that table.
            if (entry.matches("[89].*") && !answer) continue;
            // The answers of later versions are drawn in tables without times.
            if (answer) tables.add(new Table(entry, 2, five ? RESULT : ANALYSIS));
            else tables.add(new Table(entry, 5, five ? SAMPLE : ANALYSIS));
            // The oldest referrals have a table of text.
            if (!answer && !entry.contains("saatekiri")) tables.add(new Table(entry, 2, RESULT));
        }
        return tables.stream();
    }

    /**
     * What the page shows of two results of one analysis, 777 of 3 April and 888 of 5 April, with the second entry
     * changed, and whether it has the words for a part it cannot show.
     */
    static String outcome(Table table, Consumer<Element> change) throws Exception {
        try {
            return shown(page(table, change));
        } catch (CdaXmlException refusal) {
            return refusal.getMessage();
        }
    }

    static org.jsoup.nodes.Document page(Table table, Consumer<Element> change) throws Exception {
        // The answers of 6.0 to 9.0 show the result of the analysis itself.
        return page(
                table.entry(),
                table.version(),
                table.time().equals(RESULT) ? Form.TEXT : Form.NUMBER,
                table.entry().matches("[6-9].*vastus.*"),
                change);
    }

    private static String outcome(String entry, int version, Form form, boolean own, Consumer<Element> change)
            throws Exception {
        try {
            return shown(page(entry, version, form, own, change));
        } catch (CdaXmlException refusal) {
            return refusal.getMessage();
        }
    }

    /** Which of the two results stand in a cell, and whether something has given way to the words. */
    private static String shown(org.jsoup.nodes.Document page) {
        var cells = page.select("td").eachText();
        var shown = new ArrayList<String>();
        for (String result : List.of("777", "888"))
            if (cells.stream().anyMatch(cell -> cell.replace(" (!)", "").matches(result + "( \\S+/\\S+)?")))
                shown.add(result);
        if (page.text().contains("[ei saa töödelda]")) shown.add("words");
        return String.join(" ", shown);
    }

    private static org.jsoup.nodes.Document page(
            String entry, int version, Form form, boolean own, Consumer<Element> change) throws Exception {
        boolean birth = entry.contains("synniepikriis");
        Consumer<Element> two = value -> {
            Element first = value.closest("entry");
            // The sample has results of the mother too, some of them deeper than the oldest table reads.
            if (birth)
                for (Element other :
                        List.copyOf(value.ownerDocument().select("section:has(> code[code~=^[MB]ANA$]) > entry")))
                    if (other != first) other.remove();
            first.siblingElements()
                    .select("> procedure")
                    .forEach(p -> p.parent().remove());
            first.select("referenceRange").remove();
            // A remark would be the result of an analysis whose value a test takes away.
            first.select("observation > text").remove();
            Element analysis = value.closest("observation").parent().parent();
            for (Element e : List.copyOf(analysis.parent().siblingElements()))
                if (e.normalName().equals("entryrelationship")) e.remove();
            for (Element e : List.copyOf(value.closest("observation").parent().siblingElements()))
                if (e.normalName().equals("entryrelationship")) e.remove();
            for (Element e : List.copyOf(value.siblingElements()))
                if (e.normalName().equals("value")) e.remove();
            if (form != Form.TEXT) value.attr("value", "777");
            else value.removeAttr("value");
            if (form != Form.NUMBER) value.text("777");
            value.closest("section").selectFirst("> code").attr("code", birth ? "BANA" : "ANA");
            analysis.selectFirst("> code").attr("code", "ANA");
            for (Element time : List.copyOf(times(first))) time.remove();
            Element procedure = first.selectFirst("> procedure");
            procedure.select("> *").stream()
                    .filter(e -> e.normalName().equals("ext:specimen"))
                    .forEach(Element::remove);
            procedure.append("<effectiveTime value=\"20200403\"/><ext:specimen><ext:productOf><ext:process>"
                    + "<ext:effectiveTime value=\"20200403\"/></ext:process></ext:productOf></ext:specimen>");
            value.before("<effectiveTime value=\"20200403\"/>");
            if (own) {
                Element inner = value.parent();
                analysis.appendChild(value);
                inner.parent().remove();
                analysis.append("<effectiveTime value=\"20200403\"/>");
            }
            Element second = first.clone();
            first.after(second);
            Element result = result(second);
            if (form != Form.TEXT) result.attr("value", "888");
            if (form != Form.NUMBER) result.text("888");
            times(second).forEach(time -> time.attr("value", "20200405"));
            change.accept(second);
        };
        String results = entry.contains("vastusSaatekirjale")
                ? StrictRunTogetherTest.LAB + " > value[value]"
                : birth ? StrictRunTogetherTest.GRID.replace("=ANA]", "=BANA]") : StrictRunTogetherTest.GRID;
        byte[] cda = StrictRunTogetherTest.at(entry, version, results, two);
        assertTrue(new String(cda, StandardCharsets.UTF_8).contains("777"));
        return Jsoup.parse(
                CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html());
    }

    /**
     * Gives each lab result without a time of its own one. A sample of a later version has none, and drawn as an older
     * version of the document it would be refused for that.
     */
    static void date(Element document) {
        for (Element result :
                document.select("section:has(> code[code~=^[MB]?ANA$]) > entry > procedure observation > value")) {
            Element holder = result.parent();
            if (!holder.select("> effectiveTime[value]").isEmpty()) continue;
            holder.select("> effectiveTime").remove();
            result.before("<effectiveTime value=\"20200101\"/>");
        }
    }

    /** What becomes of the second result when it has no place in the table. */
    private static final String UNPLACED = "777 words";

    /** Whether this is a table for the oldest documents or answers. */
    private static boolean oldest(Table table) {
        return table.time().equals(RESULT) || table.entry().contains("vastusSaatekirjale");
    }

    /** The one result of the entry. */
    static Element result(Element entry) {
        return entry.selectFirst("observation > value");
    }

    private static List<Element> times(Element entry) {
        return entry.getAllElements().stream()
                .filter(e -> e.normalName().endsWith("effectivetime"))
                .toList();
    }

    private static Element time(Element entry, String kind) {
        return times(entry).stream()
                .filter(e -> kind.equals(SAMPLE)
                        ? e.normalName().startsWith("ext:")
                        : kind.equals(ANALYSIS)
                                ? e.parent().normalName().equals("procedure")
                                : e.parent().normalName().equals("observation"))
                .findFirst()
                .orElseThrow();
    }

    @ParameterizedTest
    @MethodSource("tables")
    void theWordsStandForAResultWithoutTheTimeOfItsTable(Table table) throws Exception {
        assertEquals("777 888", outcome(table, second -> {}));
        assertEquals(
                UNPLACED, outcome(table, second -> time(second, table.time()).remove()));
        // A time that says it is not known is none.
        assertEquals(
                UNPLACED,
                outcome(
                        table,
                        second -> time(second, table.time()).removeAttr("value").attr("nullFlavor", "UNK")));
        if (table.time().equals(RESULT))
            assertEquals(
                    UNPLACED,
                    outcome(table, second -> time(second, table.time()).attr("value", "")));
        // Nor is a day that no calendar has. The tables for the oldest documents and answers show it as the page does.
        if (!oldest(table)) {
            assertEquals(
                    UNPLACED,
                    outcome(table, second -> time(second, table.time()).attr("value", "20149999")));
            assertTrue(!page(table, second -> time(second, table.time()).attr("value", "20149999"))
                    .text()
                    .contains("99.99"));
        }
        assertEquals(UNPLACED, outcome(table, second -> {
            time(second, table.time()).remove();
            Element value = result(second);
            value.after("<value code=\"POS\" displayName=\"positiivne\"/>");
            value.remove();
        }));
        for (String other : List.of(SAMPLE, ANALYSIS, RESULT))
            if (!other.equals(table.time()))
                assertEquals(
                        "777 888",
                        outcome(table, second -> time(second, other).remove()),
                        "without the time of the " + other);
    }

    /**
     * In the tables of the oldest documents and answers a result without any time stands under the date of the document
     * (product owner, 2026-12-23), and the other result stays where it was. One that has another time has the words after
     * the table, and so has one in a document whose own date is none.
     */
    @ParameterizedTest
    @MethodSource("tables")
    void aResultWithoutAnyTimeHasTheDateOfAnOldDocument(Table table) throws Exception {
        Consumer<Element> dated = second -> date(second, "20200410143000+0300"),
                without = dated.andThen(second -> times(second).forEach(Element::remove)),
                unknown =
                        dated.andThen(second -> times(second)
                                .forEach(time -> time.removeAttr("value").attr("nullFlavor", "UNK")));
        boolean oldest = oldest(table);
        for (var change : List.of(without, unknown)) {
            if (!oldest) {
                assertEquals("777 words", outcome(table, change));
                continue;
            }
            assertEquals("777 888", outcome(table, change));
            var page = page(table, change);
            assertEquals("03.04.2020", dayOf(page, "777"));
            assertEquals("10.04.2020", dayOf(page, "888"));
            // Or the reader would take that day for the day of the sample.
            assertEquals(1, page.text().split(OF_THE_DOCUMENT, -1).length - 1, page.text());
        }
        if (!oldest) return;
        assertEquals("05.04.2020", dayOf(page(table, dated), "888"));
        assertFalse(page(table, dated).text().contains("dokumendi kuupäev."));
        // Another result of the same parameter with that very day: the two would read as one.
        for (boolean parameter : new boolean[] {false, true})
            assertEquals("777 words", outcome(table, without.andThen(second -> {
                if (table.time().equals(RESULT)) {
                    Element relation = result(second).closest("entryRelationship"), other = relation.clone();
                    relation.after(other);
                    Element value = other.selectFirst("observation > value").text("999");
                    value.before("<effectiveTime value=\"20200410\"/>");
                    return;
                }
                if (parameter)
                    for (Element holder :
                            second.parent().select("> entry > procedure > entryRelationship > observation"))
                        holder.append(
                                "<specimen><specimenRole><specimenPlayingEntity><code code=\"P1\" displayName=\"Osa\"/>"
                                        + "</specimenPlayingEntity></specimenRole></specimen>");
                Element other = second.clone();
                second.after(other);
                result(other).attr("value", "999");
                other.selectFirst("> procedure").append("<effectiveTime value=\"20200410\"/>");
            })));
        for (String none : List.of("", "20149999", "2020"))
            assertEquals(UNPLACED, outcome(table, without.andThen(second -> date(second, none))), none);
        for (String other : List.of(SAMPLE, ANALYSIS, RESULT))
            if (!other.equals(table.time()))
                assertEquals(
                        UNPLACED,
                        outcome(table, second -> {
                            Element kept = time(second, other);
                            for (Element time : times(second)) if (time != kept) time.remove();
                        }),
                        "with the time of the " + other);
    }

    /** The cells of the row that has the days. */
    private static int columns(org.jsoup.nodes.Document page) {
        return page.select("tr:not(:has(tr)):contains(03.04.2020)").first().childrenSize();
    }

    private static final String OF_THE_DOCUMENT = "kuupäev \\[ei ole märgitud\\]; tabelis on dokumendi kuupäev\\.";

    private static void date(Element entry, String date) {
        entry.ownerDocument().selectFirst("ClinicalDocument > effectiveTime").attr("value", date);
    }

    /** The day at the head of the column in which this result stands. */
    private static String dayOf(org.jsoup.nodes.Document page, String result) {
        Element cell = page.select("td").stream()
                .filter(td -> td.text().matches(result + "( .*)?"))
                .findFirst()
                .orElseThrow();
        int fromTheEnd = cell.parent().childrenSize() - cell.elementSiblingIndex();
        Element heads = cell.closest("table").select("tr").stream()
                .filter(row -> row.text().contains("04.2020"))
                .findFirst()
                .orElseThrow();
        return heads.child(heads.childrenSize() - fromTheEnd)
                .text()
                .replaceAll(".*?(\\d\\d\\.\\d\\d\\.\\d{4}).*", "$1");
    }

    /** In the first answers an undated result gives way only to one of its own analysis and parameter, and a dated one to none. */
    @ParameterizedTest
    @MethodSource("tables")
    void anUndatedResultStaysBesideThoseOfOthers(Table table) throws Exception {
        if (table.time().equals(RESULT) || !oldest(table)) return;
        Consumer<Element> undated = second -> {
            date(second, "20200410");
            times(second).forEach(Element::remove);
        };
        assertEquals(
                "777 words", outcome(table, undated.andThen(second -> beside(second, "", ""))), table + "the same");
        assertEquals("777 888", outcome(table, undated.andThen(second -> beside(second, "B", ""))), table + "analysis");
        assertEquals("777 words", outcome(table, undated.andThen(second -> beside(second, "", "P1"))), table + "part");
        assertEquals("777 888", outcome(table, undated.andThen(second -> beside(second, "", "P2"))), table + "parts");
        assertTrue(
                outcome(table, second -> {
                            times(second).forEach(time -> time.attr("value", "20200410"));
                            beside(second, "", "");
                        })
                        .equals("777"),
                "two dated ones stand as the page has them");
        var page = page(table, second -> {
            times(second).forEach(time -> time.attr("value", "20200410"));
            beside(second, "", "");
        });
        assertTrue(page.select("td").eachText().stream().anyMatch(td -> td.contains("888") && td.contains("999")));
        assertFalse(page.text().contains("[ei saa töödelda]"));
    }

    /** Puts a third result, of the day of the document, after the second one: of another analysis, or of this parameter. */
    private static void beside(Element second, String analysis, String parameter) {
        if (!parameter.isEmpty())
            for (Element holder : second.parent().select("> entry > procedure > entryRelationship > observation"))
                holder.append(specimen("P1"));
        Element other = second.clone();
        second.after(other);
        result(other).attr("value", "999");
        Element procedure = other.selectFirst("> procedure");
        procedure.select("> effectiveTime").remove();
        procedure.append("<effectiveTime value=\"20200410\"/>");
        if (!analysis.isEmpty())
            procedure.selectFirst("> code").attr("code", analysis).attr("displayName", "Teine");
        if (parameter.equals("P2"))
            for (Element code : other.select("specimenPlayingEntity > code"))
                code.attr("code", "P2").attr("displayName", "Teine osa");
    }

    private static String specimen(String code) {
        return "<specimen><specimenRole><specimenPlayingEntity><code code=\"" + code
                + "\" displayName=\"Osa\"/></specimenPlayingEntity></specimenRole></specimen>";
    }

    /** A parameter that says that its time is not known: the results below it have theirs, and are shown. */
    @ParameterizedTest
    @MethodSource("tables")
    void anUnknownTimeOfTheParameterRefusesNothing(Table table) throws Exception {
        if (!table.time().equals(RESULT) || table.entry().contains("vastus")) return;
        for (String time : List.of(
                "<effectiveTime nullFlavor=\"UNK\"/>",
                "<effectiveTime><low/></effectiveTime>",
                "<effectiveTime value=\"\"/>")) {
            Consumer<Element> unknown = second -> second.parent()
                    .select("> entry > procedure > entryRelationship > observation")
                    .forEach(parameter -> parameter.prepend(time));
            var page = page(table, unknown);
            assertEquals("03.04.2020", dayOf(page, "777"), table + time);
            assertEquals("05.04.2020", dayOf(page, "888"), table + time);
            assertEquals(columns(page(table, second -> {})), columns(page), table + time);
            // Nor does it keep a result without any time from the date of the document.
            page = page(table, unknown.andThen(second -> {
                date(second, "20200410");
                times(second).forEach(t -> t.removeAttr("value").attr("nullFlavor", "UNK"));
            }));
            assertEquals("03.04.2020", dayOf(page, "777"), table + time);
            assertEquals("10.04.2020", dayOf(page, "888"), table + time);
        }
    }

    /** A time without a value took the column from the one after it, and a result stood under the day of another. */
    @Test
    void aTimeWithoutAValueMovesNoColumn() throws Exception {
        var compared = new java.util.TreeSet<String>();
        for (Table table : tables().toList()) if (keepsItsColumns(table)) compared.add(table.entry());
        assertTrue(
                compared.containsAll(List.of("4.0/epikriis.xsl", "5.2/ambulatoorne.xsl", "7.0/epikriis.xsl")),
                compared.toString());
    }

    /** False for a table without a column for each time. */
    private static boolean keepsItsColumns(Table table) throws Exception {
        if (oldest(table)) return false;
        for (String unknown : List.of("nullFlavor=\"UNK\"/>", "><low value=\"20200404\"/></effectiveTime>")) {
            var page = page(table, second -> {
                // Into the document first: a detached copy would read the new time as HTML, in small letters.
                Element between = second.clone();
                second.before(between);
                Element result = result(between);
                if (result.hasAttr("value")) result.attr("value", "999");
                else result.text("999");
                Element time = time(between, table.time());
                String name = time.tagName();
                time.after("<" + name + " " + unknown.replace("effectiveTime", name));
                time.remove();
            });
            var grid = page.select("table").stream()
                    .filter(t -> t.select("table").size() == 1 && t.text().contains("777"))
                    .findFirst()
                    .orElseThrow();
            var heads = grid.select("tr").stream()
                    .map(row -> row.children().eachText().stream()
                            .filter(h -> h.matches(".*\\(.*\\)|.*\\d\\d\\.\\d\\d\\.\\d{4}.*"))
                            .toList())
                    .filter(row -> !row.isEmpty())
                    .findFirst()
                    .orElse(List.of());
            if (heads.isEmpty()) return false;
            int first = -1, second = -1;
            for (int i = 0; i < heads.size(); i++) {
                if (heads.get(i).contains("03.04.2020")) first = i;
                if (heads.get(i).contains("05.04.2020")) second = i;
            }
            assertTrue(first >= 0 && second > first, table + " " + heads);
            assertTrue(!grid.text().contains("999"), table + " " + grid.text());
            for (Element row : grid.select("tr")) {
                var cells = row.children().stream().map(Element::text).toList();
                int extra = cells.size() - heads.size();
                for (int i = Math.max(0, extra); i < cells.size(); i++) {
                    if (cells.get(i).contains("777")) assertEquals(first, i - extra, table + " " + heads + cells);
                    if (cells.get(i).contains("888")) assertEquals(second, i - extra, table + " " + heads + cells);
                }
            }
        }
        return true;
    }

    /** The rows go by the names of the analysis and of its parameter; "ANA" or no code stands for no parameter. */
    @ParameterizedTest
    @MethodSource("tables")
    void everyResultHasARowOrTheWords(Table table) throws Exception {
        boolean oldest = table.time().equals(RESULT);
        String analysis = "procedure > code", parameter = "procedure > entryRelationship > observation > code";
        int kinds = 0;
        for (Consumer<Element> none : List.<Consumer<Element>>of(
                Element::remove, code -> code.removeAttr("code").attr("nullFlavor", "OTH"))) {
            // Without a code it still has its name.
            boolean named = outcome(table, second -> none.accept(second.selectFirst(analysis)))
                    .equals("777 888");
            assertEquals(
                    kinds++ == 1 && !table.entry().contains("vastusSaatekirjale") || oldest,
                    named,
                    table + " " + kinds);
            // In an answer of the first versions nobody can say which row an analysis without a code has.
            if (!named)
                assertEquals(
                        table.entry().contains("vastusSaatekirjale") ? "UNSAFE_FIDELITY" : UNPLACED,
                        outcome(table, second -> none.accept(second.selectFirst(analysis))));
            // Without a result nothing is lost.
            assertEquals("777", outcome(table, second -> {
                none.accept(second.selectFirst(analysis));
                result(second).remove();
            }));
            // The first analysis has the parameter "ANA", then one with a name.
            assertEquals("777 888", outcome(table, second -> none.accept(second.selectFirst(parameter))));
            assertEquals("777 888", outcome(table, second -> {
                second.previousElementSibling().selectFirst(parameter).attr("code", "P1");
                none.accept(second.selectFirst(parameter));
            }));
        }
        assertEquals(
                "777 888",
                outcome(
                        table,
                        second -> second.previousElementSibling()
                                .selectFirst(parameter)
                                .attr("code", "P1")));
        for (String[] codes : new String[][] {{"P1", "P1"}, {"P1", "P2"}, {"ANA", "P1"}})
            assertEquals(
                    "777 888",
                    outcome(table, second -> {
                        second.previousElementSibling().selectFirst(parameter).attr("code", codes[0]);
                        second.selectFirst(parameter).attr("code", codes[1]);
                    }),
                    String.join(" ", codes));
    }

    /**
     * With samples of two times a result would stand in the column of each: the words do. An analysis cannot have two
     * times of its own.
     */
    @ParameterizedTest
    @MethodSource("tables")
    void aResultWithTwoTimesOfItsTableIsNotShownUnderBoth(Table table) throws Exception {
        if (table.time().equals(RESULT)) return; // One observation has one time.
        for (String again : List.of("20200405", "20200406")) {
            assertEquals(
                    again.equals("20200405")
                            ? "777 888"
                            : table.time().equals(SAMPLE) ? "777 words" : "UNSAFE_FIDELITY",
                    outcome(table, second -> {
                        Element one = time(second, table.time());
                        if (table.time().equals(SAMPLE))
                            one = one.parent().parent().parent();
                        Element two = one.clone();
                        one.after(two);
                        times(two).forEach(time -> time.attr("value", again));
                    }),
                    again);
        }
        // Without a result there is nothing to misplace.
        assertEquals("777", outcome(table, second -> {
            time(second, table.time()).after("<effectiveTime value=\"20200406\"/>");
            result(second).remove();
        }));
    }

    @ParameterizedTest
    @MethodSource("tables")
    void anAnalysisWithoutAResultNeedsNoTime(Table table) throws Exception {
        assertEquals("777", outcome(table, second -> {
            time(second, table.time()).remove();
            result(second).remove();
        }));
        assertEquals("777", outcome(table, second -> {
            time(second, table.time()).remove();
            result(second).empty().removeAttr("value").attr("nullFlavor", "NI");
        }));
        // An unknown time comes first and may not take the column of the next one.
        Consumer<Element> unknown = second -> {
            time(second, table.time()).removeAttr("value").attr("nullFlavor", "UNK");
            result(second).remove();
        };
        assertEquals("777", outcome(table, unknown));
        if (oldest(table)) assertEquals("03.04.2020", dayOf(page(table, unknown), "777"));
    }

    /** From 6.0 on the table for the oldest documents also shows a result that the analysis has itself. */
    @ParameterizedTest
    @MethodSource("tables")
    void aResultOfTheAnalysisItselfNeedsATimeToo(Table table) throws Exception {
        if (!table.time().equals(RESULT) || table.entry().matches("[45].*")) return;
        Consumer<Element> own = second -> {
            Element inner = result(second).parent();
            Element analysis = inner.parent().parent();
            inner.parent().remove();
            analysis.append("<effectiveTime value=\"20200405\"/><value>888</value>");
        };
        assertEquals("777 888", outcome(table, own));
        assertEquals(
                UNPLACED,
                outcome(table, own.andThen(second -> time(second, RESULT).remove())));
    }

    /** A record that names anything else, or a list whose times cannot be followed, stops the page. */
    @Test
    void onlyTheVariableOfALabTableIsChecked() {
        String section = "urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']";
        String key = "<xsl:key name=\"TimeKey\" match=\"" + section
                + "/urn:entry/urn:procedure/urn:effectiveTime\" use=\"@value\"/>";
        String data = "<xsl:variable name=\"data\" select=\"" + section + "\"/><p/>";
        String times = "<xsl:variable name=\"allTimeList\"><xsl:for-each"
                + " select=\"urn:entry/urn:procedure/urn:effectiveTime\"/></xsl:variable><p/>";
        assertTrue(checked(key, data));
        assertTrue(checked("", times));
        assertFalse(checked("", data), "no key");
        assertFalse(checked(key.replace("urn:procedure", "urn:act"), data), "another key");
        assertFalse(checked(key, data.replace("'ANA'", "'X'")), "another section");
        assertFalse(checked(key, data.replace("\"data\"", "\"rows\"")), "another name");
        assertFalse(checked("", times.replace("urn:procedure/", "urn:act/")), "times of something else");
        assertFalse(checked("", times.replace("urn:effectiveTime", "urn:id")), "no times");
    }

    private static boolean checked(String key, String variable) {
        String xsl = "{http://www.w3.org/1999/XSL/Transform}";
        var record = new StrictCatalogue.Record(
                "R000000000001",
                "t/m.xsl",
                "b".repeat(64),
                "/" + xsl + "stylesheet[1]/" + xsl + "template[1]/" + xsl + "variable[1]",
                "variable",
                StrictCatalogue.Action.DATED,
                "test",
                null,
                null,
                java.util.Set.of(),
                false,
                java.util.Set.of(),
                false);
        String module = "<xsl:stylesheet version=\"1.0\" xmlns:xsl=\"http://www.w3.org/1999/XSL/Transform\">" + key
                + "<xsl:template match=\"/\">" + variable + "</xsl:template></xsl:stylesheet>";
        try {
            StrictInstrumenter.instrument(module.getBytes(StandardCharsets.UTF_8), List.of(record), true, true);
            return true;
        } catch (IllegalStateException refused) {
            // Such a small stylesheet has no table for its rows.
            return !refused.getMessage().contains("names another variable");
        } catch (Exception e) {
            throw new AssertionError(e);
        }
    }

    /**
     * By what the pages show and not by what their stylesheets say: in no entry, for no version of the document and
     * wherever the result stands, does the lack of a time take a result out of the page.
     */
    @Test
    void noResultIsLostForItsTimeInAnyVersion() {
        // With results in the published sample, or in that of 8.0 with the same templates.
        var entries = StrictCatalogue.pinned().entries().keySet().stream()
                .filter(e -> e.matches(
                        ".*/(epikriis|ambulatoorne|paevaravi|saatekiri|synniepikriis|vastusSaatekirjale)\\.xsl"))
                .toList();
        var wrong = new java.util.concurrent.ConcurrentSkipListSet<String>();
        var compared = new java.util.concurrent.ConcurrentSkipListSet<String>();
        var drawn = new java.util.concurrent.atomic.AtomicInteger();
        entries.parallelStream().forEach(entry -> {
            for (int version = 1; version <= 10; version++)
                for (boolean own : new boolean[] {true, false})
                    try {
                        if (!outcome(entry, version, Form.BOTH, own, second -> {})
                                .equals("777 888")) continue;
                        compared.add(entry);
                        drawn.incrementAndGet();
                        for (String kind : List.of(SAMPLE, ANALYSIS, RESULT)) {
                            String without = outcome(
                                    entry,
                                    version,
                                    Form.BOTH,
                                    own,
                                    second -> time(second, kind).remove());
                            if (!without.matches("777 888|777 words|UNSAFE_FIDELITY"))
                                wrong.add(entry + " " + version + " without the time of the " + kind);
                        }
                    } catch (Exception e) {
                        throw new AssertionError(entry + " " + version, e);
                    }
        });
        assertEquals(java.util.Set.of(), wrong);
        assertEquals(java.util.Set.copyOf(entries), compared);
        assertEquals(35, entries.size());
        // Of 600; the rest draw the table of the narrative, or never the result of the analysis itself.
        assertEquals(499, drawn.get());
    }

    /** No catalogued page has a lab table with a column for each time and no check. */
    @Test
    void everyTableWithAColumnForEachTimeIsChecked() throws Exception {
        int tables = 0;
        for (var entry : StrictCatalogue.pinned().entries().entrySet()) {
            String xsl;
            try (var in = CdaStylesheets.class.getResourceAsStream(CdaStylesheets.XSL_ROOT + entry.getKey())) {
                xsl = new String(in.readAllBytes(), StandardCharsets.UTF_8);
            }
            int expected = xsl.split("<xsl:variable name=\"allTimeList\"", -1).length - 1;
            for (String template : xsl.split("<xsl:template "))
                if (template.contains("key('TimeKey'") && !template.startsWith("name=\"AllTimes\"")) expected++;
            // The table for the oldest documents of the day care epicrisis, in a file that others include and never
            // use, and that of the birth summary.
            if (entry.getKey().matches("(8\\.1|9\\.0)/(epikriis|ambulatoorne|paevaravi|saatekiri|synniepikriis)\\.xsl"))
                expected++;
            assertEquals(
                    expected,
                    entry.getValue().records().values().stream()
                            .filter(r -> r.action() == StrictCatalogue.Action.DATED)
                            .count(),
                    entry.getKey());
            tables += expected;
        }
        assertEquals(41, tables);
    }
}
