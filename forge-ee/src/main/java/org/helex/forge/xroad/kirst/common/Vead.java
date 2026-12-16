package org.helex.forge.xroad.kirst.common;

import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/** {@code veadLoeteluType} — the KIRST error/warning/info list carried on most responses. */
public record Vead(
        @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
        List<VeaElement> item) {

    /** True when any contained message is error-severity. */
    public boolean hasError() {
        return item != null && item.stream().anyMatch(VeaElement::isError);
    }
}
