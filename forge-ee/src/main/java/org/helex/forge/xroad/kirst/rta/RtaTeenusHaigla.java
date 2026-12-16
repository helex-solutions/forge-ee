package org.helex.forge.xroad.kirst.rta;

import java.time.LocalDate;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code rtaTeenusHaiglaType} — one hospital-type ({@code haiglaliik}) a price-list service is tied
 * to, with its name and validity window. Response-path (no namespace); the {@code <xsd:all>} content
 * model is order-insensitive. Only {@code haiglaliik} is mandatory.
 */
public record RtaTeenusHaigla(
        @JacksonXmlProperty(localName = "haiglaliik") String haiglaliik,
        @JacksonXmlProperty(localName = "haiglaliikNimi") String haiglaliikNimi,
        @JacksonXmlProperty(localName = "kehtibAlatesKp") LocalDate kehtibAlatesKp,
        @JacksonXmlProperty(localName = "kehtibKuniKp") LocalDate kehtibKuniKp) {}
