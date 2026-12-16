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
 * The referral (document type 63.x) and referral answer (type 64) templates against the national health IT centre's
 * published sample document of each format's current version, vendored (contact data replaced) under {@code samples/referral/}
 * (provenance in forge-ee/README.md): the template a sample declares, its document type code, the version of the
 * document type list and the title.
 */
class ReferralTemplateTest {

    private static final String V3 = "urn:hl7-org:v3";

    static Stream<Arguments> samples() {
        return Stream.of(
                Arguments.of("Saatekiri_haiglaravile.xml", CdaTemplate.REFERRAL_INPATIENT_V4),
                Arguments.of("Saatekiri_ambulatoorsele_vastuvotule.xml", CdaTemplate.REFERRAL_OUTPATIENT_V5),
                Arguments.of("Saatekiri_oendusabiteenusele.xml", CdaTemplate.REFERRAL_NURSING_V4),
                Arguments.of("saatekiri_uuringule.xml", CdaTemplate.REFERRAL_EXAMINATION_V3),
                Arguments.of("Saatekiri_e-konsultatsioonile.xml", CdaTemplate.REFERRAL_E_CONSULTATION_V6),
                Arguments.of("Vastus_saatekirjale.xml", CdaTemplate.REFERRAL_ANSWER_V10));
    }

    /** The analysis and procedure samples declare the examination referral's template id (…63.5.3). */
    static Stream<Arguments> samplesWithTheExaminationTemplateId() {
        return Stream.of(
                Arguments.of("saatekiri_analuusile.xml", CdaTemplate.REFERRAL_ANALYSIS_V3),
                Arguments.of("saatekiri_protseduurile.xml", CdaTemplate.REFERRAL_PROCEDURE_V3));
    }

    @ParameterizedTest(name = "{0}")
    @MethodSource("samples")
    void declaresItsTemplateVersion(String sample, CdaTemplate template) {
        Element document = read(sample);

        assertThat(CdaTemplate.forTemplateId(templateId(document))).contains(template);
        assertDocumentType(document, template);
    }

    @ParameterizedTest(name = "{0}")
    @MethodSource("samplesWithTheExaminationTemplateId")
    void carriesItsDocumentType(String sample, CdaTemplate template) {
        Element document = read(sample);

        assertThat(templateId(document)).isEqualTo(CdaTemplate.REFERRAL_EXAMINATION_V3.templateId());
        assertDocumentType(document, template);
    }

    /** The previous template versions (readable only), each against the published sample of that version. */
    static Stream<Arguments> readableSamples() {
        return Stream.of(
                Arguments.of("EPICRISIS_INPATIENT_V9.xml", CdaTemplate.EPICRISIS_INPATIENT_V9),
                Arguments.of("EPICRISIS_INPATIENT_V8.xml", CdaTemplate.EPICRISIS_INPATIENT_V8),
                Arguments.of("EPICRISIS_OUTPATIENT_V10.xml", CdaTemplate.EPICRISIS_OUTPATIENT_V10),
                Arguments.of("EPICRISIS_OUTPATIENT_V9.xml", CdaTemplate.EPICRISIS_OUTPATIENT_V9),
                Arguments.of("EPICRISIS_DAY_CARE_V5.xml", CdaTemplate.EPICRISIS_DAY_CARE_V5),
                Arguments.of("EPICRISIS_DAY_CARE_V4.xml", CdaTemplate.EPICRISIS_DAY_CARE_V4),
                Arguments.of("NURSING_EPICRISIS_V1.xml", CdaTemplate.NURSING_EPICRISIS_V1),
                Arguments.of("REFERRAL_INPATIENT_V3.xml", CdaTemplate.REFERRAL_INPATIENT_V3),
                Arguments.of("REFERRAL_INPATIENT_V2.xml", CdaTemplate.REFERRAL_INPATIENT_V2),
                Arguments.of("REFERRAL_OUTPATIENT_V4.xml", CdaTemplate.REFERRAL_OUTPATIENT_V4),
                Arguments.of("REFERRAL_OUTPATIENT_V3.xml", CdaTemplate.REFERRAL_OUTPATIENT_V3),
                Arguments.of("REFERRAL_NURSING_V3.xml", CdaTemplate.REFERRAL_NURSING_V3),
                Arguments.of("REFERRAL_NURSING_V2.xml", CdaTemplate.REFERRAL_NURSING_V2),
                Arguments.of("REFERRAL_EXAMINATION_V2.xml", CdaTemplate.REFERRAL_EXAMINATION_V2),
                Arguments.of("REFERRAL_EXAMINATION_V1.xml", CdaTemplate.REFERRAL_EXAMINATION_V1),
                Arguments.of("REFERRAL_ANALYSIS_V2.xml", CdaTemplate.REFERRAL_ANALYSIS_V2),
                Arguments.of("REFERRAL_ANALYSIS_V1.xml", CdaTemplate.REFERRAL_ANALYSIS_V1),
                Arguments.of("REFERRAL_PROCEDURE_V2.xml", CdaTemplate.REFERRAL_PROCEDURE_V2),
                Arguments.of("REFERRAL_PROCEDURE_V1.xml", CdaTemplate.REFERRAL_PROCEDURE_V1),
                Arguments.of("REFERRAL_E_CONSULTATION_V5.xml", CdaTemplate.REFERRAL_E_CONSULTATION_V5),
                Arguments.of("REFERRAL_E_CONSULTATION_V4.xml", CdaTemplate.REFERRAL_E_CONSULTATION_V4),
                Arguments.of("REFERRAL_ANSWER_V9.xml", CdaTemplate.REFERRAL_ANSWER_V9),
                Arguments.of("REFERRAL_ANSWER_V8.xml", CdaTemplate.REFERRAL_ANSWER_V8));
    }

    /** The pre-2013 generic referral samples declare the examination referral's id of their version. */
    private static final java.util.Set<String> GENERIC = java.util.Set.of(
            "REFERRAL_INPATIENT_V2",
            "REFERRAL_NURSING_V2",
            "REFERRAL_EXAMINATION_V2",
            "REFERRAL_EXAMINATION_V1",
            "REFERRAL_ANALYSIS_V2",
            "REFERRAL_ANALYSIS_V1",
            "REFERRAL_PROCEDURE_V2",
            "REFERRAL_PROCEDURE_V1");

    @ParameterizedTest(name = "{0}")
    @MethodSource("readableSamples")
    void readsThePreviousVersions(String sample, CdaTemplate template) {
        Element document = readable(sample);

        String declared = templateId(document);
        if (GENERIC.contains(sample.replace(".xml", ""))) {
            assertThat(declared).isEqualTo("1.3.6.1.4.1.28284.6.1.1.63.5." + template.version());
        } else {
            assertThat(declared).isEqualTo(template.templateId());
            assertThat(CdaTemplate.readableTemplateId(declared)).contains(template);
        }
        assertDocumentType(document, template);
        assertThat(CdaTemplate.KNOWN).doesNotContain(template);
        assertThat(CdaTemplate.READABLE).contains(template);
        assertThat(template.sendable()).isFalse();
    }

    @Test
    void readableIsKnownPlusTheTwoPreviousVersionsOfEachRoot() {
        assertThat(CdaTemplate.READABLE).startsWith(CdaTemplate.KNOWN.toArray(CdaTemplate[]::new));
        // The notices are sent, never received back: no previous version of them is readable.
        // A root the national health IT centre has published fewer than three versions of (type 94: v1, v2) has fewer
        // readable ones.
        int expected = CdaTemplate.KNOWN.stream()
                .mapToInt(t -> CdaTemplate.NOTICES.contains(t) ? 1 : Math.min(3, t.version()))
                .sum();
        assertThat(CdaTemplate.READABLE).hasSize(expected).doesNotHaveDuplicates();
        for (CdaTemplate latest : CdaTemplate.KNOWN) {
            if (CdaTemplate.NOTICES.contains(latest)) {
                continue;
            }
            assertThat(latest.sendable()).isTrue();
            assertThat(CdaTemplate.READABLE.stream()
                            .filter(t -> t.root().equals(latest.root()))
                            .map(CdaTemplate::version))
                    .as(latest.root())
                    .containsExactlyInAnyOrderElementsOf(
                            java.util.stream.IntStream.rangeClosed(Math.max(1, latest.version() - 2), latest.version())
                                    .boxed()
                                    .toList());
        }
        // Sending still finds only the latest; reading finds the previous ones too.
        assertThat(CdaTemplate.forTemplateId("1.3.6.1.4.1.28284.6.1.1.64.9")).isEmpty();
        assertThat(CdaTemplate.readableTemplateId("1.3.6.1.4.1.28284.6.1.1.64.9"))
                .contains(CdaTemplate.REFERRAL_ANSWER_V9);
        assertThat(CdaTemplate.readableTemplateId("1.3.6.1.4.1.28284.6.1.1.1.9"))
                .contains(CdaTemplate.EPICRISIS_INPATIENT_V9);
        // Older than the last three: unknown.
        assertThat(CdaTemplate.readableTemplateId("1.3.6.1.4.1.28284.6.1.1.64.7"))
                .isEmpty();
        assertThat(CdaTemplate.readableTemplateId("1.3.6.1.4.1.28284.6.1.1.1.7"))
                .isEmpty();
        assertThat(CdaTemplate.forDocumentType("63")).isEmpty();
    }

    @Test
    void templateIdsAreTheFormatOidsOfTheCurrentVersions() {
        // https://teabekeskus.tehik.ee/et/vormingud/<slug>/<version>: the OID of each current version.
        assertThat(CdaTemplate.REFERRAL_INPATIENT_V4.templateId()).isEqualTo("1.3.6.1.4.1.28284.6.1.1.63.1.4");
        assertThat(CdaTemplate.REFERRAL_OUTPATIENT_V5.templateId()).isEqualTo("1.3.6.1.4.1.28284.6.1.1.63.3.5");
        assertThat(CdaTemplate.REFERRAL_NURSING_V4.templateId()).isEqualTo("1.3.6.1.4.1.28284.6.1.1.63.4.4");
        assertThat(CdaTemplate.REFERRAL_EXAMINATION_V3.templateId()).isEqualTo("1.3.6.1.4.1.28284.6.1.1.63.5.3");
        assertThat(CdaTemplate.REFERRAL_ANALYSIS_V3.templateId()).isEqualTo("1.3.6.1.4.1.28284.6.1.1.63.6.3");
        assertThat(CdaTemplate.REFERRAL_PROCEDURE_V3.templateId()).isEqualTo("1.3.6.1.4.1.28284.6.1.1.63.7.3");
        assertThat(CdaTemplate.REFERRAL_E_CONSULTATION_V6.templateId()).isEqualTo("1.3.6.1.4.1.28284.6.1.1.63.9.6");
        // Format 10.1 keeps the OID of 10.
        assertThat(CdaTemplate.REFERRAL_ANSWER_V10.templateId()).isEqualTo("1.3.6.1.4.1.28284.6.1.1.64.10");
    }

    @Test
    void theEpicrisisTemplateIdsAreUnchanged() {
        assertThat(CdaTemplate.EPICRISIS_INPATIENT_V10.templateId()).isEqualTo("1.3.6.1.4.1.28284.6.1.1.1.10");
        assertThat(CdaTemplate.EPICRISIS_OUTPATIENT_V11.templateId()).isEqualTo("1.3.6.1.4.1.28284.6.1.1.5.11");
        assertThat(CdaTemplate.EPICRISIS_DAY_CARE_V6.templateId()).isEqualTo("1.3.6.1.4.1.28284.6.1.1.6.6");
        assertThat(CdaTemplate.KNOWN)
                .startsWith(
                        CdaTemplate.EPICRISIS_INPATIENT_V10,
                        CdaTemplate.EPICRISIS_OUTPATIENT_V11,
                        CdaTemplate.EPICRISIS_DAY_CARE_V6);
    }

    @Test
    void looksUpByDocumentTypeAndTemplateId() {
        assertThat(CdaTemplate.forDocumentType("63.9")).contains(CdaTemplate.REFERRAL_E_CONSULTATION_V6);
        assertThat(CdaTemplate.forDocumentType("64")).contains(CdaTemplate.REFERRAL_ANSWER_V10);
        assertThat(CdaTemplate.forDocumentType("1")).contains(CdaTemplate.EPICRISIS_INPATIENT_V10);
        // 63 is the parent type of the referral formats, 63.8 the screening invitations: no format is sent as either.
        assertThat(CdaTemplate.forDocumentType("63")).isEmpty();
        assertThat(CdaTemplate.forDocumentType("63.8")).isEmpty();
        assertThat(CdaTemplate.forDocumentType(null)).isEmpty();
        assertThat(CdaTemplate.forTemplateId("1.3.6.1.4.1.28284.6.1.1.63.1.4"))
                .contains(CdaTemplate.REFERRAL_INPATIENT_V4);
        // Format 10.1 is template version 10; there is no template id with a minor part.
        assertThat(CdaTemplate.forTemplateId("1.3.6.1.4.1.28284.6.1.1.64.10.1")).isEmpty();
        assertThat(CdaTemplate.REFERRALS).hasSize(7).doesNotContain(CdaTemplate.REFERRAL_ANSWER_V10);
    }

    private static void assertDocumentType(Element document, CdaTemplate template) {
        Element code = child(document, "code");
        assertThat(code.getAttribute("code")).isEqualTo(template.documentTypeCode());
        assertThat(code.getAttribute("codeSystem")).isEqualTo(template.documentTypeCodeSystem());
        assertThat(child(document, "title").getTextContent()).isEqualTo(template.title());
        Element encounter = child(child(document, "componentOf"), "encompassingEncounter");
        Element caseType = child(encounter, "code");
        if (template.caseTypeCodeSystem() == null) {
            assertThat(caseType).isNull();
            return;
        }
        assertThat(caseType.getAttribute("codeSystem")).isEqualTo(template.caseTypeCodeSystem());
        if (template.caseTypeCode() != null) {
            assertThat(caseType.getAttribute("code")).isEqualTo(template.caseTypeCode());
        }
    }

    private static String templateId(Element document) {
        Element id = child(document, "templateId");
        assertThat(id.getAttribute("root")).isEqualTo(CdaTemplate.TEMPLATE_FAMILY);
        return id.getAttribute("extension");
    }

    /** The first child element of that local name in the HL7 v3 namespace, or {@code null}. */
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

    private static Element readable(String sample) {
        return parse("samples/readable/" + sample);
    }

    /**
     * A plain namespace-aware DOM: the samples carry epSOS medication elements ({@code
     * urn:epsos-org:ep:medication}) that the strict {@link CdaXml#read} binding does not take.
     */
    private static Element read(String sample) {
        return parse("samples/referral/" + sample);
    }

    private static Element parse(String resource) {
        try (InputStream in = ReferralTemplateTest.class.getResourceAsStream(resource)) {
            if (in == null) {
                throw new IllegalStateException("missing sample " + resource);
            }
            DocumentBuilderFactory f = DocumentBuilderFactory.newInstance();
            f.setNamespaceAware(true);
            f.setFeature(XMLConstants.FEATURE_SECURE_PROCESSING, true);
            f.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
            return f.newDocumentBuilder().parse(in).getDocumentElement();
        } catch (IOException ex) {
            throw new UncheckedIOException(ex);
        } catch (ParserConfigurationException | SAXException ex) {
            throw new IllegalStateException(ex);
        }
    }
}
