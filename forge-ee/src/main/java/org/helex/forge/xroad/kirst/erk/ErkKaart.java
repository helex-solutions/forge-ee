package org.helex.forge.xroad.kirst.erk;

import java.time.LocalDate;
import org.helex.forge.xroad.kirst.common.IgaAadress;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code erkKaartVaadeType} — a view of one issued European Health Insurance Card: its number, the
 * validity window, the current lifecycle status, and where/when it was sent. Read-path record;
 * Jackson matches leniently by local name.
 *
 * @param number       card number
 * @param kehtivAlates valid-from date
 * @param kehtivKuni   valid-until date
 * @param staatus      lifecycle status ({@code kaartStaatus}: {@code E0001} Registreeritud /
 *                     {@code E0012} Trükkimisel / {@code E0016} at the fund / {@code E0017} Kehtetu /
 *                     {@code E0018} Kehtiv)
 * @param kuhuSaadetud dispatch channel ({@code erkKuhuSaadetudType}: {@code kiri} by post / {@code byroo} to bureau)
 * @param kuhuAadress  address the card was sent to ({@code igaAadressType})
 * @param saatmiseAeg  registration / dispatch date
 */
public record ErkKaart(
        @JacksonXmlProperty(localName = "number") String number,
        @JacksonXmlProperty(localName = "kehtivAlates") LocalDate kehtivAlates,
        @JacksonXmlProperty(localName = "kehtivKuni") LocalDate kehtivKuni,
        @JacksonXmlProperty(localName = "staatus") String staatus,
        @JacksonXmlProperty(localName = "kuhuSaadetud") String kuhuSaadetud,
        @JacksonXmlProperty(localName = "kuhuAadress") IgaAadress kuhuAadress,
        @JacksonXmlProperty(localName = "saatmiseAeg") LocalDate saatmiseAeg) {}
