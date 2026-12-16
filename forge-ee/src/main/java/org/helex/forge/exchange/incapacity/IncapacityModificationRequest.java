package org.helex.forge.exchange.incapacity;

import java.time.LocalDate;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Incapacity modification request (exchange model)
 *
 * <p>Change a certificate the registry has already accepted. The register shape minus the
 * identifiers that cannot change.
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-modification-request")
public class IncapacityModificationRequest extends ExchangeResource {
    /**
     * Idempotency key
     *
     * <p>As on registration: a retry re-sends the same key and the adapter replays the cached outcome.
     */
    private String idempotencyKey;

    /**
     * Tenant
     *
     * <p>The organization the certificate belongs to.
     */
    private Long tenantId;

    /**
     * Certificate
     *
     * <p>Local id of the certificate being modified.
     */
    private Long certificateId;

    /**
     * Registry id
     *
     * <p>The identifier the registry assigned when it accepted the certificate.
     */
    private String registryId;

    /**
     * Practitioner code
     *
     * <p>The code the registry knows the modifying practitioner by.
     */
    private String practitionerCode;

    /**
     * Practitioner speciality
     *
     * <p>The modifying practitioner's speciality.
     */
    private String practitionerSpeciality;

    /**
     * Reason
     *
     * <p>The revised reason for the exemption.
     */
    private String reasonCode;

    /**
     * Exempt from
     *
     * <p>The revised first day of the exemption.
     */
    private LocalDate exemptionStartDate;

    /**
     * Exempt until
     *
     * <p>The revised last day of the exemption.
     */
    private LocalDate exemptionEndDate;

    /**
     * Diagnosis
     *
     * <p>The revised diagnosis.
     */
    private String diagnosisCode;

    /**
     * Treatment type
     *
     * <p>The revised treatment type.
     */
    private String treatmentType;

    /**
     * Cared-for person national code
     *
     * <p>The revised national code of the person being cared for.
     */
    private String caredPersonIdCode;

    /**
     * Expected date of birth
     *
     * <p>The revised expected date of birth.
     */
    private LocalDate expectedBirthDate;

    /**
     * Caused by a work accident
     *
     * <p>Whether the incapacity arises from an accident at work.
     */
    private Boolean workAccident;

    /**
     * Work accident date
     *
     * <p>When the work accident happened.
     */
    private LocalDate workAccidentDate;

    /**
     * Lighter duties
     *
     * <p>The revised lighter duties.
     */
    private String lighterWorkConditions;

    /**
     * Lighter duties from
     *
     * <p>The revised first day the lighter duties apply.
     */
    private LocalDate lighterWorkStartDate;

    /**
     * Lighter duties until
     *
     * <p>The revised last day the lighter duties apply.
     */
    private LocalDate lighterWorkEndDate;

    /**
     * Non-compliance date
     *
     * <p>When the patient failed to follow the prescribed treatment.
     */
    private LocalDate nonComplianceDate;

    /**
     * Non-compliance reason
     *
     * <p>How the patient failed to follow the prescribed treatment.
     */
    private String nonComplianceReason;
}
