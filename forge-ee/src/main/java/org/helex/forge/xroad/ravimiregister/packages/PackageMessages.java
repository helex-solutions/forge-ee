package org.helex.forge.xroad.ravimiregister.packages;

import java.time.LocalDate;
import java.util.List;
import org.helex.forge.xroad.ravimiregister.common.Kuupaev;
import org.helex.forge.xroad.ravimiregister.common.Ravimiregister;
import org.helex.forge.xroad.ravimiregister.common.StringItems;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * Wire messages for the packages domain ({@code pakendid} / {@code pakendidByIDArray} v4).
 *
 * <p>Unlike the classifier {@code changes} requests, {@code pakendid} takes a structured
 * {@link Request} body: a "changed since" date plus two mandatory filters — {@code ravimiLiik}
 * (human vs. veterinary) and {@code retseptinoueLiik} (prescription class). MEDS syncs human
 * medications only.
 */
public final class PackageMessages {

    private PackageMessages() {}

    /** {@code RavimiLiik} — human medications. */
    public static final String RAVIMI_LIIK_HUMAN = "inim";
    /** {@code RavimiLiik} — veterinary (out of scope for MEDS). */
    public static final String RAVIMI_LIIK_VET = "veterinaar";
    /** {@code RetseptinoueLiik} — all prescription classes. */
    public static final String RETSEPTINOUE_ALL = "kxik";

    /** {@code PakendidRequest} — the structured {@code keha} of the changes request. */
    public record Request(
            @JacksonXmlProperty(localName = "muudatusedAlates")
            Kuupaev muudatusedAlates,

            @JacksonXmlProperty(localName = "ravimiLiik") String ravimiLiik,

            @JacksonXmlProperty(localName = "retseptinoueLiik")
            String retseptinoueLiik) {}

    /** {@code pakendid} request. */
    @JacksonXmlRootElement(localName = Ravimiregister.Service.PACKAGE_CHANGES, namespace = Ravimiregister.NS)
    public record ChangesRequest(
            @JacksonXmlProperty(localName = "keha") Request keha) {

        /** Human medications, all prescription classes, changed since {@code date} (null ⇒ all). */
        public static ChangesRequest human(LocalDate date) {
            return new ChangesRequest(new Request(Kuupaev.since(date), RAVIMI_LIIK_HUMAN, RETSEPTINOUE_ALL));
        }
    }

    /** {@code pakendidResponse} — changed package codes. */
    public record ChangesResponse(
            @JacksonXmlProperty(localName = "keha") StringItems keha) {
        public List<String> ids() {
            return keha == null ? List.of() : keha.ids();
        }
    }

    /** {@code pakendidByIDArray} request — the batch of package codes. */
    @JacksonXmlRootElement(localName = Ravimiregister.Service.PACKAGE_DETAILS, namespace = Ravimiregister.NS)
    public record DetailsRequest(
            @JacksonXmlProperty(localName = "keha") StringItems keha) {
        public static DetailsRequest of(List<String> ids) {
            return new DetailsRequest(StringItems.of(ids));
        }
    }

    /** {@code pakendidByIDArrayResponse} — the package detail records. */
    public record DetailsResponse(
            @JacksonXmlProperty(localName = "keha") Items keha) {
        public List<MedicationPackage> items() {
            return keha == null || keha.item() == null ? List.of() : keha.item();
        }
    }

    /** {@code ArrayOfPakend}. */
    public record Items(
            @JacksonXmlProperty(localName = "Item") @JacksonXmlElementWrapper(useWrapping = false)
            List<MedicationPackage> item) {}
}
