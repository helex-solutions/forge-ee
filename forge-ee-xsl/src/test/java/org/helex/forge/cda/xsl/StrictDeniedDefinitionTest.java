package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.*;

import java.io.StringReader;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.xml.sax.Attributes;
import org.xml.sax.InputSource;
import org.xml.sax.helpers.DefaultHandler;

/** What counts as denied, cancelled, unknown or not given (HTML policy rule 32). */
class StrictDeniedDefinitionTest {
    private static final String PAGE = "8.1/ambulatoorne.xsl", OLD = "7.0/ambulatoorne.xsl";

    /** Whether the statement with the id gives way, alone or with others, on the page of this entry. */
    private static boolean givesWay(String entry, String type, String section, String statement) throws Exception {
        return read(
                type,
                section,
                statement,
                (denied, place) ->
                        denied.givingWay(StrictCatalogue.pinned().entry(entry)).containsKey(place));
    }

    private interface Question<T> {
        T ask(StrictDenied denied, int place);
    }

    private static <T> T read(String type, String section, String statement, Question<T> question) throws Exception {
        String cda = "<ClinicalDocument xmlns='urn:hl7-org:v3'><templateId extension='" + type
                + "'/><component><structuredBody><component><section><code code='" + section + "'/>"
                + (statement.startsWith("<entry") ? statement : "<entry>" + statement + "</entry>")
                + "</section></component></structuredBody></component></ClinicalDocument>";
        StrictDenied denied = new StrictDenied();
        int[] place = {-1, -1};
        var reader = StrictXml.reader(null);
        reader.setContentHandler(new DefaultHandler() {
            @Override
            public void startElement(String uri, String name, String qName, Attributes attributes) {
                place[0]++;
                if (attributes.getValue("ID") != null) place[1] = place[0];
                denied.start(place[0], uri, name, attributes);
            }

            @Override
            public void characters(char[] ch, int start, int length) {
                denied.text(ch, start, length);
            }

            @Override
            public void endElement(String uri, String name, String qName) {
                denied.end();
            }
        });
        reader.parse(new InputSource(new StringReader(cda)));
        assertTrue(place[1] >= 0, statement);
        return question.ask(denied, place[1]);
    }

    @ParameterizedTest
    @CsvSource(delimiter = '|', quoteCharacter = '"', textBlock = """
            # Denied: any value but false and 0, also on the relation to what is round it.
            DGN  | <observation ID='x' negationInd='true'/>                                             | true
            DGN  | <observation ID='x' negationInd='1'/>                                                | true
            DGN  | <observation ID='x' negationInd='TRUE'/>                                             | true
            DGN  | <observation ID='x' negationInd=''/>                                                 | true
            DGN  | <observation ID='x' negationInd='false'/>                                            | false
            DGN  | <observation ID='x' negationInd=' 0 '/>                                              | false
            DGN  | <observation ID='x'/>                                                                | false
            DGN  | <entry negationInd='true'><observation ID='x'/></entry>                              | true
            DGN  | <entry negationInd='false'><observation ID='x'/></entry>                             | false
            DGN  | <act><entryRelationship negationInd='1'><observation ID='x'/></entryRelationship></act> | true
            DGN  | <act ID='x'><entryRelationship negationInd='1'><observation/></entryRelationship></act> | false
            DGN  | <organizer><component negationInd='true'><observation ID='x'/></component></organizer> | true
            # Cancelled: a stopped statement only when it was a plan, and never a medicine.
            DGN  | <observation ID='x'><statusCode code=' Cancelled'/></observation>                    | true
            DGN  | <observation ID='x'><statusCode code='nullified'/></observation>                     | true
            DGN  | <observation ID='x'><statusCode code='aborted'/></observation>                       | false
            DGN  | <observation ID='x' moodCode='RQO'><statusCode code='aborted'/></observation>        | true
            DGN  | <procedure ID='x' moodCode='INT'><statusCode code='held'/></procedure>               | true
            DGN  | <procedure ID='x' moodCode='APT'><statusCode code='held'/></procedure>               | true
            DGN  | <supply ID='x' moodCode='PRP'><statusCode code='aborted'/></supply>                  | true
            DRUG | <substanceAdministration ID='x' moodCode='RQO'><statusCode code='aborted'/></substanceAdministration> | false
            DRUG | <substanceAdministration ID='x' moodCode='RQO'><statusCode code='cancelled'/></substanceAdministration> | true
            REF  | <observation ID='x'><statusCode code='aborted'/></observation>                       | true
            DIR  | <encounter ID='x'><statusCode code='held'/></encounter>                              | true
            # Unknown: "not applicable" and "no information" only beside a value.
            DGN  | <observation ID='x' nullFlavor='UNK'/>                                               | true
            DGN  | <observation ID='x' nullFlavor='NI'/>                                                | false
            DGN  | <observation ID='x' nullFlavor='NA'><value nullFlavor='NA'/></observation>           | false
            DGN  | <observation ID='x' nullFlavor='NA'><value value='5'/></observation>                 | true
            DGN  | <observation ID='x' nullFlavor='NI'><value code='J45'/></observation>                | true
            DGN  | <observation ID='x' nullFlavor='NI'><value>tekst</value></observation>               | true
            DGN  | <observation ID='x' nullFlavor='NI'><value><low value='5'/></value></observation>    | true
            # What was done or given needs no value to read as a fact.
            PROC | <procedure ID='x' nullFlavor='NA'/>                                                   | true
            DRUG | <substanceAdministration ID='x' nullFlavor='NI'/>                                     | true
            IMM  | <procedure ID='x' nullFlavor='NI'/>                                                   | true
            # A question whose answer the page writes: "true" is an answer, "1" is none to the page.
            KOLO | <observation ID='x' negationInd='true'><code code='REACH_CECUM'/></observation>      | false
            KOLO | <observation ID='x' negationInd='1'><code code='REACH_CECUM'/></observation>         | true
            PAT_DGN | <observation ID='x' negationInd='true'><code code='395553001'/></observation>      | false
            KOLO | <observation ID='x' nullFlavor='NI'><code code='REACH_CECUM'/></observation>         | false
            KOLO | <observation ID='x' negationInd='1' nullFlavor='NI'><code code='REACH_CECUM'/></observation> | true
            KOLO | <observation ID='x' negationInd='true'><code code='REACH_CECUM'/><statusCode code='cancelled'/></observation> | true
            RISK_FACTOR | <observation ID='x' nullFlavor='NI'><code code='432415000'/></observation>    | false
            RISK_FACTOR | <observation ID='x' nullFlavor='UNK'><code code='762988003'/></observation>   | false
            # An examination that was not done, with the reason, for which the page has a table; not without one.
            KOLO | <procedure ID='x' negationInd='true'><entryRelationship><observation><code code='416237000'/><value displayName='keeldus'/></observation></entryRelationship></procedure> | false
            KOLO | <procedure ID='x' negationInd='true'><entryRelationship><observation><code code='416237000'/></observation></entryRelationship></procedure> | true
            KOLO | <procedure ID='x' negationInd='true'><statusCode code='cancelled'/><entryRelationship><observation><code code='416237000'/><value displayName='keeldus'/></observation></entryRelationship></procedure> | true
            KOLO | <procedure ID='x' negationInd='true'><entryRelationship><observation><code code='416237000'/><value displayName='keeldus'/><statusCode code='cancelled'/></observation></entryRelationship></procedure> | true
            KOLO | <procedure ID='x' negationInd='true'><entryRelationship><observation negationInd='true'><code code='416237000'/><value displayName='keeldus'/></observation></entryRelationship></procedure> | true
            KOLO | <procedure ID='x' negationInd='true'><entryRelationship><observation nullFlavor='UNK'><code code='416237000'/><value displayName='keeldus'/></observation></entryRelationship></procedure> | true
            KOLO | <procedure ID='x' negationInd='true'><entryRelationship negationInd='true'><observation><code code='416237000'/><value displayName='keeldus'/></observation></entryRelationship></procedure> | true
            PROC | <procedure ID='x' negationInd='true'><entryRelationship><observation><code code='416237000'/><value displayName='keeldus'/></observation></entryRelationship></procedure> | true
            KOLO | <procedure ID='x' nullFlavor='UNK'><entryRelationship><observation><code code='416237000'/><value displayName='keeldus'/></observation></entryRelationship></procedure> | true
            KOLO | <procedure ID='x' negationInd='true' nullFlavor='UNK'><entryRelationship><observation><code code='416237000'/><value displayName='keeldus'/></observation></entryRelationship></procedure> | true
            DEATH | <observation ID='x' negationInd='true'><code code='198901003'/></observation>        | false
            P_DEATH | <observation ID='x' negationInd='true'><code code='198901003'/></observation>      | false
            P_DEATH | <observation ID='x' negationInd='1'><code code='198901003'/></observation>         | true
            REASON | <act ID='x' negationInd='true'><code code='7'/></act>                              | false
            # A vaccination that was not given, whole or by one dose; a given one is often marked as active.
            IMM  | <procedure ID='x' moodCode='EVN'><statusCode code='active'/></procedure>             | false
            IMM  | <procedure ID='x' moodCode='INT'/>                                                   | true
            IMM  | <procedure ID='x'><statusCode code='new'/></procedure>                               | true
            IMM  | <procedure ID='x'><statusCode code='suspended'/></procedure>                         | true
            11369-6 | <substanceAdministration ID='x' moodCode='INT'/>                                  | true
            IMM  | <procedure><entryRelationship><substanceAdministration ID='x'><statusCode code='aborted'/></substanceAdministration></entryRelationship></procedure> | true
            IMM  | <procedure ID='x'><entryRelationship><substanceAdministration moodCode='INT'/></entryRelationship></procedure> | true
            IMM  | <procedure ID='x'><entryRelationship><substanceAdministration moodCode='INT'/></entryRelationship><entryRelationship><substanceAdministration/></entryRelationship></procedure> | false
            ALL  | <observation ID='x'><entryRelationship><substanceAdministration negationInd='true'/></entryRelationship></observation> | true
            DRUG | <observation ID='x'><entryRelationship><substanceAdministration negationInd='true'/></entryRelationship></observation> | false
            # The next one is a plan by its nature, and that they have ended is written as a denied plan.
            IMM  | <procedure><entryRelationship><procedure ID='x' moodCode='INT'><code code='171279008'/></procedure></entryRelationship></procedure> | false
            IMM  | <procedure><entryRelationship><procedure ID='x' moodCode='INT' negationInd='true'><code code='171258008'/></procedure></entryRelationship></procedure> | false
            IMM  | <procedure><entryRelationship><procedure ID='x' moodCode='INT' negationInd='true'><code code='171258008'/><statusCode code='aborted'/></procedure></entryRelationship></procedure> | false
            IMM  | <procedure><entryRelationship><procedure ID='x' moodCode='INT' negationInd='true'><code code='171258008'/><statusCode code='nullified'/></procedure></entryRelationship></procedure> | true
            IMM  | <procedure><entryRelationship><procedure ID='x' negationInd='true'><code code='171279008'/></procedure></entryRelationship></procedure> | true
            IMM  | <procedure><entryRelationship><procedure ID='x' moodCode='INT' negationInd='1'><code code='171258008'/></procedure></entryRelationship></procedure> | true
            """)
    void whatCounts(String section, String statement, boolean expected) throws Exception {
        assertEquals(expected, givesWay(PAGE, "x", section, statement), section + " " + statement);
    }

    /** A question without an answer stays, and says so, unless it is denied or cancelled besides. */
    @ParameterizedTest
    @CsvSource(delimiter = '|', quoteCharacter = '"', textBlock = """
            KOLO | <observation ID='x' nullFlavor='NI'><code code='REACH_CECUM'/></observation>                    | true
            KOLO | <observation ID='x' nullFlavor='UNK' negationInd='true'><code code='REACH_CECUM'/></observation> | true
            KOLO | <observation ID='x' nullFlavor='UNK' negationInd='1'><code code='REACH_CECUM'/></observation>    | false
            KOLO | <observation ID='x' nullFlavor='UNK'><code code='REACH_CECUM'/><statusCode code='nullified'/></observation> | false
            KOLO | <observation ID='x' negationInd='true'><code code='REACH_CECUM'/></observation>                  | false
            RISK_FACTOR | <observation ID='x' nullFlavor='NI'><code code='432415000'/></observation>                | false
            REASON | <act ID='x' nullFlavor='UNK'><code code='7'/></act>                                            | false
            """)
    void whatIsNotAnswered(String section, String statement, boolean expected) throws Exception {
        assertEquals(
                expected,
                read(
                        "x",
                        section,
                        statement,
                        (denied, place) -> denied.unanswered(
                                        StrictCatalogue.pinned().entry(PAGE))
                                .contains(place)),
                section + " " + statement);
    }

    /** The shared laboratory table has a word of its own for a cancelled analysis; the older tables have none. */
    @ParameterizedTest
    @CsvSource({PAGE + ",nullified,false", PAGE + ",cancelled,true", OLD + ",nullified,true"})
    void aTableThatNamesTheStatusShowsIt(String entry, String status, boolean expected) throws Exception {
        String analysis = "<procedure ID='x'%s><statusCode code='" + status + "'/></procedure>";
        assertEquals(expected, givesWay(entry, "x", "ANA", analysis.formatted("")));
        assertTrue(givesWay(entry, "x", "ANA", analysis.formatted(" negationInd='1'")));
        assertTrue(givesWay(entry, "x", "ANA", analysis.formatted(" nullFlavor='UNK'")));
    }

    /** It names the status of an analysis and of a parameter, which have a row, but not that of a result alone. */
    @ParameterizedTest
    @CsvSource({"nullified", "NULLIFIED", "' Nullified '"})
    void aTableNamesTheStatusOfWhatHasARow(String status) throws Exception {
        String nullified = "<statusCode code='" + status + "'/>";
        String parameter = "<procedure><entryRelationship><observation%s><code code='%s'/>%s</observation>"
                + "</entryRelationship></procedure>";
        String id = " ID='x'";
        assertFalse(givesWay(PAGE, "x", "ANA", "<procedure ID='x'>" + nullified + "</procedure>"));
        assertFalse(givesWay(PAGE, "x", "ANA", parameter.formatted(id, "HGB", nullified)));
        assertTrue(givesWay(PAGE, "x", "ANA", parameter.formatted(id, "ANA", nullified)));
        String result = "<entryRelationship><observation ID='x'><code code='HGB'/>" + nullified
                + "</observation></entryRelationship>";
        assertTrue(givesWay(PAGE, "x", "ANA", parameter.formatted("", "HGB", result)));
        assertTrue(givesWay(
                PAGE,
                "x",
                "ANA",
                "<organizer>" + nullified + "<component>" + "<observation ID='x'>" + nullified
                        + "</observation></component></organizer>"));
    }

    /** Nobody sees these characters, so a status with one of them reads as withdrawn, and has to count so. */
    @ParameterizedTest
    @CsvSource({"\u200B", "\uFEFF", "\u00AD", "\u00A0", "' '"})
    void anInvisibleCharacterDoesNotMakeAStatusValid(String character) throws Exception {
        for (String status : List.of("cancelled" + character, character + "Cancelled", "can" + character + "celled")) {
            String cancelled = "<statusCode code='" + status + "'/>";
            assertTrue(givesWay(PAGE, "x", "DGN", "<observation ID='x'>" + cancelled + "</observation>"), status);
            String result = "<procedure><entryRelationship><observation ID='x'><code code='ANA'/>" + cancelled
                    + "<value value='5'/></observation></entryRelationship></procedure>";
            for (String entry : List.of(PAGE, OLD)) assertTrue(givesWay(entry, "x", "ANA", result), entry + status);
        }
    }

    /** Only the pages that name the reason, themselves or in a module, keep an examination that was not done. */
    @ParameterizedTest
    @CsvSource({
        PAGE + ",false",
        "9.0/epikriis.xsl,false",
        "9.0/tsk.xsl,false",
        "6.1/tsk.xsl,false",
        "9.0/immuniseerimispass.xsl,true"
    })
    void anExaminationNotDoneStaysWhereThePageSaysSo(String entry, boolean expected) throws Exception {
        String undone = "<procedure ID='x' negationInd='true'><entryRelationship><observation><code code='416237000'/>"
                + "<value displayName='keeldus'/></observation></entryRelationship></procedure>";
        assertEquals(expected, givesWay(entry, "x", "KOLO", undone));
    }

    /** Two answers have a line for the reason why a sample was rejected; without a reason or with a result it is no such line. */
    @Test
    void aRejectedAnalysisWithItsReasonStays() throws Exception {
        String reason = "<e:specimen><e:event><e:value displayName='hemolüüs'/></e:event></e:specimen>";
        String reference =
                "<entryRelationship><observation><referenceRange><observationRange><value><low value='1'/></value>"
                        + "</observationRange></referenceRange>%s</observation></entryRelationship>";
        String analysis = "<procedure ID='x' xmlns:e='urn:ext'><statusCode code='%s'/>%s</procedure>";
        for (String entry : List.of("6.0/vastusSaatekirjale.xsl", "7.0/vastusSaatekirjale.xsl", OLD)) {
            boolean other = entry.equals(OLD);
            assertEquals(
                    other,
                    givesWay(entry, "x", "ANA", analysis.formatted("nullified", reason + reference.formatted(""))));
            for (String[] c : new String[][] {
                {"nullified", reference.formatted("")},
                {"nullified", reason + reference.formatted("<value value='5'/>")},
                {"cancelled", reason + reference.formatted("")}
            }) assertTrue(givesWay(entry, "x", "ANA", analysis.formatted((Object[]) c)), entry + c[0] + c[1]);
        }
    }

    /** Rules 9a to 9j decide for a declaration of will, but not for the certificates of the same stylesheet. */
    @ParameterizedTest
    @CsvSource({"265,false", "266,false", "267,false", "270,false", "298,false", "251,true"})
    void aDeclarationOfWillHasItsOwnRules(String type, boolean expected) throws Exception {
        for (String version : new String[] {"4.0", "6.1", "7.0", "9.0"})
            assertEquals(
                    expected,
                    givesWay(
                            version + "/certificatemain.xsl",
                            "1.3.6.1.4.1.28284.6.1.1." + type + ".7",
                            "WILL",
                            "<act ID='x' negationInd='true'/>"),
                    version);
    }

    /** The page draws a document of both types as a certificate, in any order, so there nothing is spared. */
    @Test
    void aCertificateThatIsADeclarationTooIsACertificate() throws Exception {
        String of = "1.3.6.1.4.1.28284.6.1.1.";
        for (String certificate : new String[] {"249", "250", "251"})
            for (String types : new String[] {
                of + certificate + ".1'/><templateId extension='" + of + "265.1",
                of + "265.1'/><templateId extension='" + of + certificate + ".1"
            })
                assertTrue(
                        givesWay("9.0/certificatemain.xsl", types, "TTPROC", "<act ID='x' negationInd='true'/>"),
                        types);
    }

    /** The rules of a declaration see a refusal in whatever section it stands, for it contradicts a consent. */
    @Test
    void noRefusalInADeclarationIsHiddenFromItsRules() throws Exception {
        for (String section : new String[] {"WILL", "DGN", "TTPROC", ""})
            assertFalse(
                    givesWay(
                            "9.0/certificatemain.xsl",
                            "1.3.6.1.4.1.28284.6.1.1.265.1",
                            section,
                            "<act ID='x' negationInd='true'/>"),
                    section);
    }

    /** One word for each statement, the same for every entry, and never one that the document wrote itself. */
    @ParameterizedTest
    @CsvSource(delimiter = '|', quoteCharacter = '"', textBlock = """
            DGN  | <observation ID='x' negationInd='true'><statusCode code='cancelled'/></observation> | denied
            DGN  | <entry negationInd='true'><observation ID='x' nullFlavor='UNK'/></entry>            | denied
            DGN  | <observation ID='x' nullFlavor='UNK'><statusCode code='cancelled'/></observation>   | cancelled
            DGN  | <observation ID='x' nullFlavor='UNK'/>                                              | unknown
            KOLO | <observation ID='x' negationInd='true'><code code='REACH_CECUM'/></observation>     | denied
            KOLO | <observation ID='x' negationInd='true' nullFlavor='NI'><code code='REACH_CECUM'/></observation> | unknown
            KOLO | <observation ID='x' nullFlavor='UNK'><code code='REACH_CECUM'/><statusCode code='cancelled'/></observation> | cancelled
            ANA  | <procedure ID='x'><statusCode code='nullified'/></procedure>                        | cancelled
            IMM  | <procedure ID='x' moodCode='INT'/>                                                  | not-given
            IMM  | <procedure ID='x'><entryRelationship><substanceAdministration moodCode='INT'/></entryRelationship></procedure> | not-given
            ALL  | <observation ID='x'><entryRelationship><substanceAdministration negationInd='1'/></entryRelationship></observation> | denied
            IMM  | <procedure ID='x' moodCode='INT' nullFlavor='UNK'/>                                 | unknown
            IMM  | <procedure ID='x'><entryRelationship><substanceAdministration negationInd='1'/></entryRelationship></procedure> | denied
            DGN  | <observation ID='x'/>                                                               |
            DGN  | <observation ID='x' f:verdict='denied' xmlns:f='urn:forge-strict'/>                 | ""
            """)
    void theVerdict(String section, String statement, String expected) throws Exception {
        assertEquals(
                expected,
                read(
                        "x",
                        section,
                        statement,
                        (denied, place) -> denied.verdicts().get(place)));
    }
}
