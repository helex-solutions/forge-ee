package org.helex.forge.exchange.incapacity;

import java.time.LocalDate;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Incapacity registration request (exchange model)
 *
 * <p>Ask the external incapacity registry to register a new certificate. Country-neutral: a module
 * sends this and never names a registry, a protocol or a wire field. The adapter maps it onto
 * whatever its market's registry speaks.
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-registration-request")
public class IncapacityRegistrationRequest extends ExchangeResource {
    /**
     * Idempotency key
     *
     * <p>sha256(certificateId + ":register:" + targetVersion). A retry after a network failure
     * re-sends the same key, so the adapter returns the cached outcome instead of registering the
     * certificate twice.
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
     * <p>Local id of the certificate being registered.
     */
    private Long certificateId;

    /**
     * Certificate number
     *
     * <p>The business number the certificate carries locally, allocated by the sequence service.
     */
    private String certificateNumber;

    /**
     * Certificate type
     *
     * <p>Which kind of incapacity certificate this is. Named certificateType rather than after any one
     * market's abbreviation; the SPI record still calls this field tvlType.
     */
    private String certificateType;

    /**
     * Reason
     *
     * <p>Why the patient is exempt from work.
     */
    private String reasonCode;

    /**
     * Exempt from
     *
     * <p>First day the patient is exempt from work.
     */
    private LocalDate exemptionStartDate;

    /**
     * Exempt until
     *
     * <p>Last day of the exemption. Absent while the certificate is still open.
     */
    private LocalDate exemptionEndDate;

    /**
     * Diagnosis
     *
     * <p>The diagnosis underlying the exemption.
     */
    private String diagnosisCode;

    /**
     * Treatment type
     *
     * <p>The kind of treatment the patient is receiving.
     */
    private String treatmentType;

    /**
     * Practitioner code
     *
     * <p>The code the registry knows the issuing practitioner by. Absent means the adapter derives it
     * from the author under its own identifier system.
     */
    private String practitionerCode;

    /**
     * Practitioner speciality
     *
     * <p>The issuing practitioner's speciality. Some registries refuse a registration without one.
     */
    private String practitionerSpeciality;

    /**
     * Patient national code
     *
     * <p>The patient's national personal code, resolved from the patient record. Required by
     * registries that identify people nationally rather than by a local id.
     */
    private String patientIdCode;

    /**
     * Continues another certificate
     *
     * <p>True when this certificate continues an existing exemption rather than starting a new one.
     */
    private Boolean successor;

    /**
     * Continues
     *
     * <p>Registry id of the certificate this one continues, when successor is true.
     */
    private String primaryRegistryId;

    /**
     * Cared-for person national code
     *
     * <p>National code of the person being cared for, when the exemption is for caring rather than the
     * patient's own illness.
     */
    private String caredPersonIdCode;

    /**
     * Cared-for person first name
     *
     * <p>Given name of the person being cared for.
     */
    private String caredPersonFirstName;

    /**
     * Cared-for person last name
     *
     * <p>Family name of the person being cared for.
     */
    private String caredPersonLastName;

    /**
     * Cared-for person date of birth
     *
     * <p>Date of birth of the person being cared for, used where they have no national code of their
     * own.
     */
    private LocalDate caredPersonBirthDate;

    /**
     * Expected date of birth
     *
     * <p>Expected date of birth, for a maternity exemption.
     */
    private LocalDate expectedBirthDate;

    /**
     * Caused by a work accident
     *
     * <p>True when the incapacity arises from an accident at work.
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
     * <p>The lighter duties the patient may perform while exempt from their usual work.
     */
    private String lighterWorkConditions;

    /**
     * Lighter duties from
     *
     * <p>First day the lighter duties apply.
     */
    private LocalDate lighterWorkStartDate;

    /**
     * Lighter duties until
     *
     * <p>Last day the lighter duties apply.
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

    /**
     * Medical board reference
     *
     * <p>Reference to the medical board decision behind the exemption, where one was required.
     */
    private String medicalBoardReference;
}
