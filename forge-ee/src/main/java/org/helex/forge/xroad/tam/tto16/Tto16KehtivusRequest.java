package org.helex.forge.xroad.tam.tto16;

import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code tto16kehtivus} request — resolve one healthcare organization's validity + activity-licence
 * profile from the TAM register by its registry code (IXE.04.1).
 */
@JacksonXmlRootElement(localName = "tto16kehtivus", namespace = "http://tam.x-road.eu/")
public record Tto16KehtivusRequest(
        @JacksonXmlProperty(localName = "kood") String kood) {

    /** Lookup by organization registry / business code. */
    public static Tto16KehtivusRequest byKood(String kood) {
        return new Tto16KehtivusRequest(kood);
    }
}
