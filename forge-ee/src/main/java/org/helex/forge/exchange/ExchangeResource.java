package org.helex.forge.exchange;

import org.helex.forge.resource.Resource;

/**
 * Base of the exchange models that travel as entries of a FHIR message {@code Bundle} between a
 * business module and ixe (IXE.17 § The message).
 *
 * <p>They are the ixe IG's logical models, marked {@code can-be-target}: an instance carries its own
 * {@code resourceType} — the model's name — so a message {@code Bundle} holds them beside FHIR
 * resources and reads each back into its class. {@link ExchangeResourceTypes} tells forge-core's
 * Jackson module which names they are.
 */
public abstract class ExchangeResource extends Resource {}
