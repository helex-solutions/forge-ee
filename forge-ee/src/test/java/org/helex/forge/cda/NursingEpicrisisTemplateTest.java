package org.helex.forge.cda;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.IOException;
import java.io.InputStream;
import javax.xml.XMLConstants;
import javax.xml.parsers.DocumentBuilderFactory;
import org.junit.jupiter.api.Test;
import org.w3c.dom.Element;
import org.w3c.dom.Node;

/**
 * Document type 94, the home and independent inpatient nursing epicrisis, against the national health IT centre's
 * sample of template version 2 (collection 8.2), vendored (contact data replaced) under {@code samples/nursing/} (provenance in
 * forge-ee/README.md).
 */
class NursingEpicrisisTemplateTest {

    private static final String V3 = "urn:hl7-org:v3";

    @Test
    void theSampleDeclaresVersionTwo() throws Exception {
        Element document = parse("samples/nursing/CDA_Kodu-ja_iseseisva_statsionaarse_oenduse_epikriis.xml");

        Element templateId = child(document, "templateId");
        assertThat(templateId.getAttribute("root")).isEqualTo(CdaTemplate.TEMPLATE_FAMILY);
        assertThat(templateId.getAttribute("extension")).isEqualTo("1.3.6.1.4.1.28284.6.1.1.312.2");
        assertThat(CdaTemplate.forTemplateId(templateId.getAttribute("extension")))
                .contains(CdaTemplate.NURSING_EPICRISIS_V2);

        Element code = child(document, "code");
        assertThat(code.getAttribute("code")).isEqualTo("94");
        assertThat(code.getAttribute("codeSystem"))
                .isEqualTo(CdaTemplate.NURSING_EPICRISIS_V2.documentTypeCodeSystem());
        assertThat(child(document, "title").getTextContent()).isEqualTo(CdaTemplate.NURSING_EPICRISIS_V2.title());

        // The case type is the document's (HH or ISNC, OE.EP.10), from the case type list the template fixes.
        Element caseType = child(child(child(document, "componentOf"), "encompassingEncounter"), "code");
        assertThat(caseType.getAttribute("codeSystem"))
                .isEqualTo(CdaTemplate.NURSING_EPICRISIS_V2.caseTypeCodeSystem());
        assertThat(caseType.getAttribute("code")).isIn("HH", "ISNC");
        assertThat(CdaTemplate.NURSING_EPICRISIS_V2.caseTypeCode()).isNull();
    }

    @Test
    void typeNinetyFourIsSentAtVersionTwoAndVersionOneIsReadOnly() {
        assertThat(CdaTemplate.forDocumentType("94")).contains(CdaTemplate.NURSING_EPICRISIS_V2);
        assertThat(CdaTemplate.NURSING_EPICRISIS_V2.sendable()).isTrue();
        assertThat(CdaTemplate.forTemplateId("1.3.6.1.4.1.28284.6.1.1.312.1")).isEmpty();
        assertThat(CdaTemplate.readableTemplateId("1.3.6.1.4.1.28284.6.1.1.312.1"))
                .contains(CdaTemplate.NURSING_EPICRISIS_V1);
        assertThat(CdaTemplate.NURSING_EPICRISIS_V1.sendable()).isFalse();
        // The bare root is not a template id.
        assertThat(CdaTemplate.forTemplateId("1.3.6.1.4.1.28284.6.1.1.312")).isEmpty();
    }

    private static Element parse(String resource) throws Exception {
        DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
        factory.setNamespaceAware(true);
        factory.setFeature(XMLConstants.FEATURE_SECURE_PROCESSING, true);
        factory.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
        factory.setExpandEntityReferences(false);
        try (InputStream in = NursingEpicrisisTemplateTest.class.getResourceAsStream(resource)) {
            if (in == null) {
                throw new IOException("missing test resource " + resource);
            }
            return factory.newDocumentBuilder().parse(in).getDocumentElement();
        }
    }

    private static Element child(Element parent, String name) {
        if (parent == null) {
            return null;
        }
        for (Node n = parent.getFirstChild(); n != null; n = n.getNextSibling()) {
            if (n instanceof Element e && V3.equals(e.getNamespaceURI()) && name.equals(e.getLocalName())) {
                return e;
            }
        }
        return null;
    }
}
