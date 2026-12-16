package org.helex.forge.xroad.ravimiregister.vaccine;

import java.math.BigDecimal;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * WSDL {@code VaktsiiniAnnus} — one vaccine dose product. Seeds the MEDS immunisation vaccine
 * subset (complementing the J07* ATC view) with primary-ingredient strength.
 *
 * <p>Note: the registry provides no dosing <em>schedule</em> (intervals/ages) — that comes from the
 * national immunisation schedule, not this service. {@link #toimeained} is a free-text summary of
 * the active ingredients, not a structured list.
 */
public record VaccineDose(
        @JacksonXmlProperty(localName = "nimi") String nimi,
        @JacksonXmlProperty(localName = "kood") String kood,
        @JacksonXmlProperty(localName = "ATC") String atc,
        @JacksonXmlProperty(localName = "toimeained") String toimeained,
        @JacksonXmlProperty(localName = "kogus") String kogus,

        @JacksonXmlProperty(localName = "pohitoimeaineKogus")
        BigDecimal pohitoimeaineKogus,

        @JacksonXmlProperty(localName = "pohitoimeaineYhik") String pohitoimeaineYhik,
        @JacksonXmlProperty(localName = "myygiloaHoidja") String myygiloaHoidja) {}
