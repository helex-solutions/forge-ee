package org.helex.forge.cda.xsl;

import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * An inline style a reviewer accepted at one place of a stylesheet (HTML policy rule 8). The record names the style as
 * the stylesheet writes it; reconstruction accepts exactly that at exactly that site and leaves it out of the output.
 *
 * <p>What may be accepted is a list of properties and values, not of forbidden ones, so a declaration nobody thought of
 * is refused. scripts/cda/build-strict-catalogue.py holds the same lists ({@code StrictRuleSyncTest}).
 */
final class StrictPlaceStyle {
    /** The values a reviewer may accept per property, matched whole on the trimmed, lowercased value. */
    static final Map<String, String> PROPERTIES = Map.ofEntries(
            Map.entry("width", "[1-9][0-9]{1,3}px|[1-9][0-9]{0,2}(?:\\.[0-9]+)?%"),
            Map.entry("min-width", "[1-9][0-9]{1,3}px"),
            Map.entry("max-width", "[1-9][0-9]{2,3}px"),
            Map.entry("height", "[1-9][0-9]{1,3}px(?: ?!important)?"),
            Map.entry("min-height", "[1-9][0-9]{1,3}px"),
            Map.entry("padding", "0|[0-9]{1,2}px"),
            Map.entry("padding-top", "0|[0-9]{1,2}px"),
            Map.entry("padding-right", "0|[0-9]{1,2}px"),
            Map.entry("padding-bottom", "0|[0-9]{1,2}px"),
            Map.entry("margin-top", "0|[0-9]{1,2}px"),
            Map.entry("margin-left", "0|[0-9]{1,2}px"),
            Map.entry("border-top", "1px solid #000"),
            Map.entry("border-bottom", "1px solid #000"),
            Map.entry("border-left", "1px solid #000"),
            Map.entry("vertical-align", "top|middle"),
            Map.entry("word-break", "break-all"),
            Map.entry("display", "inline-block|inline-table"),
            Map.entry("float", "right"),
            Map.entry("font-size", "[89]px|[1-9][0-9]px"),
            Map.entry("color", "red"),
            Map.entry("background-color", "#ebf1de|#f3f3f3"));

    /** Properties whose acceptance needs a stated reason: the colour has no meaning, no text is cut off or misread. */
    static final Set<String> EXPLAINED = Set.of("color", "background-color", "height", "font-size", "float");

    /** The only properties a template may compute, and only with numbers. */
    static final Set<String> COMPUTED = Set.of("width", "min-width", "max-width");

    /** Arithmetic over variables: no string, path or list, which could hold text. */
    static final String EXPRESSION = "\\{[\\p{L}\\p{N}_\\s$*+.()-]+\\}";

    /**
     * A piece that is no declaration, so a browser ignores it: nothing, or {@code width='30%'}, a mistake the death
     * notices make. No other is accepted, least of all one that names a property which can hide.
     */
    static final String IGNORED = "(?:width='[0-9]+%')?";

    private static final Pattern COMPUTATION = Pattern.compile(EXPRESSION);
    private static final String NUMBER = "[0-9]+(?:\\.[0-9]+)?";

    private StrictPlaceStyle() {}

    /**
     * Whether a reviewer may accept this style at a place.
     *
     * @param style the style as the stylesheet writes it, a computed value as its template
     * @param explained whether the record says why nothing is lost
     */
    static boolean acceptable(String style, boolean explained) {
        for (String piece : style.split(";", -1)) {
            if (!piece.contains("{")) continue;
            int colon = piece.indexOf(':');
            if (colon < 0 || !COMPUTED.contains(name(piece, colon))) return false;
        }
        return holds(COMPUTATION.matcher(style).replaceAll("50"), explained);
    }

    /** Whether the page's style is the recorded one, each computed value being a number the property may have. */
    static boolean matches(String recorded, String actual) {
        if (!recorded.contains("{")) return recorded.equals(actual);
        StringBuilder pattern = new StringBuilder();
        Matcher m = COMPUTATION.matcher(recorded);
        int end = 0;
        while (m.find()) {
            pattern.append(Pattern.quote(recorded.substring(end, m.start()))).append(NUMBER);
            end = m.end();
        }
        pattern.append(Pattern.quote(recorded.substring(end)));
        return Pattern.matches(pattern.toString(), actual) && holds(actual, true);
    }

    /** As {@link #matches}, for an element that holds nothing: a computed width of zero then hides nothing. */
    static boolean matchesEmpty(String recorded, String actual) {
        return recorded.contains("{") && matches(recorded, actual.replaceAll("(?<=width:) ?0(?=%|px)", " 50"));
    }

    /** Whether every declaration is one a reviewer may accept, or one rule 8 accepts anywhere. */
    private static boolean holds(String style, boolean explained) {
        boolean color = false;
        boolean background = false;
        for (String raw : StrictHtmlReconstructor.asciiLower(style).split(";", -1)) {
            String piece = StrictHtmlReconstructor.cssTrim(raw);
            int colon = piece.indexOf(':');
            if (colon < 0) {
                if (!piece.matches(IGNORED)) return false;
                continue;
            }
            String property = name(piece, colon);
            String value = StrictHtmlReconstructor.cssTrim(piece.substring(colon + 1));
            if (EXPLAINED.contains(property) && !explained) return false;
            color |= property.equals("color");
            background |= property.equals("background-color");
            String values = PROPERTIES.get(property);
            if (!(values != null && value.matches(values))
                    && !StrictHtmlReconstructor.NEUTRAL_STYLES.contains(property + ":" + value)) return false;
        }
        // Text in the colour of its own background cannot be read; no place needs both.
        return !(color && background);
    }

    private static String name(String piece, int colon) {
        return StrictHtmlReconstructor.cssTrim(StrictHtmlReconstructor.asciiLower(piece.substring(0, colon)));
    }
}
