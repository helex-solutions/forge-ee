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
 * HTML policy rule 26: a lab result without the time that its table has a column for is refused. The published page
 * leaves it out, and comparing with it cannot find this.
 */
class StrictDatedTest {
    private static final String SAMPLE = "sample";
    private static final String ANALYSIS = "analysis";
    private static final String RESULT = "result";

    /** A lab table: the entry, the version of a document drawn in it, and the time its columns go by. */
    record Table(String entry, int version, String time) {}

    static Stream<Table> tables() throws Exception {
        var tables = new ArrayList<Table>();
        for (String entry :
                StrictRunTogetherTest.entries(StrictCatalogue.Action.DATED).toList()) {
            boolean answer = entry.contains("vastusSaatekirjale"), five = entry.startsWith("5.");
            // The answers of later versions are drawn in tables without times.
            if (answer) tables.add(new Table(entry, 2, five ? RESULT : ANALYSIS));
            else tables.add(new Table(entry, 5, five ? SAMPLE : ANALYSIS));
            // The oldest referrals have a table of text.
            if (!answer && !entry.contains("saatekiri")) tables.add(new Table(entry, 2, RESULT));
        }
        return tables.stream();
    }

    /** Two results of one analysis, 777 of 3 April and 888 of 5 April, with the second entry changed. */
    static String outcome(Table table, Consumer<Element> change) throws Exception {
        Consumer<Element> two = value -> {
            Element first = value.closest("entry");
            first.siblingElements()
                    .select("> procedure")
                    .forEach(p -> p.parent().remove());
            first.select("referenceRange").remove();
            Element analysis = value.closest("observation").parent().parent();
            for (Element e : List.copyOf(analysis.parent().siblingElements()))
                if (e.normalName().equals("entryrelationship")) e.remove();
            for (Element e : List.copyOf(value.closest("observation").parent().siblingElements()))
                if (e.normalName().equals("entryrelationship")) e.remove();
            for (Element e : List.copyOf(value.siblingElements()))
                if (e.normalName().equals("value")) e.remove();
            // The table for the oldest documents shows the text of a result, the others its number.
            if (table.time().equals(RESULT)) value.removeAttr("value").text("777");
            else value.attr("value", "777");
            value.closest("section").selectFirst("> code").attr("code", "ANA");
            analysis.selectFirst("> code").attr("code", "ANA");
            for (Element time : List.copyOf(times(first))) time.remove();
            Element procedure = first.selectFirst("> procedure");
            procedure.select("> *").stream()
                    .filter(e -> e.normalName().equals("ext:specimen"))
                    .forEach(Element::remove);
            procedure.append("<effectiveTime value=\"20200403\"/><ext:specimen><ext:productOf><ext:process>"
                    + "<ext:effectiveTime value=\"20200403\"/></ext:process></ext:productOf></ext:specimen>");
            value.before("<effectiveTime value=\"20200403\"/>");
            // The answers of 6.0 and 7.0 show the result of the analysis itself.
            if (table.entry().matches("[67].*vastus.*")) {
                Element inner = value.parent();
                analysis.appendChild(value);
                inner.parent().remove();
                analysis.append("<effectiveTime value=\"20200403\"/>");
            }
            Element second = first.clone();
            first.after(second);
            Element result = result(second);
            if (result.hasAttr("value")) result.attr("value", "888");
            else result.text("888");
            times(second).forEach(time -> time.attr("value", "20200405"));
            change.accept(second);
        };
        String results = table.entry().contains("vastusSaatekirjale")
                ? StrictRunTogetherTest.LAB + " > value[value]"
                : StrictRunTogetherTest.GRID;
        byte[] cda = StrictRunTogetherTest.at(table.entry(), table.version(), results, two);
        assertTrue(new String(cda, StandardCharsets.UTF_8).contains("777"));
        try {
            var page = Jsoup.parse(
                    CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html());
            var cells = page.select("td").eachText();
            var shown = new ArrayList<String>();
            for (String result : List.of("777", "888"))
                if (cells.stream().anyMatch(cell -> cell.replace(" (!)", "").equals(result))) shown.add(result);
            return String.join(" ", shown);
        } catch (CdaXmlException refusal) {
            return refusal.getMessage();
        }
    }

    /**
     * Gives each lab result without a time of its own one. A sample of a later version has none, and drawn as an older
     * version of the document it would be refused for that.
     */
    static void date(Element document) {
        for (Element result :
                document.select("section:has(> code[code=ANA]) > entry > procedure observation > value")) {
            Element holder = result.parent();
            if (!holder.select("> effectiveTime[value]").isEmpty()) continue;
            holder.select("> effectiveTime").remove();
            result.before("<effectiveTime value=\"20200101\"/>");
        }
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
    void aResultWithoutTheTimeOfItsTableIsRefused(Table table) throws Exception {
        assertEquals("777 888", outcome(table, second -> {}));
        assertEquals(
                "UNSAFE_FIDELITY",
                outcome(table, second -> time(second, table.time()).remove()));
        // A time that says it is not known is none.
        assertEquals(
                "UNSAFE_FIDELITY",
                outcome(
                        table,
                        second -> time(second, table.time()).removeAttr("value").attr("nullFlavor", "UNK")));
        assertEquals("UNSAFE_FIDELITY", outcome(table, second -> {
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

    /** With two times a result stands in the column of each, or under the date of a sample it is not of. */
    @ParameterizedTest
    @MethodSource("tables")
    void aResultWithTwoTimesOfItsTableIsRefused(Table table) throws Exception {
        if (table.time().equals(RESULT)) return; // One observation has one time.
        for (String again : List.of("20200405", "20200406")) {
            assertEquals(
                    again.equals("20200405") ? "777 888" : "UNSAFE_FIDELITY",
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
        // An unknown time comes first and takes the column of the next one, in the table for the oldest documents.
        assertEquals(table.time().equals(RESULT) ? "UNSAFE_FIDELITY" : "777", outcome(table, second -> {
            time(second, table.time()).removeAttr("value").attr("nullFlavor", "UNK");
            result(second).remove();
        }));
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
                "UNSAFE_FIDELITY",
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
                java.util.Set.of());
        String module = "<xsl:stylesheet version=\"1.0\" xmlns:xsl=\"http://www.w3.org/1999/XSL/Transform\">" + key
                + "<xsl:template match=\"/\">" + variable + "</xsl:template></xsl:stylesheet>";
        try {
            StrictInstrumenter.instrument(module.getBytes(StandardCharsets.UTF_8), List.of(record), true, true);
            return true;
        } catch (IllegalStateException refused) {
            return false;
        } catch (Exception e) {
            throw new AssertionError(e);
        }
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
            assertEquals(
                    expected,
                    entry.getValue().records().values().stream()
                            .filter(r -> r.action() == StrictCatalogue.Action.DATED)
                            .count(),
                    entry.getKey());
            tables += expected;
        }
        assertEquals(28, tables);
    }
}
