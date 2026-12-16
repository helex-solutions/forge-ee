package org.helex.forge.xroad.ravimiregister.compensation;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * WSDL {@code Soodustus} — a health insurance fund reimbursement rule for a package. Feeds
 * {@code meds.reimbursement} (a national extension the health insurance fund publishes).
 *
 * @param haigus disease id — resolved against the tx RHK-10 CodeSystem by the adapter (the
 *     ravimiregister {@code haigused}/{@code diagnoosid} services are intentionally NOT consumed).
 * @param arstierialad prescriber specialities allowed to prescribe reimbursably.
 */
public record Compensation(
        @JacksonXmlProperty(localName = "id") Long id,
        @JacksonXmlProperty(localName = "pakendiKood") String pakendiKood,
        @JacksonXmlProperty(localName = "protsent") BigDecimal protsent,
        @JacksonXmlProperty(localName = "kehtibAlates") LocalDate kehtibAlates,
        @JacksonXmlProperty(localName = "kehtibKuni") LocalDate kehtibKuni,
        @JacksonXmlProperty(localName = "haigus") Long haigus,
        @JacksonXmlProperty(localName = "vanusAlates") BigDecimal vanusAlates,
        @JacksonXmlProperty(localName = "vanusKuni") BigDecimal vanusKuni,
        @JacksonXmlProperty(localName = "arstierialad") Specialities arstierialad,
        @JacksonXmlProperty(localName = "esmane") Boolean esmane,
        @JacksonXmlProperty(localName = "markused") String markused,
        @JacksonXmlProperty(localName = "markusekood") Long markusekood,

        @JacksonXmlProperty(localName = "tingitudToovoimetusest")
        Boolean tingitudToovoimetusest,

        @JacksonXmlProperty(localName = "tingitudVanaduspensionist")
        Boolean tingitudVanaduspensionist,

        @JacksonXmlProperty(localName = "soodusaluseKood") String soodusaluseKood) {

    /** {@code ArrayOfArstieriala}. */
    public record Specialities(
            @JacksonXmlProperty(localName = "Item") @JacksonXmlElementWrapper(useWrapping = false)
            List<Speciality> item) {}

    /** {@code Arstieriala} — a prescriber speciality (code + name). */
    public record Speciality(
            @JacksonXmlProperty(localName = "kood") String kood,
            @JacksonXmlProperty(localName = "nimi") String nimi) {}

    /** Never-null accessor for the contained specialities. */
    public List<Speciality> specialities() {
        return arstierialad == null || arstierialad.item() == null ? List.of() : arstierialad.item();
    }
}
