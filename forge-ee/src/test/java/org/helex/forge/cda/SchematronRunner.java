package org.helex.forge.cda;

import java.io.ByteArrayInputStream;
import java.net.URL;
import java.util.ArrayList;
import java.util.List;
import javax.xml.transform.stream.StreamSource;
import net.sf.saxon.s9api.Processor;
import net.sf.saxon.s9api.QName;
import net.sf.saxon.s9api.SaxonApiException;
import net.sf.saxon.s9api.XdmDestination;
import net.sf.saxon.s9api.XdmNode;
import net.sf.saxon.s9api.XsltExecutable;
import net.sf.saxon.s9api.XsltTransformer;

/**
 * Runs a published ISO Schematron rule set the way the national validator does, in-process and
 * offline: SchXslt2 compiles the {@code .sch} to XSLT, Saxon-HE runs it, and the SVRL report is
 * read back as findings. The national rule sets declare {@code queryBinding="xslt2"} and use
 * XPath 2 ({@code matches}, {@code xs:date}, {@code current-dateTime}), so an XSLT 1 engine (the
 * JDK's) cannot run them.
 */
public final class SchematronRunner {

    private static final String SVRL = "http://purl.oclc.org/dsdl/svrl";

    /** One failed {@code assert} or fired {@code report}. */
    public record Finding(String id, String role, String location, String text) {
        @Override
        public String toString() {
            return "[" + role + "] " + id + " at " + location + ": " + text;
        }
    }

    private final Processor processor = new Processor(false);
    private final XsltExecutable validator;

    private static SchematronRunner inpatientV6;

    /** The published inpatient epicrisis rule set ({@code AK_Kontrollid_STE_K_v6.sch}), compiled once. */
    public static synchronized SchematronRunner inpatientV6() {
        if (inpatientV6 == null) {
            inpatientV6 =
                    new SchematronRunner(SchematronRunner.class.getResource("schematron/AK_Kontrollid_STE_K_v6.sch"));
        }
        return inpatientV6;
    }

    public SchematronRunner(URL schematron) {
        try {
            URL transpiler = SchematronRunner.class.getResource("/content/transpile.xsl");
            if (transpiler == null) {
                throw new IllegalStateException("SchXslt2 transpile.xsl is not on the test classpath");
            }
            XsltTransformer transpile = processor
                    .newXsltCompiler()
                    .compile(new StreamSource(transpiler.toExternalForm()))
                    .load();
            transpile.setSource(new StreamSource(schematron.toExternalForm()));
            XdmDestination compiled = new XdmDestination();
            transpile.setDestination(compiled);
            transpile.transform();
            validator =
                    processor.newXsltCompiler().compile(compiled.getXdmNode().asSource());
        } catch (SaxonApiException ex) {
            throw new IllegalStateException("cannot compile " + schematron, ex);
        }
    }

    public List<Finding> validate(byte[] document) {
        try {
            XsltTransformer run = validator.load();
            run.setSource(new StreamSource(new ByteArrayInputStream(document)));
            XdmDestination svrl = new XdmDestination();
            run.setDestination(svrl);
            run.transform();
            List<Finding> out = new ArrayList<>();
            collect(svrl.getXdmNode(), out);
            return out;
        } catch (SaxonApiException ex) {
            throw new IllegalStateException("Schematron run failed", ex);
        }
    }

    private static void collect(XdmNode node, List<Finding> out) {
        for (XdmNode child : node.children()) {
            if (child.getNodeName() != null
                    && SVRL.equals(child.getNodeName().getNamespace())
                    && ("failed-assert".equals(child.getNodeName().getLocalName())
                            || "successful-report".equals(child.getNodeName().getLocalName()))) {
                out.add(new Finding(
                        child.getAttributeValue(new QName("id")),
                        child.getAttributeValue(new QName("role")),
                        child.getAttributeValue(new QName("location")),
                        child.getStringValue().strip().replaceAll("\\s+", " ")));
            } else {
                collect(child, out);
            }
        }
    }
}
