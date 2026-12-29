package org.helex.forge.cda.xsl;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Deque;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.regex.Pattern;
import org.xml.sax.Attributes;

/**
 * The statements of a document that are no fact by their own marks: denied, cancelled or not known, or a
 * vaccination that was not given (HTML policy rule 32). Most published pages read none of these marks and show the statement as a
 * fact, so what it says gives way to the unprocessable words, wherever the page draws it.
 *
 * <p>This is the only place that decides what counts. {@link StrictMarkedDocument} writes the verdict on each of them as
 * the attribute {@code verdict} in the namespace {@value #NAMESPACE}, for every entry, so that a module which places the
 * words itself asks for the attribute and for no mark of the document.
 */
final class StrictDenied {
    private static final String HL7 = "urn:hl7-org:v3";

    /** The namespace of the verdict. A document cannot give one itself: its own attributes there are taken away. */
    static final String NAMESPACE = "urn:forge-strict";

    static final String DENIED = "denied";
    static final String CANCELLED = "cancelled";
    static final String NOT_GIVEN = "not-given";
    static final String UNKNOWN = "unknown";

    static final Set<String> STATEMENTS =
            Set.of("act", "observation", "substanceAdministration", "procedure", "supply", "encounter", "organizer");

    /** What the page says itself of a statement with the value {@code true} for {@code negationInd}. */
    static final Set<Read> READ = Set.of(
            // The cecum was reached; the photograph of it; an attribute of a tumour.
            new Read("KOLO", "observation", "REACH_CECUM"),
            new Read("KOLO", "act", "168395004"),
            new Read("DGN", "observation", "395553001"),
            new Read("PAT_DGN", "observation", "395553001"),
            // Whether a child was macerated, in the notice of a death.
            new Read("DEATH", "observation", "198901003"),
            new Read("P_DEATH", "observation", "198901003"),
            // Findings of the objective status.
            new Read("OBJFIND", "observation", "SNOR"),
            new Read("OBJFIND", "observation", "TIRED"),
            new Read("OBJFIND", "observation", "BRHALTS"),
            new Read("OBJFIND", "observation", "VMR"),
            // The same in a health certificate.
            new Read("TTPROC", "observation", "SNOR"),
            new Read("TTPROC", "observation", "TIRED"),
            new Read("TTPROC", "observation", "BRHALTS"),
            new Read("TTPROC", "observation", "VMR"),
            // Its reasons for a refusal, by the use that is refused, below the heading "Eitava otsuse põhjendus".
            new Read("REASON", "act", ""),
            // Nursing: a medicine by the time of the day, risks, state of health, habits, services needed.
            new Read("DRUGSCH", "act", "18629005"),
            new Read("RISK_FACTOR", "observation", "432415000"),
            new Read("RISK_FACTOR", "observation", "762988003"),
            new Read("386053000", "observation", "267038008"),
            new Read("386053000", "observation", "300255008"),
            new Read("386053000", "observation", "371825009"),
            new Read("386053000", "observation", "399912005"),
            new Read("HEALTHSTATE", "observation", "300255008"),
            new Read("228272008", "observation", "228366006"),
            new Read("446262006", "observation", "446262006"),
            new Read("REGIME", "observation", "224891009"),
            new Read("REGIME", "observation", "310134006"));

    /** Sections whose statements are bookings, referrals and documents, which say who, when and which. */
    private static final Set<String> PLANS = Set.of("DIR", "REF", "TELCONSULT", "DOC", "ID");

    /**
     * Statements that say a time and nothing else: of a death, of a found body, of a certificate of incapacity, of the
     * next vaccination, of the care of a wound and its result, and of the start of nursing care.
     */
    static final Set<String> TIMES = Set.of(
            "399753006",
            "15355001",
            "DEATHDOC",
            "DEATH",
            "CIW",
            "CIWPER",
            "171279008",
            "370771002",
            "225365006",
            "399423000");

    /** The two questions of the nursing risks for which the page says itself that the answer is not known. */
    private static final Set<String> SAID_UNKNOWN = Set.of("432415000", "762988003");

    /**
     * Whether the page writes yes or no for this statement by its {@code negationInd}. Then it has nothing else to say, and
     * for one of which the document says that it knows nothing the page would write yes.
     */
    static boolean question(Read kind) {
        return READ.contains(kind) && !kind.section().equals("REASON") && !SAID_UNKNOWN.contains(kind.code());
    }

    /** What a dental page answers with "ei": whether the teeth are intact, seen by X-ray and put in order. */
    private static final Set<Read> DENTAL_READ = Set.of(
            new Read("DENTCLINOBS", "observation", "163151002"),
            new Read("DENTCLINOBS", "observation", "251333000"),
            new Read("SUM", "observation", "90910008"));

    /** That an examination was not done; with a reason, some pages have a table for it that says so. */
    private static final String NOT_DONE = "416237000";

    /** Of a statement that was only planned, a stopped or suspended one does not hold. */
    private static final Set<String> PLANNED = Set.of("INT", "RQO", "APT", "ARQ", "PRP", "PRMS");

    /** What was done or given. Without a value it reads as done, so there "not applicable" is no fact either. */
    private static final Set<String> DONE = Set.of("procedure", "substanceAdministration");

    private static final Set<String> VACCINATIONS = Set.of("IMM", "11369-6");

    /** What says in a statement within it to what it applies: an allergy, a contraindication or a vaccination. */
    private static final Set<String> OF_A_SUBSTANCE = Set.of("ALL", "CIND", "IMM");

    /**
     * That the vaccinations have ended. The standard writes it as planned and denied, and the page has its text. So it stays
     * with these marks, but not when it is itself cancelled.
     */
    private static final String END = "171258008";

    /** Whether the date, author and source document of a statement are what it says, so that they do not stay. */
    private static boolean saysItsSource(Read kind) {
        return kind.element().equals("encounter") || PLANS.contains(kind.section()) || TIMES.contains(kind.code());
    }

    /** A kind of statement: the code of its section, its element and its own code. */
    record Read(String section, String element, String code) {}

    /**
     * @param element the place of the statement in the document, counted from 0
     * @param byTrue whether it is denied, and by the value that the pages compare with
     * @param status its own status when that cancels it, in lower case, else null
     * @param otherwise whether it is no fact by a mark that no page reads: another value for a denial, among others
     * @param verdict the first of denied, cancelled, not given and unknown that applies
     * @param explained whether it is an analysis without a result that says what was wrong with the sample
     * @param unanswered whether it is a question whose answer is not known, and has no other mark
     * @param more whether it has a value, a text or a place besides, which gives way then
     * @param undone whether it is only denied, and says why it was not done
     * @param inTable whether the table of an analysis has a row for it, and so for its status
     */
    record Statement(
            int element,
            Read kind,
            boolean byTrue,
            String status,
            boolean otherwise,
            String verdict,
            boolean explained,
            boolean unanswered,
            boolean more,
            boolean undone,
            boolean inTable) {}

    /** An open element of the body. */
    private static final class Open {
        final int element;
        final String name;
        String code = "";
        String status = "";
        String negation;
        String mood = "";
        String unknown = "";
        boolean value;
        /** Whether its value has a name. */
        boolean named;
        /** Whether it is an examination that says why it was not done. */
        boolean undone;
        /** Whether a value in it, at any depth, says something. That of a reference does not count. */
        boolean result;
        /** Whether it has a text or a place of its own. */
        boolean told;
        /** Whether it says what was wrong with a sample. */
        boolean flawed;
        /** The substances named directly below it, and how many of them are no fact. */
        int substances;

        int substancesLost;
        /** How many of these were not given, and are neither denied nor unknown. */
        int substancesNotGiven;
        /** The places of the texts that say something, in it and in the observations below it. */
        final List<Integer> written = new ArrayList<>();
        /** Those of its own. */
        final List<Integer> texts = new ArrayList<>();
        /** The first element directly in it that holds one of the others, or -1. */
        int holds = -1;
        /** Whether it has a result that says something, not counting what is withdrawn in it. */
        boolean answered;
        /** Of a value: its unit, and the number that it has in an attribute, or null. */
        String unit = "";

        String number;
        /** Of a value: whether it has limits or the parts of a ratio in it, and whether it has anything else there. */
        boolean range;

        boolean more;
        /** Its values, those of the observations below it, and those that are the result of the analysis itself. */
        final List<Integer> values = new ArrayList<>();

        final List<Integer> below = new ArrayList<>();
        final List<Integer> itself = new ArrayList<>();
        /** The place of its code, and the name that this gives. */
        int coded = -1;

        String codeName = "";
        /** The places of the names in other lists that its code gives. */
        final List<Integer> translated = new ArrayList<>();
        /** The place of the original text of its code, and what it says. */
        int original = -1;

        final StringBuilder originalText = new StringBuilder();
        /** The place of its first value that has a name. */
        int valued = -1;
        /** Whether this is a diagnosis: a value of a list of diseases. */
        boolean diagnosis;
        /** Whether a result directly in this analysis is only planned. */
        boolean resultPlanned;
        /** Whether its sample has a name, which is that of a parameter in the oldest documents. */
        boolean sampled;

        int sample = -1;
        /** The place of the text of this section when it says something, or -1; and whether this is such a text. */
        int text = -1;

        boolean said;
        /** The place of the method of a procedure. */
        int method = -1;

        Open(int element, String name) {
            this.element = element;
            this.name = name;
        }
    }

    private final Deque<Open> open = new ArrayDeque<>();
    private final List<Statement> statements = new ArrayList<>();
    private final Map<Integer, String> verdicts = new HashMap<>();
    /** The values of the laboratory results that were stopped, each with whether it is the first of its result. */
    private final Map<Integer, Boolean> stopped = new HashMap<>();

    private final Set<Integer> first = new HashSet<>();
    /** Of several status codes the last of these counts: what one of them withdraws does not hold. */
    private static final List<String> ENDED = List.of("held", "aborted", "cancelled", "nullified");

    /** The ids of the narrative that a statement refers to, by the statements that are open there. */
    private final Map<String, Set<Integer>> references = new HashMap<>();

    void start(int element, String uri, String name, Attributes attributes) {
        Open one = new Open(element, HL7.equals(uri) ? name : "");
        Open parent = open.peek();
        for (int i = 0; i < attributes.getLength(); i++)
            if (NAMESPACE.equals(attributes.getURI(i))) verdicts.put(element, "");
        if (StrictLostMarks.isDeleted(one.name, attributes) && inTextOfALaboratoryEntry()) deleted.add(element);
        if (parent != null && !one.name.isEmpty()) {
            if (one.name.equals("code") && parent.code.isEmpty()) parent.code = value(attributes, "code");
            if (one.name.equals("code") && parent.coded < 0) {
                parent.coded = element;
                parent.codeName = value(attributes, "displayName");
            }
            if (parent.name.equals("code")
                    && Set.of("originalText", "translation").contains(one.name)) {
                Open above = open.stream().skip(1).findFirst().orElse(null);
                if (above == null || above.coded != parent.element) above = new Open(-1, "");
                if (one.name.equals("translation")) above.translated.add(element);
                else if (above.original < 0) above.original = element;
            }
            if (one.name.equals("code") && open.size() == 1) codes.add(value(attributes, "code"));
            if (one.name.equals("methodCode") && parent.method < 0) parent.method = element;
            if (one.name.equals("statusCode")) {
                // Without any space or invisible character, also inside: one that nobody sees may not make it valid.
                String status = StrictHtmlReconstructor.asciiLower(value(attributes, "code"))
                        .replaceAll("[\\s\\p{Z}\\p{Cf}]", "");
                if (parent.status.isEmpty() || ENDED.indexOf(status) > ENDED.indexOf(parent.status))
                    parent.status = status;
            }
            if (one.name.equals("reference") && value(attributes, "value").startsWith("#"))
                for (Open round : open)
                    if (STATEMENTS.contains(round.name))
                        references
                                .computeIfAbsent(value(attributes, "value").substring(1), id -> new HashSet<>())
                                .add(round.element);
        }
        if (open.size() == 1 && one.name.equals("templateId")) {
            String type = value(attributes, "extension");
            // The stylesheets read the first extension that there is, also when an earlier template has none.
            if (version == null && attributes.getValue("", "extension") != null) {
                version = type.isEmpty() ? "" : type.substring(type.length() - 1);
                number = type.substring(type.lastIndexOf('.') + 1).strip();
            }
            if (type.startsWith(TYPE) && type.length() >= TYPE.length() + 3) {
                type = type.substring(TYPE.length(), TYPE.length() + 3);
                consent |= CONSENTS.contains(type);
                certificate |= CERTIFICATES.contains(type);
            }
        }
        // A text that only points to a part of the section's text says that part.
        if (one.name.equals("reference")
                && parent != null
                && parent.name.equals("text")
                && !value(attributes, "value").isBlank()) parent.said = true;
        // The place of a finding says that there is one.
        if (one.name.equals("targetSiteCode") && parent != null) parent.told |= says(attributes);
        if (one.name.equals("code")
                && parent != null
                && parent.name.equals("specimenPlayingEntity")
                && !value(attributes, "displayName").isBlank())
            open.stream().filter(o -> STATEMENTS.contains(o.name)).findFirst().ifPresent(o -> {
                o.sampled = true;
                if (o.sample < 0) o.sample = element;
            });
        if (one.name.equals("value")) {
            if (parent != null && parent.name.equals("observation")) {
                if (parent.values.isEmpty()) first.add(element);
                parent.values.add(element);
            }
            one.value = says(attributes);
            one.unit = value(attributes, "unit").strip();
            one.number = value(attributes, "value").strip();
            if (parent != null
                    && parent.valued < 0
                    && !value(attributes, "displayName").isBlank()) {
                parent.valued = element;
                parent.diagnosis = value(attributes, "codeSystem").startsWith(DISEASES);
            }
            if (parent != null)
                parent.named |= !value(attributes, "displayName").isBlank();
        }
        // A relation can be denied as well.
        one.negation = attributes.getValue("", "negationInd");
        one.mood = value(attributes, "moodCode");
        one.unknown = value(attributes, "nullFlavor").strip();
        if (parent != null && parent.name.equals("value")) {
            parent.value = true;
            if (LIMITS.contains(one.name)) parent.range = true;
            else parent.more = true;
        }
        if (name.equals("value")
                && parent != null
                && parent.name.isEmpty()
                && !value(attributes, "displayName").isBlank()) one.flawed = true;
        open.push(one);
    }

    /** The text of an element. */
    void text(char[] text, int start, int length) {
        Open one = open.peek();
        if (one == null || new String(text, start, length).isBlank()) return;
        for (Open round : open) if (round.name.equals("text")) round.said = true;
        if (one.name.equals("value")) {
            one.value = true;
            one.more = true;
        }
        if (one.name.equals("originalText"))
            for (Open round : open) if (round.original == one.element) round.originalText.append(text, start, length);
        if (Set.of("text", "targetSiteCode", "originalText").contains(one.name)) one.told = true;
    }

    void end() {
        Open one = open.pop();
        Open parent = open.peek();
        if (one.name.equals("text") && one.said && parent != null && parent.name.equals("section") && parent.text < 0)
            parent.text = one.element;
        if (one.name.equals("value") && one.value && parent != null) parent.value = true;
        read(one, parent);
        if (one.name.equals("originalText") && parent != null && parent.name.equals("targetSiteCode"))
            parent.told |= one.told;
        if (Set.of("text", "targetSiteCode").contains(one.name) && one.told && parent != null) parent.told = true;
        if (parent != null && !one.name.equals("referenceRange")) {
            parent.result |= one.result || one.name.equals("value") && one.value;
            parent.flawed |= one.flawed;
        }
        if (!STATEMENTS.contains(one.name)) return;
        String section = null;
        Open above = null;
        String path = "";
        for (Open round : open) {
            if (STATEMENTS.contains(round.name)) path = round.name + " " + path;
            if (above == null && STATEMENTS.contains(round.name)) above = round;
            if (section == null && round.name.equals("section")) section = round.code;
        }
        if (section == null) return;
        if (LABORATORY.contains(section)) stopped(one, above);
        Read kind = new Read(section, one.name, section.equals("REASON") ? "" : one.code);
        boolean direct = parent.name.equals("entry");
        boolean substance = one.name.equals("substanceAdministration");
        String status = one.status;
        boolean end = one.code.equals(END),
                withdrawn = Set.of("cancelled", "nullified").contains(status);
        boolean denied = denies(one.negation) && !(end && one.negation.equals("true"));
        boolean byTrue = denied && one.negation.equals("true");
        // A stopped or suspended booking or referral does not hold; a medicine or an examination was at least begun.
        boolean booked = Set.of("DIR", "REF").contains(section)
                || one.name.equals("encounter") && one.code.equals("NXT")
                || PLANNED.contains(one.mood) && !substance && !end;
        boolean cancelled = withdrawn || booked && Set.of("aborted", "held").contains(status);
        boolean notGiven = VACCINATIONS.contains(section)
                && (substance || direct && one.name.equals("procedure"))
                && (!one.mood.isEmpty() && !one.mood.equals("EVN")
                        || Set.of("aborted", "held", "suspended", "new").contains(status));
        boolean unknown = !one.unknown.isEmpty()
                && !(READ.contains(kind) && SAID_UNKNOWN.contains(kind.code()))
                && (!Set.of("NA", "NI").contains(one.unknown)
                        || one.value
                        || question(kind)
                        || DONE.contains(one.name));
        boolean relation = !STATEMENTS.contains(parent.name) && denies(parent.negation);
        boolean emptied = direct
                && OF_A_SUBSTANCE.contains(section)
                && Set.of("observation", "procedure").contains(one.name)
                && one.substances > 0
                && one.substances == one.substancesLost;
        notGiven |= emptied && section.equals("IMM") && one.substancesNotGiven == one.substancesLost;
        boolean unanswered = unknown && question(kind) && !(denied && !byTrue || cancelled || relation);
        boolean otherwise = denied && !byTrue || notGiven || unknown || relation || emptied;
        if (denied || cancelled || otherwise) {
            String verdict = cancelled ? CANCELLED : unknown ? UNKNOWN : notGiven ? NOT_GIVEN : DENIED;
            if ((denied || relation) && !unanswered) verdict = DENIED;
            verdicts.put(one.element, verdict);
            sections.put(
                    one.element,
                    open.stream().filter(round -> round.name.equals("section")).toList());
            statements.add(new Statement(
                    one.element,
                    kind,
                    byTrue,
                    cancelled ? status : null,
                    otherwise,
                    verdict,
                    one.flawed && !one.result,
                    unanswered,
                    one.result || one.told,
                    one.undone && !(cancelled || notGiven || unknown || relation || emptied),
                    ROWS.contains(path + one.name) && !one.code.equals("ANA")));
            if (substance && above != null && verdict.equals(NOT_GIVEN)) above.substancesNotGiven++;
        }
        if (!(denied || cancelled || otherwise)) state(one, above, section, direct);
        // The reason counts only when it holds itself.
        if (one.name.equals("observation")
                && one.code.equals(NOT_DONE)
                && one.named
                && above != null
                && !(denied || cancelled || otherwise)) above.undone |= section.equals("KOLO");
        if (substance && above != null) {
            above.substances++;
            if (denied || cancelled || otherwise) above.substancesLost++;
        }
    }

    /**
     * What a page would show as done although it was only planned, or not finished (HTML policy rule 34): the words that
     * follow its name, by the place of the element that gives the name. The places in a general page are apart, since that
     * page lists findings and visits by itself.
     */
    private final Map<Integer, State> named = new HashMap<>();

    private final Map<Integer, State> namedElsewhere = new HashMap<>();

    /** What is said after a name. */
    private record State(boolean planned, boolean stopped) {
        private String in(StrictParts.Words words) {
            return " (" + (planned ? words.planned : "") + (planned && stopped ? ", " : "")
                    + (stopped ? words.stopped : "") + ")";
        }
    }

    /** The sections of examinations, which also stand as observations; an operation or an analysis is a procedure. */
    private static final Set<String> EXAMINATIONS =
            Set.of("PROC", "RG_PROC", "PAT_PROC", "KOLO", "ENDO", "TTPROC", "RX", "PHYS", "MANTOUX");

    /** Sections whose procedures are planned by nature: bookings, referrals, orders and an operation to come. */
    private static final Set<String> TO_COME =
            Set.of("DIR", "DIR_SERVICE", "REF", "BKG", "INT_SUR", "REGIME", "NURSE_SUM");

    /** Findings of which the page shows the name; of any other observation it shows the value. */
    private static final Set<String> NAMED_FINDINGS = Set.of("OBJFIND");

    /** The lists of diseases, of which the national one of each kind and version has a number of its own below. */
    private static final String DISEASES = "1.3.6.1.4.1.28284.6.2.1.13.";

    /** The preventive treatment in the notice of an infection, of which the page says itself that it was stopped. */
    private static final String PREVENTIVE = "171074006";

    private void state(Open one, Open above, String section, boolean direct) {
        if (VACCINATIONS.contains(section)) return;
        boolean laboratory = LABORATORY.contains(section);
        boolean procedure = one.name.equals("procedure"), observation = one.name.equals("observation");
        String mood = StrictHtmlReconstructor.asciiLower(one.mood).replaceAll("[\\s\\p{Z}\\p{Cf}]", "");
        boolean planned =
                !TO_COME.contains(section) && (!mood.isEmpty() && !mood.equals("evn") || one.status.equals("new"));
        if (laboratory && observation && (planned || one.resultPlanned)) {
            boolean nameless = one.code.equals("ANA")
                    || one.codeName.isBlank() && one.originalText.toString().isBlank();
            // In the oldest documents the sample has the name of the parameter; else a result has that above it.
            if (one.sampled) named.put(one.sample, new State(true, false));
            else if (nameless && above != null) above.resultPlanned = true;
            if (nameless) return;
        }
        boolean examination = procedure || observation && (laboratory || direct && EXAMINATIONS.contains(section));
        planned = examination && (planned || one.resultPlanned);
        // The laboratory tables say themselves what was stopped.
        boolean stopped = one.status.equals("aborted") && !laboratory && !one.code.equals(PREVENTIVE);
        if (!planned && !stopped || !(examination || observation || one.name.equals("encounter"))) return;
        // The general page lists the other statements by name with the word, but its table of diagnoses has only the
        // value.
        Map<Integer, State> after = examination || one.diagnosis ? named : namedElsewhere;
        var word = new State(planned, stopped);
        if (!examination && observation && !NAMED_FINDINGS.contains(section) && one.valued >= 0) {
            after.put(one.valued, word);
            return;
        }
        if (one.coded < 0) return;
        // Of pathology, from document version 7 on, the page has only the name in the list of services. So has the
        // summary for a provider of each examination that is an observation.
        if (observation && Set.of("PAT_PROC", "PROC").contains(section))
            for (Integer translation : one.translated) after.put(translation, word);
        // Of what was done during a colonoscopy the page has only how.
        if (procedure && !direct && section.equals("KOLO") && one.method >= 0) {
            after.put(one.method, word);
            return;
        }
        String original = one.originalText.toString();
        // Some pages show the original text only where it differs from the name, so equal ones stay equal.
        if (!one.codeName.isBlank() || original.isBlank()) after.put(one.coded, word);
        // Most pages leave out an original text; the general page takes it for the name.
        else namedElsewhere.put(one.coded, word);
        if (one.original >= 0
                && (one.codeName.isBlank() && !original.isBlank()
                        || alike(one.codeName).equals(alike(original)))) after.put(one.original, word);
    }

    private static String alike(String text) {
        return text.replaceAll("\\s", "").toUpperCase(java.util.Locale.ROOT);
    }

    /** The words that follow a name on the page of this entry, by the place of the element that gives the name. */
    Map<Integer, String> named(StrictCatalogue.Entry entry, StrictParts.Words words) {
        // The dental pages and those of a resuscitation say it themselves.
        if (entry.modules().contains("strict/dental.xsl")
                || entry.modules().contains("strict/controls-resuscitation.xsl")) return Map.of();
        Map<Integer, State> all = new HashMap<>(named);
        // The general page lists the others itself.
        if (entry.modules().stream().noneMatch(m -> m.startsWith("strict/controls-main")))
            namedElsewhere.forEach(all::putIfAbsent);
        Map<Integer, String> after = new HashMap<>();
        all.forEach((place, state) -> after.put(place, state.in(words)));
        return after;
    }

    /** The sections with a table of laboratory results: those of a patient, of a mother and of a newborn child. */
    private static final Set<String> LABORATORY = Set.of("ANA", "MANA", "BANA");

    /**
     * Notes the values of a result that was stopped, by its own status or that of its parameter; that of an analysis
     * counts for its own result alone, and the results of its parameters stay.
     */
    private void stopped(Open one, Open above) {
        boolean result = one.name.equals("observation");
        if (one.status.equals("aborted"))
            for (List<Integer> values : result ? List.of(one.values, one.below) : List.of(one.itself))
                for (Integer value : values) stopped.put(value, first.contains(value));
        if (!result || above == null) return;
        if (above.name.equals("observation")) above.below.addAll(one.values);
        else if (one.code.equals("ANA") && !one.sampled) {
            above.itself.addAll(one.values);
            above.itself.addAll(one.below);
        }
    }

    /**
     * What stands in place of a value of the laboratory: the number and the unit of a reference that is one number alone;
     * and the texts that a value stands before.
     */
    private final Map<Integer, String> numbers = new HashMap<>();

    /** What stands there for a number of which no line can say all that the document says: the words, in its place. */
    static final String UNREADABLE = "\0";

    /** The parts of a value that is a range or a ratio. */
    private static final Set<String> LIMITS = Set.of("low", "high", "numerator", "denominator");

    /** The parts of the texts of a laboratory entry that the document marks as deleted. */
    private final Set<Integer> deleted = new HashSet<>();

    /**
     * These parts, by their place in the document. The page has the words there, as in the text of a section: without
     * them a table would show such a text as a live one.
     */
    Set<Integer> deleted() {
        return Set.copyOf(deleted);
    }

    private boolean inTextOfALaboratoryEntry() {
        Open inside = null;
        boolean text = false, entry = false;
        for (Open round : open) {
            text |= inside != null && inside.name.equals("text") && !round.name.equals("section");
            entry |= round.name.equals("entry");
            if (round.name.equals("section") && LABORATORY.contains(round.code)) return text && entry;
            inside = round;
        }
        return false;
    }

    private final Set<Integer> unread = new HashSet<>();
    /** The texts of an observation that has a place for a result itself. */
    private final Set<Integer> beside = new HashSet<>();

    /**
     * Notes what no laboratory table reads as it is written (HTML policy rule 28): a reference that is one number and no
     * range, which stands there as a text, and a parameter that has a text and no result. That text can be the result or
     * a remark on one that is missing, and nothing in the document says which. A reference whose number has another one
     * in it, as in another unit, or a reason why it is not known, is not shown by its number alone.
     */
    private void read(Open one, Open parent) {
        if (parent == null || open.stream().noneMatch(o -> o.name.equals("section") && LABORATORY.contains(o.code)))
            return;
        if (one.name.equals("value") && parent.name.equals("observationRange")) {
            if (!one.number.isEmpty() && !one.range)
                numbers.put(
                        one.element,
                        one.more || !one.unknown.isEmpty()
                                ? UNREADABLE
                                : (one.number + " " + (one.unit.equals("1") ? "" : one.unit)).strip());
            return;
        }
        if (open.stream().anyMatch(o -> o.name.equals("referenceRange"))) return;
        // What is withdrawn gives way alone: it is no result, and its text is none beside the others.
        if (withdrawn(one)) return;
        parent.answered |= one.answered || one.name.equals("value") && one.value;
        if (parent.name.equals("observation")) {
            if (one.name.equals("text") && one.said) {
                parent.written.add(one.element);
                parent.texts.add(one.element);
            }
        }
        // No table has a cell for what stands deeper than below the parameter, so the value stands in the place that
        // has one.
        if (one.name.equals("observation")
                && one.values.isEmpty()
                && one.texts.isEmpty()
                && one.holds >= 0
                && open.stream().filter(o -> o.name.equals("observation")).count() == 1) {
            one.written.clear();
            one.written.add(one.holds);
        }
        if (!one.name.equals("text") && !one.name.equals("value")) {
            parent.written.addAll(one.written);
            if (!one.written.isEmpty() && parent.holds < 0) parent.holds = one.element;
        }
        if (one.name.equals("observation") && !one.values.isEmpty()) beside.addAll(one.texts);
        // Of the parameter as a whole: an observation that stands in no other one.
        if (!one.name.equals("observation") || open.stream().anyMatch(o -> o.name.equals("observation"))) return;
        if (one.answered || one.written.isEmpty() || open.stream().anyMatch(StrictDenied::withdrawn)) return;
        for (Integer text : one.written) if (!beside.contains(text)) unread.add(text);
    }

    /**
     * Whether this statement gives way as a whole, with what stands in it. One that was stopped does not, nor an observation
     * of which only nothing is known: a text in it is shown, and its result needs the words.
     */
    private static boolean withdrawn(Open one) {
        return STATEMENTS.contains(one.name)
                && (denies(one.negation)
                        || Set.of("cancelled", "nullified").contains(one.status)
                        || !one.unknown.isEmpty()
                                && !(one.name.equals("observation")
                                        && Set.of("NA", "NI").contains(one.unknown)));
    }

    /**
     * The texts of the laboratory in a parameter that has no result, by their place in the document, but for those with a
     * value beside them that says so: the page gets a value before each that says no more than that it cannot be read. Of a
     * text that stands deeper than below the parameter it is the element directly there that holds it.
     */
    Set<Integer> unread() {
        return Set.copyOf(unread);
    }

    /**
     * What stands in place of a value of the laboratory on the page of this entry: "" for one that is left out, and
     * {@link #UNREADABLE} for one that has the words.
     *
     * @param word the word for a result that was stopped
     */
    Map<Integer, String> instead(StrictCatalogue.Entry entry, String word) {
        Map<Integer, String> instead = new HashMap<>(numbers);
        stopped(entry).forEach((value, first) -> instead.put(value, first ? word : ""));
        return instead;
    }

    /**
     * The verdict on each statement that has one, by its place in the document; empty for an element on which the document
     * wrote one itself, and which has none.
     */
    Map<Integer, String> verdicts() {
        return Map.copyOf(verdicts);
    }

    /** Where the statements stand that have a row of their own in the table of {@code strict/labs.xsl}. */
    private static final Set<String> ROWS = Set.of(
            "procedure",
            "procedure observation",
            "procedure procedure",
            "procedure observation procedure",
            "procedure procedure procedure");

    private static boolean denies(String negation) {
        return negation != null && !Set.of("false", "0").contains(negation.strip());
    }

    /** Whether the attributes of a value say something. */
    private static boolean says(Attributes attributes) {
        return !value(attributes, "value").isBlank()
                || !value(attributes, "code").isBlank();
    }

    private static String value(Attributes attributes, String name) {
        String value = attributes.getValue("", name);
        return value == null ? "" : value;
    }

    /** The statements whose content gives way on the page of this entry, each with whether its date and source do too. */
    Map<Integer, Boolean> givingWay(StrictCatalogue.Entry entry) {
        Map<Integer, Boolean> elements = new HashMap<>();
        if (will(entry)) return elements;
        for (Statement s : statements) {
            if (ownWay(entry, s)) continue;
            if (s.undone() && literals(entry).contains(NOT_DONE)) continue;
            if (s.unanswered() && !s.more()) continue;
            boolean denialRead = s.byTrue() && READ.contains(s.kind());
            boolean statusRead = "nullified".equals(s.status())
                    && s.kind().section().equals("ANA")
                    && !oldestTable(entry)
                    && (s.inTable() && showsStatus(entry) || s.explained() && REASON_SHOWN.contains(entry.name()));
            if (s.otherwise() || s.byTrue() && !denialRead || s.status() != null && !statusRead)
                elements.put(s.element(), saysItsSource(s.kind()));
        }
        return elements;
    }

    /**
     * The questions whose answer is not known, by their place in the document. In the place of the answer the page says
     * that it is not recorded. The question stays, but a value or a text that it has all the same gives way.
     */
    Set<Integer> unanswered(StrictCatalogue.Entry entry) {
        Set<Integer> elements = new HashSet<>();
        if (!will(entry))
            for (Statement s : statements) if (s.unanswered() && !ownWay(entry, s)) elements.add(s.element());
        return elements;
    }

    /** The sections round each statement, also those over its own. */
    private final Map<Integer, List<Open>> sections = new HashMap<>();

    /**
     * The texts of the sections that hold a statement which gives way, by their place in the document, each with whether
     * one of these is denied or cancelled; else the document knows nothing of it. The text can still tell it as a fact, so
     * the page says above it that it is as in the document (HTML policy rule 32). The general page, the ambulance card and a
     * declaration of will say it themselves.
     */
    Map<Integer, Boolean> texts(StrictCatalogue.Entry entry) {
        Map<Integer, Boolean> texts = new HashMap<>();
        if (will(entry)
                || entry.modules().stream()
                        .anyMatch(m ->
                                m.startsWith("strict/controls-main") || m.equals("strict/controls-resuscitation.xsl")))
            return texts;
        Set<Integer> givingWay = givingWay(entry).keySet();
        boolean dental = entry.modules().contains("strict/dental.xsl");
        for (Statement s : statements) {
            boolean read = s.byTrue()
                    && !s.otherwise()
                    && s.status() == null
                    && (READ.contains(s.kind()) || dental && DENTAL_READ.contains(s.kind()));
            if (dental && read) continue;
            if (s.unanswered() || !givingWay.contains(s.element()) && !(ownWay(entry, s) && !read)) continue;
            for (Open section : sections.get(s.element()))
                if (section.text >= 0) texts.merge(section.text, !s.verdict().equals(UNKNOWN), Boolean::logicalOr);
        }
        return texts;
    }

    /** The laboratory table of {@code tsk_t.xsl} is the shared one, which its own module does not draw. */
    private boolean ownWay(StrictCatalogue.Entry entry, Statement s) {
        return entry.modules().stream().anyMatch(OWN_WAY::contains)
                && !(s.kind().section().equals("ANA")
                        && entry.modules().stream().anyMatch(m -> m.startsWith("strict/controls-tsk-t")));
    }

    /**
     * Whether the page draws the document as a declaration of will. Its rules look for a decision that contradicts
     * another one everywhere in it, so no refusal may be taken from their sight, wherever it stands.
     */
    private boolean will(StrictCatalogue.Entry entry) {
        return consent
                && !certificate
                && entry.modules().stream().anyMatch(m -> m.startsWith("strict/controls-declaration"));
    }

    /** The declarations of will, for which rules 9a to 9j decide: on organs, a body, blood, and the sharing of data. */
    private static final Set<String> CONSENTS = Set.of("265", "266", "267", "270", "298");

    /** The certificates that the same page draws; it asks for them first, so one with both types is no declaration. */
    private static final Set<String> CERTIFICATES = Set.of("249", "250", "251");

    private static final String TYPE = "1.3.6.1.4.1.28284.6.1.1.";
    private boolean consent;
    private boolean certificate;

    /** The modules that find the denied and cancelled statements of their pages themselves, and name some of them. */
    private static final Set<String> OWN_WAY = Set.of(
            "strict/controls-main.xsl",
            "strict/controls-main-7.0.xsl",
            "strict/controls-resuscitation.xsl",
            "strict/controls-tsk-t.xsl",
            "strict/controls-tsk-t-8.0.xsl",
            "strict/controls-withheld.xsl",
            "strict/dental.xsl");

    /**
     * The answers whose table has a line "Proovimaterjali mitteadekvaatsuse põhjus" below an analysis. The published answer
     * has a rejected analysis there without a result, and the line says why.
     */
    private static final Set<String> REASON_SHOWN = Set.of("6.0/vastusSaatekirjale.xsl", "7.0/vastusSaatekirjale.xsl");

    /**
     * The pages that draw another laboratory table, which says nothing of a status, when the last digit of the document's
     * template is below this. The stylesheets look at that digit too, so version 10 counts as 0. In the referrals it is
     * the table of the narrative.
     */
    private static final Map<String, Integer> OLDEST_TABLE = Map.of(
            "8.0/saatekiri.xsl", 3,
            "8.1/saatekiri.xsl", 3,
            "8.2/saatekiri.xsl", 3,
            "8.1/paevaravi.xsl", 4,
            "9.0/paevaravi.xsl", 4);

    /** The referrals for which {@code saatekiri.xsl} 9.0 draws the table of the narrative, by the code of the document. */
    private static final Set<String> NARRATIVE_TABLE = Set.of("63.5", "63.6", "63.7");

    /** The last character of the document's first template that has an extension. */
    private String version;

    /** What stands after its last point. */
    private String number = "";

    /** The codes of the document itself. */
    private final Set<String> codes = new HashSet<>();

    /**
     * The values in whose place an older laboratory table says that the result was stopped. The table of
     * {@code strict/labs.xsl} reads the status itself, and that of a narrative reads no result.
     */
    private Map<Integer, Boolean> stopped(StrictCatalogue.Entry entry) {
        // The general page and the older descriptions of the state of health have their own table, which ignores the
        // status.
        if (entry.modules().contains("strict/controls-tsk-units.xsl")
                || entry.modules().contains("strict/controls-main.xsl")
                || entry.modules().contains("strict/controls-main-7.0.xsl")) return Map.copyOf(stopped);
        boolean digit = version != null && version.matches("[0-9]");
        boolean older = entry.modules().contains("strict/units.xsl")
                && (!showsStatus(entry)
                        || oldestTable(entry)
                        || entry.name().endsWith("/synniepikriis.xsl") && digit && Integer.parseInt(version) < 4
                        // These answers read the whole number of the version, so 10 is not 0.
                        || entry.name().endsWith("/vastusSaatekirjale.xsl") && number.matches("0*[0-2]"));
        boolean narrative = entry.name().endsWith("/saatekiri.xsl")
                && (showsStatus(entry) || digit && Integer.parseInt(version) < 3);
        return older && !narrative ? Map.copyOf(stopped) : Map.of();
    }

    private boolean oldestTable(StrictCatalogue.Entry entry) {
        if (entry.name().equals("9.0/saatekiri.xsl")) return codes.stream().anyMatch(NARRATIVE_TABLE::contains);
        return version != null
                && version.matches("[0-9]")
                && Integer.parseInt(version) < OLDEST_TABLE.getOrDefault(entry.name(), 0);
    }

    /** The table of {@code strict/labs.xsl} gives the status of an analysis in words. */
    private static boolean showsStatus(StrictCatalogue.Entry entry) {
        return entry.modules().stream().anyMatch(m -> m.startsWith("strict/labs"));
    }

    /** The ids of the narrative that only these statements refer to. */
    Set<String> ids(Set<Integer> givingWay) {
        Set<String> ids = new HashSet<>();
        references.forEach((id, by) -> {
            if (by.stream().anyMatch(givingWay::contains)) ids.add(id);
        });
        return ids;
    }

    private static final Pattern LITERAL = Pattern.compile("'([^'<>&]*)'");
    private static final Map<String, Set<String>> LITERALS = new ConcurrentHashMap<>();

    /**
     * The texts that the stylesheets of an entry name. A code among them can decide what the page draws, so it stays: without
     * it the page would leave the statement out and not say so.
     */
    static Set<String> literals(StrictCatalogue.Entry entry) {
        return LITERALS.computeIfAbsent(entry.name(), name -> {
            Set<String> literals = new HashSet<>();
            for (String path : entry.resources().keySet())
                if (path.endsWith(".xsl"))
                    try (InputStream in = CdaStylesheets.class.getResourceAsStream(CdaStylesheets.XSL_ROOT + path)) {
                        if (in == null) continue;
                        var found = LITERAL.matcher(new String(in.readAllBytes(), StandardCharsets.UTF_8));
                        while (found.find()) literals.add(found.group(1));
                    } catch (IOException ex) {
                        throw new UncheckedIOException(ex);
                    }
            return Set.copyOf(literals);
        });
    }
}
