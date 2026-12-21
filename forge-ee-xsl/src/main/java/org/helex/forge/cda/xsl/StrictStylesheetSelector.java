package org.helex.forge.cda.xsl;

import java.util.HashMap;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;

/** Parser for an xml-stylesheet PI; this class does not authorize or resolve resources. */
final class StrictStylesheetSelector {
    private static final Set<String> ATTRIBUTES = Set.of("type", "href", "title", "media", "charset", "alternate");
    private static final Pattern NAME = Pattern.compile("[A-Za-z][A-Za-z0-9_-]*");
    private static final Pattern URL = Pattern.compile(
            "https?://pub\\.e-tervis\\.ee/standards2/Standards/([0-9]+(?:\\.[0-9]+)*)/XSL/([A-Za-z0-9_-]+\\.xsl|(?:0\\.9|0\\.91|1\\.0)/main\\.xsl)");

    private StrictStylesheetSelector() {}

    /** The stylesheet a document's instruction selects: its canonical entry path and the href as parsed. */
    record Selection(String entry, String href) {}

    /** Returns the canonical candidate path or null for a malformed or disallowed PI. */
    static String candidate(String data) {
        Selection selection = select(data);
        return selection == null ? null : selection.entry();
    }

    /** Returns the selection or null for a malformed or disallowed PI. */
    static Selection select(String data) {
        Map<String, String> values = new HashMap<>();
        int i = 0;
        while (i < data.length()) {
            while (i < data.length() && space(data.charAt(i))) i++;
            if (i == data.length()) break;
            int start = i;
            while (i < data.length() && !space(data.charAt(i)) && data.charAt(i) != '=') i++;
            String key = data.substring(start, i);
            if (!NAME.matcher(key).matches() || !ATTRIBUTES.contains(key) || values.containsKey(key)) return null;
            while (i < data.length() && space(data.charAt(i))) i++;
            if (i == data.length() || data.charAt(i++) != '=') return null;
            while (i < data.length() && space(data.charAt(i))) i++;
            if (i == data.length() || (data.charAt(i) != '\'' && data.charAt(i) != '"')) return null;
            char quote = data.charAt(i++);
            start = i;
            while (i < data.length() && data.charAt(i) != quote) i++;
            if (i == data.length()) return null;
            String value = decode(data.substring(start, i++));
            if (value == null || (i < data.length() && !space(data.charAt(i)))) return null;
            values.put(key, value);
        }
        String type = values.get("type"), href = values.get("href");
        if ((!"text/xsl".equals(type) && !"application/xslt+xml".equals(type))
                || href == null
                || (values.containsKey("alternate") && !"no".equals(values.get("alternate")))) return null;
        var match = URL.matcher(href);
        if (!match.matches() || (match.group(2).contains("/") && !"1.0".equals(match.group(1)))) return null;
        return new Selection(match.group(1) + "/" + match.group(2), href);
    }

    private static boolean space(char c) {
        return c == ' ' || c == '\t' || c == '\n' || c == '\r';
    }

    private static String decode(String value) {
        StringBuilder out = new StringBuilder();
        for (int i = 0; i < value.length(); ) {
            char c = value.charAt(i++);
            if (c == '<') return null;
            if (c != '&') {
                out.append(c);
                continue;
            }
            int end = value.indexOf(';', i);
            if (end < 0) return null;
            String entity = value.substring(i, end);
            int cp;
            switch (entity) {
                case "amp" -> cp = '&';
                case "lt" -> cp = '<';
                case "gt" -> cp = '>';
                case "apos" -> cp = '\'';
                case "quot" -> cp = '"';
                default -> {
                    try {
                        if (entity.startsWith("#x") && entity.substring(2).matches("[0-9a-fA-F]+")) {
                            cp = Integer.parseInt(entity.substring(2), 16);
                        } else if (entity.startsWith("#") && entity.substring(1).matches("[0-9]+")) {
                            cp = Integer.parseInt(entity.substring(1), 10);
                        } else return null;
                    } catch (NumberFormatException ex) {
                        return null;
                    }
                }
            }
            if (!(cp == 9
                    || cp == 10
                    || cp == 13
                    || cp >= 0x20 && cp <= 0xD7FF
                    || cp >= 0xE000 && cp <= 0xFFFD
                    || cp >= 0x10000 && cp <= 0x10FFFF)) return null;
            out.appendCodePoint(cp);
            i = end + 1;
        }
        return out.toString();
    }
}
