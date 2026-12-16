/**
 * HL7 v3 CDA R2 for the national document exchange: reading, writing and schema-validating
 * {@code ClinicalDocument}s ({@link org.helex.forge.cda.CdaXml}), the template versions documents
 * are built against ({@link org.helex.forge.cda.CdaTemplate}), datatype and narrative factories.
 *
 * <p>The model classes are generated at build time from the vendored national schema set (see
 * forge-ee/README.md): {@code org.helex.forge.cda.v3} holds {@code POCD_MT000040} (the
 * {@code POCDMT000040*} classes), the HL7 datatypes and the {@code StrucDoc} narrative;
 * {@code org.helex.forge.cda.ext} holds the national extension elements ({@code Encounter},
 * {@code AsLicencedEntity}, {@code PatientPerson}, {@code AsEmployment}, {@code
 * AsPatientOfOtherProvider}) and the datatypes in their namespace. The Bundle → CDA mapping
 * contract is {@link org.helex.forge.cda.spi}.
 */
package org.helex.forge.cda;
