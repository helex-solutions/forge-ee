package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.io.StringReader;
import java.io.StringWriter;
import java.nio.file.Files;
import java.util.Map;
import javax.xml.transform.TransformerException;
import javax.xml.transform.stream.StreamResult;
import javax.xml.transform.stream.StreamSource;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

class StrictSaxonFactoryTest {
    @TempDir
    java.nio.file.Path temp;

    private String transform(String body) throws Exception {
        String xsl = "<xsl:stylesheet version='2.0' xmlns:xsl='http://www.w3.org/1999/XSL/Transform' "
                + "xmlns:exsl='http://exslt.org/common'><xsl:output method='text'/><xsl:template match='/'>"
                + body + "</xsl:template></xsl:stylesheet>";
        var resolver = new StrictResourceResolver(Map.of(), path -> {
            throw new AssertionError("unexpected load");
        });
        var transformer = StrictSaxonFactory.create(resolver).newTransformer(new StreamSource(new StringReader(xsl)));
        StringWriter result = new StringWriter();
        transformer.transform(new StreamSource(new StringReader("<root/>")), new StreamResult(result));
        return result.toString();
    }

    @Test
    void rejectsExternalReadAndCollectionFunctions() throws Exception {
        var secret = temp.resolve("secret.xml");
        Files.writeString(secret, "<secret>protected</secret>");
        String uri = secret.toUri().toString();
        for (String expression : new String[] {
            "doc('&quot; + uri + &quot;')",
            "unparsed-text('&quot; + uri + &quot;')",
            "collection('&quot; + uri + &quot;')"
        }) {
            String expr = expression.replace("&quot; + uri + &quot;", uri);
            assertThrows(TransformerException.class, () -> transform("<xsl:value-of select=\"" + expr + "\"/>"));
        }
        assertEquals("<secret>protected</secret>", Files.readString(secret));
    }

    @Test
    void rejectsSecondaryOutput() throws Exception {
        var target = temp.resolve("result.xml");
        assertThrows(
                TransformerException.class,
                () -> transform("<xsl:result-document href='" + target.toUri() + "'><x/></xsl:result-document>"));
        org.junit.jupiter.api.Assertions.assertFalse(Files.exists(target));
    }

    @Test
    void retainsPureExsltNodeSet() throws Exception {
        assertEquals(
                "ok",
                transform("<xsl:variable name='v'><x>ok</x></xsl:variable>"
                        + "<xsl:value-of select='exsl:node-set($v)/x'/>"));
    }
}
