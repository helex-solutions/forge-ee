/**
 * The Bundle → CDA mapping SPI: {@link org.helex.forge.cda.spi.CdaDocumentMapper} per document
 * type and template version, composed by {@link org.helex.forge.cda.spi.TemplateDocumentMapper}
 * from a {@link org.helex.forge.cda.spi.CdaHeaderBuilder}, a {@link
 * org.helex.forge.cda.spi.CdaSectionBuilder} per national section code and {@link
 * org.helex.forge.cda.spi.CdaEntryBuilder}s per FHIR resource type. Forge holds the contract only;
 * the national mappings themselves (code lists, concept maps, header rules) are the adapters'.
 */
package org.helex.forge.cda.spi;
