package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertArrayEquals;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import org.helex.forge.cda.CdaXmlException;
import org.junit.jupiter.api.Test;

class CdaStylesheetsStrictTest {
    private static final CdaStylesheets.StrictOptions OPTIONS = new CdaStylesheets.StrictOptions(4096, 4096, 4096);

    private static byte[] xml(String xml) {
        return xml.getBytes(StandardCharsets.UTF_8);
    }

    @Test
    void anEntryTheCatalogueDoesNotApproveIsUnsupported() {
        for (String href : new String[] {
            "http://pub.e-tervis.ee/standards2/Standards/7.0/XSL/hambastaatus.xsl",
            "http://pub.e-tervis.ee/standards2/Standards/9.0/XSL/hambakaart.xsl",
            "../Schema/XSL/epikriis.xsl"
        }) {
            byte[] source = xml("<?xml-stylesheet type='text/xsl' href='" + href + "'?>"
                    + "<ClinicalDocument xmlns='urn:hl7-org:v3'/>");
            assertEquals(
                    "UNSUPPORTED_STYLESHEET",
                    assertThrows(CdaXmlException.class, () -> CdaStylesheets.renderStrict(source, OPTIONS))
                            .getMessage(),
                    href);
        }
    }

    @Test
    void aBase64PdfBodyHasNoHtmlView() {
        byte[] source = xml("<?xml-stylesheet type='text/xsl' "
                + "href='http://pub.e-tervis.ee/standards2/Standards/8.1/XSL/epikriis.xsl'?>"
                + "<ClinicalDocument xmlns='urn:hl7-org:v3'><component><nonXMLBody><text mediaType='application/pdf' "
                + "representation='B64'>JVBERi0=</text></nonXMLBody></component></ClinicalDocument>");
        assertEquals(
                "UNSUPPORTED_DOCUMENT",
                assertThrows(CdaXmlException.class, () -> CdaStylesheets.renderStrict(source, OPTIONS))
                        .getMessage());
    }

    @Test
    void aDocumentNamingNoStylesheetIsUnsupported() {
        byte[] source = xml("<ClinicalDocument xmlns=\"urn:hl7-org:v3\"/>");
        byte[] original = source.clone();
        assertEquals(
                "UNSUPPORTED_STYLESHEET",
                assertThrows(CdaXmlException.class, () -> CdaStylesheets.renderStrict(source, OPTIONS))
                        .getMessage());
        assertArrayEquals(original, source);
    }

    @Test
    void rejectsDoctypeAndMalformedOrWrongRootWithoutLeakingInput() {
        for (String source : new String[] {
            "<!DOCTYPE ClinicalDocument [<!ENTITY x SYSTEM 'file:///secret'>]><ClinicalDocument xmlns='urn:hl7-org:v3'>&x;</ClinicalDocument>",
            "<ClinicalDocument xmlns='urn:hl7-org:v3'>secret",
            "<other>secret</other>",
            "<?xml version='1.1'?><ClinicalDocument xmlns='urn:hl7-org:v3'/>"
        }) {
            CdaXmlException error =
                    assertThrows(CdaXmlException.class, () -> CdaStylesheets.renderStrict(xml(source), OPTIONS));
            assertEquals("INVALID_XML", error.getMessage());
            assertEquals(null, error.getCause());
        }
    }

    @Test
    void rejectsUnsupportedXmlEncodingAndIgnoresSchemaHints() {
        byte[] latin1 = "<?xml version='1.0' encoding='ISO-8859-1'?><ClinicalDocument xmlns='urn:hl7-org:v3'/>"
                .getBytes(StandardCharsets.ISO_8859_1);
        assertEquals(
                "INVALID_XML",
                assertThrows(CdaXmlException.class, () -> CdaStylesheets.renderStrict(latin1, OPTIONS))
                        .getMessage());
        byte[] hinted = xml("<ClinicalDocument xmlns='urn:hl7-org:v3' "
                + "xmlns:xsi='http://www.w3.org/2001/XMLSchema-instance' "
                + "xsi:schemaLocation='urn:hl7-org:v3 file:///not-accessible-secret.xsd'/>");
        assertEquals(
                "UNSUPPORTED_STYLESHEET",
                assertThrows(CdaXmlException.class, () -> CdaStylesheets.renderStrict(hinted, OPTIONS))
                        .getMessage());
    }

    @Test
    void acceptsUtf16InputWithoutMutatingIt() {
        byte[] source = "<?xml version='1.0' encoding='UTF-16'?><ClinicalDocument xmlns='urn:hl7-org:v3'/>"
                .getBytes(StandardCharsets.UTF_16);
        byte[] before = source.clone();
        assertEquals(
                "UNSUPPORTED_STYLESHEET",
                assertThrows(CdaXmlException.class, () -> CdaStylesheets.renderStrict(source, OPTIONS))
                        .getMessage());
        assertArrayEquals(before, source);
    }

    @Test
    void readsUtf16WithoutABomAndRejectsAContradictoryDeclaration() {
        // C2: UTF-16 with a correctly autodetected byte order and a compatible declaration is read; a nonXMLBody is
        // only found after a successful parse, so UNSUPPORTED_DOCUMENT shows the document was accepted.
        String pdf = "<?xml version='1.0' encoding='UTF-16'?><?xml-stylesheet type='text/xsl' "
                + "href='http://pub.e-tervis.ee/standards2/Standards/8.1/XSL/epikriis.xsl'?>"
                + "<ClinicalDocument xmlns='urn:hl7-org:v3'><component><nonXMLBody/></component></ClinicalDocument>";
        for (var charset : new java.nio.charset.Charset[] {StandardCharsets.UTF_16LE, StandardCharsets.UTF_16BE}) {
            byte[] source = pdf.getBytes(charset);
            assertEquals(
                    "UNSUPPORTED_DOCUMENT",
                    assertThrows(CdaXmlException.class, () -> CdaStylesheets.renderStrict(source, OPTIONS))
                            .getMessage(),
                    charset.name());
        }
        // UTF-8 bytes declaring UTF-16, and UTF-16 bytes declaring UTF-8, contradict themselves.
        byte[] utf8 = pdf.getBytes(StandardCharsets.UTF_8);
        byte[] utf16 = pdf.replace("encoding='UTF-16'", "encoding='UTF-8'").getBytes(StandardCharsets.UTF_16LE);
        for (byte[] source : new byte[][] {utf8, utf16}) {
            assertEquals(
                    "INVALID_XML",
                    assertThrows(CdaXmlException.class, () -> CdaStylesheets.renderStrict(source, OPTIONS))
                            .getMessage());
        }
    }

    @Test
    void findsTheStylesheetPastTheFirst4096BytesOfTheProlog() {
        // AC1: strict selection parses the whole prolog; the legacy reader looks only at its first 4096 bytes.
        byte[] source = xml("<?xml version='1.0' encoding='UTF-8'?><!--" + "x".repeat(5000) + "-->"
                + "<?xml-stylesheet type='text/xsl' href='http://pub.e-tervis.ee/standards2/Standards/8.1/XSL/epikriis.xsl'?>"
                + "<ClinicalDocument xmlns='urn:hl7-org:v3'/>");
        assertTrue(CdaStylesheets.declaredStylesheet(source).isEmpty(), "the PI lies past the legacy window");
        String html = CdaStylesheets.renderStrict(source, new CdaStylesheets.StrictOptions(1 << 16, 1 << 22, 1 << 22))
                .html();
        assertTrue(html.startsWith("<!DOCTYPE html>"), html.substring(0, Math.min(html.length(), 200)));
    }

    @Test
    void checksLimitsAndNullsBeforeParsing() {
        assertThrows(IllegalArgumentException.class, () -> new CdaStylesheets.StrictOptions(1, 0, 1));
        assertThrows(NullPointerException.class, () -> CdaStylesheets.renderStrict(null, OPTIONS));
        assertThrows(NullPointerException.class, () -> CdaStylesheets.renderStrict(new byte[0], null));
        assertEquals(
                "LIMIT_EXCEEDED",
                assertThrows(
                                CdaXmlException.class,
                                () -> CdaStylesheets.renderStrict(
                                        new byte[2], new CdaStylesheets.StrictOptions(1, 1, 1)))
                        .getMessage());
    }
}
