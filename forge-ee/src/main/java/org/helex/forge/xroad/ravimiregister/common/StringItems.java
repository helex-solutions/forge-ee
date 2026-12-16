package org.helex.forge.xroad.ravimiregister.common;

import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * WSDL {@code ArrayOfString} — a {@code keha} carrying repeated unwrapped {@code <Item>} string
 * elements. Serves double duty: the ID list returned by every {@code changes} response, and the ID
 * batch sent in every {@code ByIDArray} request.
 */
public record StringItems(
        @JacksonXmlProperty(localName = "Item") @JacksonXmlElementWrapper(useWrapping = false)
        List<String> item) {

    public static StringItems of(List<String> ids) {
        return new StringItems(ids);
    }

    /** Never-null accessor for the contained IDs. */
    public List<String> ids() {
        return item == null ? List.of() : item;
    }
}
