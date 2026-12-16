package org.helex.forge.xroad.tam.tvi02;

import java.time.LocalDate;
import java.util.List;
import org.helex.forge.xroad.tam.common.TamKoodid;
import org.helex.forge.xroad.tam.common.TamTulemus;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code tvi02detailResponse} — one practitioner's TVI detail record. Faithful to the published
 * {@code tvi02isikType} schema; no English renaming or business interpretation (that is the
 * adapter's mapper). Qualifications and specialities share the {@code oskused} block and are told
 * apart by {@code oskus.liik} ({@code kutse} = qualification, otherwise speciality).
 */
@JacksonXmlRootElement(localName = "tvi02detailResponse", namespace = "http://tam.x-road.eu/")
public record Tvi02DetailResponse(
        @JacksonXmlProperty(localName = "tulemus") TamTulemus tulemus,
        @JacksonXmlProperty(localName = "isik") Isik isik) {

    public record Isik(
            @JacksonXmlProperty(localName = "pohiandmed") Pohiandmed pohiandmed,
            @JacksonXmlProperty(localName = "oskused") Oskused oskused,
            @JacksonXmlProperty(localName = "tootamised") Tootamised tootamised) {}

    public record Pohiandmed(
            @JacksonXmlProperty(localName = "identifitseerimiskoodid") @JacksonXmlElementWrapper(useWrapping = false)
            List<TamKoodid> identifitseerimiskoodid,

            @JacksonXmlProperty(localName = "eesnimi") String eesnimi,
            @JacksonXmlProperty(localName = "perenimi") String perenimi) {}

    public record Oskused(
            @JacksonXmlProperty(localName = "oskus") @JacksonXmlElementWrapper(useWrapping = false)
            List<Oskus> oskus) {}

    public record Oskus(
            @JacksonXmlProperty(localName = "liik") String liik,
            @JacksonXmlProperty(localName = "kood") String kood,
            @JacksonXmlProperty(localName = "nimetus") String nimetus,
            @JacksonXmlProperty(localName = "registrikood") String registrikood,
            @JacksonXmlProperty(localName = "alates") LocalDate alates,
            @JacksonXmlProperty(localName = "kuni") LocalDate kuni,
            @JacksonXmlProperty(localName = "padevused") Padevused padevused) {

        /** True when this {@code oskus} is a qualification ({@code kutse}); otherwise a speciality. */
        public boolean isKutse() {
            return "kutse".equals(liik);
        }
    }

    public record Padevused(
            @JacksonXmlProperty(localName = "padevus") @JacksonXmlElementWrapper(useWrapping = false)
            List<Padevus> padevus) {}

    public record Padevus(
            @JacksonXmlProperty(localName = "kinnitaja") String kinnitaja,

            @JacksonXmlProperty(localName = "kehtivuse_algus")
            LocalDate kehtivuseAlgus,

            @JacksonXmlProperty(localName = "kehtivuse_lopp")
            LocalDate kehtivuseLopp) {}

    public record Tootamised(
            @JacksonXmlProperty(localName = "toosuhe") @JacksonXmlElementWrapper(useWrapping = false)
            List<Toosuhe> toosuhe) {}

    public record Toosuhe(
            @JacksonXmlProperty(localName = "registrikood") String registrikood,
            @JacksonXmlProperty(localName = "arinimi") String arinimi,

            @JacksonXmlProperty(localName = "toosuhte_algus")
            LocalDate toosuhteAlgus,

            @JacksonXmlProperty(localName = "toosuhte_lopp") LocalDate toosuhteLopp) {}
}
