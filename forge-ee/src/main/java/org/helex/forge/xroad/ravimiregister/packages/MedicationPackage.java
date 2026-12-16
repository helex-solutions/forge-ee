package org.helex.forge.xroad.ravimiregister.packages;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import org.helex.forge.xroad.ravimiregister.medicationform.MedicationForm;
import tools.jackson.dataformat.xml.annotation.JacksonXmlElementWrapper;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * WSDL {@code Pakend} ({@code pakendidByIDArray} v4) — the richest payload in the registry and the
 * spine of the MEDS catalogue. One package fans out into several FHIR Medication-Definition
 * resources: {@code meds.packaged_product} (this record), {@code meds.medicinal_product} (via
 * {@link #ravimikaartId}), {@code meds.manufactured_item}/{@code administrable_product} (via
 * {@link #ravimvorm} + {@link #manustamisviisid}), and {@code meds.ingredient} (via
 * {@link #toimeained}). ATC links go through the tx-owned {@code atc} CodeSystem.
 *
 * <p>Fields new in v4 vs. the legacy integration (kept because they unlock downstream features):
 * {@link #immuniseerimisHaigused} (drives the immunisation catalogue), {@link #pohitoimeaineKogus}
 * + units (primary-ingredient strength), {@link #tarneraskus} (supply-shortage notice),
 * {@link #riskid} (risk-minimisation material), {@link #ravimiinfo}/{@link #kasutusjuhend}.
 *
 * <p>Lenient by construction: unknown elements are ignored and empty strings bind to {@code null}
 * (see {@code XRoadXml}). {@code dateTime} fields bind to {@link LocalDate} (time component dropped).
 */
public record MedicationPackage(
        @JacksonXmlProperty(localName = "kood") String kood,
        @JacksonXmlProperty(localName = "ravimikaartID") Long ravimikaartId,
        @JacksonXmlProperty(localName = "nimetus") String nimetus,
        @JacksonXmlProperty(localName = "takuuluvus") String takuuluvus,
        @JacksonXmlProperty(localName = "ATCkoodid") AtcCodes atcKoodid,
        @JacksonXmlProperty(localName = "ravimvorm") MedicationForm ravimvorm,
        @JacksonXmlProperty(localName = "kogusPakendis") String kogusPakendis,
        @JacksonXmlProperty(localName = "markus") String markus,
        @JacksonXmlProperty(localName = "toimeained") Ingredients toimeained,
        @JacksonXmlProperty(localName = "pakendisisu") Contents pakendisisu,

        @JacksonXmlProperty(localName = "valjastNarkRetseptiga")
        Boolean valjastNarkRetseptiga,

        @JacksonXmlProperty(localName = "valjastKorduvRetseptiga")
        Boolean valjastKorduvRetseptiga,

        @JacksonXmlProperty(localName = "pakendiLisand") String pakendiLisand,
        @JacksonXmlProperty(localName = "valjastRetseptiga") Boolean valjastRetseptiga,

        @JacksonXmlProperty(localName = "valjastNarkMaxKogus")
        String valjastNarkMaxKogus,

        @JacksonXmlProperty(localName = "valjastMaxKogus") String valjastMaxKogus,

        @JacksonXmlProperty(localName = "valjastKogusePiirang")
        Boolean valjastKogusePiirang,

        @JacksonXmlProperty(localName = "maaletoomiseTaotluseLiik")
        String maaletoomiseTaotluseLiik,

        @JacksonXmlProperty(localName = "PakendiLiik") String pakendiLiik,
        @JacksonXmlProperty(localName = "RetseptinoueLiik") String retseptinoueLiik,
        @JacksonXmlProperty(localName = "NarkLiik") String narkLiik,
        @JacksonXmlProperty(localName = "Ravimiinfo") String ravimiinfo,
        @JacksonXmlProperty(localName = "Kasutusjuhend") String kasutusjuhend,
        @JacksonXmlProperty(localName = "tarneraskus") SupplyShortage tarneraskus,
        @JacksonXmlProperty(localName = "riskid") Risks riskid,
        @JacksonXmlProperty(localName = "SPCLinkEst") String spcLinkEst,
        @JacksonXmlProperty(localName = "PILLinkEst") String pilLinkEst,
        @JacksonXmlProperty(localName = "SPCLinkEng") String spcLinkEng,
        @JacksonXmlProperty(localName = "PILLinkEng") String pilLinkEng,
        @JacksonXmlProperty(localName = "PILLinkRus") String pilLinkRus,
        @JacksonXmlProperty(localName = "MyygiloaHoidja") String myygiloaHoidja,
        @JacksonXmlProperty(localName = "Tootja") String tootja,

        @JacksonXmlProperty(localName = "ViimatiSisseToodud")
        LocalDate viimatiSisseToodud,

        @JacksonXmlProperty(localName = "Turvaelemendid") Boolean turvaelemendid,
        @JacksonXmlProperty(localName = "Manustamisviisid") Routes manustamisviisid,
        @JacksonXmlProperty(localName = "LoomaliigidEst") AnimalSpecies loomaliigidEst,
        @JacksonXmlProperty(localName = "LoomaliigidEng") AnimalSpecies loomaliigidEng,

        @JacksonXmlProperty(localName = "PohitoimeaineKogus")
        BigDecimal pohitoimeaineKogus,

        @JacksonXmlProperty(localName = "PohitoimeaineKogusYhikEt")
        String pohitoimeaineKogusYhikEt,

        @JacksonXmlProperty(localName = "PohitoimeaineKogusYhikEng")
        String pohitoimeaineKogusYhikEng,

        @JacksonXmlProperty(localName = "immuniseerimisHaigused")
        ImmunisationDiseases immuniseerimisHaigused) {

    // --- Nested array wrappers (WSDL ArrayOf* types) ------------------------------------------

    /** {@code ArrayOfPakendATCKood}. */
    public record AtcCodes(
            @JacksonXmlProperty(localName = "Item") @JacksonXmlElementWrapper(useWrapping = false)
            List<AtcCode> item) {}

    /** {@code PakendATCKood}. */
    public record AtcCode(
            @JacksonXmlProperty(localName = "kood") String kood) {}

    /** {@code ArrayOfPakendToimeaine}. */
    public record Ingredients(
            @JacksonXmlProperty(localName = "Item") @JacksonXmlElementWrapper(useWrapping = false)
            List<Ingredient> item) {}

    /** {@code PakendToimeaine} — a strength-bearing substance-in-package line. */
    public record Ingredient(
            @JacksonXmlProperty(localName = "jarjekorraNr") Integer jarjekorraNr,
            @JacksonXmlProperty(localName = "toimeaineID") Long toimeaineId,

            @JacksonXmlProperty(localName = "toimeaineYhikus")
            BigDecimal toimeaineYhikus,

            @JacksonXmlProperty(localName = "toimeaineYhikusYhik")
            String toimeaineYhikusYhik,

            @JacksonXmlProperty(localName = "yhikusuurus") BigDecimal yhikusuurus,

            @JacksonXmlProperty(localName = "yhikusuurusYhik")
            String yhikusuurusYhik,

            @JacksonXmlProperty(localName = "pakendisisuID") Long pakendisisuId) {}

    /** {@code ArrayOfPakendSisu}. */
    public record Contents(
            @JacksonXmlProperty(localName = "Item") @JacksonXmlElementWrapper(useWrapping = false)
            List<Content> item) {}

    /** {@code PakendSisu} — one packaging layer (pieces/size). */
    public record Content(
            @JacksonXmlProperty(localName = "PakendKood") String pakendKood,
            @JacksonXmlProperty(localName = "TykkideArv") BigDecimal tykkideArv,

            @JacksonXmlProperty(localName = "TykkideArvuYhik")
            String tykkideArvuYhik,

            @JacksonXmlProperty(localName = "TykiSuurus") BigDecimal tykiSuurus,

            @JacksonXmlProperty(localName = "TykiSuurusYhik")
            String tykiSuurusYhik,

            @JacksonXmlProperty(localName = "Kirjeldus") String kirjeldus,
            @JacksonXmlProperty(localName = "PakendisisuID") Long pakendisisuId) {}

    /** {@code ArrayOfPakendManustamisviis}. */
    public record Routes(
            @JacksonXmlProperty(localName = "Item") @JacksonXmlElementWrapper(useWrapping = false)
            List<Route> item) {}

    /** {@code PakendManustamisviis} — an administration route (Estonian name only). */
    public record Route(
            @JacksonXmlProperty(localName = "nimiEesti") String nimiEesti) {}

    /** {@code ArrayOfString} used for the veterinary animal-species lists. */
    public record AnimalSpecies(
            @JacksonXmlProperty(localName = "Item") @JacksonXmlElementWrapper(useWrapping = false)
            List<String> item) {}

    /** {@code ArrayOfRisk}. */
    public record Risks(
            @JacksonXmlProperty(localName = "Item") @JacksonXmlElementWrapper(useWrapping = false)
            List<Risk> item) {}

    /** {@code Risk} — risk-minimisation material. */
    public record Risk(
            @JacksonXmlProperty(localName = "riskiOlemus") String riskiOlemus,

            @JacksonXmlProperty(localName = "riskiKirjeldusPatsiendile")
            String riskiKirjeldusPatsiendile,

            @JacksonXmlProperty(localName = "riskiKirjeldusTervishoiutootajale")
            String riskiKirjeldusTervishoiutootajale,

            @JacksonXmlProperty(localName = "failid") RiskFiles failid) {}

    /** {@code ArrayOfRiskFail}. */
    public record RiskFiles(
            @JacksonXmlProperty(localName = "Item") @JacksonXmlElementWrapper(useWrapping = false)
            List<RiskFile> item) {}

    /** {@code RiskFail}. */
    public record RiskFile(
            @JacksonXmlProperty(localName = "liik") String liik,
            @JacksonXmlProperty(localName = "asukoht") String asukoht,
            @JacksonXmlProperty(localName = "tyyp") String tyyp,
            @JacksonXmlProperty(localName = "sugu") String sugu,
            @JacksonXmlProperty(localName = "keel") String keel,
            @JacksonXmlProperty(localName = "nimi") String nimi) {}

    /** {@code Tarneraskus} — supply-shortage notice. */
    public record SupplyShortage(
            @JacksonXmlProperty(localName = "teavitusTekst") String teavitusTekst,
            @JacksonXmlProperty(localName = "algusKp") LocalDate algusKp,
            @JacksonXmlProperty(localName = "selgitavTekst") String selgitavTekst,
            @JacksonXmlProperty(localName = "oletatavLopp") String oletatavLopp,
            @JacksonXmlProperty(localName = "loppKp") LocalDate loppKp) {}

    /** {@code ArrayOfImmuniseerimisHaigus}. */
    public record ImmunisationDiseases(
            @JacksonXmlProperty(localName = "Item") @JacksonXmlElementWrapper(useWrapping = false)
            List<ImmunisationDisease> item) {}

    /** {@code ImmuniseerimisHaigus} — a disease this package immunises against. Feeds MEDS immunisation. */
    public record ImmunisationDisease(
            @JacksonXmlProperty(localName = "nimetus") String nimetus,
            @JacksonXmlProperty(localName = "kood") String kood) {}

    // --- Never-null accessors -----------------------------------------------------------------

    public List<AtcCode> atcCodes() {
        return atcKoodid == null || atcKoodid.item() == null ? List.of() : atcKoodid.item();
    }

    public List<Ingredient> ingredients() {
        return toimeained == null || toimeained.item() == null ? List.of() : toimeained.item();
    }

    public List<Content> contents() {
        return pakendisisu == null || pakendisisu.item() == null ? List.of() : pakendisisu.item();
    }

    public List<Route> routes() {
        return manustamisviisid == null || manustamisviisid.item() == null ? List.of() : manustamisviisid.item();
    }

    public List<ImmunisationDisease> immunisationDiseases() {
        return immuniseerimisHaigused == null || immuniseerimisHaigused.item() == null
                ? List.of()
                : immuniseerimisHaigused.item();
    }
}
