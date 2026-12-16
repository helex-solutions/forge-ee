package org.helex.forge.xroad.ravimiregister.atc;

import java.time.LocalDate;
import java.util.List;
import org.helex.forge.xroad.ravimiregister.common.Kuupaev;
import org.helex.forge.xroad.ravimiregister.common.Ravimiregister;
import org.helex.forge.xroad.ravimiregister.common.StringItems;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * Wire messages for the ATC domain: {@code ATCKlassifikaatorid} (changed codes since a date) and
 * {@code ATCKlassifikaatoridByIDArray} (full detail for a batch of codes).
 */
public final class AtcMessages {

    private AtcMessages() {}

    /** {@code ATCKlassifikaatorid} request — {@code keha} is an optional {@code <kuupaev>} filter. */
    @JacksonXmlRootElement(localName = Ravimiregister.Service.ATC_CHANGES, namespace = Ravimiregister.NS)
    public record ChangesRequest(
            @JacksonXmlProperty(localName = "keha") Kuupaev keha) {
        public static ChangesRequest since(LocalDate date) {
            return new ChangesRequest(Kuupaev.since(date));
        }

        public static ChangesRequest all() {
            return new ChangesRequest(Kuupaev.none());
        }
    }

    /** {@code ATCKlassifikaatoridResponse} — {@code keha} holds the changed ATC codes. */
    public record ChangesResponse(
            @JacksonXmlProperty(localName = "keha") StringItems keha) {
        public List<String> ids() {
            return keha == null ? List.of() : keha.ids();
        }
    }

    /** {@code ATCKlassifikaatoridByIDArray} request — {@code keha} is the batch of ATC codes. */
    @JacksonXmlRootElement(localName = Ravimiregister.Service.ATC_DETAILS, namespace = Ravimiregister.NS)
    public record DetailsRequest(
            @JacksonXmlProperty(localName = "keha") StringItems keha) {
        public static DetailsRequest of(List<String> ids) {
            return new DetailsRequest(StringItems.of(ids));
        }
    }

    /** {@code ATCKlassifikaatoridByIDArrayResponse} — {@code keha} holds the ATC detail records. */
    public record DetailsResponse(
            @JacksonXmlProperty(localName = "keha") Items keha) {
        public List<AtcClassifier> items() {
            return keha == null || keha.item() == null ? List.of() : keha.item();
        }
    }

    /** {@code ArrayOfATCKlassifikaator}. */
    public record Items(
            @JacksonXmlProperty(localName = "Item") @JacksonXmlElementWrapper(useWrapping = false)
            List<AtcClassifier> item) {}
}
