package org.helex.forge.cda;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.util.stream.Stream;
import org.helex.forge.cda.message.ED;
import org.helex.forge.cda.message.MCCIIN000002UV01;
import org.helex.forge.cda.message.RCMRIN000006UV01;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.Arguments;
import org.junit.jupiter.params.provider.MethodSource;

/**
 * The HL7 V3 messages a national document travels in: the published samples round-trip, the
 * document is embedded and extracted the way the samples carry it, and an acknowledgement reads
 * as an outcome.
 */
class CdaMessagesTest {

    static Stream<Arguments> samples() {
        return Stream.of(
                Arguments.of("RCMR_IN000006UV01_Document_Status_Change_With_Content_epikriis.xml"),
                Arguments.of("RCMR_IN000005UV01_Document_Status_Change.xml"),
                Arguments.of("MCCI_IN000002UV01_toimingu_edastamise_vastus.xml"),
                Arguments.of("MCCI_IN000002UV01_toimingu_edastamise_vastus_negatiivne.xml"));
    }

    @ParameterizedTest(name = "{0}")
    @MethodSource("samples")
    void thePublishedMessagesRoundTripModuloWhitespace(String sample) {
        byte[] published = read(sample);

        Object message = CdaMessages.read(published);

        assertThat(XmlEquivalence.firstDifference(published, CdaMessages.toBytes(message)))
                .as(sample)
                .isEmpty();
    }

    @Test
    void theDocumentInsideAStatusChangeIsExtracted() {
        RCMRIN000006UV01 message = (RCMRIN000006UV01)
                CdaMessages.read(read("RCMR_IN000006UV01_Document_Status_Change_With_Content_epikriis.xml"));

        byte[] document = CdaMessages.documentOf(message);

        assertThat(new String(document, StandardCharsets.UTF_8))
                .startsWith("<?xml")
                .contains("<ClinicalDocument");
    }

    @Test
    void anEmbeddedDocumentComesBackByteForByte() {
        byte[] cda = read("../samples/CDA_Epikriis.xml");

        ED text = CdaMessages.embed(cda);

        assertThat(text.getMediaType()).isEqualTo("text/plain");
        assertThat(CdaMessages.extract(text)).isEqualTo(cda);
        String body = (String) text.getContent().getFirst();
        assertThat(body)
                .startsWith("\nMIME-Version: 1.0\ncontent-type: text/xml\ncontent-transfer-encoding: base64\n")
                .doesNotContain("\r");
        assertThat(body.lines().skip(4).filter(l -> !l.isEmpty()))
                .allSatisfy(line -> assertThat(line.length()).isLessThanOrEqualTo(76));
    }

    @Test
    void textThatIsNotABase64XmlPartIsRefused() {
        ED text = new ED();
        text.setMediaType("text/plain");
        text.getContent().add("MIME-Version: 1.0\ncontent-type: text/plain\n\nhello");

        assertThatThrownBy(() -> CdaMessages.extract(text))
                .isInstanceOf(CdaXmlException.class)
                .hasMessageContaining("base64");
    }

    @Test
    void aPositiveAcknowledgementIsAccepted() {
        MCCIIN000002UV01 ack =
                (MCCIIN000002UV01) CdaMessages.read(read("MCCI_IN000002UV01_toimingu_edastamise_vastus.xml"));

        CdaMessages.Acknowledgement outcome = CdaMessages.acknowledgement(ack);

        assertThat(outcome.typeCode()).isEqualTo("AA");
        assertThat(outcome.accepted()).isTrue();
    }

    @Test
    void aNegativeAcknowledgementCarriesItsDetails() {
        MCCIIN000002UV01 ack = (MCCIIN000002UV01)
                CdaMessages.read(read("MCCI_IN000002UV01_toimingu_edastamise_vastus_negatiivne.xml"));

        CdaMessages.Acknowledgement outcome = CdaMessages.acknowledgement(ack);

        assertThat(outcome.accepted()).isFalse();
        assertThat(outcome.typeCode()).isEqualTo("AR");
        assertThat(outcome.targetMessageId()).isEqualTo("SonumiID");
        assertThat(outcome.details()).singleElement().satisfies(d -> {
            assertThat(d.typeCode()).isEqualTo("E");
            assertThat(d.code()).isEqualTo("TLIN-020");
            assertThat(d.text()).startsWith("Asendatavat");
        });
    }

    @Test
    void theMessagesDeclareTheirTemplateVersions() {
        RCMRIN000006UV01 message = (RCMRIN000006UV01)
                CdaMessages.read(read("RCMR_IN000006UV01_Document_Status_Change_With_Content_epikriis.xml"));

        assertThat(message.getTemplateId())
                .extracting(org.helex.forge.cda.message.II::getExtension)
                .containsExactly(CdaMessages.STATUS_CHANGE_WITH_CONTENT_V6);
    }

    private static byte[] read(String sample) {
        try (InputStream in = CdaMessagesTest.class.getResourceAsStream("messages/" + sample)) {
            if (in == null) {
                throw new IllegalStateException("missing " + sample);
            }
            return in.readAllBytes();
        } catch (IOException ex) {
            throw new UncheckedIOException(ex);
        }
    }
}
