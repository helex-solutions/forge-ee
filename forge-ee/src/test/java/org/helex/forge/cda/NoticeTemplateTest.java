package org.helex.forge.cda;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.util.stream.Stream;
import javax.xml.XMLConstants;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.parsers.ParserConfigurationException;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.Arguments;
import org.junit.jupiter.params.provider.MethodSource;
import org.w3c.dom.Element;
import org.w3c.dom.Node;
import org.xml.sax.SAXException;

/**
 * The national notice templates (IXE.28) against the national health IT centre's sample document of each format,
 * vendored (contact data replaced) under {@code samples/notice/} (provenance in forge-ee/README.md): the template a sample declares,
 * its document type code, the version of the document type list and the title.
 */
class NoticeTemplateTest {

    private static final String V3 = "urn:hl7-org:v3";

    static Stream<Arguments> samples() {
        return Stream.of(
                Arguments.of("CDA_NAKIS_Nakkushaige_teatis.xml", CdaTemplate.NOTICE_COMMUNICABLE_DISEASE_V3),
                Arguments.of(
                        "CDA_NAKIS_Nakkushaige_kahtluse_teatis.xml",
                        CdaTemplate.NOTICE_SUSPECTED_COMMUNICABLE_DISEASE_V3),
                Arguments.of("CDA_Immuniseerimise_teatis.xml", CdaTemplate.NOTICE_IMMUNISATION_V1),
                Arguments.of("CDA_Surmateatis.xml", CdaTemplate.NOTICE_DEATH_V1),
                Arguments.of("CDA_Surma_pohjuse_teatis.xml", CdaTemplate.NOTICE_CAUSE_OF_DEATH_V1),
                Arguments.of("CDA_Perinataalsurma_pohjuse_teatis.xml", CdaTemplate.NOTICE_PERINATAL_CAUSE_OF_DEATH_V1));
    }

    @ParameterizedTest(name = "{0}")
    @MethodSource("samples")
    void declaresItsTemplateAndDocumentType(String sample, CdaTemplate template) {
        Element document = read(sample);

        Element id = child(document, "templateId");
        assertThat(id.getAttribute("root")).isEqualTo(CdaTemplate.TEMPLATE_FAMILY);
        assertThat(CdaTemplate.forTemplateId(id.getAttribute("extension"))).contains(template);
        Element code = child(document, "code");
        assertThat(code.getAttribute("code")).isEqualTo(template.documentTypeCode());
        assertThat(code.getAttribute("codeSystem")).isEqualTo(template.documentTypeCodeSystem());
        assertThat(child(document, "title").getTextContent().trim()).isEqualTo(template.title());
        assertThat(template.sendable()).isTrue();
        assertThat(CdaTemplate.forDocumentType(template.documentTypeCode())).contains(template);
    }

    @Test
    void templateIdsAreTheFormatOids() {
        assertThat(CdaTemplate.NOTICE_COMMUNICABLE_DISEASE_V3.templateId()).isEqualTo("1.3.6.1.4.1.28284.6.1.1.180.3");
        assertThat(CdaTemplate.NOTICE_SUSPECTED_COMMUNICABLE_DISEASE_V3.templateId())
                .isEqualTo("1.3.6.1.4.1.28284.6.1.1.181.3");
        assertThat(CdaTemplate.NOTICE_IMMUNISATION_V1.templateId()).isEqualTo("1.3.6.1.4.1.28284.6.1.1.283.1");
        assertThat(CdaTemplate.NOTICE_DEATH_V1.templateId()).isEqualTo("1.3.6.1.4.1.28284.6.1.1.301.1");
        assertThat(CdaTemplate.NOTICE_CAUSE_OF_DEATH_V1.templateId()).isEqualTo("1.3.6.1.4.1.28284.6.1.1.303.1");
        assertThat(CdaTemplate.NOTICE_PERINATAL_CAUSE_OF_DEATH_V1.templateId())
                .isEqualTo("1.3.6.1.4.1.28284.6.1.1.302.1");
    }

    @Test
    void theNoticesAreKnownAndNotReadableInEarlierVersions() {
        assertThat(CdaTemplate.KNOWN).containsAll(CdaTemplate.NOTICES);
        assertThat(CdaTemplate.NOTICES).hasSize(6).doesNotHaveDuplicates();
        assertThat(CdaTemplate.readableTemplateId("1.3.6.1.4.1.28284.6.1.1.180.2"))
                .isEmpty();
        assertThat(CdaTemplate.readableTemplateId("1.3.6.1.4.1.28284.6.1.1.180.3"))
                .contains(CdaTemplate.NOTICE_COMMUNICABLE_DISEASE_V3);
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

    private static Element read(String sample) {
        String resource = "samples/notice/" + sample;
        try (InputStream in = NoticeTemplateTest.class.getResourceAsStream(resource)) {
            if (in == null) {
                throw new IllegalStateException("missing sample " + resource);
            }
            DocumentBuilderFactory f = DocumentBuilderFactory.newInstance();
            f.setNamespaceAware(true);
            f.setFeature(XMLConstants.FEATURE_SECURE_PROCESSING, true);
            f.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
            return f.newDocumentBuilder().parse(in).getDocumentElement();
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        } catch (ParserConfigurationException | SAXException e) {
            throw new IllegalStateException(e);
        }
    }
}
