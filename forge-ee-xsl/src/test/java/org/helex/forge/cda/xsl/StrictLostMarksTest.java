package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;
import java.util.function.BiConsumer;
import java.util.regex.Pattern;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.dom.DOMSource;
import javax.xml.transform.stream.StreamResult;
import org.jsoup.Jsoup;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.w3c.dom.Element;
import org.w3c.dom.Node;

/** A page that takes only the words of a section's text loses its raised characters and its lines (HTML policy rule 33). */
class StrictLostMarksTest {
    private static final String HL7 = "urn:hl7-org:v3";

    /** The sections that a stylesheet names. */
    private static final Pattern SECTION = Pattern.compile(
            "section(?:\\[|/)(?:\\w+:)?code/@code ?= ?['\"]([^'\"]+)['\"]|section/\\w+:code\\[@code ?= ?'([^']+)'");

    /** The texts that it finds by their id. */
    private static final Pattern ID = Pattern.compile("(?:paragraph|item|content)\\[@ID ?= ?'([^']+)'");

    private static final String UNPROCESSED = "[ei saa töödelda]";

    private record Marked(byte[] cda, List<String> sections) {}

    private static Path resource(String name) throws Exception {
        return Path.of(StrictLostMarksTest.class
                .getResource("/org/helex/forge/cda/xsl/" + name)
                .toURI());
    }

    /**
     * The document with a raised number and two lines at the start of every text of its sections, and with each section that
     * its stylesheet names and it lacks. The number tells the section.
     */
    private static Marked marked(byte[] cda, Set<String> named, Set<String> ids) throws Exception {
        return marked(cda, named, ids, StrictLostMarksTest::mark);
    }

    private static Marked marked(byte[] cda, Set<String> named, Set<String> ids, BiConsumer<Element, Integer> mark)
            throws Exception {
        var factory = DocumentBuilderFactory.newInstance();
        factory.setNamespaceAware(true);
        var document = factory.newDocumentBuilder().parse(new ByteArrayInputStream(cda));
        List<String> sections = new ArrayList<>();
        var found = document.getElementsByTagNameNS(HL7, "section");
        List<Element> present = new ArrayList<>();
        for (int i = 0; i < found.getLength(); i++) present.add((Element) found.item(i));
        for (Element section : present) {
            Element code = child(section, "code"), text = child(section, "text");
            if (text == null) continue;
            sections.add(code == null ? "-" : code.getAttribute("code"));
            addLines(text, ids);
            mark.accept(text, sections.size() + 10);
        }
        Element body =
                (Element) document.getElementsByTagNameNS(HL7, "structuredBody").item(0);
        for (String code : named) {
            if (sections.contains(code)) continue;
            sections.add(code);
            Element section = add(add(body, "component"), "section");
            add(section, "code").setAttribute("code", code);
            add(section, "title").setTextContent("Jaotis " + code);
            Element text = add(section, "text");
            add(add(text, "paragraph"), "content").setTextContent("x");
            Element item = add(add(text, "list"), "item");
            add(item, "caption").setTextContent("x");
            add(item, "content").setTextContent("x");
            Element row = add(add(add(text, "table"), "tbody"), "tr");
            add(row, "td").setTextContent("x");
            add(row, "td").setTextContent("x");
            addLines(text, ids);
            mark.accept(text, sections.size() + 10);
        }
        var out = new ByteArrayOutputStream();
        TransformerFactory.newInstance().newTransformer().transform(new DOMSource(document), new StreamResult(out));
        return new Marked(out.toByteArray(), sections);
    }

    /** A paragraph and an item for each id: some pages find a text by it. */
    private static void addLines(Element text, Set<String> ids) {
        for (String id : ids) {
            Element paragraph = add(text, "paragraph");
            paragraph.setAttribute("ID", id);
            add(paragraph, "content").setTextContent("x");
            Element item = add(add(text, "list"), "item");
            item.setAttribute("ID", id);
            add(item, "caption").setTextContent("x");
            add(item, "content").setTextContent("x");
        }
    }

    private static Element child(Element parent, String name) {
        for (Node n = parent.getFirstChild(); n != null; n = n.getNextSibling())
            if (n instanceof Element e && name.equals(e.getLocalName())) return e;
        return null;
    }

    private static Element add(Element parent, String name) {
        String prefix = parent.getPrefix() == null ? "" : parent.getPrefix() + ":";
        return (Element) parent.appendChild(parent.getOwnerDocument().createElementNS(HL7, prefix + name));
    }

    private static void mark(Element element, int number) {
        boolean said = false;
        List<Element> children = new ArrayList<>();
        for (Node n = element.getFirstChild(); n != null; n = n.getNextSibling())
            if (n instanceof Element e) children.add(e);
            else if (n.getNodeType() == Node.TEXT_NODE)
                said |= !n.getNodeValue().isBlank();
        for (Element e : children) mark(e, number);
        if (!said || Set.of("sup", "sub", "br").contains(element.getLocalName())) return;
        var document = element.getOwnerDocument();
        Node first = element.getFirstChild();
        element.insertBefore(document.createTextNode("7310"), first);
        Element sup = add(element, "sup");
        sup.setTextContent(String.valueOf(number));
        element.insertBefore(sup, first);
        element.insertBefore(document.createTextNode("/Zq Aq" + number), first);
        element.insertBefore(add(element, "br"), first);
        element.insertBefore(document.createTextNode("Bq" + number + " "), first);
    }

    private static org.jsoup.nodes.Document page(String html) {
        return Jsoup.parse(html);
    }

    /** The text of a page, with a sign where a mark is kept. */
    private static String text(String html) {
        var page = page(html);
        page.select("sup, .text_sup").forEach(e -> e.prependText("^"));
        return page.body().text();
    }

    /** The 7310 of a marked text without what follows it. */
    private static final Pattern CUT = Pattern.compile("7310(?![0-9^⁰¹²³⁴⁵⁶⁷⁸⁹])");

    private static String raised(int number) {
        StringBuilder out = new StringBuilder("7310");
        for (char c : String.valueOf(number).toCharArray()) out.append("⁰¹²³⁴⁵⁶⁷⁸⁹".charAt(c - '0'));
        return out + "/Zq";
    }

    private static Set<String> named(StrictCatalogue.Entry entry, Pattern pattern) throws Exception {
        Set<String> codes = new TreeSet<>();
        for (String path : entry.resources().keySet())
            if (path.endsWith(".xsl") && !path.startsWith("strict/"))
                try (var in = CdaStylesheets.class.getResourceAsStream(CdaStylesheets.XSL_ROOT + path)) {
                    var m = pattern.matcher(new String(in.readAllBytes(), StandardCharsets.UTF_8));
                    while (m.find()) codes.add(m.group(1) != null ? m.group(1) : m.group(m.groupCount()));
                }
        return codes;
    }

    /** The document with this as the text of one section, which it gets when it has none. */
    private static byte[] with(String entry, String section, String text) throws Exception {
        var pages = new StrictPages(Path.of(System.getProperty("forge.cda.samples")), resource("strict-pages"));
        byte[] cda = pages.pages.stream()
                .filter(p -> p.entry().equals(entry))
                .findFirst()
                .orElseThrow()
                .cda();
        var factory = DocumentBuilderFactory.newInstance();
        factory.setNamespaceAware(true);
        var document = factory.newDocumentBuilder().parse(new ByteArrayInputStream(cda));
        var body =
                (Element) document.getElementsByTagNameNS(HL7, "structuredBody").item(0);
        var found = document.getElementsByTagNameNS(HL7, "section");
        for (int i = found.getLength() - 1; i >= 0; i--) {
            Element code = child((Element) found.item(i), "code");
            if (code != null && code.getAttribute("code").equals(section))
                found.item(i)
                        .getParentNode()
                        .getParentNode()
                        .removeChild(found.item(i).getParentNode());
        }
        Element made = add(add(body, "component"), "section");
        add(made, "code").setAttribute("code", section);
        add(made, "title").setTextContent("Jaotis");
        var parsed = factory.newDocumentBuilder()
                .parse(new ByteArrayInputStream(
                        ("<text xmlns='" + HL7 + "'>" + text + "</text>").getBytes(StandardCharsets.UTF_8)));
        made.appendChild(document.importNode(parsed.getDocumentElement(), true));
        var out = new ByteArrayOutputStream();
        TransformerFactory.newInstance().newTransformer().transform(new DOMSource(document), new StreamResult(out));
        return out.toByteArray();
    }

    /** Treatment advice, where every version of the epicrisis takes the words alone. */
    @ParameterizedTest
    @CsvSource(
            delimiter = '|',
            value = {
                "10<sup>9</sup>/L | 10⁹/L",
                "10<sup>-3</sup> ja 10<sup>+12</sup> | 10⁻³ ja 10⁺¹²",
                "10<sup>\u22123</sup> | 10⁻³",
                "H<sub>2</sub>O, 70 m<sup>2</sup> | H₂O, 70 m²",
                "10<sup><content>9</content></sup>/L | 10⁹/L",
                "HCO<sub>3</sub><sup>-</sup> | HCO₃⁻",
                "10<sup>n</sup> | WORDS",
                "10<sup>1,5</sup> | WORDS",
                "10<sup>2<sup>3</sup></sup> | WORDS",
                "<sup>a</sup>10 | WORDS",
                "Vaata <sup>a</sup> ka | Vaata a ka",
                "Zinnat<sup>®</sup> 500 mg | Zinnat® 500 mg",
                "20<sup>o</sup>C | WORDS",
                "1<br/>0 | 1~0",
                "1 <br/> 000 | 1 ~ 000",
                "puhata <br/> ja juua | puhata ja juua",
                "puhata<br/>juua | puhata~juua",
                "<paragraph>Esimene</paragraph><paragraph>teine</paragraph> | Esimene~teine",
                "<list><item>5</item><item>7</item></list> | 5~7",
                "<table><tbody><tr><td>5</td><td>120</td></tr><tr><td>Naatrium</td><td/></tr></tbody></table> | 5~120~Naatrium",
                "<table><tbody><tr><td>5</td> <td>120</td></tr></tbody></table> | 5~ 120",
                "a<list/>b | a~b",
                "<content>a</content><content>b</content> | ab",
                "10<footnote>5 korda</footnote> mg | 10~5 korda mg",
                "10 <footnote><paragraph>5 korda</paragraph></footnote>20 | 10~5 korda~20",
                "10<linkHtml href='https://a.example/'>5</linkHtml> mg | 10~5 mg",
                "<linkHtml href='https://a.example/'>10</linkHtml><content>5</content> mg | 10~5 mg",
                "a<linkHtml href='https://a.example/'>b</linkHtml>5 | ab5",
                "10<sup>1<linkHtml href='https://a.example/'>2</linkHtml></sup>/L | 10¹²/L",
                "10<sup><linkHtml href='https://a.example/'>9</linkHtml></sup>/L | 10⁹/L",
                "10<linkHtml href='https://a.example/'><sup>9</sup></linkHtml>/L | 10⁹/L",
                "<linkHtml href='https://a.example/'>10</linkHtml><sup>9</sup>/L | 10⁹/L",
                "10<renderMultiMedia referencedObject='x'/>5 | 10~5",
                "10<renderMultiMedia referencedObject='x'><caption>7</caption></renderMultiMedia>5 | 10~7~5",
                "ESIMENE <content revised='delete'>TEINE</content> KOLMAS | ESIMENE SÕNAD KOLMAS",
                "10<content revised='delete'>5</content>20 | 10 SÕNAD 20",
                "10<content revised='delete'>5</content>, 20 | 10 SÕNAD, 20",
                "(<content revised=' Delete '>5</content>) | ( SÕNAD)",
                "<content revised='insert'>ESIMENE</content> | ESIMENE",
                "10<content revised='delete'><sup>9</sup></content>/L | 10 SÕNAD /L",
                "<content revised='delete'>10<sup>n</sup></content> ja 5 | SÕNAD ja 5",
                "10<sup><content revised='delete'>9</content></sup> ja 5 | 10 SÕNAD ja 5",
                "a <content revised='delete'>b<content>c</content><br/>d</content> e | a SÕNAD e",
                "<content revised='delete'>a</content><content revised='delete'>b</content> | SÕNAD",
                "<paragraph>10</paragraph><paragraph><content revised='delete'>5</content></paragraph><paragraph>20</paragraph>"
                        + " | 10~SÕNAD~20"
            })
    void aTextWithoutItsMarksReadsAsWritten(String text, String shown) throws Exception {
        for (String entry : List.of("5.1/epikriis.xsl", "7.0/ambulatoorne.xsl", "9.0/epikriis.xsl")) {
            var result = CdaStylesheets.renderStrict(
                    with(entry, "REGIME", "<paragraph><content>ALGUS " + text + " LÕPP</content></paragraph>"),
                    StrictEvidence.OPTIONS);
            var page = page(result.html());
            page.select("br").forEach(e -> e.replaceWith(new org.jsoup.nodes.TextNode("~")));
            String whole = page.body().text();
            String at = entry + " " + whole.substring(Math.max(0, whole.indexOf("ALGUS")));
            if (shown.equals("WORDS")) {
                assertTrue(!whole.contains("ALGUS") && result.unprocessedParts() == 1, at);
            } else {
                assertEquals(shown.split("SÕNAD", -1).length - 1, result.unprocessedParts(), at);
                String expected = "ALGUS " + shown.replace("SÕNAD", UNPROCESSED) + " LÕPP";
                assertTrue(whole.replaceAll(" ?~ ?", "~").contains(expected.replaceAll(" ?~ ?", "~")), at);
            }
        }
    }

    /** The notice writes only the first text of its remarks: a second line, part or paragraph was gone without a word. */
    @ParameterizedTest
    @CsvSource(
            delimiter = '|',
            value = {
                "<paragraph><content>ESIMENE<br/>TEINE rida</content></paragraph> | ESIMENE~TEINE rida",
                "<paragraph><content>ESIMENE</content><content>TEINE rida</content></paragraph> | ESIMENE TEINE rida",
                "<paragraph><content>ESIMENE</content> <content>TEINE</content> rida</paragraph> | ESIMENE TEINE rida",
                "<paragraph><content>ESIMENE</content></paragraph><paragraph>TEINE</paragraph> | ESIMENE~TEINE",
                "<paragraph>ESIMENE</paragraph><paragraph><content>TEINE</content></paragraph> | ESIMENE~TEINE",
                "<paragraph><content>ESIMENE <content>TEINE</content> rida</content></paragraph> | ESIMENE TEINE rida",
                "ESIMENE<list><item>TEINE</item><item>KOLMAS</item></list> | ESIMENE~TEINE~KOLMAS",
                "<table><tbody><tr><td>ESIMENE</td><td>TEINE</td></tr></tbody></table> | ESIMENE~TEINE",
                "<paragraph><content>10<sup>9</sup>/L</content></paragraph> | 10⁹/L",
                "<paragraph><content>ESIMENE</content></paragraph><renderMultiMedia referencedObject='x'/> | ESIMENE [ei saa töödelda]",
                "<paragraph><content>annus 10<footnote>5 korda</footnote> mg</content></paragraph> | annus 10~5 korda mg",
                "<paragraph><content>ESIMENE <content revised='delete'>TEINE</content> rida</content></paragraph> | ESIMENE [ei saa töödelda] rida"
            })
    void aRemarkOnTheNoticeIsWhole(String text, String shown) throws Exception {
        for (String version : List.of("6.0", "7.0", "8.0", "9.0")) {
            var result = CdaStylesheets.renderStrict(
                    with(version + "/immuniseerimiseTeatis.xsl", "REM", text), StrictEvidence.OPTIONS);
            var page = page(result.html());
            page.select("br").forEach(e -> e.replaceWith(new org.jsoup.nodes.TextNode("~")));
            String whole = page.body().text().replaceAll(" ?~ ?", "~");
            assertTrue(whole.contains("Märkused " + shown), version + " " + whole);
        }
    }

    /** The birth summary writes only the first part of its special instructions, which may be the one that matters least. */
    @ParameterizedTest
    @CsvSource(
            delimiter = '|',
            value = {
                "<paragraph><content>ESIMENE</content></paragraph> | ESIMENE",
                "<paragraph><content>ESIMENE<br/>TEINE rida</content></paragraph> | ESIMENE~TEINE rida",
                "<paragraph><content>ESIMENE</content><content>TEINE</content></paragraph> | ESIMENE TEINE",
                "<paragraph><content>annus 10<footnote>5 korda</footnote> mg</content></paragraph> | annus 10~5 korda mg",
                "<paragraph><content>annus 10</content><footnote><paragraph>5 korda</paragraph></footnote>20</paragraph> | annus 10~5 korda~20",
                "<paragraph><content>ESIMENE <content revised='delete'>TEINE</content> rida</content></paragraph> | ESIMENE [ei saa töödelda] rida",
                "<paragraph>ESIMENE <content>TEINE</content> rida</paragraph><paragraph>KOLMAS</paragraph> | ESIMENE TEINE rida~KOLMAS",
                "<list><item>ESIMENE</item><item>TEINE</item></list> | ESIMENE~TEINE",
                "<paragraph><content>10<sup>9</sup>/L</content></paragraph> | 10⁹/L",
                "<paragraph><content>ESIMENE <content revised='delete'>TEINE</content></content></paragraph> | ESIMENE [ei saa töödelda]",
                "<paragraph><content>ESIMENE</content></paragraph><renderMultiMedia referencedObject='x'/> | ESIMENE [ei saa töödelda]"
            })
    void theSpecialInstructionsOfABirthAreWhole(String text, String shown) throws Exception {
        for (String version : List.of("8.1", "9.0")) {
            var page = page(CdaStylesheets.renderStrict(
                            with(version + "/synniepikriis.xsl", "SPEC", text), StrictEvidence.OPTIONS)
                    .html());
            var part = page.select("h2:containsOwn(Erikorraldused)").last().parent();
            part.select("br").forEach(e -> e.replaceWith(new org.jsoup.nodes.TextNode("~")));
            assertEquals("Erikorraldused " + shown, part.text().replaceAll(" ?~ ?", "~"), version);
        }
    }

    /** A purpose in a footnote: the page leaves out what stands beside its paragraphs, and in 6.0 to 7.0 every list. */
    @ParameterizedTest
    @CsvSource(
            delimiter = '|',
            value = {
                "<footnote><paragraph>ESIMENE</paragraph><paragraph>TEINE</paragraph></footnote> | ESIMENE TEINE",
                "<footnote><paragraph>ESIMENE <content>TEINE</content> kolmas</paragraph></footnote> | ESIMENE TEINE kolmas",
                "<footnote><paragraph>1<br/>0</paragraph></footnote> | 1 0",
                "annus 10<footnote>5 korda</footnote>20 mg | annus 10 5 korda 20 mg",
                "annus 10<linkHtml href='https://a.example/1'>5 korda</linkHtml> mg | annus 10 5 korda (https://a.example/1) mg",
                "ESIMENE <content revised='delete'>TEINE</content> KOLMAS | ESIMENE [ei saa töödelda] KOLMAS",
                "<content revised=' Delete '>ESIMENE</content> | [ei saa töödelda]",
                "<content revised='insert'>ESIMENE</content> | ESIMENE",
                "<content>ESIMENE <content revised='delete'>TEINE</content></content><footnote>KOLMAS</footnote> | ESIMENE [ei saa töödelda] KOLMAS",
                "<footnote><paragraph>ESIMENE <content styleCode='bold'>x <content revised='delete'>TEINE</content></content></paragraph></footnote> | ESIMENE x [ei saa töödelda]",
                "<footnote><list><item>ESIMENE</item><item><content revised='delete'>TEINE</content></item></list></footnote> | ESIMENE [ei saa töödelda]",
                "<footnote><table><tbody><tr><td>ESIMENE <content revised='delete'>TEINE</content></td></tr></tbody></table></footnote> | ESIMENE [ei saa töödelda]",
                "annus 10<footnote><paragraph>5 korda</paragraph></footnote>20 mg | annus 10 5 korda 20 mg",
                "<footnote><paragraph>annus 10<footnote>5 korda</footnote>20 mg</paragraph></footnote> | annus 10 5 korda 20 mg",
                "<footnote><paragraph><content styleCode='bold'>1<br/>0 ja 10<sup>9</sup></content></paragraph></footnote> | 1 0 ja 10^9",
                "<footnote>ESIMENE<paragraph>10<sup>9</sup>/L</paragraph></footnote> | ESIMENE 10^9/L",
                "<footnote><paragraph>10<sup>9</sup>/L</paragraph></footnote> | 10^9/L",
                "<footnote>ESIMENE<paragraph>TEINE</paragraph>KOLMAS</footnote> | ESIMENE TEINE KOLMAS",
                "ENNE <footnote><paragraph>ESIMENE</paragraph></footnote> PÄRAST | ENNE ESIMENE PÄRAST",
                "annus 10<footnote><paragraph>5 korda</paragraph></footnote> mg | annus 10 5 korda mg",
                "<footnote><paragraph>annus <content>10<footnote>5 korda</footnote>20</content></paragraph></footnote> | annus 10 5 korda 20",
                "annus <content>10<footnote>5 korda</footnote>20</content> mg | annus 10 5 korda 20 mg",
                "annus 10<linkHtml href='https://a.example/1'/>5 mg | annus 10 5 mg",
                "<footnote><paragraph>annus 10<linkHtml href='https://a.example/1'/>5 mg</paragraph></footnote> | annus 10 https://a.example/1 5 mg",
                "annus <linkHtml href='https://a.example/1'>10</linkHtml>5 mg | annus 10 (https://a.example/1) 5 mg",
                "<footnote><paragraph>annus <linkHtml href='https://a.example/1'>10</linkHtml>5 mg</paragraph></footnote> | annus 10 (https://a.example/1) 5 mg",
                "<footnote><paragraph>annus 10</paragraph><paragraph>5 korda</paragraph></footnote> | annus 10 5 korda",
                "<footnote><paragraph>annus 10<linkHtml href='https://a.example/1'>5 korda</linkHtml></paragraph></footnote> | annus 10 5 korda (https://a.example/1)",
                "<footnote><paragraph>vaata <linkHtml href='https://a.example/1'/>20 korda</paragraph></footnote> | vaata https://a.example/1 20 korda",
                "<footnote>ESIMENE<paragraph>annus <content>10 <content revised='delete'>TEINE</content></content></paragraph></footnote> | ESIMENE annus 10 [ei saa töödelda]",
                "<footnote><list><caption>PEALKIRI</caption><item>ESIMENE</item><item>TEINE</item></list></footnote> | PEALKIRI ESIMENE TEINE",
                "<footnote><list><item>ESIMENE<list><item>TEINE</item></list></item></list></footnote> | ESIMENE TEINE",
                "<footnote><paragraph><caption>PEALKIRI</caption>ESIMENE <linkHtml href='https://a.example/1'>LINK</linkHtml> TEINE"
                        + " <linkHtml href='https://a.example/2'/> KOLMAS</paragraph></footnote>"
                        + " | PEALKIRI ESIMENE LINK (https://a.example/1) TEINE https://a.example/2 KOLMAS",
                "<footnote><paragraph>ESIMENE <content styleCode='bold'>TEINE <content>KOLMAS</content></content></paragraph></footnote> | ESIMENE TEINE KOLMAS",
                "<footnote><table><tbody><tr><td>ESIMENE</td><td>TEINE</td></tr></tbody></table>KOLMAS</footnote> | ESIMENE TEINE KOLMAS",
                "<footnote><paragraph>ESIMENE</paragraph></footnote><footnote><paragraph>TEINE</paragraph></footnote> | ESIMENE TEINE",
                "<footnote><paragraph>ESIMENE <renderMultiMedia referencedObject='x'/></paragraph></footnote> | ESIMENE [ei saa töödelda]",
                "<footnote>ESIMENE<list styleCode='display:none'><item>TEINE</item></list></footnote> | ESIMENE [ei saa töödelda]"
            })
    void thePurposeOfAReferralIsWhole(String text, String shown) throws Exception {
        for (String version : List.of("6.0", "6.1", "7.0", "8.0", "8.1", "8.2", "9.0")) {
            var page = page(CdaStylesheets.renderStrict(purpose(version, text), StrictEvidence.OPTIONS)
                    .html());
            var part = page.select("b:containsOwn(Eesmärk:)").first().parent();
            part.select("sup").forEach(e -> e.prependText("^"));
            assertEquals("Eesmärk: " + shown, part.text(), version);
        }
    }

    /** The whole purpose can be deleted, in every version and in both places that a page has for it. */
    @Test
    void aDeletedPurposeHasTheWords() throws Exception {
        for (String version : List.of("6.0", "6.1", "7.0", "8.0", "8.1", "8.2", "9.0"))
            for (String text : List.of("ESIMENE", "<footnote><paragraph>ESIMENE</paragraph></footnote>")) {
                String cda = new String(purpose(version, text), StandardCharsets.UTF_8);
                String deleted = cda.replaceAll("(<content\\b[^>]*\"REFCAUSE\")", "$1 revised=\"delete\"");
                assertTrue(!deleted.equals(cda), version);
                var purposes = page(CdaStylesheets.renderStrict(
                                        deleted.getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS)
                                .html())
                        .select("b:containsOwn(Eesmärk:)");
                assertEquals(
                        "Eesmärk: [ei saa töödelda]", purposes.first().parent().text(), version);
            }
    }

    /** What the page draws whole stays as it draws it, to the byte. */
    @Test
    void aPurposeThatThePageDrawsWholeIsItsOwn() throws Exception {
        String text =
                "<footnote><paragraph>ESIMENE</paragraph><table><tbody><tr><td>TEINE</td></tr></tbody></table></footnote>";
        for (String version : List.of("6.0", "7.0", "8.2", "9.0")) {
            var strict = page(CdaStylesheets.renderStrict(purpose(version, text), StrictEvidence.OPTIONS)
                            .html())
                    .select("b:containsOwn(Eesmärk:)")
                    .first()
                    .parent();
            var published = page(StrictPages.published(purpose(version, text)))
                    .select("b:containsOwn(Eesmärk:)")
                    .first()
                    .parent();
            assertEquals(published.text(), strict.text(), version);
            assertEquals(1, strict.select("p").size(), version);
            assertEquals(1, strict.select("table").size(), version);
        }
    }

    /** A referral with this as its purpose, of a version and a type for which its page reads a footnote. */
    private static byte[] purpose(String version, String text) throws Exception {
        String xml = new String(
                with(
                        version + "/saatekiri.xsl",
                        version.equals("9.0") ? "DIR_PURPOSE" : "DIR",
                        "<paragraph><content ID='REFCAUSE'>" + text + "</content></paragraph>"),
                StandardCharsets.UTF_8);
        if (version.startsWith("8"))
            xml = xml.replaceFirst("(<templateId [^>]*?extension=\"[^\"]*)\\d\"", "$1" + "\\2\"");
        if (version.equals("9.0"))
            xml = xml.replaceFirst("(<ClinicalDocument.*?<code [^>]*?code=\")[^\"]*", "$1\\63.5");
        return xml.getBytes(StandardCharsets.UTF_8);
    }

    /** Texts of several parts, each with a letter of its own: lines, elements beside each other, and more paragraphs. */
    private static final String PARTS =
            "<paragraph%1$s><content>%2$sa<br/>%2$sb</content><content>%2$sc</content> %2$sd"
                    + "</paragraph><paragraph%1$s><content>%2$se</content></paragraph><list><item%1$s><caption>%2$sf<br/>%2$sg"
                    + "</caption><content>%2$sh<br/>%2$si</content><content>%2$sj</content></item></list>";

    /** The document with these parts as the text of every section that it has or its stylesheet names. */
    private static Marked inParts(byte[] cda, Set<String> named, Set<String> ids) throws Exception {
        Marked whole = marked(cda, named, Set.of());
        var factory = DocumentBuilderFactory.newInstance();
        factory.setNamespaceAware(true);
        var document = factory.newDocumentBuilder().parse(new ByteArrayInputStream(whole.cda()));
        var found = document.getElementsByTagNameNS(HL7, "section");
        int number = 10;
        for (int i = 0; i < found.getLength(); i++) {
            Element text = child((Element) found.item(i), "text");
            if (text == null) continue;
            StringBuilder parts = new StringBuilder(PARTS.formatted("", "Zq" + ++number + "-"));
            for (String id : ids) parts.append(PARTS.formatted(" ID='" + id + "'", "Zq" + number + "-" + id + "-"));
            var parsed = factory.newDocumentBuilder()
                    .parse(new ByteArrayInputStream(
                            ("<text xmlns='" + HL7 + "'>" + parts + "</text>").getBytes(StandardCharsets.UTF_8)));
            text.getParentNode().replaceChild(document.importNode(parsed.getDocumentElement(), true), text);
        }
        var out = new ByteArrayOutputStream();
        TransformerFactory.newInstance().newTransformer().transform(new DOMSource(document), new StreamResult(out));
        return new Marked(out.toByteArray(), whole.sections());
    }

    /** Whether a page with these letters leaves out a part of a paragraph or of an item that it shows. */
    private static boolean stops(String letters) {
        boolean paragraph = letters.contains("a") && !letters.contains("bcde");
        boolean item =
                letters.contains("h") && !letters.contains("hij") || letters.contains("f") && !letters.contains("fg");
        return paragraph || item;
    }

    /**
     * Where a page writes a part of a paragraph or of an item and leaves the rest out without a word, by the letters that
     * it shows: {@code ab} is the first element alone, {@code abce} all but the text beside the elements. A text without
     * any element beside it is not among them. The list is a known limit, and nothing may join it unseen.
     */
    @Test
    void onlyTheseTextsLoseAPart() throws Exception {
        var pages = new StrictPages(Path.of(System.getProperty("forge.cda.samples")), resource("strict-pages"));
        Set<String> seen = new TreeSet<>();
        Set<String> list = new TreeSet<>();
        Pattern part = Pattern.compile("Zq(\\d+)-(?:([A-Z]+)-)?([a-j])");
        for (var page : pages.pages) {
            var entry = StrictCatalogue.pinned().entry(page.entry());
            boolean one = seen.add(page.entry());
            Marked parts =
                    inParts(page.cda(), one ? named(entry, SECTION) : Set.of(), one ? named(entry, ID) : Set.of());
            var shown = new java.util.TreeMap<String, Set<String>>();
            var m = part.matcher(page(CdaStylesheets.renderStrict(parts.cda(), StrictEvidence.OPTIONS)
                            .html())
                    .text());
            while (m.find())
                shown.computeIfAbsent(
                                parts.sections().get(Integer.parseInt(m.group(1)) - 11)
                                        + (m.group(2) == null ? "" : ":" + m.group(2)),
                                k -> new TreeSet<>())
                        .add(m.group(3));
            shown.forEach((at, letters) -> {
                String all = String.join("", letters);
                if (stops(all)) list.add(page.entry() + "\t" + at + "\t" + all);
            });
        }
        String found = String.join("\n", list) + "\n";
        Files.writeString(Path.of("build/left-out.tsv"), found);
        assertEquals(Files.readString(resource("strict-lost-marks/left-out.tsv")), found);
    }

    /**
     * Every section of every stylesheet, by going through the stylesheets for the sections they name. The list holds where
     * the published page loses a raised number; ours loses it nowhere.
     */
    @Test
    void noPageLosesARaisedNumberOrALine() throws Exception {
        var pages = new StrictPages(Path.of(System.getProperty("forge.cda.samples")), resource("strict-pages"));
        Map<String, StrictPages.Page> first = new LinkedHashMap<>();
        for (var page : pages.pages) first.putIfAbsent(page.entry(), page);
        Map<String, Set<String>> lost = new java.util.TreeMap<>();
        List<String> failures = new ArrayList<>();
        Set<String> cut = new TreeSet<>();
        for (var page : pages.pages) {
            var entry = StrictCatalogue.pinned().entry(page.entry());
            boolean one = first.get(page.entry()) == page;
            Marked marked =
                    marked(page.cda(), one ? named(entry, SECTION) : Set.of(), one ? named(entry, ID) : Set.of());
            String strict;
            try {
                strict = text(CdaStylesheets.renderStrict(marked.cda(), StrictEvidence.OPTIONS)
                        .html());
            } catch (org.helex.forge.cda.CdaXmlException ex) {
                failures.add(page.name() + ": " + ex.getMessage());
                continue;
            }
            String published = StrictPages.published(marked.cda());
            // A page that takes the first text of an element stops before the mark.
            if (CUT.matcher(text(published)).find()) cut.add(page.name() + " published");
            if (CUT.matcher(strict).find()) failures.add(page.name() + ": stops before the mark");
            for (int i = 0; i < marked.sections().size(); i++) {
                String at = page.name() + " " + marked.sections().get(i);
                String run = "7310" + (i + 11) + "/Zq", lines = "Aq" + (i + 11) + "Bq" + (i + 11);
                String kept = "7310^" + (i + 11) + "/Zq";
                // Copied with its prefix, which no browser knows: the text gives way (HTML policy rule 1).
                boolean copied = page(published).select("ns|sup").eachText().contains(String.valueOf(i + 11));
                if (!copied && text(published).contains(run))
                    lost.computeIfAbsent(page.entry(), k -> new TreeSet<>())
                            .add(marked.sections().get(i));
                boolean shown = text(published).contains(run) || text(published).contains(kept);
                if (shown && !copied && !strict.contains(raised(i + 11)) && !strict.contains(kept))
                    failures.add(at + ": not shown");
                if (strict.contains(run)) failures.add(at + ": " + run);
                if (strict.contains(lines)) failures.add(at + ": " + lines);
            }
        }
        StringBuilder list = new StringBuilder();
        lost.forEach((entry, codes) ->
                list.append(entry).append('\t').append(String.join(" ", codes)).append('\n'));
        Files.writeString(Path.of("build/lost-marks.tsv"), list);
        Files.writeString(Path.of("build/cut.txt"), String.join("\n", cut));
        assertEquals(List.of(), failures.stream().limit(40).toList(), failures.size() + " failures");
        assertEquals(Files.readString(resource("strict-lost-marks/places.tsv")), list.toString());
    }

    /** Every element of a text that says something, with two deleted lines between two words at its start. */
    private static void deletedPart(Element element, int number) {
        for (Element said : said(element)) {
            var document = said.getOwnerDocument();
            Node first = said.getFirstChild();
            Element deleted = add(said, "content");
            deleted.setAttribute("revised", "delete");
            deleted.setTextContent("Zd" + number + "Zd");
            add(deleted, "br");
            deleted.appendChild(document.createTextNode("Zd" + number + "Zd"));
            said.insertBefore(document.createTextNode("Ee" + number + "Ee"), first);
            said.insertBefore(deleted, first);
            said.insertBefore(document.createTextNode("Jj" + number + "Jj "), first);
        }
    }

    /** Every element of a text that says something, with all of it deleted. */
    private static void deletedWhole(Element element, int number) {
        for (Element said : said(element)) {
            Element deleted = said.getLocalName().equals("content") ? said : add(said, "content");
            deleted.setAttribute("revised", "delete");
            add(said, "linkHtml").setAttribute("href", "https://Zd" + number + "Zd.example/");
            if (deleted != said) while (said.getFirstChild() != deleted) deleted.appendChild(said.getFirstChild());
            deleted.insertBefore(
                    said.getOwnerDocument().createTextNode("Zd" + number + "Zd "), deleted.getFirstChild());
        }
    }

    private static List<Element> said(Element element) {
        List<Element> found = new ArrayList<>();
        boolean said = false;
        for (Node n = element.getFirstChild(); n != null; n = n.getNextSibling())
            if (n instanceof Element e) found.addAll(said(e));
            else if (n.getNodeType() == Node.TEXT_NODE)
                said |= !n.getNodeValue().isBlank();
        if (said && !Set.of("sup", "sub", "br").contains(element.getLocalName())) found.add(element);
        return found;
    }

    /** Every section of every page: wherever the published page draws a deleted text, ours has the words, once. */
    @Test
    void noPageShowsADeletedText() throws Exception {
        var pages = new StrictPages(Path.of(System.getProperty("forge.cda.samples")), resource("strict-pages"));
        Set<String> seen = new java.util.HashSet<>();
        List<String> failures = new ArrayList<>();
        int drawn = 0;
        for (var page : pages.pages) {
            var entry = StrictCatalogue.pinned().entry(page.entry());
            boolean one = seen.add(page.entry());
            Set<String> named = one ? named(entry, SECTION) : Set.of(), ids = one ? named(entry, ID) : Set.of();
            for (boolean whole : new boolean[] {false, true}) {
                Marked marked = marked(
                        page.cda(),
                        named,
                        ids,
                        whole ? StrictLostMarksTest::deletedWhole : StrictLostMarksTest::deletedPart);
                String html;
                try {
                    html = CdaStylesheets.renderStrict(marked.cda(), StrictEvidence.OPTIONS)
                            .html();
                } catch (org.helex.forge.cda.CdaXmlException ex) {
                    failures.add(page.name() + " " + whole + ": " + ex.getMessage());
                    continue;
                }
                String strict = page(html).body().text();
                var drawnPage = page(StrictPages.published(marked.cda()));
                boolean prefixed = !drawnPage.select("ns|br").isEmpty();
                String published = drawnPage.body().text();
                if (html.matches("(?s).*Zd[0-9]+Zd.*")) failures.add(page.name() + " " + whole + ": shows it");
                if (published.matches("(?s).*Zd[0-9]+Zd.*") && !strict.contains(UNPROCESSED))
                    failures.add(page.name() + " " + whole + ": gone without a sign");
                if (whole) continue;
                for (int i = 0; i < marked.sections().size(); i++) {
                    int number = i + 11;
                    String at = page.name() + " " + marked.sections().get(i);
                    if (strict.matches("(?s).*Ee" + number + "Ee ?Jj.*")) failures.add(at + ": without a sign");
                    if (!published
                            .replace(" ", "")
                            .contains("Ee" + number + "EeZd" + number + "ZdZd" + number + "ZdJj" + number)) continue;
                    // A line break with its prefix, which no browser knows: the text gives way (HTML policy rule 1).
                    if (prefixed) continue;
                    drawn++;
                    // A page that lists the lines has the words for each.
                    String once = "Ee" + number + "Ee " + UNPROCESSED + " Jj" + number;
                    if (!strict.replace(UNPROCESSED + "; " + UNPROCESSED, UNPROCESSED)
                            .contains(once)) failures.add(at + ": not in its place");
                }
            }
        }
        Files.write(Path.of("build/deleted.txt"), failures);
        assertEquals(List.of(), failures.stream().limit(40).toList(), failures.size() + " failures");
        assertTrue(drawn > 300, drawn + " drawn");
    }

    /** The patient summary reads the name of an entry without one from the text that it refers to. */
    @Test
    void anEntryDoesNotReadADeletedText() throws Exception {
        var pages = new StrictPages(Path.of(System.getProperty("forge.cda.samples")), resource("strict-pages"));
        int read = 0;
        for (var page : pages.pages) {
            if (!page.name().contains("PatientSummary")) continue;
            var factory = DocumentBuilderFactory.newInstance();
            factory.setNamespaceAware(true);
            var document = factory.newDocumentBuilder().parse(new ByteArrayInputStream(page.cda()));
            Set<String> referred = new TreeSet<>();
            var references = document.getElementsByTagNameNS(HL7, "reference");
            for (int i = 0; i < references.getLength(); i++) {
                Element reference = (Element) references.item(i);
                referred.add(reference.getAttribute("value").replaceFirst("^#", ""));
                Element named = (Element) reference.getParentNode().getParentNode();
                named.removeAttribute("displayName");
            }
            var all = document.getElementsByTagNameNS(HL7, "*");
            List<String> texts = new ArrayList<>();
            for (int i = 0; i < all.getLength(); i++) {
                Element element = (Element) all.item(i);
                if (element.getAttribute("ID").isEmpty() || !referred.contains(element.getAttribute("ID"))) continue;
                String text = "Zd" + texts.size() + "Zd";
                element.setTextContent("");
                Element deleted = add(element, "content");
                deleted.setAttribute("revised", "delete");
                deleted.setTextContent(text);
                texts.add(text);
            }
            var out = new ByteArrayOutputStream();
            TransformerFactory.newInstance().newTransformer().transform(new DOMSource(document), new StreamResult(out));
            String published =
                    page(StrictPages.published(out.toByteArray())).body().text();
            var result = CdaStylesheets.renderStrict(out.toByteArray(), StrictEvidence.OPTIONS);
            int drawn = 0;
            for (String text : texts) {
                if (published.contains(text)) drawn++;
                assertTrue(!result.html().contains(text), page.name() + " " + text);
            }
            assertTrue(result.unprocessedParts() >= drawn, page.name() + " " + result.unprocessedParts() + " " + drawn);
            read += drawn;
        }
        assertTrue(read > 5, read + " read");
    }

    /**
     * The general page lists a line of the text only when no entry says it. The entries of the problem list have the dates of
     * its table, so without this the reader would not see that the texts beside them were withdrawn.
     */
    @Test
    void aDeletedTextBesideWhatTheEntriesSayHasTheWords() throws Exception {
        var pages = new StrictPages(Path.of(System.getProperty("forge.cda.samples")), resource("strict-pages"));
        int read = 0;
        for (var page : pages.pages) {
            if (!page.name().contains("PatientSummary")) continue;
            var cda = Jsoup.parse(
                    new String(page.cda(), StandardCharsets.UTF_8), "", org.jsoup.parser.Parser.xmlParser());
            cda.outputSettings().prettyPrint(false);
            int texts = 0;
            for (var cell : cda.select("td[ID^=dgn]")) {
                cell.html("<content revised=\"delete\">Zd" + texts++ + "Zd</content>");
            }
            if (texts == 0) continue;
            var result = CdaStylesheets.renderStrict(
                    cda.outerHtml().getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS);
            assertTrue(!result.html().contains("Zd"), page.name());
            assertEquals(texts, result.unprocessedParts(), page.name());
            read++;
        }
        assertTrue(read > 1, read + " read");
        // Where the page draws the text itself, it is not listed again.
        for (String section : List.of("REGIME", "STATE")) {
            byte[] cda = with(
                    "9.0/main.xsl",
                    section,
                    "<paragraph><content>ESIMENE <content revised='delete'>Zd</content></content></paragraph>");
            var result = CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS);
            assertEquals(1, result.unprocessedParts(), section);
            assertTrue(page(result.html()).body().text().contains("ESIMENE " + UNPROCESSED), section);
        }
    }

    /** Where a page copies the text, a browser draws a caption, a link and a picture in the line. */
    @ParameterizedTest
    @CsvSource(
            delimiter = '|',
            value = {
                "10<linkHtml href='https://a.example/'>5</linkHtml> mg | 10~5 mg",
                "10<renderMultiMedia referencedObject='x'/>5 mg | 10~5 mg",
                "10<renderMultiMedia referencedObject='x'><caption>7</caption></renderMultiMedia>5 mg | 10~7~5 mg",
                "10<footnote><caption>7</caption>5</footnote> mg | 10~7~5 mg"
            })
    void aCopiedTextKeepsItsNumbersApart(String text, String shown) throws Exception {
        for (String entry : List.of("6.0/epikriis.xsl", "8.0/ambulatoorne.xsl", "9.0/epikriis.xsl")) {
            byte[] cda = with(entry, "ANAM", "<paragraph><content>ALGUS " + text + " LÕPP</content></paragraph>");
            var page = page(
                    CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html());
            page.select("br").forEach(e -> e.replaceWith(new org.jsoup.nodes.TextNode("~")));
            String whole = page.body().text().replaceAll(" ?~ ?", "~");
            assertTrue(
                    whole.contains("ALGUS " + shown + " LÕPP"),
                    entry + " " + whole.substring(Math.max(0, whole.indexOf("ALGUS"))));
        }
    }
}
