package org.helex.forge.xroad.ravimiregister.compensation;

import java.time.LocalDate;
import java.util.List;
import org.helex.forge.xroad.ravimiregister.common.Kuupaev;
import org.helex.forge.xroad.ravimiregister.common.Ravimiregister;
import org.helex.forge.xroad.ravimiregister.common.StringItems;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/** Wire messages for the reimbursement domain ({@code soodustused} / {@code soodustusedByIDArray}). */
public final class CompensationMessages {

    private CompensationMessages() {}

    @JacksonXmlRootElement(localName = Ravimiregister.Service.COMPENSATION_CHANGES, namespace = Ravimiregister.NS)
    public record ChangesRequest(
            @JacksonXmlProperty(localName = "keha") Kuupaev keha) {
        public static ChangesRequest since(LocalDate date) {
            return new ChangesRequest(Kuupaev.since(date));
        }

        public static ChangesRequest all() {
            return new ChangesRequest(Kuupaev.none());
        }
    }

    public record ChangesResponse(
            @JacksonXmlProperty(localName = "keha") StringItems keha) {
        public List<String> ids() {
            return keha == null ? List.of() : keha.ids();
        }
    }

    @JacksonXmlRootElement(localName = Ravimiregister.Service.COMPENSATION_DETAILS, namespace = Ravimiregister.NS)
    public record DetailsRequest(
            @JacksonXmlProperty(localName = "keha") StringItems keha) {
        public static DetailsRequest of(List<String> ids) {
            return new DetailsRequest(StringItems.of(ids));
        }
    }

    public record DetailsResponse(
            @JacksonXmlProperty(localName = "keha") Items keha) {
        public List<Compensation> items() {
            return keha == null || keha.item() == null ? List.of() : keha.item();
        }
    }

    /** {@code ArrayOfSoodustus}. */
    public record Items(
            @JacksonXmlProperty(localName = "Item") @JacksonXmlElementWrapper(useWrapping = false)
            List<Compensation> item) {}
}
