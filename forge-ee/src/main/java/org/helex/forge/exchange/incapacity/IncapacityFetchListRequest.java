package org.helex.forge.exchange.incapacity;

import java.time.LocalDate;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Incapacity certificate list request (exchange model)
 *
 * <p>Ask the registry for a patient's certificates, including any issued by another provider.
 * Read-side, so it carries no idempotency key: repeating it is safe.
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/incapacity-fetch-list-request")
public class IncapacityFetchListRequest extends ExchangeResource {
    /**
     * Patient national code
     *
     * <p>The patient's national personal code, which is how the registry identifies a person.
     */
    private String patientIdCode;

    /**
     * Certificate type
     *
     * <p>Narrow the list to one kind of certificate. Absent means every kind. The SPI record still
     * calls this field tvlType.
     */
    private String certificateType;

    /**
     * From
     *
     * <p>Earliest exemption date to return.
     */
    private LocalDate dateFrom;

    /**
     * Until
     *
     * <p>Latest exemption date to return.
     */
    private LocalDate dateTo;
}
