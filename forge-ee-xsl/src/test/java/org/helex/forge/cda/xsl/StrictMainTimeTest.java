package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertTimeoutPreemptively;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.stream.Collectors;
import java.util.stream.IntStream;
import org.jsoup.nodes.Element;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

/**
 * A long document may not hold the general page for minutes. The time grows with the length of a text; only for findings that
 * each have a line and an entry of their own it still grows faster, so they are fewer here. The limit is far above what these
 * documents take (three to eleven seconds), and far below what they took when each line was compared with all others. With so few
 * findings the test does not notice when the search of an entry by its rarest word is lost.
 */
class StrictMainTimeTest {
    private static final Duration LIMIT = Duration.ofSeconds(45);

    @ParameterizedTest
    @CsvSource({"rows, 40000", "breaks, 20000", "raised, 20000", "findings, 4000", "results, 400"})
    void aLongDocumentTakesNoLongTime(String kind, int number) throws Exception {
        var cda = StrictPlannedTest.sample("8.1/epikriis.xsl", "ANA");
        Element laboratory = cda.selectFirst("section:has(> code[code=ANA])");
        Element text = cda.selectFirst("section:has(> code[code=SUR]) > text");
        switch (kind) {
            case "rows" ->
                text.append("<table><tbody>" + lines(number, "<tr><td>Rida %1$d</td><td>%1$d,5 g/l</td></tr>")
                        + "</tbody></table>");
            // The page itself draws this text.
            case "breaks" ->
                cda.selectFirst("section:has(> code[code=SUM]) > text")
                        .append("<paragraph>" + lines(number, "Rida %1$d: %1$d,5 g/l<br/>") + "</paragraph>");
            case "raised" -> text.append(lines(number, "<paragraph>Rida %1$d 10<sup>9</sup>/l</paragraph>"));
            // Each with a line of the text that only its own entry says.
            case "findings" -> {
                text.append("<table><tbody>" + lines(number, "<tr><td>%1$d,5 g/l</td><td>Leid %1$d</td></tr>")
                        + "</tbody></table>");
                text.parent()
                        .append(
                                lines(
                                        number,
                                        "<entry><observation classCode=\"OBS\" moodCode=\"EVN\"><code code=\"L\" displayName=\"Leid %1$d\"/>"
                                                + "<value xsi:type=\"PQ\" value=\"%1$d,5\" unit=\"g/l\"/></observation></entry>"));
            }
            default -> {
                Element entry = laboratory.selectFirst("> entry");
                String one = entry.outerHtml();
                for (int i = 1; i < number; i++) entry.after(one);
            }
        }
        byte[] xml = StrictEvidence.naming(cda.outerHtml().getBytes(StandardCharsets.UTF_8), "8.0/main.xsl");
        String html = assertTimeoutPreemptively(
                LIMIT,
                () -> CdaStylesheets.renderStrict(xml, StrictEvidence.OPTIONS).html());
        if (!kind.equals("results"))
            assertTrue(html.contains((kind.equals("findings") ? "Leid " : "Rida ") + number), kind);
    }

    private static String lines(int number, String line) {
        return IntStream.rangeClosed(1, number).mapToObj(line::formatted).collect(Collectors.joining());
    }
}
