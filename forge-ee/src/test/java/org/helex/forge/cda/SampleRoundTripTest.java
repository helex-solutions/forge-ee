package org.helex.forge.cda;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.util.List;
import java.util.Optional;
import java.util.stream.Stream;
import org.helex.forge.cda.ext.Encounter;
import org.helex.forge.cda.v3.POCDMT000040ClinicalDocument;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.Arguments;
import org.junit.jupiter.params.provider.MethodSource;

/**
 * The published national sample epicrises — inpatient (template v10), outpatient (v11) and day
 * care (v6) — read into the generated classes and written back come out as the same document,
 * modulo whitespace (see {@link XmlEquivalence} for what "the same" means).
 *
 * <p>The samples are vendored (contact data replaced) under {@code samples/} (provenance in forge-ee/README.md).
 */
class SampleRoundTripTest {

    static Stream<Arguments> samples() {
        return Stream.of(
                Arguments.of("CDA_Epikriis.xml", CdaTemplate.EPICRISIS_INPATIENT_V10),
                Arguments.of("CDA_Ambulatoorne.xml", CdaTemplate.EPICRISIS_OUTPATIENT_V11),
                Arguments.of("CDA_Paevaravi.xml", CdaTemplate.EPICRISIS_DAY_CARE_V6));
    }

    @ParameterizedTest(name = "{0}")
    @MethodSource("samples")
    void roundTripsModuloWhitespace(String sample, CdaTemplate template) {
        byte[] published = read(sample);

        POCDMT000040ClinicalDocument document = CdaXml.read(published);
        ByteArrayOutputStream written = new ByteArrayOutputStream();
        CdaXml.write(document, written);

        Optional<String> difference = XmlEquivalence.firstDifference(published, written.toByteArray());
        assertThat(difference).as(sample).isEmpty();
    }

    @ParameterizedTest(name = "{0}")
    @MethodSource("samples")
    void declaresItsTemplateVersion(String sample, CdaTemplate template) {
        POCDMT000040ClinicalDocument document = CdaXml.read(read(sample));

        assertThat(CdaTemplate.declaredBy(document)).contains(template);
    }

    @ParameterizedTest(name = "{0}")
    @MethodSource("samples")
    void bindsTheNationalEncounterExtension(String sample, CdaTemplate template) {
        POCDMT000040ClinicalDocument document = CdaXml.read(read(sample));

        // The xs:any extension point is bound lax: a known national element comes back typed, not
        // as a DOM node, so the case id and type (and, where the template has them, urgency, way of
        // arrival and bed-days) are fields.
        Object extension =
                document.getComponentOf().getEncompassingEncounter().getAny().getFirst();
        assertThat(extension).isInstanceOf(Encounter.class);
        Encounter encounter = (Encounter) extension;
        assertThat(encounter.getId().getFirst().getExtension()).isNotBlank();
        assertThat(encounter.getCode().getCode()).isEqualTo(template.caseTypeCode());
    }

    @ParameterizedTest(name = "{0}")
    @MethodSource("samples")
    void theOnlyPublishedSchemaViolationIsTheSpecimenExtension(String sample, CdaTemplate template) {
        // The samples carry ext:specimen inside procedure (lab results, ANA) and observation
        // (pathology, PAT_PROC), where the published schema has no extension point. The generated
        // classes take it (build.gradle.kts adds the extension point to the binding schema); the
        // published schema, which CdaXml.validate uses, does not — and nothing else in the
        // samples breaks it.
        List<String> errors = CdaXml.validate(read(sample));

        assertThat(errors).hasSize(13).allSatisfy(e -> assertThat(e).contains("\"urn:hl7-EE-DL-Ext:v1\":specimen"));
    }

    private static byte[] read(String sample) {
        try (InputStream in = SampleRoundTripTest.class.getResourceAsStream("samples/" + sample)) {
            if (in == null) {
                throw new IllegalStateException("missing sample " + sample);
            }
            return in.readAllBytes();
        } catch (IOException ex) {
            throw new UncheckedIOException(ex);
        }
    }
}
