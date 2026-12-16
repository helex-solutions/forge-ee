package org.helex.forge.xroad.kirst.rta;

import java.math.BigDecimal;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/** {@code rtaDrgType} — the payer DRG result on a priced raviarve. */
public record RtaDrg(
        @JacksonXmlProperty(localName = "drgKood") String drgKood,
        @JacksonXmlProperty(localName = "drgKoodNimi") String drgKoodNimi,
        @JacksonXmlProperty(localName = "drgErand") String drgErand,
        @JacksonXmlProperty(localName = "drgPiirhind") BigDecimal drgPiirhind,
        @JacksonXmlProperty(localName = "drgMaksumus") BigDecimal drgMaksumus,
        @JacksonXmlProperty(localName = "drgOsakaal") BigDecimal drgOsakaal) {}
