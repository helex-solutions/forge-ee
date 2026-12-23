package org.helex.forge.cda.xsl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.Set;
import org.junit.jupiter.api.Test;

class StrictCatalogueTest {
    private static final String A = "a".repeat(64);
    private static final String B = "b".repeat(64);

    private static StrictCatalogue parse(String... lines) {
        return StrictCatalogue.parse((String.join("\n", lines) + "\n").getBytes(StandardCharsets.UTF_8));
    }

    @Test
    void thePinnedCatalogueLoadsAndItsDigestIsItsBytes() throws Exception {
        StrictCatalogue pinned = StrictCatalogue.pinned();
        try (InputStream in = CdaStylesheets.class.getResourceAsStream(StrictCatalogue.RESOURCE)) {
            assertEquals(StrictCatalogue.sha256(in.readAllBytes()), pinned.sha256());
        }
        StrictCatalogue.Entry pilot = pinned.entry("8.1/epikriis.xsl");
        assertNotNull(pilot);
        assertTrue(pilot.renders());
        assertTrue(pilot.records().size() > 50);
        assertTrue(pilot.hiddenClasses().contains("show-in-print"));
        // Both pilot entries draw their lab table with the forge module, pinned like any other resource.
        assertEquals(java.util.List.of("strict/labs.xsl"), pilot.modules());
        assertTrue(pilot.resources().containsKey("strict/labs.xsl"));
        assertEquals(
                java.util.List.of("strict/units.xsl", "strict/labs.xsl", "strict/controls-remarks.xsl"),
                pinned.entry("9.0/saatekiri.xsl").modules());
        assertTrue(pinned.entry("9.0/saatekiri.xsl").prelineClasses().contains("analyse-remark"));
        assertFalse(pilot.prelineClasses().contains("analyse-remark"), "8.1 CSS keeps no line breaks in lab cells");
        // An entry the catalogue does not list is not supported, however it appears in the research inventory.
        assertEquals(null, pinned.entry("4.0/hambakaart.xsl"));
    }

    @Test
    void appliesARecordOnlyToEntriesPinningTheSameBytes() {
        StrictCatalogue catalogue = parse(
                "entry\tv/one.xsl\tpilot\tn",
                "resource\tv/one.xsl\tv/one.xsl\t" + A,
                "resource\tv/one.xsl\tv/common.xsl\t" + A,
                "entry\tv/two.xsl\tunsupported\tn",
                "resource\tv/two.xsl\tv/two.xsl\t" + A,
                "resource\tv/two.xsl\tv/common.xsl\t" + B,
                "record\tR000000000001\tv/common.xsl\t" + A + "\t/x[1]\tdiv\tDROP\tmenu");
        assertEquals(1, catalogue.entry("v/one.xsl").recordsFor("v/common.xsl").size());
        assertTrue(catalogue.entry("v/two.xsl").recordsFor("v/common.xsl").isEmpty());
        assertFalse(catalogue.entry("v/two.xsl").renders());
    }

    @Test
    void rejectsMalformedDuplicateOrIncompleteLines() {
        String entry = "entry\tv/one.xsl\tpilot\tn";
        String self = "resource\tv/one.xsl\tv/one.xsl\t" + A;
        String record = "record\tR000000000001\tv/one.xsl\t" + A + "\t/x[1]\tdiv\tDROP\tmenu";
        String[][] bad = {
            {entry},
            {entry, self, self},
            {entry, self, "resource\tv/one.xsl\t../etc/passwd\t" + A},
            {entry, self, "resource\tv/other.xsl\tv/other.xsl\t" + A},
            {entry, self, "resource\tv/one.xsl\tv/x.xsl\tnot-a-digest"},
            {entry, self, record, record},
            {entry, self, record, record.replace("R000000000001", "R000000000002")},
            {entry, self, record.replace("DROP", "HIDE")},
            {entry, self, record.replace("R000000000001", "R1")},
            {entry, self, record.replace("\tmenu", "\t")},
            {entry, self, "hide\tv/one.xsl\tstyle\tx"},
            {entry, self, "preline\tv/one.xsl\tid\tx"},
            {entry, self, "flag\tv/one.xsl\tid\tx\ttext"},
            {entry, self, "flag\tv/other.xsl\tclass\tx\ttext"},
            {entry, self, "flag\tv/one.xsl\tclass\tx"},
            {entry, self, "flag\tv/one.xsl\tclass\tx\tother"},
            // A select line names an id or an id prefix of a known entry, as a plain token.
            {entry, self, "select\tv/one.xsl\tclass\tx"},
            {entry, self, "select\tv/other.xsl\tid\tx"},
            {entry, self, "select\tv/one.xsl\tid\ta b"},
            {entry, self, "select\tv/one.xsl\tid\tosa-t\u00f6\u00f6."},
            {entry, self, "hide\tv/one.xsl\tid\tosa t\u00f6\u00f6"},
            {entry, self, "hide\tv/one.xsl\tclass\tt\u00f6\u00f6"},
            {entry, self, "select\tv/one.xsl\tid-prefix\t"},
            {entry, self, "select\tv/one.xsl\tid"},
            // A module must be a forge stylesheet under strict/, pinned for its entry, named once.
            {entry, self, "module\tv/one.xsl\tstrict/labs.xsl"},
            {entry, self, "resource\tv/one.xsl\tv/mod.xsl\t" + A, "module\tv/one.xsl\tv/mod.xsl"},
            {entry, self, "resource\tv/one.xsl\tstrict/labs.css\t" + A, "module\tv/one.xsl\tstrict/labs.css"},
            {
                entry,
                self,
                "resource\tv/one.xsl\tstrict/labs.xsl\t" + A,
                "module\tv/one.xsl\tstrict/labs.xsl",
                "module\tv/one.xsl\tstrict/labs.xsl"
            },
            {entry, self, "module\tv/other.xsl\tstrict/labs.xsl"},
            {entry, self, "unknown\tline"}
        };
        for (String[] lines : bad) {
            assertThrows(IllegalStateException.class, () -> parse(lines), String.join(" | ", lines));
        }
        assertThrows(IllegalStateException.class, () -> StrictCatalogue.parse(new byte[] {(byte) 0xff, '\n'}));
    }

    @Test
    void anEntrySelectsTheIdsItsPageActsOnWhateverTheirCase() {
        StrictCatalogue.Entry entry = parse(
                        "entry\tv/one.xsl\tpilot\tn",
                        "resource\tv/one.xsl\tv/one.xsl\t" + A,
                        "hide\tv/one.xsl\tid\tprint-select",
                        "select\tv/one.xsl\tid\tanalysis-table",
                        "select\tv/one.xsl\tid-prefix\tdiv-uuring-")
                .entry("v/one.xsl");
        for (String id : new String[] {
            "analysis-table",
            "Analysis-TABLE",
            "print-select",
            "PRINT-SELECT",
            "div-uuring-",
            "div-uuring-7",
            "DIV-Uuring-x"
        }) {
            assertTrue(entry.selectsId(id), id);
        }
        for (String id :
                new String[] {"REFCAUSE", "analysis-table2", "xanalysis-table", "div-uuring", "div-ravim-1", ""}) {
            assertFalse(entry.selectsId(id), id);
        }
    }

    @Test
    void aCellFollowsOnlyKeptCellsOfItsStylesheet() {
        String entry = "entry\tv/one.xsl\tpilot\tn";
        String self = "resource\tv/one.xsl\tv/one.xsl\t" + A;
        String cell = "record\tR000000000001\tv/one.xsl\t" + A + "\t/x[1]\ttd\tKEEP\tx";
        String hidden = "record\tR000000000002\tv/one.xsl\t" + A + "\t/x[2]\ttd\tKEEP\tx";
        String follows = "follows\tR000000000001\tR000000000002";
        var kept = parse(entry, self, cell, hidden, follows).entry("v/one.xsl").records();
        assertEquals(Set.of("R000000000002"), kept.get("R000000000001").follows());
        assertEquals(Set.of(), kept.get("R000000000002").follows());
        for (String[] bad : new String[][] {
            {cell, hidden, "follows\tR000000000001"},
            {cell, hidden, "follows\tR000000000001\tR000000000001"},
            {cell, hidden, follows + "\tR000000000002"},
            {cell, hidden, follows, follows},
            {cell, follows, hidden},
            {cell.replace("td\tKEEP", "td\tDROP"), hidden, follows},
            {cell, hidden.replace("td\tKEEP", "td\tDROP"), follows},
            {cell, hidden.replace("td\tKEEP", "th\tKEEP"), follows},
            {cell, hidden.replace("v/one.xsl", "v/two.xsl"), follows}
        }) {
            var lines = new java.util.ArrayList<>(java.util.List.of(entry, self));
            lines.addAll(java.util.List.of(bad));
            assertThrows(
                    IllegalStateException.class, () -> parse(lines.toArray(String[]::new)), String.join(" | ", bad));
        }
    }

    @Test
    void onlyAConditionCanAlwaysHold() {
        String entry = "entry\tv/one.xsl\tpilot\tn";
        String self = "resource\tv/one.xsl\tv/one.xsl\t" + A;
        String record = "record\tR000000000001\tv/one.xsl\t" + A + "\t/x[1]\t";
        for (String good : new String[] {"if\tALWAYS\tx", "if\tNAME\tx", "th\tADEQUACY\tx", "td\tADEQUACY\tx"})
            parse(entry, self, record + good);
        for (String bad : new String[] {
            "td\tALWAYS\tx",
            "td\tNAME\tx",
            "if\tADEQUACY\tx",
            "tr\tADEQUACY\tx",
            "if\tKEEP\tx",
            "if\tDROP\tx",
            "if\tALWAYS\tx\twidth:15px"
        }) assertThrows(IllegalStateException.class, () -> parse(entry, self, record + bad), bad);
    }

    @Test
    void onlyALoopIsGuarded() {
        String entry = "entry\tv/one.xsl\tpilot\tn";
        String self = "resource\tv/one.xsl\tv/one.xsl\t" + A;
        String record = "record\tR000000000001\tv/one.xsl\t" + A + "\t/x[1]\t";
        for (String good : new String[] {
            "for-each\tSINGLE\tx",
            "for-each\tAPART\tx",
            "value-of\tSINGLE\tx",
            "param\tREFERENCE\tx",
            "variable\tCOMPARED\tx",
            "for-each\tSPACE\tx",
            "value-of\tSPACE\tx",
            "variable\tDATED\tx",
            "variable\tNARRATIVE\tx"
        }) parse(entry, self, record + good);
        for (String bad : new String[] {
            "td\tSINGLE\tx",
            "param\tAPART\tx",
            "variable\tSINGLE\tx",
            "variable\tKEEP\tx",
            "for-each\tCOMPARED\tx",
            "variable\tSPACE\tx",
            "td\tSPACE\tx",
            "for-each\tDATED\tx",
            "table\tNARRATIVE\tx",
            "if\tAPART\tx",
            "for-each\tKEEP\tx",
            "for-each\tDROP\tx"
        }) assertThrows(IllegalStateException.class, () -> parse(entry, self, record + bad), bad);
    }

    @Test
    void onlyAKeptCellReadsAttributes() {
        String entry = "entry\tv/one.xsl\tpilot\tn";
        String self = "resource\tv/one.xsl\tv/one.xsl\t" + A;
        String cell = "record\tR000000000001\tv/one.xsl\t" + A + "\t/x[1]\ttd\tKEEP\tx";
        String line = "attribute-result\tR000000000001";
        assertTrue(parse(entry, self, cell, line)
                .entry("v/one.xsl")
                .records()
                .get("R000000000001")
                .attributeResult());
        for (String[] bad : new String[][] {
            {cell, line, line},
            {line, cell},
            {cell, line + "\tmore"},
            {cell.replace("td\tKEEP", "tr\tKEEP"), line},
            {cell.replace("td\tKEEP", "td\tDROP"), line}
        }) {
            var lines = new java.util.ArrayList<>(java.util.List.of(entry, self));
            lines.addAll(java.util.List.of(bad));
            assertThrows(IllegalStateException.class, () -> parse(lines.toArray(String[]::new)));
        }
    }

    @Test
    void onlyAKeptRowIsARowOfItsOwn() {
        String entry = "entry\tv/one.xsl\tpilot\tn";
        String self = "resource\tv/one.xsl\tv/one.xsl\t" + A;
        String row = "record\tR000000000001\tv/one.xsl\t" + A + "\t/x[1]\ttr\tKEEP\tx";
        String own = "own-row\tR000000000001";
        assertTrue(parse(entry, self, row, own)
                .entry("v/one.xsl")
                .records()
                .get("R000000000001")
                .ownRow());
        for (String[] bad : new String[][] {
            {row, own, own},
            {own, row},
            {row, own + "\tmore"},
            {row.replace("tr\tKEEP", "td\tKEEP"), own},
            {row.replace("tr\tKEEP", "tr\tDROP"), own}
        }) {
            var lines = new java.util.ArrayList<>(java.util.List.of(entry, self));
            lines.addAll(java.util.List.of(bad));
            assertThrows(
                    IllegalStateException.class, () -> parse(lines.toArray(String[]::new)), String.join(" | ", bad));
        }
    }

    @Test
    void aHeadingIsADecidedTextBeforeAKeptTable() {
        String entry = "entry\tv/one.xsl\tpilot\tn";
        String self = "resource\tv/one.xsl\tv/one.xsl\t" + A;
        String record = "record\tR000000000001\tv/one.xsl\t" + A + "\t/x[1]\t";
        String table = record + "table\tKEEP\tsecond table";
        String heading = "heading\tR000000000001\tTäiendvaade";
        var kept = parse(entry, self, table, heading).entry("v/one.xsl").records();
        assertEquals("Täiendvaade", kept.get("R000000000001").before());
        for (String[] bad : new String[][] {
            {table, "heading\tR000000000001\tPõhivaade"},
            {table, "heading\tR000000000002\tTäiendvaade"},
            {table, heading, heading},
            {heading, table},
            {record + "table\tDROP\tx", heading},
            {record + "p\tKEEP\tx", heading},
            {table, heading + "\tmore"}
        }) {
            var lines = new java.util.ArrayList<>(java.util.List.of(entry, self));
            lines.addAll(java.util.List.of(bad));
            assertThrows(
                    IllegalStateException.class, () -> parse(lines.toArray(String[]::new)), String.join(" | ", bad));
        }
    }

    @Test
    void anIdMayHoldLettersOutsideAscii() {
        // 8.0 to 9.0 tsk.xsl name a block part-Töövõimetuslehed; a document id equal to it must still be caught.
        StrictCatalogue.Entry entry = parse(
                        "entry\tv/one.xsl\tpilot\tn",
                        "resource\tv/one.xsl\tv/one.xsl\t" + A,
                        "hide\tv/one.xsl\tid\tperioodi-päis",
                        "select\tv/one.xsl\tid\tpart-Töövõimetuslehed",
                        "select\tv/one.xsl\tid-prefix\tüksus-")
                .entry("v/one.xsl");
        for (String id : new String[] {"part-Töövõimetuslehed", "PART-Töövõimetuslehed", "perioodi-päis", "üksus-3"})
            assertTrue(entry.selectsId(id), id);
        // Ids fold ASCII letters only, in HTML as here.
        for (String id : new String[] {"part-TÖÖVÕIMETUSLEHED", "part-Toovoimetuslehed"})
            assertFalse(entry.selectsId(id), id);
    }
}
