package org.helex.forge.xroad.kirst.rta;

import java.util.List;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/** {@code rtaVastusType} — the priced result: DRG block, totals, per-line cost. */
public record RtaVastus(
        @JacksonXmlProperty(localName = "drg") RtaDrg drg,
        @JacksonXmlProperty(localName = "arveSummad") RtaSummad arveSummad,
        @JacksonXmlProperty(localName = "arveTeenused") Teenused arveTeenused,

        @JacksonXmlProperty(localName = "lepinguKoefitsiendid")
        RtaKoefitsiendid lepinguKoefitsiendid) {

    /** {@code rtaTeenusVastusedType} — the priced service-lines wrapper. */
    public record Teenused(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<RtaTeenusVastus> item) {}
}
