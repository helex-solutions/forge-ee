package org.helex.forge.exchange.incapacity;

import java.time.LocalDate;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Externally issued incapacity certificate (exchange model)
 *
 * <p>A certificate read back from the registry, which may have been issued by a different
 * provider. Read-only: nothing local is derived from it beyond display.
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-external-certificate")
public class IncapacityExternalCertificate extends ExchangeResource {
    /**
     * Registry id
     *
     * <p>The identifier the registry holds this certificate under.
     */
    private String registryId;

    /**
     * Certificate number
     *
     * <p>The number printed on the certificate.
     */
    private String certificateNumber;

    /**
     * Certificate type
     *
     * <p>Which kind of certificate it is. The SPI record still calls this field tvlType.
     */
    private String certificateType;

    /**
     * Reason
     *
     * <p>Why the patient was exempt from work.
     */
    private String reasonCode;

    /**
     * Exempt from
     *
     * <p>First day of the exemption.
     */
    private LocalDate exemptionStartDate;

    /**
     * Exempt until
     *
     * <p>Last day of the exemption, where it has ended.
     */
    private LocalDate exemptionEndDate;

    /**
     * Diagnosis
     *
     * <p>The diagnosis underlying the exemption.
     */
    private String diagnosisCode;

    /**
     * Issued by (organisation)
     *
     * <p>The organisation that issued the certificate.
     */
    private String issuingOrganisation;

    /**
     * Issuing organisation code
     *
     * <p>The registry's code for the issuing organisation.
     */
    private String issuingOrganisationCode;

    /**
     * Issued by (practitioner)
     *
     * <p>The practitioner who issued the certificate.
     */
    private String issuingPractitioner;

    /**
     * Issuing practitioner name
     *
     * <p>The issuing practitioner's name as the registry holds it.
     */
    private String issuingPractitionerName;

    /**
     * Issuing practitioner speciality
     *
     * <p>The speciality the issuing practitioner acted under.
     */
    private String issuingPractitionerSpeciality;

    /**
     * Registry status
     *
     * <p>The status the certificate holds in the registry.
     */
    private String registryStatus;

    /**
     * Subject id code
     *
     * <p>National personal code of the person the certificate was issued for.
     */
    private String subjectIdCode;

    /**
     * Subject name
     *
     * <p>Name of the person the certificate was issued for.
     */
    private String subjectName;

    /**
     * Cared-for person id code
     *
     * <p>National personal code of the dependent being cared for, on a care certificate.
     */
    private String caredPersonIdCode;

    /**
     * Cared-for person name
     *
     * <p>Name of the dependent being cared for.
     */
    private String caredPersonName;

    /**
     * Cared-for person birth date
     *
     * <p>Birth date of the dependent being cared for.
     */
    private LocalDate caredPersonBirthDate;

    /**
     * Primary certificate registry id
     *
     * <p>Registry id of the first certificate in the series, where this one continues another.
     */
    private String primaryRegistryId;

    /**
     * Work accident date
     *
     * <p>When the work accident happened, where the exemption follows one.
     */
    private LocalDate workAccidentDate;

    /**
     * Childbirth date
     *
     * <p>When the birth happened, on a maternity certificate.
     */
    private LocalDate childbirthDate;

    /**
     * Non-compliance date
     *
     * <p>When the patient was recorded as not following the treatment regime.
     */
    private LocalDate nonComplianceDate;

    /**
     * Non-compliance reason
     *
     * <p>Why the patient was recorded as not following the treatment regime.
     */
    private String nonComplianceReason;

    /**
     * Lighter-work conditions
     *
     * <p>The lighter-work conditions prescribed.
     */
    private String lighterWorkConditions;

    /**
     * Lighter-work days
     *
     * <p>Days spent on lighter work. The registry declares this element on one certificate type only.
     */
    private Integer lighterWorkDays;

    /**
     * Closing decision
     *
     * <p>The decision the certificate was closed with.
     */
    private String closingDecisionCode;

    /**
     * Closing decision date
     *
     * <p>When the closing decision was taken.
     */
    private LocalDate closingDecisionDate;
}
