package org.helex.forge.xroad.kirst.rta;

import java.math.BigDecimal;
import java.time.LocalDate;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/** {@code rtaTeenusVastusType} — one priced service line returned by the payer. */
public record RtaTeenusVastus(
        @JacksonXmlProperty(localName = "teenusJrk") Integer teenusJrk,
        @JacksonXmlProperty(localName = "teenusKood") String teenusKood,
        @JacksonXmlProperty(localName = "teenusKp") LocalDate teenusKp,
        @JacksonXmlProperty(localName = "teenusKellaaeg") String teenusKellaaeg,
        @JacksonXmlProperty(localName = "teenusPiirhind") BigDecimal teenusPiirhind,
        @JacksonXmlProperty(localName = "teenusKogus") BigDecimal teenusKogus,
        @JacksonXmlProperty(localName = "emo") Boolean emo,
        @JacksonXmlProperty(localName = "teenusKoefVaartus") BigDecimal teenusKoefVaartus,

        @JacksonXmlProperty(localName = "teenusKoef2Vaartus")
        BigDecimal teenusKoef2Vaartus,

        @JacksonXmlProperty(localName = "teenusMaksumus") BigDecimal teenusMaksumus) {}
