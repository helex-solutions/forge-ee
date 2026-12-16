package org.helex.forge.xroad.kirst.rta;

import java.time.LocalDate;
import org.helex.forge.xroad.kirst.common.Vead;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rtaDokVastusType} — the payer's per-invoice submission result: assigned id
 * ({@code arveHkId}), status, priced result ({@code raviarveVastus}), and messages ({@code vead}).
 * Correlated to the submitted invoice by {@code arveJrk}.
 */
public record RtaDokVastus(
        @JacksonXmlProperty(localName = "arveJrk") Integer arveJrk,
        @JacksonXmlProperty(localName = "arveNumber") String arveNumber,
        @JacksonXmlProperty(localName = "loodudKp") LocalDate loodudKp,
        @JacksonXmlProperty(localName = "arveHkId") String arveHkId,
        @JacksonXmlProperty(localName = "arveStaatus") String arveStaatus,

        @JacksonXmlProperty(localName = "rahastamiseAllikas")
        String rahastamiseAllikas,

        @JacksonXmlProperty(localName = "raviarveVastus") RtaVastus raviarveVastus,
        @JacksonXmlProperty(localName = "vead") Vead vead) {

    /** True when the payer returned no error-severity message. */
    public boolean accepted() {
        return vead == null || !vead.hasError();
    }
}
