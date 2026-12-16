package org.helex.forge.xroad.kirst.common;

import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code veaElementType} — one KIRST processing message. Schema-faithful (no English renaming;
 * mapping to an EMR {@code Issue} is the ixe adapter's job).
 *
 * @param tyyp    message kind — {@code E} viga / {@code W} hoiatus / {@code I} info
 * @param kood    message code
 * @param element the offending element name (optional)
 * @param teade   human-readable message
 */
public record VeaElement(
        @JacksonXmlProperty(localName = "tyyp") String tyyp,
        @JacksonXmlProperty(localName = "kood") String kood,
        @JacksonXmlProperty(localName = "element") String element,
        @JacksonXmlProperty(localName = "teade") String teade) {

    /** True for an error-severity message (blocks acceptance). */
    public boolean isError() {
        return "E".equals(tyyp);
    }
}
