package org.helex.forge.xroad.tam.tto17;

import java.time.LocalDate;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code tto17loamuudatus} request — pull the registry codes of organizations whose activity licence
 * changed over a period (IXE.04.2), for delta refresh of {@code mdm.Organization}.
 */
@JacksonXmlRootElement(localName = "tto17loamuudatus", namespace = "http://tam.x-road.eu/")
public record Tto17LoamuudatusRequest(
        @JacksonXmlProperty(localName = "alates") LocalDate alates,
        @JacksonXmlProperty(localName = "kuni") LocalDate kuni) {

    /** Pull changes in the inclusive {@code [from, to]} window. */
    public static Tto17LoamuudatusRequest forPeriod(LocalDate from, LocalDate to) {
        return new Tto17LoamuudatusRequest(from, to);
    }
}
