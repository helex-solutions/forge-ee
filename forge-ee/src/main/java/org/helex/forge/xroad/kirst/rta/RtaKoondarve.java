package org.helex.forge.xroad.kirst.rta;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code koondarveType} — one base document (raviarve) with its number, contract partner, creation
 * date, speciality and total, plus the settlement documents ({@code arveldus[]}) that reference it.
 * Returned by {@code rta_koond_arve_info} for a period; the EMR reconciles each document against the
 * treatment invoices its {@code arveldus} settle. Response-path (no namespace).
 */
public record RtaKoondarve(
        @JacksonXmlProperty(localName = "arveHkId") String arveHkId,
        @JacksonXmlProperty(localName = "arveNumber") String arveNumber,
        @JacksonXmlProperty(localName = "lepingupartner") String lepingupartner,
        @JacksonXmlProperty(localName = "loodudKp") LocalDate loodudKp,
        @JacksonXmlProperty(localName = "eriala") String eriala,
        @JacksonXmlProperty(localName = "arveSumma") BigDecimal arveSumma,
        @JacksonXmlProperty(localName = "valuuta") String valuuta,
        @JacksonXmlProperty(localName = "arveldus") Arveldus arveldus) {

    /** {@code rtaArveldusedType} — the settlement documents that reference this base document. */
    public record Arveldus(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<RtaArveldus> item) {}

    /** Convenience: the settlement documents, or an empty list. */
    public List<RtaArveldus> settlements() {
        return arveldus == null || arveldus.item() == null ? List.of() : arveldus.item();
    }
}
