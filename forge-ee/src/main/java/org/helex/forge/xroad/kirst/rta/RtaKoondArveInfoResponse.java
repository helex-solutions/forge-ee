package org.helex.forge.xroad.kirst.rta;

import java.util.List;
import org.helex.forge.xroad.kirst.common.KirstNs;
import org.helex.forge.xroad.kirst.common.Vead;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code rta_koond_arve_infoResponse} — the payer's consolidated invoices for the period. The echoed
 * {@code <request>} is ignored (the transport mapper does not fail on unknown properties); only
 * {@code <response>} is bound.
 */
@JacksonXmlRootElement(localName = "rta_koond_arve_infoResponse", namespace = KirstNs.NS)
public record RtaKoondArveInfoResponse(
        @JacksonXmlProperty(localName = "response") Response response) {

    /** {@code rta_koondArveInfoResponseType} — the koondarve summaries plus any messages. */
    public record Response(
            @JacksonXmlProperty(localName = "raviarved") Raviarved raviarved,
            @JacksonXmlProperty(localName = "vead") Vead vead) {}

    /** {@code koondarvedType} — the list of consolidated invoices. */
    public record Raviarved(
            @JacksonXmlProperty(localName = "item") @JacksonXmlElementWrapper(useWrapping = false)
            List<RtaKoondarve> item) {}

    /** Convenience: the koondarve summaries, or an empty list. */
    public List<RtaKoondarve> koondarve() {
        return response == null
                        || response.raviarved() == null
                        || response.raviarved().item() == null
                ? List.of()
                : response.raviarved().item();
    }
}
