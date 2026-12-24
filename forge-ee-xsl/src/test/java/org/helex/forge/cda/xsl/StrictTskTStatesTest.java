package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.TreeSet;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.dom.DOMSource;
import javax.xml.transform.stream.StreamResult;
import org.jsoup.Jsoup;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.ValueSource;
import org.w3c.dom.Element;
import org.w3c.dom.Node;

/**
 * What did not take place does not read as if it had, on the state of health description for a health professional, and what
 * the document says below an entry is not lost. The published page reads neither the state of an entry nor its mood, so
 * there is no line of it to compare with.
 */
class StrictTskTStatesTest {
    private static final String WORDS = StrictParts.Words.EST.part;
    private static final String HL7 = "urn:hl7-org:v3";

    private static Path resource(String name) throws Exception {
        return Path.of(StrictTskTStatesTest.class
                .getResource("/org/helex/forge/cda/xsl/" + name)
                .toURI());
    }

    private static String document(String version, String name) throws Exception {
        return Files.readString(resource("strict-tsk-t/cases/" + version + "/" + name + ".xml"));
    }

    private static org.jsoup.nodes.Document page(String cda) {
        return Jsoup.parse(CdaStylesheets.renderStrict(cda.getBytes(StandardCharsets.UTF_8), StrictEvidence.OPTIONS)
                .html());
    }

    /** Deleted text would read as valid: in a line, in a cell and as a whole. */
    @Test
    void deletedTextHasTheWords() throws Exception {
        for (String version : List.of("8.0", "9.0")) {
            String cda = document("8.0", "other-section")
                    .replace("/8.0/", "/" + version + "/")
                    .replaceFirst(
                            "(?s)(<text\\b[^>]*>).*?</text>",
                            "$1<paragraph>ESIMENE <content revised=\"delete\">AAA</content> KOLMAS</paragraph><paragraph><content"
                                    + " revised=\"delete\">AAA</content></paragraph><table><tbody><tr><td>NELJAS <content"
                                    + " revised=\"delete\">AAA</content></td></tr></tbody></table></text>");
            String page = page(cda).body().text();
            assertFalse(page.contains("AAA"), page);
            assertTrue(page.contains("ESIMENE " + WORDS + " KOLMAS " + WORDS + " NELJAS " + WORDS), page);
        }
    }

    /** The cells of the rows of a table, by the heading of its first column. */
    private static List<List<String>> rows(String cda, String heading) {
        List<List<String>> out = new ArrayList<>();
        for (var table : page(cda).select("table")) {
            if (!table.select("th").first().text().equals(heading)) continue;
            for (var row : table.select("tbody > tr"))
                out.add(row.children().stream().map(cell -> cell.text()).toList());
        }
        return out;
    }

    private static String replaced(String cda, String old, String by) {
        int at = cda.indexOf(old);
        assertTrue(at >= 0, old);
        return cda.substring(0, at) + by + cda.substring(at + old.length());
    }

    /** One that was broken off, held or suspended does not take place as it stands. Its time and its doctor stay. */
    @ParameterizedTest
    @CsvSource({
        "aborted,false",
        "held,false",
        "suspended,false",
        "' Held ',false",
        "cancelled,false",
        "nullified,false",
        "active,true",
        "completed,true",
        "new,true"
    })
    void aBookingOrAReferralThatWasStoppedHasTheWords(String status, boolean stands) throws Exception {
        for (String version : List.of("8.0", "9.0")) {
            String code = "displayName=\"silmaarst\"/>";
            String booked =
                    replaced(document(version, "bookings"), code, code + "<statusCode code=\"" + status + "\"/>");
            for (String section : List.of("BKG", "REF")) {
                List<String> row = rows(booked.replace("\"BKG\"", "\"" + section + "\""), "Teenus")
                        .getFirst();
                assertEquals(stands ? "silmaarst" : WORDS, row.get(0), version + " " + section + " " + status);
                assertEquals("Mari Maasikas", row.get(2));
                assertTrue(row.get(3).contains("12.03.2024"), row.toString());
            }
        }
    }

    /** The vaccination of the case that stands alone with its next one, changed; its row. */
    private static List<String> vaccination(String version, String procedure, String substance, String more)
            throws Exception {
        String cda = document(version, "vaccinations");
        int own = cda.lastIndexOf("<entry>", cda.indexOf("Sama päev")), end = cda.indexOf("</entry>", own);
        String entry = cda.substring(own, end)
                .replace("<procedure><code code=\"IMM\"", "<procedure" + procedure + "><code code=\"IMM\"")
                .replace("<substanceAdministration>", "<substanceAdministration" + substance + ">");
        entry = replaced(entry, "<entryRelationship>", more + "<entryRelationship>");
        List<List<String>> rows = rows(
                cda.substring(0, cda.indexOf("<entry>")) + entry + cda.substring(cda.indexOf("</section>", own) - 8),
                "Immuniseerimise kuupäev");
        assertEquals(1, rows.size());
        return rows.getFirst();
    }

    private static final List<String> GIVEN =
            List.of("01.01.2021", "Teetanus", "Sama päev", "L4", "0.5 ml", "1", "01.01.2031");

    @Test
    void theVaccinationOfTheCaseIsOneThatWasGiven() throws Exception {
        for (String version : List.of("8.0", "9.0")) {
            assertEquals(GIVEN, vaccination(version, "", "", ""));
            assertEquals(GIVEN, vaccination(version, " moodCode=\"EVN\"", " moodCode=\"EVN\"", ""));
            // Most published samples call a given one active.
            for (String status : List.of("active", "completed"))
                assertEquals(GIVEN, vaccination(version, "", "", "<statusCode code=\"" + status + "\"/>"));
        }
    }

    /** The words stand for the whole of it, beside its date: a batch or a dose would say that it was given. */
    @ParameterizedTest
    @ValueSource(
            strings = {
                "negationInd=\"true\"",
                "moodCode=\"INT\"",
                "moodCode=\"RQO\"",
                "moodCode=\"PRMS\"",
                "moodCode=\"APT\"",
                "moodCode=\"PRP\"",
                "aborted",
                "held",
                "suspended",
                "new",
                "cancelled",
                "nullified"
            })
    void aVaccinationThatWasNotGivenHasTheWords(String state) throws Exception {
        boolean attribute = state.contains("=");
        String status = "<statusCode code=\"" + state + "\"/>";
        List<String> words = List.of("01.01.2021", WORDS, "01.01.2031");
        for (String version : List.of("8.0", "9.0")) {
            assertEquals(
                    words,
                    attribute ? vaccination(version, " " + state, "", "") : vaccination(version, "", "", status));
            // The substance alone says so.
            assertEquals(
                    words,
                    attribute
                            ? vaccination(version, "", " " + state, "")
                            : vaccination(version, "", "><statusCode code=\"" + state + "\"/", ""));
        }
    }

    /** Why it was not given stands as a text, wherever the document says it. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void theReasonOfAVaccinationThatWasNotGivenIsShown(String version) throws Exception {
        String text = "<text>Patsient keeldus</text>";
        String reason = "<entryRelationship typeCode=\"RSON\"><observation classCode=\"OBS\" moodCode=\"EVN\">"
                + "<code code=\"R\" displayName=\"Põhjus\"/><value xsi:type=\"ST\">palavik</value></observation>"
                + "</entryRelationship>";
        for (String state : List.of(" negationInd=\"true\"", " moodCode=\"INT\"")) {
            assertEquals(
                    List.of("01.01.2021", WORDS + " Patsient keeldus Põhjus: palavik", "01.01.2031"),
                    vaccination(version, state, "", text + reason));
        }
        // Of one that was given it stands beside its name.
        assertEquals(
                "Teetanus Patsient keeldus Põhjus: palavik",
                vaccination(version, "", "", text + reason).get(1));
    }

    /** The next vaccination is planned, so its mood says nothing; one that was denied or stopped has no date. */
    @ParameterizedTest
    @CsvSource({
        "' moodCode=\"INT\"','',true",
        "'',<statusCode code=\"new\"/>,true",
        "' negationInd=\"true\"','',false",
        "'',<statusCode code=\"cancelled\"/>,false",
        "'',<statusCode code=\"nullified\"/>,false",
        "'',<statusCode code=\"aborted\"/>,false",
        "'',<statusCode code=\"held\"/>,false",
        "'',<statusCode code=\"suspended\"/>,false"
    })
    void aNextVaccinationThatWasDeniedHasNoDate(String attribute, String status, boolean stands) throws Exception {
        for (String version : List.of("8.0", "9.0")) {
            String next = "<procedure><code code=\"171279008\" codeSystem=\"2.16.840.1.113883.6.96\""
                    + " displayName=\"järgmine\"/>";
            String cda = replaced(
                    document(version, "vaccinations"),
                    next,
                    next.replace("<procedure>", "<procedure" + attribute + ">") + status);
            List<String> row = rows(cda, "Immuniseerimise kuupäev").stream()
                    .filter(r -> r.contains("Sama päev"))
                    .findFirst()
                    .orElseThrow();
            assertEquals(stands ? "01.01.2031" : WORDS, row.getLast(), version);
            assertEquals(GIVEN.subList(0, 6), row.subList(0, 6));
        }
    }

    private static final Set<String> ENTRIES =
            Set.of("observation", "act", "procedure", "supply", "encounter", "substanceAdministration");

    /**
     * A result put below each kind of entry of the published sample stands on the page, or its name with the words, and so does a text in each entry
     * that has none. The laboratory table has rules of its own.
     */
    @Test
    void nothingBelowAnEntryIsLost() throws Exception {
        byte[] cda = Files.readAllBytes(resource("strict-pages/cases/8.2/CDA_TSK_Tervishoiutootajale.xml"));
        List<Element> all = entries(parsed(cda));
        Set<String> seen = new HashSet<>();
        List<Integer> kinds = new ArrayList<>();
        for (int i = 0; i < all.size(); i++) {
            String kind = kind(all.get(i));
            if (!kind.startsWith("/ANA") && seen.add(kind)) kinds.add(i);
        }
        assertTrue(kinds.size() > 100, "kinds: " + kinds.size());
        Set<String> lost = new TreeSet<>();
        for (int i : kinds) {
            org.w3c.dom.Document changed = parsed(cda);
            Element entry = entries(changed).get(i);
            Element relationship = element(changed, "entryRelationship", ""),
                    observation = element(changed, "observation", ""),
                    code = element(changed, "code", ""),
                    value = element(changed, "value", "alumine väärtus");
            code.setAttribute("displayName", "alumine nimi");
            value.setAttributeNS("http://www.w3.org/2001/XMLSchema-instance", "xsi:type", "ST");
            observation.appendChild(code);
            observation.appendChild(value);
            relationship.appendChild(observation);
            entry.appendChild(relationship);
            boolean text = child(entry, "text") == null;
            if (text) entry.appendChild(element(changed, "text", "lisatud tekst"));
            String page = page(serialized(changed)).body().text();
            // A question expects a yes or a no: a text in its place has the words beside its name.
            if (!page.contains("alumine väärtus") && !page.contains("alumine nimi " + WORDS))
                lost.add("result below " + kind(all.get(i)));
            if (text && !page.contains("lisatud tekst")) lost.add("text of " + kind(all.get(i)));
        }
        assertEquals(Set.of(), lost);
    }

    /** The same with an entry that is no observation: its name stands on the page with the words. */
    @ParameterizedTest
    @ValueSource(strings = {"act", "supply", "procedure"})
    void anEntryOfAnotherKindIsNamed(String name) throws Exception {
        byte[] cda = Files.readAllBytes(resource("strict-pages/cases/8.2/CDA_TSK_Tervishoiutootajale.xml"));
        List<Element> all = entries(parsed(cda));
        Set<String> seen = new HashSet<>(), lost = new TreeSet<>();
        for (int i = 0; i < all.size(); i++) {
            String kind = kind(all.get(i));
            if (kind.startsWith("/ANA") || !seen.add(kind)) continue;
            org.w3c.dom.Document changed = parsed(cda);
            Element relationship = element(changed, "entryRelationship", ""),
                    entry = element(changed, name, ""),
                    code = element(changed, "code", "");
            code.setAttribute("displayName", "alumine nimi");
            entry.appendChild(code);
            relationship.appendChild(entry);
            entries(changed).get(i).appendChild(relationship);
            if (!page(serialized(changed)).body().text().contains("alumine nimi")) lost.add(kind);
        }
        assertEquals(Set.of(), lost);
    }

    /** What a prescription or a certificate says beside its diagnosis stands there once, with its name. */
    @Test
    void aTextBesideADiagnosisStandsOnce() throws Exception {
        byte[] cda = Files.readAllBytes(resource("strict-pages/cases/8.2/CDA_TSK_Tervishoiutootajale.xml"));
        List<Element> all = entries(parsed(cda));
        Set<String> seen = new HashSet<>();
        for (int i = 0; i < all.size(); i++) {
            String kind = kind(all.get(i));
            // The entries themselves, not what stands below them.
            if (!kind.matches("/(DRUG|DOC)/[^/]*") || !seen.add(kind)) continue;
            for (String code : List.of("X", "DGN")) {
                org.w3c.dom.Document changed = parsed(cda);
                Element relationship = element(changed, "entryRelationship", ""),
                        observation = element(changed, "observation", ""),
                        name = element(changed, "code", ""),
                        value = element(changed, "value", "palavik");
                name.setAttribute("code", code);
                name.setAttribute("displayName", "Alanimi");
                value.setAttributeNS("http://www.w3.org/2001/XMLSchema-instance", "xsi:type", "ST");
                observation.appendChild(name);
                observation.appendChild(value);
                observation.appendChild(element(changed, "text", "lisatud tekst"));
                relationship.appendChild(observation);
                entries(changed).get(i).appendChild(relationship);
                String page = page(serialized(changed)).body().text();
                assertEquals(2, page.split("palavik", -1).length, kind + code);
                assertEquals(2, page.split("lisatud tekst", -1).length, kind + code);
                if (code.equals("X")) assertTrue(page.contains("Alanimi: palavik, lisatud tekst"), kind);
            }
        }
        assertTrue(seen.size() > 1, seen.toString());
    }

    /** The text of a vaccination with two substances belongs to neither of them. */
    @ParameterizedTest
    @ValueSource(strings = {"8.0", "9.0"})
    void theTextOfAVaccinationWithTwoSubstancesHasItsOwnRow(String version) throws Exception {
        String cda = document(version, "vaccinations");
        int own = cda.lastIndexOf("<entry>", cda.indexOf("Sama päev")), end = cda.indexOf("</entry>", own);
        String entry = cda.substring(own, end);
        var given = java.util.regex.Pattern.compile(
                        "(?s)<entryRelationship\\b[^>]*>(?:(?!</entryRelationship>).)*<substanceAdministration.*?</entryRelationship>")
                .matcher(entry);
        assertTrue(given.find());
        String denied =
                given.group().replace("<substanceAdministration>", "<substanceAdministration negationInd=\"true\">");
        assertFalse(denied.equals(given.group()));
        entry = entry.substring(0, given.start()) + "<text>Talus hästi</text>" + denied
                + entry.substring(given.start());
        List<List<String>> rows = rows(
                cda.substring(0, cda.indexOf("<entry>")) + entry + cda.substring(cda.indexOf("</section>", own) - 8),
                "Immuniseerimise kuupäev");
        assertEquals(
                List.of(
                        List.of("01.01.2021", WORDS, "01.01.2031"),
                        GIVEN,
                        List.of("01.01.2021", "Immuniseerimine: Talus hästi")),
                rows);
    }

    /** A result below a study says what it is of, unless its name is that of the study or says nothing. */
    @Test
    void theResultOfAStudyHasItsName() throws Exception {
        byte[] cda = Files.readAllBytes(resource("strict-pages/cases/8.2/CDA_TSK_Tervishoiutootajale.xml"));
        int study = 0;
        List<Element> all = entries(parsed(cda));
        while (!kind(all.get(study)).startsWith("/PROC")) study++;
        for (String name : List.of("Alanimi", "Uuring")) {
            for (int results = 1; results < 3; results++) {
                org.w3c.dom.Document changed = parsed(cda);
                Element entry = entries(changed).get(study);
                for (Node n = entry.getFirstChild(), next; n != null; n = next) {
                    next = n.getNextSibling();
                    if (n instanceof Element e
                            && Set.of("entryRelationship", "text", "value").contains(e.getLocalName()))
                        entry.removeChild(n);
                }
                for (int i = 0; i < results; i++) {
                    Element relationship = element(changed, "entryRelationship", ""),
                            observation = element(changed, "observation", ""),
                            code = element(changed, "code", "");
                    code.setAttribute("displayName", name);
                    observation.appendChild(code);
                    observation.appendChild(element(changed, "text", "kirjeldus" + i));
                    if (i == 0) {
                        Element value = element(changed, "value", "leid");
                        value.setAttributeNS("http://www.w3.org/2001/XMLSchema-instance", "xsi:type", "ST");
                        observation.appendChild(value);
                    }
                    relationship.appendChild(observation);
                    entry.appendChild(relationship);
                }
                String page = page(serialized(changed)).body().text(),
                        before = name.equals("Uuring") ? "" : name + ": ";
                assertTrue(page.contains("kirjeldus0 " + before + "leid"), page);
                if (results == 2) assertTrue(page.contains(" " + before + "kirjeldus1"), page);
                if (before.isEmpty()) assertFalse(page.contains("Uuring: leid"), page);
            }
        }
    }

    private static final String TSK = "strict-pages/cases/8.2/CDA_TSK_Tervishoiutootajale.xml";

    /** The site of an operation, with a side of its own, stands below its name, as in the other description. */
    @Test
    void anOperationHasItsSite() throws Exception {
        String cda = Files.readString(resource(TSK));
        int at = cda.indexOf("<ns:author>", cda.indexOf("displayName=\"Konhoplastika\""));
        for (var one : java.util.Map.of(
                        "<ns:targetSiteCode code=\"K1\" displayName=\"põlv\"><ns:qualifier><ns:value code=\"V\" displayName=\"vasak\"/></ns:qualifier></ns:targetSiteCode>",
                        " põlv vasak",
                        "<ns:approachSiteCode code=\"K2\"/>",
                        " K2",
                        "<ns:targetSiteCode nullFlavor=\"UNK\"/>",
                        " [ei ole märgitud]",
                        "<ns:targetSiteCode/>",
                        "")
                .entrySet()) {
            String page = page(cda.substring(0, at) + one.getKey() + cda.substring(at))
                    .body()
                    .text();
            assertTrue(
                    page.contains(
                            "Konhoplastika Parem pool Kuumuse kasutamine" + one.getValue() + " Operatsiooni kirjeldus"),
                    one.getKey());
        }
    }

    /** An empty code says no more than none: the text beside it is the name of the diagnosis. */
    @Test
    void aDiagnosisWithoutACodeIsItsText() throws Exception {
        byte[] cda = Files.readAllBytes(resource(TSK));
        List<Element> all = entries(parsed(cda));
        Set<String> seen = new HashSet<>();
        for (int i = 0; i < all.size(); i++) {
            Element code = child(all.get(i), "code");
            if (code == null || !code.getAttribute("code").equals("DGN") || child(all.get(i), "value") == null)
                continue;
            if (!seen.add(kind(all.get(i)))) continue;
            for (String empty : java.util.Arrays.asList(null, "")) {
                org.w3c.dom.Document changed = parsed(cda);
                Element entry = entries(changed).get(i), value = element(changed, "value", "");
                value.setAttributeNS("http://www.w3.org/2001/XMLSchema-instance", "xsi:type", "CD");
                if (empty != null) value.setAttribute("code", empty);
                value.appendChild(element(changed, "originalText", "palavik"));
                entry.replaceChild(value, child(entry, "value"));
                String page = page(serialized(changed)).body().text();
                assertTrue(page.contains("palavik"), kind(all.get(i)) + empty);
                assertFalse(page.contains("- palavik"), kind(all.get(i)) + empty);
            }
        }
        assertTrue(seen.size() > 3, seen.toString());
    }

    /** What is said of the next vaccination has its name and its text. */
    @Test
    void theNextVaccinationHasItsNameAndItsText() throws Exception {
        String cda = Files.readString(resource(TSK)), known = "code=\"171258008\"";
        assertTrue(page(cda).body().text().contains(" Immuniseerimine on lõpetatud."));
        assertFalse(page(cda).body().text().contains("Immuniseerimine lõpetatud: "));
        assertTrue(page(cda.replace(known, "code=\"1\""))
                .body()
                .text()
                .contains("Immuniseerimine lõpetatud: Immuniseerimine on lõpetatud."));
    }

    /** Tumour data and a diagnosis that stand directly in the section of the diagnoses, as in old documents. */
    @Test
    void whatStandsInTheSectionOfTheDiagnosesIsNamed() throws Exception {
        byte[] cda = Files.readAllBytes(resource(TSK));
        org.w3c.dom.Document changed = parsed(cda);
        Element of = null;
        for (Element entry : entries(changed))
            if (of == null && kind(entry).matches(".*/DGN/observation DGN")) of = entry;
        assertTrue(of != null, "a diagnosis of the section");
        Node section = of.getParentNode().getParentNode();
        Element tumour = element(changed, "observation", ""),
                kind = element(changed, "interpretationCode", ""),
                below = element(changed, "entryRelationship", ""),
                act = element(changed, "act", ""),
                name = element(changed, "code", "");
        kind.setAttribute("code", "TNM");
        name.setAttribute("displayName", "alumine nimi");
        act.appendChild(name);
        below.appendChild(act);
        tumour.appendChild(kind);
        tumour.appendChild(below);
        Element text = element(changed, "observation", ""),
                main = element(changed, "interpretationCode", ""),
                value = element(changed, "value", "palavik ilma koodita");
        main.setAttribute("code", "MAIN");
        value.setAttributeNS("http://www.w3.org/2001/XMLSchema-instance", "xsi:type", "ST");
        text.appendChild(main);
        text.appendChild(value);
        for (Element one : List.of(tumour, text)) {
            Element entry = element(changed, "entry", "");
            entry.appendChild(one);
            section.appendChild(entry);
        }
        var page = page(serialized(changed));
        assertTrue(
                page.body().text().contains("alumine nimi " + WORDS),
                page.body().text());
        assertTrue(
                page.select("td").stream().anyMatch(cell -> cell.text().equals("palavik ilma koodita")),
                page.body().text());
    }

    private static Element element(org.w3c.dom.Document document, String name, String text) {
        Element out = document.createElementNS(HL7, name);
        out.setTextContent(text);
        return out;
    }

    private static org.w3c.dom.Document parsed(byte[] cda) throws Exception {
        var factory = DocumentBuilderFactory.newInstance();
        factory.setNamespaceAware(true);
        return factory.newDocumentBuilder().parse(new ByteArrayInputStream(cda));
    }

    private static String serialized(org.w3c.dom.Document document) throws Exception {
        var out = new ByteArrayOutputStream();
        TransformerFactory.newInstance().newTransformer().transform(new DOMSource(document), new StreamResult(out));
        return out.toString(StandardCharsets.UTF_8);
    }

    private static List<Element> entries(org.w3c.dom.Document document) {
        var body =
                (Element) document.getElementsByTagNameNS(HL7, "structuredBody").item(0);
        var all = body.getElementsByTagNameNS(HL7, "*");
        List<Element> out = new ArrayList<>();
        for (int i = 0; i < all.getLength(); i++)
            if (ENTRIES.contains(all.item(i).getLocalName())) out.add((Element) all.item(i));
        return out;
    }

    private static Element child(Element parent, String name) {
        for (Node n = parent.getFirstChild(); n != null; n = n.getNextSibling())
            if (n instanceof Element e && e.getLocalName().equals(name)) return e;
        return null;
    }

    /** Where an entry stands: the codes of its sections and of the entries above it. */
    private static String kind(Element entry) {
        var steps = new ArrayDeque<String>();
        for (Node n = entry;
                n instanceof Element e && !e.getLocalName().equals("structuredBody");
                n = n.getParentNode()) {
            boolean section = e.getLocalName().equals("section");
            if (!section && !ENTRIES.contains(e.getLocalName())) continue;
            Element code = child(e, "code");
            steps.push(
                    (section ? "/" : "/" + e.getLocalName() + " ") + (code == null ? "" : code.getAttribute("code")));
        }
        return String.join("", steps);
    }
}
