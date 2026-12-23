package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.io.StringWriter;
import java.nio.charset.StandardCharsets;
import java.util.List;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.dom.DOMSource;
import javax.xml.transform.stream.StreamResult;
import org.junit.jupiter.api.Test;
import org.w3c.dom.Document;

class StrictInstrumenterTest {
    private static final String X = "{http://www.w3.org/1999/XSL/Transform}";
    private static final String SHA = "b".repeat(64);
    private static final byte[] MODULE = ("""
            <xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
              <xsl:import href="other.xsl"/>
              <xsl:template match="/">
                <div id="menu"><a href="#x">Menu</a></div>
                <p class="show-in-print">Print only</p>
                <xsl:element name="span"><xsl:attribute name="class">x</xsl:attribute>Dynamic</xsl:element>
                <xsl:value-of select="."/>
              </xsl:template>
            </xsl:stylesheet>
            """).getBytes(StandardCharsets.UTF_8);
    private static final String TEMPLATE = "/" + X + "stylesheet[1]/" + X + "template[1]";

    private static StrictCatalogue.Record record(String id, String path, String tag, StrictCatalogue.Action action) {
        return new StrictCatalogue.Record(
                id,
                "t/m.xsl",
                SHA,
                path,
                tag,
                action,
                "test",
                null,
                null,
                java.util.Set.of(),
                false,
                java.util.Set.of(),
                false);
    }

    private static String text(Document doc) throws Exception {
        StringWriter out = new StringWriter();
        TransformerFactory.newDefaultInstance().newTransformer().transform(new DOMSource(doc), new StreamResult(out));
        return out.toString();
    }

    @Test
    void marksLiteralAndDynamicSitesEmptiesDropsAndDeclaresTheNonceAfterImports() throws Exception {
        String out = text(StrictInstrumenter.instrument(
                MODULE,
                List.of(
                        record("R000000000001", TEMPLATE + "/div[1]", "div", StrictCatalogue.Action.DROP),
                        record("R000000000002", TEMPLATE + "/p[1]", "p", StrictCatalogue.Action.KEEP),
                        record(
                                "R000000000003",
                                TEMPLATE + "/" + X + "element[1]",
                                "element",
                                StrictCatalogue.Action.KEEP)),
                true,
                true));
        assertTrue(out.contains("data-forge-strict=\"{$forge-strict-nonce}:R000000000001\""), out);
        assertFalse(out.contains("Menu"), "a DROP site loses its content");
        assertTrue(out.contains("data-forge-strict=\"{$forge-strict-nonce}:R000000000002\""));
        assertTrue(out.contains("Print only"));
        assertTrue(out.contains("concat($forge-strict-nonce, ':R000000000003')"));
        int importAt = out.indexOf("xsl:import");
        int paramAt = out.indexOf("name=\"forge-strict-nonce\"");
        assertTrue(importAt >= 0 && paramAt > importAt && paramAt < out.indexOf("xsl:template"), out);
    }

    @Test
    void auditModeKeepsDroppedContentAndOnlyTheEntryDeclaresTheNonce() throws Exception {
        String out = text(StrictInstrumenter.instrument(
                MODULE,
                List.of(record("R000000000001", TEMPLATE + "/div[1]", "div", StrictCatalogue.Action.DROP)),
                false,
                false));
        assertTrue(out.contains("Menu"));
        assertFalse(out.contains("name=\"forge-strict-nonce\""));
    }

    /** The module with its template named as the one that draws the pathology table, and this in it. */
    private static byte[] pathology(String inserted) {
        return new String(MODULE, StandardCharsets.UTF_8)
                .replace("match=\"/\"", "name=\"PatoloogiaUuringud\"")
                .replace("<xsl:value-of", inserted + "<xsl:value-of")
                .getBytes(StandardCharsets.UTF_8);
    }

    /** The conditions of these records stand elsewhere too, where making them hold would show what the page leaves out. */
    @Test
    void nothingIsAddedOutsideThePathologyTableOrBesideItsCells() throws Exception {
        String older = "<xsl:if test=\"number($documentVersion) &lt; 6\">";
        String site = TEMPLATE + "/" + X + "if[1]";
        for (var action : List.of(StrictCatalogue.Action.ALWAYS, StrictCatalogue.Action.NAME)) {
            var record = record("R000000000001", site, "if", action);
            byte[] inside = pathology(older + "<td>x</td></xsl:if>");
            StrictInstrumenter.instrument(inside, List.of(record), false, true);
            byte[] outside = new String(inside, StandardCharsets.UTF_8)
                    .replace("PatoloogiaUuringud", "Suunaja")
                    .getBytes(StandardCharsets.UTF_8);
            assertThrows(
                    IllegalStateException.class,
                    () -> StrictInstrumenter.instrument(outside, List.of(record), false, true));
        }
        var always = record("R000000000001", site, "if", StrictCatalogue.Action.ALWAYS);
        for (String more :
                new String[] {"<p>x</p>", "x", "<xsl:value-of select=\"x\"/>", "<xsl:if test=\"x\"><tr/></xsl:if>"})
            assertThrows(
                    IllegalStateException.class,
                    () -> StrictInstrumenter.instrument(
                            pathology(older + "<td>x</td>" + more + "</xsl:if>"), List.of(always), false, true),
                    more);
        var adequacy = record("R000000000001", TEMPLATE + "/td[1]", "td", StrictCatalogue.Action.ADEQUACY);
        StrictInstrumenter.instrument(pathology("<td>x</td>"), List.of(adequacy), false, true);
        assertThrows(
                IllegalStateException.class,
                () -> StrictInstrumenter.instrument(
                        new String(MODULE, StandardCharsets.UTF_8)
                                .replace("<xsl:value-of", "<td>x</td><xsl:value-of")
                                .getBytes(StandardCharsets.UTF_8),
                        List.of(adequacy),
                        false,
                        true));
    }

    /** Only a cell that writes results and nothing else can take one from attributes: beside other text it would mislead. */
    @Test
    void onlyACellOfResultsReadsAttributes() throws Exception {
        String result = "<xsl:value-of select=\"$param[urn:effectiveTime/@value = $time/@value]/urn:value\"/>";
        String reference = "<xsl:variable name=\"spec\"><xsl:value-of"
                + " select=\"urn:referenceRange/urn:observationRange/urn:text\"/></xsl:variable>";
        var record = new StrictCatalogue.Record(
                "R000000000001",
                "t/m.xsl",
                SHA,
                TEMPLATE + "/td[1]",
                "td",
                StrictCatalogue.Action.KEEP,
                "test",
                null,
                null,
                java.util.Set.of(),
                false,
                java.util.Set.of(),
                true);
        for (String fits : new String[] {result, result + "<!-- x -->" + result})
            StrictInstrumenter.instrument(pathology(reference + "<td>" + fits + "</td>"), List.of(record), false, true);
        for (String other : new String[] {
            "",
            "x" + result,
            result + "<b/>",
            result.replace("urn:value", "urn:code"),
            "<xsl:value-of select=\"$a/urn:value\"/>",
            "<b>" + result + "</b>"
        })
            assertThrows(
                    IllegalStateException.class,
                    () -> StrictInstrumenter.instrument(
                            pathology(reference + "<td>" + other + "</td>"), List.of(record), false, true),
                    other);
        assertThrows(
                IllegalStateException.class,
                () -> StrictInstrumenter.instrument(pathology("<td>" + result + "</td>"), List.of(record), false, true),
                "a row without its reference");
    }

    /** An ALWAYS record makes a condition on the document's version hold, writes no marker, and names nothing else. */
    @Test
    void onlyAConditionOnTheVersionAlwaysHolds() throws Exception {
        String path = TEMPLATE + "/" + X + "if[1]";
        var record = record("R000000000001", path, "if", StrictCatalogue.Action.ALWAYS);
        java.util.function.Function<String, byte[]> module =
                test -> pathology("<xsl:if test=\"" + test + "\"><td>x</td></xsl:if>");
        String out = text(StrictInstrumenter.instrument(
                module.apply("number($documentVersion) &lt; 6"), List.of(record), false, true));
        assertTrue(out.contains("<xsl:if test=\"true()\"><td>x</td></xsl:if>"), out);
        assertFalse(out.contains(StrictInstrumenter.MARKER), out);
        for (String test : new String[] {
            "number($documentVersion) >= 6",
            "number($documentVersion) &lt; 6 and @negationInd",
            "not(@nullFlavor)",
            "true()"
        }) {
            assertThrows(
                    IllegalStateException.class,
                    () -> StrictInstrumenter.instrument(module.apply(test), List.of(record), false, true),
                    test);
        }
    }

    /** What NAME and ADEQUACY put into the page stands only after the heading or cell they are for. */
    @Test
    void aPathologyColumnIsAddedOnlyAfterItsHeadingOrCell() throws Exception {
        String site = TEMPLATE + "/" + X + "if[1]";
        java.util.function.Function<String, byte[]> module = StrictInstrumenterTest::pathology;
        String older = "<xsl:if test=\"number($documentVersion) &lt; 6\">";
        var name = record("R000000000001", site, "if", StrictCatalogue.Action.NAME);
        String out = text(StrictInstrumenter.instrument(
                module.apply(older + "<th>Uuring</th></xsl:if>"), List.of(name), false, true));
        assertTrue(out.contains("<xsl:if test=\"not(number($documentVersion) &lt; 6) and urn:entry/"), out);
        assertEquals(3, out.split("<th>Uuring</th>|<th xmlns[^>]*>Uuring</th>", -1).length, out);
        for (String bad : new String[] {
            older + "<p>x</p></xsl:if>",
            older + "<td>x</td><td>y</td></xsl:if>",
            older + "</xsl:if>",
            "<xsl:if test=\"@code\"><td>x</td></xsl:if>"
        })
            assertThrows(
                    IllegalStateException.class,
                    () -> StrictInstrumenter.instrument(module.apply(bad), List.of(name), false, true),
                    bad);
        var adequacy = record("R000000000001", TEMPLATE + "/div[1]", "div", StrictCatalogue.Action.ADEQUACY);
        assertThrows(
                IllegalStateException.class,
                () -> StrictInstrumenter.instrument(pathology(""), List.of(adequacy), true, true));
    }

    @Test
    void rejectsAWrongMissingOrInstructionSite() {
        for (var bad : List.of(
                record("R000000000001", TEMPLATE + "/div[2]", "div", StrictCatalogue.Action.DROP),
                record("R000000000001", TEMPLATE + "/div[1]", "p", StrictCatalogue.Action.DROP),
                record("R000000000001", TEMPLATE + "/" + X + "value-of[1]", "value-of", StrictCatalogue.Action.KEEP))) {
            assertThrows(
                    IllegalStateException.class, () -> StrictInstrumenter.instrument(MODULE, List.of(bad), true, true));
        }
    }

    /** The published stylesheets whose entries write a doctype before the page. */
    @Test
    void theDoctypeOfEachPublishedStylesheetIsRecognised() throws Exception {
        for (String version : List.of("6.1", "7.0", "8.0", "9.0")) {
            try (var in =
                    CdaStylesheets.class.getResourceAsStream(CdaStylesheets.XSL_ROOT + version + "/elustamine.xsl")) {
                Document doc = StrictInstrumenter.instrument(in.readAllBytes(), List.of(), true, true);
                String out = text(doc);
                assertFalse(out.contains("DOCTYPE"), version);
                assertEquals(1, out.split("name=\"forge-strict-doctype\"", -1).length - 1, version);
            }
        }
    }

    /** What is not exactly the constant that writes a doctype on the page stays as the stylesheet has it (rule 11). */
    @Test
    void onlyTheDoctypeOfThePageIsReplaced() throws Exception {
        String raw = "<xsl:text disable-output-escaping=\"yes\">&lt;!DOCTYPE html&gt;</xsl:text>";
        assertEquals(1, doctypes(raw, true));
        assertEquals(1, doctypes("<xsl:if test=\"true()\">" + raw + "</xsl:if>", true));
        assertEquals(0, doctypes(raw, false), "of an imported stylesheet");
        for (String other : List.of(
                raw.replace(" disable-output-escaping=\"yes\"", ""),
                raw.replace("\"yes\"", "\"no\""),
                raw.replace("xsl:text", "text"),
                raw.replace("xsl:text", "xsl:value-of"),
                raw.replace("DOCTYPE html", "doctype html"),
                raw.replace("DOCTYPE html", "DOCTYPE  html"),
                raw.replace("&lt;!DOCTYPE html&gt;", "&lt;!DOCTYPE html&gt;&lt;!DOCTYPE html&gt;"),
                // Values, which something else may read or write.
                "<xsl:variable name=\"v\">" + raw + "</xsl:variable>",
                "<xsl:call-template name=\"t\"><xsl:with-param name=\"p\">" + raw
                        + "</xsl:with-param></xsl:call-template>",
                "<xsl:attribute name=\"a\">" + raw + "</xsl:attribute>",
                "<xsl:comment>" + raw + "</xsl:comment>",
                "<xsl:message>" + raw + "</xsl:message>",
                "<xsl:processing-instruction name=\"p\">" + raw + "</xsl:processing-instruction>"))
            assertEquals(0, doctypes(other, true), other);
        assertEquals(0, doctypes("<xsl:param name=\"p\">" + raw + "</xsl:param>", true));
    }

    /** How many doctypes are replaced in a module with this content before the element that a record names. */
    private static int doctypes(String content, boolean entryModule) throws Exception {
        String module = "<xsl:stylesheet version=\"1.0\" xmlns:xsl=\"" + StrictInstrumenter.XSL
                + "\"><xsl:template match=\"/\">" + content + "<div/></xsl:template></xsl:stylesheet>";
        Document doc = StrictInstrumenter.instrument(
                module.getBytes(StandardCharsets.UTF_8),
                List.of(record("R000000000001", TEMPLATE + "/div[1]", "div", StrictCatalogue.Action.KEEP)),
                entryModule,
                true);
        String out = text(doc);
        int replaced = out.split("name=\"forge-strict-doctype\"", -1).length - 1;
        assertEquals(replaced == 0, out.contains("&lt;!"), out);
        return replaced;
    }

    @Test
    void refusesADoctypeInAModule() {
        byte[] doctype = ("<!DOCTYPE x [<!ENTITY e SYSTEM 'file:///etc/passwd'>]>"
                        + "<xsl:stylesheet version='1.0' xmlns:xsl='http://www.w3.org/1999/XSL/Transform'/>")
                .getBytes(StandardCharsets.UTF_8);
        assertThrows(Exception.class, () -> StrictInstrumenter.instrument(doctype, List.of(), true, true));
    }

    @Test
    void theEntryModuleAlwaysDeclaresTheNonceEvenWithoutRecords() throws Exception {
        String out = text(StrictInstrumenter.instrument(MODULE, List.of(), true, true));
        assertEquals(1, out.split("name=\"forge-strict-nonce\"", -1).length - 1);
    }

    /** The oldest lab table is in many stylesheets, also in some that no entry draws yet: each needs the guard. */
    @Test
    void everyCellOfOneTimeIsGuarded() throws Exception {
        var root = java.nio.file.Path.of(CdaStylesheets.class
                        .getResource(CdaStylesheets.XSL_ROOT + "4.0")
                        .toURI())
                .getParent();
        var cell = java.util.regex.Pattern.compile(
                "<td[^>]*>\\s*<xsl:value-of select=\"\\$param[^\"]*\\$time/@value]/urn:value\"");
        var guarded = new java.util.TreeSet<String>();
        try (var files = java.nio.file.Files.walk(root)) {
            for (var file : files.filter(p -> p.toString().endsWith(".xsl")).toList()) {
                byte[] module = java.nio.file.Files.readAllBytes(file);
                long cells = cell.matcher(new String(module, java.nio.charset.StandardCharsets.UTF_8))
                        .results()
                        .count();
                if (cells == 0) continue;
                String out = text(StrictInstrumenter.instrument(module, List.of(), false, true));
                long guards = java.util.regex.Pattern.compile("<xsl:if test=\"count\\(\\(\\(\\$param")
                        .matcher(out)
                        .results()
                        .count();
                assertEquals(cells, guards, file.toString());
                guarded.add(root.relativize(file).toString());
            }
        }
        assertTrue(
                guarded.containsAll(List.of(
                        "4.0/epikriis.xsl",
                        "8.1/common/templates/generic-analysis-template.xsl",
                        "9.0/common/templates/generic-analysis-template.xsl",
                        "9.0/common/templates/analysis-template.xsl")),
                guarded.toString());
    }
}
