package org.helex.forge.xroad.ravimiregister.vaccine;

import java.util.List;
import org.helex.forge.xroad.ravimiregister.common.Ravimiregister;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * Wire messages for the vaccine-dose domain ({@code vaktsiiniAnnused}). A single full pull — the
 * operation takes no input and there is no {@code ByIDArray} companion.
 */
public final class VaccineMessages {

    private VaccineMessages() {}

    /** {@code vaktsiiniAnnused} request — an empty element, no parameters. */
    @JacksonXmlRootElement(localName = Ravimiregister.Service.VACCINE_DOSES, namespace = Ravimiregister.NS)
    public record Request() {}

    /** {@code vaktsiiniAnnusedResponse} — the full vaccine-dose list. */
    public record Response(
            @JacksonXmlProperty(localName = "keha") Items keha) {
        public List<VaccineDose> items() {
            return keha == null || keha.item() == null ? List.of() : keha.item();
        }
    }

    /** {@code ArrayOfVaktsiiniAnnus}. */
    public record Items(
            @JacksonXmlProperty(localName = "Item") @JacksonXmlElementWrapper(useWrapping = false)
            List<VaccineDose> item) {}
}
