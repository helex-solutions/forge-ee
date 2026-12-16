package org.helex.forge.xroad.kirst.rta;

import java.time.LocalDate;
import org.helex.forge.xroad.kirst.common.KirstNs;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rtaElDokAndmedType} — the entitlement-document data of a patient insured in another EU
 * member state, carried on a raviarve. Request-path — every property carries the namespace-strict
 * {@link KirstNs#NS}.
 */
public record RtaElDokAndmed(
        @JacksonXmlProperty(localName = "dokumendiLiik", namespace = KirstNs.NS)
        String dokumendiLiik,

        @JacksonXmlProperty(localName = "dokumendiNumber", namespace = KirstNs.NS)
        String dokumendiNumber,

        @JacksonXmlProperty(localName = "valjastatudKp", namespace = KirstNs.NS)
        LocalDate valjastatudKp,

        @JacksonXmlProperty(localName = "kehtibAlatesKp", namespace = KirstNs.NS)
        LocalDate kehtibAlatesKp,

        @JacksonXmlProperty(localName = "kehtibKuniKp", namespace = KirstNs.NS)
        LocalDate kehtibKuniKp,

        @JacksonXmlProperty(localName = "padevaAsutuseKood", namespace = KirstNs.NS)
        String padevaAsutuseKood) {}
