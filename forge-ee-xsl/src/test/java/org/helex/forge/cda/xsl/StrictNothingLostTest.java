package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import java.util.concurrent.ConcurrentSkipListSet;
import java.util.function.BiFunction;
import org.jsoup.nodes.Document;
import org.junit.jupiter.api.Test;

/**
 * Each number, text and unit of a laboratory result stands on the page in its own place, or the unprocessable words stand
 * there (HTML policy rules 26 and 28): in every table of every version, for the newer documents and the oldest.
 */
class StrictNothingLostTest {
    private static final String ROW_OF_WORDS = "(a row that says something is missing)";
    private static final String WORDS = "[ei saa töödelda]";
    private static final String NONE = "[ei ole märgitud]";
    private static final String UNCOMPARED = "[võrdlemata]";

    private static final String TIME = "<effectiveTime value=\"202004010800\"/>";
    private static final String TEXT = "<text>Ztekst</text>";
    private static final String EMPTY = "<value xsi:type=\"PQ\" nullFlavor=\"UNK\"/>";
    private static final String NUMBER = "<value xsi:type=\"PQ\" value=\"7497\" unit=\"g/L\"/>";

    /** A parameter: what it says itself, what the observation below it says, its references and its time. */
    private record Parameter(String own, String below, List<String> ranges, String time) {
        Parameter(String own, String below, String... ranges) {
            this(own, below, List.of(ranges), TIME);
        }

        /** The oldest documents name the parameter by its sample. */
        String xml(boolean oldest) {
            String start = "<entryRelationship typeCode=\"COMP\"><observation classCode=\"OBS\" moodCode=\"EVN\">",
                    end = "</observation></entryRelationship>",
                    code = "<code code=\"Qp\" displayName=\"Qpar\"/>";
            var xml = new StringBuilder(start + code + time + own);
            if (!below.isEmpty()) xml.append(start + "<code code=\"ANA\"/>" + TIME + below + end);
            if (oldest)
                xml.append("<specimen typeCode=\"SPC\"><specimenRole><specimenPlayingEntity>" + code
                        + "</specimenPlayingEntity></specimenRole></specimen>");
            for (String range : ranges)
                xml.append("<referenceRange typeCode=\"REFV\"><observationRange>" + range
                        + "</observationRange></referenceRange>");
            return xml + end;
        }
    }

    private static Map<String, Document> tables() throws Exception {
        var tables = new TreeMap<>(StrictAttributeResultsTest.laboratories());
        tables.keySet().removeIf(entry -> entry.endsWith("/main.xsl"));
        tables.putAll(StrictUncomparedTest.certificates("6.1", "7.0", "8.0", "9.0"));
        tables.putAll(StrictUncomparedTest.generalPages());
        return tables;
    }

    /** Whether the table marks a result by its reference. The general page and those for the oldest documents do not. */
    private static boolean compares(String entry, int version) {
        return version == 5
                && !entry.endsWith("/main.xsl")
                && !entry.equals("9.0/saatekiri.xsl")
                && entry.compareTo("6") < 0 | entry.compareTo("8") > 0;
    }

    /** Whether the page draws the text of the section and no entry: a referral of 9.0, and any to an older document. */
    private static boolean narrative(String table) {
        return table.contains("/saatekiri.xsl") && (table.startsWith("9.0") || table.contains(" for 1"));
    }

    /** The rows and lines that name this analysis or its parameter, or have a remark on it, each in one line. */
    private static String lines(Document page) {
        var lines = new java.util.LinkedHashSet<String>();
        for (var e : page.body().select("tr, li, p, div"))
            // The words in a row of their own, under the row of the result: not to be taken for words in its cell.
            if (e.nameIs("tr") && e.text().equals(WORDS)) lines.add(ROW_OF_WORDS);
            else if (e.text().matches(".*(Qp|Zt|Zy).*")
                    && (e.nameIs("li")
                            || e.nameIs("tr") && e.select("tr").size() == 1
                            || e.closest("tr") == null
                                    && e.select("tr, li, p, div").size() == 1)) lines.add(e.text());
        return String.join(" | ", lines);
    }

    /** The document, with a part in the text of its laboratory section for a parameter that refers to one. */
    private static Document narrated(Document document, Parameter parameter) {
        if (parameter.xml(false).contains("#zpart"))
            for (var code : document.select("section > code[code~=^(ANA|MANA|BANA)$]")) {
                var section = code.parent();
                var text = section.children().stream()
                        .filter(child -> child.tagName().equals("text"))
                        .findFirst()
                        .orElseGet(() -> {
                            var added = new org.jsoup.nodes.Element("text");
                            code.after(added);
                            return added;
                        });
                text.appendElement("content").attr("ID", "zpart").text("Ztekst");
            }
        return document;
    }

    /** Draws these parameters in every table and collects what each page has wrong; "says" gives the fault, or "". */
    private static void assertPages(Map<String, Parameter> parameters, BiFunction<String, String, String> says)
            throws Exception {
        var faults = new ConcurrentSkipListSet<String>();
        var jobs = new java.util.ArrayList<Runnable>();
        for (var table : tables().entrySet())
            for (int version : new int[] {5, 1})
                parameters.forEach((name, parameter) -> jobs.add(() -> {
                    String where = name + " in " + table.getKey() + " for " + version + ": ";
                    try {
                        String page = lines(StrictUncomparedTest.page(
                                narrated(table.getValue().clone(), parameter),
                                table.getKey(),
                                parameter.xml(version == 1),
                                version));
                        String fault = says.apply(
                                table.getKey() + " for " + version
                                        + (compares(table.getKey(), version) ? " compares" : ""),
                                page);
                        if (!fault.isEmpty()) faults.add(where + fault);
                    } catch (Exception refused) {
                        faults.add(where + refused);
                    }
                }));
        jobs.parallelStream().forEach(Runnable::run);
        assertEquals("", String.join("\n", faults));
    }

    private static boolean newer(String table) {
        return table.compareTo("8") > 0 && !table.contains("/main.xsl") && !table.contains("/saatekiri.xsl");
    }

    /**
     * A text without a value can be the result or a remark on one that is missing, and nothing tells which. So the words
     * stand in the place of the result, on whatever level the text stands, and the text itself beside the names of its
     * analysis. The row stands too, also in the tables that leave out an analysis without a value.
     */
    @Test
    void aTextWithoutAValueIsNoResultAndStandsApart() throws Exception {
        assertPages(
                Map.of(
                        "text below", new Parameter("", TEXT),
                        "text at the parameter", new Parameter(TEXT, ""),
                        "text above an empty result", new Parameter(TEXT, EMPTY),
                        "text below an empty result", new Parameter(EMPTY, TEXT),
                        "text beside an empty result", new Parameter("", TEXT + EMPTY),
                        "text in an element of its own", new Parameter("", "<text><content>Ztekst</content></text>")),
                (table, page) -> withoutAValue(table, page));
    }

    private static String withoutAValue(String table, String page) {
        if (narrative(table)) return "";
        if (page.contains(NONE)) return NONE;
        if (page.contains("(!)")) return "marked";
        if (!page.contains(WORDS)) return "no words in place of the result";
        if (!page.contains("Ztekst")) return "the text is lost";
        return older(table) && !page.matches(".*(^|\\| )Qpanel: Qpar: Ztekst.*") ? "no line for the text" : "";
    }

    private static final String POINTER = "<text><reference value=\"#%s\"/></text>",
            DEEPER =
                    "<entryRelationship typeCode=\"COMP\"><observation classCode=\"OBS\" moodCode=\"EVN\">"
                            + "<code code=\"ANA\"/>" + TIME + TEXT + "</observation></entryRelationship>";

    /** A text can be a reference to a part of the section's text, which is then what it says. */
    @Test
    void aTextThatRefersToTheNarrativeIsOne() throws Exception {
        String pointer = POINTER.formatted("zpart");
        assertPages(
                Map.of(
                        "reference below", new Parameter("", pointer),
                        "reference at the parameter", new Parameter(pointer, ""),
                        "reference beside an empty result", new Parameter("", pointer + EMPTY)),
                (table, page) -> withoutAValue(table, page));
        assertPages(
                Map.of("beside a value", new Parameter("", pointer + NUMBER)),
                (table, page) -> narrative(table) || page.contains("Ztekst") ? "" : "the text is lost");
    }

    /** One that refers to nothing has the words. The general page draws the text of the section, and no reference. */
    @Test
    void aTextThatRefersToNothingHasTheWords() throws Exception {
        String pointer = POINTER.formatted("nowhere");
        assertPages(
                Map.of("alone", new Parameter("", pointer), "beside a value", new Parameter("", pointer + NUMBER)),
                (table, page) -> narrative(table)
                                || page.contains(WORDS)
                                || page.contains(ROW_OF_WORDS)
                                || table.contains("/main.xsl") && page.contains("7497")
                        ? ""
                        : "nothing says that the text is missing");
    }

    /** An observation below that of the result, which no table has a row for. */
    @Test
    void aTextOnTheThirdLevelIsShown() throws Exception {
        assertPages(
                Map.of("below an empty result", new Parameter("", EMPTY + DEEPER)),
                (table, page) -> withoutAValue(table, page));
        assertPages(
                Map.of("below a value", new Parameter("", NUMBER + DEEPER)),
                (table, page) -> narrative(table) || page.contains("Ztekst") ? "" : "the text is lost");
    }

    /**
     * A reason that says more than "unknown", and a result that was stopped, keep their own words: the text beside them
     * is not taken for the result. The tables that a referral has as a text never had such a row.
     */
    @Test
    void aTextBesideAnotherReasonOrAStoppedResultIsNoResult() throws Exception {
        assertPages(
                Map.of(
                        "a trace", new Parameter("", TEXT + "<value xsi:type=\"PQ\" nullFlavor=\"TRC\"/>"),
                        "stopped", new Parameter("", TEXT + "<statusCode code=\"aborted\"/>" + EMPTY)),
                (table, page) -> page.contains(NONE)
                        ? NONE
                        : page.contains(WORDS) || page.contains("katkestatud") || table.contains("/saatekiri.xsl")
                                ? ""
                                : "neither the reason nor the words");
    }

    /** A reference that is one number has no place in any table; it stands there as a text, and nothing is compared. */
    @Test
    void aReferenceOfOneNumberIsShownAndNotCompared() throws Exception {
        String reference = "<value xsi:type=\"PQ\" value=\"91\" unit=\"g/L\"/>";
        assertPages(
                Map.of(
                        "below", new Parameter("", NUMBER, reference),
                        "at the parameter", new Parameter(NUMBER, "", reference)),
                (table, page) -> {
                    if (page.contains("(!)")) return "marked";
                    if (!page.contains("91 g/L")
                            && !page.contains("Qpanel: " + WORDS)
                            && !page.contains("Qpar: " + WORDS)) return "the reference is lost";
                    if (!page.contains("7497")) return page.contains(WORDS) ? "" : "the result is lost";
                    return table.contains("compares") && !page.contains(UNCOMPARED) ? "nothing says uncompared" : "";
                });
    }

    /** A text beside a value says something of the result, such as that the sample was spoilt: it stands on the page too. */
    @Test
    void aTextBesideAResultIsShown() throws Exception {
        var beside = Map.of(
                "beside the result", new Parameter("", TEXT + NUMBER),
                "at the parameter", new Parameter(TEXT, NUMBER),
                "both at the parameter", new Parameter(TEXT + NUMBER, ""),
                "beside a trace", new Parameter("", TEXT + "<value xsi:type=\"PQ\" nullFlavor=\"TRC\"/>"),
                "on several lines",
                        new Parameter(
                                "", "<text>Ztekst<br/>10<sup>9</sup><list><item>Zyks</item></list></text>" + NUMBER));
        assertPages(
                beside,
                (table, page) -> narrative(table)
                        ? ""
                        : !page.contains("Ztekst")
                                ? "the text is lost"
                                : !page.contains("7497") && !page.contains(WORDS)
                                        ? "the result is lost"
                                        : older(table)
                                                        && !page.matches(
                                                                ".*(^|\\| )Qpanel: Qpar: Ztekst( 10\\^9 Zyks)?( \\|.*|$)")
                                                ? "no line for the text"
                                                : "");
        // A text without a word has no such line.
        assertPages(
                Map.of("empty", new Parameter("", "<text> <br/></text>" + NUMBER)),
                (table, page) -> page.matches(".*(^|\\| )Qpanel: Qpar: *(\\|.*|$)") ? "a line" : "");
    }

    /** The tables that a stylesheet draws itself: 4.0 to 7.0, and those of the oldest documents in every version. */
    private static boolean older(String table) {
        return !table.contains("/main.xsl")
                && !narrative(table)
                && (table.compareTo("8") < 0
                        || table.contains(" for 1")
                                && table.matches(".*/(vastusSaatekirjale|paevaravi|synniepikriis).*"));
    }

    /**
     * An empty result of the parameter itself says so from 6.0 on, after the table where the cell cannot. The words for
     * 4.0 to 5.2 are not decided, so these tables stay as they were.
     */
    @Test
    void anEmptyResultOfTheParameterSaysSo() throws Exception {
        assertPages(
                Map.of("unknown", new Parameter(EMPTY, ""), "a trace", new Parameter(EMPTY.replace("UNK", "TRC"), "")),
                (table, page) -> narrative(table)
                        ? ""
                        : table.compareTo("6") < 0 && !table.contains("/main.xsl")
                                ? page.contains(NONE) ? "words that nobody decided" : ""
                                : page.contains(NONE) || page.contains(WORDS) ? "" : "an empty cell");
        // The cell says it already, or there is a result.
        assertPages(
                Map.of("both empty", new Parameter(EMPTY, EMPTY), "a result below", new Parameter(EMPTY, NUMBER)),
                (table, page) -> older(table)
                                && !table.contains("/vastusSaatekirjale.xsl for 1")
                                && page.contains("Qpanel: Qpar: " + NONE)
                        ? "a line as well"
                        : "");
    }

    private static String ratio(String above, String below) {
        return "<value><numerator><high value=\"1\"" + above + "/></numerator><denominator><high value=\"40\"" + below
                + "/></denominator></value>";
    }

    /** A ratio is another one when its unit stands on the other part: the cell has the units, or the words. */
    @Test
    void aRatioKeepsThePlaceOfItsUnit() throws Exception {
        String unit = " unit=\"mg/dL\"";
        assertPages(
                Map.of(
                        "above", new Parameter("", NUMBER, ratio(unit, "")),
                        "below", new Parameter("", NUMBER, ratio("", unit))),
                (table, page) ->
                        narrative(table) || page.contains("mg/dL") || page.contains(WORDS) ? "" : "the unit is lost");
        assertPages(
                Map.of("both places", new Parameter("", NUMBER, ratio(unit, ""), ratio("", unit))),
                (table, page) -> narrative(table) || page.contains(WORDS) ? "" : "two ratios as one");
        // The same ratio twice is one.
        assertPages(
                Map.of("twice", new Parameter("", NUMBER, ratio("", ""), ratio("", ""))),
                (table, page) ->
                        narrative(table) || !older(table) || page.contains("1:40") ? "" : "words for one ratio");
    }

    /** A range that has a text and only the unit of the bounds before it: the unit stands once, and the text after it. */
    @Test
    void theTextOfAUnitAloneStandsAfterTheBounds() throws Exception {
        String
                bounds =
                        "<value unit=\"g/L\"><low value=\"3\" inclusive=\"true\"/><high value=\"9\" inclusive=\"true\"/></value>",
                alone = "<text>Ztekst</text><value xsi:type=\"PQ\" unit=\"g/L\"/>";
        var faults = new ConcurrentSkipListSet<String>();
        for (var table : tables().entrySet()) {
            if (!table.getKey().matches("[4-7]\\..*") || table.getKey().matches(".*/(tsk|main)\\.xsl")) continue;
            var parameter = new Parameter("", NUMBER, bounds, alone);
            // The answers draw the first parameter of an analysis in one place and the others in another.
            for (String before :
                    new String[] {"", new Parameter("", "").xml(false).replace("Qp", "Qf")}) {
                String page = lines(StrictUncomparedTest.page(
                        table.getValue().clone(), table.getKey(), before + parameter.xml(false), 5));
                if (!page.contains("3 - 9 g/L; Ztekst") || page.contains("Ztekst g/L"))
                    faults.add(table.getKey() + ": " + page);
            }
        }
        assertEquals("", String.join("\n", faults));
    }

    /** The unit of a reference stands with it when the result has none, or is a word: nothing else says what the limits are. */
    @Test
    void theUnitOfAReferenceStandsBesideAResultWithoutOne() throws Exception {
        String bounds =
                "<value><low value=\"3\" inclusive=\"true\" unit=\"g/L\"/><high value=\"9\" inclusive=\"true\" unit=\"g/L\"/></value>";
        assertPages(
                Map.of(
                        "a number", new Parameter("", NUMBER.replace(" unit=\"g/L\"", ""), bounds),
                        "a word", new Parameter("", "<value xsi:type=\"ST\">Zyks</value>", bounds)),
                (table, page) -> narrative(table) ? "" : page.matches(".*\\b9 g/L.*") ? "" : "the unit is lost");
        // Once a row: a result in that unit has it already in the tables that write it there.
        assertPages(
                Map.of("the same unit", new Parameter("", NUMBER, bounds)),
                (table, page) ->
                        table.contains("compares") && page.matches(".*7497[^|]*g/L[^|]*g/L.*") ? "the unit twice" : "");
    }

    /** The lines of a text do not run together, a raised number is told from the others, and no number touches the text. */
    @Test
    void theTextOfAReferenceKeepsItsLines() throws Exception {
        String bounds = "<value><low value=\"3\" inclusive=\"true\"/><high value=\"9\" inclusive=\"true\"/></value>";
        assertPages(
                Map.of(
                        "beside bounds", new Parameter("", NUMBER, "<text>Ztekst<br/>10<sup>9</sup></text>" + bounds),
                        "alone", new Parameter("", NUMBER, "<text>Ztekst<br/>10<sup>9</sup></text>")),
                (table, page) -> narrative(table) || page.matches(".*Ztekst 10\\^9(?!\\d).*") ? "" : "another text");
    }

    /** The same beside any reference, also for a text that has the words of the reference, and with any code beside it. */
    @Test
    void aTextWithoutAValueIsComparedWithNothing() throws Exception {
        String bounds = "<value><low value=\"3\" unit=\"g/L\"/><high value=\"9\" unit=\"g/L\"/></value>",
                written = "<value xsi:type=\"ED\">%s</value>",
                other = "<interpretationCode code=\"A\"/>";
        assertPages(
                Map.of(
                        "a word beside bounds", new Parameter("", TEXT, bounds),
                        "a number beside bounds", new Parameter("", "<text>Ztekst 7497</text>", bounds),
                        "beside another word", new Parameter("", TEXT, written.formatted("negatiivne")),
                        "beside the same word", new Parameter("", TEXT, written.formatted("Ztekst")),
                        "beside a text alone", new Parameter("", TEXT, "<text>negatiivne</text>"),
                        "beside a range that is not normal", new Parameter("", TEXT, bounds + other),
                        "with a code of its own level", new Parameter("", TEXT + other, bounds),
                        "with a code of the other level", new Parameter(other, TEXT, bounds)),
                (table, page) -> withoutAValue(table, page));
    }

    /** Two texts, or a text and a value on another level, stand apart. */
    @Test
    void twoTextsAreNeverOneResult() throws Exception {
        assertPages(
                Map.of(
                        "two texts", new Parameter("<text>Zyks</text>", TEXT),
                        "text above a value", new Parameter(TEXT, NUMBER),
                        "text below a value", new Parameter(NUMBER, TEXT),
                        "text beside a unit", new Parameter("", TEXT + "<value xsi:type=\"PQ\" unit=\"g/L\"/>"),
                        "text below a unit", new Parameter("<value xsi:type=\"PQ\" unit=\"g/L\"/>", TEXT)),
                (table, page) -> page.matches(
                                        ".*(Zyks\\W{0,3}Ztekst|Ztekst\\W{0,3}(Zyks|7497|g/L)|7497( g/L)?\\W{0,3}Ztekst).*")
                                && !page.contains("Aeg:")
                                && !newer(table)
                        ? "joined"
                        : page.contains(NONE)
                                ? NONE
                                : page.contains("7497") || page.contains(WORDS) || table.contains("/saatekiri.xsl")
                                        ? ""
                                        : "neither the result nor the words");
    }

    /** The document that the page is drawn from differs from the original in these places alone. */
    @Test
    void nothingElseOfTheDocumentChanges() throws Exception {
        String told = "<value told=true>", number = "<value xsi:type=PQ value=91 unit=g/L>";
        String reference = "<value xsi:type=\"PQ\" value=\"91\" unit=\"g/L\"/>";
        var unread = List.of("+ <value nullFlavor=OTH>", "+ </value>");
        assertEquals(unread, changes(new Parameter("", TEXT)));
        assertEquals(unread, changes(new Parameter(TEXT, EMPTY)));
        assertEquals(unread, changes(new Parameter("<value xsi:type=\"PQ\" nullFlavor=\"MSK\"/>", TEXT)));
        assertEquals(
                List.of(unread.get(0), unread.get(1), unread.get(0), unread.get(1)),
                changes(new Parameter("<text>Zyks</text>", TEXT)));
        assertEquals(List.of("- " + number, "+ " + told, "+ 91 g/L"), changes(new Parameter("", NUMBER, reference)));
        for (var parameter : List.of(
                new Parameter(TEXT, NUMBER),
                new Parameter("", TEXT + NUMBER),
                new Parameter("", EMPTY),
                // This value is in the place of the result already.
                new Parameter("", TEXT + EMPTY),
                new Parameter("", TEXT + "<value xsi:type=\"PQ\" nullFlavor=\"TRC\"/>"),
                new Parameter("", TEXT + NUMBER, "<text>mees</text><value><low value=\"3\"/></value>")))
            assertEquals(List.of(), changes(parameter), parameter.toString());
    }

    /** No result and no reference of a published sample is written in another place. */
    @Test
    void thePublishedSamplesAreDrawnAsTheyAre() throws Exception {
        var catalogue = StrictCatalogue.pinned();
        for (StrictPages.Page page : StrictAttributeResultsTest.pages()) {
            var marks = CdaStylesheets.marks(page.cda(), catalogue.entry(page.entry()));
            if (marks == null) continue;
            assertEquals(java.util.Set.of(), marks.unread(), page.toString());
            for (String text : marks.instead().values())
                assertEquals(true, text.isEmpty() || text.equals("katkestatud"), page + text);
        }
    }

    private static List<String> changes(Parameter parameter) throws Exception {
        String entry = "7.0/epikriis.xsl";
        byte[] cda = StrictUncomparedTest.cda(tables().get(entry), entry, parameter.xml(false), 5);
        var marks = CdaStylesheets.marks(cda, StrictCatalogue.pinned().entry(entry));
        List<String> before = events(StrictXml.reader(null), cda),
                after =
                        marks == null
                                ? before
                                : events(new StrictMarkedDocument(StrictXml.reader(null), marks, id -> false), cda);
        // What stays is in the same order; of what does not, the old one stands before the new one.
        var changes = new java.util.ArrayList<String>();
        int a = 0, b = 0;
        while (a < before.size() || b < after.size()) {
            if (a < before.size() && b < after.size() && before.get(a).equals(after.get(b))) {
                a++;
                b++;
            } else if (a < before.size()
                    && !after.subList(b, Math.min(b + 4, after.size())).contains(before.get(a)))
                changes.add("- " + before.get(a++));
            else changes.add("+ " + after.get(b++));
        }
        return changes;
    }

    private static List<String> events(org.xml.sax.XMLReader reader, byte[] cda) throws Exception {
        var events = new java.util.ArrayList<String>();
        reader.setContentHandler(new org.xml.sax.helpers.DefaultHandler() {
            private final StringBuilder text = new StringBuilder();

            private void add(String event) {
                // The signs and verdicts of the other rules are in both documents alike, and no part of this.
                String said = text.toString().replaceAll("\\p{Co}", "");
                if (!said.isBlank()) events.add(said);
                text.setLength(0);
                events.add(event);
            }

            @Override
            public void startElement(String uri, String name, String qName, org.xml.sax.Attributes attributes) {
                var tag = new StringBuilder("<" + name);
                for (int i = 0; i < attributes.getLength(); i++)
                    if (!attributes.getLocalName(i).equals("verdict"))
                        tag.append(' ')
                                .append(
                                        attributes.getURI(i).equals(StrictDenied.NAMESPACE)
                                                ? attributes.getLocalName(i)
                                                : attributes.getQName(i))
                                .append('=')
                                .append(attributes.getValue(i));
                add(tag + ">");
            }

            @Override
            public void endElement(String uri, String name, String qName) {
                add("</" + name + ">");
            }

            @Override
            public void characters(char[] signs, int start, int length) {
                text.append(signs, start, length);
            }
        });
        reader.parse(new org.xml.sax.InputSource(new java.io.ByteArrayInputStream(cda)));
        return events;
    }

    /** Beside references of which none can be shown the result itself stays (from 8.0 on). */
    @Test
    void aResultStaysBesideReferencesThatGiveWay() throws Exception {
        String range = "<value><low value=\"3\" unit=\"g/L\"/><high value=\"9\" unit=\"g/L\"/></value>",
                other = range.replace("\"9\"", "\"9000\"");
        assertPages(
                Map.of(
                        "two ranges", new Parameter("", NUMBER, range, other),
                        "a range and a text", new Parameter("", NUMBER, range, "<text>rasedatel</text>"),
                        "the same twice", new Parameter("", NUMBER, range, range),
                        "two texts",
                                new Parameter("", NUMBER, "<text>mees</text>" + range, "<text>naine</text>" + range)),
                (table, page) -> !newer(table)
                        ? ""
                        : page.contains("(!)")
                                ? "marked"
                                : page.contains("7497 " + UNCOMPARED)
                                                || page.contains("7497 g/L") && !table.contains("compares")
                                                || page.contains("Qpar: " + WORDS)
                                        ? ""
                                        : "the result is lost");
    }
}
