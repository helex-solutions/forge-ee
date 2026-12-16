package org.helex.forge.xroad.kirst.leping;

import java.time.LocalDate;
import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code lepingVastusType} — one contract header returned by the query: number, validity window,
 * and its financial annexes ({@code rahalisedLisad}).
 */
public record LepingVastus(
        @JacksonXmlProperty(localName = "lepinguNr") String lepinguNr,
        @JacksonXmlProperty(localName = "kehtibAlatesKp") LocalDate kehtibAlatesKp,
        @JacksonXmlProperty(localName = "kehtibKuniKp") LocalDate kehtibKuniKp,
        @JacksonXmlProperty(localName = "rahalisedLisad") RahalisedLisad rahalisedLisad) {

    /** {@code rahalisedLisadType} — the financial-annex list wrapper. */
    public record RahalisedLisad(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<LepingRahalineLisa> item) {}

    /** Convenience: the contract's financial annexes, or an empty list. */
    public List<LepingRahalineLisa> annexes() {
        return rahalisedLisad == null || rahalisedLisad.item() == null ? List.of() : rahalisedLisad.item();
    }
}
