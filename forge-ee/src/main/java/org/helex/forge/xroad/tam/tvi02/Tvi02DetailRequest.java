package org.helex.forge.xroad.tam.tvi02;

import org.helex.forge.xroad.tam.common.TamKood;
import org.helex.forge.xroad.tam.common.Valjundisoov;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/** {@code tvi02detail} request — resolve one practitioner (TVI) by personal code. */
@JacksonXmlRootElement(localName = "tvi02detail", namespace = Tvi02DetailRequest.NS)
public record Tvi02DetailRequest(
        @JacksonXmlProperty(localName = "kood") TamKood kood,
        @JacksonXmlProperty(localName = "valjundisoov") Valjundisoov valjundisoov) {

    public static final String NS = "http://tam.x-road.eu/";

    /** {@code tamKoodType.liik} for an Estonian personal code, as the WSDL documents it. */
    public static final String LIIK_ISIKUKOOD = "isikukood";

    /** {@code tamKoodType.autoriteet} for a code issued by Estonia. */
    public static final String AUTORITEET_EE = "EE";

    /**
     * Lookup by Estonian personal code with the standard practitioner-detail output request.
     *
     * <p>{@code autoriteet} is the issuing country and must be filled: TAM answers an empty one with
     * {@code veakood 12 "Puudub teenuse argument"} (measured on ee-test, 2026-12-03).
     */
    public static Tvi02DetailRequest byIsikukood(String isikukood) {
        return new Tvi02DetailRequest(
                new TamKood(LIIK_ISIKUKOOD, AUTORITEET_EE, isikukood), Valjundisoov.practitionerDetail());
    }
}
