package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;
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

    /** The sample as a document of this version: a health declaration has a section 22, on sleep, from 6.0 on. */
    private static byte[] sample(String version, String name) throws Exception {
        byte[] cda = whole(version, name);
        return before(version, "6.0") && name.startsWith("CDA_Tervisedeklaratsioon") && !name.endsWith("5.1")
                ? replaced(cda, SLEEP, "")
                : cda;
    }

    private static final String SLEEP =
            "(?s)<component\\b[^>]*>\\s*<section\\b[^>]*>(?:(?!<section\\b).)*?<code code=\"22\".*(?=</structuredBody>)";

    private static byte[] whole(String version, String name) throws Exception {
        // Without the comments, which repeat attributes and elements: a test that changes one would change the comment.
        return StrictEvidence.naming(
                new String(StrictEvidence.read("certificatemain/" + name + ".xml"), StandardCharsets.UTF_8)
                        .replaceAll("(?s)<!--.*?-->", "")
                        .getBytes(StandardCharsets.UTF_8),
                version + "/certificatemain.xsl");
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
                        ? FORM_4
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
        if (!before(version, "6.1")) names.addAll(List.of(SHARING + "KM_jah-7.0"));
        if (!before(version, "8.0"))
            names.addAll(List.of(SHARING + "valisriigis_jah-7.0", SHARING + "valisriigis_jah_eP-8.2"));
        return names;
    }

    private static Document strict(byte[] cda) {
        return Jsoup.parse(
                CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS).html());
    }

    private static final String WORDS = "[ei saa töödelda]";
    private static final String TOP_LINE =
            "Osa sellest dokumendist ei saanud töödelda. Need kohad on märgitud tekstiga " + WORDS + ".";

    /** The page of a document of which this many parts give way, without the line at the top. */
    private static String marked(byte[] cda, int parts, String why) {
        var rendered = CdaStylesheets.renderStrict(cda, StrictEvidence.OPTIONS);
        String text = Jsoup.parse(rendered.html()).body().text();
        assertEquals(parts, rendered.unprocessedParts(), why + ": " + text);
        assertTrue(text.startsWith(TOP_LINE), why + ": " + text);
        text = text.substring(TOP_LINE.length()).strip();
        assertEquals(parts, count(text, WORDS), why + ": " + text);
        return text;
    }

    private static String squeezed(String text) {
        return text.replaceAll("[\\s\\u00a0]+", " ").strip();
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
            if (sample.startsWith(WILL) || sample.endsWith("valisriigis-4.0") || sample.endsWith("tyhistamine-4.0"))
                assertPublishedButForTheDecision(cda, version + " " + sample);
            else if (sample.equals(FORM_4))
                assertEquals(
                        published(cda),
                        squeezed(marked(cda, 7, sample).replace(WORDS, "")),
                        "the published page but for the words");
            else StrictEvidence.compare(name, cda, boxes);
            Document doc = strict(cda);
            assertTrue(
                    doc.select("script,style,input,img,form,[id],[style],[onclick],[href]")
                            .isEmpty(),
                    sample);
            assertTrue(doc.body().text().length() > 300, sample);
        }
    }

    private static final String FORM_4 = "CDA_Tervisetoend_otsus_koos_terviseandmetega_A-4.0";

    private static String published(byte[] cda) {
        return squeezed(Jsoup.parse(
                        CdaStylesheets.render(cda, CdaStylesheets.Scripts.KEEP).html())
                .body()
                .text());
    }

    /**
     * The form of 4.0 calls every contraindication absolute, by the name of its list, and leaves out the limits that a
     * result exceeds. The words stand beside each, and the result stays.
     */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void aLostKindOfContraindicationAndAnExceededLimitAreMarked(String version) throws Exception {
        byte[] cda = sample(version, FORM_4);
        String page = squeezed(strict(cda).body().text());
        for (String part : List.of(
                "A-tervisetõendi absoluut vastunäidustused (RHK-10) " + WORDS
                        + " Epilepsiahoogu ei ole esinenud vähemalt ühe aasta jooksul",
                "süstoolne 165 mmHg " + WORDS + " diastoolne 110 mmHg " + WORDS,
                "süstoolne 163 mmHg " + WORDS + " diastoolne 109 mmHg " + WORDS))
            assertTrue(page.contains(part), part + ": " + page);
        int parts = count(page, WORDS);
        // One contraindication, four blood pressures, the sight and the blood sugar, and the line at the top.
        assertEquals(8, parts, page);
        // An absolute one in the list of absolute ones is what the page says.
        String absolute = squeezed(strict(all(
                        cda,
                        "(<value\\b[^>]*)code=\"29920004\"([^>]*displayName=\")Suhteline",
                        "$1code=\"56136002\"$2Absoluutne"))
                .body()
                .text());
        assertEquals(parts - 1, count(absolute, WORDS), absolute);
        assertFalse(absolute.contains("(RHK-10) " + WORDS), absolute);
        // In a list that does not say so, the kind of an absolute one is lost too.
        String other = squeezed(strict(all(
                        cda,
                        "(?s)codeSystemName=\"A-tervisetõendi absoluut([^>]*>.*?<value\\b[^>]*)code=\"29920004\"",
                        "codeSystemName=\"A-tervisetõendi$1code=\"56136002\""))
                .body()
                .text());
        assertTrue(other.contains("A-tervisetõendi vastunäidustused (RHK-10) " + WORDS), other);
        // Without a recorded kind the page leaves nothing out.
        String without = squeezed(strict(replaced(cda, "(?s)(</originalText>\\s*)<qualifier>.*?</qualifier>", "$1"))
                .body()
                .text());
        assertEquals(parts - 1, count(without, WORDS), without);
        // An exceeded limit in the clinical blood count.
        String limit =
                "<reference typeCode=\"SPRT\"><externalObservation><code code=\"1\" displayName=\"Hb &lt; 80\"/></externalObservation></reference>";
        String count = "<code code=\"66202\" displayName=\"Hemogramm\"/><effectiveTime value=\"20140504\"/>";
        byte[] low = examined(
                version,
                count + parameter("Hb", quantity("60", "g/L")).replace("</observation>", limit + "</observation>"));
        assertEquals(
                List.of("Hb", "60 g/L " + WORDS, ""),
                rows(strict(low), "Referentsväärtus").get(1));
        byte[] empty = examined(
                version,
                count
                        + parameter("Hb", "").replace("</observation>", limit + "</observation>")
                        + parameter("RBC", quantity("7", "")));
        assertEquals(
                List.of("Hb", WORDS, ""),
                rows(strict(empty), "Referentsväärtus").get(1));
        // Beside a pulse that has the words itself.
        byte[] pulse = examined(
                version,
                "<code code=\"392570002\" displayName=\"Vererõhk\"/><effectiveTime value=\"20140504\"/>"
                        + within("<code code=\"364075005\"/>", quantity("65", "Hz") + limit));
        marked(pulse, 2, version + " a lost pulse with a limit");
        // Beside the sight of the eye that it is about, and none beside the others.
        List<String> codes = List.of("386709002", "386708005", "420050001", "397535006", "397534005", "397536007");
        for (String limited : codes) {
            StringBuilder sight = new StringBuilder();
            for (String code : codes)
                sight.append(within(
                        "<code code=\"" + code + "\"/>",
                        quantity("0." + (codes.indexOf(code) + 1), "") + (code.equals(limited) ? limit : "")));
            String seen = marked(
                    examined(
                            version,
                            "<code code=\"363983007\" displayName=\"Nägemine\"/><effectiveTime value=\"20140504\"/>"
                                    + sight + "<value xsi:type=\"ST\">vaba tekst</value>"),
                    1,
                    version + " " + limited);
            assertTrue(seen.contains("0." + (codes.indexOf(limited) + 1) + " " + WORDS), seen);
        }
        // A result that the document says is not recorded, alone and beside another one.
        String unknown = "<value xsi:type=\"PQ\" nullFlavor=\"NI\" unit=\"g/L\"/>";
        String second = parameter("RBC", quantity("7", ""));
        assertEquals(
                List.of("Hb", "[ei ole märgitud]", ""),
                rows(strict(examined(version, count + parameter("Hb", unknown) + second)), "Referentsväärtus")
                        .get(1));
        assertEquals(
                List.of("Hb", WORDS, ""),
                rows(
                                strict(examined(
                                        version, count + parameter("Hb", unknown + quantity("60", "g/L")) + second)),
                                "Referentsväärtus")
                        .get(1));
    }

    /** The page of a declaration on organs, the body or blood is the published one with the decision under its heading. */
    private static void assertPublishedButForTheDecision(byte[] cda, String what) {
        String published = published(cda);
        String shown = squeezed(strict(cda).body().text());
        var decision = java.util.regex.Pattern.compile(
                        "(tahteavalduse otsus|välisriigis) Otsus: (nõusolek|keeldumine)( \\(kehtiv kuni [0-9.]+\\))?")
                .matcher(shown);
        assertTrue(decision.find(), what + ": " + shown);
        assertEquals(published, decision.replaceFirst("$1"), what);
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
        // The published page loses both marks here: ours alone says that the numbers are lowered and raised.
        assertPublishedButForTheDecision(replaced(cda, "Sisu<sub>1</sub><sup>2</sup>", "Sisu₁²"), version);
        Document doc = strict(cda);
        String shown = doc.body().text();
        assertTrue(shown.contains("Sisu₁² lisa"), shown);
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
        open.removeIf(
                site -> site.endsWith("\tanswer of the health declaration") || site.contains("clinical blood count"));
        assertEquals(3, open.size(), open.toString());
        assertEquals(
                1,
                open.stream()
                        .filter(site -> site.endsWith("\tempty cell that indents a line"))
                        .count());
    }

    /** What the page has is drawn by these templates and no others: another one needs a decision of its own. */
    @Test
    void theModuleReplacesTheseTemplatesAlone() throws Exception {
        var templates = new java.util.TreeSet<String>();
        for (String name : List.of("controls-declaration", "controls-declaration-4.0", "controls-declaration-6.1"))
            for (var e : Jsoup.parse(
                            new String(
                                    CdaStylesheets.class
                                            .getResourceAsStream("/org/helex/forge/cda/xsl/strict/" + name + ".xsl")
                                            .readAllBytes(),
                                    StandardCharsets.UTF_8),
                            "",
                            org.jsoup.parser.Parser.xmlParser())
                    .select("xsl|template"))
                templates.add(
                        e.hasAttr("name")
                                ? e.attr("name")
                                : e.attr("match").replaceAll("(?s)\\[.*", "") + " mode " + e.attr("mode") + " priority "
                                        + e.attr("priority"));
        String will = "urn:structuredBody mode willhealthcare";
        assertEquals(
                new java.util.TreeSet<>(List.of(
                        "(urn:sub | urn:sup) mode text priority 1",
                        "urn:content mode text priority 2",
                        "urn:structuredBody mode willhealthcare_epSOS willhealthcare_record_sharing priority 20",
                        "(urn:title | urn:titleContent | urn:titleFootnote | urn:footnoteRef | urn:renderMultimedia mode text priority 1",
                        "chooseCertificateDocument",
                        "td mode forge:decision priority ",
                        "emptyRadiobutton",
                        "forge-named-words",
                        "forge-not-recorded",
                        "forge-texts",
                        "forge-will",
                        "forge-decision",
                        "forge-ends",
                        "forge-health-decision",
                        "forge-lines",
                        "node() mode forge:decided priority ",
                        "forge-refused",
                        "forge-words",
                        "option",
                        "radio",
                        "radiobutton",
                        "subdata",
                        will + "_epSOS priority 5",
                        will + "_epSOS priority 6",
                        will + " willhealthcare_epSOS willhealthcare_record_sharing priority 2",
                        will + "_epSOS willhealthcare_record_sharing priority 3",
                        will + " priority 7",
                        will + "_record_sharing priority 1",
                        will + "_epSOS priority 1",
                        will + "_epSOS priority 4",
                        will + "_record_sharing priority 3.5",
                        will + "_record_sharing priority 4")),
                templates);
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

    /** "[x] jah [" above "] ei" can be read as either answer, and so can a box above its label. */
    @Test
    void noLineBreaksInABoxOrBeforeItsLabel() throws Exception {
        for (String version : VERSIONS) {
            for (String sample : shown(version)) {
                if (!sample.startsWith("CDA_Tervisedeklaratsioon")) continue;
                String text = strict(sample(version, sample)).body().wholeText();
                var box = java.util.regex.Pattern.compile("\\[[x \u00a0]](.?)", java.util.regex.Pattern.DOTALL)
                        .matcher(text);
                int found = 0;
                while (box.find()) {
                    found++;
                    assertFalse(box.group().startsWith("[ "), version + " " + sample);
                    assertEquals("\u00a0", box.group(1), version + " " + sample);
                }
                assertTrue(found > 20, version + " " + sample + ": " + found);
            }
        }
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

    /** The code of the language can have white space round it. The page then has our words in one language all the same. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "9.0"})
    void theWordsForAnUnknownAnswerFollowACodeWithSpaces(String version) throws Exception {
        byte[] cda = answer(
                sample(version, "CDA_Tervisedeklaratsioon_inglise_keeles-7.0"),
                "1.1",
                "<value xsi:type=\"BL\" nullFlavor=\"UNK\"/>");
        for (var one : java.util.Map.of(" ENG ", "[not recorded]", "\n rus", "[не указано]", "en", "[ei ole märgitud]")
                .entrySet()) {
            String text = strict(
                            replaced(cda, "languageCode code=\"[^\"]*\"", "languageCode code=\"" + one.getKey() + "\""))
                    .body()
                    .text();
            for (String words : List.of("[not recorded]", "[не указано]", "[ei ole märgitud]"))
                assertEquals(words.equals(one.getValue()) ? 1 : 0, count(text, words), one + words);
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

    /** The words stand in place of the boxes, beside the question; the rest of the page is the one with the answer. */
    @Test
    void anAnswerThatIsNotYesNoOrUnknownGivesWay() throws Exception {
        for (String version : VERSIONS) {
            byte[] cda = sample(version, DECLARATION);
            for (String question : List.of("1.1", "3.1", "19.2.1")) {
                boolean box = !question.equals("1.1");
                String yes = squeezed(strict(answer(
                                answer(cda, question, "<value/>"), question, "<value xsi:type=\"BL\" value=\"true\"/>"))
                        .body()
                        .text());
                String label = squeezed(label(cda, question));
                String asked = box ? "[x] " + label : label + " [x] jah [ ] ei";
                // The first of its name on the page: other sections have a box of the same name.
                assertTrue(yes.contains(asked), version + " " + question + ": " + yes);
                String gone = box ? WORDS + " " + label : label + " " + WORDS;
                for (String[] value : new String[][] {
                    {"<value xsi:type=\"BL\" value=\"1\"/>", ""},
                    {"<value xsi:type=\"BL\" value=\"TRUE\"/>", ""},
                    {"<value xsi:type=\"BL\" value=\"\"/>", ""},
                    {"<value xsi:type=\"BL\"/>", ""},
                    {"<value xsi:type=\"BL\" value=\"true\" nullFlavor=\"UNK\"/>", ""},
                    {"<value xsi:type=\"BL\" value=\"true\"/><value xsi:type=\"BL\" value=\"false\"/>", ""},
                    {"<value xsi:type=\"ED\">vahel</value>", " vahel"},
                    {"<value xsi:type=\"ED\" nullFlavor=\"UNK\"/>", ""},
                    {"<value xsi:type=\"CD\" code=\"1\" displayName=\"jah\"/>", ""}
                }) {
                    String what = version + " " + question + " " + value[0];
                    assertEquals(
                            yes.replaceFirst(
                                    java.util.regex.Pattern.quote(asked),
                                    java.util.regex.Matcher.quoteReplacement(gone + value[1])),
                            squeezed(marked(answer(cda, question, value[0]), 1, what)),
                            what);
                }
            }
            // No value at all is an empty answer: the page shows its boxes empty.
            assertFalse(strict(answer(cda, "1.1", "")).body().text().contains(WORDS));
        }
    }

    /** The published page shows the header alone; here the words stand in place of the body. */
    @Test
    void aTypeWithoutALayoutHasTheWordsForItsBody() throws Exception {
        for (String version : VERSIONS) {
            byte[] cda = sample(version, ORGANS);
            var without = new java.util.LinkedHashMap<String, byte[]>();
            for (String other : List.of("248", "26"))
                without.put(
                        other,
                        replaced(
                                cda,
                                "1\\.3\\.6\\.1\\.4\\.1\\.28284\\.6\\.1\\.1\\.265",
                                "1.3.6.1.4.1.28284.6.1.1." + other));
            without.put("no structured body", replaced(cda, "(?s)<structuredBody.*</structuredBody>", ""));
            if (before(version, "6.1"))
                for (String sample : List.of("KM_ei-7.0", "KM_jah-7.0"))
                    without.put(sample, sample(version, SHARING + sample));
            for (var document : without.entrySet()) {
                String what = version + " " + document.getKey();
                String header = StrictEvidence.audit(version + "/certificatemain.xsl", document.getValue(), "n")
                        .body()
                        .text();
                assertTrue(header.contains("Ly Cuusk"), what);
                assertEquals(
                        (header + WORDS).replaceAll("[\\s\\u00a0]+", ""),
                        marked(document.getValue(), 1, what).replaceAll("[\\s\\u00a0]+", ""),
                        what);
            }
        }
    }

    /**
     * Where the page draws the text alone, from 7.0 on and from 6.1 for the Ministry of Defence, it never says that the
     * declaration is a refusal: its title stays, and nothing of its text. Before, it shows the words of the refusal.
     */
    @Test
    void aRefusalOfSharingThatCanReadAsAConsentShowsItsTitleAlone() throws Exception {
        for (String version : VERSIONS) {
            byte[] refusal = sample(version, SHARING + "valisriigis_tyhistamine-4.0");
            if (before(version, "7.0"))
                assertTrue(strict(refusal).body().text().contains("Keelan juurdepääsu"), version);
            else {
                assertTitleAlone(refusal, version);
                assertTitleAlone(sample(version, SHARING + "valisriigis_ei-7.0"), version);
                byte[] listed = replaced(
                        sample(version, SHARING + "KM_jah-7.0"),
                        "1\\.3\\.6\\.1\\.4\\.1\\.28284\\.6\\.1\\.1\\.298",
                        "1.3.6.1.4.1.28284.6.1.1.270");
                assertFalse(strict(listed).body().text().contains(WORDS));
                assertTitleAlone(
                        replaced(listed, "(<(?:act|observation) [^>]*negationInd=)\"false\"", "$1\"true\""),
                        version + " in a list");
                byte[] consent = sample(version, SHARING + "valisriigis_jah-7.0");
                assertFalse(strict(consent).body().text().contains(WORDS));
                for (String negation : List.of("true", "1", "TRUE", "0"))
                    assertTitleAlone(
                            replaced(consent, "(<act [^>]*negationInd=)\"false\"", "$1\"" + negation + "\""),
                            version + " " + negation);
            }
            if (!before(version, "6.1")) assertTitleAlone(sample(version, SHARING + "KM_ei-7.0"), version + " defence");
        }
    }

    private static void assertTitleAlone(byte[] cda, String why) {
        var section = Jsoup.parse(new String(cda, StandardCharsets.UTF_8), "", org.jsoup.parser.Parser.xmlParser())
                .select("structuredBody section")
                .first();
        String text = squeezed(marked(cda, 1, why));
        String title = squeezed(section.children().select("title").first().text());
        assertTrue(text.endsWith(title + " " + WORDS), why + ": " + text);
        for (var piece : section.children().select("text").first().getAllElements())
            if (piece.ownText().strip().length() > 12)
                assertFalse(text.contains(squeezed(piece.ownText())), why + ": " + piece.ownText());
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
                {"(?s)<content>(.*?)</content>", "<content>$1 <sup>lisatingimus</sup></content>"},
                {"<list\\b", "<paragraph><sup><content>lisatingimus</content></sup></paragraph><list"}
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
            // Of a table, the published templates draw nothing that stands beside its parts.
            String beside = marked(
                    replaced(will, "<list\\b", "<table>lisatingimus<tbody><tr><td>1</td></tr></tbody></table><list"),
                    1,
                    version + " " + sample + " a text that no template draws");
            assertTrue(beside.endsWith(WORDS), beside);
        }
        if (!before(version, "7.0")) assertWholeText(sample(version, SHARING + "valisriigis_jah-7.0"), version);
    }

    /** Up to 6.1 the page of a cross-border declaration shows its paragraphs, and the entries in place of its tables. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1"})
    void aCrossBorderDeclarationShowsItsFullText(String version) throws Exception {
        byte[] refusal = sample(version, SHARING + "valisriigis_tyhistamine-4.0");
        assertWholeText(refusal, version + " the published refusal");
        for (String change :
                List.of("<paragraph>lisatingimus</paragraph>", "lisatingimus", "<caption>lisatingimus</caption>")) {
            assertWholeText(
                    replaced(sample(version, SHARING + "valisriigis-4.0"), "</text>", change + "</text>"),
                    version + " " + change);
            // So does a refusal, below the line that names it.
            assertRefusedWhole(replaced(refusal, "</text>", change + "</text>"), version + " " + change);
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

    /** Every decision is a refusal: its line once, directly above the whole text, and no country beside it. */
    private static void assertRefusedWhole(byte[] cda, String what) throws Exception {
        assertWholeText(cda, what);
        String page = squeezed(strict(cda).body().text());
        assertFalse(page.contains(WORDS), what + ": " + page);
        assertEquals(1, count(page, "Otsus: "), what + ": " + page);
        assertTrue(
                page.contains("Tahteavaldus isikuandmete töötlemiseks välisriigis Otsus: keeldumine ")
                        || page.contains("Nõusolek terviseandmete piiriüleseks kasutamiseks Otsus: keeldumine "),
                what + ": " + page);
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
                "<list><caption>Pikk pealkiri</caption>$1<paragraph><content>$2 <sup><content>ei</content></sup></content></paragraph>");
        assertWholeText(will, version);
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
                String what = version + " " + will.getKey() + " " + change[1];
                byte[] changed = replaced(will.getValue(), change[0], change[1]);
                if (will.getKey().contains("tyhistamine")) assertRefusedWhole(changed, what);
                else assertWholeText(changed, what);
            }
        }
    }

    /** Deleted text would read as valid, and in a declaration it can be the decision itself. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void deletedTextOfADeclarationHasTheWords(String version) throws Exception {
        var wills = new ArrayList<>(List.of(ORGANS, WILL + "keha_yleandmine_oppetooks_EI-7.0"));
        wills.add(SHARING + (before(version, "7.0") ? "valisriigis-4.0" : "valisriigis_jah-7.0"));
        if (!before(version, "6.1")) wills.add(SHARING + "KM_jah-7.0");
        for (String will : wills) {
            // Some samples have no list, and a page may draw no other text by itself.
            for (String text : List.of(
                    "<list><item><caption>PEALKIRI</caption><content>ESIMENE <content revised=\"delete\">AAA</content> KOLMAS</content></item></list>",
                    "<paragraph>ESIMENE <content revised=\"delete\">AAA <content>BBB</content></content> KOLMAS</paragraph>",
                    "<list><item><content>ESIMENE KOLMAS</content><content revised=\"delete\">AAA</content></item></list>",
                    // The usual form of these samples, for which a page up to 6.1 stays as published.
                    "<paragraph><content>ESIMENE KOLMAS</content></paragraph><paragraph><content revised=\"delete\">AAA</content></paragraph>",
                    "<paragraph><content revised=\"delete\">AAA</content></paragraph>")) {
                String page = squeezed(strict(replaced(
                                sample(version, will), "(?s)(<text\\b[^>]*>).*?</text>", "$1" + text + "</text>"))
                        .body()
                        .text());
                String what = version + " " + will + " " + text + ": " + page;
                assertFalse(page.contains("AAA") || page.contains("BBB"), what);
                assertTrue(
                        page.contains("ESIMENE " + WORDS + " KOLMAS")
                                || page.contains("ESIMENE KOLMAS " + WORDS)
                                // The line at the top of the page has them once.
                                || !text.contains("ESIMENE") && count(page, WORDS) > 1,
                        what);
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
        assertFalse(shown.contains("[ei ole märgitud]"), what);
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
        if (!before(version, "6.1")) wills.put(SHARING + "KM_jah-7.0", List.of("Terviseandmete avamise otsus"));
        for (var will : wills.entrySet()) {
            byte[] cda = sample(version, will.getKey());
            assertFalse(strict(cda).body().text().contains("märgitud"), "a decision is recorded");
            assertUndecided(all(cda, "(<act\\b[^>]*?) negationInd=\"[^\"]*\"", "$1"), will.getValue());
            // A value that nobody can read is a record too, so nothing says "not recorded".
            for (String value : List.of("", "vahel")) {
                String page = page(all(cda, "(<act\\b[^>]*? negationInd=)\"[^\"]*\"", "$1\"" + value + "\""));
                assertTrue(page.contains(WORDS) && !page.contains("märgitud]"), page);
                assertFalse(page.contains(": nõusolek"), page);
            }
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

    /**
     * Up to 6.1 the published page tells a refused country from a consent by its missing name alone. No refused decision
     * is listed as a country: the words stand for it above the text, whatever the form of that text.
     */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1"})
    void aRefusedCountryIsNeverListedAsAConsent(String version) throws Exception {
        byte[] consent = sample(version, SHARING + "valisriigis-4.0");
        assertFalse(strict(consent).body().text().contains(WORDS));
        String act = "(<act [^>]*?negationInd=)\"false\"([^>]*>.*?</act>)";
        var texts = new java.util.LinkedHashMap<String, byte[]>();
        texts.put("tables", consent);
        texts.put(
                "no tables",
                replaced(consent, "(?s)<list>.*</list>", "<list><item><content>Luban</content></item></list>"));
        texts.put(
                "countries in a list",
                replaced(
                        consent,
                        "(?s)<list>.*</list>",
                        "<list><item><content>Austria, Prantsusmaa, Itaalia</content></item></list>"));
        for (var text : texts.entrySet()) {
            byte[] cda = text.getValue();
            boolean tables = text.getKey().equals("tables");
            // The country, the words and the consents left; the second act is that of Prantsusmaa.
            var shapes = new java.util.LinkedHashMap<String, Object[]>();
            byte[] second = nth(cda, 2, act, "$1\"true\"$2");
            shapes.put("the second refused", new Object[] {second, 1, List.of("Austria", "Itaalia")});
            shapes.put(
                    "all refused",
                    new Object[] {all(cda, " negationInd=\"false\"", " negationInd=\"true\""), 1, List.of()});
            shapes.put(
                    "refused beside unclear", new Object[] {nth(second, 1, act, "$1\"1\"$2"), 2, List.of("Itaalia")});
            shapes.put(
                    "refused beside one without a decision",
                    new Object[] {nth(second, 1, act, "$1\"\"$2"), 2, List.of("Itaalia")});
            for (String negation : List.of("true", "false"))
                shapes.put("another code " + negation, new Object[] {
                    nth(
                            cda,
                            2,
                            "(<act [^>]*?negationInd=)\"false\"([^>]*>\\s*<code code=)\"64292-6\"",
                            "$1\"" + negation + "\"$2\"60591-5\""),
                    1,
                    List.of("Austria", "Itaalia")
                });
            shapes.put("no act", new Object[] {nth(cda, 2, "<act\\b.*?</act>", ""), 1, List.of("Austria", "Itaalia")});
            for (var shape : shapes.entrySet()) {
                String what = version + ", " + text.getKey() + ", " + shape.getKey();
                byte[] changed = (byte[]) shape.getValue()[0];
                if (shape.getKey().equals("all refused")) {
                    assertRefusedWhole(changed, what);
                    continue;
                }
                String page = marked(changed, (int) shape.getValue()[1], what);
                assertWholeText(changed, what);
                // The words say which country they are about, when the document does.
                assertEquals(
                        !shape.getKey().equals("no act"),
                        page.contains("Riik: Prantsusmaa " + WORDS),
                        what + ": " + page);
                assertEquals(
                        shape.getKey().startsWith("refused beside"), page.contains("Riik: Austria " + WORDS), what);
                assertTrue(page.indexOf(WORDS) < page.indexOf("Annan nõusoleku"), what + ": " + page);
                assertTrue(page.lastIndexOf(WORDS) < page.indexOf("Annan nõusoleku"), what + ": " + page);
                // A country of a consent stands in the table of the text or, without one, in the list of the module.
                if (!tables) {
                    List<?> left = (List<?>) shape.getValue()[2];
                    assertEquals(
                            left.size(),
                            count(page, "Riik: ") - count(page.replaceAll("Riik: \\S+ \\[", "Rida ["), "Rida ["),
                            what + ": " + page);
                    for (Object country : left) assertTrue(page.contains("Riik: " + country), what + ": " + page);
                }
            }
        }
        // A consent without a country keeps its empty place, as published: without it, it would look like a refusal.
        byte[] unnamed = nth(texts.get("no tables"), 2, "<participant\\b.*?</participant>", "");
        String page = strict(unnamed).body().text();
        assertFalse(page.contains(WORDS), page);
        assertEquals(3, count(page, "Riik:"), page);
        // The refusal in the form of 7.0, whose entry has no country and whose text reads as a consent.
        byte[] later = sample(version, SHARING + "valisriigis_ei-7.0");
        assertRefusedWhole(later, version + " in the form of 7.0");
        // Beside a consent it stays, with the words for both: it names no country, so it may be about that of the
        // consent.
        byte[] both = replaced(
                later,
                "(?s)(<entry\\b.*?</entry>)",
                "$1<entry><act negationInd=\"false\"><code code=\"64292-6\"/></act></entry>");
        String text = marked(both, 2, version + " beside a consent");
        assertTrue(text.indexOf(WORDS) < text.indexOf("Siia tuleb nõusoleku tekst"), text);
    }

    /** The document with the match of this place replaced, counted from 1. */
    private static byte[] nth(byte[] cda, int place, String pattern, String by) {
        String xml = new String(cda, StandardCharsets.UTF_8);
        var match = java.util.regex.Pattern.compile(pattern, java.util.regex.Pattern.DOTALL)
                .matcher(xml);
        int from = 0;
        for (int i = 0; i < place; i++) {
            assertTrue(match.find(), pattern + " " + place);
            if (i < place - 1) from = match.end();
        }
        String rest = xml.substring(from);
        String changed = java.util.regex.Pattern.compile(pattern, java.util.regex.Pattern.DOTALL)
                .matcher(rest)
                .replaceFirst(by);
        assertFalse(changed.equals(rest), pattern);
        return (xml.substring(0, from) + changed).getBytes(StandardCharsets.UTF_8);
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

    /** The text of a refusal can read as a consent, so the recorded decision stands above it. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void theRecordedDecisionStandsAboveTheText(String version) throws Exception {
        String heading = "Tervishoiuteenuse tahteavalduse otsus Otsus: ";
        byte[] consent = sample(version, ORGANS);
        byte[] refusal = sample(version, WILL + "keha_yleandmine_oppetooks_EI-7.0");
        assertTrue(squeezed(strict(consent).body().text()).contains(heading + "nõusolek "), version);
        assertTrue(squeezed(strict(refusal).body().text()).contains(heading + "keeldumine "), version);
        byte[] turned = all(consent, " negationInd=\"false\"", " negationInd=\"true\"");
        String page = squeezed(strict(turned).body().text());
        assertTrue(page.contains(heading + "keeldumine "), page);
        assertTrue(page.contains("annan oma nõusoleku"), page);
        // A text that the published page cuts short has the line too, and a decision that is not clear has none.
        assertTrue(
                squeezed(strict(replaced(turned, "<list\\b", "lisatingimus<list"))
                                .body()
                                .text())
                        .contains(heading + "keeldumine lisatingimus"),
                version);
        for (String unclear : List.of("1", "0", "TRUE", "")) {
            String shown = squeezed(strict(all(consent, " negationInd=\"false\"", " negationInd=\"" + unclear + "\""))
                    .body()
                    .text());
            assertFalse(shown.contains("Otsus: nõusolek") || shown.contains("Otsus: keeldumine"), unclear + shown);
        }
        byte[] both = replaced(
                consent,
                "(?s)(<entry\\b.*?</entry>)",
                "$1<entry><act negationInd=\"true\"><code code=\"x\"/></act></entry>");
        // Nobody can say what a refusal without a name is about.
        String shown = marked(both, 2, version);
        assertFalse(shown.contains(": nõusolek") || shown.contains(": keeldumine"), shown);
    }

    /** No line stands above a consent when another decision, or something about this one, says that it is none. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void aConsentThatIsInDoubtHasTheWordsAndNoLine(String version) throws Exception {
        var consents = new ArrayList<>(List.of(ORGANS, WILL + "vere_ylekandmine_JAH_kehtuvusajaga-7.0"));
        if (before(version, "7.0")) consents.add(SHARING + "valisriigis-4.0");
        if (!before(version, "6.1")) consents.add(SHARING + "KM_jah-7.0");
        if (!before(version, "7.0")) consents.add(SHARING + "valisriigis_jah-7.0");
        String act = "(?s)(<act\\b[^>]*?negationInd=\"false\"[^>]*>)";
        for (String name : consents) {
            byte[] consent = sample(version, name);
            // Not every sample has a status.
            byte[] bare = new String(consent, StandardCharsets.UTF_8)
                    .replace("<statusCode code=\"completed\"/>", "")
                    .getBytes(StandardCharsets.UTF_8);
            var shapes = new java.util.LinkedHashMap<String, byte[]>();
            // A refusal in a section inside the section, of which the published page shows nothing.
            shapes.put(
                    "nested refusal",
                    replaced(
                            consent,
                            "(?s)</section>(?!.*</section>)",
                            "<component><section><title>Teine</title><text>keeldun</text><entry><act classCode=\"CONS\""
                                    + " moodCode=\"EVN\" negationInd=\"true\"><code code=\"64292-6\"/></act></entry>"
                                    + "</section></component></section>"));
            shapes.put("nullFlavor", replaced(consent, act, "<act nullFlavor=\"UNK\" negationInd=\"false\">"));
            for (String status : List.of(
                    "cancelled",
                    "nullified",
                    "aborted",
                    "held",
                    "suspended",
                    "obsolete",
                    "new",
                    "\u00a0New ",
                    "normal",
                    "kehtib",
                    " CANCELLED ",
                    "\u00a0nullified\u202f"))
                shapes.put(status, replaced(bare, act, "$1<statusCode code=\"" + status + "\"/>"));
            shapes.put(
                    "statuses that do not agree",
                    replaced(bare, act, "$1<statusCode code=\"completed\"/><statusCode code=\"new\"/>"));
            // The document says that the status is unknown, or has one without a code; that is not the same as saying
            // nothing.
            for (String unknown : List.of(
                    "nullFlavor=\"UNK\"",
                    "code=\"completed\" nullFlavor=\"NI\"",
                    "displayName=\"new\"",
                    "code=\"\"",
                    "code=\"\u00a0\"",
                    "")) shapes.put("a status with " + unknown, replaced(bare, act, "$1<statusCode " + unknown + "/>"));
            shapes.put("a status in words", replaced(bare, act, "$1<statusCode>new</statusCode>"));
            shapes.put(
                    "a second status without a code",
                    replaced(bare, act, "$1<statusCode code=\"completed\"/><statusCode/>"));
            // Planned or asked for, not given.
            for (String mood : List.of("INT", "RQO"))
                shapes.put(mood, replaced(consent, act, "<act moodCode=\"" + mood + "\" negationInd=\"false\">"));
            for (String end : List.of("2025", "", "20251399", "20250401abc", "202504019999"))
                shapes.put("an end that nobody can read: " + end, ending(consent, "false", end));
            shapes.put(
                    "an end that is unknown",
                    all(ending(consent, "false", "UNK"), "<high value=\"UNK\"/>", "<high nullFlavor=\"UNK\"/>"));
            // Two acts in one entry, the refusal second.
            shapes.put(
                    "two acts",
                    replaced(
                            consent,
                            "(?s)</act>\\s*</entry>",
                            "</act><act classCode=\"CONS\" moodCode=\"EVN\" negationInd=\"true\"><code code=\"64292-6\"/></act>"
                                    + "</entry>"));
            shapes.put(
                    "no act", replaced(consent, "(?s)</entry>(?!.*</entry>)", "</entry><entry nullFlavor=\"UNK\"/>"));
            for (var shape : shapes.entrySet()) {
                String what = version + " " + name + " " + shape.getKey();
                var rendered = CdaStylesheets.renderStrict(shape.getValue(), StrictEvidence.OPTIONS);
                String page = squeezed(Jsoup.parse(rendered.html()).body().text());
                assertTrue(rendered.unprocessedParts() > 0, what + ": " + page);
                if (!name.startsWith(WILL)) {
                    assertFalse(page.contains("Otsus: "), what + ": " + page);
                    continue;
                }
                // On organs, the body or blood the words stand in the place of the decision, and hide no other.
                boolean other = shape.getKey().equals("no act");
                assertEquals(1, count(page, "Otsus: " + WORDS), what + ": " + page);
                assertEquals(other ? 1 : 0, count(page, ": nõusolek"), what + ": " + page);
            }
        }
    }

    /** A decision counts when it is finished or in force, or when nothing is said of its status. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void aDecisionThatIsFinishedOrInForceStands(String version) throws Exception {
        var consents = new ArrayList<>(List.of(ORGANS));
        if (before(version, "7.0")) consents.add(SHARING + "valisriigis-4.0");
        if (!before(version, "7.0")) consents.add(SHARING + "valisriigis_jah-7.0");
        for (String name : consents) {
            String bare = new String(sample(version, name), StandardCharsets.UTF_8)
                    .replace("<statusCode code=\"completed\"/>", "");
            String expected = page(bare.getBytes(StandardCharsets.UTF_8));
            assertFalse(expected.contains(WORDS), expected);
            for (String status : List.of("completed", "active", " Completed\u00a0", "ACTIVE"))
                assertEquals(
                        expected,
                        page(replaced(
                                bare.getBytes(StandardCharsets.UTF_8),
                                "(?s)(<act\\b[^>]*?negationInd=\"false\"[^>]*>)",
                                "$1<statusCode code=\"" + status + "\"/>")),
                        version + " " + name + " " + status);
        }
    }

    private static final String ORGANS_NAME = "Nõusolek loovutada surmajärgselt elundeid või kudesid siirdamiseks";

    private static String decision(String negation, String name, String content) {
        return "<entry><act classCode=\"ACT\" moodCode=\"EVN\" negationInd=\"" + negation + "\"><code code=\"9\""
                + (name.isEmpty() ? "" : " displayName=\"" + name + "\"") + "/>" + content + "</act></entry>";
    }

    /** Rule 9f: several decisions have a line each, with the name of each, in the order of the document. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void severalDecisionsHaveALineEach(String version) throws Exception {
        byte[] consent = sample(version, ORGANS);
        String heading = "Tervishoiuteenuse tahteavalduse otsus ";
        String own = ORGANS_NAME + ": nõusolek ";
        String entry = "(?s)(<entry\\b.*?</entry>)";
        String body = "Nõusolek surnukeha üleandmiseks õppe- ja teadustööks";
        // Also when they agree, and the text stands once.
        String page = page(replaced(consent, entry, "$1" + decision("false", body, "")));
        assertTrue(page.contains(heading + own + body + ": nõusolek "), page);
        assertEquals(1, count(page, "annan oma nõusoleku"), page);
        page = page(replaced(consent, entry, "$1" + decision("true", body, "")));
        assertTrue(page.contains(heading + own + body + ": keeldumine "), page);
        page = page(replaced(consent, entry, decision("true", body, "") + "$1"));
        assertTrue(page.contains(heading + body + ": keeldumine " + own), page);
        // Two acts of one entry that agree too.
        page = page(replaced(
                consent,
                entry,
                "$1" + decision("false", "A", "</act><act negationInd=\"false\"><code displayName=\"B\"/>")));
        assertTrue(page.contains(heading + own + "A: nõusolek B: nõusolek "), page);
        // One in doubt has the words on its own line, and the others stay.
        for (String doubt : List.of(
                decision("true", body, "<statusCode code=\"cancelled\"/>"),
                decision("false", body, "<statusCode code=\"obsolete\"/>"),
                decision("false", body, "<statusCode code=\"new\"/>"),
                decision("true", body, "<statusCode code=\"new\"/>"),
                decision("false", body, "<statusCode nullFlavor=\"UNK\"/>"),
                decision("true", body, "<statusCode nullFlavor=\"UNK\"/>"),
                decision("false", body, "").replace("EVN", "INT"),
                decision("false", body, "").replace("<act ", "<act nullFlavor=\"UNK\" "),
                decision("false", body, "").replace("negationInd=\"false\"", ""),
                decision("1", body, ""),
                decision("false", body, "</act><act negationInd=\"true\"><code displayName=\"" + body + "\"/>"),
                decision("false", body, "<effectiveTime><high value=\"2025\"/></effectiveTime>"))) {
            page = marked(replaced(consent, entry, "$1" + doubt), 1, version + doubt);
            assertTrue(page.contains(heading + own + body + ": " + WORDS), page);
            page = marked(replaced(consent, entry, doubt + "$1"), 1, version + doubt);
            assertTrue(page.contains(heading + body + ": " + WORDS + " " + own), page);
        }
        // Of a consent and a refusal under one name nobody can say which holds.
        page = marked(replaced(consent, entry, "$1" + decision("true", ORGANS_NAME, "")), 2, version);
        assertTrue(page.contains(heading + ORGANS_NAME + ": " + WORDS + " " + ORGANS_NAME + ": " + WORDS), page);
        // A cancelled refusal contradicts nothing.
        page = marked(
                replaced(consent, entry, "$1" + decision("true", ORGANS_NAME, "<statusCode code=\"cancelled\"/>")),
                1,
                version);
        assertTrue(page.contains(heading + own + ORGANS_NAME + ": " + WORDS), page);
    }

    /**
     * Every pair of decisions: a consent stands only for one that is clear, beside no refusal that may be about the same, a
     * stopped one included. A
     * refusal written as "1" is one too, and a name in other letters or with another kind of space is the same name.
     */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "9.0"})
    void noPairOfDecisionsSaysMoreThanItsRecord(String version) throws Exception {
        byte[] sample = sample(version, ORGANS);
        record One(String negation, String name, boolean valid) {
            boolean consent() {
                return negation.equals("false");
            }

            String same() {
                return squeezed(name).toLowerCase(java.util.Locale.ROOT);
            }

            boolean opposes(One other) {
                // A refusal that was stopped may still hold (product owner, 2026-12-23).
                return (valid || !consent())
                        && consent() != other.consent()
                        && (name.isEmpty() || other.name.isEmpty() || same().equals(other.same()));
            }

            String line(One other) {
                String said = !valid || negation.equals("1") || other.opposes(this)
                        ? WORDS
                        : consent() ? "nõusolek" : "keeldumine";
                return squeezed(name.isEmpty() ? "Otsus" : name) + ": " + said + " ";
            }

            String entry() {
                return decision(negation, name, valid ? "" : "<statusCode code=\"aborted\"/>");
            }
        }
        var ones = new ArrayList<One>();
        for (String negation : List.of("false", "true", "1"))
            for (String name : List.of("Asi x", "ASI\u00a0X", "Muu", ""))
                for (boolean valid : List.of(true, false)) ones.add(new One(negation, name, valid));
        for (One one : ones)
            for (One two : ones) {
                String page = page(replaced(sample, "(?s)<entry\\b.*</entry>", one.entry() + two.entry()));
                String lines = "Tervishoiuteenuse tahteavalduse otsus " + one.line(two) + two.line(one);
                assertTrue(page.contains(lines), one + " " + two + ": " + page);
            }
    }

    /** A refusal in each form that leaves open whether it still holds, by what is unclear in it. */
    private static java.util.Map<String, String> doubtful(String refusal) {
        String open = refusal.replaceAll("<statusCode[^>]*/>|(?s)<effectiveTime\\b.*?</effectiveTime>", "");
        var out = new java.util.LinkedHashMap<String, String>();
        for (String status : List.of("held", "suspended", "aborted", " Held\u00a0", "new", "kehtib"))
            out.put(status, open.replaceFirst("(</code>|<code [^>]*/>)", "$1<statusCode code=\"" + status + "\"/>"));
        for (String end : List.of("value=\"2025\"", "value=\"\"", "nullFlavor=\"UNK\"", "value=\"20251399\""))
            out.put(
                    end,
                    open.replaceFirst(
                            "(</code>|<code [^>]*/>)", "$1<effectiveTime><high " + end + "/></effectiveTime>"));
        out.put("unknown status", open.replaceFirst("(</code>|<code [^>]*/>)", "$1<statusCode nullFlavor=\"UNK\"/>"));
        out.put(
                "a status in words",
                open.replaceFirst("(</code>|<code [^>]*/>)", "$1<statusCode>cancelled</statusCode>"));
        out.put(
                "cancelled, and unknown",
                open.replaceFirst(
                        "(</code>|<code [^>]*/>)",
                        "$1<statusCode code=\"cancelled\"/><statusCode nullFlavor=\"UNK\"/>"));
        out.put("nullFlavor", open.replaceFirst("negationInd=", "nullFlavor=\"UNK\" negationInd="));
        out.put("mood", open.replaceFirst("moodCode=\"EVN\"", "moodCode=\"RQO\""));
        out.put("mark", open.replaceFirst("negationInd=\"true\"", "negationInd=\"jah\""));
        out.put("no mark", open.replaceFirst(" negationInd=\"true\"", ""));
        out.put(
                "statuses that do not agree",
                open.replaceFirst(
                        "(</code>|<code [^>]*/>)", "$1<statusCode code=\"cancelled\"/><statusCode code=\"active\"/>"));
        // What is cancelled below it does not withdraw the refusal itself.
        out.put(
                "cancelled below",
                open.replaceFirst(
                        "</act>",
                        "<entryRelationship><observation><statusCode code=\"cancelled\"/></observation></entryRelationship></act>"));
        out.values().forEach(one -> assertFalse(one.equals(open), one));
        return out;
    }

    private static List<String> withdrawn(String refusal) {
        return java.util.stream.Stream.of("cancelled", "nullified", "obsolete", "\u00a0Obsolete")
                .map(status -> refusal.replaceAll("<statusCode[^>]*/>", "")
                        .replaceFirst("(</code>|<code [^>]*/>)", "$1<statusCode code=\"" + status + "\"/>"))
                .toList();
    }

    /**
     * Beside a refusal that is paused, or that nobody can read, a consent for the same has the words too; beside one that was
     * cancelled or replaced it stands (product owner, 2026-12-23).
     */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void aConsentGivesWayToARefusalInDoubt(String version) throws Exception {
        var samples = new ArrayList<>(List.of(ORGANS));
        if (before(version, "7.0")) samples.add(SHARING + "valisriigis-4.0");
        if (!before(version, "7.0")) samples.add(SHARING + "valisriigis_jah-7.0");
        if (!before(version, "6.1")) samples.add(SHARING + "KM_jah-7.0");
        for (String name : samples) {
            // The text of the cross-border sample repeats the countries and dates, and stays as it is.
            String xml = new String(sample(version, name), StandardCharsets.UTF_8);
            if (name.endsWith("valisriigis-4.0")) xml = xml.replaceAll("(?s)<list>.*</list>", "");
            var entry = java.util.regex.Pattern.compile(
                            "(?s)<entry\\b(?:(?!</entry>).)*?negationInd=\"false\".*?</entry>")
                    .matcher(xml);
            assertTrue(entry.find(), name);
            String consent = entry.group(), refusal = consent.replace("negationInd=\"false\"", "negationInd=\"true\"");
            for (var other : doubtful(refusal).entrySet())
                for (String both : List.of(consent + other.getValue(), other.getValue() + consent)) {
                    String page = squeezed(strict(xml.replace(consent, both).getBytes(StandardCharsets.UTF_8))
                            .body()
                            .text());
                    String what = version + " " + name + " " + other.getKey() + ": " + page;
                    // Without a mark the page has a line for each entry, and the text stays (product owner,
                    // 2026-12-23).
                    if (textOnly(name) && other.getKey().equals("no mark")) {
                        boolean defence = name.contains("_KM_");
                        String at = defence ? "70007647 " : "";
                        assertTrue(page.contains(at + WORDS + " " + at + WORDS + " "), what);
                        assertEquals(defence ? 2 : 0, count(page, defence ? at : "Riik: "), what);
                        if (defence) assertTrue(page.contains(WORDS + " 70008641 70004502 "), what);
                    } else if (textOnly(name)) assertTrue(page.endsWith(WORDS), what);
                    else {
                        String line = (name.equals(ORGANS) ? ORGANS_NAME + ": " : "Riik: Austria ") + WORDS;
                        assertEquals(2, count(page, line), what);
                        assertFalse(page.contains("Riik: Austria Kehtivuse"), what);
                    }
                }
            for (String other : withdrawn(refusal)) {
                String page =
                        squeezed(strict(xml.replace(consent, consent + other).getBytes(StandardCharsets.UTF_8))
                                .body()
                                .text());
                String what = version + " " + name + ": " + page;
                // These pages have no line for a decision, so any refusal withholds the whole.
                if (textOnly(name)) assertTrue(page.endsWith(WORDS), what);
                else if (name.equals(ORGANS))
                    assertTrue(page.contains(ORGANS_NAME + ": nõusolek " + ORGANS_NAME + ": " + WORDS), what);
                else {
                    assertEquals(1, count(page, "Riik: Austria " + WORDS), what);
                    assertEquals(1, count(page, "Riik: Austria Kehtivuse algus:"), what);
                }
            }
        }
    }

    private static boolean textOnly(String name) {
        return name.endsWith("jah-7.0") && !name.equals(ORGANS);
    }

    /** A refusal that has no line of its own still contradicts a consent under its name, wherever it stands. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "6.1", "7.0", "9.0"})
    void aConsentGivesWayToARefusalAnywhere(String version) throws Exception {
        String refusal = decision("true", "Asi", ""), act = refusal.replaceAll("</?entry>", "");
        String deeper = "<entryRelationship typeCode=\"COMP\">" + act + "</entryRelationship>";
        for (String other : List.of(
                decision("true", "Asi", "</act>" + act.replace("true", "false").replace("</act>", "")),
                decision("false", "Muu", deeper),
                refusal.replace("<act ", "<observation ").replace("</act>", "</observation>"),
                "</section></component><component><section>" + refusal,
                "<component><section>" + refusal + "</section></component>")) {
            for (String name : List.of("Asi", "Teine")) {
                String own = decision("false", name, "");
                byte[] cda = replaced(sample(version, ORGANS), "(?s)<entry\\b.*</entry>", own + other);
                String page = page(cda);
                // One of another name keeps its line.
                String line = name.equals("Asi") ? "Asi: " + WORDS + " " : "Teine: nõusolek ";
                assertTrue(page.contains("Tervishoiuteenuse tahteavalduse otsus " + line), other + ": " + page);
                assertFalse(page.contains("Asi: nõusolek"), page);
            }
        }
    }

    /** An act that records no decision and is in doubt has the words; without a doubt nothing is recorded (BT-79). */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "6.1", "7.0", "9.0"})
    void anActInDoubtWithoutADecisionIsNotUnrecorded(String version) throws Exception {
        byte[] none = all(sample(version, ORGANS), " negationInd=\"false\"", "");
        assertTrue(page(none).contains("Otsus: [ei ole märgitud]"), page(none));
        for (byte[] cda : List.of(
                replaced(none, "<act ", "<act nullFlavor=\"NI\" "),
                replaced(none, "</act>", "<statusCode code=\"cancelled\"/></act>")))
            assertTrue(marked(cda, 1, version).contains("Otsus: " + WORDS), version);
        // Any negationInd on any statement is a record that nobody can read, so it is not "not recorded".
        for (String odd : List.of("yes", "", " TRUE", "0"))
            assertTrue(
                    marked(all(sample(version, ORGANS), "negationInd=\"false\"", "negationInd=\"" + odd + "\""), 1, odd)
                            .contains("Otsus: " + WORDS),
                    version + odd);
        for (String entry : List.of(
                "<entry><observation negationInd=\"true\"><code displayName=\"Asi\"/></observation></entry>",
                "<entry><act><code/><entryRelationship><observation negationInd=\"true\"/></entryRelationship></act></entry>"))
            assertTrue(
                    marked(replaced(none, "(?s)<entry\\b.*</entry>", entry), 1, version)
                            .contains("Otsus: " + WORDS),
                    version + entry);
        // An act that says it has none leaves that of the document.
        for (String open : List.of("NA", "NI", "PINF")) {
            byte[] cda = all(
                    ending(
                            written(
                                    sample(version, ORGANS),
                                    "><low value=\"20250601\"/><high value=\"20270401\"/></effectiveTime>"),
                            "false",
                            "X"),
                    "<high value=\"X\"/>",
                    "<high nullFlavor=\"" + open + "\"/>");
            assertTrue(page(cda).contains("Otsus: nõusolek (kehtiv kuni 01.04.2027)"), page(cda));
            byte[] endless = all(cda, "<high value=\"20270401\"/>", "");
            assertTrue(
                    page(endless).contains("Otsus: nõusolek ") && !page(endless).contains("nõusolek ("), page(endless));
        }
    }

    /** A declaration that the page draws from its text alone has no line with the decision, so its end has one (BT-92). */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "8.2", "9.0"})
    void theEndOfAConsentWithoutADecisionLineStandsUnderTheTitle(String version) throws Exception {
        var wills = new ArrayList<>(List.of(SHARING + "KM_jah-7.0"));
        if (!before(version, "7.0")) wills.add(SHARING + "valisriigis_jah-7.0");
        for (String name : wills) {
            byte[] cda = written(sample(version, name), "value=\"20260301120000\"/>");
            String title = Jsoup.parse(new String(cda, StandardCharsets.UTF_8), "", org.jsoup.parser.Parser.xmlParser())
                    .select("structuredBody section > title")
                    .text();
            assertFalse(page(cda).matches(".*[Kk]eht(is|iv) kuni.*"), page(cda));
            for (var end : List.of(
                    List.of("20250401", "Kehtis kuni: 01.04.2025"),
                    List.of("20260301", "Kehtiv kuni: 01.03.2026"),
                    List.of("20270401", "Kehtiv kuni: 01.04.2027"))) {
                byte[] ended = ending(cda, "false", end.get(0));
                assertEquals(1, count(page(ended), title + " " + end.get(1) + " "), page(ended));
                assertEquals(1, count(page(ended), end.get(1)), page(ended));
                assertWholeText(ended, version + name);
                // Also when the page leaves a part of the text out, and the module draws all of it.
                byte[] whole = replaced(ended, "</text>", "<paragraph>lisatingimus</paragraph></text>");
                assertTrue(page(whole).contains(title + " " + end.get(1) + " "), page(whole));
                assertTrue(page(whole).contains("lisatingimus"), page(whole));
            }
            // The end of the document is not that of the decision here.
            byte[] document = written(cda, "><low value=\"20260301\"/><high value=\"20270401\"/></effectiveTime>");
            assertFalse(page(document).contains("01.04.2027"), page(document));
            // In a refusal the words stand alone, without a date.
            byte[] refused = all(ending(cda, "false", "20250401"), " negationInd=\"false\"", " negationInd=\"true\"");
            assertFalse(page(refused).contains("01.04.2025"), page(refused));
            // Different ends: each with its country, or the words.
            boolean abroad = name.contains("valisriigis");
            String act =
                    "<entry><act classCode=\"CONS\" moodCode=\"EVN\" negationInd=\"false\"><code code=\"64292-6\"/>%s"
                            + "<participant typeCode=\"PRCP\"><participantRole><code code=\"X\"%s/></participantRole></participant></act></entry>";
            String until = "<effectiveTime><high value=\"20250401\"/></effectiveTime>";
            String france = act.formatted(until, " displayName=\"Prantsusmaa\"");
            String page = page(
                    replaced(cda, "(?s)<entry\\b.*</entry>", france + act.formatted("", " displayName=\"Soome\"")));
            String label = abroad ? "Riik: " : "";
            assertTrue(
                    page.contains(title + " " + label + "Prantsusmaa (kehtis kuni 01.04.2025) " + label + "Soome "),
                    page);
            page = page(replaced(cda, "(?s)<entry\\b.*</entry>", france + france.replace("Prantsusmaa", "Soome")));
            assertTrue(page.contains(title + " Kehtis kuni: 01.04.2025 "), page);
            page = marked(
                    replaced(cda, "(?s)<entry\\b.*</entry>", act.formatted(until, "") + act.formatted("", "")),
                    2,
                    version);
            // The list does not have the code X, which a line under the title says of each.
            assertEquals(abroad ? 2 : 0, count(page, "Riik: X [Kood puudub] "), page);
            page = page.replace("Riik: X [Kood puudub] ", "");
            assertTrue(page.contains(title + " " + label + WORDS + " " + label + WORDS), page);
            // Beside one in doubt, a consent that has ended says so.
            page = page(replaced(
                    cda,
                    "(?s)<entry\\b.*</entry>",
                    france + act.formatted("<statusCode code=\"cancelled\"/>", " displayName=\"Soome\"")));
            assertTrue(page.contains(label + "Prantsusmaa (kehtis kuni 01.04.2025) "), page);
            assertEquals(1, count(page, "01.04.2025"), page);
            // One without an end, too; and without a country nobody can say which of the two holds.
            String cancelled = act.formatted("<statusCode code=\"cancelled\"/>", " displayName=\"Soome\"");
            page = marked(
                    replaced(cda, "(?s)<entry\\b.*</entry>", cancelled + act.formatted("", " displayName=\"Eesti\"")),
                    1,
                    version);
            assertTrue(page.contains(title + " " + label + "Soome " + WORDS + " " + label + "Eesti "), page);
            page = marked(replaced(cda, "(?s)<entry\\b.*</entry>", cancelled + act.formatted(until, "")), 2, version);
            assertFalse(page.contains("01.04.2025"), page);
        }
    }

    /** The published samples give the institutions their registry numbers alone, so a number stands for a missing name. */
    @ParameterizedTest
    @ValueSource(strings = {"6.1", "7.0", "8.0", "8.2", "9.0"})
    void anInstitutionWithoutANameHasItsNumber(String version) throws Exception {
        byte[] sample = written(sample(version, SHARING + "KM_jah-7.0"), "value=\"20260301120000\"/>");
        assertFalse(page(sample).contains("70007647"), "with nothing in doubt no line is needed");
        String completed = "<statusCode code=\"completed\"/>";
        byte[] first = replaced(sample, completed, "<statusCode code=\"cancelled\"/>");
        String title = "Terviseandmete avamise otsus ";
        String page = marked(first, 1, version);
        // The text can still name it, so the page says that this is how the document has it.
        assertTrue(page.contains(title + "70007647 " + WORDS + " 70008641 70004502 " + AS_WRITTEN + " Nõusolek"), page);
        assertWholeText(first, version);
        // Two in doubt, one with a name.
        byte[] two = replaced(
                all(sample, completed, "<statusCode code=\"cancelled\"/>"),
                "<statusCode code=\"cancelled\"/>",
                completed);
        two = replaced(two, "(<id [^>]*extension=\"70008641\"/>)", "$1<code code=\"x\" displayName=\"Asutus\"/>");
        page = marked(two, 2, version);
        assertTrue(
                page.contains(
                        title + "Asutus " + WORDS + " 70004502 " + WORDS + " 70007647 " + AS_WRITTEN + " Nõusolek"),
                page);
    }

    /** Only an institution has a registry number: that of a cross-border declaration would read as a country. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void aNumberNeverStandsForACountry(String version) throws Exception {
        String act = "<entry><act classCode=\"CONS\" moodCode=\"EVN\" negationInd=\"false\"><code code=\"64292-6\"/>%s"
                + "<participant typeCode=\"PRCP\"><participantRole><id root=\"1.2.3\" extension=\"70007647\"/>"
                + "<code code=\"X\"%s/></participantRole></participant></act></entry>";
        String cancelled = "<statusCode code=\"cancelled\"/>";
        byte[] cda = sample(version, SHARING + (before(version, "7.0") ? "valisriigis-4.0" : "valisriigis_jah-7.0"));
        String page = marked(
                replaced(
                        cda,
                        "(?s)<entry\\b.*</entry>",
                        act.formatted(cancelled, "")
                                + act.formatted(cancelled, " displayName=\"Soome\"")
                                + act.formatted("", " displayName=\"Eesti\"")),
                2,
                version);
        assertFalse(page.contains("70007647"), page);
        assertTrue(page.contains("Riik: Soome " + WORDS), page);
    }

    /** Up to 6.1 a decision written in another way has the words beside its country, and the text stays (rule 9d). */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1"})
    void anUnreadableDecisionKeepsItsCountryAndTheText(String version) throws Exception {
        byte[] sample = sample(version, SHARING + "valisriigis-4.0");
        for (String odd : List.of("", "vahel", "1", "0", "TRUE")) {
            byte[] cda = all(sample, "negationInd=\"false\"", "negationInd=\"" + odd + "\"");
            String page = marked(cda, 3, version + odd), title = "isikuandmete töötlemiseks välisriigis ";
            assertTrue(
                    page.contains(title + "Riik: Austria " + WORDS + " Riik: Prantsusmaa " + WORDS + " Riik: Itaalia "
                            + WORDS + " " + AS_WRITTEN + " Annan nõusoleku"),
                    page);
            assertFalse(page.contains("Otsus:"), page);
            assertWholeText(cda, version + odd);
        }
    }

    /** The words of a decision and of its end are in the language of the document, also of a cross-border one. */
    @ParameterizedTest
    @CsvSource({
        "RUS,согласие,отказ,срок действия истёк,срок действия до",
        "ENG,consent,refusal,was valid until,valid until"
    })
    void theDecisionIsInTheLanguageOfTheDocument(
            String language, String consent, String refusal, String held, String holds) throws Exception {
        for (String version : List.of("4.0", "6.1", "7.0", "9.0")) {
            var wills = new ArrayList<>(List.of(ORGANS));
            if (before(version, "7.0")) wills.add(SHARING + "valisriigis-4.0");
            for (String name : wills) {
                byte[] cda = replaced(
                        written(sample(version, name), "value=\"20250601120000\"/>"),
                        "languageCode code=\"[^\"]*\"",
                        "languageCode code=\"" + language + "\"");
                assertTrue(page(cda).contains("Otsus: " + consent + " "), version + page(cda));
                assertTrue(
                        page(ending(cda, "false", "20250401"))
                                .contains("Otsus: " + consent + " (" + held + " 01.04.2025)"),
                        version);
                assertTrue(
                        page(ending(cda, "false", "20260401"))
                                .contains("Otsus: " + consent + " (" + holds + " 01.04.2026)"),
                        version);
                if (name.equals(ORGANS))
                    assertTrue(
                            page(all(cda, " negationInd=\"false\"", " negationInd=\"true\""))
                                    .contains("Otsus: " + refusal + " "),
                            version);
            }
        }
    }

    /** From 7.0 on too, a decision that is not clear has its country beside the words. */
    @ParameterizedTest
    @ValueSource(strings = {"7.0", "8.0", "8.2", "9.0"})
    void aDecisionThatIsNotClearNamesItsCountry(String version) throws Exception {
        // The sample names no country itself.
        byte[] consent = replaced(
                sample(version, SHARING + "valisriigis_jah-7.0"),
                "(?s)(<act [^>]*?) negationInd=\"false\"([^>]*>.*?)</act>",
                "$1$2<participant typeCode=\"PRCP\"><participantRole classCode=\"SDLOC\"><code code=\"FI\""
                        + " displayName=\"Soome\"/></participantRole></participant></act>");
        // Beside an entry with a decision: without any, the page says that none is recorded.
        String second = "</entry><entry><act classCode=\"CONS\" moodCode=\"EVN\" negationInd=\"false\">"
                + "<code code=\"64292-6\"/></act></entry>";
        String page = marked(replaced(consent, "(?s)</entry>", second), 2, version);
        // The valid one names no country, so nobody can say which of the two holds (rule 9j).
        assertTrue(page.contains("Riik: Soome " + WORDS + " " + WORDS), page);
        // A consent for the same country has the words too, and one for another country stands.
        for (String[] other : new String[][] {{"FI", "Soome", WORDS + " Tekst"}, {"SE", "Rootsi", "Tekst"}}) {
            String at = second.replace(
                    "</act>",
                    "<participant typeCode=\"PRCP\"><participantRole classCode=\"SDLOC\"><code code=\"" + other[0]
                            + "\" displayName=\"" + other[1] + "\"/></participantRole></participant></act>");
            page = squeezed(strict(replaced(consent, "(?s)</entry>", at)).body().text());
            assertTrue(page.contains("Riik: Soome " + WORDS + " Riik: " + other[1] + " " + other[2]), page);
        }
    }

    /** Up to 6.1 the published page of a cross-border refusal has its whole text, which can read as a consent. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1"})
    void theDecisionOfACrossBorderDeclarationStandsUnderItsTitle(String version) throws Exception {
        String heading = "Tahteavaldus isikuandmete töötlemiseks välisriigis Otsus: ";
        byte[] consent = sample(version, SHARING + "valisriigis-4.0");
        byte[] refusal = sample(version, SHARING + "valisriigis_tyhistamine-4.0");
        assertEquals(1, count(squeezed(strict(consent).body().text()), heading + "nõusolek "), version);
        assertEquals(1, count(squeezed(strict(refusal).body().text()), heading + "keeldumine "), version);
        String page = squeezed(strict(replaced(
                        refusal,
                        "(?s)<paragraph>.*?</paragraph>",
                        "<paragraph><content>Annan nõusoleku</content></paragraph>"))
                .body()
                .text());
        assertTrue(page.contains(heading + "keeldumine Annan nõusoleku"), page);
        // The whole text in place of the page has the line of a consent too.
        page = squeezed(strict(replaced(consent, "</text>", "lisatingimus</text>"))
                .body()
                .text());
        assertEquals(1, count(page, heading + "nõusolek "), page);
        // Countries that are decided differently have none, also when the text names none of them.
        byte[] mixed = nth(consent, 1, "(<act [^>]*?negationInd=)\"false\"", "$1\"true\"");
        for (byte[] cda : List.of(
                mixed,
                replaced(
                        mixed,
                        "(?s)<text\\b.*?</text>",
                        "<text><paragraph><content>Annan nõusoleku</content></paragraph></text>"))) {
            String shown = marked(cda, 1, version);
            assertFalse(shown.contains("Otsus: "), shown);
            assertTrue(shown.contains("Riik: Prantsusmaa " + WORDS) || shown.contains("Riik: Austria " + WORDS), shown);
        }
    }

    /** An act that is in doubt has its country once, beside the words, and no dates like a consent. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1"})
    void aConsentThatIsInDoubtIsNotListedAsOne(String version) throws Exception {
        byte[] consent = replaced(
                sample(version, SHARING + "valisriigis-4.0"),
                "(?s)<text\\b.*?</text>",
                "<text><paragraph><content>Tekst</content></paragraph></text>");
        // An entry that is in doubt anyway, so that the page lists the valid ones itself.
        byte[] three = replaced(consent, "(?s)</entry>(?!.*</entry>)", "</entry><entry nullFlavor=\"UNK\"/>");
        String page = marked(three, 1, version);
        assertEquals(1, count(page, "Prantsusmaa"), page);
        int starts = count(page, "Kehtivuse algus: ");
        assertTrue(starts > 1, page);
        for (String to : List.of(
                "$1<statusCode code=\"cancelled\"/>",
                "<act moodCode=\"INT\" negationInd=\"false\">",
                "<act nullFlavor=\"UNK\" negationInd=\"false\">")) {
            byte[] bare = new String(three, StandardCharsets.UTF_8)
                    .replace("<statusCode code=\"completed\"/>", "")
                    .getBytes(StandardCharsets.UTF_8);
            page = marked(nth(bare, 2, "(<act\\b[^>]*?negationInd=\"false\"[^>]*>)", to), 2, version + to);
            assertEquals(1, count(page, "Prantsusmaa"), page);
            assertTrue(page.contains("Riik: Prantsusmaa " + WORDS), page);
            assertEquals(starts - 1, count(page, "Kehtivuse algus: "), page);
        }
        // Two acts on one country in one entry name it once.
        String twice = new String(three, StandardCharsets.UTF_8);
        int from = twice.indexOf("<act", twice.indexOf("<entry", twice.indexOf("<entry") + 1));
        int to = twice.indexOf("</act>", from) + "</act>".length();
        twice = twice.substring(0, to) + twice.substring(from, to) + twice.substring(to);
        page = marked(twice.getBytes(StandardCharsets.UTF_8), 2, version);
        assertTrue(page.contains("Riik: Prantsusmaa " + WORDS), page);
        assertEquals(1, count(page, "Prantsusmaa"), page);
    }

    /** The day of the document is that of its own time; the page may be read on any day. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void theEndOfADecisionStandsBesideIt(String version) throws Exception {
        var wills = new java.util.LinkedHashMap<String, String>();
        wills.put(ORGANS, "Otsus: nõusolek");
        wills.put(WILL + "keha_yleandmine_oppetooks_EI-7.0", "Otsus: keeldumine");
        if (before(version, "7.0")) {
            wills.put(SHARING + "valisriigis-4.0", "Otsus: nõusolek");
            wills.put(SHARING + "valisriigis_tyhistamine-4.0", "Otsus: keeldumine");
        }
        for (var will : wills.entrySet()) {
            byte[] cda = written(sample(version, will.getKey()), "value=\"20250601120000\"/>");
            // Where the table of the text says another thing than the act, the text of a refusal does not stand at all.
            if (will.getKey().contains("tyhistamine"))
                cda = replaced(
                        cda, "(?s)<text\\b.*?</text>", "<text><paragraph><content>Tekst</content></paragraph></text>");
            String line = will.getValue();
            String negation = line.endsWith("nõusolek") ? "false" : "true";
            assertEquals(1, count(page(cda), line + " "), version);
            assertFalse(page(cda).contains(line + " ("), version);
            for (var end : List.of(
                    List.of("20250401", " (kehtis kuni 01.04.2025)"),
                    List.of("20250531235959", " (kehtis kuni 31.05.2025 23:59:59)"),
                    List.of("20250601", " (kehtiv kuni 01.06.2025)"),
                    List.of("20300101", " (kehtiv kuni 01.01.2030)"))) {
                String shown = page(ending(cda, negation, end.get(0)));
                assertEquals(1, count(shown, line + end.get(1)), version + " " + will.getKey() + ": " + shown);
                assertEquals(1, count(shown, "Otsus: "), shown);
            }
        }
        // The published declaration on blood has its end at the document, beside the day it was written.
        String blood = WILL + "vere_ylekandmine_JAH_kehtuvusajaga-7.0";
        assertTrue(page(sample(version, blood)).contains("Otsus: nõusolek (kehtiv kuni 30.08.2025)"), version);
        String period = "><low value=\"20250601\"/><high value=\"%s\"/></effectiveTime>";
        for (var end : List.of(
                List.of("20250401", "Otsus: nõusolek (kehtis kuni 01.04.2025)"),
                List.of("20300101", "Otsus: nõusolek (kehtiv kuni 01.01.2030)"),
                List.of("2030", WORDS)))
            assertTrue(
                    page(written(sample(version, blood), period.formatted(end.get(0))))
                            .contains(end.get(1)),
                    version);
        // The end of the act itself goes before it.
        assertTrue(
                page(ending(written(sample(version, blood), period.formatted("20300101")), "false", "20250401"))
                        .contains("Otsus: nõusolek (kehtis kuni 01.04.2025)"),
                version);
        // Each decision has its own end.
        byte[] first = written(ending(sample(version, ORGANS), "false", "20050401"), "value=\"20250601120000\"/>");
        byte[] second = replaced(
                first,
                "(?s)(<entry\\b.*?</entry>)",
                "$1"
                        + decision("false", "Teine asi", "<effectiveTime><high value=\"20300101\"/></effectiveTime>")
                        + decision("false", "Kolmas asi", ""));
        assertTrue(
                page(second)
                        .contains(ORGANS_NAME + ": nõusolek (kehtis kuni 01.04.2005) Teine asi: nõusolek (kehtiv kuni"
                                + " 01.01.2030) Kolmas asi: nõusolek Nõusolek rakkude"),
                page(second));
        // An end with an hour has one of the clock, also without its minutes.
        for (String hour : List.of("2025040123", "2025040199", "202504012361"))
            assertEquals(
                    hour.endsWith("23"),
                    page(ending(first, "false", hour)).contains("Otsus: nõusolek (kehtis kuni 01.04.2025"),
                    hour);
    }

    /** Countries whose decisions end on different days have each end beside the country, and none beside the decision. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1"})
    void everyCountryHasItsOwnEnd(String version) throws Exception {
        String high = "<high value=\"%s\"/>";
        byte[] sample = replaced(
                sample(version, SHARING + "valisriigis-4.0"),
                "(?s)<text\\b.*?</text>",
                "<text><paragraph><content>Tekst</content></paragraph></text>");
        byte[] consent = written(ending(sample, "false", "20300101"), "value=\"20250601120000\"/>");
        consent = nth(consent, 2, high.formatted("20300101"), high.formatted("20250401"));
        // The published page has the end of a consent beside its country.
        String page = page(consent);
        assertTrue(page.contains("Otsus: nõusolek ") && !page.contains("Otsus: nõusolek ("), page);
        assertTrue(page.matches(".*Riik: Prantsusmaa Kehtivuse algus: [0-9.]+ Kehtiv kuni: 01\\.04\\.2025 .*"), page);
        assertEquals(1, count(page, "Prantsusmaa"), page);
        assertEquals(1, count(page, "01.04.2025"), page);
        assertTrue(page.contains("Kehtiv kuni: 01.01.2030"), page);
        // The page says nothing of the end of a cross-border document itself, so it is not that of the decision.
        byte[] document = written(consent, "><low value=\"20250601\"/><high value=\"20310101\"/></effectiveTime>");
        page = page(nth(document, 1, high.formatted("20250401"), ""));
        assertFalse(page.contains("01.01.2031"), page);
        page = page(all(document, "<high value=\"20(300101|250401)\"/>", ""));
        assertTrue(page.contains("Otsus: nõusolek ") && !page.contains("Otsus: nõusolek ("), page);
        // The page of a refusal does not name its country.
        byte[] refusal = all(consent, " negationInd=\"false\"", " negationInd=\"true\"");
        page = page(refusal);
        assertTrue(page.contains("Otsus: keeldumine Riik: "), page);
        assertEquals(1, count(page, "Riik: Prantsusmaa (kehtis kuni 01.04.2025)"), page);
        assertEquals(1, count(page, "Riik: Austria (kehtiv kuni 01.01.2030)"), page);
        // One that still holds, without an end, is named too.
        page = page(nth(refusal, 1, high.formatted("20250401"), ""));
        assertTrue(page.matches(".*Riik: Prantsusmaa (Riik|Kehtivuse|Tekst).*"), page);
        assertEquals(1, count(page, "Riik: Austria (kehtiv kuni 01.01.2030)"), page);
        // Without a country nobody can say whose end it is.
        page = marked(all(refusal, "(?s)<participant\\b.*?</participant>", ""), 3, version);
        assertEquals(3, count(page, "Riik: " + WORDS), page);
        assertFalse(page.contains("(keht"), page);
    }

    private static String page(byte[] cda) {
        return squeezed(strict(cda).body().text());
    }

    /** The document with this in its own time. */
    private static byte[] written(byte[] cda, String time) {
        String xml = new String(cda, StandardCharsets.UTF_8);
        int start = xml.indexOf("<effectiveTime");
        int own = xml.indexOf('>', start);
        int end = xml.charAt(own - 1) == '/' ? own + 1 : xml.indexOf("</effectiveTime>") + "</effectiveTime>".length();
        return (xml.substring(0, start) + "<effectiveTime " + time + xml.substring(end))
                .getBytes(StandardCharsets.UTF_8);
    }

    /** The document whose acts with this decision all end at this time. */
    private static byte[] ending(byte[] cda, String negation, String end) {
        String bare = new String(cda, StandardCharsets.UTF_8);
        String acts = java.util.regex.Pattern.compile(
                        "(?s)<act\\b[^>]*?negationInd=\"" + negation + "\"[^>]*>.*?</act>")
                .matcher(bare)
                .replaceAll(found -> {
                    String act = found.group().replaceAll("<high\\b[^>]*/>", "");
                    String high = "<high value=\"" + end + "\"/></effectiveTime>";
                    act = act.contains("</effectiveTime>")
                            ? act.replaceFirst("</effectiveTime>", high)
                            : act.replaceFirst("</act>", "<effectiveTime>" + high + "</act>");
                    return java.util.regex.Matcher.quoteReplacement(act);
                });
        assertFalse(acts.equals(bare), negation);
        return acts.getBytes(StandardCharsets.UTF_8);
    }

    /** One country can have several names and codes in a document, as on the main page. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1"})
    void aRefusalIsForItsCountryUnderAnyNameOrCode(String version) throws Exception {
        String xml = new String(
                replaced(
                        sample(version, SHARING + "valisriigis-4.0"),
                        "(?s)<list>.*</list>",
                        "<list><item><content>Luban</content></item></list>"),
                StandardCharsets.UTF_8);
        var entry = java.util.regex.Pattern.compile("(?s)<entry\\b(?:(?!</entry>).)*Austria.*?</entry>")
                .matcher(xml);
        assertTrue(entry.find());
        String consent = entry.group().replaceAll("<statusCode\\b[^>]*/>", "");
        assertTrue(consent.contains("negationInd=\"false\"") && consent.contains("<effectiveTime"), consent);
        StrictMainTest.refusedCountries(
                version,
                entries -> {
                    String all = xml.replaceAll(
                            "(?s)<entry\\b.*</entry>", java.util.regex.Matcher.quoteReplacement(entries));
                    try {
                        return page(all.getBytes(StandardCharsets.UTF_8));
                    } catch (Exception e) {
                        throw new IllegalStateException(e);
                    }
                },
                (decision, code) -> consent.replaceFirst(
                                "(?s)(<participantRole\\b[^>]*>.*?)<code\\b[^>]*displayName=\"Austria\"[^>]*/>",
                                "$1" + code)
                        .replaceFirst("<effectiveTime\\b", StrictMainTest.statusOf(decision) + "<effectiveTime")
                        .replace(
                                "negationInd=\"false\"",
                                List.of("no", "gone").contains(decision)
                                        ? "negationInd=\"true\""
                                        : "negationInd=\"false\""));
    }

    /** A country named only in words that no consent has: nobody can tell which consent the refusal means (rule 30). */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1"})
    void aRefusalForACountryThatNoConsentNamesLeavesNoConsent(String version) throws Exception {
        String xml = new String(
                replaced(
                        sample(version, SHARING + "valisriigis-4.0"),
                        "(?s)<list>.*</list>",
                        "<list><item><content>Luban</content></item></list>"),
                StandardCharsets.UTF_8);
        var entry = java.util.regex.Pattern.compile("(?s)<entry\\b(?:(?!</entry>).)*Austria.*?</entry>")
                .matcher(xml);
        assertTrue(entry.find());
        String consent = entry.group();
        String refusal = consent.replace("negationInd=\"false\"", "negationInd=\"true\"");
        java.util.function.BiFunction<String, String, String> party = (text, code) -> text.replaceFirst(
                "(?s)(<participantRole\\b[^>]*>.*?)<code\\b[^>]*displayName=\"Austria\"[^>]*/>", "$1" + code);
        String gallia = party.apply(refusal, "<code displayName=\"Gallia\"/>");
        assertTrue(gallia.contains("\"Gallia\"") && !gallia.contains("Austria"), gallia);
        for (String other : List.of(
                gallia,
                party.apply(refusal, "<code code=\"\" displayName=\"Gallia\"/>"),
                gallia.replace("negationInd=", "nullFlavor=\"UNK\" negationInd="),
                gallia.replace("negationInd=\"true\"", "negationInd=\"1\"")))
            for (String both : List.of(consent + other, other + consent)) {
                String page = page(xml.replace(consent, both).getBytes(StandardCharsets.UTF_8));
                for (String country : List.of("Austria", "Prantsusmaa", "Itaalia"))
                    assertTrue(
                            page.matches("(?s).*Riik: " + country + " \\([A-Z]+\\), (?:alates )?\\d[^\\[]+\\Q" + WORDS
                                    + "\\E.*"),
                            country + page);
                assertTrue(
                        page.matches("(?s).*Riik: Gallia, (?:alates )?\\d[^\\[]+\\[Kood puudub] \\Q" + WORDS + "\\E.*"),
                        page);
                assertEquals(0, count(page, "Kehtivuse algus:"), page);
            }
        // A code, or a name that a consent has, says which one it is. Whoever withdrew the refusal has none.
        for (String other : List.of(
                party.apply(refusal, "<code code=\"DE\" displayName=\"Germany\"/>"),
                party.apply(refusal, "<code displayName=\"austria \"/>"),
                withdrawn(gallia).getFirst(),
                party.apply(consent, "<code displayName=\"Gallia\"/>"))) {
            String page = page(xml.replace(consent, consent + other).getBytes(StandardCharsets.UTF_8));
            for (String country : List.of("Prantsusmaa", "Itaalia"))
                assertEquals(1, count(page, "Riik: " + country + " Kehtivuse algus:"), other + page);
        }
    }

    /** The dates of a withheld consent stand on its line, as on the main page. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1"})
    void theDatesOfAWithheldConsentStandOnItsLine(String version) throws Exception {
        String xml = new String(sample(version, SHARING + "valisriigis-4.0"), StandardCharsets.UTF_8);
        var entry = java.util.regex.Pattern.compile("(?s)<entry\\b(?:(?!</entry>).)*Austria.*?</entry>")
                .matcher(xml);
        assertTrue(entry.find());
        String consent = entry.group();
        String refusal = consent.replace("negationInd=\"false\"", "negationInd=\"true\"")
                .replaceFirst("<code\\b[^>]*displayName=\"Austria\"[^>]*/>", "<code displayName=\"Gallia\"/>");
        String low = "<low value=\"20110322\"/>", high = "<high value=\"20250401\"/>";
        for (String[] one : new String[][] {
            {low + high, ", 22.03.2011 – 01.04.2025 "}, {low, ", alates 22.03.2011 "}, {high, ", kuni 01.04.2025 "}
        }) {
            String dated = consent.replaceFirst(
                    "(?s)<effectiveTime\\b.*?</effectiveTime>", "<effectiveTime>" + one[0] + "</effectiveTime>");
            String page = page(xml.replace(consent, dated + refusal).getBytes(StandardCharsets.UTF_8));
            assertTrue(page.contains("Riik: Austria (AT)" + one[1] + WORDS), one[0] + page);
        }
    }

    /** Which consents a refusal leaves by the code system of its country, and by a participant without a country, as on the main page. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1"})
    void aRefusalIsReadByItsCodeSystemAndEachParticipant(String version) throws Exception {
        String xml = new String(
                replaced(
                        sample(version, SHARING + "valisriigis-4.0"),
                        "(?s)<list>.*</list>",
                        "<list><item><content>Luban</content></item></list>"),
                StandardCharsets.UTF_8);
        var entry = java.util.regex.Pattern.compile("(?s)<entry\\b(?:(?!</entry>).)*Austria.*?</entry>")
                .matcher(xml);
        assertTrue(entry.find());
        String consent = entry.group(), refusal = consent.replace("negationInd=\"false\"", "negationInd=\"true\"");
        String second =
                "</participantRole></participant><participant typeCode=\"PRCP\"><participantRole classCode=\"SDLOC\">";
        String germany = "<code code=\"DE\" displayName=\"Saksamaa\"/>";
        for (String[] one : new String[][] {
            {"<code code=\"AT\" codeSystem=\"1.0.3166.1.2.2\"/>", "Prantsusmaa Itaalia"},
            {"<code code=\"XF\" codeSystem=\"1.2.3\" displayName=\"Austria\"/>", "Prantsusmaa Itaalia"},
            {germany, "Austria Prantsusmaa Itaalia"},
            {"<code code=\"AT\" codeSystem=\"1.2.3\"/>", ""},
            {"<code code=\"AT\" codeSystem=\"1.2.3\" displayName=\"Saksamaa\"/>", ""},
            {germany + second + "<code nullFlavor=\"UNK\"/>", ""},
            {germany + second, ""}
        }) {
            String other = refusal.replaceFirst(
                    "(?s)(<participantRole\\b[^>]*>.*?)<code\\b[^>]*displayName=\"Austria\"[^>]*/>", "$1" + one[0]);
            String page = page(xml.replace(consent, consent + other).getBytes(StandardCharsets.UTF_8));
            for (String country : List.of("Austria", "Prantsusmaa", "Itaalia"))
                assertEquals(
                        one[1].contains(country) ? 1 : 0,
                        count(page, "Riik: " + country + " Kehtivuse algus:"),
                        one[0] + country + page);
        }
    }

    /** Nothing speaks against a consent for a country that the list does not have: it stays, and a line names its country. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "9.0"})
    void aConsentForAnUnknownCountryStandsWithTheMessage(String version) throws Exception {
        boolean older = before(version, "7.0");
        String xml = new String(
                sample(version, SHARING + (older ? "valisriigis-4.0" : "valisriigis_jah-7.0")), StandardCharsets.UTF_8);
        // The published declaration of 7.0 names no country in its entries.
        if (!older)
            xml = xml.replaceAll(
                    "(?s)<entry\\b.*</entry>",
                    "<entry><act classCode=\"CONS\" moodCode=\"EVN\" negationInd=\"false\"><code code=\"64292-6\"/>"
                            + "<participant typeCode=\"PRCP\"><participantRole><code code=\"FR\" displayName=\"Prantsusmaa\"/>"
                            + "</participantRole></participant></act></entry>");
        var country = java.util.regex.Pattern.compile(
                        "(?s)<participantRole\\b[^>]*>(?:(?!</participantRole>).)*?(<code\\b[^>]*displayName=\"([^\"]+)\"[^>]*/>)")
                .matcher(xml);
        assertTrue(country.find());
        assertFalse(page(xml.getBytes(StandardCharsets.UTF_8)).contains("Kood puudub"));
        for (String[] one : new String[][] {
            {"<code code=\"XF\" displayName=\"Gallia\"/>", "Riik: Gallia (XF) [Kood puudub]"},
            {"<code displayName=\"Gallia\"/>", "Riik: Gallia [Kood puudub]"},
            {"<code displayName=\"France\"/>", null}
        }) {
            String changed = xml.substring(0, country.start(1)) + one[0] + xml.substring(country.end(1));
            String page = page(changed.getBytes(StandardCharsets.UTF_8));
            assertFalse(page.contains(WORDS), page);
            if (one[1] == null) assertFalse(page.contains("Kood puudub"), page);
            else assertEquals(1, count(page, one[1]), page);
            // In the language of the document.
            if (one[1] != null)
                for (String[] word : new String[][] {{"ENG", "[Coding missing]"}, {"RUS", "[Код отсутствует]"}})
                    assertTrue(
                            page(changed.replaceFirst(
                                                    "<languageCode\\b[^>]*/>",
                                                    "<languageCode code=\"" + word[0] + "\"/>")
                                            .getBytes(StandardCharsets.UTF_8))
                                    .contains(word[1]),
                            version + " " + word[0]);
        }
    }

    /** The other way round only the consent that is named in words alone has the words (rule 30). */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1"})
    void aConsentNamedInWordsDoesNotStandBesideACodeThatMayBeItsCountry(String version) throws Exception {
        String xml = new String(
                replaced(
                        sample(version, SHARING + "valisriigis-4.0"),
                        "(?s)<list>.*</list>",
                        "<list><item><content>Luban</content></item></list>"),
                StandardCharsets.UTF_8);
        var entry = java.util.regex.Pattern.compile("(?s)<entry\\b(?:(?!</entry>).)*Austria.*?</entry>")
                .matcher(xml);
        assertTrue(entry.find());
        String consent = entry.group();
        java.util.function.UnaryOperator<String> as = code -> consent.replaceFirst(
                "(?s)(<participantRole\\b[^>]*>.*?)<code\\b[^>]*displayName=\"Austria\"[^>]*/>", "$1" + code);
        String words = as.apply("<code displayName=\"Oesterreich\"/>");
        assertFalse(words.equals(consent) || words.contains("Austria"), words);
        String refusal = consent.replace("negationInd=\"false\"", "negationInd=\"true\"");
        // It says which country the words mean, and that is the refused one.
        String same = as.apply("<code code=\"AT\" displayName=\"Oesterreich\"/>");
        String other = as.apply("<code code=\"XA\" displayName=\"oesterreich \"/>");
        String italy = as.apply("<code code=\"IT\" displayName=\"Oesterreich\"/>");
        for (String no : List.of(
                refusal,
                refusal.replace("negationInd=", "nullFlavor=\"UNK\" negationInd="),
                refusal + same,
                // Another code that the list does not have says no country either.
                refusal + other))
            for (String both : List.of(words + no, no + words)) {
                String page = page(xml.replace(consent, both).getBytes(StandardCharsets.UTF_8));
                assertEquals(0, count(page, "Riik: Oesterreich Kehtivuse algus:"), page);
                assertTrue(
                        no.endsWith(same)
                                ? page.contains("Riik: Oesterreich " + WORDS)
                                : page.matches("(?s).*Riik: Oesterreich, (?:alates )?\\d[^\\[]+\\[Kood puudub] \\Q"
                                        + WORDS + "\\E.*"),
                        page);
                for (String country : List.of("Prantsusmaa", "Itaalia"))
                    assertEquals(1, count(page, "Riik: " + country + " Kehtivuse algus:"), page);
            }
        for (String stays : List.of(withdrawn(refusal).getFirst(), refusal + italy, consent)) {
            String page = page(xml.replace(consent, words + stays).getBytes(StandardCharsets.UTF_8));
            assertTrue(count(page, "Riik: Oesterreich Kehtivuse algus:") >= 1, page);
        }
    }

    /**
     * A country with a consent in one entry and a refusal in another has the words for both, and no box of a consent. One that is
     * cancelled contradicts nothing.
     */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1"})
    void aCountryWithAConsentAndARefusalHasTheWordsForBoth(String version) throws Exception {
        byte[] cda = replaced(
                sample(version, SHARING + "valisriigis-4.0"),
                "(?s)<list>.*</list>",
                "<list><item><content>Luban</content></item></list>");
        String xml = new String(cda, StandardCharsets.UTF_8);
        var entry = java.util.regex.Pattern.compile("(?s)<entry\\b(?:(?!</entry>).)*Austria.*?</entry>")
                .matcher(xml);
        assertTrue(entry.find());
        String consent = entry.group(), refusal = consent.replace("negationInd=\"false\"", "negationInd=\"true\"");
        assertFalse(consent.equals(refusal));
        String cancelled = withdrawn(refusal).getFirst();
        String unknown = refusal.replace("negationInd=", "nullFlavor=\"UNK\" negationInd=");
        String written = consent.replace("negationInd=\"false\"", "negationInd=\"1\"");
        String nowhere = refusal.replaceAll("(?s)<participant\\b.*?</participant>", "");
        for (String other : List.of(refusal, cancelled, unknown, written, nowhere)) {
            assertFalse(other.equals(consent));
            boolean clear = other.equals(cancelled);
            for (String both : List.of(consent + other, other + consent)) {
                String page = strict(xml.replace(consent, both).getBytes(StandardCharsets.UTF_8))
                        .body()
                        .text();
                int named = other.equals(nowhere) ? 1 : 2;
                assertEquals(clear ? 1 : named, count(page, "Riik: Austria " + WORDS), page);
                assertEquals(clear ? 1 : 0, count(page, "Riik: Austria Kehtivuse algus:"), page);
                // The other countries keep their consents, but not beside a refusal that may be for them.
                for (String country : List.of("Prantsusmaa", "Itaalia")) {
                    assertEquals(other.equals(nowhere) ? 1 : 0, count(page, "Riik: " + country + " " + WORDS), page);
                    assertEquals(
                            other.equals(nowhere) ? 0 : 1, count(page, "Riik: " + country + " Kehtivuse algus:"), page);
                }
                assertTrue(page.contains("Luban"), page);
            }
        }
        // A consent that its entry denies is none, alone and beside a valid one.
        for (String no : List.of("true", "1")) {
            String denied = consent.replaceFirst("<entry\\b", "<entry negationInd=\"" + no + "\"");
            for (String both : List.of(denied, consent + denied, denied + consent)) {
                String page = strict(xml.replace(consent, both).getBytes(StandardCharsets.UTF_8))
                        .body()
                        .text();
                assertEquals(both.equals(denied) ? 1 : 2, count(page, "Riik: Austria " + WORDS), page);
                assertEquals(0, count(page, "Riik: Austria Kehtivuse algus:"), page);
                assertEquals(1, count(page, "Riik: Itaalia Kehtivuse algus:"), page);
                assertEquals(1, count(page, AS_WRITTEN + " Annan nõusoleku"), page);
            }
        }
        // The line above the text follows the document, as the words do.
        String withheld =
                xml.replace(consent, consent + consent.replaceFirst("<entry\\b", "<entry negationInd=\"true\""));
        for (String[] one : new String[][] {
            {"ENG", "[cannot be processed] The text is shown as it is in the document. "},
            {"RUS", "[не может быть обработано] Текст показан так, как он записан в документе. "}
        }) {
            String page = strict(replaced(
                            withheld.getBytes(StandardCharsets.UTF_8),
                            "(<languageCode code=)\"[^\"]*\"",
                            "$1\"" + one[0] + "\""))
                    .body()
                    .text();
            assertTrue(page.contains(one[1]) && !page.contains(AS_WRITTEN), page);
        }
        // One names the country by its code and the other by its name: nobody can say that they are not the same.
        var place = java.util.regex.Pattern.compile("(?s)(<participantRole\\b.*?<code )[^>]*?/>")
                .matcher(consent);
        assertTrue(place.find());
        String coded = place.replaceFirst("$1code=\"AT\"/>"),
                titled = place.replaceFirst("$1displayName=\"Austria\"/>");
        String other = place.replaceFirst("$1code=\"FR\"/>");
        for (String[] pair : new String[][] {{coded, titled, "AT"}, {titled, coded, "Austria"}, {coded, other, null}}) {
            String no = pair[1].replace("negationInd=\"false\"", "negationInd=\"true\"");
            String page = strict(xml.replace(consent, pair[0] + no).getBytes(StandardCharsets.UTF_8))
                    .body()
                    .text();
            assertEquals(
                    pair[2] == null ? 0 : 1,
                    count(page, "Riik: " + (pair[2] == null ? "AT" : pair[2]) + " " + WORDS),
                    page);
            assertEquals(pair[2] == null ? 1 : 0, count(page, "Riik: AT Kehtivuse algus:"), page);
            assertFalse(page.contains("Riik: Kehtivuse"), page);
        }
        // A consent that names no country may be about the one that is refused.
        String open = consent.replaceAll("(?s)<participant\\b.*?</participant>", "");
        for (String both : List.of(open + refusal, refusal + open)) {
            String page = marked(
                    xml.replace(consent, both).getBytes(StandardCharsets.UTF_8), 2, version + " without a country");
            assertEquals(1, count(page, "Riik: Austria " + WORDS), page);
            assertEquals(2, count(page, "Kehtivuse algus:"), page);
        }
        // Without a refusal it stands with its dates, and says that no country is recorded.
        String alone = strict(xml.replace(consent, open).getBytes(StandardCharsets.UTF_8))
                .body()
                .text();
        assertEquals(1, count(alone, "Riik: [ei ole märgitud] Kehtivuse algus:"), alone);
        assertFalse(alone.contains(AS_WRITTEN), alone);
    }

    /** Above the text of a declaration of which a consent has the words: the text can still name it. */
    private static final String AS_WRITTEN = "Tekst on esitatud nii, nagu see on dokumendis.";

    /** What the rules for a refused country must leave alone. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1"})
    void aConsentBesideARefusalIsShownOnce(String version) throws Exception {
        byte[] cda = sample(version, SHARING + "valisriigis-4.0");
        byte[] one = nth(cda, 1, "(<act [^>]*?negationInd=)\"false\"", "$1\"true\"");
        // A row of the text's table without a country says what its entry does, which is not shown again.
        byte[] unnamed = nth(one, 1, "<td>Austria</td>", "<td></td>");
        unnamed = nth(unnamed, 1, "(?s)<participant\\b.*?</participant>", "");
        // Such a refusal may be about any country, so the two consents have the words as well.
        String page = marked(unnamed, 3, version);
        assertEquals(count(marked(one, 1, version), "Riik: ") + 1, count(page, "Riik: "), page);
        // A section without entries has the words when another one is refused.
        String second =
                "<component><section><title>Teine</title><text>teine tekst</text></section></component></structuredBody>";
        String two = marked(replaced(one, "</structuredBody>", second), 2, version);
        assertTrue(two.contains("teine tekst"), two);
        // An entry without a decision is not refused, so the text stays beside a refused one.
        byte[] open = replaced(one, " negationInd=\"true\"", " negationInd=\"TRUE\"");
        open = replaced(all(open, " negationInd=\"false\"", ""), "negationInd=\"TRUE\"", "negationInd=\"true\"");
        assertWholeText(open, version);
        assertTrue(strict(open).body().text().contains(WORDS), version);
        // Without any decision the page says that alone.
        String none = strict(all(cda, " negationInd=\"false\"", "")).body().text();
        assertFalse(none.contains(WORDS), none);
        assertTrue(none.contains("[ei ole märgitud]"), none);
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

    /** The words stand for the decision that is missing or written in another way; the whole text stands below. */
    @Test
    void aDecisionThatIsNotClearGivesWayAboveTheWholeText() throws Exception {
        for (String version : VERSIONS) {
            byte[] organs = sample(version, ORGANS);
            byte[] sharing = sample(version, SHARING + (before(version, "7.0") ? "valisriigis-4.0" : "KM_jah-7.0"));
            var unclear = new java.util.LinkedHashMap<String, byte[]>();
            unclear.put(
                    "organs",
                    replaced(organs, "(?s)(<entry\\b.*?</entry>)", "$1<entry><act classCode=\"ACT\"/></entry>"));
            unclear.put(
                    "a decision where the page does not look",
                    replaced(
                            organs,
                            "(?s)<act\\b([^>]*)>(.*?)</act>",
                            "<act><entryRelationship><act$1>$2</act></entryRelationship></act>"));
            unclear.put(
                    "sharing",
                    replaced(sharing, "(?s)(<entry\\b.*?</entry>)", "$1<entry><act classCode=\"ACT\"/></entry>"));
            for (String other : List.of("1", "0", "TRUE"))
                unclear.put(
                        "organs " + other,
                        replaced(organs, "(<act [^>]*?negationInd=)\"[^\"]*\"", "$1\"" + other + "\""));
            for (var will : unclear.entrySet()) {
                String what = version + " " + will.getKey();
                // An act without a mark and a name may refuse any of them: the one consent, or those for three places.
                int words = will.getKey().equals("sharing") ? 4 : will.getKey().equals("organs") ? 2 : 1;
                String text = marked(will.getValue(), words, what);
                assertWholeText(will.getValue(), what);
                String own = Jsoup.parse(
                                new String(will.getValue(), StandardCharsets.UTF_8),
                                "",
                                org.jsoup.parser.Parser.xmlParser())
                        .select("structuredBody section > text content")
                        .first()
                        .text();
                assertTrue(squeezed(text).indexOf(WORDS) < squeezed(text).indexOf(squeezed(own)), what + ": " + text);
            }
            if (!before(version, "7.0")) continue;
            // One of three countries: the other two stay, and the text has all of them.
            byte[] one = replaced(sharing, "(<act [^>]*?negationInd=)\"[^\"]*\"", "$1\"1\"");
            marked(one, 1, version + " one country");
            assertWholeText(one, version + " one country");
            String bare = marked(replaced(one, "(?s)<list>.*</list>", ""), 1, version + " one country, no table");
            assertEquals(3, count(bare, "Riik: "), bare);
            assertTrue(bare.contains("Riik: Austria " + WORDS), bare);
        }
    }

    /** The certificate of 7.0 has examinations that the pages before 6.0 do not know. */
    private static byte[] health(String version) throws Exception {
        return sample(version, "CDA_Tervisetoend_koos_terviseandmetega-" + (before(version, "6.0") ? "5.1" : "7.0"));
    }

    /** The certificate with this in place of its blood sugar. */
    private static byte[] examined(String version, String observation) throws Exception {
        return replaced(
                health(version),
                "(?s)<observation\\b(?:(?!<observation\\b).)*?<code code=\"9101\".*?</observation>",
                java.util.regex.Matcher.quoteReplacement(
                        "<observation classCode=\"OBS\" moodCode=\"EVN\">" + observation + "</observation>"));
    }

    private static String quantity(String number, String unit) {
        return "<value xsi:type=\"PQ\" value=\"" + number + "\"" + (unit.isEmpty() ? "" : " unit=\"" + unit + "\"")
                + "/>";
    }

    private static String within(String code, String content) {
        return "<entryRelationship typeCode=\"COMP\"><observation classCode=\"OBS\" moodCode=\"EVN\">" + code + content
                + "</observation></entryRelationship>";
    }

    private static String parameter(String name, String content) {
        return within(
                "<code code=\"66202\"/>",
                content.replaceFirst(
                        "(?s)^(.*?)(<referenceRange|$)",
                        "$1<specimen><specimenRole><specimenPlayingEntity>"
                                + (name.isEmpty() ? "" : "<code code=\"1\" displayName=\"" + name + "\"/>")
                                + "</specimenPlayingEntity></specimenRole></specimen>$2"));
    }

    private static String reference(String content) {
        return "<referenceRange><observationRange>" + content + "</observationRange></referenceRange>";
    }

    private static List<List<String>> rows(Document doc, String heading) {
        return doc.select("table:has(> tbody > tr > th:containsOwn(" + heading + "))").last().select("tr").stream()
                .map(row -> row.children().stream()
                        .map(cell -> squeezed(cell.text()))
                        .toList())
                .toList();
    }

    /** The clinical blood count marks no abnormal result and says so, as the lab tables without a mark do. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void theClinicalBloodCountSaysThatItMarksNoResult(String version) throws Exception {
        String note = "Selles dokumendi versioonis ei ole normist kõrvalekalduvad analüüside tulemused esile tõstetud.";
        String range =
                "<value xsi:type=\"IVL_PQ\"><low value=\"120\" unit=\"g/L\"/><high value=\"160\" unit=\"g/L\"/></value>";
        String count = "<code code=\"66202\" displayName=\"Hemogramm\"/><effectiveTime value=\"20140504\"/>";
        byte[] whole = examined(
                version,
                count
                        + parameter("Hemoglobiin", quantity("60", "g/L") + reference(range))
                        + parameter("Leukotsüüdid", quantity("5", "") + reference("<text>4-10</text>"))
                        + parameter("Trombotsüüdid", "<value xsi:type=\"ED\">normis</value>"));
        Document doc = strict(whole);
        assertEquals(1, count(doc.body().text(), note), version);
        assertFalse(doc.body().text().contains(WORDS), doc.body().text());
        assertEquals(
                List.of(
                        List.of("Parameeter", "Tulemus", "Referentsväärtus"),
                        List.of("Hemoglobiin", "60 g/L", "120 - 160"),
                        List.of("Leukotsüüdid", "5", "4-10"),
                        List.of("Trombotsüüdid", "normis", "")),
                rows(doc, "Referentsväärtus"));
        assertEquals(
                "p",
                doc.select("table:has(> tbody > tr > th:containsOwn(Referentsväärtus))")
                        .last()
                        .previousElementSibling()
                        .tagName());
        // Without a result there is nothing to say it about.
        assertFalse(strict(health(version)).body().text().contains(note), version);
        assertFalse(
                strict(examined(version, count + parameter("Hemoglobiin", "")))
                        .body()
                        .text()
                        .contains(note),
                version);
        // One cell of a row gives way, and the rest of the table stays.
        var wrong = new java.util.LinkedHashMap<String, List<String>>();
        wrong.put(parameter("Hb", quantity("8", "") + quantity("55", "mg/dl")), List.of("Hb", WORDS, ""));
        wrong.put(parameter("Hb", "<value xsi:type=\"PQ\" unit=\"g/L\"/>"), List.of("Hb", WORDS, ""));
        wrong.put(parameter("Hb", "<value xsi:type=\"CD\" code=\"P\" displayName=\"POS\"/>"), List.of("Hb", WORDS, ""));
        wrong.put(parameter("Hb", range.replace("120", "1")), List.of("Hb", WORDS, ""));
        wrong.put(parameter("", quantity("8", "g/L")), List.of(WORDS, "8 g/L", ""));
        wrong.put(
                parameter("Hb", quantity("5", "") + reference(range) + reference("<text>4-10</text>")),
                List.of("Hb", "5", WORDS));
        wrong.put(
                parameter(
                        "Hb", quantity("5", "") + reference("<value xsi:type=\"IVL_PQ\"><high value=\"4\"/></value>")),
                List.of("Hb", "5", WORDS));
        wrong.put(
                parameter("Hb", quantity("5", "g/L") + reference(range.replaceFirst("g/L", "mg/L"))),
                List.of("Hb", "5 g/L", WORDS));
        for (var one : wrong.entrySet()) {
            byte[] cda = examined(version, count + one.getKey() + parameter("RBC", quantity("7", "")));
            marked(cda, 1, version + " " + one.getKey());
            var rows = rows(strict(cda), "Referentsväärtus");
            assertEquals(one.getValue(), rows.get(1), one.getKey());
            assertEquals(List.of("RBC", "7", ""), rows.get(2), one.getKey());
        }
        // The unit of a reference beside a result in another unit.
        assertEquals(
                List.of("Hb", "5 mg/L", "120 - 160 g/L"),
                rows(
                                strict(examined(
                                        version, count + parameter("Hb", quantity("5", "mg/L") + reference(range)))),
                                "Referentsväärtus")
                        .get(1));
    }

    /** Each reading of the blood pressure of an arm stands with its own second value; the page repeats the first. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void eachBloodPressureOfAnArmStandsWithItsOwnSecondValue(String version) throws Exception {
        String code = "<code code=\"392570002\" displayName=\"Vererõhk\"/><effectiveTime value=\"20140504\"/>";
        String arm = "<targetSiteCode code=\"1\" displayName=\"parem käsi\"/>";
        String other = "<targetSiteCode code=\"2\" displayName=\"vasak käsi\"/>";
        java.util.function.BiFunction<String, String, String> high =
                (value, site) -> within("<code code=\"271649006\"/>", quantity(value, "mmHg") + site);
        java.util.function.BiFunction<String, String, String> low =
                (value, site) -> within("<code code=\"271650006\"/>", quantity(value, "mmHg") + site);
        var shapes = new java.util.LinkedHashMap<String, String>();
        shapes.put(
                high.apply("111", arm) + low.apply("71", arm) + high.apply("222", arm) + low.apply("82", arm),
                "parem käsi süstoolne 111 mmHg diastoolne 71 mmHg vererõhk - parem käsi süstoolne 222 mmHg diastoolne 82 mmHg");
        shapes.put(
                high.apply("111", arm) + high.apply("222", other) + low.apply("82", other) + low.apply("71", arm),
                "parem käsi süstoolne 111 mmHg diastoolne 71 mmHg vererõhk - vasak käsi süstoolne 222 mmHg diastoolne 82 mmHg");
        shapes.put(low.apply("71", arm) + high.apply("111", arm), "parem käsi süstoolne 111 mmHg diastoolne 71 mmHg");
        shapes.put(high.apply("111", "") + low.apply("71", ""), "vererõhk süstoolne 111 mmHg diastoolne 71 mmHg");
        // The diastolic value first, every time.
        shapes.put(
                low.apply("71", arm) + high.apply("111", arm) + low.apply("82", arm) + high.apply("222", arm),
                "parem käsi süstoolne 111 mmHg diastoolne 71 mmHg vererõhk - parem käsi süstoolne 222 mmHg diastoolne 82 mmHg");
        // Two readings with times of their own, each with the time of its second value.
        java.util.function.BiFunction<String, String, String> at =
                (reading, time) -> reading.replaceFirst("<value", "<effectiveTime value=\"" + time + "\"/><value");
        String morning = "201405040800", evening = "201405042000";
        shapes.put(
                at.apply(high.apply("111", arm), morning)
                        + at.apply(low.apply("71", arm), morning + "30")
                        + at.apply(high.apply("222", arm), evening)
                        + low.apply("82", arm),
                "parem käsi süstoolne 111 mmHg diastoolne 71 mmHg vererõhk - parem käsi süstoolne 222 mmHg diastoolne 82 mmHg");
        for (var shape : shapes.entrySet()) {
            String page = squeezed(
                    strict(examined(version, code + shape.getKey())).body().text());
            assertTrue(page.contains(shape.getValue()), shape.getKey() + ": " + page);
            assertFalse(page.contains(WORDS), page);
        }
        var untold = new java.util.LinkedHashMap<String, Integer>();
        untold.put(high.apply("111", arm) + high.apply("222", arm) + low.apply("71", arm) + low.apply("82", arm), 2);
        untold.put(high.apply("111", arm) + low.apply("71", arm) + low.apply("82", arm), 1);
        untold.put(high.apply("111", arm) + low.apply("71", arm) + high.apply("222", arm), 2);
        untold.put(high.apply("111", arm) + low.apply("71", arm) + low.apply("82", arm) + high.apply("222", arm), 2);
        untold.put(low.apply("71", arm) + high.apply("111", arm) + high.apply("222", arm) + low.apply("82", arm), 2);
        untold.put(low.apply("71", arm) + high.apply("111", arm) + high.apply("222", arm), 2);
        untold.put(low.apply("71", arm), 1);
        // The times say that the values do not follow each other as they belong together.
        untold.put(
                at.apply(high.apply("111", arm), morning)
                        + at.apply(low.apply("82", arm), evening)
                        + at.apply(high.apply("222", arm), evening)
                        + at.apply(low.apply("71", arm), morning),
                2);
        // Two arms that have a name alone.
        String right = arm.replace("code=\"1\" ", ""), left = other.replace("code=\"2\" ", "");
        untold.put(high.apply("111", right) + low.apply("71", left), 1);
        untold.put(high.apply("111", arm).replace("</observation>", quantity("5", "") + "</observation>"), 1);
        for (var shape : untold.entrySet()) {
            String page = marked(examined(version, code + shape.getKey()), shape.getValue(), version + shape.getKey());
            assertFalse(page.contains("71 mmHg") || page.contains("82 mmHg"), page);
        }
        // A value that is denied or unknown has the words in its own cell, and the other one stays with the arm.
        String named = arm.replace("code=\"1\"", "code=\"368209003\"");
        for (String mark : List.of("negationInd=\"true\"", "nullFlavor=\"UNK\""))
            for (boolean first : List.of(true, false)) {
                String upper = high.apply("111", named), lower = low.apply("71", named);
                String lost = (first ? upper : lower).replace("<observation ", "<observation " + mark + " ");
                String page = squeezed(strict(examined(version, code + (first ? lost + lower : upper + lost)))
                        .body()
                        .text());
                String expected = "vererõhk - parem käsi süstoolne " + (first ? WORDS : "111 mmHg") + " diastoolne "
                        + (first ? "71 mmHg" : WORDS);
                assertTrue(page.contains(expected), mark + first + page);
                assertEquals(1, count(page.substring(page.indexOf("vererõhk - parem")), WORDS), page);
            }
        // A pulse has a cell of its own, so one that is lost leaves the blood pressures.
        String both = code + high.apply("111", arm) + low.apply("71", arm);
        String pressure = "parem käsi süstoolne 111 mmHg diastoolne 71 mmHg Pulss ehk löögisagedus ";
        for (String unit : List.of("1/min", "/min", "{beats}/min", "")) {
            String page = squeezed(strict(
                            examined(version, both + within("<code code=\"364075005\"/>", quantity("65", unit))))
                    .body()
                    .text());
            assertTrue(page.contains(pressure + "65 lööki/min") && !page.contains(WORDS), unit + ": " + page);
        }
        // Also one whose unit or number the blood pressure beside it has.
        for (String lost : List.of(
                quantity("65", "1/s"),
                quantity("65", "mmHg"),
                quantity("65", "/min") + quantity("70", "/min"),
                quantity("65", "/min") + "</observation></entryRelationship><entryRelationship typeCode=\"COMP\">"
                        + "<observation classCode=\"OBS\" moodCode=\"EVN\"><code code=\"364075005\"/>"
                        + quantity("71", "/min"))) {
            String page =
                    marked(examined(version, both + within("<code code=\"364075005\"/>", lost)), 1, version + lost);
            assertTrue(page.contains(pressure + WORDS), page);
        }
    }

    /** A result that the page writes in part, or not at all, has the words in its cell. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void aResultThatThePageWouldLoseGivesWay(String version) throws Exception {
        String sugar = "<code code=\"9101\" displayName=\"Veresuhkur\"/><effectiveTime value=\"20140504\"/>";
        String unknown = sugar.replace("9101", "4711").replace("Veresuhkur", "Uus uuring");
        for (String shown : List.of(
                sugar + quantity("8", "mg/dl"),
                sugar + quantity("8", ""),
                sugar,
                sugar + "<value xsi:type=\"PQ\" nullFlavor=\"UNK\"/>",
                sugar + "<value xsi:type=\"ED\">normis</value>",
                unknown,
                unknown + "<value xsi:type=\"ED\">leid kirjeldatud</value>"))
            assertFalse(strict(examined(version, shown)).body().text().contains(WORDS), shown);
        String index = sugar.replace("9101", "60621009");
        for (String lost : List.of(
                sugar + quantity("8", "") + quantity("55", "mg/dl"),
                sugar + quantity("8", "") + quantity("8", "mg/dl"),
                sugar + "<value xsi:type=\"IVL_PQ\"><low value=\"4321\"/></value>",
                sugar + "<value xsi:type=\"CD\" displayName=\"POSITIIVNE\"/>",
                unknown + quantity("4321", "mg/L"),
                unknown + "<value xsi:type=\"CD\" code=\"P\" displayName=\"POSITIIVNE\"/>",
                unknown + "<value xsi:type=\"BL\" value=\"true\"/>",
                unknown + within("<code code=\"1\"/>", quantity("4321", "mg/L")),
                index + "<value xsi:type=\"RTO_PQ_PQ\"><numerator value=\"4321\" unit=\"kg\"/></value>",
                index + index("65", "kg", "1.7", "m"),
                index + index("65", "kg", "28900", "cm2"),
                index + index("65", "kg", "2.89", ""),
                index + index("65000", "g", "2.89", "m2"),
                index + index("0", "kg", "0", "m2"),
                index + index("6,5", "kg", "2.89", "m2"))) {
            String page = marked(examined(version, lost), 1, version + " " + lost);
            assertTrue(page.contains(lost.contains("Uus uuring") ? "Uus uuring" : "Veresuhkur"), page);
            for (String piece : List.of("4321", "mg/dl", "NaN")) assertFalse(page.contains(piece), page);
            // The index of the sample itself.
            assertEquals(1, count(page, "kg/m²"), page);
        }
        for (String unit : List.of("m2", "m^2", "m²")) {
            String page = squeezed(strict(examined(version, index + index("65", "kg", "2.89", unit)))
                    .body()
                    .text());
            assertTrue(page.contains("22.49 kg/m²") && !page.contains(WORDS), page);
        }
    }

    private static String index(String mass, String unit, String square, String squareUnit) {
        return "<value xsi:type=\"RTO_PQ_PQ\"><numerator value=\"" + mass + "\" unit=\"" + unit
                + "\"/><denominator value=\"" + square + "\""
                + (squareUnit.isEmpty() ? "" : " unit=\"" + squareUnit + "\"") + "/></value>";
    }

    /** A restriction from a list that the page does not know stands above the decision by its name. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void aRestrictionOfAnUnknownListIsNotLost(String version) throws Exception {
        byte[] cda = sample(version, "CDA_Tervisetoend_otsus-7.0");
        assertFalse(strict(cda).body().text().contains(WORDS));
        String other = "(<code code=\"02\\.01\"[^>]*codeSystem=\"1\\.3\\.6\\.1\\.4\\.1\\.28284\\.6\\.2\\.1\\.)260";
        String page = marked(replaced(cda, other, "$1299"), 1, version);
        String name = "kuuldeaparaat ühe kõrva jaoks: " + WORDS;
        assertTrue(page.contains(name) && page.indexOf(name) < page.indexOf("Otsus :"), page);
        assertTrue(page.contains("Prillid või kontaktläätsed"), page);
        byte[] unnamed =
                replaced(replaced(cda, other, "$1299"), "(<code code=\"02\\.01\"[^>]*?) displayName=\"[^\"]*\"", "$1");
        assertFalse(marked(unnamed, 1, version).contains(": " + WORDS));
    }

    /** The published page has the name of the decision alone, and nothing after "Otsus :" for one without a name. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void theDecisionOfAHealthCertificateIsNeverEmpty(String version) throws Exception {
        String whole = new String(sample(version, "CDA_Tervisetoend_otsus-7.0"), StandardCharsets.UTF_8);
        // The text of the section states the decision in the sample; without it nothing does.
        String cda = whole.replaceFirst("(?s)(\"TTDEC\"(?:(?!<entry\\b|</section>).)*?)<text\\b.*?</text>", "$1");
        assertNotEquals(whole, cda);
        String next = " Mootorsõidukijuhi";
        var code = java.util.regex.Pattern.compile("(?s)(TTDEC.*?<act [^>]*>\\s*(?:<!--.*?-->\\s*)*)(<code [^>]*/>)")
                .matcher(cda);
        assertTrue(code.find());
        for (var one : java.util.Map.of(
                        "<code code=\"2\"/>",
                        "2 " + WORDS,
                        "<code code=\"2\" displayName=\" \"/>",
                        "2 " + WORDS,
                        "<code code=\"2\" displayName=\"&#160;&#8203;\"/>",
                        "2 " + WORDS,
                        "<code code=\"&#160;\"/>",
                        "[ei ole märgitud]",
                        "<code nullFlavor=\"UNK\"/>",
                        "[ei ole märgitud]",
                        "<code/>",
                        "[ei ole märgitud]",
                        "",
                        "[ei ole märgitud]",
                        "<code nullFlavor=\"OTH\"><originalText>Jah, aga</originalText></code>",
                        WORDS,
                        "<code nullFlavor=\"OTH\"><translation displayName=\"Jah\"/></code>",
                        WORDS,
                        "<code><originalText>Jah</originalText></code>",
                        WORDS)
                .entrySet()) {
            // With the text the document has a decision, though not where the page looks for it.
            if (one.getValue().equals("[ei ole märgitud]")) {
                var stated = java.util.regex.Pattern.compile(code.pattern().pattern())
                        .matcher(whole);
                assertTrue(stated.find());
                assertTrue(marked(
                                (whole.substring(0, stated.start(2)) + one.getKey() + whole.substring(stated.end(2)))
                                        .getBytes(StandardCharsets.UTF_8),
                                1,
                                version)
                        .contains("Otsus : " + WORDS + next));
            }
            byte[] changed = (cda.substring(0, code.start(2)) + one.getKey() + cda.substring(code.end(2)))
                    .getBytes(StandardCharsets.UTF_8);
            String page = squeezed(
                    one.getValue().endsWith(WORDS)
                            ? marked(changed, 1, version)
                            : strict(changed).body().text());
            assertTrue(page.contains("Otsus : " + one.getValue() + next), one.getKey() + page);
        }
        // Two decisions, and none.
        String act = "<entry><act classCode=\"ACT\" moodCode=\"EVN\"><code code=\"7\"/></act></entry>";
        int end = cda.indexOf("</section>", code.end());
        String two = cda.substring(0, end) + act + cda.substring(end);
        assertTrue(squeezed(strict(two.getBytes(StandardCharsets.UTF_8)).body().text())
                .contains("Otsus : Jah tingimustega; 7 " + WORDS));
        // Anything but an act, alone and beside a named one; what is below an act without a code.
        String other =
                "<observation classCode=\"OBS\" moodCode=\"EVN\"><code code=\"3\" displayName=\"Ei\"/></observation>";
        for (String odd : List.of(
                other, "<organizer><component>" + act.replaceAll("</?entry>", "") + "</component></organizer>")) {
            String entry = "<entry>" + odd + "</entry>";
            String beside = cda.substring(0, end) + entry + cda.substring(end);
            assertTrue(marked(beside.getBytes(StandardCharsets.UTF_8), 1, odd)
                    .contains("Otsus : Jah tingimustega; " + WORDS));
            String alone = cda.substring(0, code.start(2)).replaceFirst("(?s)(.*)<entry\\b.*", "$1")
                    + entry
                    + cda.substring(end);
            assertTrue(marked(alone.getBytes(StandardCharsets.UTF_8), 1, odd).contains("Otsus : " + WORDS));
        }
        String below = "<entryRelationship typeCode=\"COMP\">" + other + "</entryRelationship>";
        assertTrue(marked(
                        (cda.substring(0, code.start(2)) + below + cda.substring(code.end(2)))
                                .getBytes(StandardCharsets.UTF_8),
                        1,
                        version)
                .contains("Otsus : " + WORDS));
        String none = cda.substring(0, code.start(2)).replaceFirst("(?s)(.*)<entry\\b.*", "$1") + cda.substring(end);
        assertTrue(squeezed(strict(none.getBytes(StandardCharsets.UTF_8)).body().text())
                .contains("Otsus : [ei ole märgitud]"));
        String said = none.replaceFirst("(\"TTDEC\"[^>]*>)", "$1<text>Jah</text>");
        assertTrue(marked(said.getBytes(StandardCharsets.UTF_8), 1, version).contains("Otsus : " + WORDS));
        // What an act without a named code holds may be the decision.
        for (String held : List.of(
                "<code/><text>Jah</text>",
                "<code/><value displayName=\"Jah\"/>",
                "<code/><reference/>",
                "<code/><component/>",
                "<code><qualifier/></code>"))
            assertTrue(
                    marked(
                                    (cda.substring(0, code.start(2)) + held + cda.substring(code.end(2)))
                                            .getBytes(StandardCharsets.UTF_8),
                                    1,
                                    version)
                            .contains("Otsus : " + WORDS),
                    held);
        assertTrue(squeezed(strict(cda.getBytes(StandardCharsets.UTF_8)).body().text())
                .contains("Otsus : Jah tingimustega" + next));
    }

    /** A certificate of the decision without the section for it shows only until when it holds on the published page. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void aCertificateWithoutTheSectionOfItsDecisionSaysSo(String version) throws Exception {
        byte[] cda = sample(version, "CDA_Tervisetoend_otsus-7.0");
        String section = "(?s)<section\\b(?:(?!<section\\b).)*?\"TTDEC\".*?</section>";
        byte[] none = replaced(cda, section, "<section/>");
        assertFalse(published(none).contains("Otsus :"));
        String page = squeezed(strict(none).body().text());
        assertEquals(1, count(page, "Otsus : [ei ole märgitud]"), page);
        assertTrue(page.contains("Kehtiv kuni"), page);
        // The page does not find these, and they say something.
        for (String as : List.of("ttdec", " TTDEC", "TTDEC&#160;")) {
            page = marked(replaced(cda, "\\bcode=\"TTDEC\"", "code=\"" + as + "\""), 1, version + as);
            assertEquals(1, count(page, "Otsus : " + WORDS), page);
        }
        byte[] inner = replaced(cda, section, "<section><title>Muu</title><component>$0</component></section>");
        assertEquals(1, count(marked(inner, 1, version), "Otsus : " + WORDS));
        // The certificate with its data may stand without a decision.
        byte[] data = new String(none, StandardCharsets.UTF_8)
                .replace("1.3.6.1.4.1.28284.6.1.1.249", "1.3.6.1.4.1.28284.6.1.1.250")
                .getBytes(StandardCharsets.UTF_8);
        assertFalse(strict(data).body().text().contains("Otsus :"));
    }

    /** A section that the page of this version does not draw stands by its title below the others. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void aSectionThatThePageDoesNotDrawIsNotLost(String version) throws Exception {
        byte[] cda = whole(version, DECLARATION);
        if (before(version, "6.0")) assertTrue(marked(cda, 1, version).endsWith("22. Uni: " + WORDS), version);
        else assertFalse(strict(cda).body().text().contains(WORDS));
        String extra =
                "<component><section><code code=\"23\"/>%s<entry><observation><code code=\"23.1\"/></observation></entry>"
                        + "</section></component></structuredBody>";
        byte[] known = sample(version, DECLARATION);
        String page =
                marked(replaced(known, "</structuredBody>", extra.formatted("<title>23. Uus</title>")), 1, version);
        assertTrue(page.endsWith("23. Uus: " + WORDS), page);
        assertFalse(marked(replaced(known, "</structuredBody>", extra.formatted("")), 1, version)
                .endsWith(": " + WORDS));
    }

    /** The free text of the questions 16 and 17 stays, wherever it stands, and also beside an unclear answer. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void theFreeTextOfEveryQuestionIsShownOnce(String version) throws Exception {
        String yes = "<value xsi:type=\"BL\" value=\"true\"/>";
        String one = "<value xsi:type=\"ED\">TEKST7</value>";
        String two = "<value xsi:type=\"ED\">8KAKS</value>";
        for (String question : List.of("16", "17"))
            for (String values : List.of(yes + one, one + yes, one, yes + one + two, one + two, one + yes + two)) {
                byte[] cda = replaced(
                        sample(version, DECLARATION),
                        "(?s)(<section\\b[^>]*>(?:(?!<section\\b).)*?<code code=\"" + question
                                + "\"(?:(?!<section\\b|</entry>).)*?<observation\\b[^>]*>(?:(?!</observation>|<value).)*)(?:<value\\b[^>]*?(?:/>|>.*?</value>)\\s*)+",
                        "$1" + java.util.regex.Matcher.quoteReplacement(values));
                String what = version + " " + question + " " + values;
                String page =
                        squeezed(values.contains("BL") ? strict(cda).body().text() : marked(cda, 1, what));
                assertEquals(values.contains("TEKST7") ? 1 : 0, count(page, "TEKST7"), what + ": " + page);
                assertEquals(values.contains("8KAKS") ? 1 : 0, count(page, "8KAKS"), what + ": " + page);
                assertFalse(page.contains("TEKST78KAKS"), page);
            }
    }

    /** Two texts of an answer, and two values of a question below another, do not run together. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void theValuesOfAnAnswerDoNotRunTogether(String version) throws Exception {
        byte[] cda = sample(version, DECLARATION);
        String text = squeezed(strict(answer(
                        cda,
                        "1.1",
                        "<value xsi:type=\"BL\" value=\"true\"/><value xsi:type=\"ED\">TEKST7</value>"
                                + "<value xsi:type=\"ED\">8KAKS</value>"))
                .body()
                .text());
        assertTrue(text.contains("TEKST7 8KAKS"), text);
        String below = squeezed(strict(answer(cda, "1.1.1", "<value xsi:type=\"ED\">5</value>" + quantity("10", "")))
                .body()
                .text());
        assertTrue(below.contains("nädalas? 5 10 (1 ühik"), below);
        String both = squeezed(strict(answer(cda, "1.1.1", "<value xsi:type=\"PQ\" value=\"10\">5</value>"))
                .body()
                .text());
        assertTrue(both.contains("nädalas? 5 10 (1 ühik"), both);
        String unknown = squeezed(strict(answer(cda, "1.1.1", "<value xsi:type=\"PQ\" nullFlavor=\"UNK\"/>"))
                .body()
                .text());
        assertTrue(unknown.contains("nädalas? [ei ole märgitud] (1 ühik"), unknown);
    }

    /** A decision that the page does not read, or one that contradicts another, has the words above the text. */
    @ParameterizedTest
    @ValueSource(strings = {"4.0", "5.0", "5.1", "5.2", "6.0", "6.1", "7.0", "8.0", "8.2", "9.0"})
    void aDecisionBesideTheOneOfThePageGivesWay(String version) throws Exception {
        var wills = new ArrayList<>(List.of(sample(version, ORGANS)));
        if (before(version, "7.0")) wills.add(sample(version, SHARING + "valisriigis-4.0"));
        String refused = "<act classCode=\"ACT\" moodCode=\"EVN\" negationInd=\"true\"><code code=\"1\"/></act>";
        for (byte[] will : wills) {
            boolean organs = will == wills.get(0);
            var shapes = new java.util.LinkedHashMap<String, byte[]>();
            shapes.put(
                    "below", replaced(will, "</act>", "<entryRelationship>" + refused + "</entryRelationship></act>"));
            shapes.put(
                    "beside",
                    replaced(will, "</entry>", "</entry><entry>" + refused.replace("act", "observation") + "</entry>"));
            if (organs)
                shapes.put("contradiction", replaced(will, "</entry>", "</entry><entry>" + refused + "</entry>"));
            shapes.put(
                    "a second section",
                    replaced(
                            will,
                            "</structuredBody>",
                            "<component><section><title>Teine</title><text>Teine tekst</text></section></component></structuredBody>"));
            for (var shape : shapes.entrySet()) {
                String what = version + " " + organs + " " + shape.getKey();
                // A refusal without a name may be about the same as the consent.
                boolean both = organs && List.of("beside", "contradiction").contains(shape.getKey());
                // On another country it may be about each of the three.
                int parts = both ? 2 : !organs && shape.getKey().equals("beside") ? 4 : 1;
                String page = marked(shape.getValue(), parts, what);
                String text = organs ? "Nõusolek rakkude" : "Annan nõusoleku juurdepääsuks minu elektroonilisele";
                assertEquals(1, count(page, text), what + ": " + page);
                if (!shape.getKey().equals("a second section"))
                    assertTrue(
                            page.indexOf(WORDS) < page.indexOf(AS_WRITTEN) && page.contains(AS_WRITTEN + " " + text),
                            what + ": " + page);
                else assertTrue(page.endsWith(WORDS + " " + AS_WRITTEN + " Teine tekst"), what + ": " + page);
            }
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
