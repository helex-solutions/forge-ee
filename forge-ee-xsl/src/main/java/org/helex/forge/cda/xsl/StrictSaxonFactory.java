package org.helex.forge.cda.xsl;

import javax.xml.XMLConstants;
import javax.xml.transform.TransformerConfigurationException;
import javax.xml.transform.TransformerException;
import net.sf.saxon.TransformerFactoryImpl;
import net.sf.saxon.lib.Feature;
import net.sf.saxon.lib.OutputURIResolver;
import net.sf.saxon.trans.XPathException;

/** A deny-by-default Saxon configuration for use only with the strict local resolver. */
final class StrictSaxonFactory {
    private StrictSaxonFactory() {}

    static TransformerFactoryImpl create(StrictResourceResolver resolver) throws TransformerConfigurationException {
        var factory = new TransformerFactoryImpl();
        factory.setFeature(XMLConstants.FEATURE_SECURE_PROCESSING, true);
        var config = factory.getConfiguration();
        config.setConfigurationProperty(Feature.ALLOW_EXTERNAL_FUNCTIONS, false);
        config.setConfigurationProperty(Feature.DTD_VALIDATION, false);
        config.setConfigurationProperty(Feature.XINCLUDE, false);
        config.setConfigurationProperty(Feature.USE_XSI_SCHEMA_LOCATION, false);
        config.setConfigurationProperty(Feature.DISABLE_XSL_EVALUATE, true);
        config.setConfigurationProperty(Feature.ALLOWED_PROTOCOLS, "");
        config.setUnparsedTextURIResolver((uri, encoding, configuration, streamable) -> {
            throw denied();
        });
        config.setCollectionFinder((context, uri) -> {
            throw denied();
        });
        config.setOutputURIResolver(new OutputURIResolver() {
            @Override
            public OutputURIResolver newInstance() {
                return this;
            }

            @Override
            public javax.xml.transform.Result resolve(String href, String base) throws TransformerException {
                throw new TransformerException("RESOURCE_DENIED");
            }

            @Override
            public void close(javax.xml.transform.Result result) {}
        });
        // Never return null from this resolver: a null result delegates to Saxon's defaults.
        factory.setURIResolver(java.util.Objects.requireNonNull(resolver));
        return factory;
    }

    private static XPathException denied() {
        return new XPathException("RESOURCE_DENIED");
    }
}
