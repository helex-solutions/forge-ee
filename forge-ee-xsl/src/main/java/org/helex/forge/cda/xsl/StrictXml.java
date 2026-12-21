package org.helex.forge.cda.xsl;

import javax.xml.XMLConstants;
import javax.xml.parsers.ParserConfigurationException;
import javax.xml.parsers.SAXParserFactory;
import org.xml.sax.SAXException;
import org.xml.sax.XMLReader;

/**
 * C5: the one hardened SAX parser the strict renderer reads XML with, the CDA (at selection and again for the
 * transform) and every stylesheet resource: namespace aware, no DOCTYPE, no external entities or DTD, no XInclude,
 * and an entity resolver that refuses anything it is asked for.
 */
final class StrictXml {
    private StrictXml() {}

    /** A new hardened reader whose entity resolver fails with {@code denied} as its message (null for none). */
    static XMLReader reader(String denied) throws ParserConfigurationException, SAXException {
        SAXParserFactory factory = SAXParserFactory.newInstance();
        factory.setNamespaceAware(true);
        factory.setFeature(XMLConstants.FEATURE_SECURE_PROCESSING, true);
        factory.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
        factory.setFeature("http://xml.org/sax/features/external-general-entities", false);
        factory.setFeature("http://xml.org/sax/features/external-parameter-entities", false);
        factory.setFeature("http://apache.org/xml/features/nonvalidating/load-external-dtd", false);
        factory.setXIncludeAware(false);
        XMLReader reader = factory.newSAXParser().getXMLReader();
        reader.setEntityResolver((publicId, systemId) -> {
            throw new SAXException(denied);
        });
        return reader;
    }
}
