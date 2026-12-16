package org.helex.forge.xroad.ravimiregister.common;

/**
 * Constants for the Estonian Medicines Register X-Road producer
 * {@code EE/GOV/70003477/ravimiregister} — the MEDS catalogue sync source.
 *
 * <p>Values are verbatim from the live WSDL ({@code targetNamespace} and the per-operation
 * {@code xrd:serviceCode}/{@code version}). The producer identity is fixed by the registry; the
 * <em>consumer</em> identity and the security-server URL come from per-tenant adapter config.
 *
 * <p><b>Namespace form:</b> the WSDL schema declares no {@code elementFormDefault}, i.e.
 * <em>unqualified</em> — only the top-level operation element carries the producer namespace; its
 * children ({@code keha}, {@code kuupaev}, {@code Item}, and every field of a detail record) are
 * unqualified. The request records therefore put {@link #NS} on the root element only.
 */
public final class Ravimiregister {

    /** Producer namespace — verbatim WSDL {@code targetNamespace} (no trailing slash). */
    public static final String NS = "http://ravimiregister.x-road.eu";

    // --- Provider identity (X-Road SERVICE member), fixed by the registry ---------------------
    public static final String PROVIDER_INSTANCE = "EE";
    public static final String PROVIDER_MEMBER_CLASS = "GOV";
    public static final String PROVIDER_MEMBER_CODE = "70003477";
    public static final String PROVIDER_SUBSYSTEM = "ravimiregister";

    /**
     * Service codes + versions actually consumed by the MEDS sync (the 6 in-scope domains). Each
     * classifier domain is a {@code changes(date) -> byIdArray(ids)} pair; vaccine doses are a
     * single no-argument full pull. All are {@code v1} except {@code pakendidByIDArray} which is
     * pinned to {@code v4} (the payload carrying SPC/PIL, holder, manufacturer, primary-ingredient
     * strength and {@code immuniseerimisHaigused}). {@code vaktsiiniAnnused} declares no version.
     */
    public static final class Service {
        public static final String ATC_CHANGES = "ATCKlassifikaatorid";
        public static final String ATC_DETAILS = "ATCKlassifikaatoridByIDArray";
        public static final String INGREDIENT_CHANGES = "toimeained";
        public static final String INGREDIENT_DETAILS = "toimeainedByIDArray";
        public static final String MEDICATION_FORM_CHANGES = "ravimvormid";
        public static final String MEDICATION_FORM_DETAILS = "ravimvormidByIDArray";
        public static final String PACKAGE_CHANGES = "pakendid";
        public static final String PACKAGE_DETAILS = "pakendidByIDArray";
        public static final String COMPENSATION_CHANGES = "soodustused";
        public static final String COMPENSATION_DETAILS = "soodustusedByIDArray";
        public static final String VACCINE_DOSES = "vaktsiiniAnnused";

        public static final String V1 = "v1";
        /** {@code pakendidByIDArray} — current live version. */
        public static final String PACKAGE_DETAILS_VERSION = "v4";

        private Service() {}
    }

    private Ravimiregister() {}
}
