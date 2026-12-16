package org.helex.forge.xroad.tam.common;

import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/** {@code valjundisoovType} — the requested output shape: a sequence of {@code <omadus>} properties. */
public record Valjundisoov(
        @JacksonXmlProperty(localName = "omadus") @JacksonXmlElementWrapper(useWrapping = false)
        List<TamOmadus> omadus) {

    /** The standard practitioner-detail output request: full set ({@code komplekt=tis}), no history. */
    public static Valjundisoov practitionerDetail() {
        return new Valjundisoov(List.of(new TamOmadus("komplekt", "tis"), new TamOmadus("ajaloo-pikkus", "0")));
    }
}
