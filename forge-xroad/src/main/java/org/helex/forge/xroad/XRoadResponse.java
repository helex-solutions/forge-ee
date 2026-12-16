package org.helex.forge.xroad;

/**
 * Result of an X-Road call: the deserialized response body plus the verbatim request and
 * response XML (for the integration message log / replay). Credentials never appear in
 * {@code requestXml} — X-Road auth is at the security-server layer, not in the SOAP body.
 *
 * @param <T> the bound response-body record type
 */
public record XRoadResponse<T>(T body, String requestXml, String responseXml) {}
