package org.helex.forge.xroad.ravimiregister.medicationform;

import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

/**
 * WSDL {@code Ravimvorm} — a pharmaceutical dose form. Feeds the dose-form coding on
 * {@code meds.manufactured_item} / {@code meds.administrable_product}. Also appears inline on a
 * package ({@code Pakend.ravimvorm}).
 */
public record MedicationForm(
        @JacksonXmlProperty(localName = "id") Long id,
        @JacksonXmlProperty(localName = "koodEesti") String koodEesti,
        @JacksonXmlProperty(localName = "nimiEesti") String nimiEesti,
        @JacksonXmlProperty(localName = "koodInglise") String koodInglise,
        @JacksonXmlProperty(localName = "nimiInglise") String nimiInglise) {}
