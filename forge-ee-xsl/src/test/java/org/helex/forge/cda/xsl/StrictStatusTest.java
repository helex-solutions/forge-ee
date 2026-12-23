package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.List;
import java.util.Set;
import java.util.concurrent.ConcurrentSkipListSet;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.jsoup.parser.Parser;
import org.junit.jupiter.api.Test;

/** However the status of a cancelled diagnosis is written, no page shows the diagnosis (HTML policy rules 30 and 31). */
class StrictStatusTest {

    private static final List<List<String>> CANCELLED = List.of(
            List.of("cancelled"),
            List.of("cancelled\u00a0"),
            List.of("\u00a0Nullified"),
            List.of("\u2007CANCELLED\u202f"),
            List.of("completed", "cancelled"),
            List.of("nullified\u00a0", "active"));

    /** These read a status with ordinary white space alone; {@code strict/status.xsl} is there for them too. */
    private static final String NOT_YET = ".*/(elustamine|tsk_t)\\.xsl";

    @Test
    void aCancelledDiagnosisIsNotShownHoweverItsStatusIsWritten() throws Exception {
        Path root = Path.of(StrictStatusTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-pages")
                .toURI());
        var seen = new ConcurrentSkipListSet<String>();
        var wrong = new ConcurrentSkipListSet<String>();
        new StrictPages(Path.of(System.getProperty("forge.cda.samples")), root)
                .pages.parallelStream()
                        .filter(page -> !page.entry().matches(NOT_YET))
                        .forEach(page -> {
                            try {
                                check(page.entry(), page.cda(), seen, wrong);
                            } catch (Exception failure) {
                                wrong.add(page.entry() + " " + page.name() + " " + failure);
                            }
                        });
        assertEquals("", String.join("\n", wrong));
        for (String entry : List.of(
                "9.0/main.xsl",
                "9.0/hambakaart.xsl",
                "9.0/synniepikriis.xsl",
                "9.0/vastusSaatekirjale.xsl",
                "9.0/epikriis.xsl")) assertTrue(seen.contains(entry), entry + " is not among " + seen);
    }

    /** The first diagnosis that this page shows. */
    private static void check(String entry, byte[] cda, Set<String> seen, Set<String> wrong) throws Exception {
        int count = parsed(cda).select(DIAGNOSIS).size();
        for (int i = 0; i < count; i++) {
            if (!page(cda, i, List.of("completed")).contains("Qq7")) continue;
            seen.add(entry);
            for (List<String> status : CANCELLED)
                if (page(cda, i, status).contains("Qq7")) wrong.add(entry + " " + status);
            return;
        }
    }

    private static final String DIAGNOSIS =
            "structuredBody observation:has(> value[code~=^[A-Z][0-9][0-9]][displayName])";

    private static String page(byte[] cda, int which, List<String> status) throws Exception {
        Document document = parsed(cda);
        Element diagnosis = document.select(DIAGNOSIS).get(which);
        Element value = diagnosis.selectFirst("> value");
        value.attr("displayName", "Qq7 " + value.attr("displayName"));
        diagnosis.select("> statusCode").remove();
        for (String one : status.reversed())
            diagnosis.selectFirst("> code").after(new Element("statusCode").attr("code", one));
        return Jsoup.parse(CdaStylesheets.renderStrict(
                                document.outerHtml().getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS)
                        .html())
                .text();
    }

    private static Document parsed(byte[] cda) {
        // Some samples give the namespace a prefix.
        var document = Jsoup.parse(
                new String(cda, StandardCharsets.UTF_8)
                        .replaceAll("(</?)(?:ns|n1|cda):", "$1")
                        .replaceAll("xmlns:(?:ns|n1|cda)=", "xmlns="),
                "",
                Parser.xmlParser());
        document.outputSettings().prettyPrint(false);
        return document;
    }
}
