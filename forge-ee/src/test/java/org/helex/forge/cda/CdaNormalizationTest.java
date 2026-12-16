package org.helex.forge.cda;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.util.List;
import org.helex.forge.cda.v3.POCDMT000040ClinicalDocument;
import org.junit.jupiter.api.Test;

/**
 * The normalization step between building a document and validating / sending it: normalizers
 * repair what the published schema does not accept, and every change they make is recorded.
 */
class CdaNormalizationTest {

    /** The published samples' only schema violation: ext:specimen inside procedure / observation. */
    private static final CdaNormalizer DROP_SPECIMEN = CdaNormalizers.remove(
            "published-schema-specimen",
            "//v3:procedure/ext:specimen | //v3:observation/ext:specimen",
            "ext:specimen is not allowed here by the published schema");

    @Test
    void aNormalizerRepairsTheSampleToThePublishedSchemaAndRecordsEveryChange() {
        POCDMT000040ClinicalDocument document = CdaXml.read(sample("CDA_Epikriis.xml"));
        assertThat(CdaXml.validate(CdaXml.toBytes(document))).hasSize(13);

        NormalizedCda normalized = CdaXml.normalize(document, List.of(DROP_SPECIMEN));

        assertThat(CdaXml.validate(normalized.xml())).isEmpty();
        assertThat(normalized.changes()).hasSize(13).allSatisfy(change -> {
            assertThat(change.normalizer()).isEqualTo("published-schema-specimen");
            assertThat(change.path()).startsWith("/ClinicalDocument/").endsWith("/ext:specimen[1]");
            assertThat(change.description()).contains("not allowed here");
        });
        // 12 lab results (ANA) on procedure, 1 pathology result (PAT_PROC) on observation.
        assertThat(normalized.changes())
                .extracting(NormalizedCda.Change::path)
                .filteredOn(p -> p.endsWith("/procedure[1]/ext:specimen[1]"))
                .hasSize(12);
        assertThat(normalized.changes())
                .extracting(NormalizedCda.Change::path)
                .filteredOn(p -> p.endsWith("/observation[1]/ext:specimen[1]"))
                .hasSize(1);
    }

    @Test
    void theNormalizedDocumentStillReadsAndKeepsEverythingElse() {
        POCDMT000040ClinicalDocument document = CdaXml.read(sample("CDA_Epikriis.xml"));

        NormalizedCda normalized = CdaXml.normalize(document, List.of(DROP_SPECIMEN));
        POCDMT000040ClinicalDocument reread = CdaXml.read(normalized.xml());

        assertThat(CdaTemplate.declaredBy(reread)).contains(CdaTemplate.EPICRISIS_INPATIENT_V10);
        assertThat(new String(normalized.xml(), StandardCharsets.UTF_8))
                .doesNotContain("specimen>")
                .contains("xsi:schemaLocation=");
    }

    @Test
    void withoutNormalizersTheOutputIsTheWrittenDocument() {
        POCDMT000040ClinicalDocument document = CdaXml.read(sample("CDA_Paevaravi.xml"));

        NormalizedCda normalized = CdaXml.normalize(document, List.of());

        assertThat(normalized.changes()).isEmpty();
        assertThat(XmlEquivalence.firstDifference(CdaXml.toBytes(document), normalized.xml()))
                .isEmpty();
    }

    @Test
    void normalizersRunInOrderOnTheResultOfThePreviousOne() {
        POCDMT000040ClinicalDocument document = CdaXml.read(sample("CDA_Ambulatoorne.xml"));
        CdaNormalizer dropAgain =
                CdaNormalizers.remove("second", "//v3:procedure/ext:specimen | //v3:observation/ext:specimen", "again");

        NormalizedCda normalized = CdaXml.normalize(document, List.of(DROP_SPECIMEN, dropAgain));

        assertThat(normalized.changes())
                .extracting(NormalizedCda.Change::normalizer)
                .containsOnly("published-schema-specimen");
    }

    @Test
    void anIncomingDocumentIsNormalizedBeforeTheStrictRead() {
        // A received document with content the classes cannot hold: an unknown element in the
        // closed content model of a section. The strict reader refuses it whole...
        String received = new String(sample("CDA_Epikriis.xml"), StandardCharsets.UTF_8)
                .replaceFirst("(<section [^>]*>)", "$1<unexpected>national-only</unexpected>");
        byte[] xml = received.getBytes(StandardCharsets.UTF_8);
        assertThatThrownBy(() -> CdaXml.read(xml)).isInstanceOf(CdaXmlException.class);

        // ...so the inbound normalizers repair the bytes first, and the change is on record.
        NormalizedCda normalized = CdaXml.normalize(
                xml, List.of(CdaNormalizers.remove("inbound-unexpected", "//v3:section/v3:unexpected", "not CDA")));

        assertThat(normalized.changes())
                .singleElement()
                .satisfies(
                        c -> assertThat(c.path())
                                .isEqualTo(
                                        "/ClinicalDocument/component[1]/structuredBody[1]/component[1]/section[1]/unexpected[1]"));
        assertThat(CdaTemplate.declaredBy(CdaXml.read(normalized.xml()))).contains(CdaTemplate.EPICRISIS_INPATIENT_V10);
    }

    @Test
    void anIncomingDocumentWithoutNormalizersIsPassedThroughUntouched() {
        byte[] xml = sample("CDA_Ambulatoorne.xml");

        assertThat(CdaXml.normalize(xml, List.of()).xml()).isSameAs(xml);
    }

    @Test
    void anInvalidExpressionFailsWhenTheNormalizerIsMade() {
        assertThatThrownBy(() -> CdaNormalizers.remove("broken", "//v3:procedure[", "never"))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("broken");
    }

    private static byte[] sample(String name) {
        try (InputStream in = CdaNormalizationTest.class.getResourceAsStream("samples/" + name)) {
            return in.readAllBytes();
        } catch (IOException ex) {
            throw new UncheckedIOException(ex);
        }
    }
}
