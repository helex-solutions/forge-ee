package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Pattern;
import org.junit.jupiter.api.Test;
import org.w3c.dom.Element;
import org.w3c.dom.Node;

/**
 * A forge module that is neither a lab module nor listed by name may refuse a document and do nothing else, so the page stays the published
 * one. Its shape is held here, since a comparison of pages would show a change only in the documents it has.
 */
class StrictModuleTest {
    /**
     * Modules beside the lab ones that draw, each decided by or proposed to the product owner (PROVENANCE-AND-FIDELITY.md §
     * Forge-owned modules). By name, so that another one needs a decision of its own.
     */
    private static final java.util.Set<String> DRAWS = java.util.Set.of(
            "controls-passport-rows.xsl",
            "controls-tsk-t.xsl",
            "controls-tsk-t-8.0.xsl",
            "controls-tsk-colonoscopy.xsl",
            "controls-tsk-operations.xsl",
            "controls-tsk-units.xsl",
            "controls-causes.xsl",
            "controls-declaration.xsl",
            "controls-declaration-4.0.xsl",
            "controls-declaration-6.1.xsl",
            "controls-health-certificate.xsl",
            "controls-passport.xsl",
            "controls-remarks.xsl",
            "controls-resuscitation.xsl",
            "controls-withheld.xsl",
            "controls-main.xsl",
            "controls-main-7.0.xsl",
            "dental.xsl",
            "teeth.xsl",
            "vocabularies.xsl",
            "vocabularies-4.0.xsl");

    /** Modules that replace a faulty published template by its corrected later version, listed there too. */
    private static final java.util.Set<String> REPAIRS = java.util.Set.of("repair-tsk-6.1.xsl", "repair-tsk-pulse.xsl");

    /** Modules of functions or a parameter alone: they replace no template, and nothing calls them but the renderer's own places. */
    private static final java.util.Set<String> FUNCTIONS =
            java.util.Set.of("units.xsl", "status.xsl", "countries.xsl", "nonce.xsl");

    /**
     * Every module that chooses words of our own by the language of the document reads its code in one way, so that a page
     * has one language. The names of vocabularies.xsl follow the languages of the published page.
     */
    @Test
    void theLanguageOfTheDocumentIsReadInOneWay() throws Exception {
        int read = 0;
        try (var modules =
                Files.list(Path.of(StrictModuleTest.class.getResource("/").toURI())
                        .resolve("../../../../src/main/resources/org/helex/forge/cda/xsl/strict"))) {
            for (Path module :
                    modules.filter(m -> m.toString().endsWith(".xsl")).toList())
                for (String line : Files.readAllLines(module)) {
                    // The second is the text of the published page for a unit of alcohol.
                    if (!line.contains("languageCode/@code")
                            || line.contains("//urn:languageCode/@code='")
                            || module.endsWith("vocabularies.xsl")) continue;
                    read++;
                    assertTrue(line.contains("upper-case(normalize-space("), module.getFileName() + line);
                }
        }
        assertTrue(read > 8, read + "");
    }

    /** The words for a status have one table; what the renderer writes itself and what the policy says are the same. */
    @Test
    void theWordsForAStatusAreTheSameEverywhere() throws Exception {
        String table = new String(
                CdaStylesheets.class.getResourceAsStream("strict/status.xsl").readAllBytes(), StandardCharsets.UTF_8);
        String policy = Files.readString(
                Path.of(System.getProperty("forge.cda.reference")).resolveSibling("HTML-POLICY.md"));
        var row = Pattern.compile("'([^']+)': map\\{\\s*'ENG': '([^']+)',\\s*'RUS': '([^']+)'\\}")
                .matcher(table);
        int rows = 0;
        for (; row.find(); rows++) {
            assertTrue(
                    policy.contains("| `" + row.group(1) + "` | `" + row.group(2) + "` | `" + row.group(3) + "` |"),
                    row.group());
            if (row.group(1).equals(StrictParts.Words.EST.stopped)) {
                assertEquals(StrictParts.Words.ENG.stopped, row.group(2));
                assertEquals(StrictParts.Words.RUS.stopped, row.group(3));
            }
            if (row.group(1).equals(StrictParts.Words.EST.planned)) {
                assertEquals(StrictParts.Words.ENG.planned, row.group(2));
                assertEquals(StrictParts.Words.RUS.planned, row.group(3));
            }
        }
        assertEquals(table.split("'RUS':", -1).length - 1, rows);
        for (String word : List.of(StrictParts.Words.EST.stopped, StrictParts.Words.EST.planned))
            assertTrue(table.contains("'" + word + "': map{"), word);
    }

    /** The list of countries as the pages read it: every code and name of a country is that country, and none is two. */
    @Test
    void everyCodeAndNameOfACountryIsThatCountry() throws Exception {
        var module = CdaStylesheets.class.getResource("strict/countries.xsl");
        String check = "<xsl:stylesheet version='3.0' xmlns:xsl='http://www.w3.org/1999/XSL/Transform'"
                + " xmlns:fc='urn:forge-strict:countries'><xsl:import href='" + module + "'/>"
                + "<xsl:output method='text'/><xsl:template match='/'><xsl:for-each select='//code'>"
                + "<xsl:value-of select='string-join((@row, fc:signs(.)[starts-with(., \"land \")]), \"|\") || \"&#10;\"'/>"
                + "</xsl:for-each></xsl:template></xsl:stylesheet>";
        var all = new StringBuilder("<all>");
        var expected = new java.util.ArrayList<String>();
        var once = new java.util.HashSet<String>();
        int countries = 0;
        for (String line : new String(module.openStream().readAllBytes(), StandardCharsets.UTF_8).split("\n")) {
            var row = Pattern.compile("^ {4}([A-Z]{2})( [A-Z]{3} \\d{3}| \\+)( [A-Z]{2,3})?\\|(.*)$")
                    .matcher(line);
            if (!row.matches()) continue;
            // A row with + has other usual names for a country of the list.
            boolean more = row.group(2).equals(" +");
            if (more) assertTrue(once.contains(row.group(1)), line);
            else countries++;
            String codes = more ? "" : row.group(1) + row.group(2);
            if (row.group(3) != null) codes += row.group(3);
            for (String code : codes.trim().split(" ")) {
                if (code.isEmpty()) continue;
                assertTrue(once.add(code), line);
                all.append("<code row='")
                        .append(code)
                        .append("' code=' ")
                        .append(code.toLowerCase())
                        .append(" '/>");
                expected.add(code + "|land " + row.group(1));
            }
            for (String name : row.group(4).split("\\|")) {
                if (name.isEmpty()) continue;
                assertTrue(once.add(name.toLowerCase(java.util.Locale.ROOT)), line);
                String text = name.replace("'", "&apos;");
                all.append("<code row='").append(text).append("' displayName=' ");
                all.append(text.toUpperCase(java.util.Locale.ROOT)
                        .replace("&APOS;", "&apos;")
                        .replace("&AMP;", "&amp;"));
                all.append("'/>");
                expected.add(name.replace("&amp;", "&") + "|land " + row.group(1));
            }
        }
        assertEquals(250, countries);
        // Written in another way than in the list, or by an older or a longer name.
        for (String[] one : new String[][] {
            {"cote d'ivoire".replace("cote", "côte"), "CI"},
            {"\u041a\u043e\u0442-\u0434'\u0418\u0432\u0443\u0430\u0440", "CI"},
            {"\u0422\u0435\u0440\u043a\u0441 \u0438 \u041a\u0430\u0439\u043a\u043e\u0441", "TC"},
            {"Turks and Caicos Islands", "TC"},
            {"Saint Lucia", "LC"},
            {"Suurbritannia", "GB"},
            {"Turkey", "TR"},
            {"Swaziland", "SZ"},
            {"Macedonia", "MK"},
            {"Madalmaad", "NL"},
            {"Czech Republic", "CZ"},
            {"USA", "US"},
            {"United States", "US"}
        }) {
            all.append("<code row='")
                    .append(one[1])
                    .append("' displayName=\"")
                    .append(one[0])
                    .append("\"/>");
            expected.add(one[1] + "|land " + one[1]);
        }
        // Names of more than one country say none.
        for (String name : List.of(
                "Kongo",
                "Congo",
                "Korea",
                "Virgin Islands",
                "Saint Martin",
                "St. Martin",
                "Saint-Martin",
                "Сен-Мартен")) {
            all.append("<code row='")
                    .append(name)
                    .append("' displayName='")
                    .append(name)
                    .append("'/>");
            expected.add(name);
        }
        var said = new java.io.StringWriter();
        new net.sf.saxon.TransformerFactoryImpl()
                .newTransformer(new javax.xml.transform.stream.StreamSource(new java.io.StringReader(check)))
                .transform(
                        new javax.xml.transform.stream.StreamSource(new java.io.StringReader(all + "</all>")),
                        new javax.xml.transform.stream.StreamResult(said));
        assertEquals(expected, said.toString().lines().toList());
        for (String code :
                List.of("GB|land GB", "826|land GB", "UK|land GB", "EL|land GR", "XKX|land XK", "MF|land MF"))
            assertTrue(expected.contains(code), code);
    }

    private static final Pattern MATCH = Pattern.compile("/|/(?:[a-z0-9]+:)?ClinicalDocument");
    private static final Pattern REFUSAL =
            Pattern.compile("error\\(QName\\('urn:forge-strict', 'forge:UNSAFE_FIDELITY'\\), '[^']+'\\)");

    private static final String NONCE = "forge-strict-nonce";

    private static String check(String templates) {
        return "<xsl:stylesheet version='3.0' xmlns:xsl='http://www.w3.org/1999/XSL/Transform'"
                + " xmlns:urn='urn:hl7-org:v3' xmlns:forge='urn:forge-strict'>" + templates + "</xsl:stylesheet>";
    }

    private static final String REFUSE = "<xsl:sequence select=\"error(QName('urn:forge-strict',"
            + " 'forge:UNSAFE_FIDELITY'), 'a disease without a name')\"/>";
    private static final String IF = "<xsl:if test='//urn:methodCode[not(@displayName)]'>" + REFUSE + "</xsl:if>";
    private static final String OPEN = "<xsl:template match='/urn:ClinicalDocument'>";
    private static final String CLOSE = "<xsl:apply-imports/></xsl:template>";

    @Test
    void everyModuleThatIsNotALabModuleOnlyChecks() throws Exception {
        Path strict = Path.of(CdaStylesheets.class
                        .getResource(StrictCatalogue.RESOURCE)
                        .toURI())
                .getParent();
        int seen = 0;
        try (var files = Files.list(strict)) {
            for (Path file : files.filter(f -> f.toString().endsWith(".xsl")).toList()) {
                seen++;
                String name = file.getFileName().toString();
                if (name.startsWith("labs") || DRAWS.contains(name) || REPAIRS.contains(name)) continue;
                if (FUNCTIONS.contains(name)) {
                    onlyFunctions(file);
                    continue;
                }
                assertEquals(
                        List.of(),
                        problems(Files.readAllBytes(file)),
                        file.getFileName().toString());
            }
        }
        assertTrue(seen >= 2, "the lab modules at least");
    }

    private static void onlyFunctions(Path file) throws Exception {
        var module = org.jsoup.Jsoup.parse(Files.readString(file), "", org.jsoup.parser.Parser.xmlParser());
        for (var e : module.firstElementChild().children())
            assertTrue(
                    e.normalName().matches("xsl:(function|variable|param)") || e.is("[href=status.xsl]"),
                    file + " " + e.normalName());
        // A small copy of the document that a function reads itself is no element of a page.
        for (var e : module.getAllElements())
            if (e != module
                    && !e.normalName().startsWith("xsl:")
                    && !e.parents().is("[xmlns=urn:hl7-org:v3]")
                    && !e.attr("xmlns").equals("urn:hl7-org:v3"))
                throw new AssertionError(file + " writes " + e.normalName());
        for (var e : module.select("xsl|element, xsl|attribute, xsl|copy, xsl|copy-of, xsl|result-document"))
            throw new AssertionError(file + " writes with " + e.normalName());
    }

    /**
     * A name above is not enough: the module must be described, with its decision or proposal, where a reviewer looks for it. Nor is
     * a description: name, description and module come together, so that the policy tells of nothing that is not here.
     */
    @Test
    void theModulesExemptedByNameAreTheOnesDescribed() throws Exception {
        String described = Files.readString(
                Path.of(System.getProperty("forge.cda.reference")).resolveSibling("PROVENANCE-AND-FIDELITY.md"));
        var modules = new java.util.TreeSet<String>();
        var match = Pattern.compile("(?m)^ +- `strict/([^`]+)` \\((?:decided|proposed) \\d{4}-\\d\\d-\\d\\d\\)")
                .matcher(described);
        while (match.find()) modules.add(match.group(1));
        var exempted = new java.util.TreeSet<>(DRAWS);
        exempted.addAll(REPAIRS);
        assertEquals(exempted, modules);
        for (String name : modules)
            assertTrue(CdaStylesheets.class.getResource("/org/helex/forge/cda/xsl/strict/" + name) != null, name);
    }

    @Test
    void aModuleThatRefusesAndHandsOverOnlyChecks() throws Exception {
        assertEquals(List.of(), problems(check(OPEN + IF + IF + CLOSE)));
    }

    @Test
    void aModuleThatCouldChangeThePageIsNotACheck() throws Exception {
        for (String templates : new String[] {
            "",
            OPEN + IF + "</xsl:template>",
            OPEN + CLOSE,
            OPEN + IF + "<p>x</p>" + CLOSE,
            OPEN + IF + "text" + CLOSE,
            OPEN + IF + "<xsl:value-of select='.'/>" + CLOSE,
            OPEN + IF + "<xsl:apply-templates/>" + CLOSE,
            OPEN + IF + "<xsl:apply-imports/>" + CLOSE,
            OPEN + IF + "<xsl:apply-imports><xsl:with-param name='a' select='1'/></xsl:apply-imports></xsl:template>",
            OPEN + "<xsl:if test='true()'>" + REFUSE + "<p/></xsl:if>" + CLOSE,
            OPEN + "<xsl:if test='true()'><xsl:sequence select=\"'text'\"/></xsl:if>" + CLOSE,
            OPEN + "<xsl:if test='true()'><xsl:sequence select=\"error(), 'x'\"/></xsl:if>" + CLOSE,
            "<xsl:template match='urn:value'>" + IF + CLOSE,
            "<xsl:template match='/' mode='m'>" + IF + CLOSE,
            "<xsl:template match='/' priority='9'>" + IF + CLOSE,
            "<xsl:template name='Nimi'>" + IF + CLOSE,
            "<xsl:output method='text'/>" + OPEN + IF + CLOSE,
            "<xsl:strip-space elements='*'/>" + OPEN + IF + CLOSE,
            "<xsl:variable name='x' select='1'/>" + OPEN + IF + CLOSE,
            "<xsl:import href='labs.xsl'/>" + OPEN + IF + CLOSE
        }) assertTrue(!problems(check(templates)).isEmpty(), templates);
    }

    private static final String PARAM = "<xsl:param name='forge-strict-nonce'/>";
    private static final String PLACE = "<span data-forge-strict='{$forge-strict-nonce}:part'/>";

    /** HTML policy rule 20: beside refusing, a checking module may put the unprocessable words in place of a node. */
    @Test
    void aModuleThatPutsTheWordsInPlaceOfANodeOnlyChecks() throws Exception {
        for (String templates : new String[] {
            PARAM + "<xsl:template match='urn:value[not(@value)]'>" + PLACE + "</xsl:template>",
            PARAM + "<xsl:template match='urn:value' mode='m' priority='2'><xsl:choose><xsl:when test='@value'>" + PLACE
                    + "</xsl:when><xsl:when test='@code'>" + REFUSE
                    + "</xsl:when><xsl:otherwise><xsl:apply-imports/></xsl:otherwise></xsl:choose></xsl:template>",
            PARAM + OPEN + IF + CLOSE + "<xsl:template match='urn:value[1]'>" + PLACE + "</xsl:template>"
        }) assertEquals(List.of(), problems(check(templates)), templates);
        for (String templates : new String[] {
            PARAM,
            "<xsl:param name='other'/>" + OPEN + IF + CLOSE,
            "<xsl:param name='forge-strict-nonce' select='1'/>" + OPEN + IF + CLOSE,
            PARAM + "<xsl:template name='Nimi'>" + PLACE + "</xsl:template>",
            PARAM + "<xsl:template match='urn:value'>" + PLACE + "x</xsl:template>",
            PARAM + "<xsl:template match='urn:value'>" + PLACE + PLACE + "</xsl:template>",
            PARAM + "<xsl:template match='urn:value'><td>" + PLACE + "</td></xsl:template>",
            PARAM + "<xsl:template match='urn:value'>" + PLACE.replace("/>", ">x</span>") + "</xsl:template>",
            PARAM + "<xsl:template match='urn:value'>" + PLACE.replace("part", "R1") + "</xsl:template>",
            PARAM + "<xsl:template match='urn:value'>" + PLACE.replace("/>", " class='x'/>") + "</xsl:template>",
            PARAM + "<xsl:template match='urn:value'><xsl:choose><xsl:when test='@value'>" + PLACE
                    + "</xsl:when></xsl:choose></xsl:template>",
            PARAM + "<xsl:template match='urn:value'><xsl:choose><xsl:when test='@value'>" + PLACE
                    + "</xsl:when><xsl:otherwise/></xsl:choose></xsl:template>",
            PARAM + "<xsl:template match='urn:value'><xsl:choose><xsl:when test='@value'/>"
                    + "<xsl:otherwise><xsl:apply-imports/></xsl:otherwise></xsl:choose></xsl:template>"
        }) assertTrue(!problems(check(templates)).isEmpty(), templates);
    }

    /** What the published stylesheet gives alone, it gives below a checking module; a document it refuses stops. */
    @Test
    void theHandOverLeavesThePageAsItWas() throws Exception {
        String published = check("<xsl:template match='/'><html><xsl:apply-templates/></html></xsl:template>"
                + "<xsl:template match='urn:ClinicalDocument'><p><xsl:value-of select='.'/></p></xsl:template>");
        String good = "<ClinicalDocument xmlns='urn:hl7-org:v3'><methodCode displayName='a'/>x</ClinicalDocument>";
        assertEquals(transform(published, null, good), transform(published, check(OPEN + IF + CLOSE), good));
        String bad = good.replace(" displayName='a'", "");
        var refused = org.junit.jupiter.api.Assertions.assertThrows(
                net.sf.saxon.trans.XPathException.class, () -> transform(published, check(OPEN + IF + CLOSE), bad));
        assertEquals(StrictRender.REFUSAL_CODE, refused.getErrorCodeQName().getLocalPart());
        assertEquals(
                StrictRender.REFUSAL_NAMESPACE,
                refused.getErrorCodeQName().getURI().toString());
    }

    private static String transform(String published, String module, String document) throws Exception {
        var factory = new net.sf.saxon.TransformerFactoryImpl();
        factory.setURIResolver((href, base) -> source(href, href.equals("module") ? module : published));
        String wrapper = "<xsl:stylesheet version='3.0' xmlns:xsl='http://www.w3.org/1999/XSL/Transform'>"
                + "<xsl:import href='published'/>" + (module == null ? "" : "<xsl:include href='module'/>")
                + "</xsl:stylesheet>";
        var transformer = factory.newTransformer(source("wrapper", wrapper));
        transformer.setErrorListener(new javax.xml.transform.ErrorListener() {
            @Override
            public void warning(javax.xml.transform.TransformerException ex) {}

            @Override
            public void error(javax.xml.transform.TransformerException ex) {}

            @Override
            public void fatalError(javax.xml.transform.TransformerException ex) {}
        });
        var out = new java.io.StringWriter();
        transformer.transform(source("document", document), new javax.xml.transform.stream.StreamResult(out));
        return out.toString();
    }

    private static javax.xml.transform.Source source(String name, String xml) {
        return new javax.xml.transform.stream.StreamSource(new java.io.StringReader(xml), "test:/" + name);
    }

    private static List<String> problems(String module) throws Exception {
        return problems(module.getBytes(StandardCharsets.UTF_8));
    }

    private static List<String> problems(byte[] module) throws Exception {
        var factory = javax.xml.parsers.DocumentBuilderFactory.newInstance();
        factory.setNamespaceAware(true);
        Element root = factory.newDocumentBuilder()
                .parse(new java.io.ByteArrayInputStream(module))
                .getDocumentElement();
        List<String> out = new ArrayList<>();
        List<Element> templates = children(root, out);
        templates.removeIf(e -> is(e, "param")
                && e.getAttributes().getLength() == 1
                && e.getAttribute("name").equals(NONCE)
                && !e.hasChildNodes());
        if (templates.isEmpty()) out.add("no template");
        for (Element template : templates) {
            if (marks(template)) continue;
            if (!is(template, "template")
                    || template.getAttributes().getLength() != 1
                    || !MATCH.matcher(template.getAttribute("match")).matches()) {
                out.add("not a template that matches the document alone: " + template.getNodeName());
                continue;
            }
            List<Element> steps = children(template, out);
            int last = steps.size() - 1;
            if (last < 1) out.add("a template that does not refuse and hand over");
            for (int i = 0; i <= last; i++) {
                Element step = steps.get(i);
                if (i == last) {
                    if (!is(step, "apply-imports") || step.hasChildNodes()) out.add("does not end in apply-imports");
                } else {
                    List<Element> then = children(step, out);
                    if (!is(step, "if")
                            || then.size() != 1
                            || !is(then.get(0), "sequence")
                            || then.get(0).hasChildNodes()
                            || !REFUSAL.matcher(then.get(0).getAttribute("select"))
                                    .matches()) out.add("a step that is not a refusal: " + step.getNodeName());
                }
            }
        }
        return out;
    }

    /** Whether a template puts the words in place of what it matches, always or under conditions, and no more. */
    private static boolean marks(Element template) {
        if (!is(template, "template") || !template.hasAttribute("match") || template.hasAttribute("name")) return false;
        for (int i = 0; i < template.getAttributes().getLength(); i++)
            if (!List.of("match", "mode", "priority")
                    .contains(template.getAttributes().item(i).getNodeName())) return false;
        Element only = only(template);
        if (only == null || isPlace(only)) return only != null;
        if (!is(only, "choose")) return false;
        List<String> text = new ArrayList<>();
        List<Element> ways = children(only, text);
        int last = ways.size() - 1;
        if (last < 1 || !text.isEmpty() || !is(ways.get(last), "otherwise")) return false;
        Element handsOver = only(ways.get(last));
        if (handsOver == null || !is(handsOver, "apply-imports") || handsOver.hasChildNodes()) return false;
        for (Element way : ways.subList(0, last)) {
            Element then = only(way);
            if (!is(way, "when") || then == null || !isPlace(then) && !refuses(then)) return false;
        }
        return true;
    }

    private static boolean isPlace(Element element) {
        return element.getNamespaceURI() == null
                && element.getLocalName().equals("span")
                && element.getAttributes().getLength() == 1
                && element.getAttribute("data-forge-strict").equals("{$" + NONCE + "}:part")
                && !element.hasChildNodes();
    }

    private static boolean refuses(Element element) {
        return is(element, "sequence")
                && !element.hasChildNodes()
                && REFUSAL.matcher(element.getAttribute("select")).matches();
    }

    /** The one element in this one, or null when there are several, none, or text. */
    private static Element only(Element parent) {
        List<String> text = new ArrayList<>();
        List<Element> all = children(parent, text);
        return all.size() == 1 && text.isEmpty() ? all.get(0) : null;
    }

    private static boolean is(Element element, String name) {
        return StrictInstrumenter.XSL.equals(element.getNamespaceURI()) && name.equals(element.getLocalName());
    }

    private static List<Element> children(Element parent, List<String> problems) {
        List<Element> elements = new ArrayList<>();
        for (Node n = parent.getFirstChild(); n != null; n = n.getNextSibling()) {
            if (n instanceof Element e) elements.add(e);
            else if (n.getNodeType() != Node.COMMENT_NODE && !n.getTextContent().isBlank())
                problems.add("text: " + n.getTextContent().strip());
        }
        return elements;
    }
}
