package org.helex.forge.xroad.tam.tto17;

import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code tto17loamuudatusResponse} — the registry codes of organizations changed in the requested
 * period ({@code asutused/item[]}, IXE.04.2). The caller re-queries each via {@code tto16kehtivus}
 * and upserts the refreshed {@code mdm.Organization}.
 */
@JacksonXmlRootElement(localName = "tto17loamuudatusResponse", namespace = "http://tam.x-road.eu/")
public record Tto17LoamuudatusResponse(
        @JacksonXmlProperty(localName = "asutused") Asutused asutused) {

    /** Wrapper for the changed-organization codes ({@code asutused/item[]}). */
    public record Asutused(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<String> item) {}
}
