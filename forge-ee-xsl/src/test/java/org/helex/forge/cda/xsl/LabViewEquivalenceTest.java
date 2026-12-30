package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.io.StringReader;
import java.io.StringWriter;
import java.net.URISyntaxException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Stream;
import javax.xml.transform.ErrorListener;
import javax.xml.transform.Templates;
import javax.xml.transform.TransformerException;
import javax.xml.transform.stream.StreamResult;
import javax.xml.transform.stream.StreamSource;
import net.sf.saxon.TransformerFactoryImpl;
import net.sf.saxon.trans.XPathException;
import org.jsoup.Jsoup;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

/**
 * The strict lab module ({@code strict/labs.xsl}) against what the published lab script draws.
 *
 * <p>Every forge-ee sample and synthetic case whose published page draws the script lab table has a baseline in
 * {@code strict-labs/baseline}: the logical table headless Chrome drew from the published page
 * ({@code scripts/cda/lab-view-baseline.py}). A test-only driver runs the module's {@code Analüüsid} template alone over
 * the same document, so documents of entries the strict renderer does not support yet are checked too. Each document
 * must read the same, or the same apart from what {@code strict-labs/expected.tsv} declares: a correction, or the cells
 * that hold the unprocessable words and the reason for them. Such a case has a twin that differs only in its trigger and
 * must read the same.
 */
class LabViewEquivalenceTest {
    private static final String ROOT = "/org/helex/forge/cda/xsl/strict-labs/";
    private static final Pattern STYLESHEET = Pattern.compile("<\\?xml-stylesheet[^>]*href=\"([^\"]*)\"");

    private static final String PLACE = "<span data-forge-strict=\":part\"></span>";

    private static Path samples;
    private static Path cases;
    private static Path baseline;
    private static Templates driver;
    /** The module of the 8.0 entries, whose lab script and template are older. */
    private static Templates driver80;
    /** The modules with a refusal that nothing catches, so that a test reads its reason. */
    private static Templates reasons;

    private static Templates reasonsAnswer;
    /** The module of the referral answers, whose lab script and template are their own. */
    private static Templates driverAnswer;
    /** The module of the birth summaries, whose template draws the section its caller names. */
    private static Templates driverBirth;

    private static Map<String, String[]> expected;

    @BeforeAll
    static void load() throws Exception {
        samples = Path.of(System.getProperty("forge.cda.samples"));
        cases = resource("cases");
        baseline = resource("baseline");
        expected = new TreeMap<>();
        for (String line : Files.readAllLines(resource("expected.tsv"))) {
            if (line.isBlank() || line.startsWith("#")) continue;
            String[] parts = line.split("\t");
            expected.put(parts[0], parts);
        }
        driver = driver("strict/labs.xsl");
        driver80 = driver("strict/labs-8.0.xsl");
        String uncaught = """
                <xsl:function name="fl:refuse" xmlns:fl="urn:forge-strict:labs">
                  <xsl:param name="reason"/>
                  <xsl:sequence select="error(QName('urn:forge-strict', 'forge:REASON'), $reason)"/>
                </xsl:function>
                """;
        reasons = driver("strict/labs.xsl", uncaught, ANALYSES);
        reasonsAnswer = driver("strict/labs-answer.xsl", uncaught, ANSWERS);
        driverAnswer = driver("strict/labs-answer.xsl", "", ANSWERS);
        driverBirth = driver("strict/labs-birth.xsl", "", """
                <xsl:call-template name="Analüüsid">
                  <xsl:with-param name="title">Ema laboratoorsed uuringud</xsl:with-param>
                  <xsl:with-param name="type">MANA</xsl:with-param>
                </xsl:call-template>
                <xsl:call-template name="Analüüsid">
                  <xsl:with-param name="title">Vastsündinu laboratoorsed uuringud</xsl:with-param>
                  <xsl:with-param name="type">BANA</xsl:with-param>
                </xsl:call-template>""");
    }

    private static final String ANALYSES = "<xsl:call-template name=\"Analüüsid\"/>";
    private static final String ANSWERS = "<xsl:call-template name=\"LaboratoorsedUuringud\"/>";

    private static Templates driver(String module) throws Exception {
        return driver(module, "", ANALYSES);
    }

    /** The module with this declaration over its own, drawing what these instructions call. */
    private static Templates driver(String module, String override, String calls) throws Exception {
        String labs = LabViewEquivalenceTest.class
                .getResource(CdaStylesheets.XSL_ROOT + module)
                .toString();
        String source = """
                <xsl:stylesheet version="3.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
                  <xsl:import href="%s"/>
                  %s
                  <!-- As in the entries: analysis-template.xsl strips white space from the whole source. -->
                  <xsl:strip-space elements="*"/>
                  <!-- Not indented, as the strict pipeline serializes: Saxon's indenter wraps long text at a space,
                       which a 9.0 pre-line cell would show as a line break. -->
                  <xsl:output method="html" version="5.0" encoding="UTF-8" indent="no"/>
                  <xsl:template match="/">
                    <html><body><xsl:for-each select="*">%s</xsl:for-each></body></html>
                  </xsl:template>
                </xsl:stylesheet>
                """.formatted(labs, override, calls);
        TransformerFactoryImpl factory = new TransformerFactoryImpl();
        factory.setErrorListener(SILENT);
        factory.getConfiguration().setErrorReporterFactory(config -> error -> {});
        return factory.newTemplates(new StreamSource(new StringReader(source), "forge-labs-test:/driver.xsl"));
    }

    private static Path resource(String name) throws URISyntaxException {
        return Path.of(LabViewEquivalenceTest.class.getResource(ROOT + name).toURI());
    }

    /** What the driver made of one document: its HTML, or the module's refusal. */
    record Outcome(String html, String refusal) {}

    static Outcome run(byte[] cda) throws TransformerException {
        return run(
                names(cda, ANSWER)
                        ? driverAnswer
                        : names(cda, "/synniepikriis.xsl") ? driverBirth : names(cda, "/8.0/") ? driver80 : driver,
                cda);
    }

    private static Outcome run(Templates module, byte[] cda) throws TransformerException {
        var transformer = module.newTransformer();
        transformer.setErrorListener(SILENT);
        StringWriter out = new StringWriter();
        try {
            transformer.transform(new StreamSource(new java.io.ByteArrayInputStream(cda)), new StreamResult(out));
        } catch (TransformerException ex) {
            for (Throwable t = ex; t != null; t = t.getCause()) {
                if (t instanceof XPathException xe
                        && xe.getErrorCodeQName() != null
                        && "urn:forge-strict".equals(xe.getErrorCodeQName().getURI())) {
                    return new Outcome(null, xe.getMessage());
                }
            }
            throw ex;
        }
        // The renderer writes the words there; here the module runs alone.
        return new Outcome(out.toString().replace(PLACE, LabTable.WORDS), null);
    }

    private static final String ANSWER = "/vastusSaatekirjale.xsl";

    /** Whether the document names a stylesheet with this in its address ({@code /8.0/}). */
    private static boolean names(byte[] cda, String version) {
        Matcher m = STYLESHEET.matcher(new String(cda, 0, Math.min(cda.length, 4096), StandardCharsets.UTF_8));
        return m.find() && m.group(1).contains(version);
    }

    static List<String> prelineClasses(byte[] cda) {
        if (names(cda, ANSWER)) return List.of("analyse-result-3", "analyse-remark", "text-content");
        return names(cda, "/9.0/") ? List.of("analyse-result-3", "analyse-remark") : List.of();
    }

    /** Every baseline's document, by baseline name. */
    static Map<String, Path> documents() throws Exception {
        Map<String, Path> out = new LinkedHashMap<>();
        for (Path root : List.of(samples, cases)) {
            try (Stream<Path> files = Files.walk(root)) {
                files.filter(p -> p.toString().endsWith(".xml"))
                        .forEach(p -> out.put(LabView.caseName(samples, cases, p), p));
            }
        }
        return out;
    }

    @Test
    void theModuleDrawsWhatThePublishedScriptDrawsOrSaysWhereItCannot() throws Exception {
        ObjectMapper json = new ObjectMapper();
        Map<String, Path> documents = documents();
        List<String> failures = new ArrayList<>();
        int matched = 0, unshown = 0, skipped = 0, corrected = 0;
        List<Path> baselines;
        try (Stream<Path> files = Files.list(baseline)) {
            baselines =
                    files.filter(p -> p.toString().endsWith(".json")).sorted().toList();
        }
        for (Path file : baselines) {
            String name = file.getFileName().toString().replaceFirst("\\.json$", "");
            Path document = documents.get(name);
            if (document == null) {
                failures.add(name + ": no document");
                continue;
            }
            String[] expectation = expected.getOrDefault(name, new String[] {name, "match"});
            if (expectation[1].equals("skip")) {
                skipped++;
                continue;
            }
            byte[] cda = Files.readAllBytes(document);
            Outcome outcome = run(cda);
            JsonNode page = json.readTree(file.toFile());
            if (expectation[1].equals("part")) {
                String reason =
                        run(names(cda, ANSWER) ? reasonsAnswer : reasons, cda).refusal();
                if (reason == null || !reason.contains(expectation[2]))
                    failures.add(name + ": expected the reason '" + expectation[2] + "', got '" + reason + "'");
                unshown++;
            }
            if (outcome.refusal() != null) {
                failures.add(name + ": refused: " + outcome.refusal());
                continue;
            }
            var actual = LabTable.fromStrict(Jsoup.parse(outcome.html()).body(), prelineClasses(cda));
            if (expectation[1].equals("correct")) corrected++;
            String difference = difference(name, page, expectation, actual);
            if (difference != null) failures.add(name + ": " + difference);
            else matched++;
        }
        System.out.printf(
                "lab view: %d matched (%d of them with a declared correction), %d with a part that cannot be shown, %d skipped%n",
                matched, corrected, unshown, skipped);
        assertTrue(failures.isEmpty(), failures.size() + " document(s) differ:\n" + String.join("\n\n", failures));
        assertTrue(matched > 0 && unshown > 0 && corrected > 0, "the comparison examined nothing");
    }

    /**
     * How the module's table differs from the published one, with the correction a {@code correct} line declares and,
     * where the line declares {@code wrapped}, the serializer's line breaks taken as spaces; null when it does not.
     */
    private static String difference(String name, JsonNode page, String[] expectation, List<LabTable.Block> actual)
            throws Exception {
        var wanted = LabTable.fromBaseline(page);
        if (List.of("correct", "part").contains(expectation[1])) {
            var correction = LabTable.correction(expectation[expectation[1].equals("part") ? 3 : 2]);
            if (correction.base() != null) {
                wanted = LabTable.fromBaseline(new ObjectMapper()
                        .readTree(baseline.resolve(correction.base() + ".json").toFile()));
            }
            if (!correction.undefined().isEmpty()) wanted = LabTable.corrected(wanted, correction.undefined());
            wanted = LabTable.edited(wanted, correction.edits());
        }
        if (expectation.length > 3 && !expectation[1].equals("part")) {
            var unwrapped = LabTable.unwrapped(wanted, actual);
            int declared = Integer.parseInt(expectation[3].substring("wrapped ".length()));
            if (unwrapped.breaks() != declared) {
                return "wrapped " + declared + " is declared, but the page breaks " + unwrapped.breaks()
                        + " line(s) the module joins";
            }
            System.out.printf(
                    "%s: %d line break(s) of the page's wrapped copy taken as spaces%n", name, unwrapped.breaks());
            wanted = unwrapped.blocks();
        }
        return LabTable.difference(wanted, actual);
    }

    /**
     * The same documents through the whole strict pipeline, wherever their entry renders: the catalogue's module
     * wiring, the words and their count, and reconstruction (which drops the module's classes
     * and turns kept line breaks into {@code br}) leave the table a reader sees unchanged.
     */
    @Test
    void theStrictRendererDrawsTheSameTableForEveryPilotDocument() throws Exception {
        ObjectMapper json = new ObjectMapper();
        Map<String, Path> documents = documents();
        var options = new CdaStylesheets.StrictOptions(10_485_760, 25_165_824, 25_165_824);
        List<String> failures = new ArrayList<>();
        Map<String, Integer> outcomes = new TreeMap<>();
        List<Path> baselines;
        try (Stream<Path> files = Files.list(baseline)) {
            baselines =
                    files.filter(p -> p.toString().endsWith(".json")).sorted().toList();
        }
        for (Path file : baselines) {
            String name = file.getFileName().toString().replaceFirst("\\.json$", "");
            byte[] cda = Files.readAllBytes(documents.get(name));
            String[] expectation = expected.getOrDefault(name, new String[] {name, "match"});
            if (expectation[1].equals("skip")) continue;
            String outcome;
            try {
                var result = CdaStylesheets.renderStrict(cda, options);
                var actual = LabTable.fromStrict(Jsoup.parse(result.html()).body(), List.of());
                String difference = difference(name, json.readTree(file.toFile()), expectation, actual);
                if (difference != null) failures.add(name + ": " + difference);
                boolean table = expectation[1].equals("part") && expectation[3].contains("unshown table");
                int words = LabTable.unshown(actual) + (table ? 1 : 0);
                if (result.unprocessedParts() != words)
                    failures.add(name + ": " + result.unprocessedParts() + " parts counted, " + words + " shown");
                if ((words > 0) != expectation[1].equals("part")) failures.add(name + ": " + words + " parts");
                outcome = words > 0 ? "rendered with a part" : "rendered";
            } catch (org.helex.forge.cda.CdaXmlException ex) {
                outcome = ex.getMessage();
            }
            outcomes.merge(outcome, 1, Integer::sum);
            if (outcome.equals("UNSUPPORTED_STYLESHEET")) {
                if (name.startsWith("case__")) failures.add(name + ": every case is in a pilot frame");
            } else if (!outcome.startsWith("rendered")) {
                failures.add(name + ": " + outcome + " where the lab module draws");
            }
        }
        System.out.println("strict lab view: " + outcomes);
        assertTrue(failures.isEmpty(), failures.size() + " document(s) differ:\n" + String.join("\n\n", failures));
        assertTrue(
                outcomes.getOrDefault("rendered", 0) > 20 && outcomes.getOrDefault("rendered with a part", 0) >= 19,
                "the pipeline comparison examined too little: " + outcomes);
    }

    @Test
    void everyDocumentWhosePageDrawsTheLabTableHasABaselineAndNoOtherDoes() throws Exception {
        // AC9 covers each real sample and case whose published page draws the script lab table: a new one without a
        // Chrome baseline would otherwise be skipped silently. A baseline with no such document is stale.
        java.util.SortedSet<String> drawn = new java.util.TreeSet<>();
        java.util.List<String> unrendered = new java.util.ArrayList<>();
        for (Map.Entry<String, Path> document : documents().entrySet()) {
            try {
                if (LabViewPages.labPage(Files.readAllBytes(document.getValue())) != null) drawn.add(document.getKey());
            } catch (RuntimeException ex) {
                // A document the legacy renderer cannot render is not one without a lab table.
                unrendered.add(document.getKey() + ": " + ex.getMessage());
            }
        }
        assertEquals(java.util.List.of(), unrendered, "documents the legacy renderer cannot render");
        java.util.SortedSet<String> recorded = new java.util.TreeSet<>();
        try (Stream<Path> files = Files.list(baseline)) {
            files.map(p -> p.getFileName().toString())
                    .filter(n -> n.endsWith(".json"))
                    .forEach(n -> recorded.add(n.substring(0, n.length() - ".json".length())));
        }
        assertEquals(drawn, recorded);
    }

    @Test
    void everyDefectHasATwinThatReadsTheSameAndEveryLineNamesABaseline() throws Exception {
        for (var entry : expected.entrySet()) {
            assertTrue(Files.exists(baseline.resolve(entry.getKey() + ".json")), entry.getKey() + " has no baseline");
            String[] line = entry.getValue();
            assertTrue(
                    List.of("part", "correct", "match", "skip").contains(line[1]),
                    entry.getKey() + ": unknown outcome " + line[1]);
            assertTrue(
                    (line.length == 3 && !line[1].equals("part"))
                            || (line.length == 4 && line[1].equals("part") && line[3].contains("unshown"))
                            || (line.length == 4
                                    && line[3].matches("wrapped [1-9][0-9]*")
                                    && List.of("correct", "match").contains(line[1])),
                    entry.getKey()
                            + ": a reason is required, a part names its cells, and the only option is wrapped N");
            if (List.of("part", "correct").contains(line[1])) {
                var correction = LabTable.correction(line[line[1].equals("part") ? 3 : 2]);
                assertTrue(
                        !correction.undefined().isEmpty() || !correction.edits().isEmpty() || correction.base() != null,
                        entry.getKey() + ": a correction declares something");
                if (correction.base() != null) {
                    assertTrue(
                            Files.exists(baseline.resolve(correction.base() + ".json")),
                            entry.getKey() + ": no baseline " + correction.base());
                    assertTrue(readsTheSame(correction.base()), correction.base() + " must read the same as the page");
                }
            }
            if (entry.getKey().startsWith("case__defect-")) {
                assertTrue(
                        !line[1].equals("skip"),
                        entry.getKey() + ": a defect case has a part, a refusal or a correction");
                String twin = entry.getKey().replace("case__defect-", "case__twin-");
                assertTrue(Files.exists(baseline.resolve(twin + ".json")), entry.getKey() + " has no twin");
                assertTrue(readsTheSame(twin), twin + " must read the same, not be skipped");
            }
        }
    }

    /**
     * What a twin may read otherwise than the page: an empty result, one beside a range that is not the normal one, and the
     * unit of a reference beside a result that has none.
     */
    private static final Set<String> IN_ANY_ROW = Set.of(
            "flag:  => normal",
            "result:  => [ei ole märgitud]",
            "result: 7.68 => 7.68 [võrdlemata]",
            "result: <20 => <20 [võrdlemata]");

    private boolean readsTheSame(String twin) {
        String[] line = expected.get(twin);
        return line == null
                || line[1].equals("correct")
                        && Stream.of(line[2].split("; "))
                                .allMatch(edit -> IN_ANY_ROW.contains(edit) || edit.startsWith("unit: "));
    }

    /** A plain number written as text is compared, so beside a bound that the script reads only in part it gives way too. */
    @Test
    void aTextComparedWithABoundReadInPartGivesWay() throws Exception {
        String document = Files.readString(documents().get("case__twin-number-in-part"));
        String text = document.replaceFirst(
                "<value xsi:type=\"PQ\" value=\"3.2\"[^>]*/>", "<value xsi:type=\"ST\">3.2</value>");
        assertTrue(text.contains(">3.2<"), "the case has the result");
        var shown = run(text.getBytes(StandardCharsets.UTF_8));
        assertTrue(shown.html().contains("<strong>3.2</strong> (!)"), "below its range");
        String comma = text.replace("value=\"3.5\"", "value=\"3,5\"");
        assertTrue(!comma.equals(text), "the case has the bound");
        givesWay(comma.getBytes(StandardCharsets.UTF_8), "3.2");
    }

    /** Two units beside one result written as text: nobody can say which is its own, and only that cell gives way. */
    @Test
    void aTextWithTwoUnitsGivesWayAlone() throws Exception {
        String document = Files.readString(documents().get("case__defect-text-results"));
        var holder = Pattern.compile(
                        "(<value xsi:type=\"ED\">21\\.0</value>\\s*)(<value xsi:type=\"PQ\" unit=\"[^\"]+\"/>)")
                .matcher(document);
        assertTrue(holder.find(), "the case has such a result");
        String two = document.substring(0, holder.end())
                + holder.group(2).replaceFirst("unit=\"[^\"]+\"", "unit=\"mol/L\"")
                + document.substring(holder.end());
        var one = LabTable.fromStrict(
                Jsoup.parse(run(document.getBytes(StandardCharsets.UTF_8)).html())
                        .body(),
                List.of());
        var gone = LabTable.fromStrict(
                Jsoup.parse(run(two.getBytes(StandardCharsets.UTF_8)).html()).body(), List.of());
        assertEquals(0, LabTable.unshown(one));
        assertEquals(1, LabTable.unshown(gone));
    }

    /** A document whose lab section has this entry alone. */
    private static byte[] withEntry(String entry) throws Exception {
        String document = Files.readString(documents().get("case__twin-number-in-part"));
        int from = document.indexOf("<entry typeCode=\"COMP\">"), to = document.lastIndexOf("</entry>") + 8;
        assertTrue(from > 0 && to > from, "the case has an entry");
        return (document.substring(0, from) + entry + document.substring(to)).getBytes(StandardCharsets.UTF_8);
    }

    /** An analysis of this status at each of the three levels of the table, with these values, and one beside it. */
    private static List<String> atEachLevel(String status, String values) {
        String code = "<code code=\"X\" displayName=\"uuritav\"/>", ana = "<code code=\"ANA\"/>";
        String state = "<statusCode code=\"" + status + "\"/>", time = "<effectiveTime value=\"201405161030\"/>";
        String panel = "<procedure>" + "<code code=\"Y\" displayName=\"paneel\"/><statusCode code=\"completed\"/>";
        String open = "<entryRelationship><observation>", close = "</observation></entryRelationship>";
        String inner = open + ana + values + close;
        String beside = "<entry typeCode=\"COMP\"><procedure><code code=\"Z\" displayName=\"teine\"/>"
                + "<statusCode code=\"completed\"/>" + time + open + ana
                + "<value xsi:type=\"PQ\" value=\"77.7\" unit=\"g/L\"/>" + close + "</procedure></entry>";
        return List.of(
                "<entry typeCode=\"COMP\"><procedure>" + code + state + time + inner + "</procedure></entry>" + beside,
                "<entry typeCode=\"COMP\">" + panel + time + open + code + state + inner + close
                        + "</procedure></entry>" + beside,
                "<entry typeCode=\"COMP\">" + panel + time + "<entryRelationship>" + panel
                        + "<entryRelationship><procedure>"
                        + code + state + inner + "</procedure></entryRelationship></procedure></entryRelationship>"
                        + "</procedure></entry>" + beside);
    }

    private static final String TWO_UNITS =
            "<value xsi:type=\"ED\">21.0</value><value xsi:type=\"PQ\" unit=\"%\"/><value xsi:type=\"PQ\" unit=\"g/L\"/>";

    private static final String RANGE =
            "<value xsi:type=\"IVL_PQ\" unit=\"%\"><low value=\"3\"/><high value=\"5\"/></value>";

    /** It is no fault of the module: the words stand for the reference, and the rest of the table is drawn. */
    @Test
    void anAnalysisWithoutAResultMayHaveTwoReferences() throws Exception {
        String one = "<referenceRange><observationRange>" + RANGE, end = "</observationRange></referenceRange>";
        for (String two : List.of(one + RANGE + end, one + end + one + end))
            for (String entry : atEachLevel("completed", two)) {
                String html = run(withEntry(entry)).html();
                assertTrue(html.contains("77.7"), entry);
                assertEquals(
                        1,
                        LabTable.unshown(LabTable.fromStrict(Jsoup.parse(html).body(), List.of())),
                        entry);
            }
    }

    /** The word stands for the status, which can be read whatever the results are. */
    @Test
    void aCancelledAnalysisSaysSoAlsoWhenItsResultsCannotBeRead() throws Exception {
        for (String entry : atEachLevel("nullified", TWO_UNITS)) {
            String html = run(withEntry(entry)).html();
            assertTrue(html.contains("t\u00FChistatud"), entry);
            assertEquals(
                    0, LabTable.unshown(LabTable.fromStrict(Jsoup.parse(html).body(), List.of())), entry);
        }
        for (String status : List.of("completed", "active", "aborted"))
            for (String entry : atEachLevel(status, TWO_UNITS)) {
                String html = run(withEntry(entry)).html();
                assertTrue(html.contains("77.7"), "only that result gives way: " + entry);
                assertEquals(
                        1,
                        LabTable.unshown(LabTable.fromStrict(Jsoup.parse(html).body(), List.of())),
                        entry);
            }
    }

    /** A result between the part of a bound that is read and the whole of it would have the wrong mark, or none. */
    @Test
    void aResultBesideOneBoundReadInPartGivesWay() throws Exception {
        for (String[] side : new String[][] {{"low", "3,5", "3.2"}, {"high", "5,1", "5.05"}})
            for (String result : List.of(
                    "<value xsi:type=\"PQ\" value=\"" + side[2] + "\"/>",
                    "<value xsi:type=\"ST\">" + side[2] + "</value>")) {
                String values = result + "<referenceRange><observationRange><value xsi:type=\"IVL_PQ\"><" + side[0]
                        + " value=\"" + side[1] + "\"/></value></observationRange></referenceRange>";
                givesWay(withEntry(atEachLevel("completed", values).get(0)), side[2]);
            }
    }

    /** The one result has the words for that reason, and the page is drawn. */
    private static void givesWay(byte[] cda, String result) throws Exception {
        String html = run(cda).html();
        assertTrue(html != null && !html.contains("<strong>" + result), html);
        assertEquals(1, LabTable.unshown(LabTable.fromStrict(Jsoup.parse(html).body(), List.of())));
    }

    /** The published health certificates write a result of a sub-analysis into it, as a text and a value for its unit. */
    @Test
    void aSubAnalysisMayHoldAResultAndItsUnitItself() throws Exception {
        String values = "<value xsi:type=\"ED\">21.0</value><value xsi:type=\"PQ\" unit=\"%\"/>"
                + "<referenceRange><observationRange>" + RANGE + "</observationRange></referenceRange>";
        String entry = atEachLevel("completed", "")
                .get(1)
                .replace(
                        "<entryRelationship><observation><code code=\"ANA\"/></observation></entryRelationship>",
                        values);
        assertTrue(entry.contains("21.0"), entry);
        String html = run(withEntry(entry)).html();
        assertTrue(html.contains("<strong>21.0</strong> (!)"), html);
        assertEquals(0, LabTable.unshown(LabTable.fromStrict(Jsoup.parse(html).body(), List.of())));
    }

    private static final String CODE = "<code code=\"X\" displayName=\"NAME\"/>";

    private static String observation(String name, String content) {
        return "<entryRelationship><observation>" + CODE.replace("NAME", name) + content
                + "</observation></entryRelationship>";
    }

    private static String procedure(String name, String content) {
        return "<procedure>" + CODE.replace("NAME", name) + "<statusCode code=\"completed\"/>" + content
                + "</procedure>";
    }

    private static String number(String value) {
        return "<value xsi:type=\"PQ\" value=\"" + value + "\" unit=\"g/L\"/>";
    }

    private static String sampled(String day) {
        return "<ext:specimen><ext:productOf><ext:process><ext:effectiveTime value=\"" + day
                + "0900\"/></ext:process></ext:productOf></ext:specimen>";
    }

    /** The cells of the rows of a lab section with this analysis alone, or the refusal. */
    private static List<List<String>> rows(String analysis) throws Exception {
        var outcome = run(withEntry("<entry typeCode=\"COMP\">" + analysis + "</entry>"));
        if (outcome.refusal() != null) return List.of(List.of(outcome.refusal()));
        return Jsoup.parse(outcome.html()).select("table tr:has(> td)").stream()
                .map(row -> row.select("> td").eachText())
                .toList();
    }

    private static final String DAY = "<effectiveTime value=\"201405161030\"/>";

    /** The page draws the sub-analyses that are procedures, and leaves out the others beside them. */
    @Test
    void aSubAnalysisOfEitherKindHasARow() throws Exception {
        String inner = procedure("esimene", observation("tulemus", number("92.2")));
        String one = "<entryRelationship>" + inner + "</entryRelationship>", two = observation("teine", number("93.3"));
        for (String both : List.of(one + two, two + one)) {
            var rows = rows(procedure("paneel", DAY + both));
            assertEquals(3, rows.size(), rows.toString());
            int first = both.startsWith("<entryRelationship><procedure>") ? 1 : 2;
            assertTrue(rows.get(first).containsAll(List.of("esimene: tulemus", "92.2")), rows.toString());
            assertTrue(rows.get(3 - first).containsAll(List.of("teine", "93.3")), rows.toString());
        }
    }

    /** A result where the page never looks has the words, and those beside it stay. */
    @Test
    void aResultThatNoRowReadsHasTheWords() throws Exception {
        String good = observation("hea", number("77.7")), lost = observation("kadunud", number("93.3"));
        String deep = lost;
        for (int i = 0; i < 3; i++) deep = "<entryRelationship>" + procedure("samm", deep) + "</entryRelationship>";
        for (String place : List.of(
                "<entryRelationship><act>" + lost + "</act></entryRelationship>",
                "<entryRelationship><organizer><component>" + lost.replaceAll("</?entryRelationship>", "")
                        + "</component></organizer></entryRelationship>",
                deep)) {
            String page = rows(procedure("paneel", DAY + good + place)).toString();
            assertTrue(page.contains("77.7") && !page.contains("93.3") && page.contains(LabTable.WORDS), page);
        }
        String page = rows(procedure("paneel", DAY + good)).toString();
        assertTrue(!page.contains(LabTable.WORDS), page);
    }

    /** One cell cannot say which of two values belongs to which name. */
    @Test
    void resultsWithNamesOfTheirOwnHaveARowEach() throws Exception {
        String two = observation("DX", number("92.2")) + observation("EX", number("4.4"));
        for (String analysis : List.of(
                procedure(
                        "PX",
                        DAY + "<entryRelationship><observation><code code=\"ANA\"/>" + two
                                + "</observation></entryRelationship>"),
                procedure("paneel", DAY + observation("PX", two)),
                procedure(
                        "paneel",
                        DAY + "<entryRelationship>"
                                + procedure(
                                        "samm", "<entryRelationship>" + procedure("PX", two) + "</entryRelationship>")
                                + "</entryRelationship>"))) {
            var rows = rows(analysis);
            assertTrue(rows.stream().anyMatch(r -> r.containsAll(List.of("PX: DX", "92.2"))), rows.toString());
            assertTrue(rows.stream().anyMatch(r -> r.containsAll(List.of("PX: EX", "4.4"))), rows.toString());
            // The same name is no difference, nor is that of the analysis.
            var same = rows(analysis.replace("\"EX\"", "\"DX\""));
            assertEquals(rows.size() - 1, same.size(), same.toString());
        }
    }

    /** The unit of a coded result stands beside it, and "1" beside a text is none. */
    @Test
    void aValueWithAUnitAloneIsNoResult() throws Exception {
        String coded = "<value xsi:type=\"CD\" code=\"POS\" displayName=\"positiivne\"/>",
                text = "<value xsi:type=\"ED\">21.0</value>";
        for (String[] pair :
                new String[][] {{coded, "%", "positiivne"}, {coded, "1", "positiivne"}, {text, "1", "21.0"}})
            for (String entry :
                    atEachLevel("completed", pair[0] + "<value xsi:type=\"PQ\" unit=\"" + pair[1] + "\"/>")) {
                var body = Jsoup.parse(run(withEntry(entry)).html()).body();
                assertEquals(0, LabTable.unshown(LabTable.fromStrict(body, List.of())), entry);
                var row = body.select("tr:has(> td:containsOwn(uuritav)) > td").eachText();
                assertTrue(row.contains(pair[2]), row + entry);
                if (pair[1].equals("%")) assertTrue(row.contains("%"), row + entry);
            }
    }

    /** An analysis without any time says so, in the language of the document. */
    @Test
    void anAnalysisWithoutAnyDateSaysThatNoneIsRecorded() throws Exception {
        String cda = new String(
                withEntry("<entry typeCode=\"COMP\">" + days(new String[] {"", "", ""}) + "</entry>"),
                StandardCharsets.UTF_8);
        for (String[] language : new String[][] {
            {"EST", "[ei ole märgitud]"},
            {"rus", "[не указано]"},
            {"ENG", "[not recorded]"},
            {"FIN", "[ei ole märgitud]"}
        }) {
            String own = cda.replaceFirst("<languageCode[^>]*/>", "<languageCode code=\"" + language[0] + "\"/>");
            assertTrue(own.contains("<languageCode code=\"" + language[0] + "\"/>"));
            String text = Jsoup.parse(run(own.getBytes(StandardCharsets.UTF_8)).html())
                    .text();
            assertTrue(text.contains("Proovi kuupäev: " + language[1]), language[0] + " " + text);
        }
    }

    /** The heading of a group has one date, and every result below it is of that day. */
    @Test
    void eachResultStandsUnderItsOwnDay() throws Exception {
        String own = sampled("20140516"), split = "[16.05.2014 93.3, 14.05.2014 92.2 94.4]";
        for (String[] analysis : new String[][] {
            // Samples below: of another day than the analysis, or of two days.
            {own, sampled("20140514"), sampled("20140516"), split},
            {DAY, sampled("20140514"), "", split},
            {"", sampled("20140514"), sampled("20140516"), split},
            {"", sampled("20140514"), "", "[14.05.2014 92.2 94.4, [ei ole märgitud] 93.3]"},
            // No sample at all: parts of two days.
            {"", time("20140514"), time("20140516"), split},
            // The day of one part is not that of another without any.
            {"", "", time("20140516"), "[16.05.2014 93.3, 14.05.2014 94.4, [ei ole märgitud] 92.2]"},
            // Two samples in one place: the words, after another analysis.
            {own + sampled("20140514"), "", "", "[14.05.2014 94.4, " + LabTable.WORDS + " 92.2 93.3]"}
        }) {
            String both = days(analysis)
                    + "</entry><entry typeCode=\"COMP\">"
                    + procedure("muu", sampled("20140514") + observation("muu tulemus", number("94.4")));
            var page = Jsoup.parse(run(withEntry("<entry typeCode=\"COMP\">" + both + "</entry>"))
                            .html())
                    .body();
            assertEquals(
                    analysis[3],
                    LabTable.fromStrict(page, List.of()).get(0).groups().stream()
                            .map(g -> g.date()
                                    + Stream.of("92.2", "93.3", "94.4")
                                            .filter(g.rows().toString()::contains)
                                            .map(v -> " " + v)
                                            .collect(java.util.stream.Collectors.joining()))
                            .toList()
                            .toString(),
                    String.join(" ", analysis));
        }
        for (String[] analysis : new String[][] {
            {own, sampled("20140516").replace("0900", "1200"), ""},
            {own, "<effectiveTime value=\"201405170900\"/>", ""},
            {DAY, sampled("20140516"), sampled("20140516")},
            // One day of samples below is the day, whatever the analysis or its results say.
            {"", sampled("20140516"), sampled("20140516")},
            {time("20140513"), sampled("20140516"), sampled("20140516")},
            {"", sampled("20140516") + time("20140517"), sampled("20140516") + time("20140518")},
            // Without a sample the time of the analysis is the heading, else the one day of its parts.
            {DAY, time("20140514"), time("20140515")},
            {"", time("20140516"), time("20140516")}
        }) {
            String html = run(withEntry("<entry typeCode=\"COMP\">" + days(analysis) + "</entry>"))
                    .html();
            var group = LabTable.fromStrict(Jsoup.parse(html).body(), List.of())
                    .get(0)
                    .groups();
            assertEquals(1, group.size());
            assertEquals("16.05.2014", group.get(0).date(), String.join(" ", analysis));
            String page = group.get(0).rows().toString();
            assertTrue(page.contains("92.2") && page.contains("93.3"), page);
        }
        // Two such analyses have a group each: nothing says that their results are of one day.
        String unsure = days(new String[] {sampled("20140514") + sampled("20140516"), "", ""});
        String two = run(withEntry("<entry typeCode=\"COMP\">" + unsure + "</entry><entry typeCode=\"COMP\">"
                        + unsure.replace("92.2", "94.4") + "</entry>"))
                .html();
        var groups =
                LabTable.fromStrict(Jsoup.parse(two).body(), List.of()).get(0).groups();
        assertEquals(
                List.of(LabTable.WORDS, LabTable.WORDS),
                groups.stream().map(LabTable.Group::date).toList());
        assertTrue(groups.get(0).rows().toString().contains("92.2"), "in the order of the document");
        // The nearest sample is the result's own, whatever the step between says.
        String between = procedure(
                "paneel",
                own + "<entryRelationship>"
                        + procedure(
                                "samm",
                                sampled("20140514") + "<entryRelationship>"
                                        + procedure(
                                                "aine", sampled("20140516") + observation("tulemus", number("92.2")))
                                        + "</entryRelationship>")
                        + "</entryRelationship>");
        assertTrue(rows(between).toString().contains("92.2"), rows(between).toString());
        String apart = run(withEntry("<entry typeCode=\"COMP\">"
                        + between.replaceFirst("(?s)(?<step>aine.*?)20140516", "${step}20140514") + "</entry>"))
                .html();
        assertEquals(
                "14.05.2014",
                LabTable.fromStrict(Jsoup.parse(apart).body(), List.of())
                        .get(0)
                        .groups()
                        .get(0)
                        .date());
        // One without a result has none that could stand under a wrong date.
        String page = rows(procedure(
                        "paneel", own + observation("hea", number("92.2")) + observation("tühi", sampled("20140514"))))
                .toString();
        assertTrue(page.contains("92.2"), page);
    }

    private static String time(String day) {
        return "<effectiveTime value=\"" + day + "0900\"/>";
    }

    private static String days(String[] of) {
        return procedure(
                "paneel",
                of[0] + observation("esimene", of[1] + number("92.2")) + observation("teine", of[2] + number("93.3")));
    }

    /** The words for a result in another unit: Estonian, unless the document is Russian or English. */
    @Test
    void theWordsForAnotherUnitFollowTheLanguageOfTheDocument() throws Exception {
        String document = Files.readString(documents().get("case__defect-units"));
        String code = "<languageCode code=\"";
        int at = document.indexOf(code) + code.length();
        assertTrue(at > code.length(), "the document has a language");
        for (var language : Map.of(
                        "EST", "[võrdlemata: erinev ühik]",
                        "FIN", "[võrdlemata: erinev ühik]",
                        "RUS", "[не сравнивалось: другая единица]",
                        "eng", "[not compared: different unit]")
                .entrySet()) {
            String html = run((document.substring(0, at)
                                    + language.getKey()
                                    + document.substring(document.indexOf('"', at)))
                            .getBytes(StandardCharsets.UTF_8))
                    .html();
            assertTrue(html.contains("4.0 " + language.getValue()), language.getKey());
            for (String other : List.of("[võrdlemata", "[не сравнивалось", "[not compared"))
                assertEquals(language.getValue().startsWith(other), html.contains(other), language + " " + other);
            String less = Files.readString(documents().get("case__defect-text-results"));
            int from = less.indexOf(code) + code.length();
            html = run((less.substring(0, from) + language.getKey() + less.substring(less.indexOf('"', from)))
                            .getBytes(StandardCharsets.UTF_8))
                    .html();
            assertTrue(html.contains("1 000 " + language.getValue().replaceFirst(":[^]]*", "")), language.getKey());
        }
    }

    /**
     * T5: the refusals the module can raise, the cases that refuse for each, and the canonical refusal table of
     * PROVENANCE-AND-FIDELITY.md name exactly the same reasons, so the table neither lists a reason the module cannot
     * raise nor leaves one out, and every reason has a case that the comparison above checks.
     */
    @Test
    void everyModuleReasonHasACaseAndIsInTheTable() throws Exception {
        String labs = Files.readString(Path.of(LabViewEquivalenceTest.class
                .getResource(CdaStylesheets.XSL_ROOT + "strict/labs.xsl")
                .toURI()));
        // The answers' module reads the document itself where its script differs.
        labs += Files.readString(Path.of(LabViewEquivalenceTest.class
                .getResource(CdaStylesheets.XSL_ROOT + "strict/labs-answer.xsl")
                .toURI()));
        java.util.Set<String> module = new java.util.TreeSet<>();
        Matcher literal = Pattern.compile("fl:refuse\\('([^']*)'\\)").matcher(labs);
        while (literal.find()) module.add(literal.group(1));
        // fl:single names what there are several of; its one refusal builds the reason around that name.
        assertTrue(
                labs.contains("fl:refuse('several ' || $what || ' where the script reads one')"),
                "fl:single's reason changed");
        for (int at = labs.indexOf("fl:single("); at >= 0; at = labs.indexOf("fl:single(", at + 1)) {
            List<String> arguments = arguments(labs, at + "fl:single(".length());
            String what = arguments.get(arguments.size() - 1).strip();
            assertTrue(what.matches("'[^']+'"), "fl:single's second argument is a literal: " + what);
            module.add("several " + what.substring(1, what.length() - 1) + " where the script reads one");
        }
        assertEquals(19, module.size(), "the module's reasons: " + module);

        java.util.Set<String> cased = new java.util.TreeSet<>();
        for (String[] line : expected.values()) if (line[1].equals("part")) cased.add(line[2]);
        assertEquals(module, cased, "every reason has a part line naming it whole, and no line names another");

        Path spec = Path.of(System.getProperty("forge.cda.reference")).getParent();
        List<String> lines = Files.readAllLines(spec.resolve("PROVENANCE-AND-FIDELITY.md"));
        int start = lines.indexOf(lines.stream()
                .filter(l -> l.startsWith("**Canonical table: refusals.**"))
                .findFirst()
                .orElseThrow());
        java.util.Set<String> table = new java.util.TreeSet<>();
        int rows = 0;
        for (String row : lines.subList(start + 1, lines.size())) {
            if (rows > 0 && !row.startsWith("|")) break;
            if (!row.startsWith("| ") || row.startsWith("| Shape") || row.startsWith("|---")) continue;
            rows++;
            String[] cells = row.split("\\|", -1);
            assertEquals(7, cells.length, "a refusal row has five cells: " + row);
            List<String> reasons = spans(cells[3]);
            List<String> named = spans(cells[4]);
            assertEquals(1, reasons.size(), "one reason per row: " + row);
            assertTrue(!named.isEmpty(), "a refusal row names its case: " + row);
            table.add(reasons.get(0));
            for (String name : named) {
                String[] line = expected.get("case__" + name);
                assertTrue(
                        line != null && line[1].equals("part") && line[2].equals(reasons.get(0)),
                        name + " has a part for " + reasons.get(0) + " in expected.tsv");
                for (String cell : List.of("result", "reference", "time", "table"))
                    if (line[3].matches(".*unshown.*\\b" + cell + "\\b.*"))
                        assertTrue(cells[5].contains(cell), name + ": the table names the " + cell);
            }
        }
        assertEquals(module, table, "the canonical refusal table lists exactly the module's reasons");
    }

    /** The top-level arguments of a call whose argument list starts at {@code from}: commas outside parentheses and quotes. */
    private static List<String> arguments(String source, int from) {
        List<String> out = new ArrayList<>();
        int depth = 0, start = from;
        char quote = 0;
        for (int i = from; i < source.length(); i++) {
            char c = source.charAt(i);
            if (quote != 0) {
                if (c == quote) quote = 0;
            } else if (c == '\'' || c == '"') {
                quote = c;
            } else if (c == '(') {
                depth++;
            } else if (c == ')' && depth-- == 0) {
                out.add(source.substring(start, i));
                return out;
            } else if (c == ',' && depth == 0) {
                out.add(source.substring(start, i));
                start = i + 1;
            }
        }
        throw new AssertionError("unbalanced call at " + from);
    }

    private static List<String> spans(String cell) {
        List<String> out = new ArrayList<>();
        Matcher m = Pattern.compile("`([^`]+)`").matcher(cell);
        while (m.find()) out.add(m.group(1));
        return out;
    }

    private static final ErrorListener SILENT = new ErrorListener() {
        @Override
        public void warning(TransformerException exception) {}

        @Override
        public void error(TransformerException exception) {}

        @Override
        public void fatalError(TransformerException exception) throws TransformerException {
            throw exception;
        }
    };
}
