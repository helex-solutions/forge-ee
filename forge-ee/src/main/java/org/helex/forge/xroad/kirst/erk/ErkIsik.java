package org.helex.forge.xroad.kirst.erk;

import java.time.LocalDate;
import java.util.List;
import org.helex.forge.xroad.kirst.common.IsikLiht;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code erkIsikType} — one person in an {@code erkkaardi_taotlus2} result: their identity, the
 * insurance-coverage flags, and the cards issued to them. Read-path record; Jackson matches
 * leniently by local name. Note the coverage fields are <em>not</em> plain booleans in the WSDL —
 * {@code onPikkKindlustatus} is a date, {@code onLyhikeKindlustatus} is a string, only
 * {@code onELKindlustatus} is boolean.
 *
 * @param isik                 the person ({@code isikLihtType})
 * @param onPikkKindlustatus   long-term (national) insurance date, when covered ({@code xsd:date}, optional)
 * @param onLyhikeKindlustatus short-term insurance marker ({@code xsd:string}, optional)
 * @param onELKindlustatus     whether the person has EU insurance coverage ({@code xsd:boolean}, optional)
 * @param kaart                the cards issued to the person ({@code erkKaartVaadeType}, repeating)
 */
public record ErkIsik(
        @JacksonXmlProperty(localName = "isik") IsikLiht isik,

        @JacksonXmlProperty(localName = "onPikkKindlustatus")
        LocalDate onPikkKindlustatus,

        @JacksonXmlProperty(localName = "onLyhikeKindlustatus")
        String onLyhikeKindlustatus,

        @JacksonXmlProperty(localName = "onELKindlustatus") Boolean onELKindlustatus,

        @JacksonXmlProperty(localName = "kaart") @JacksonXmlElementWrapper(useWrapping = false)
        List<ErkKaart> kaart) {

    /** Convenience: the issued cards, or an empty list. */
    public List<ErkKaart> cards() {
        return kaart == null ? List.of() : kaart;
    }
}
