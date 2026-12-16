package org.helex.forge.xroad.kirst.rta;

import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/** {@code rtaKoefitsiendidType} — the contract-coefficient list wrapper (response-path). */
public record RtaKoefitsiendid(
        @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
        List<RtaKoefitsient> item) {}
