package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;
import java.util.regex.Pattern;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.dom.DOMSource;
import javax.xml.transform.stream.StreamResult;
import org.jsoup.Jsoup;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.w3c.dom.Document;
import org.w3c.dom.Element;
import org.w3c.dom.Node;

/**
 * Nothing that an entry says stays on the state of health description for a health professional when the document denies the
 * entry, has cancelled it or does not know it (HTML policy rule 32). Every entry of the cases and of a published
 * sample has each mark once. Every name, value and text of it is a word of its own before, so that a remainder is seen.
 */
class StrictTskTVerdictTest {
    private static final String WORDS = StrictParts.Words.EST.part;
    private static final String NOT_RECORDED = "[ei ole märgitud]";
    private static final Set<String> STATEMENTS =
            Set.of("act", "observation", "substanceAdministration", "procedure", "supply", "encounter", "organizer");
    /** Who, when and where from; these stay. */
    private static final Set<String> SOURCE = Set.of(
            "author", "performer", "informant", "reference", "effectiveTime", "time", "id", "templateId", "statusCode");

    private static final Set<String> FINDINGS = Set.of("SNOR", "TIRED", "BRHALTS", "VMR", "395553001");
    private static final Pattern TOKEN = Pattern.compile("Zq\\d+z");

    private static List<Path> documents(String version) throws Exception {
        Path root = Path.of(StrictTskTVerdictTest.class
                .getResource("/org/helex/forge/cda/xsl/strict-tsk-t/cases/" + version)
                .toURI());
        List<Path> out = new ArrayList<>();
        try (var files = Files.list(root)) {
            files.sorted()
                    .filter(f -> !f.toString().matches(".*(denied|english|russian|less-than|nested-labs|header).*"))
                    .forEach(out::add);
        }
        out.add(root.resolve("../../../strict-pages/cases/" + (version.equals("8.0") ? "8.0" : "8.2")
                        + "/CDA_TSK_Tervishoiutootajale.xml")
                .normalize());
        return out;
    }

    private static Document parse(byte[] cda) throws Exception {
        var factory = DocumentBuilderFactory.newInstance();
        factory.setNamespaceAware(true);
        return factory.newDocumentBuilder().parse(new ByteArrayInputStream(cda));
    }

    private static String page(Document cda) throws Exception {
        var out = new ByteArrayOutputStream();
        TransformerFactory.newInstance().newTransformer().transform(new DOMSource(cda), new StreamResult(out));
        return Jsoup.parse(CdaStylesheets.renderStrict(out.toByteArray(), StrictEvidence.OPTIONS)
                        .html())
                .body()
                .text();
    }

    private static List<Element> statements(Document cda) {
        List<Element> out = new ArrayList<>();
        var all = cda.getElementsByTagNameNS("*", "*");
        for (int i = 0; i < all.getLength(); i++) {
            Element e = (Element) all.item(i);
            // The laboratory table has tests of its own.
            if (STATEMENTS.contains(e.getLocalName()) && !kind(e).startsWith("ANA") && !kind(e).isEmpty()) out.add(e);
        }
        return out;
    }

    private static Element child(Element parent, String name) {
        for (Node n = parent.getFirstChild(); n != null; n = n.getNextSibling())
            if (n instanceof Element e && e.getLocalName().equals(name)) return e;
        return null;
    }

    private static String code(Element e) {
        Element code = child(e, "code");
        return code == null ? "" : code.getAttribute("code");
    }

    /** Where an entry stands: the codes of its sections and of the entries above it, and its own. */
    private static String kind(Element entry) {
        var steps = new ArrayDeque<String>();
        boolean body = false;
        for (Node n = entry; n instanceof Element e; n = n.getParentNode()) {
            if (e.getLocalName().equals("structuredBody")) body = true;
            if (e.getLocalName().equals("section")) steps.push(code(e));
            else if (STATEMENTS.contains(e.getLocalName())) steps.push(e.getLocalName() + " " + code(e));
        }
        return body ? String.join("/", steps) : "";
    }

    private static boolean vaccination(Element e) {
        return kind(e).startsWith("IMM/")
                && (e.getLocalName().equals("substanceAdministration")
                        || kind(e).chars().filter(c -> c == '/').count() == 1);
    }

    /** Gives every name, value and text in an element a word of its own. */
    private static void name(Element e, int[] next, boolean reason) {
        for (String attribute : List.of("displayName", "value", "code")) {
            boolean own = attribute.equals("displayName")
                    || e.getLocalName().equals("value")
                            && !e.getParentNode().getLocalName().equals("qualifier")
                            && !e.getAttribute("value").matches("true|false|0|1");
            if (own && !e.getAttribute(attribute).isBlank()) e.setAttribute(attribute, "Zq" + next[0]++ + "z");
        }
        for (Node n = e.getFirstChild(); n != null; n = n.getNextSibling()) {
            if (n.getNodeType() == Node.TEXT_NODE && !n.getNodeValue().isBlank())
                n.setNodeValue("Zq" + next[0]++ + "z");
            if (!(n instanceof Element c) || SOURCE.contains(c.getLocalName())) continue;
            // Why a vaccination was not given stands on the page, and so does the next one.
            if (reason
                    && (c.getLocalName().equals("text") || c.getLocalName().equals("entryRelationship"))
                    && child(c, "substanceAdministration") == null) continue;
            name(c, next, reason);
        }
    }

    private static Set<String> words(String page) {
        Set<String> out = new TreeSet<>();
        TOKEN.matcher(page).results().forEach(m -> out.add(m.group()));
        return out;
    }

    private static void mark(Element e, String mark) {
        String[] parts = mark.split("=");
        if (parts[0].equals("status")) {
            Element status = child(e, "statusCode");
            if (status == null) {
                status = e.getOwnerDocument().createElementNS(e.getNamespaceURI(), "statusCode");
                Element code = child(e, "code");
                e.insertBefore(status, code == null ? e.getFirstChild() : code.getNextSibling());
            }
            status.setAttribute("code", parts[1]);
        } else if (parts[0].equals("relation")) ((Element) e.getParentNode()).setAttribute("negationInd", parts[1]);
        else e.setAttribute(parts[0], parts[1]);
    }

    private static boolean question(Element e) {
        return e.getLocalName().equals("observation") && FINDINGS.contains(code(e))
                || kind(e).matches(
                                        "DRUG/substanceAdministration [^/]*/encounter [^/]*/substanceAdministration [^/]*/act [^/]*")
                        && !holds(e, "103335007");
    }

    private static int depth(Element e) {
        return (int) kind(e).split("/").length - (kind(e).startsWith("HOSP/") || kind(e).startsWith("AMBS/") ? 3 : 2);
    }

    /** The entries of one depth are marked together: none of them stands within another. */
    /** The description of a period is no question. */
    private static boolean holds(Element e, String code) {
        var all = e.getElementsByTagNameNS("*", "value");
        for (int i = 0; i < all.getLength(); i++)
            if (((Element) all.item(i)).getAttribute("code").equals(code)) return true;
        return false;
    }

    @ParameterizedTest
    @CsvSource({
        "8.0,negationInd=true",
        "9.0,negationInd=true",
        "9.0,negationInd=1",
        "8.0,nullFlavor=UNK",
        "9.0,nullFlavor=UNK",
        "9.0,status= Cancelled",
        "9.0,status=nullified",
        "9.0,relation=true"
    })
    void nothingStaysOfAnEntryThatDoesNotHold(String version, String mark) throws Exception {
        List<String> wrong = new ArrayList<>();
        Set<String> kinds = new TreeSet<>();
        for (Path file : documents(version)) {
            byte[] cda = StrictEvidence.naming(Files.readAllBytes(file), version + "/tsk_t.xsl");
            int deepest = statements(parse(cda)).stream()
                    .mapToInt(StrictTskTVerdictTest::depth)
                    .max()
                    .orElse(-1);
            for (int depth = 0; depth <= deepest; depth++) {
                Document cdaNow = parse(cda);
                List<Element> all = new ArrayList<>();
                for (Element e : statements(cdaNow)) if (depth(e) == depth) all.add(e);
                for (int i = 0; i < all.size(); i++)
                    name(all.get(i), new int[] {1000 * (i + 1)}, vaccination(all.get(i)));
                String before = page(cdaNow);
                Map<Integer, Set<String>> drawn = byEntry(before);
                for (Element e : all) mark(e, mark);
                String after = page(cdaNow);
                Map<Integer, Set<String>> left = byEntry(after);
                int due = 0, unanswered = 0;
                for (int i = 0; i < all.size(); i++) {
                    Element e = all.get(i);
                    boolean question = question(e);
                    if (!drawn.containsKey(i + 1) || question && mark.equals("negationInd=true")) continue;
                    // The end of the vaccinations is written with a negation.
                    if (code(e).equals("171258008") && mark.startsWith("negationInd")) continue;
                    kinds.add(kind(e));
                    if (question && mark.startsWith("nullFlavor")) unanswered++;
                    else due++;
                    Set<String> stays = new TreeSet<>(left.getOrDefault(i + 1, Set.of()));
                    // Of a question its name stays.
                    if (question) stays.removeIf(word -> after.contains(word + ":"));
                    if (!stays.isEmpty())
                        wrong.add(file.getFileName() + " " + kind(e) + " " + stays + " "
                                + context(after, stays.iterator().next()));
                }
                if (count(after, WORDS) < due
                        || unanswered > 0 && count(after, NOT_RECORDED) - count(before, NOT_RECORDED) < unanswered)
                    wrong.add(file.getFileName() + " at depth " + depth + ": " + count(before, WORDS) + " to "
                            + count(after, WORDS) + " for " + due + ", " + unanswered);
            }
        }
        assertEquals("", String.join("\n", wrong));
        assertTrue(kinds.size() > 60, "kinds of entries: " + kinds.size());
    }

    /** The laboratory table is that of the certificate, so a result that does not hold gives way as it does there. */
    @ParameterizedTest
    @CsvSource({
        "8.0,negationInd=true",
        "9.0,negationInd=true",
        "9.0,negationInd=1",
        "9.0,nullFlavor=UNK",
        "9.0,status=cancelled",
        "9.0,status=nullified",
        "9.0,relation=true"
    })
    void aLaboratoryResultThatDoesNotHoldGivesWay(String version, String mark) throws Exception {
        int seen = 0;
        for (Path file : documents(version)) {
            byte[] cda = Files.readAllBytes(file);
            Document document = parse(StrictEvidence.naming(cda, version + "/tsk_t.xsl"));
            List<Element> results = new ArrayList<>();
            var all = document.getElementsByTagNameNS("*", "observation");
            for (int i = 0; i < all.getLength(); i++) {
                Element e = (Element) all.item(i);
                if (!kind(e).startsWith("ANA/") || child(e, "value") == null) continue;
                child(e, "value").setAttribute("value", "" + (70001 + results.size()));
                results.add(e);
            }
            String before = page(document);
            for (Element e : results) mark(e, mark);
            String after = page(document);
            for (int i = 0; i < results.size(); i++) {
                String value = "" + (70001 + i);
                if (!before.contains(value)) continue;
                seen++;
                assertFalse(after.contains(value), file.getFileName() + " " + mark + context(after, value));
            }
        }
        assertTrue(seen > 4, "results: " + seen);
    }

    private static String context(String page, String word) {
        int at = page.indexOf(word);
        return "..." + page.substring(Math.max(0, at - 60), Math.min(page.length(), at + 40)) + "...";
    }

    private static Map<Integer, Set<String>> byEntry(String page) {
        Map<Integer, Set<String>> out = new HashMap<>();
        for (String word : words(page))
            out.computeIfAbsent(Integer.parseInt(word.substring(2, word.length() - 1)) / 1000, i -> new TreeSet<>())
                    .add(word);
        return out;
    }

    private static int count(String page, String words) {
        return page.split(Pattern.quote(words), -1).length - 1;
    }
}
