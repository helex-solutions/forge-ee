package org.helex.forge.xroad.kirst.leping;

import java.util.List;
import org.helex.forge.xroad.kirst.common.Vead;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code leping_rahaline_lisaResponse} — the annex-detail result. The echoed {@code <request>} is
 * ignored (the transport mapper does not fail on unknown properties); only {@code <response>} is
 * bound.
 */
@JacksonXmlRootElement(localName = "leping_rahaline_lisaResponse", namespace = RahalineLisaDetailRequest.NS)
public record RahalineLisaDetailResponse(
        @JacksonXmlProperty(localName = "response") Response response) {

    /** {@code rahalineLisaDetailResponseType} — the annex detail plus the processing messages. */
    public record Response(
            @JacksonXmlProperty(localName = "rahalineLisaDetail")
            RahalineLisaDetail rahalineLisaDetail,

            @JacksonXmlProperty(localName = "vead") Vead vead) {}

    /** {@code rahalineLisaDetailType} — the annex-row list wrapper. */
    public record RahalineLisaDetail(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<RahalineLisaRida> item) {}

    /** Convenience: the annex rows, or an empty list. */
    public List<RahalineLisaRida> rows() {
        return response == null
                        || response.rahalineLisaDetail() == null
                        || response.rahalineLisaDetail().item() == null
                ? List.of()
                : response.rahalineLisaDetail().item();
    }
}
