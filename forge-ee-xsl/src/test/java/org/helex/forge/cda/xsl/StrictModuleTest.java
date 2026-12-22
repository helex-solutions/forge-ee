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
     * Modules beside the lab ones that draw, each by a decision of the product owner (PROVENANCE-AND-FIDELITY.md §
     * Forge-owned modules). By name, so that another one needs a decision of its own.
     */
    private static final java.util.Set<String> DRAWS = java.util.Set.of(
            "controls-tsk-t.xsl", "controls-tsk-t-8.0.xsl", "controls-tsk-colonoscopy.xsl", "controls-tsk-units.xsl");

    /** Modules that replace a faulty published template by its corrected later version, listed there too. */
    private static final java.util.Set<String> REPAIRS = java.util.Set.of("repair-tsk-6.1.xsl", "repair-tsk-pulse.xsl");

    private static final Pattern MATCH = Pattern.compile("/|/(?:[a-z0-9]+:)?ClinicalDocument");
    private static final Pattern REFUSAL =
            Pattern.compile("error\\(QName\\('urn:forge-strict', 'forge:UNSAFE_FIDELITY'\\), '[^']+'\\)");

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
                assertEquals(
                        List.of(),
                        problems(Files.readAllBytes(file)),
                        file.getFileName().toString());
            }
        }
        assertTrue(seen >= 2, "the lab modules at least");
    }

    /**
     * A name above is not enough: the module must be described, with its decision, where a reviewer looks for it. Nor is
     * a description: name, description and module come together, so that the policy tells of nothing that is not here.
     */
    @Test
    void theModulesExemptedByNameAreTheOnesDescribed() throws Exception {
        String described = Files.readString(
                Path.of(System.getProperty("forge.cda.reference")).resolveSibling("PROVENANCE-AND-FIDELITY.md"));
        var modules = new java.util.TreeSet<String>();
        var match = Pattern.compile("(?m)^ +- `strict/([^`]+)` \\(decided \\d{4}-\\d\\d-\\d\\d\\)")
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
        if (templates.isEmpty()) out.add("no template");
        for (Element template : templates) {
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
