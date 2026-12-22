package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.helex.forge.cda.CdaXmlException;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.TextNode;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.ValueSource;

/**
 * The strict page of {@code certificatemain}: health declarations, health certificates and declarations of will. The
 * samples are the published ones; a version without a sample of its own draws a neighbour's.
 */
class StrictCertificatemainTest {
    private static final List<String> VERSIONS =
            List.of("4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0");
    private static final String WILL = "CDA_Tahteavaldus_tervishoiuteenuse_osutamiseks_";
    private static final String SHARING = "CDA_Tahteavaldus_isikuandmete_tootlemiseks_";
    private static final String DECLARATION = "CDA_Tervisedeklaratsioon-7.0";
    private static final String ORGANS = WILL + "kudede_ja_elundi_siirdamine_JAH-7.0";

    private static byte[] sample(String version, String name) throws Exception {
        return StrictEvidence.naming(
                StrictEvidence.read("certificatemain/" + name + ".xml"), version + "/certificatemain.xsl");
    }

    private static boolean before(String version, String other) {
        return version.compareTo(other) < 0;
    }

    /** The samples whose published page of this version shows them whole. */
    private static List<String> shown(String version) {
        List<String> names = new ArrayList<>(List.of(
                before(version, "6.0") ? "CDA_Tervisedeklaratsioon-5.1" : DECLARATION,
                "CDA_Tervisedeklaratsioon_eeltaidetud-7.0",
                "CDA_Tervisedeklaratsioon_inglise_keeles-7.0",
                "CDA_Tervisedeklaratsioon_vene_keeles-7.0",
                version.equals("4.0")
                        ? "CDA_Tervisetoend_otsus_koos_terviseandmetega_A-4.0"
                        : before(version, "6.0")
                                ? "CDA_Tervisetoend_koos_terviseandmetega-5.1"
                                : "CDA_Tervisetoend_koos_terviseandmetega-7.0",
                "CDA_Tervisetoend_otsus-7.0",
                "CDA_Tervisetoend_otsus2-7.0",
                ORGANS,
                WILL + "keha_yleandmine_oppetooks_EI-7.0",
                WILL + "vere_ylekandmine_JAH_kehtuvusajaga-7.0"));
        if (before(version, "7.0"))
            names.addAll(List.of(SHARING + "valisriigis-4.0", SHARING + "valisriigis_tyhistamine-4.0"));
        if (!before(version, "6.1")) names.addAll(List.of(SHARING + "KM_ei-7.0", SHARING + "KM_jah-7.0"));
        if (!before(version, "8.0"))
            names.addAll(List.of(SHARING + "valisriigis_jah-7.0", SHARING + "valisriigis_jah_eP-8.2"));
        return names;
    }

    private static Document strict(byte[] cda) {
        return Jsoup.parse(
                CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html());
    }

    private static void assertRefused(byte[] cda, String why) {
        var refusal = assertThrows(
                CdaXmlException.class, () -> CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS), why);
        assertEquals("UNSAFE_FIDELITY", refusal.getMessage(), why);
    }

    private static byte[] replaced(byte[] cda, String pattern, String by) {
        String xml = new String(cda, StandardCharsets.UTF_8);
        String changed = xml.replaceFirst(pattern, by);
        assertFalse(changed.equals(xml), pattern);
        return changed.getBytes(StandardCharsets.UTF_8);
    }

    /** The document with the value of the first question of this code replaced; "" leaves none. */
    private static byte[] answer(byte[] cda, String question, String value) {
        return replaced(
                cda,
                "(?s)(<code\\b[^>]*\\bcode=\"" + question.replace(".", "\\.")
                        + "\"[^>]*/>(?:\\s|<!--.*?-->)*)<value\\b[^>]*/>",
                "$1" + value);
    }

    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void theStrictPageShowsWhatThePublishedPageShows(String version) throws Exception {
        String name = version + "/certificatemain.xsl";
        // The module draws the boxes, so the published ones stand for them, state included.
        Map<StrictCatalogue.Action, StrictEvidence.SiteText> boxes = Map.of(
                StrictCatalogue.Action.UNSUPPORTED,
                (site, record) -> site.replaceWith(new TextNode(site.hasAttr("checked") ? " [x] " : " [ ] ")));
        for (String sample : shown(version)) {
            byte[] cda = sample(version, sample);
            StrictEvidence.compare(name, cda, boxes);
            Document doc = strict(cda);
            assertTrue(
                    doc.select("script,style,input,img,form,[id],[style],[onclick],[href]")
                            .isEmpty(),
                    sample);
            assertTrue(doc.body().text().length() > 300, sample);
        }
    }

    /** From 8.0 on a declaration of will may show its text as marked up; no sample has more than a list. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "8.2", "9.0"})
    void theMarkedUpTextOfADeclarationIsShown(String version) throws Exception {
        String name = version + "/certificatemain.xsl";
        String text =
                "<text><list ID=\"a\"><caption>Loend</caption><item><caption>Pealkiri</caption><paragraph><content>Sisu<sub>1</sub><sup>2</sup></content> lisa<br/>rida"
                        + "</paragraph><footnote>Joonealune</footnote></item></list>"
                        + "<list listType=\"ordered\"><item>Punkt</item></list>"
                        + "<paragraph><linkHtml href=\"http://example.org\" title=\"Leht\">Viide</linkHtml></paragraph>"
                        + "<table><caption>Tabel</caption><colgroup><col/></colgroup><thead><tr><th>P1</th><th>P2</th></tr></thead>"
                        + "<tfoot><tr><td>J1</td><td>J2</td></tr></tfoot>"
                        + "<tbody><tr><td>12</td><td>34</td></tr></tbody></table></text>";
        byte[] cda = replaced(sample(version, ORGANS), "(?s)(<structuredBody.*?)<text>.*?</text>", "$1" + text);
        StrictEvidence.compare(name, cda);
        Document doc = strict(cda);
        String shown = doc.body().text();
        for (String part : List.of(
                "Pealkiri", "lisa rida", "Joonealune", "Punkt", "Viide", "Loend", "Tabel", "Leht", "P1 P2 12 34 J1 J2"))
            assertTrue(shown.contains(part), part + ": " + shown);
        assertEquals(1, doc.select("ol").size());
        var documents = new ArrayList<byte[]>(List.of(cda));
        for (String sample : shown(version)) documents.add(sample(version, sample));
        // The boxes are the module's, which the audited page does not have. The rest this page never draws: an
        // indenting
        // cell of other documents, and the columns, which the published table leaves out.
        var open = StrictEvidence.unreached(name, documents);
        open.removeIf(site -> site.endsWith("\tanswer of the health declaration"));
        assertEquals(3, open.size(), open.toString());
        assertEquals(
                1,
                open.stream()
                        .filter(site -> site.endsWith("\tempty cell that indents a line"))
                        .count());
    }

    @ParameterizedTest
    @ValueSource(strings = {"4.0", "9.0"})
    void everyAnswerOfAFilledDeclarationHasItsState(String version) throws Exception {
        String text = strict(sample(version, DECLARATION)).body().text();
        assertTrue(text.contains("[x] jah [ ] ei"), "a yes");
        assertTrue(text.contains("[ ] jah [x] ei"), "a no");
        assertFalse(text.contains("[ ] jah [ ] ei"), "every question of the sample is answered");
        String empty = strict(sample(version, "CDA_Tervisedeklaratsioon_eeltaidetud-7.0"))
                .body()
                .text();
        assertTrue(empty.contains("[ ] jah [ ] ei"));
        assertFalse(empty.contains("[x]"));
    }

    /** An unknown answer, which the published page shows as a question alone (product owner, 2026-12-22). */
    @ParameterizedTest
    @CsvSource({
        "4.0, '', [ei ole märgitud]",
        "5.2, '', [ei ole märgitud]",
        "9.0, '', [ei ole märgitud]",
        "4.0, _inglise_keeles, [not recorded]",
        "9.0, _inglise_keeles, [not recorded]",
        "4.0, _vene_keeles, [не указано]",
        "9.0, _vene_keeles, [не указано]"
    })
    void anUnknownAnswerSaysThatItIsNotRecorded(String version, String language, String words) throws Exception {
        byte[] cda = sample(version, "CDA_Tervisedeklaratsioon" + (language == null ? "" : language) + "-7.0");
        String before = strict(cda).body().text();
        assertFalse(before.contains(words));
        for (String question : List.of("1.1", "3.1", "19.2.1")) {
            String label = label(cda, question);
            byte[] unknown = answer(cda, question, "<value xsi:type=\"BL\" nullFlavor=\"UNK\"/>");
            Document doc = strict(unknown);
            String row = doc.select("tr").stream()
                    .filter(tr -> tr.select("tr").size() == 1 && tr.text().contains(words))
                    .map(tr -> tr.text())
                    .reduce((a, b) -> a + " // " + b)
                    .orElseThrow();
            assertTrue(row.contains(label), question + ": " + row);
            assertFalse(row.contains("[x]") || row.contains("[ ]"), row);
            assertEquals(1, count(doc.body().text(), words), question);
        }
    }

    private static int count(String text, String part) {
        return text.split(java.util.regex.Pattern.quote(part), -1).length - 1;
    }

    private static String label(byte[] cda, String question) {
        var code = Jsoup.parse(new String(cda, StandardCharsets.UTF_8), "", org.jsoup.parser.Parser.xmlParser())
                .select("observation > code[code=" + question + "]")
                .first();
        return code.attr("displayName").strip().replaceAll("\\s+", " ");
    }

    @Test
    void anAnswerThatIsNotYesNoOrUnknownIsRefused() throws Exception {
        for (String version : VERSIONS) {
            byte[] cda = sample(version, DECLARATION);
            strict(cda);
            for (String question : List.of("1.1", "3.1", "19.2.1")) {
                for (String value : new String[] {
                    "<value xsi:type=\"BL\" value=\"1\"/>",
                    "<value xsi:type=\"BL\" value=\"TRUE\"/>",
                    "<value xsi:type=\"BL\" value=\"\"/>",
                    "<value xsi:type=\"BL\"/>",
                    "<value xsi:type=\"BL\" value=\"true\" nullFlavor=\"UNK\"/>",
                    "<value xsi:type=\"BL\" value=\"true\"/><value xsi:type=\"BL\" value=\"false\"/>",
                    "<value xsi:type=\"ED\">vahel</value>",
                    "<value xsi:type=\"ED\" nullFlavor=\"UNK\"/>",
                    "<value xsi:type=\"CD\" code=\"1\" displayName=\"jah\"/>"
                }) assertRefused(answer(cda, question, value), version + " " + question + " " + value);
            }
            // No value at all is an empty answer: the page shows its boxes empty.
            strict(answer(cda, "1.1", ""));
        }
    }

    @Test
    void aTypeWithoutALayoutIsRefused() throws Exception {
        for (String version : VERSIONS) {
            byte[] cda = sample(version, ORGANS);
            strict(cda);
            String type = "1\\.3\\.6\\.1\\.4\\.1\\.28284\\.6\\.1\\.1\\.265";
            for (String other : List.of("248", "26"))
                assertRefused(replaced(cda, type, "1.3.6.1.4.1.28284.6.1.1." + other), version + " " + other);
            assertRefused(
                    replaced(
                            sample(version, "CDA_Tervisetoend_otsus-7.0"),
                            "(?s)<structuredBody.*</structuredBody>",
                            ""),
                    version + " no structured body");
            if (before(version, "6.1"))
                for (String sample : List.of("KM_ei-7.0", "KM_jah-7.0"))
                    assertRefused(sample(version, SHARING + sample), version + " " + sample);
        }
    }

    /** From 7.0 on the page never says that the declaration is a refusal; before, it shows the words of the refusal. */
    @Test
    void aCrossBorderRefusalThatReadsAsAConsentIsRefused() throws Exception {
        for (String version : VERSIONS) {
            byte[] refusal = sample(version, SHARING + "valisriigis_tyhistamine-4.0");
            if (before(version, "7.0")) {
                assertTrue(strict(refusal).body().text().contains("Keelan juurdepääsu"), version);
                assertRefused(
                        replaced(refusal, "(<act [^>]*negationInd=)\"true\"", "$1\"1\""),
                        version + " without its dates");
                continue;
            }
            assertRefused(refusal, version);
            assertRefused(sample(version, SHARING + "valisriigis_ei-7.0"), version);
            // A text the page of 7.0 shows too, so that only the decision is left to refuse it for.
            byte[] listed = replaced(
                    sample(version, SHARING + "KM_jah-7.0"),
                    "1\\.3\\.6\\.1\\.4\\.1\\.28284\\.6\\.1\\.1\\.298",
                    "1.3.6.1.4.1.28284.6.1.1.270");
            strict(listed);
            assertRefused(
                    replaced(listed, "(<(?:act|observation) [^>]*negationInd=)\"false\"", "$1\"true\""),
                    version + " in a list");
            if (before(version, "8.0")) continue;
            byte[] consent = sample(version, SHARING + "valisriigis_jah-7.0");
            strict(consent);
            for (String negation : List.of("true", "1"))
                assertRefused(
                        replaced(consent, "(<act [^>]*negationInd=)\"false\"", "$1\"" + negation + "\""),
                        version + " " + negation);
        }
    }

    /** A text of which this version's page leaves out a part is shown in full (product owner, 2026-12-22). */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void aDeclarationOfWillShowsItsFullText(String version) throws Exception {
        var samples = new ArrayList<String>(List.of(ORGANS, WILL + "keha_yleandmine_oppetooks_EI-7.0"));
        if (!before(version, "6.1")) samples.add(SHARING + "KM_jah-7.0");
        for (String sample : samples) {
            byte[] will = sample(version, sample);
            for (String[] change : new String[][] {
                {"<list\\b", "<paragraph>lisatingimus</paragraph><list"},
                {"<list\\b", "lisatingimus<list"},
                {"<list\\b", "<br/>7<list"},
                {"</list>", "</list><table><tbody><tr><td>lisatingimus</td></tr></tbody></table>"},
                {"<item>", "<item>lisatingimus"},
                {"</item>", "<footnote>lisatingimus</footnote></item>"},
                {"</item>", "<titleContent>lisatingimus</titleContent></item>"},
                {"</item>", "<footnote>joonealune</footnote><titleFootnote>lisatingimus</titleFootnote></item>"},
                {"</item>", "<renderMultimedia><caption>lisatingimus</caption></renderMultimedia></item>"},
                {"(?s)<content>(.*?)</content>", "<paragraph><content>$1</content></paragraph>"},
                {"(?s)<content>(.*?)</content>", "<content>$1<sup>lisatingimus</sup></content>"}
            }) {
                String what = version + " " + sample + " " + change[1];
                byte[] changed = replaced(will, change[0], change[1]);
                assertWholeText(changed, what);
                // A caption that the page draws twice does not make up for the piece.
                assertWholeText(
                        replaced(
                                changed,
                                "<list\\b[^>]*>",
                                "$0<caption>Väga pikk pealkiri selle loendi kohal</caption>"),
                        what + " below a caption");
            }
            assertRefused(
                    replaced(
                            will, "<list\\b", "<paragraph><sup><content>lisatingimus</content></sup></paragraph><list"),
                    version + " " + sample + " a text that no template draws");
        }
        if (!before(version, "7.0")) assertWholeText(sample(version, SHARING + "valisriigis_jah-7.0"), version);
    }

    /** Up to 6.1 the page of a cross-border declaration shows its paragraphs, and the entries in place of its tables. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1"})
    void aCrossBorderDeclarationShowsItsFullText(String version) throws Exception {
        for (String sample : List.of("valisriigis-4.0", "valisriigis_tyhistamine-4.0")) {
            byte[] will = sample(version, SHARING + sample);
            for (String change :
                    List.of("<paragraph>lisatingimus</paragraph>", "lisatingimus", "<caption>lisatingimus</caption>"))
                assertWholeText(replaced(will, "</text>", change + "</text>"), version + " " + sample + " " + change);
        }
        byte[] consent = sample(version, SHARING + "valisriigis-4.0");
        byte[] unnamed = replaced(consent, "(?s)<entry\\b.*?</entry>", "");
        assertWholeText(unnamed, version + " a country without its entry");
        assertEquals(1, count(strict(unnamed).body().text(), "Austria"), version);
        String entry = strict(replaced(consent, "<td>Austria</td>", "<td>Soome</td>"))
                .body()
                .text();
        for (String part : List.of("Soome", "Riik: Austria", "Kehtiv kuni: 23.03.2011"))
            assertTrue(entry.contains(part), part + ": " + entry);
    }

    /** A piece that the page leaves out counts as missing, also where the page has the same words elsewhere. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1"})
    void aPieceThatStandsElsewhereOnThePageIsStillMissed(String version) throws Exception {
        byte[] consent = sample(version, SHARING + "valisriigis-4.0");
        for (String lost : List.of("Austria", "Riik:", "22.03.2011", "Annan", "a")) {
            String added = strict(replaced(consent, "</text>", "<paragraph>" + lost + "</paragraph></text>"))
                    .body()
                    .html();
            assertTrue(added.contains("<p>" + lost + "</p>"), version + " " + lost + ": " + added);
        }
        // The dates of two countries change places in the text alone: the entries still have every one of them.
        String swapped = strict(replaced(
                        consent,
                        "(?s)<td>23\\.03\\.2011</td>(.*)<td>23\\.03\\.2016</td>",
                        "<td>23.03.2016</td>$1<td>23.03.2011</td>"))
                .body()
                .text();
        assertTrue(swapped.contains("Riik: Austria Kehtivuse algus: 22.03.2011 Kehtiv kuni: 23.03.2016"), swapped);
    }

    /** The page draws the caption of a list twice, which must not make up for a piece it leaves out. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "8.0", "9.0"})
    void aPieceIsMissedBesideACaptionDrawnTwice(String version) throws Exception {
        byte[] will = replaced(
                sample(version, ORGANS),
                "(?s)<list>(.*?)<content>(.*?)</content>",
                "<list><caption>Pikk pealkiri</caption>$1<paragraph><content>$2<sup><content>ei</content></sup></content></paragraph>");
        assertRefused(will, version);
    }

    /**
     * From 7.0 on, and from 6.1 for the Ministry of Defence, the page shows only the text that stands directly in an item.
     * A word in bold is lost, and "ei" is one that turns a decision round. It stands elsewhere in the text too, and a
     * caption that the page draws twice is longer than the word, so neither a search nor a length would notice.
     */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void aWordInInnerMarkupIsShown(String version) throws Exception {
        String bold = "<content styleCode=\"Bold\">EI</content>";
        var wills = new java.util.LinkedHashMap<String, byte[]>();
        for (String sample : List.of(ORGANS, WILL + "keha_yleandmine_oppetooks_EI-7.0", SHARING + "KM_jah-7.0"))
            if (!sample.startsWith(SHARING) || !before(version, "6.1")) wills.put(sample, sample(version, sample));
        // A cross-border consent, and up to 6.1 a refusal, which these versions show as one; all with a list.
        if (!before(version, "7.0"))
            wills.put(
                    "270",
                    replaced(
                            wills.get(SHARING + "KM_jah-7.0"),
                            "1\\.3\\.6\\.1\\.4\\.1\\.28284\\.6\\.1\\.1\\.298",
                            "1.3.6.1.4.1.28284.6.1.1.270"));
        else
            for (String sample : List.of("valisriigis-4.0", "valisriigis_tyhistamine-4.0"))
                wills.put(
                        "270 " + sample,
                        replaced(
                                sample(version, SHARING + sample),
                                "(?s)(<text\\b[^>]*>).*?</text>",
                                "$1<list><item><caption>Otsus</caption><content>Annan loa</content></item></list></text>"));
        for (var will : wills.entrySet()) {
            for (String[] change : new String[][] {
                {"(?s)<content>(.*?)</content>", "<content>AAA " + bold + " LUBA</content>"},
                {"(?s)<content>(.*?)</content>", "<content>EI ole nii: $1 " + bold + " LUBA</content>"},
                {"(?s)<caption>(.*?)</caption>", "<caption>$1 " + bold + "</caption>"},
                {
                    "(?s)<list\\b[^>]*>(.*?)<content>(.*?)</content>",
                    "<list><caption>Väga pikk pealkiri, EI</caption>$1<content>$2 " + bold + " LUBA</content>"
                },
                {
                    "(?s)<caption>(.*?)</caption>(\\s*)<content>(.*?)</content>",
                    "<caption>$1, EI</caption>$2<content>$3 " + bold + " LUBA</content>"
                },
                {
                    "(?s)<item>(.*?)<content>(.*?)</content>",
                    "<item><caption>Väga pikk pealkiri</caption>$1<paragraph><content>AAA " + bold
                            + " LUBA</content></paragraph>"
                }
            }) {
                if (!new String(will.getValue(), StandardCharsets.UTF_8).contains("<caption>")
                        && change[0].contains("<caption>")) continue;
                assertWholeText(
                        replaced(will.getValue(), change[0], change[1]),
                        version + " " + will.getKey() + " " + change[1]);
            }
        }
    }

    private static void assertWholeText(byte[] cda, String what) {
        var text = Jsoup.parse(new String(cda, StandardCharsets.UTF_8), "", org.jsoup.parser.Parser.xmlParser())
                .select("structuredBody section > text")
                .first();
        String shown = strict(cda).body().text();
        String page = shown.replaceAll("[\\s\\u00a0]+", "");
        var pieces = new ArrayList<String>();
        text.nodeStream(TextNode.class).map(TextNode::text).forEach(pieces::add);
        for (String piece : pieces) {
            String wanted = piece.replaceAll("[\\s\\u00a0]+", "");
            assertTrue(page.contains(wanted), what + ": " + piece + ": " + shown);
        }
        // Together too, so that a short piece is not found somewhere else on the page.
        String once = text.wholeText().replaceAll("[\\s\\u00a0]+", "");
        // The templates of a free text draw the caption of a list twice; nothing else may stand between the pieces.
        for (var caption : text.select("list > caption")) caption.appendText(caption.wholeText());
        String twice = text.wholeText().replaceAll("[\\s\\u00a0]+", "");
        assertTrue(page.contains(once) || page.contains(twice), what + ": in its order: " + shown);
        assertFalse(shown.contains("märgitud"), what);
    }

    /** Without a decision the page says so and shows the text of the document (product owner, 2026-12-22). */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void aDeclarationOfWillWithoutADecisionSaysThatItIsNotRecorded(String version) throws Exception {
        var wills = new java.util.LinkedHashMap<String, List<String>>();
        wills.put(ORGANS, List.of("Tervishoiuteenuse tahteavalduse otsus", "Nõusolek rakkude", "annan oma nõusoleku"));
        if (before(version, "7.0"))
            wills.put(
                    SHARING + "valisriigis-4.0",
                    List.of("Tahteavaldus isikuandmete", "Annan nõusoleku", "Riik: Prantsusmaa", "22.03.2011"));
        else if (!version.equals("7.0"))
            wills.put(
                    SHARING + "valisriigis_jah-7.0", List.of("Nõusolek terviseandmete", "Siia tuleb nõusoleku tekst"));
        if (!before(version, "6.1"))
            wills.put(SHARING + "KM_ei-7.0", List.of("Terviseandmete avamise otsus", "Keeldun nõusoleku andmisest"));
        for (var will : wills.entrySet()) {
            byte[] cda = sample(version, will.getKey());
            assertFalse(strict(cda).body().text().contains("märgitud"), "a decision is recorded");
            for (String decision : new String[] {"", " negationInd=\"\"", " negationInd=\"vahel\""})
                assertUndecided(all(cda, "(<act\\b[^>]*?) negationInd=\"[^\"]*\"", "$1" + decision), will.getValue());
            assertUndecided(all(cda, "(?s)<entry\\b.*?</entry>", ""), will.getValue());
        }
        assertTrue(strict(all(
                        replaced(sample(version, ORGANS), "(<languageCode code=)\"[^\"]*\"", "$1\"ENG\""),
                        " negationInd=\"false\"",
                        ""))
                .body()
                .text()
                .contains("Otsus: [not recorded]"));
    }

    /** The countries of a cross-border declaration stand in its text; one that the text leaves out is added. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1"})
    void aCountryWithoutADecisionIsShownOnce(String version) throws Exception {
        byte[] cda = all(sample(version, SHARING + "valisriigis-4.0"), " negationInd=\"false\"", "");
        String text = strict(cda).body().text();
        String bare = strict(replaced(cda, "(?s)<list>.*</list>", "")).body().text();
        for (String country : List.of("Austria", "Prantsusmaa", "Itaalia")) {
            assertEquals(1, count(text, country), text);
            assertEquals(1, count(bare, "Riik: " + country), bare);
        }
        assertEquals(3, count(bare, "Kehtivuse algus: 22.03.2011"), bare);
        assertTrue(bare.contains("Kehtiv kuni: 23.03.2016"), bare);
        // Without a country the published page still shows the dates.
        String dates = strict(all(cda, "(?s)<participant\\b.*?</participant>", ""))
                .body()
                .text();
        assertEquals(
                3, count(dates, "Kehtivuse algus: 22.03.2011") - count(text, "Kehtivuse algus: 22.03.2011"), dates);
    }

    private static void assertUndecided(byte[] cda, List<String> parts) {
        String text = strict(cda).body().text();
        assertEquals(1, count(text, "Otsus: [ei ole märgitud]"), text);
        int at = text.indexOf(parts.get(0));
        assertTrue(at >= 0 && at < text.indexOf("Otsus: ["), "the heading comes first: " + text);
        for (String part : parts.subList(1, parts.size()))
            assertTrue(text.indexOf(part) > text.indexOf("Otsus: ["), part + ": " + text);
    }

    private static byte[] all(byte[] cda, String pattern, String by) {
        String xml = new String(cda, StandardCharsets.UTF_8);
        String changed = xml.replaceAll(pattern, by);
        assertFalse(changed.equals(xml), pattern);
        return changed.getBytes(StandardCharsets.UTF_8);
    }

    /** The page has one place for the decision, so it could not say which of them is missing. */
    @Test
    void aDeclarationOfWillWithOnlySomeOfItsDecisionsIsRefused() throws Exception {
        for (String version : VERSIONS) {
            byte[] two = replaced(
                    sample(version, ORGANS), "(?s)(<entry\\b.*?</entry>)", "$1<entry><act classCode=\"ACT\"/></entry>");
            assertRefused(two, version + " organs");
            assertRefused(
                    replaced(
                            sample(version, ORGANS),
                            "(?s)<act\\b([^>]*)>(.*?)</act>",
                            "<act><entryRelationship><act$1>$2</act></entryRelationship></act>"),
                    version + " a decision where the page does not look");
            byte[] sharing = sample(version, SHARING + (before(version, "7.0") ? "valisriigis-4.0" : "KM_ei-7.0"));
            strict(sharing);
            assertRefused(replaced(sharing, "(<act [^>]*?) negationInd=\"[^\"]*\"", "$1"), version + " sharing");
        }
    }

    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void outputsMatchTheirDraftReferences(String version) throws Exception {
        for (String sample : shown(version)) {
            if (!Set.of("4.0", "9.0").contains(version)
                    && !sample.contains("Tervisetoend_koos")
                    && !sample.contains(SHARING)) continue;
            StrictEvidence.compareReference(version + "-certificatemain/" + sample + ".html", sample(version, sample));
        }
    }
}
