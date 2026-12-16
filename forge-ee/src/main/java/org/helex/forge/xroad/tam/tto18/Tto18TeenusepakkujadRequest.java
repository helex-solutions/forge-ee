package org.helex.forge.xroad.tam.tto18;

import com.fasterxml.jackson.annotation.JsonInclude;
import java.time.LocalDate;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code tto18teenusepakkujad} request — the licensed services and service places that were offered on
 * at least one day of {@code [alates, kuni]}, optionally of one health-care provider ({@code tto},
 * its business-register code). An Organization-scope service: it lists a provider's services and
 * licences, not practitioners.
 */
@JsonInclude(JsonInclude.Include.NON_NULL)
@JacksonXmlRootElement(localName = "tto18teenusepakkujad", namespace = "http://tam.x-road.eu/")
public record Tto18TeenusepakkujadRequest(
        @JacksonXmlProperty(localName = "alates") LocalDate alates,
        @JacksonXmlProperty(localName = "kuni") LocalDate kuni,
        @JacksonXmlProperty(localName = "tto") String tto) {

    /** Services of one provider over the inclusive period; {@code tto} null means every provider. */
    public static Tto18TeenusepakkujadRequest forProvider(String tto, LocalDate from, LocalDate to) {
        return new Tto18TeenusepakkujadRequest(from, to, tto);
    }
}
