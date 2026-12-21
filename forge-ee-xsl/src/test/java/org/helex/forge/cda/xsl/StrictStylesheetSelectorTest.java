package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;

import org.junit.jupiter.api.Test;

class StrictStylesheetSelectorTest {
    private static final String BASE = "http://pub.e-tervis.ee/standards2/Standards/";

    @Test
    void acceptsExactPublishedIdentifiersAndPredefinedReferences() {
        assertEquals(
                "8.1/epikriis.xsl",
                StrictStylesheetSelector.candidate("type='text/xsl' href='" + BASE + "8&#46;1/XSL/epikriis.xsl'"));
        assertEquals(
                "1.0/0.91/main.xsl",
                StrictStylesheetSelector.candidate(
                        "href=\"" + BASE + "1.0/XSL/0.91/main.xsl\" type='application/xslt+xml' alternate='no'"));
    }

    @Test
    void rejectsDuplicateUnknownAndMalformedAttributes() {
        for (String data : new String[] {
            "type='text/xsl' type='text/xsl' href='" + BASE + "8.1/XSL/epikriis.xsl'",
            "type='text/xsl' other='x' href='" + BASE + "8.1/XSL/epikriis.xsl'",
            "type='text/xsl'href='" + BASE + "8.1/XSL/epikriis.xsl'",
            "type='text/xsl' href='" + BASE + "8.1/XSL/epikriis.xsl' alternate='yes'",
            "type='text/xsl' href='" + BASE + "8.1/XSL/epikriis.xsl&unknown;'"
        }) assertNull(StrictStylesheetSelector.candidate(data), data);
    }

    @Test
    void rejectsEscapesAndUnapprovedUrlForms() {
        for (String suffix : new String[] {
            "8.1/XSL/../epikriis.xsl",
            "8.1/XSL/%65pikriis.xsl",
            "8.1/XSL/epikriis.xsl?x",
            "8.1/XSL/0.9/main.xsl",
            "8.1/XSL/epikriis.XSL"
        }) assertNull(StrictStylesheetSelector.candidate("type='text/xsl' href='" + BASE + suffix + "'"), suffix);
    }
}
