package org.helex.forge.cda;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.assertj.core.api.Assertions.catchThrowable;

import java.lang.reflect.InvocationTargetException;
import java.net.URL;
import java.net.URLClassLoader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.util.Arrays;
import java.util.HexFormat;
import java.util.Set;
import java.util.concurrent.atomic.AtomicInteger;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

class LegacyEbmedsQueriesTest {
    private static byte[] current(String file) throws Exception {
        try (var in = LegacyEbmedsQueriesTest.class.getResourceAsStream("queries/" + file)) {
            return in.readAllBytes();
        }
    }

    @Test
    void currentMessagesRoundTripWithDefensiveCopies() throws Exception {
        for (String file : new String[] {"RCMR_IN000029UV01_list.xml", "RCMR_IN000030UV01_list_answer.xml"}) {
            byte[] original = current(file);
            byte[] copy = original.clone();
            var message = LegacyEbmedsQueries.read(copy);
            copy[0] ^= 1;
            byte[] output = LegacyEbmedsQueries.toBytes(message);
            assertThat(output).isEqualTo(original);
            output[0] ^= 1;
            assertThat(LegacyEbmedsQueries.toBytes(message)).isEqualTo(original);
        }
    }

    @Test
    void referenceExamplesRoundTripWhenProvided() throws Exception {
        String dir = System.getenv("LEGACY_EBMEDS_EXAMPLES");
        org.junit.jupiter.api.Assumptions.assumeTrue(
                dir != null, "set LEGACY_EBMEDS_EXAMPLES to the national 8.0 collection's DL/XML");
        var examples = java.util.Map.of(
                "RCMR_IN000029UV01_EBMeDS.xml", "536bc06d180b8eaa9dda6627ca81d40c8c7eb0bb286e01b00d6b4405312d9d17",
                "RCMR_IN000030UV01_EBMeDS_vastus.xml",
                        "ed6543677c9fce78f7591f6d8330d7dfb933fd57c7df1243fc213589387b053c",
                "RCMR_IN000030UV01_EBMeDS_negatiivne_vastus.xml",
                        "273e501201de0fc9e79e3ae2ef1892de5d4ce035b719b5bc958232f0555e7b73");
        for (var entry : examples.entrySet()) {
            byte[] xml = Files.readAllBytes(Path.of(dir, entry.getKey()));
            assertThat(HexFormat.of()
                            .formatHex(MessageDigest.getInstance("SHA-256").digest(xml)))
                    .isEqualTo(entry.getValue());
            var message = LegacyEbmedsQueries.read(xml);
            assertThat(LegacyEbmedsQueries.toBytes(message)).isEqualTo(xml);
            assertThat(LegacyEbmedsQueries.toBytes(LegacyEbmedsQueries.read(LegacyEbmedsQueries.toBytes(message))))
                    .isEqualTo(xml);
            boolean negative = entry.getKey().contains("negatiivne");
            if (negative) assertThat(CdaQueries.read(xml)).isNotNull();
            else assertThatThrownBy(() -> CdaQueries.read(xml)).isInstanceOf(CdaXmlException.class);
            String interaction = entry.getKey().contains("000029") ? "RCMR_IN000029UV01" : "RCMR_IN000030UV01";
            var factory = javax.xml.validation.SchemaFactory.newInstance(javax.xml.XMLConstants.W3C_XML_SCHEMA_NS_URI);
            String root = "/org/helex/forge/cda/schema/";
            String base = "HL7-ORG-V3-2007-09/processable/multicacheschemas/";
            String ext = "HL7-ORG-V3-2007-09-EE-DL-Ext-V1/processable/multicacheschemas/";
            var schema = factory.newSchema(new javax.xml.transform.Source[] {
                new javax.xml.transform.stream.StreamSource(getClass()
                        .getResource(root + base + interaction + ".xsd")
                        .toExternalForm()),
                new javax.xml.transform.stream.StreamSource(getClass()
                        .getResource(root + ext + interaction + "_Extension.xsd")
                        .toExternalForm())
            });
            var source = new javax.xml.transform.stream.StreamSource(new java.io.ByteArrayInputStream(xml));
            if (negative) schema.newValidator().validate(source);
            else
                assertThatThrownBy(() -> schema.newValidator().validate(source))
                        .isInstanceOf(org.xml.sax.SAXException.class);
        }
    }

    @Test
    void rejectsUnsafeAndInvalidInputs() throws Exception {
        assertThatThrownBy(() -> LegacyEbmedsQueries.read(null)).isInstanceOf(NullPointerException.class);
        assertThatThrownBy(() -> LegacyEbmedsQueries.toBytes(null)).isInstanceOf(NullPointerException.class);
        for (String xml : new String[] {
            "<broken",
            "<!DOCTYPE x [<!ENTITY x 'unsafe'>]><x/>",
            "<!DOCTYPE x SYSTEM 'file:///etc/passwd'><x/>",
            "<RCMR_IN000031UV01 xmlns='urn:hl7-org:v3'/>",
            "<RCMR_IN000029UV01 xmlns='wrong'/>"
        }) {
            assertThatThrownBy(() -> LegacyEbmedsQueries.read(xml.getBytes(StandardCharsets.UTF_8)))
                    .isInstanceOf(CdaXmlException.class);
        }
        String valid = new String(current("RCMR_IN000029UV01_list.xml"), StandardCharsets.UTF_8);
        String invalid = valid.replace("</queryByParameter>", "<ext:unknown/></queryByParameter>");
        assertThatThrownBy(() -> LegacyEbmedsQueries.read(invalid.getBytes(StandardCharsets.UTF_8)))
                .isInstanceOf(CdaXmlException.class);
    }

    @Test
    void syntheticEbmedsRequestAndResponseCombinationsRoundTrip() throws Exception {
        String requestPayload = """
                <ext:DSSRequest><ext:Patient><ext:Properties><ext:BirthTimeStamp><ext:Year>2000</ext:Year></ext:BirthTimeStamp><ext:Gender>F</ext:Gender></ext:Properties><ext:Risks><ext:Pregnancy><ext:Pregnant>0</ext:Pregnant></ext:Pregnancy></ext:Risks></ext:Patient><ext:System><ext:User><ext:Language><ext:CodeValue>et</ext:CodeValue><ext:CodeSystem>1.2</ext:CodeSystem></ext:Language><ext:Nation><ext:CodeValue>EE</ext:CodeValue><ext:CodeSystem>1.2</ext:CodeSystem></ext:Nation></ext:User><ext:Application><ext:DSSVersion>test</ext:DSSVersion><ext:FeedbackType>0</ext:FeedbackType></ext:Application></ext:System></ext:DSSRequest>
                """;
        String responsePayload = """
                <ext:DSSResponse><ext:Reminders><ext:Reminder><ext:ScriptID>test</ext:ScriptID><ext:ReminderShort>before  <ext:a href="https://example.org">link</ext:a> after</ext:ReminderShort><ext:ReminderLong>long  <ext:a href="https://example.org">link</ext:a> end</ext:ReminderLong><ext:ReminderLevel>0</ext:ReminderLevel></ext:Reminder></ext:Reminders><ext:System/></ext:DSSResponse>
                """;
        String request = new String(current("RCMR_IN000029UV01_list.xml"), StandardCharsets.UTF_8);
        assertThat(request).contains("</queryByParameter>");
        byte[] requestBytes = request.replace("</queryByParameter>", requestPayload + "</queryByParameter>")
                .getBytes(StandardCharsets.UTF_8);
        assertThat(LegacyEbmedsQueries.toBytes(LegacyEbmedsQueries.read(requestBytes)))
                .isEqualTo(requestBytes);
        String response = new String(current("RCMR_IN000030UV01_list_answer.xml"), StandardCharsets.UTF_8);
        assertThat(response).contains("</ns:queryByParameter>", "<ext:queryContinuation>");
        for (boolean withRequest : new boolean[] {false, true}) {
            for (boolean withResponse : new boolean[] {false, true}) {
                String candidate = response.replace(
                                "</ns:queryByParameter>",
                                (withRequest ? requestPayload : "") + "</ns:queryByParameter>")
                        .replace(
                                "<ext:queryContinuation>",
                                (withResponse ? responsePayload : "") + "<ext:queryContinuation>");
                byte[] bytes = candidate.getBytes(StandardCharsets.UTF_8);
                byte[] roundTrip = LegacyEbmedsQueries.toBytes(LegacyEbmedsQueries.read(bytes));
                assertThat(roundTrip).isEqualTo(bytes);
                assertThat(LegacyEbmedsQueries.toBytes(LegacyEbmedsQueries.read(roundTrip)))
                        .isEqualTo(bytes);
                var factory = javax.xml.parsers.DocumentBuilderFactory.newInstance();
                factory.setNamespaceAware(true);
                var document = factory.newDocumentBuilder().parse(new java.io.ByteArrayInputStream(roundTrip));
                String ext = "urn:hl7-EE-DL-Ext:v1";
                assertThat(document.getElementsByTagNameNS(ext, "DSSRequest").getLength())
                        .isEqualTo(withRequest ? 1 : 0);
                assertThat(document.getElementsByTagNameNS(ext, "DSSResponse").getLength())
                        .isEqualTo(withResponse ? 1 : 0);
                if (withResponse) {
                    assertThat(document.getElementsByTagNameNS(ext, "ReminderShort")
                                    .item(0)
                                    .getTextContent())
                            .isEqualTo("before  link after");
                    assertThat(document.getElementsByTagNameNS(ext, "ReminderLong")
                                    .item(0)
                                    .getTextContent())
                            .isEqualTo("long  link end");
                }
            }
        }
        String invalidFacet = request.replace(
                "</queryByParameter>",
                requestPayload.replace("<ext:Gender>F", "<ext:Gender>INVALID") + "</queryByParameter>");
        assertThatThrownBy(() -> LegacyEbmedsQueries.read(invalidFacet.getBytes(StandardCharsets.UTF_8)))
                .isInstanceOf(CdaXmlException.class);
    }

    @Test
    void instanceHintsAreNeverFetched() throws Exception {
        var connections = new AtomicInteger();
        try (var server = new java.net.ServerSocket(0, 50, java.net.InetAddress.getLoopbackAddress())) {
            // Counts a connection before closing it, so a parser that fetches is counted by the time it gives up,
            // and never waits for an answer.
            Thread.ofVirtual().start(() -> {
                while (true) {
                    try (var connection = server.accept()) {
                        connections.incrementAndGet();
                    } catch (java.io.IOException closed) {
                        if (server.isClosed()) return;
                    }
                }
            });
            String address = "http://127.0.0.1:" + server.getLocalPort() + "/";
            String xml = new String(current("RCMR_IN000029UV01_list.xml"), StandardCharsets.UTF_8);
            xml = xml.replace("http://pub.e-tervis.ee/standards2/Schema/V3/", address);
            xml = xml.replace(
                    "<RCMR_IN000029UV01 ",
                    "<RCMR_IN000029UV01 xsi:noNamespaceSchemaLocation=\"" + address + "no.xsd\" ");
            assertThat(xml).contains(address + "no.xsd");
            byte[] bytes = xml.getBytes(StandardCharsets.UTF_8);
            assertThat(LegacyEbmedsQueries.toBytes(LegacyEbmedsQueries.read(bytes)))
                    .isEqualTo(bytes);
            assertThat(connections).hasValue(0);
            String entity = "<!DOCTYPE x SYSTEM '" + address + "evil'><x/>";
            assertThatThrownBy(() -> LegacyEbmedsQueries.read(entity.getBytes(StandardCharsets.UTF_8)))
                    .isInstanceOf(CdaXmlException.class);
            assertThat(connections).hasValue(0);
            // The server does count a connection.
            try (var client = new java.net.Socket(server.getInetAddress(), server.getLocalPort())) {
                client.setSoTimeout(10_000);
                assertThat(client.getInputStream().read()).isEqualTo(-1);
            }
            assertThat(connections).hasValue(1);
        }
    }

    @Test
    void rejectsUnknownAttributesAndWrongRoot() throws Exception {
        String xml = new String(current("RCMR_IN000029UV01_list.xml"), StandardCharsets.UTF_8);
        String invalidAttribute = xml.replaceFirst("<queryId ", "<queryId unexpected=\"x\" ");
        assertThat(invalidAttribute).isNotEqualTo(xml);
        assertThatThrownBy(() -> LegacyEbmedsQueries.read(invalidAttribute.getBytes(StandardCharsets.UTF_8)))
                .isInstanceOf(CdaXmlException.class);
        assertThatThrownBy(() -> LegacyEbmedsQueries.read(
                        "<RCMR_IN000032UV01 xmlns='urn:hl7-org:v3'/>".getBytes(StandardCharsets.UTF_8)))
                .isInstanceOf(CdaXmlException.class);
    }

    @Test
    void realResolverRejectsEscapesAndAllowsPinnedRelativeDependency() throws Exception {
        var resolver = LegacyEbmedsQueries.schemaResolver();
        String base =
                "https://legacy.invalid/HL7-ORG-V3-2007-09-EE-DL-Ext-V1/processable/multicacheschemas/RCMR_MT000003UV_Extension.xsd";
        var input = resolver.resolveResource(null, null, null, "../../../EBMeDS/ebmeds.xsd", base);
        try (var stream = input.getByteStream()) {
            assertThat(stream).isNotNull();
        }
        for (String id : new String[] {
            "https://example.com/evil.xsd", "file:///etc/passwd", "../../../../etc/passwd", "missing.xsd"
        }) {
            assertThatThrownBy(() -> resolver.resolveResource(null, null, null, id, base))
                    .isInstanceOf(CdaXmlException.class);
        }
    }

    @Test
    void doctypeRejectedOnOtherwiseValidMessage() throws Exception {
        String xml = new String(current("RCMR_IN000029UV01_list.xml"), StandardCharsets.UTF_8);
        var file = Files.createTempFile("ebmeds-entity", ".dtd");
        try {
            // Not well-formed, so a parser that opened the file would complain about its content instead of the
            // DOCTYPE.
            Files.writeString(file, "<!BROKEN private-sentinel");
            for (String declaration : new String[] {
                "<!DOCTYPE RCMR_IN000029UV01 [<!ENTITY x 'test'>]>",
                "<!DOCTYPE RCMR_IN000029UV01 SYSTEM '" + file.toUri() + "'>"
            }) {
                String altered = xml.replaceFirst(
                        "<RCMR_IN000029UV01",
                        java.util.regex.Matcher.quoteReplacement(declaration + "<RCMR_IN000029UV01"));
                assertThat(altered).contains(declaration);
                assertThatThrownBy(() -> LegacyEbmedsQueries.read(altered.getBytes(StandardCharsets.UTF_8)))
                        .isInstanceOf(CdaXmlException.class)
                        .hasMessageContaining("disallow-doctype-decl");
            }
        } finally {
            Files.deleteIfExists(file);
        }
    }

    @Test
    void secondReaderReadsWhenNothingIsBroken() throws Exception {
        // The control for the tests below: what they break is the only reason their reader fails.
        byte[] valid = current("RCMR_IN000029UV01_list.xml");
        try (var loader = secondReader(null)) {
            assertThat(invoke(loader, valid)).isNull();
        }
    }

    @Test
    void unavailableSchemasAreReportedAsSuchOnEveryCall() throws Exception {
        byte[] valid = current("RCMR_IN000029UV01_list.xml");
        try (var loader = secondReader("legacy-ebmeds-schema/")) {
            // A message that fails before the schemas are needed still reports its own error.
            assertThat(failure(loader, "<broken".getBytes(StandardCharsets.UTF_8)))
                    .hasMessageStartingWith("cannot read legacy EBMeDS query: ");
            // The JVM reports the first failure and the later ones as different errors.
            assertThat(failure(loader, valid))
                    .hasMessage("cannot load the legacy EBMeDS schemas")
                    .hasCauseInstanceOf(ExceptionInInitializerError.class);
            assertThat(failure(loader, valid))
                    .hasMessage("cannot load the legacy EBMeDS schemas")
                    .hasCauseInstanceOf(NoClassDefFoundError.class);
        }
    }

    @Test
    void brokenSchemaFactoryIsReportedAsSuchOnEveryCall(@TempDir Path services) throws Exception {
        byte[] valid = current("RCMR_IN000029UV01_list.xml");
        register(services, "javax.xml.validation.SchemaFactory", "no.Such");
        try (var loader = secondReader(null, services.toUri().toURL())) {
            assertThat(failure(loader, valid))
                    .hasMessage("cannot load the legacy EBMeDS schemas")
                    .hasStackTraceContaining("SchemaFactoryConfigurationError");
            assertThat(failure(loader, valid))
                    .hasMessage("cannot load the legacy EBMeDS schemas")
                    .hasCauseInstanceOf(NoClassDefFoundError.class)
                    .hasStackTraceContaining("SchemaFactoryConfigurationError");
        }
    }

    @Test
    void brokenParserSetupIsReportedAsSuchOnEveryCall(@TempDir Path services) throws Exception {
        byte[] valid = current("RCMR_IN000029UV01_list.xml");
        var faults = java.util.Map.of(
                "no.Such",
                javax.xml.parsers.FactoryConfigurationError.class,
                NoDoctypeBanFactory.class.getName(),
                org.xml.sax.SAXNotRecognizedException.class,
                IncompleteFactory.class.getName(),
                NoClassDefFoundError.class);
        for (var fault : faults.entrySet()) {
            register(services, "javax.xml.parsers.SAXParserFactory", fault.getKey());
            try (var loader = secondReader(null, services.toUri().toURL(), location(NoDoctypeBanFactory.class))) {
                for (int call = 0; call < 2; call++)
                    assertThat(failure(loader, valid))
                            .hasMessage("cannot set up the XML parser for legacy EBMeDS queries")
                            .hasCauseInstanceOf(fault.getValue());
            }
        }
    }

    /** A parser factory that supports every feature but the DOCTYPE ban. */
    public static final class NoDoctypeBanFactory extends UnusableFactory {
        @Override
        public void setFeature(String name, boolean value) throws org.xml.sax.SAXNotRecognizedException {
            if (name.endsWith("/disallow-doctype-decl")) throw new org.xml.sax.SAXNotRecognizedException(name);
        }
    }

    /** A parser factory that needs a class which is not installed. */
    public static final class IncompleteFactory extends UnusableFactory {
        @Override
        public void setFeature(String name, boolean value) {
            throw new NoClassDefFoundError("no/Such");
        }
    }

    public abstract static class UnusableFactory extends javax.xml.parsers.SAXParserFactory {
        @Override
        public javax.xml.parsers.SAXParser newSAXParser() {
            throw new AssertionError("a parser that could not be set up must not be used");
        }

        @Override
        public boolean getFeature(String name) {
            return false;
        }
    }

    private static void register(Path services, String service, String provider) throws Exception {
        Files.writeString(
                Files.createDirectories(services.resolve("META-INF/services")).resolve(service), provider);
    }

    private static URL location(Class<?> type) {
        return type.getProtectionDomain().getCodeSource().getLocation();
    }

    /** A class loader with its own copy of the reader, so that its schemas load anew.
     * It does not find resources whose name contains {@code hidden}.
     */
    private static URLClassLoader secondReader(String hidden, URL... more) throws Exception {
        URL[] urls = Arrays.copyOf(more, more.length + 2);
        urls[more.length] = location(LegacyEbmedsQueries.class);
        // The build keeps resources apart from classes.
        String manifest = "org/helex/forge/cda/legacy-ebmeds-schema/files.txt";
        String url = LegacyEbmedsQueries.class.getResource("/" + manifest).toString();
        urls[more.length + 1] = java.net
                .URI
                .create(url.substring(0, url.length() - manifest.length()))
                .toURL();
        return new URLClassLoader(urls, ClassLoader.getPlatformClassLoader()) {
            @Override
            public URL findResource(String name) {
                return hidden != null && name.contains(hidden) ? null : super.findResource(name);
            }
        };
    }

    /** What the loader's copy of the reader throws for the message. */
    private static Throwable failure(ClassLoader loader, byte[] xml) throws Exception {
        Throwable thrown = invoke(loader, xml);
        assertThat(thrown).isInstanceOf(InvocationTargetException.class);
        // The copy's exception class is not this test's, so the name is compared.
        assertThat(thrown.getCause().getClass().getName()).isEqualTo(CdaXmlException.class.getName());
        return thrown.getCause();
    }

    /** Read with the loader's copy of the reader and the XML factories that the loader finds. */
    private static Throwable invoke(ClassLoader loader, byte[] xml) throws Exception {
        var read = loader.loadClass(LegacyEbmedsQueries.class.getName()).getMethod("read", byte[].class);
        var thread = Thread.currentThread();
        var before = thread.getContextClassLoader();
        thread.setContextClassLoader(loader);
        try {
            return catchThrowable(() -> read.invoke(null, (Object) xml));
        } finally {
            thread.setContextClassLoader(before);
        }
    }

    @Test
    void resolverConfinesPaths() {
        String base = "https://legacy.invalid/one/two/item.xsd";
        assertThat(LegacyEbmedsQueries.resolvePath(base, "../safe.xsd", Set.of("one/safe.xsd")))
                .isEqualTo("one/safe.xsd");
        for (String path :
                new String[] {"https://example.com/x", "file:///etc/passwd", "../../../../etc/passwd", "missing.xsd"})
            assertThatThrownBy(() -> LegacyEbmedsQueries.resolvePath(base, path, Set.of("one/safe.xsd")))
                    .isInstanceOf(CdaXmlException.class);
    }
}
