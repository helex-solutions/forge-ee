package org.helex.forge.xroad.tam.tht;

import com.fasterxml.jackson.annotation.JsonInclude;
import java.time.LocalDate;
import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code tervishoiutootajamuudatus} request — the health-care workers whose register entry changed in
 * {@code [muudatused_alates, muudatused_kuni]}, with their current record. {@code muudatused_kuni}
 * absent means up to today; the WSDL advises yesterday as the upper bound, as today may still change.
 */
@JsonInclude(JsonInclude.Include.NON_NULL)
@JacksonXmlRootElement(localName = "tervishoiutootajamuudatus", namespace = "http://tam.x-road.eu/")
public record TervishoiutootajamuudatusRequest(
        @JacksonXmlProperty(localName = "muudatused_alates") LocalDate muudatusedAlates,
        @JacksonXmlProperty(localName = "muudatused_kuni") LocalDate muudatusedKuni,
        @JacksonXmlProperty(localName = "muudatuse_tyybid") MuudatuseTyybid muudatuseTyybid,
        @JacksonXmlProperty(localName = "thtootaja_kutsed") ThtootajaKutsed thtootajaKutsed) {

    /** Change type: registered as a health-care worker. */
    public static final int REGISTERED = 1;
    /** Change type: registered for a speciality. */
    public static final int SPECIALITY_ADDED = 4;
    /** Change type: removed from the register. */
    public static final int REMOVED = 6;
    /** Change type: name changed. */
    public static final int NAME_CHANGED = 7;
    /** Change type: speciality removed. */
    public static final int SPECIALITY_REMOVED = 10;
    /** Change type: workplaces changed. */
    public static final int WORKPLACES_CHANGED = 11;

    /** Every change of every profession over the inclusive period ({@code to} null = up to today). */
    public static TervishoiutootajamuudatusRequest forPeriod(LocalDate from, LocalDate to) {
        return new TervishoiutootajamuudatusRequest(from, to, null, null);
    }

    /** {@code muudatuseType} — the change types to return (see the constants). */
    public record MuudatuseTyybid(
            @JacksonXmlProperty(localName = "muudatus") @JacksonXmlElementWrapper(useWrapping = false)
            List<Integer> muudatus) {}

    /**
     * The professions to return ({@code kutseType}): {@code Arst}, {@code Hambaarst}, {@code Õde},
     * {@code ÕdeR}, {@code Ämmaemand}, {@code Logopeed}, {@code Füsioterapeut},
     * {@code Kliiniline psühholoog}.
     */
    public record ThtootajaKutsed(
            @JacksonXmlProperty(localName = "kutse") @JacksonXmlElementWrapper(useWrapping = false)
            List<String> kutse) {}
}
