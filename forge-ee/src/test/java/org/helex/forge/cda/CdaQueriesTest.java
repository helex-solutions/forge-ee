package org.helex.forge.cda;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.Base64;
import org.helex.forge.cda.query.RCMRIN000029UV01;
import org.helex.forge.cda.query.RCMRIN000030UV01;
import org.helex.forge.cda.query.RCMRIN000031UV01;
import org.helex.forge.cda.query.RCMRIN000032UV01;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

/** The 2007-09 document query classes and {@link CdaQueries}, against the national standard collection's samples. */
@DisplayName("CdaQueries: the document queries of digilugu/hl7")
class CdaQueriesTest {

    @ParameterizedTest(name = "{0} reads strictly as {1} and survives a round trip")
    @CsvSource({
        "RCMR_IN000029UV01_list.xml, RCMRIN000029UV01",
        "RCMR_IN000030UV01_list_answer.xml, RCMRIN000030UV01",
        "RCMR_IN000031UV01_read.xml, RCMRIN000031UV01",
        "RCMR_IN000031UV01_immunisation_passport.xml, RCMRIN000031UV01",
    })
    void samples(String sample, String type) throws Exception {
        Object message = CdaQueries.read(sample(sample));
        assertThat(message.getClass().getSimpleName()).isEqualTo(type);

        byte[] written = CdaQueries.toBytes(message);
        Object again = CdaQueries.read(written);
        assertThat(again.getClass()).isEqualTo(message.getClass());
        assertThat(new String(CdaQueries.toBytes(again), StandardCharsets.UTF_8))
                .isEqualTo(new String(written, StandardCharsets.UTF_8));
    }

    @Test
    @DisplayName("the passport query names template 282.1, the IMM receiver, the person and imm_summary")
    void passportQuery() throws Exception {
        RCMRIN000031UV01 query =
                CdaQueries.read(sample("RCMR_IN000031UV01_immunisation_passport.xml"), RCMRIN000031UV01.class);

        assertThat(query.getTemplateId())
                .anySatisfy(t -> assertThat(t.getExtension()).isEqualTo(CdaQueries.IMMUNISATION_PASSPORT_TEMPLATE));
        assertThat(query.getReceiver().getFirst().getDevice().getId().getFirst().getRoot())
                .isEqualTo(CdaQueries.IMMUNISATION_RECEIVER_ROOT);
        String xml = new String(CdaQueries.toBytes(query), StandardCharsets.UTF_8);
        assertThat(xml).contains("imm_summary", CdaQueries.SERVICE_EVENT_LIST, "48905059995");
    }

    @Test
    @DisplayName("a document answer gives its CDA out of the base64 MIME text; NF gives none")
    void documentOf() {
        String cda = "<ClinicalDocument xmlns=\"urn:hl7-org:v3\"><code code=\"83\"/></ClinicalDocument>";
        String mime = "MIME-Version: 1.0\ncontent-type: text/xml\ncontent-transfer-encoding: base64\n\n"
                + Base64.getMimeEncoder().encodeToString(cda.getBytes(StandardCharsets.UTF_8));
        byte[] answer = ("<RCMR_IN000032UV01 xmlns=\"urn:hl7-org:v3\" ITSVersion=\"XML_1.0\">"
                        + "<id root=\"1.2.3\" extension=\"1\"/><creationTime value=\"20261121\"/>"
                        + "<interactionId root=\"2.16.840.1.113883\" extension=\"RCMR_IN000032UV01\"/>"
                        + "<processingCode code=\"P\"/><processingModeCode code=\"T\"/><acceptAckCode code=\"NE\"/>"
                        + "<controlActProcess moodCode=\"EVN\"><subject typeCode=\"SUBJ\"><clinicalDocument>"
                        + "<text mediaType=\"text/plain\">" + mime + "</text></clinicalDocument></subject>"
                        + "<queryAck><queryResponseCode code=\"OK\"/></queryAck></controlActProcess>"
                        + "</RCMR_IN000032UV01>")
                .getBytes(StandardCharsets.UTF_8);

        RCMRIN000032UV01 read = CdaQueries.read(answer, RCMRIN000032UV01.class);

        assertThat(CdaQueries.documentOf(read))
                .hasValueSatisfying(bytes ->
                        assertThat(new String(bytes, StandardCharsets.UTF_8)).isEqualTo(cda));
        assertThat(CdaQueries.queryResponseCode(read)).hasValue("OK");

        byte[] notFound = ("<RCMR_IN000032UV01 xmlns=\"urn:hl7-org:v3\" ITSVersion=\"XML_1.0\">"
                        + "<controlActProcess moodCode=\"EVN\"><queryAck><queryResponseCode code=\"NF\"/></queryAck>"
                        + "</controlActProcess></RCMR_IN000032UV01>")
                .getBytes(StandardCharsets.UTF_8);
        RCMRIN000032UV01 empty = CdaQueries.read(notFound, RCMRIN000032UV01.class);
        assertThat(CdaQueries.documentOf(empty)).isEmpty();
        assertThat(CdaQueries.queryResponseCode(empty)).hasValue("NF");
    }

    @Test
    @DisplayName("an unexpected message type, or content the classes cannot hold, fails the read")
    void strict() throws Exception {
        assertThatThrownBy(() -> CdaQueries.read(sample("RCMR_IN000029UV01_list.xml"), RCMRIN000032UV01.class))
                .isInstanceOf(CdaXmlException.class);
        assertThatThrownBy(() ->
                        CdaQueries.read("<RCMR_IN000031UV01 xmlns=\"urn:hl7-org:v3\"><nonsense/></RCMR_IN000031UV01>"
                                .getBytes(StandardCharsets.UTF_8)))
                .isInstanceOf(CdaXmlException.class);
        assertThatThrownBy(() -> CdaQueries.toBytes("no message")).isInstanceOf(IllegalArgumentException.class);
        assertThat(RCMRIN000029UV01.class).isNotNull();
        assertThat(RCMRIN000030UV01.class).isNotNull();
    }

    @ParameterizedTest(name = "{0} rejects removed {1}")
    @CsvSource({
        "RCMR_IN000029UV01_list.xml, DSSRequest, </queryByParameter>",
        "RCMR_IN000030UV01_list_answer.xml, DSSResponse, <ext:queryContinuation>"
    })
    void removedEbmedsElementsAreRejected(String file, String element, String anchor) throws Exception {
        String original = new String(sample(file), StandardCharsets.UTF_8);
        assertThat(CdaQueries.read(original.getBytes(StandardCharsets.UTF_8))).isNotNull();
        assertThat(original).contains(anchor);
        String withEbmeds = original.replace(anchor, "<ext:" + element + "/>" + anchor);
        assertThatThrownBy(() -> CdaQueries.read(withEbmeds.getBytes(StandardCharsets.UTF_8)))
                .isInstanceOf(CdaXmlException.class)
                .hasMessageContaining(element);
    }

    @ParameterizedTest(name = "{0} schema rejects {1}")
    @CsvSource({
        "RCMR_IN000029UV01_list.xml, DSSRequest, </queryByParameter>, RCMR_IN000029UV01",
        "RCMR_IN000030UV01_list_answer.xml, DSSResponse, <ext:queryContinuation>, RCMR_IN000030UV01"
    })
    void currentQuerySchemaRejectsEbmeds(String file, String element, String anchor, String interaction)
            throws Exception {
        String root = "/org/helex/forge/cda/schema/";
        String base = "HL7-ORG-V3-2007-09/processable/multicacheschemas/";
        String ext = "HL7-ORG-V3-2007-09-EE-DL-Ext-V1/processable/multicacheschemas/";
        var factory = javax.xml.validation.SchemaFactory.newInstance(javax.xml.XMLConstants.W3C_XML_SCHEMA_NS_URI);
        var schema = factory.newSchema(new javax.xml.transform.Source[] {
            new javax.xml.transform.stream.StreamSource(
                    getClass().getResource(root + base + interaction + ".xsd").toExternalForm()),
            new javax.xml.transform.stream.StreamSource(getClass()
                    .getResource(root + ext + interaction + "_Extension.xsd")
                    .toExternalForm())
        });
        String xml = new String(sample(file), StandardCharsets.UTF_8);
        schema.newValidator().validate(new javax.xml.transform.stream.StreamSource(new java.io.StringReader(xml)));
        String changed = xml.replace(anchor, "<ext:" + element + "/>" + anchor);
        assertThatThrownBy(() -> schema.newValidator()
                        .validate(new javax.xml.transform.stream.StreamSource(new java.io.StringReader(changed))))
                .isInstanceOf(org.xml.sax.SAXException.class)
                .hasMessageContaining(element);
    }

    private static byte[] sample(String name) throws Exception {
        try (InputStream in = CdaQueriesTest.class.getResourceAsStream("queries/" + name)) {
            assertThat(in).as(name).isNotNull();
            return in.readAllBytes();
        }
    }
}
