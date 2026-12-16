package org.helex.forge.xroad.xml;

import tools.jackson.databind.DeserializationFeature;
import tools.jackson.databind.MapperFeature;
import tools.jackson.databind.SerializationFeature;
import tools.jackson.databind.cfg.DateTimeFeature;
import tools.jackson.databind.cfg.EnumFeature;
import tools.jackson.databind.cfg.JsonNodeFeature;
import tools.jackson.dataformat.xml.XmlMapper;
import tools.jackson.dataformat.xml.XmlReadFeature;
import tools.jackson.dataformat.xml.XmlWriteFeature;

/**
 * The shared {@link XmlMapper} for binding X-Road wire records (the SOAP body) to/from XML.
 * Configured leniently — registries add fields over time and weakly populate optional ones —
 * and with the {@link EstonianXmlModule} format conventions. Thread-safe; reuse the singleton.
 *
 * <p>Jackson 3 changed defaults that reach the wire, so the mapper pins each of them to the value
 * Jackson 2 had, and the XML stays byte for byte what it was:
 *
 * <ul>
 *   <li>{@link XmlWriteFeature#WRITE_NULLS_AS_XSI_NIL} off: a {@code null} component is written as an
 *       empty element, not {@code xsi:nil="true"}.
 *   <li>{@link XmlWriteFeature#AUTO_DETECT_XSI_TYPE}, {@link XmlReadFeature#AUTO_DETECT_XSI_TYPE},
 *       {@link XmlWriteFeature#UNWRAP_ROOT_OBJECT_NODE} and {@link
 *       XmlWriteFeature#WRITE_XML_SCHEMA_CONFORMING_FLOATS} off.
 *   <li>{@link MapperFeature#SORT_PROPERTIES_ALPHABETICALLY} off: elements keep the record's order
 *       where no {@code @JsonPropertyOrder} names it — an {@code xsd:sequence} is ordered.
 *   <li>{@link MapperFeature#FIX_FIELD_NAME_UPPER_CASE_PREFIX} off, {@link
 *       MapperFeature#USE_GETTERS_AS_SETTERS}, {@link MapperFeature#ALLOW_FINAL_FIELDS_AS_MUTATORS} and
 *       {@link MapperFeature#DEFAULT_VIEW_INCLUSION} on, {@link MapperFeature#ALLOW_VOID_VALUED_PROPERTIES}
 *       off: the same properties are found.
 *   <li>{@link EnumFeature#WRITE_ENUMS_USING_TO_STRING} and {@link EnumFeature#READ_ENUMS_USING_TO_STRING}
 *       off: an enum by its name.
 *   <li>{@link SerializationFeature#FAIL_ON_EMPTY_BEANS} on, {@link
 *       DeserializationFeature#FAIL_ON_NULL_FOR_PRIMITIVES} and {@link
 *       DeserializationFeature#FAIL_ON_TRAILING_TOKENS} off, {@link
 *       JsonNodeFeature#STRIP_TRAILING_BIGDECIMAL_ZEROES} on.
 *   <li>{@link DateTimeFeature#WRITE_DURATIONS_AS_TIMESTAMPS} on.
 * </ul>
 *
 * <p>One default is not pinned back: {@link DateTimeFeature#WRITE_DATES_AS_TIMESTAMPS} stays off.
 * Jackson 2's {@code XmlMapper} had it on but no java.time support registered, so the {@code
 * OffsetDateTime} of a wire record could be neither written nor read; Jackson 3 has java.time built
 * in, and an {@code xsd:dateTime} is ISO-8601 text. No wire record holds a {@code java.util.Date}.
 */
public final class XRoadXml {

    private static final XmlMapper MAPPER = build();

    private XRoadXml() {}

    public static XmlMapper mapper() {
        return MAPPER;
    }

    private static XmlMapper build() {
        return XmlMapper.builder()
                .addModule(new EstonianXmlModule())
                .disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES)
                .enable(DeserializationFeature.ACCEPT_EMPTY_STRING_AS_NULL_OBJECT)
                .disable(XmlWriteFeature.WRITE_NULLS_AS_XSI_NIL)
                .disable(XmlWriteFeature.AUTO_DETECT_XSI_TYPE)
                .disable(XmlReadFeature.AUTO_DETECT_XSI_TYPE)
                .disable(XmlWriteFeature.UNWRAP_ROOT_OBJECT_NODE)
                .disable(XmlWriteFeature.WRITE_XML_SCHEMA_CONFORMING_FLOATS)
                .disable(MapperFeature.SORT_PROPERTIES_ALPHABETICALLY)
                .disable(MapperFeature.FIX_FIELD_NAME_UPPER_CASE_PREFIX)
                .enable(MapperFeature.USE_GETTERS_AS_SETTERS)
                .enable(MapperFeature.ALLOW_FINAL_FIELDS_AS_MUTATORS)
                .enable(MapperFeature.DEFAULT_VIEW_INCLUSION)
                .disable(MapperFeature.ALLOW_VOID_VALUED_PROPERTIES)
                .disable(EnumFeature.WRITE_ENUMS_USING_TO_STRING)
                .disable(EnumFeature.READ_ENUMS_USING_TO_STRING)
                .enable(SerializationFeature.FAIL_ON_EMPTY_BEANS)
                .disable(DeserializationFeature.FAIL_ON_NULL_FOR_PRIMITIVES)
                .disable(DeserializationFeature.FAIL_ON_TRAILING_TOKENS)
                .enable(JsonNodeFeature.STRIP_TRAILING_BIGDECIMAL_ZEROES)
                .disable(DateTimeFeature.WRITE_DATES_AS_TIMESTAMPS)
                .enable(DateTimeFeature.WRITE_DURATIONS_AS_TIMESTAMPS)
                .build();
    }
}
