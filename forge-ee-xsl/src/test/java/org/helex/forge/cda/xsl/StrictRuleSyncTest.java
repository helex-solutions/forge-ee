package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.junit.jupiter.api.Test;

/**
 * The catalogue builder must flag for review whatever the reconstructor would reject or drop unmarked, or a stylesheet
 * passes {@code build-strict-catalogue.py --check} and then fails every render. The builder's element sets and
 * inline-style rule are read from its source and held equal to the reconstructor's.
 */
class StrictRuleSyncTest {
    private static String builder() throws Exception {
        return Files.readString(Path.of(System.getProperty("forge.cda.catalogue.builder")));
    }

    /** The quoted strings of one Python assignment {@code NAME = {...}} or {@code NAME = (...)}. */
    private static List<String> literal(String source, String name) {
        Matcher m = Pattern.compile("(?m)^" + name + " = [{(]([^})]*)[})]").matcher(source);
        assertTrue(m.find(), name + " not found in the builder");
        List<String> values = new ArrayList<>();
        Matcher q = Pattern.compile("'((?:[^'\\\\]|\\\\.)*)'").matcher(m.group(1));
        while (q.find()) values.add(q.group(1).replace("\\\\", "\\"));
        return values;
    }

    @Test
    void theBuilderFlagsEveryElementTheReconstructorRejectsOrDrops() throws Exception {
        String source = builder();
        assertEquals(StrictHtmlReconstructor.UNSAFE, new HashSet<>(literal(source, "UNSAFE")));
        assertEquals(StrictHtmlReconstructor.CONTAINERS, new HashSet<>(literal(source, "CONTAINER_TAGS")));
        assertEquals(StrictHtmlReconstructor.VOID_DROPPED, new HashSet<>(literal(source, "VOID_DROPPED")));
        assertEquals(StrictHtmlReconstructor.ALLOWED, new HashSet<>(literal(source, "ALLOWED")));
        assertEquals(StrictHtmlReconstructor.BLOCKS, new HashSet<>(literal(source, "BLOCKS")));
        assertEquals(StrictCatalogue.HEADINGS, new HashSet<>(literal(source, "HEADINGS")));
        assertEquals(StrictCatalogue.NOTES, new HashSet<>(literal(source, "NOTES")));
        assertEquals(StrictHtmlReconstructor.UNWRAPPED, new HashSet<>(literal(source, "UNWRAPPED")));
        assertTrue(
                source.contains("\nREFERRAL_TYPE = \"" + StrictInstrumenter.REFERRAL_TYPE + "\"\n"), "REFERRAL_TYPE");
        assertTrue(
                source.contains("\nRISKY = UNSAFE | CONTAINER_TAGS | VOID_DROPPED | REVIEWED_TOO\n"),
                "RISKY must include every reconstructor set");
    }

    @Test
    void theBuilderReadsInlineStylesAsTheReconstructorDoes() throws Exception {
        String source = builder();
        assertEquals(StrictHtmlReconstructor.NEUTRAL_STYLES, new HashSet<>(literal(source, "NEUTRAL_STYLES")));
        assertEquals(Set.of(StrictHtmlReconstructor.CARRIED_BLOCK), new HashSet<>(literal(source, "CARRIED_STYLES")));
        // Its elements are the brackets literal() stops at: read the whole line, single- and double-quoted strings.
        Matcher line = Pattern.compile("(?m)^STYLE_FORBIDDEN = \\((.*)\\)$").matcher(source);
        assertTrue(line.find(), "STYLE_FORBIDDEN not found in the builder");
        List<String> forbidden = new ArrayList<>();
        Matcher q = Pattern.compile("'((?:[^'\\\\]|\\\\.)*)'|\"([^\"]*)\"").matcher(line.group(1));
        while (q.find()) forbidden.add(q.group(1) != null ? q.group(1).replace("\\\\", "\\") : q.group(2));
        assertEquals(StrictHtmlReconstructor.STYLE_FORBIDDEN, forbidden);
        assertEquals(StrictHtmlReconstructor.HIDING_STYLES, literal(source, "HIDING_STYLES"));
        assertEquals(StrictHtmlReconstructor.UNREADABLE_STYLES, literal(source, "UNREADABLE_STYLES"));
        // What a reviewer may accept at one place: a table of raw strings, each pattern on a line of its own.
        Matcher table = Pattern.compile("(?ms)^PLACE_STYLES = \\{\n(.*?)^}").matcher(source);
        assertTrue(table.find(), "PLACE_STYLES not found in the builder");
        java.util.Map<String, String> places = new java.util.HashMap<>();
        Matcher row = Pattern.compile("(?m)^    '([a-z-]+)': r'(.*)',$").matcher(table.group(1));
        while (row.find()) places.put(row.group(1), row.group(2));
        assertEquals(StrictPlaceStyle.PROPERTIES, places);
        assertEquals(StrictPlaceStyle.EXPLAINED, new HashSet<>(literal(source, "PLACE_EXPLAINED")));
        assertEquals(StrictPlaceStyle.COMPUTED, new HashSet<>(literal(source, "PLACE_COMPUTED")));
        assertTrue(source.contains("\nPLACE_IGNORED = r\"" + StrictPlaceStyle.IGNORED + "\"\n"), "PLACE_IGNORED");
        // Python's \\w is Java's letters, numbers and the underscore.
        assertTrue(
                source.contains("\nPLACE_EXPRESSION = r'" + StrictPlaceStyle.EXPRESSION.replace("\\p{L}\\p{N}_", "\\w")
                        + "'\n"),
                "PLACE_EXPRESSION");
        // The removed characters: the builder writes them out, Java names them; both must be exactly this set.
        assertTrue(
                source.contains("\nSTYLE_SPACE = re.compile('[ \\t\\n\\x0b\\f\\r\\x00-\\x1f\\x7f-\\x9f]')\n"),
                "the builder's STYLE_SPACE changed");
        Pattern java = Pattern.compile(StrictHtmlReconstructor.STYLE_SPACE);
        Set<Integer> expected = new HashSet<>();
        for (int c = 0; c <= 0x20; c++) expected.add(c);
        for (int c = 0x7f; c <= 0x9f; c++) expected.add(c);
        Set<Integer> matched = new HashSet<>();
        for (int c = 0; c <= Character.MAX_CODE_POINT; c++) {
            if (java.matcher(Character.toString(c)).matches()) matched.add(c);
        }
        assertEquals(expected, matched);
    }
}
