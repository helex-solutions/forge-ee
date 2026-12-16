package org.helex.forge.xroad.tam.tvi01;

import org.helex.forge.xroad.tam.common.TamKoodid;
import org.helex.forge.xroad.tam.common.TamTulemus;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;
import tools.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

/**
 * {@code tvi01koodiloendResponse} — the result envelope plus the matching persons' personal codes
 * ({@code koodid/kood}, each {@code liik=isikukood.evs585, autoriteet=EE}).
 */
@JacksonXmlRootElement(localName = "tvi01koodiloendResponse", namespace = "http://tam.x-road.eu/")
public record Tvi01KoodiloendResponse(
        @JacksonXmlProperty(localName = "tulemus") TamTulemus tulemus,
        @JacksonXmlProperty(localName = "koodid") TamKoodid koodid) {}
