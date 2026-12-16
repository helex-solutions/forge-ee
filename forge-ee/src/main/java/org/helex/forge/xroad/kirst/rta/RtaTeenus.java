package org.helex.forge.xroad.kirst.rta;

import java.math.BigDecimal;
import java.time.LocalDate;
import org.helex.forge.xroad.kirst.common.KirstNs;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rtaTeenusType} — one service line submitted on a raviarve. Request-path — every property
 * carries the namespace-strict {@link KirstNs#NS}. The {@code <xsd:all>} content model is
 * order-insensitive; {@code teenusKogus} is mandatory.
 */
public record RtaTeenus(
        @JacksonXmlProperty(localName = "teenusJrk", namespace = KirstNs.NS)
        Integer teenusJrk,

        @JacksonXmlProperty(localName = "teenusKood", namespace = KirstNs.NS)
        String teenusKood,

        @JacksonXmlProperty(localName = "teenusKp", namespace = KirstNs.NS)
        LocalDate teenusKp,

        @JacksonXmlProperty(localName = "teenusKellaaeg", namespace = KirstNs.NS)
        String teenusKellaaeg,

        @JacksonXmlProperty(localName = "teenusKogus", namespace = KirstNs.NS)
        BigDecimal teenusKogus,

        @JacksonXmlProperty(localName = "emo", namespace = KirstNs.NS)
        Boolean emo,

        @JacksonXmlProperty(localName = "teenusKoefVaartus", namespace = KirstNs.NS)
        BigDecimal teenusKoefVaartus,

        @JacksonXmlProperty(localName = "teenusOsutaja", namespace = KirstNs.NS)
        Osutaja teenusOsutaja,

        @JacksonXmlProperty(localName = "hambaravi", namespace = KirstNs.NS)
        RtaHambaravi hambaravi) {

    /** The medical professional who performed the service. */
    public record Osutaja(
            @JacksonXmlProperty(localName = "arstiKood", namespace = KirstNs.NS)
            String arstiKood) {}
}
