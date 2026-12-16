package org.helex.forge.xroad.kirst.leping;

import java.time.LocalDate;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code lepingRahalineLisaType} — a financial-annex header on a contract: which annex ({@code
 * lepinguLiik} × {@code aasta} × {@code poolaasta}), its name, and — for a proposal — its status
 * and response deadline. The annex rows are fetched separately via {@link RahalineLisaDetailRequest}.
 *
 * @param lepinguLiik       contract kind ({@code lepinguLiikType}: 2 üldarstiabi, 3 eriarstiabi, …)
 * @param aasta             annex year
 * @param poolaasta         half-year ({@code rtaPoolaastaType}: {@code 1} / {@code 2} / {@code Y} full year)
 * @param nimi              annex name
 * @param ettepanekuStaatus proposal status ({@code lepingEttepanekStaatusType}, optional)
 * @param vastamiseTahtaeg  proposal response deadline (optional)
 */
public record LepingRahalineLisa(
        @JacksonXmlProperty(localName = "lepinguLiik") String lepinguLiik,
        @JacksonXmlProperty(localName = "aasta") Integer aasta,
        @JacksonXmlProperty(localName = "poolaasta") String poolaasta,
        @JacksonXmlProperty(localName = "nimi") String nimi,
        @JacksonXmlProperty(localName = "ettepanekuStaatus") String ettepanekuStaatus,
        @JacksonXmlProperty(localName = "vastamiseTahtaeg") LocalDate vastamiseTahtaeg) {}
