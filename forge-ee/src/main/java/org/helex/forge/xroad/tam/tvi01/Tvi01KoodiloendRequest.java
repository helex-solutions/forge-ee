package org.helex.forge.xroad.tam.tvi01;

import com.fasterxml.jackson.annotation.JsonInclude;
import java.time.LocalDate;
import java.util.List;
import org.helex.forge.xroad.tam.common.Valjundisoov;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code tvi01koodiloend} request — the personal codes of health-care persons who hold at least one
 * skill code of the given groups (e.g. {@code K11}, doctor), optionally only
 * those with a significant change in a period.
 *
 * <p>Despite its name the service returns no reference code list: its answer is a list of
 * {@code tamKoodType} triples that are personal codes ({@code liik=isikukood.evs585}). The WSDL title is
 * "Tervisevaldkonna isikute isikukoodid". {@code isikKuulubOskusgruppidesse} is required and must occur
 * exactly once; TAM answers its absence with {@code veakood 5}.
 */
@JsonInclude(JsonInclude.Include.NON_NULL)
@JacksonXmlRootElement(localName = "tvi01koodiloend", namespace = "http://tam.x-road.eu/")
public record Tvi01KoodiloendRequest(
        @JacksonXmlProperty(localName = "isikKuulubOskusgruppidesse")
        IsikKuulubOskusgruppidesse isikKuulubOskusgruppidesse,

        @JacksonXmlProperty(localName = "isikOmabMuudatust") IsikOmabMuudatust isikOmabMuudatust,
        @JacksonXmlProperty(localName = "valjundisoov") Valjundisoov valjundisoov) {

    /**
     * Persons holding any skill of {@code oskusGrupid} who had a significant change in
     * {@code [changedFrom, changedTo]}; {@code changedFrom} null means no change filter, {@code changedTo}
     * null means up to today.
     */
    public static Tvi01KoodiloendRequest inGroups(
            List<String> oskusGrupid, LocalDate changedFrom, LocalDate changedTo) {
        IsikOmabMuudatust changes = changedFrom == null ? null : new IsikOmabMuudatust(changedFrom, changedTo);
        return new Tvi01KoodiloendRequest(
                new IsikKuulubOskusgruppidesse(
                        List.of(new IsikKuulubGruppi(new OskusGrupid(List.copyOf(oskusGrupid)), null, null))),
                changes,
                null);
    }

    /** {@code tvi01onOlemasType} — one or more {@code IsikKuulubGruppi} conditions. */
    public record IsikKuulubOskusgruppidesse(
            @JacksonXmlProperty(localName = "IsikKuulubGruppi") @JacksonXmlElementWrapper(useWrapping = false)
            List<IsikKuulubGruppi> isikKuulubGruppi) {}

    /**
     * {@code tvi01IsikuOskusgrupid} — holds at least one of {@code oskusGrupid}, optionally within
     * {@code [ajavahemikAlates, ajavahemikKuni]}.
     */
    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record IsikKuulubGruppi(
            @JacksonXmlProperty(localName = "oskusGrupid") OskusGrupid oskusGrupid,

            @JacksonXmlProperty(localName = "ajavahemikAlates")
            LocalDate ajavahemikAlates,

            @JacksonXmlProperty(localName = "ajavahemikKuni")
            LocalDate ajavahemikKuni) {}

    /** The skill codes ({@code oskusGrupp}), e.g. {@code K11} (doctor). */
    public record OskusGrupid(
            @JacksonXmlProperty(localName = "oskusGrupp") @JacksonXmlElementWrapper(useWrapping = false)
            List<String> oskusGrupp) {}

    /** {@code tvi01onMuudatusType} — significant changes in {@code [muudatusedAlates, muudatusedKuni]}. */
    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record IsikOmabMuudatust(
            @JacksonXmlProperty(localName = "muudatusedAlates")
            LocalDate muudatusedAlates,

            @JacksonXmlProperty(localName = "muudatusedKuni")
            LocalDate muudatusedKuni) {}
}
