package org.helex.forge.xroad.rr.guardianship;

import java.time.LocalDate;
import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * Estonian Population Register guardianship/custody query response (IXE.07): the subject's custodial
 * relationships ({@code seos[]}) plus an error envelope ({@code cviga_kood} / {@code cviga_tekst}).
 *
 * <p><strong>Provisional wire shape.</strong> As with {@link GuardianshipRequest}, the exact RR
 * element names are pending confirmation with the national health IT centre; this follows RR conventions and must be
 * checked against the published WSDL before production use. An <em>empty</em> {@code seos} list is a valid result (no
 * relationships on record) and must be treated as fail-closed by the consumer, never as an error.
 */
@JacksonXmlRootElement(localName = "RRsicSeosedResponseType")
public record GuardianshipResponse(
        @JacksonXmlProperty(localName = "response") Response response) {

    /** The result body: an optional error code/text and the relationships array. */
    public record Response(
            @JacksonXmlProperty(localName = "cviga_kood") String errorCode,
            @JacksonXmlProperty(localName = "cviga_tekst") String errorText,

            @JacksonXmlProperty(localName = "seos") @JacksonXmlElementWrapper(useWrapping = false)
            List<Seos> seosed) {

        /** True when the service reported no error ({@code cviga_kood} absent / {@code "0"}). */
        public boolean ok() {
            return errorCode == null || errorCode.isBlank() || "0".equals(errorCode.trim());
        }
    }

    /** A single custodial relationship ({@code seos}). */
    public record Seos(
            @JacksonXmlProperty(localName = "cisikukood") String isikukood,
            @JacksonXmlProperty(localName = "croll") String roll,
            @JacksonXmlProperty(localName = "csuund") String suund,

            @JacksonXmlProperty(localName = "dkehtiv_alates")
            LocalDate kehtivAlates,

            @JacksonXmlProperty(localName = "dkehtiv_kuni") LocalDate kehtivKuni) {}
}
