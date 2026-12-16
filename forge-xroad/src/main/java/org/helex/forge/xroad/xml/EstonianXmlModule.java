package org.helex.forge.xroad.xml;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import tools.jackson.core.JsonGenerator;
import tools.jackson.core.JsonParser;
import tools.jackson.databind.DeserializationContext;
import tools.jackson.databind.SerializationContext;
import tools.jackson.databind.ValueDeserializer;
import tools.jackson.databind.ValueSerializer;
import tools.jackson.databind.module.SimpleModule;

/**
 * Estonian-registry wire-format conventions, independent of any vendor:
 *
 * <ul>
 *   <li>dates are {@code yyyy-MM-dd};
 *   <li>an "empty" date is transmitted as {@code 0000-00-00} (or blank) and must deserialise
 *       to {@code null} rather than throwing;
 *   <li>some services append a time component to a date field — only the first 10 chars are taken.
 * </ul>
 */
public final class EstonianXmlModule extends SimpleModule {

    private static final DateTimeFormatter ISO = DateTimeFormatter.ISO_LOCAL_DATE;

    public EstonianXmlModule() {
        super("EstonianXmlModule");
        addDeserializer(LocalDate.class, new EeLocalDateDeserializer());
        addSerializer(LocalDate.class, new EeLocalDateSerializer());
    }

    static boolean isEmptyDate(String s) {
        return s == null || s.isBlank() || s.startsWith("0000-00-00");
    }

    private static final class EeLocalDateDeserializer extends ValueDeserializer<LocalDate> {
        @Override
        public LocalDate deserialize(JsonParser p, DeserializationContext ctx) {
            String v = p.getValueAsString();
            if (isEmptyDate(v)) return null;
            String date = v.length() > 10 ? v.substring(0, 10) : v;
            return LocalDate.parse(date, ISO);
        }
    }

    private static final class EeLocalDateSerializer extends ValueSerializer<LocalDate> {
        @Override
        public void serialize(LocalDate value, JsonGenerator g, SerializationContext sp) {
            g.writeString(ISO.format(value));
        }
    }
}
