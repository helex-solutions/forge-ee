package org.helex.forge.xroad.tam.common;

import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/** {@code tamKoodidType} — a sequence of {@code <kood>} codes (unwrapped). */
public record TamKoodid(
        @JacksonXmlProperty(localName = "kood") @JacksonXmlElementWrapper(useWrapping = false)
        List<TamKood> kood) {}
