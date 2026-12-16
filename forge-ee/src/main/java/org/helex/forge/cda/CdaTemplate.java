package org.helex.forge.cda;

import java.util.List;
import java.util.Objects;
import java.util.Optional;
import org.helex.forge.cda.v3.II;
import org.helex.forge.cda.v3.POCDMT000040ClinicalDocument;

/**
 * One version of one national document template: the version tag a document is built against.
 *
 * <p>A national document declares its template as {@code <templateId root="1.3.6.1.4.1.28284.6.1.1"
 * extension="{template root}.{version}"/>} — the inpatient epicrisis v10 is {@code
 * 1.3.6.1.4.1.28284.6.1.1.1.10}. The generated classes are the same for every version (the
 * template versions share one schema set); what a version fixes is the content rules the
 * national Schematron checks, so a mapper declares the one {@code CdaTemplate} it implements and
 * the document is stamped with exactly that.
 *
 * <p><b>Version policy.</b> A constant here is never edited: a new national revision is a new
 * constant ({@code EPICRISIS_INPATIENT_V11}) next to the old one, and the old one stays until
 * nothing builds against it. A template whose version this library does not know is unknown —
 * {@link #declaredBy} answers empty and nothing guesses. If a revision ever changes the schema
 * itself, its schema set is vendored beside the current one and generated into its own package.
 *
 * <p><b>Send and read.</b> {@link #KNOWN} is what a builder may stamp — the current version of each format —
 * and {@link #forTemplateId} / {@link #declaredBy} look only there. {@link #READABLE} adds, per template root, the two
 * previous template versions the national health IT centre published (its policy: a received document of the last three
 * versions is read; a root with fewer published versions has fewer); {@link #readableTemplateId} / {@link
 * #readableDeclaredBy} look there. A readable-only constant is never stamped ({@link #sendable()} is {@code false}).
 *
 * <p><b>Format versions with a minor part.</b> The national health IT centre publishes some formats with a dotted
 * version (<i>Saatekirja vastus</i> 10.1, <i>Saatekiri ambulatoorsele vastuvõtule</i> 5.1). The template OID of such a
 * version is the one of its major version: the format page of version 10.1 names OID {@code
 * 1.3.6.1.4.1.28284.6.1.1.64.10}, and the national health IT centre's 10.1 sample documents declare {@code
 * templateId/@extension="1.3.6.1.4.1.28284.6.1.1.64.10"}. So {@link #version} is the major version, and a minor
 * revision of the format (a new list in the data description, new samples) changes no constant here.
 *
 * @param root the template root, e.g. {@code 1.3.6.1.4.1.28284.6.1.1.1} (inpatient epicrisis)
 * @param version the template version, e.g. {@code 10}
 * @param documentTypeCode the document type code ({@code ClinicalDocument/code/@code})
 * @param documentTypeCodeSystem the version of the document type list the template uses
 * @param title the document title the national samples carry
 * @param caseTypeCode the case type ({@code encompassingEncounter/code}, {@code ext:encounter/ext:code}),
 *     {@code null} when the template fixes none
 * @param caseTypeCodeSystem the version of the case type list the template uses, {@code null} when its
 *     documents carry no case
 */
public record CdaTemplate(
        String root,
        int version,
        String documentTypeCode,
        String documentTypeCodeSystem,
        String title,
        String caseTypeCode,
        String caseTypeCodeSystem) {

    /** {@code templateId/@root} of every national document: the template family. */
    public static final String TEMPLATE_FAMILY = "1.3.6.1.4.1.28284.6.1.1";

    /** Inpatient epicrisis (statsionaarne epikriis), template version 10. */
    public static final CdaTemplate EPICRISIS_INPATIENT_V10 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.1",
            10,
            "1",
            "1.3.6.1.4.1.28284.6.2.1.3.1",
            "Statsionaarne epikriis",
            "STAT",
            "1.3.6.1.4.1.28284.6.2.1.5.1");

    /** Outpatient epicrisis (ambulatoorne epikriis), template version 11. */
    public static final CdaTemplate EPICRISIS_OUTPATIENT_V11 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.5",
            11,
            "2",
            "1.3.6.1.4.1.28284.6.2.1.3.1",
            "Ambulatoorne epikriis",
            "AMB",
            "1.3.6.1.4.1.28284.6.2.1.5.1");

    /** Day-care epicrisis (päevaravi epikriis), template version 6. */
    public static final CdaTemplate EPICRISIS_DAY_CARE_V6 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.6",
            6,
            "3",
            "1.3.6.1.4.1.28284.6.2.1.3.9",
            "Päevaravi epikriis",
            "SS",
            "1.3.6.1.4.1.28284.6.2.1.5.3");

    // The referral formats (document type 63.x) and the referral answer (type 64). Each constant is the national health
    // IT centre's published format: the OID and the current version from the format page
    // (https://teabekeskus.tehik.ee/et/vormingud/<slug>/<version>, as read 2026-11-10), the document type code, the
    // version of the document type list, the title and the case type as the national health IT centre's sample document
    // of that version carries them (AKK: https://akk.tehik.ee/public_data_structure/<slug>/<version>, samples
    // downloaded from the format page's file list). A format whose sample carries no encompassingEncounter has no case
    // type here.

    /**
     * Referral to inpatient care (saatekiri haiglaravile, SK_HR), template version 4 (format 4.1, valid from
     * 30.9.2020). https://teabekeskus.tehik.ee/et/vormingud/saatekiri-haiglaravile/4.1 — OID {@code
     * 1.3.6.1.4.1.28284.6.1.1.63.1.4}; sample "Saatekiri haiglaravile.xml".
     */
    public static final CdaTemplate REFERRAL_INPATIENT_V4 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.1",
            4,
            "63.1",
            "1.3.6.1.4.1.28284.6.2.1.3.8",
            "Saatekiri haiglaravile",
            "STAT",
            "1.3.6.1.4.1.28284.6.2.1.5.2");

    /**
     * Referral to an outpatient visit (saatekiri ambulatoorsele vastuvõtule, SK_AMB), template version 5
     * (format 5.1, valid from 30.9.2020).
     * https://teabekeskus.tehik.ee/et/vormingud/saatekiri-ambulatoorsele-vastuvotule/5.1 — OID {@code
     * 1.3.6.1.4.1.28284.6.1.1.63.3.5}; sample "Saatekiri ambulatoorsele vastuvotule.xml".
     */
    public static final CdaTemplate REFERRAL_OUTPATIENT_V5 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.3",
            5,
            "63.3",
            "1.3.6.1.4.1.28284.6.2.1.3.6",
            "Saatekiri ambulatoorsele vastuvõtule",
            "AMB",
            "1.3.6.1.4.1.28284.6.2.1.5.2");

    /**
     * Referral to a nursing service (saatekiri õendusabiteenusele, SK_ÕT), template version 4 (format 4.1,
     * valid from 30.9.2020). https://teabekeskus.tehik.ee/et/vormingud/saatekiri-oendusabiteenusele/4.1 —
     * OID {@code 1.3.6.1.4.1.28284.6.1.1.63.4.4}; sample "Saatekiri oendusabiteenusele.xml". The sample's
     * case type is home nursing ({@code HH}, case type list {@code …6.2.1.5.3}); the format admits the other
     * nursing case types, so the case type is the document's, not the template's.
     */
    public static final CdaTemplate REFERRAL_NURSING_V4 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.4",
            4,
            "63.4",
            "1.3.6.1.4.1.28284.6.2.1.3.9",
            "Saatekiri õendusabiteenusele",
            null,
            "1.3.6.1.4.1.28284.6.2.1.5.3");

    /**
     * Referral to an examination (saatekiri uuringule, SK_U), template version 3 (valid from 11.12.2025).
     * https://teabekeskus.tehik.ee/et/vormingud/saatekiri-uuringule/3.0 — OID {@code
     * 1.3.6.1.4.1.28284.6.1.1.63.5.3}; sample "saatekiri_uuringule.xml" (no encompassingEncounter).
     */
    public static final CdaTemplate REFERRAL_EXAMINATION_V3 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.5",
            3,
            "63.5",
            "1.3.6.1.4.1.28284.6.2.1.3.12",
            "Saatekiri uuringule",
            null,
            null);

    /**
     * Referral to a laboratory analysis (saatekiri analüüsile, SK_A), template version 3 (valid from
     * 11.12.2025). https://teabekeskus.tehik.ee/et/vormingud/saatekiri-analuusile/3.0 — OID {@code
     * 1.3.6.1.4.1.28284.6.1.1.63.6.3}; sample "saatekiri_analüüsile.xml" (its templateId reads {@code
     * …63.5.3}, the examination referral's; the OID of the format page and the Schematron SK.EY.01-4 —
     * template {@code …63.6} goes with type 63.6 — are followed here).
     */
    public static final CdaTemplate REFERRAL_ANALYSIS_V3 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.6",
            3,
            "63.6",
            "1.3.6.1.4.1.28284.6.2.1.3.12",
            "Saatekiri analüüsile",
            null,
            null);

    /**
     * Referral to a procedure or a service (saatekiri protseduurile või teenusele, SK_PVT), template version
     * 3 (valid from 11.12.2025). https://teabekeskus.tehik.ee/et/vormingud/saatekiri-protseduurile-voi-teenusele/3.0
     * — OID {@code 1.3.6.1.4.1.28284.6.1.1.63.7.3}; sample "saatekiri_protseduurile.xml" (its templateId
     * reads {@code …63.5.3}; the format page's OID is followed, as for the analysis referral).
     */
    public static final CdaTemplate REFERRAL_PROCEDURE_V3 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.7",
            3,
            "63.7",
            "1.3.6.1.4.1.28284.6.2.1.3.12",
            "Saatekiri protseduurile või teenusele",
            null,
            null);

    /**
     * Referral to an e-consultation (saatekiri e-konsultatsioonile, SK_EK), template version 6 (format 6.1,
     * valid from 16.5.2022). https://teabekeskus.tehik.ee/et/vormingud/saatekiri-e-konsultatsioonile/6.1 —
     * OID {@code 1.3.6.1.4.1.28284.6.1.1.63.9.6}; sample "Saatekiri e-konsultatsioonile.xml".
     */
    public static final CdaTemplate REFERRAL_E_CONSULTATION_V6 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.9",
            6,
            "63.9",
            "1.3.6.1.4.1.28284.6.2.1.3.6",
            "Saatekiri e-konsultatsioonile",
            "AMB",
            "1.3.6.1.4.1.28284.6.2.1.5.2");

    /**
     * Referral answer (saatekirja vastus, SKV), also of an e-consultation, template version 10 (format 10.1,
     * valid from 2.11.2026; format 10 valid 16.4.2024–2.11.2026 has the same OID).
     * https://teabekeskus.tehik.ee/et/vormingud/saatekirja-vastus/10.1 — OID {@code
     * 1.3.6.1.4.1.28284.6.1.1.64.10}; sample "Vastus_saatekirjale.xml" (no encompassingEncounter).
     */
    public static final CdaTemplate REFERRAL_ANSWER_V10 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.64", 10, "64", "1.3.6.1.4.1.28284.6.2.1.3.1", "Vastus saatekirjale", null, null);

    // Previous template versions, readable only (the national health IT centre's policy: a received document of the
    // last three published template versions of a format is read). Never stamped by a builder: KNOWN does not hold
    // them.
    // OID per version: the format page's version list (https://teabekeskus.tehik.ee/et/vormingud/<format>/<version>,
    // read 2026-11-10); type, list version, title and case type: the national health IT centre's sample of that version
    // (AKK file id).

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/statsionaarne-epikriis/9.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.1.9}; AKK sample file 4598.
     */
    public static final CdaTemplate EPICRISIS_INPATIENT_V9 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.1",
            9,
            "1",
            "1.3.6.1.4.1.28284.6.2.1.3.1",
            "Statsionaarne epikriis",
            "STAT",
            "1.3.6.1.4.1.28284.6.2.1.5.1");

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/statsionaarne-epikriis/8.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.1.8}; AKK sample file 4591.
     */
    public static final CdaTemplate EPICRISIS_INPATIENT_V8 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.1",
            8,
            "1",
            "1.3.6.1.4.1.28284.6.2.1.3.1",
            "Statsionaarne epikriis",
            "STAT",
            "1.3.6.1.4.1.28284.6.2.1.5.1");

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/ambulatoorne-epikriis/10.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.5.10}; AKK sample file 4525.
     */
    public static final CdaTemplate EPICRISIS_OUTPATIENT_V10 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.5",
            10,
            "2",
            "1.3.6.1.4.1.28284.6.2.1.3.1",
            "Ambulatoorne epikriis",
            "AMB",
            "1.3.6.1.4.1.28284.6.2.1.5.1");

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/ambulatoorne-epikriis/9.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.5.9}; AKK sample file 4517.
     */
    public static final CdaTemplate EPICRISIS_OUTPATIENT_V9 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.5",
            9,
            "2",
            "1.3.6.1.4.1.28284.6.2.1.3.1",
            "Ambulatoorne epikriis",
            "AMB",
            "1.3.6.1.4.1.28284.6.2.1.5.1");

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/paevaravi-epikriis/5.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.6.5}; AKK sample file 980.
     */
    public static final CdaTemplate EPICRISIS_DAY_CARE_V5 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.6",
            5,
            "3",
            "1.3.6.1.4.1.28284.6.2.1.3.1",
            "Päevaravi epikriis",
            "SS",
            "1.3.6.1.4.1.28284.6.2.1.5.1");

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/paevaravi-epikriis/4.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.6.4}; AKK sample file 972.
     */
    public static final CdaTemplate EPICRISIS_DAY_CARE_V4 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.6",
            4,
            "3",
            "1.3.6.1.4.1.28284.6.2.1.3.1",
            "Päevaravi epikriis",
            "SS",
            "1.3.6.1.4.1.28284.6.2.1.5.1");

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/saatekiri-haiglaravile/3.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.63.1.3}; AKK sample file 3998.
     */
    public static final CdaTemplate REFERRAL_INPATIENT_V3 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.1",
            3,
            "63.1",
            "1.3.6.1.4.1.28284.6.2.1.3.8",
            "Saatekiri haiglaravile",
            "STAT",
            "1.3.6.1.4.1.28284.6.2.1.5.2");

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/saatekiri-haiglaravile/2.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.63.1.2}; AKK sample file 3991. The
     * pre-2013 generic referral: its sample declares type 63 ("Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)") and template id
     * {@code …63.5.2}; the format page's OID is followed.
     */
    public static final CdaTemplate REFERRAL_INPATIENT_V2 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.1",
            2,
            "63",
            "1.3.6.1.4.1.28284.6.2.1.3.1",
            "Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)",
            null,
            null);

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/saatekiri-ambulatoorsele-vastuvotule/4.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.63.3.4}; AKK sample file 4744.
     */
    public static final CdaTemplate REFERRAL_OUTPATIENT_V4 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.3",
            4,
            "63.3",
            "1.3.6.1.4.1.28284.6.2.1.3.6",
            "Saatekiri ambulatoorsele vastuvõtule",
            "AMB",
            "1.3.6.1.4.1.28284.6.2.1.5.2");

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/saatekiri-ambulatoorsele-vastuvotule/3.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.63.3.3}; AKK sample file 4738.
     */
    public static final CdaTemplate REFERRAL_OUTPATIENT_V3 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.3",
            3,
            "63.3",
            "1.3.6.1.4.1.28284.6.2.1.3.6",
            "Saatekiri ambulatoorsele vastuvõtule",
            "AMB",
            "1.3.6.1.4.1.28284.6.2.1.5.2");

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/saatekiri-oendusabiteenusele/3.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.63.4.3}; AKK sample file 3869.
     */
    public static final CdaTemplate REFERRAL_NURSING_V3 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.4",
            3,
            "63.4",
            "1.3.6.1.4.1.28284.6.2.1.3.9",
            "Saatekiri õendusabiteenusele",
            null,
            "1.3.6.1.4.1.28284.6.2.1.5.3");

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/saatekiri-oendusabiteenusele/2.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.63.4.2}; AKK sample file 3862. The
     * pre-2013 generic referral: its sample declares type 63 ("Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)") and template id
     * {@code …63.5.2}; the format page's OID is followed.
     */
    public static final CdaTemplate REFERRAL_NURSING_V2 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.4",
            2,
            "63",
            "1.3.6.1.4.1.28284.6.2.1.3.1",
            "Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)",
            null,
            null);

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/saatekiri-uuringule/2.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.63.5.2}; AKK sample file 3765. The
     * pre-2013 generic referral: its sample declares type 63 ("Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)") and template id
     * {@code …63.5.2}; the format page's OID is followed.
     */
    public static final CdaTemplate REFERRAL_EXAMINATION_V2 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.5",
            2,
            "63",
            "1.3.6.1.4.1.28284.6.2.1.3.1",
            "Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)",
            null,
            null);

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/saatekiri-uuringule/1.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.63.5.1}; AKK sample file 3759. The
     * pre-2013 generic referral: its sample declares type 63 ("Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)") and template id
     * {@code …63.5.1}; the format page's OID is followed.
     */
    public static final CdaTemplate REFERRAL_EXAMINATION_V1 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.5",
            1,
            "63",
            "1.3.6.1.4.1.28284.6.2.1.3.1",
            "Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)",
            null,
            null);

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/saatekiri-analuusile/2.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.63.6.2}; AKK sample file 3784. The
     * pre-2013 generic referral: its sample declares type 63 ("Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)") and template id
     * {@code …63.5.2}; the format page's OID is followed.
     */
    public static final CdaTemplate REFERRAL_ANALYSIS_V2 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.6",
            2,
            "63",
            "1.3.6.1.4.1.28284.6.2.1.3.1",
            "Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)",
            null,
            null);

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/saatekiri-analuusile/1.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.63.6.1}; AKK sample file 3778. The
     * pre-2013 generic referral: its sample declares type 63 ("Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)") and template id
     * {@code …63.5.1}; the format page's OID is followed.
     */
    public static final CdaTemplate REFERRAL_ANALYSIS_V1 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.6",
            1,
            "63",
            "1.3.6.1.4.1.28284.6.2.1.3.1",
            "Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)",
            null,
            null);

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/saatekiri-protseduurile-voi-teenusele/2.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.63.7.2}; AKK sample file 3844. The
     * pre-2013 generic referral: its sample declares type 63 ("Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)") and template id
     * {@code …63.5.2}; the format page's OID is followed.
     */
    public static final CdaTemplate REFERRAL_PROCEDURE_V2 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.7",
            2,
            "63",
            "1.3.6.1.4.1.28284.6.2.1.3.1",
            "Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)",
            null,
            null);

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/saatekiri-protseduurile-voi-teenusele/1.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.63.7.1}; AKK sample file 3838. The
     * pre-2013 generic referral: its sample declares type 63 ("Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)") and template id
     * {@code …63.5.1}; the format page's OID is followed.
     */
    public static final CdaTemplate REFERRAL_PROCEDURE_V1 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.7",
            1,
            "63",
            "1.3.6.1.4.1.28284.6.2.1.3.1",
            "Saatekiri (uuringule, konsultatsioonile, statsionaarsele ravile)",
            null,
            null);

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/saatekiri-e-konsultatsioonile/5.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.63.9.5}; AKK sample file 3818.
     */
    public static final CdaTemplate REFERRAL_E_CONSULTATION_V5 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.9",
            5,
            "63.9",
            "1.3.6.1.4.1.28284.6.2.1.3.6",
            "Saatekiri e-konsultatsioonile",
            "AMB",
            "1.3.6.1.4.1.28284.6.2.1.5.2");

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/saatekiri-e-konsultatsioonile/4.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.63.9.4}; AKK sample file 3811.
     */
    public static final CdaTemplate REFERRAL_E_CONSULTATION_V4 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.63.9",
            4,
            "63.9",
            "1.3.6.1.4.1.28284.6.2.1.3.6",
            "Saatekiri e-konsultatsioonile",
            "AMB",
            "1.3.6.1.4.1.28284.6.2.1.5.2");

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/saatekirja-vastus/9.1 — OID {@code 1.3.6.1.4.1.28284.6.1.1.64.9}; AKK sample file 5012.
     */
    public static final CdaTemplate REFERRAL_ANSWER_V9 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.64", 9, "64", "1.3.6.1.4.1.28284.6.2.1.3.1", "Vastus saatekirjale", null, null);

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/saatekirja-vastus/8.0 — OID {@code 1.3.6.1.4.1.28284.6.1.1.64.8}; AKK sample file 1471.
     */
    public static final CdaTemplate REFERRAL_ANSWER_V8 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.64", 8, "64", "1.3.6.1.4.1.28284.6.2.1.3.1", "Vastus saatekirjale", null, null);

    // The national notices (IXE.28): the communicable-disease notices to NAKIS, the immunisation notice and the two
    // death notices. Each constant is the national health IT centre's published format: the OID and the major version
    // from the format page (https://teabekeskus.tehik.ee/et/vormingud/<slug>, as read 2026-11-11), the document type
    // code, the version of the document type list and the title as the national health IT centre's sample document of
    // that version (standard collection 8.0, https://koodivaramu.eesti.ee/tehik/teabekeskus/kogumikud) carries them.
    // None of the samples carries a case type. The notices are sent, never received back from TIS, so no previous
    // version of them is readable.

    /**
     * Communicable-disease notice (nakkushaige teatis, NHT), template version 3 (format 3.2; the minor versions
     * republish the data description only). https://teabekeskus.tehik.ee/et/vormingud/nakkushaige-teatis — OID
     * {@code 1.3.6.1.4.1.28284.6.1.1.180.3}; sample "CDA_NAKIS_Nakkushaige teatis.xml"; rules
     * {@code NAKIS_kontrollid_NHT_v3.sch}.
     */
    public static final CdaTemplate NOTICE_COMMUNICABLE_DISEASE_V3 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.180", 3, "38", "1.3.6.1.4.1.28284.6.2.1.3.5", "Nakkushaige teatis", null, null);

    /**
     * Suspected communicable-disease notice (nakkushaige kahtluse teatis, NHKT), template version 3 (format 3.1).
     * https://teabekeskus.tehik.ee/et/vormingud/nakkushaige-kahtluse-teatis — OID {@code
     * 1.3.6.1.4.1.28284.6.1.1.181.3}; sample "CDA_NAKIS_Nakkushaige kahtluse teatis.xml"; rules {@code
     * NAKIS_kontrollid_NHK_v3.sch}.
     */
    public static final CdaTemplate NOTICE_SUSPECTED_COMMUNICABLE_DISEASE_V3 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.181",
            3,
            "39",
            "1.3.6.1.4.1.28284.6.2.1.3.5",
            "Nakkushaige kahtluse teatis",
            null,
            null);

    /**
     * Immunisation notice (immuniseerimise teatis, IMM_T), template version 1 (format 1.1).
     * https://teabekeskus.tehik.ee/et/vormingud/immuniseerimise-teatis — OID {@code
     * 1.3.6.1.4.1.28284.6.1.1.283.1}; sample "CDA_Immuniseerimise_teatis.xml"; rules {@code AK_Kontrollid_IMM.sch}.
     */
    public static final CdaTemplate NOTICE_IMMUNISATION_V1 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.283",
            1,
            "84",
            "1.3.6.1.4.1.28284.6.2.1.3.6",
            "Immuniseerimise teatis",
            null,
            null);

    /**
     * Death statement (surmateatis, ST), template version 1 (format 1.1): the time or found time and the place
     * of death, no causes. https://teabekeskus.tehik.ee/et/vormingud/surmateatis — OID {@code
     * 1.3.6.1.4.1.28284.6.1.1.301.1}; sample "CDA_Surmateatis.xml"; rules {@code AK_Kontrollid_SUT.sch}.
     */
    public static final CdaTemplate NOTICE_DEATH_V1 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.301", 1, "89", "1.3.6.1.4.1.28284.6.2.1.3.8", "Surmateatis", null, null);

    /**
     * Notice of the cause of death (surma põhjuse teatis, SPT), template version 1 (format 1.1).
     * https://teabekeskus.tehik.ee/et/vormingud/surma-pohjuse-teatis — OID {@code 1.3.6.1.4.1.28284.6.1.1.303.1};
     * sample "CDA_Surma_pohjuse_teatis.xml"; rules {@code AK_Kontrollid_SPT.sch}.
     */
    public static final CdaTemplate NOTICE_CAUSE_OF_DEATH_V1 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.303", 1, "90", "1.3.6.1.4.1.28284.6.2.1.3.8", "Surma põhjuse teatis", null, null);

    /**
     * Notice of the cause of a perinatal death (perinataalsurma põhjuse teatis, PSPT), template version 1
     * (format 1.1). https://teabekeskus.tehik.ee/et/vormingud/perinataalsurma-pohjuse-teatis — OID {@code
     * 1.3.6.1.4.1.28284.6.1.1.302.1}; sample "CDA_Perinataalsurma_pohjuse_teatis.xml"; rules {@code
     * AK_Kontrollid_PNSPT.sch}.
     */
    public static final CdaTemplate NOTICE_PERINATAL_CAUSE_OF_DEATH_V1 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.302",
            1,
            "91",
            "1.3.6.1.4.1.28284.6.2.1.3.8",
            "Perinataalsurma põhjuse teatis",
            null,
            null);

    /**
     * Home and independent inpatient nursing epicrisis (kodu- ja iseseisva statsionaarse õenduse epikriis,
     * KIS_ÕE, document type 94), template version 2 (formats 2.0 and 2.1; 2.1 only restructures the data
     * description). https://teabekeskus.tehik.ee/et/vormingud/kodu--ja-iseseisva-statsionaarse-oenduse-epikriis/2.1
     * — OID {@code 1.3.6.1.4.1.28284.6.1.1.312.2}; sample {@code Versioon_8.2/DL/XML/
     * CDA_Kodu-ja_iseseisva_statsionaarse_oenduse_epikriis.xml}; Schematron {@code AK_Kontrollid_OE_EP.sch}.
     * The case type is the document's, not the template's: home nursing ({@code HH}) or independent
     * inpatient nursing care ({@code ISNC}) of case type list {@code …6.2.1.5.3} (rule OE.EP.10), so an
     * acute inpatient stay ({@code STAT}) is not a type-94 case.
     */
    public static final CdaTemplate NURSING_EPICRISIS_V2 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.312",
            2,
            "94",
            "1.3.6.1.4.1.28284.6.2.1.3.9",
            "Kodu- ja iseseisva statsionaarse õenduse epikriis",
            null,
            "1.3.6.1.4.1.28284.6.2.1.5.3");

    /**
     * Readable: https://teabekeskus.tehik.ee/et/vormingud/kodu--ja-iseseisva-statsionaarse-oenduse-epikriis/1.0
     * — OID {@code 1.3.6.1.4.1.28284.6.1.1.312.1}; sample {@code Versioon_8.0/DL/XML/
     * CDA_Kodu-ja_iseseisva_statsionaarse_oenduse_epikriis.xml}. Version 1 is the first one published, so
     * this root has two readable versions, not three.
     */
    public static final CdaTemplate NURSING_EPICRISIS_V1 = new CdaTemplate(
            "1.3.6.1.4.1.28284.6.1.1.312",
            1,
            "94",
            "1.3.6.1.4.1.28284.6.2.1.3.9",
            "Kodu- ja iseseisva statsionaarse õenduse epikriis",
            null,
            "1.3.6.1.4.1.28284.6.2.1.5.3");

    /** The national notices (IXE.28), sent only. */
    public static final List<CdaTemplate> NOTICES = List.of(
            NOTICE_COMMUNICABLE_DISEASE_V3,
            NOTICE_SUSPECTED_COMMUNICABLE_DISEASE_V3,
            NOTICE_IMMUNISATION_V1,
            NOTICE_DEATH_V1,
            NOTICE_CAUSE_OF_DEATH_V1,
            NOTICE_PERINATAL_CAUSE_OF_DEATH_V1);

    /** The referral templates by document type (63.x); the screening invitations (63.8.x) are queried, not sent. */
    public static final List<CdaTemplate> REFERRALS = List.of(
            REFERRAL_INPATIENT_V4,
            REFERRAL_OUTPATIENT_V5,
            REFERRAL_NURSING_V4,
            REFERRAL_EXAMINATION_V3,
            REFERRAL_ANALYSIS_V3,
            REFERRAL_PROCEDURE_V3,
            REFERRAL_E_CONSULTATION_V6);

    /**
     * Every template version this library knows (what builders stamp). Birth ({@code …6.1.1.7}) comes later.
     */
    public static final List<CdaTemplate> KNOWN = List.of(
            EPICRISIS_INPATIENT_V10,
            EPICRISIS_OUTPATIENT_V11,
            EPICRISIS_DAY_CARE_V6,
            NURSING_EPICRISIS_V2,
            REFERRAL_INPATIENT_V4,
            REFERRAL_OUTPATIENT_V5,
            REFERRAL_NURSING_V4,
            REFERRAL_EXAMINATION_V3,
            REFERRAL_ANALYSIS_V3,
            REFERRAL_PROCEDURE_V3,
            REFERRAL_E_CONSULTATION_V6,
            REFERRAL_ANSWER_V10,
            NOTICE_COMMUNICABLE_DISEASE_V3,
            NOTICE_SUSPECTED_COMMUNICABLE_DISEASE_V3,
            NOTICE_IMMUNISATION_V1,
            NOTICE_DEATH_V1,
            NOTICE_CAUSE_OF_DEATH_V1,
            NOTICE_PERINATAL_CAUSE_OF_DEATH_V1);

    /**
     * Every template version this library can <b>read</b>: {@link #KNOWN} (what builders stamp) and, per epicrisis and
     * referral template root, the two previous template versions the national health IT centre published. A document of
     * a version in here but not in {@code KNOWN} is read, never written. The {@link #NOTICES} have no previous versions
     * in here: they are sent, never received back.
     */
    public static final List<CdaTemplate> READABLE = readable();

    public CdaTemplate {
        Objects.requireNonNull(root, "root");
        Objects.requireNonNull(documentTypeCode, "documentTypeCode");
        Objects.requireNonNull(documentTypeCodeSystem, "documentTypeCodeSystem");
        if (version < 1) {
            throw new IllegalArgumentException("template version must be positive: " + version);
        }
    }

    /** {@code templateId/@extension}: the template root and the version, e.g. {@code 1.3.6.1.4.1.28284.6.1.1.1.10}. */
    public String templateId() {
        return root + "." + version;
    }

    /** A new {@code templateId} element for this template version. */
    public II toTemplateId() {
        return CdaTypes.ii(TEMPLATE_FAMILY, templateId());
    }

    /** The known template of a national document type ({@code ClinicalDocument/code/@code}), or empty. */
    public static Optional<CdaTemplate> forDocumentType(String documentTypeCode) {
        return documentTypeCode == null
                ? Optional.empty()
                : KNOWN.stream()
                        .filter(t -> t.documentTypeCode().equals(documentTypeCode.trim()))
                        .findFirst();
    }

    /** The readable template (any of {@link #READABLE}) a {@code templateId/@extension} names, or empty. */
    public static Optional<CdaTemplate> readableTemplateId(String templateId) {
        return READABLE.stream().filter(t -> t.templateId().equals(templateId)).findFirst();
    }

    /** The readable template the document declares in its national {@code templateId}, or empty. */
    public static Optional<CdaTemplate> readableDeclaredBy(POCDMT000040ClinicalDocument document) {
        return document.getTemplateId().stream()
                .filter(id -> TEMPLATE_FAMILY.equals(id.getRoot()))
                .map(II::getExtension)
                .map(CdaTemplate::readableTemplateId)
                .flatMap(Optional::stream)
                .findFirst();
    }

    /** {@code true} for a template version builders may stamp ({@link #KNOWN}); a readable-only one is not. */
    public boolean sendable() {
        return KNOWN.contains(this);
    }

    /** The known template a {@code templateId/@extension} names, or empty. */
    public static Optional<CdaTemplate> forTemplateId(String templateId) {
        return KNOWN.stream().filter(t -> t.templateId().equals(templateId)).findFirst();
    }

    /** The known template the document declares in its national {@code templateId}, or empty. */
    public static Optional<CdaTemplate> declaredBy(POCDMT000040ClinicalDocument document) {
        return document.getTemplateId().stream()
                .filter(id -> TEMPLATE_FAMILY.equals(id.getRoot()))
                .map(II::getExtension)
                .map(CdaTemplate::forTemplateId)
                .flatMap(Optional::stream)
                .findFirst();
    }

    private static List<CdaTemplate> readable() {
        List<CdaTemplate> all = new java.util.ArrayList<>(KNOWN);
        all.addAll(List.of(
                EPICRISIS_INPATIENT_V9,
                EPICRISIS_INPATIENT_V8,
                EPICRISIS_OUTPATIENT_V10,
                EPICRISIS_OUTPATIENT_V9,
                EPICRISIS_DAY_CARE_V5,
                EPICRISIS_DAY_CARE_V4,
                NURSING_EPICRISIS_V1,
                REFERRAL_INPATIENT_V3,
                REFERRAL_INPATIENT_V2,
                REFERRAL_OUTPATIENT_V4,
                REFERRAL_OUTPATIENT_V3,
                REFERRAL_NURSING_V3,
                REFERRAL_NURSING_V2,
                REFERRAL_EXAMINATION_V2,
                REFERRAL_EXAMINATION_V1,
                REFERRAL_ANALYSIS_V2,
                REFERRAL_ANALYSIS_V1,
                REFERRAL_PROCEDURE_V2,
                REFERRAL_PROCEDURE_V1,
                REFERRAL_E_CONSULTATION_V5,
                REFERRAL_E_CONSULTATION_V4,
                REFERRAL_ANSWER_V9,
                REFERRAL_ANSWER_V8));
        return List.copyOf(all);
    }
}
