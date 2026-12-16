package org.helex.forge.xroad.tam.common;

import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * {@code tamTulemusType} — the result envelope on every TAM/TVI response: error code
 * ({@code veakood}, 0 = success), error text ({@code veatekst}), and optional record count
 * ({@code arv}).
 */
public record TamTulemus(
        @JacksonXmlProperty(localName = "veakood") Long veakood,
        @JacksonXmlProperty(localName = "veatekst") String veatekst,
        @JacksonXmlProperty(localName = "arv") Long arv) {

    /** True when {@code veakood} is 0 (no error). */
    public boolean ok() {
        return veakood != null && veakood == 0L;
    }
}
