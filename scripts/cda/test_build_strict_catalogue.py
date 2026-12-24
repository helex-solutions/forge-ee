#!/usr/bin/env python3
"""What the builder refuses: a style nobody reviewed, and lines that differ from the page's own CSS.

    python3 scripts/cda/test_build_strict_catalogue.py

StrictPlaceStyleTest covers the same rule in the renderer, StrictRuleSyncTest that both hold the same lists.
"""
import importlib.util
import tempfile
import unittest
import unittest.mock
from pathlib import Path

SPEC = importlib.util.spec_from_file_location('builder', Path(__file__).with_name('build-strict-catalogue.py'))
builder = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(builder)
SOURCES = builder.SOURCES


def errors_at(entry, line, site, more=''):
    """What the builder says about one line of an entry catalogued with this one site."""
    with tempfile.TemporaryDirectory() as folder:
        text = f'entry\t{entry}\tpilot\ttest\n' + (f'site\t{entry}\t{line}\t{site}\n' if site else '') + more
        (Path(folder) / 'one.tsv').write_text(text, encoding='utf-8')
        builder.SOURCES = Path(folder)
        out, errors = builder.build()
    # What it says of the record itself, and of the line; the rest of the entry is unclassified here.
    return [e for e in errors if e.startswith('one.tsv:') or f'{entry}:{line} ' in e], out


class PlaceStyle(unittest.TestCase):
    CARD, DEATH = '8.0/elustamine.xsl', '8.0/surmateatis.xsl'
    WIDTH = 'width: {$Mass*30+$LasteArv*15+$Kestus*20 + $Ajalisus*15 + $Matsereerunud*20}%'

    def test_a_style_nobody_reviewed_is_refused(self):
        self.assertIn('refuses', errors_at(self.CARD, 3303, None)[0][0])
        self.assertIn('refuses', errors_at(self.CARD, 3303, 'td\tKEEP\tlayout')[0][0])

    def test_the_exact_style_is_accepted_and_recorded(self):
        errors, out = errors_at(self.CARD, 3303, 'td\tKEEP\tlayout\twidth:15px')
        self.assertEqual([], errors)
        self.assertIn('\ttd\tKEEP\tlayout\twidth:15px\n', out)

    def test_a_style_the_stylesheet_does_not_have_fails(self):
        for style in ('width:16px', 'width: 15px', 'width:15px;'):
            self.assertIn('the stylesheet has', errors_at(self.CARD, 3303, f'td\tKEEP\tlayout\t{style}')[0][0])

    def test_a_colour_needs_its_explanation(self):
        site = 'div\tKEEP\theading\tbackground-color:#EBF1DE'
        self.assertIn('needs an explanation', errors_at(self.CARD, 3304, site)[0][0])
        self.assertEqual([], errors_at(self.CARD, 3304, site + '\tthe colour of the section, which its heading names')[0])

    def test_a_computed_width_is_recorded_as_its_template(self):
        errors, out = errors_at(self.DEATH, 962, f'table\tKEEP\tlayout\t{self.WIDTH}')
        self.assertEqual([], errors)
        self.assertIn(f'\tlayout\t{self.WIDTH}\n', out)

    def test_a_width_that_is_not_css_is_recorded_as_written(self):
        # A browser ignores it, so leaving it out loses nothing.
        site = "td\tKEEP\tlayout\twidth='30%'"
        self.assertEqual([], errors_at('7.0/surmateatis.xsl', 981, site)[0])
        self.assertIn('the stylesheet has', errors_at('7.0/surmateatis.xsl', 981, site.replace('30', '31'))[0][0])
        for style in ("display='none'", "opacity='0%'", "visibility='0%'", "width='30%' display:none",
                      "width='30%';display:none", "width='30%'display"):
            self.assertIsNotNone(builder.place_style_problem(style, True), style)

    def test_a_hiding_style_cannot_be_accepted(self):
        errors, _ = errors_at('8.0/tsk.xsl', 2913, 'div\tKEEP\tx\tdisplay:none\twhy')
        self.assertIn('display:none cannot be accepted', errors[0])
        self.assertEqual([], errors_at('8.0/tsk.xsl', 2913, 'div\tDROP\tthe source copy a script reads')[0])

    def test_only_a_kept_site_names_a_style(self):
        self.assertIn('only a KEEP site', errors_at(self.CARD, 3303, 'td\tDROP\tlayout\twidth:15px')[0][0])
        self.assertIn('malformed', errors_at(self.CARD, 3303, 'td\tKEEP\tlayout\t')[0][0])

    def test_computed_values_and_their_place(self):
        for style in ('padding:{$x}px', '{$x}', 'width:{@w}px', "width:{'50'}px", 'width:{{50}}px', 'width:{$x}',
                      'width:0px', 'margin-left:-10px', 'opacity:1', 'position:absolute', 'color:red;background-color:red'):
            self.assertIsNotNone(builder.place_style_problem(style, True), style)

    def test_a_heading_is_a_decided_text_before_a_kept_table(self):
        passport, site = '8.0/immuniseerimispass.xsl', 'table\tKEEP\tthe second table'

        def heading(text, line=955, site=site):
            return errors_at(passport, 955, site, f'heading\t{passport}\t{line}\t{text}\n')

        errors, out = heading('Täiendvaade')
        self.assertEqual([], errors)
        self.assertRegex(out, r'\nrecord\t(R[0-9a-f]{12})\t[^\n]*\nheading\t\1\tTäiendvaade\n')
        self.assertIn('did not decide', heading('Põhivaade')[0][0])
        self.assertIn('no table is kept', heading('Täiendvaade', line=843)[0][0])
        self.assertIn('no table is kept', heading('Täiendvaade', site='table\tDROP\tx')[0][0])
        self.assertIn('does not write', errors_at(self.DEATH, 962, f'table\tKEEP\tx\t{self.WIDTH}',
                                                  'heading\t8.0/surmateatis.xsl\t962\tTäiendvaade\n')[0][0])

    def test_a_copied_document_id_without_an_element_needs_no_decision(self):
        entry, file = '8.0/certificatemain.xsl', '8.0/narrativeBlocks.xsl'
        with tempfile.TemporaryDirectory() as folder:
            (Path(folder) / 'one.tsv').write_text(f'entry\t{entry}\tpilot\ttest\n', encoding='utf-8')
            builder.SOURCES = Path(folder)
            errors = [e for e in builder.build()[1] if f'{file}:' in e]
        self.assertEqual([], [e for e in errors if f'{file}:185 ' in e])
        # Those on an element of the stylesheet are still decided there.
        self.assertTrue(any('dynamic id attribute' in e for e in errors), errors)

    def test_only_a_plain_copy_of_the_document_id_is_let_through(self):
        def attribute(attrs, content):
            return builder.parse(f'<xsl:attribute xmlns:xsl="{builder.XSL}" {attrs}>{content}</xsl:attribute>'.encode())

        self.assertTrue(builder.copies_document_id(attribute('name="id"', '<xsl:value-of select="@id"/>')))
        self.assertTrue(builder.copies_document_id(attribute('name="id"', '<xsl:value-of select="@ID"/>')))
        for attrs, content in (
                ('name="class"', '<xsl:value-of select="@id"/>'),
                ('name="style"', '<xsl:value-of select="@id"/>'),
                ('name="id" select="@id"', ''),
                ('name="id"', 'print-select'),
                ('name="id"', 'print-<xsl:value-of select="@id"/>'),
                ('name="id"', '<xsl:value-of select="@code"/>'),
                ('name="id"', '<xsl:value-of select="."/>'),
                ('name="id"', "<xsl:value-of select=\"concat('print-', @id)\"/>"),
                ('name="id"', '<xsl:value-of select="@id"/><xsl:value-of select="@id"/>'),
                ('name="id"', '<xsl:if test="true()"><xsl:value-of select="@id"/></xsl:if>')):
            self.assertFalse(builder.copies_document_id(attribute(attrs, content)), (attrs, content))


class ScreenCss(unittest.TestCase):
    """The hide, preline and flag lines of an entry are those its screen CSS asks for."""

    @staticmethod
    def changed(source, old, new=''):
        """What the builder says of a committed entry once one of its lines is changed."""
        text = (SOURCES / source).read_text(encoding='utf-8')
        assert text.count(old) == 1, old
        with tempfile.TemporaryDirectory() as folder:
            (Path(folder) / source).write_text(text.replace(old, new), encoding='utf-8')
            builder.SOURCES = Path(folder)
            return builder.build()[1]

    def test_a_forgotten_or_invented_line_is_refused(self):
        for source, line, message in (
                ('9.0-ambulatoorne.tsv', 'preline\tclass\ttext-content\n', "line breaks of the class 'text-content'"),
                ('5.0-epikriis.tsv', 'preline\tclass\ttext_content\n', "line breaks of the class 'text_content'"),
                ('8.1-paevaravi.tsv', 'hide\tid\tprint-version-part\n', "hides the id 'print-version-part'"),
                ('8.1-paevaravi.tsv', 'hide\tclass\tshow-in-print\n', "hides the class 'show-in-print'")):
            with self.subTest(source=source, line=line):
                self.assertEqual([], self.changed(source, line, line))
                self.assertTrue(any(message in e for e in self.changed(source, line)))
        line = 'hide\tid\tprint-version-part\n'
        for extra, message in (('hide\tclass\tnever\n', 'does not hide it'),
                               ('preline\tclass\tnever\n', 'does not keep its line breaks'),
                               ('flag\tclass\tnever\n', 'has no rule for it')):
            with self.subTest(extra=extra):
                self.assertTrue(any(message in e for e in self.changed('8.1-paevaravi.tsv', line, line + extra)))

    @staticmethod
    def rules(css, attributes=''):
        head = f'<html xmlns:xsl="{builder.XSL}"><style {attributes}><![CDATA[{css}]]></style></html>'
        return builder.screen_rules({'t.xsl': builder.parse(head.encode())})

    def problems(self, css, attributes=''):
        return list(builder.css_problems(self.rules(css, attributes), [], [], []))

    def test_each_way_to_hide_counts(self):
        for css in ('.a{display:none}', '.a { DISPLAY : None !important; }', '.a{visibility:hidden}', '.a{opacity:0}',
                    '.a{opacity:0.0}', '.a{content-visibility:hidden}', '.b,\n.a{color:red;display:none}',
                    '@media screen{.a{display:none}}', '/* x */.a{/*y*/display:none}', '@media print{.b{x:y}}.a{display:none}'):
            with self.subTest(css=css):
                self.assertTrue(any("hides the class 'a'" in p for p in self.problems(css)), css)
        for css in ('.a{opacity:0.5}', '.a{display:block}', '@media print{.a{display:none}}', '/*.a{display:none}*/'):
            with self.subTest(css=css):
                self.assertEqual([], self.problems(css))
        self.assertEqual([], self.problems('.a{display:none}', 'media="print"'))

    def test_a_selector_no_line_can_name_must_be_listed(self):
        self.assertIn('OTHER_HIDING', self.problems('div .a{display:none}')[0])
        self.assertEqual([], self.problems('#analysis-table td:nth-child(4){display:none}'))
        self.assertIn('no preline line can name', self.problems('div .a{white-space:pre-wrap}')[0])

    def test_css_that_cannot_be_read_is_refused(self):
        with self.assertRaisesRegex(ValueError, 'braces'):
            self.rules('.a{display:none')
        with self.assertRaisesRegex(ValueError, 'not published'):
            builder.screen_rules({'t.xsl': builder.parse(b'<html><link rel="stylesheet" href="x.css"/></html>')})

    def test_a_published_css_file_is_read_like_a_style_element(self):
        address = 'http://pub.e-tervis.ee/standards/CSS/1.0/styles.css'
        page = b'<html><link rel="stylesheet" href="%s"/></html>' % address.encode()
        tokens = {token for rule in builder.screen_rules({'t.xsl': builder.parse(page)}) for token in str(rule).split("'")}
        self.assertTrue(any('blockLabel' in token for token in tokens))
        file, _ = builder.LINKED_CSS[address]
        with unittest.mock.patch.dict(builder.LINKED_CSS, {address: (file, '0' * 64)}):
            with self.assertRaisesRegex(ValueError, 'not the CSS that was read'):
                builder.screen_rules({'t.xsl': builder.parse(page)})

    def test_a_mark_that_shows_without_text_is_told_from_a_colour(self):
        rules = self.rules('.a{box-shadow:inset 8px 0 0 red}.b{color:red;font-weight:bolder}.c{border-left:1px solid red}')
        self.assertEqual(['box', 'text', 'box'], [builder.flag_kind(rules, token) for token in 'abc'])


class Notes(unittest.TestCase):
    def test_only_a_decided_note_is_accepted_and_no_stylesheet_has_to_write_it(self):
        entry, site, note = '7.0/ambulatoorne.xsl', 'table\tKEEP\tlab results', next(iter(builder.NOTES))
        errors, out = errors_at(entry, 4734, site, f'note\t{entry}\t4734\t{note}\n')
        self.assertEqual([], errors)
        self.assertRegex(out, r'\nrecord\t(R[0-9a-f]{12})\t[^\n]*\nnote\t\1\t')
        for line in (f'note\t{entry}\t4734\tother words\n', f'heading\t{entry}\t4734\t{note}\n',
                     f'note\t{entry}\t4734\tTäiendvaade\n'):
            self.assertIn('did not decide', errors_at(entry, 4734, site, line)[0][0])

    def test_a_note_names_the_cells_that_hold_results(self):
        entry, site, note = '7.0/ambulatoorne.xsl', 'table\tKEEP\tlab results', sorted(builder.NOTES)[0]
        cells = f'site\t{entry}\t4796\ttd\tKEEP\tx\nsite\t{entry}\t4849\ttd\tDROP\tx\n'

        def said(lines):
            return errors_at(entry, 4734, site, cells + f'note\t{entry}\t4734\t{note}\t{lines}\n')
        errors, out = said('4796')
        self.assertEqual([], errors)
        self.assertRegex(out, r'\nnote\tR[0-9a-f]{12}\t[^\t\n]*\tR[0-9a-f]{12}\n')
        for lines in ('4849', '4797', '4734', '4796\t4796'):
            self.assertIn('each result must be', said(lines)[0][0])
        self.assertIn('malformed', said('x')[0][0])


class Follows(unittest.TestCase):
    def test_a_cell_follows_kept_cells_before_it_in_the_same_row(self):
        entry = '6.0/vastusSaatekirjale.xsl'
        cells = ''.join(f'site\t{entry}\t{line}\ttd\tKEEP\tx\n' for line in (2816, 2823, 2836, 3227))
        def said(line):
            return errors_at(entry, 2831, 'td\tKEEP\tx', cells + f'follows\t{entry}\t{line}\n')
        errors, out = said('2831\t2816\t2823')
        self.assertEqual([], errors)
        self.assertRegex(out, r'\nfollows\tR[0-9a-f]{12}\tR[0-9a-f]{12}\tR[0-9a-f]{12}\n')
        # A later cell, one of another row, one written only under a condition, one that is not kept, and none.
        for line, problem in (('2831\t2836', 'every row'), ('3227\t2816', 'every row'), ('2823\t2816', 'every row'),
                              ('2831\t2801', 'one kept td'), ('2831', 'malformed')):
            self.assertIn(problem, said(line)[0][0], line)


class OwnRow(unittest.TestCase):
    def test_only_a_kept_row_is_a_row_of_its_own(self):
        entry = '6.0/vastusSaatekirjale.xsl'
        errors, out = errors_at(entry, 2794, 'tr\tKEEP\tx', f'own-row\t{entry}\t2794\n')
        self.assertEqual([], errors)
        self.assertRegex(out, r'\nown-row\tR[0-9a-f]{12}\n')
        for site in ('tr\tDROP\tx', None):
            self.assertIn('no row is kept', errors_at(entry, 2794, site, f'own-row\t{entry}\t2794\n')[0][0])


class RunTogether(unittest.TestCase):
    def test_only_a_loop_is_guarded(self):
        entry = '7.0/vastusSaatekirjale.xsl'
        for action in ('SINGLE', 'APART'):
            errors, out = errors_at(entry, 3289, f'for-each\t{action}\tx')
            self.assertEqual([], errors)
            self.assertRegex(out, rf'\tfor-each\t{action}\tx\n')
        self.assertEqual([], errors_at('5.1/ambulatoorne.xsl', 3565, 'variable\tCOMPARED\tx')[0])
        self.assertEqual([], errors_at('5.1/ambulatoorne.xsl', 2415, 'for-each\tSPACE\tx')[0])
        module = 'module\tstrict/units.xsl\tx\n'
        self.assertEqual([], errors_at('5.1/ambulatoorne.xsl', 3404, 'call-template\tUNITS\tx', module)[0])
        self.assertIn('need the module strict/units.xsl',
                      errors_at('5.1/ambulatoorne.xsl', 3404, 'call-template\tUNITS\tx')[0][0])
        self.assertIn('UNITS are for', errors_at('5.1/ambulatoorne.xsl', 3403, 'span\tUNITS\tx', module)[0][0])
        for site in ('for-each\tKEEP\tx', 'for-each\tSINGLE\tx\twidth:15px', 'for-each\tREFERENCE\tx',
                     'for-each\tCOMPARED\tx'):
            self.assertIn('SINGLE, SPACE, UNITS are for', errors_at(entry, 3289, site)[0][0], site)
        self.assertIn('SINGLE, SPACE, UNITS are for', errors_at(entry, 2855, 'td\tSINGLE\tx')[0][0])


class AttributeResult(unittest.TestCase):
    def test_only_a_kept_cell_of_results_alone_reads_attributes(self):
        entry = '5.0/vastusSaatekirjale.xsl'
        line = f'attribute-result\t{entry}\t1318\n'
        errors, out = errors_at(entry, 1318, 'td\tKEEP\tx', line)
        self.assertEqual([], errors)
        self.assertRegex(out, r'\nattribute-result\tR[0-9a-f]{12}\n')
        for site in ('td\tDROP\tx', None):
            self.assertIn('no cell that writes results alone', ' '.join(errors_at(entry, 1318, site, line)[0]))
        xsl = 'xmlns:xsl="http://www.w3.org/1999/XSL/Transform"'
        value = '<xsl:value-of select="$a/urn:value"/>'
        for inside, fits in ((value, True), (value * 2, True), ('', False), ('x' + value, False), (value + '<b/>', False),
                             ('<xsl:value-of select="urn:value/@value"/>', False),
                             ('<xsl:for-each select="$a/urn:value"/>', False)):
            self.assertEqual(fits, builder.writes_only_results(builder.parse(f'<td {xsl}>{inside}</td>'.encode())), inside)


class AlwaysDrawn(unittest.TestCase):
    ENTRY = '7.0/vastusSaatekirjale.xsl'

    def test_only_a_condition_on_an_older_version_always_holds(self):
        errors, out = errors_at(self.ENTRY, 2791, 'if\tALWAYS\tx')
        self.assertEqual([], errors)
        self.assertRegex(out, r'\tif\tALWAYS\tx\n')
        self.assertEqual([], errors_at(self.ENTRY, 2774, 'if\tNAME\tx')[0])
        # A newer version, another condition, a condition that is dropped, and an element.
        for line, site in ((2794, 'if\tALWAYS\tx'), (2855, 'td\tALWAYS\tx'), (2791, 'if\tKEEP\tx'), (2791, 'if\tDROP\tx')):
            self.assertIn('ALWAYS and NAME are for', errors_at(self.ENTRY, line, site)[0][0], (line, site))
        self.assertIn('ADEQUACY is for', errors_at(self.ENTRY, 2791, 'if\tADEQUACY\tx')[0][0])

    def test_nothing_is_added_outside_the_pathology_table(self):
        # The same condition stands round the block of the referring doctor, which it leaves out on purpose.
        for action in ('ALWAYS', 'NAME'):
            self.assertIn('for the pathology table alone',
                          errors_at('9.0/saatekiri.xsl', 161, f'if\t{action}\tx')[0][0])
        self.assertIn('for the pathology table alone', errors_at('8.0/elustamine.xsl', 3303, 'td\tADEQUACY\tx')[0][0])

    def test_a_condition_that_guards_more_than_cells_never_always_holds(self):
        xsl = 'xmlns:xsl="http://www.w3.org/1999/XSL/Transform"'
        for inside, fits in (('<td><p>x</p></td>', True), ('<xsl:for-each select="a"><td/></xsl:for-each>', True),
                             ('<xsl:variable name="a"><p/></xsl:variable><th/>', True), ('<p/>', False), ('x<td/>', False),
                             ('<td/><xsl:value-of select="a"/>', False), ('<td/><xsl:call-template name="a"/>', False),
                             ('<xsl:if test="a"><tr/></xsl:if>', False)):
            tree = builder.parse(f'<xsl:if {xsl} test="a">{inside}</xsl:if>'.encode())
            self.assertEqual(fits, builder.writes_only_cells(tree), inside)


class DoubledClass(unittest.TestCase):
    def test_a_class_written_twice_is_known_by_the_rule_for_it_once(self):
        rules = [('.ab', {'color': 'red'}), ('.x', {'border-left': '1px'})]
        self.assertEqual([], list(builder.css_problems(rules, [], [], ['ab', 'abab', 'xx'])))
        self.assertEqual(['text', 'box'], [builder.flag_kind(rules, token) for token in ('abab', 'xx')])
        for token in ('aba', 'ababab', 'abcd'):
            self.assertEqual(1, len(list(builder.css_problems(rules, [], [], [token]))), token)


class NamesInCss(unittest.TestCase):
    def test_a_name_cut_short_by_an_unknown_character_is_refused(self):
        self.assertEqual(['part-Töö', 'a_1'], [m.group(1) for m in builder.names_after('#', '#part-Töö .x #a_1{')])
        for text in ('#part-To\u0308o\u0308', '#a\u200db', '#a\u2116', '#\u0308a'):
            with self.subTest(text=text), self.assertRaisesRegex(ValueError, 'cannot be read'):
                list(builder.names_after('#', text))

    def test_an_id_a_template_builds_is_known_only_when_every_call_passes_its_text(self):
        def ids(param='<xsl:param name="b"/>', call='<xsl:with-param name="b">mother</xsl:with-param>', more=''):
            sheet = ('<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="1.0">'
                     f'<xsl:template name="t">{param}<div id="{{$b}}"/></xsl:template>'
                     '<xsl:template match="/"><xsl:call-template name="t"><xsl:with-param name="b">child</xsl:with-param>'
                     f'</xsl:call-template><xsl:call-template name="t">{call}</xsl:call-template>{more}</xsl:template>'
                     '</xsl:stylesheet>')
            root = builder.XSL_ROOT
            with tempfile.TemporaryDirectory() as folder:
                (Path(folder) / 'a.xsl').write_text(sheet, encoding='utf-8')
                builder.XSL_ROOT = Path(folder)
                # The builder reads each stylesheet once, by its name.
                builder.module_bytes.cache_clear()
                try:
                    return builder.selected_ids(['a.xsl'])[0]
                finally:
                    builder.XSL_ROOT = root
                    builder.module_bytes.cache_clear()

        self.assertEqual({'mother', 'child'}, ids())
        for change in ({'call': ''}, {'call': '<xsl:with-param name="b" select="@x"/>'},
                       {'call': '<xsl:with-param name="b"><xsl:value-of select="@x"/></xsl:with-param>'},
                       {'param': '<xsl:param name="b" select="@x"/>'},
                       {'param': '<xsl:param name="b"/><xsl:variable name="b" select="@x"/>'},
                       {'param': '<xsl:variable name="b" select="@x"/>'}):
            with self.subTest(change=change), self.assertRaisesRegex(ValueError, 'cannot be bounded'):
                ids(**change)



class RuntimeLookups(unittest.TestCase):
    """A stylesheet that reads a vocabulary at run time: a published file is pinned, an unpublished one needs a module."""
    LABELS = '9.0/PS/epSOSDisplayLabels.xml'
    MATCH = '/n1:SNOMEDCTInformation/n1:SNOMEDCTEntry'

    def modules(self, entry, names, match=True):
        """What the builder says of the look-ups of an entry whose only module defines these templates."""
        templates = ''.join(f'<xsl:template name="{name}"' + (f' match="{self.MATCH}"/>' if name == 'show-unknownInfo' and match else '/>')
                            for name in names)
        with tempfile.NamedTemporaryFile('w', suffix='.xsl', dir=builder.XSL_ROOT / 'strict', prefix='test') as module:
            module.write(f'<xsl:stylesheet version="3.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:n1="urn:hl7-org:v3">{templates}</xsl:stylesheet>')
            module.flush()
            name = 'strict/' + Path(module.name).name
            with tempfile.TemporaryDirectory() as folder:
                (Path(folder) / 'one.tsv').write_text(f'entry\t{entry}\tpilot\ttest\nmodule\t{name}\ttest\n', encoding='utf-8')
                builder.SOURCES = Path(folder)
                out, errors = builder.build()
        return [e for e in errors if 'reads' in e], out

    UNPUBLISHED = ['show-noneFlavor', 'show-unknownInfo', 'show-unitMeasures', 'check-unitMeasures']

    def test_a_missing_vocabulary_without_a_module_is_refused(self):
        errors, _ = self.modules('9.0/main.xsl', [])
        self.assertEqual(4, len(errors), errors)
        self.assertIn('show-noneFlavor of 9.0/PS/cdaCommon.xsl reads 9.0/EpsosRepository/NullFlavor.xml', errors[0])

    def test_each_reader_of_a_missing_vocabulary_must_be_replaced(self):
        for left in self.UNPUBLISHED:
            errors, _ = self.modules('9.0/main.xsl', [name for name in self.UNPUBLISHED if name != left])
            self.assertEqual(1, len(errors), errors)
            self.assertIn(left, errors[0])

    def test_a_reader_that_also_matches_must_be_replaced_for_both(self):
        errors, _ = self.modules('9.0/main.xsl', self.UNPUBLISHED, match=False)
        self.assertEqual(1, len(errors), errors)
        self.assertIn('show-unknownInfo', errors[0])

    def test_a_published_vocabulary_is_pinned(self):
        errors, out = self.modules('9.0/main.xsl', self.UNPUBLISHED)
        self.assertEqual([], errors)
        digest = builder.hashlib.sha256((builder.XSL_ROOT / self.LABELS).read_bytes()).hexdigest()
        self.assertIn(f'resource\t9.0/main.xsl\t{self.LABELS}\t{digest}\n', out)

    def test_a_vocabulary_missing_in_one_version_is_not_taken_from_another(self):
        errors, out = self.modules('4.0/main.xsl', self.UNPUBLISHED)
        self.assertEqual(1, len(errors), errors)
        self.assertIn('show-displayLabels of 4.0/PS/cdaCommon.xsl reads 4.0/PS/epSOSDisplayLabels.xml', errors[0])
        self.assertNotIn('epSOSDisplayLabels', out)
        self.assertEqual([], self.modules('4.0/main.xsl', self.UNPUBLISHED + ['show-displayLabels'])[0])

    def test_a_look_up_that_cannot_be_read_is_refused(self):
        tree = lambda select, more='': {'x.xsl': builder.parse((
            '<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"><xsl:param name="dir" select="\'../d\'"/>'
            f'<xsl:template name="t">{more}<xsl:value-of select="{select}"/></xsl:template></xsl:stylesheet>').encode())}
        variable = '<xsl:variable name="f" select="concat($dir,\'/a.xml\')"/>'
        self.assertEqual([('x.xsl', 't', '../d/a.xml')], builder.lookups(tree('document($f)/a', variable), ['x.xsl']))
        self.assertEqual([('x.xsl', 't', 'b.xml')], builder.lookups(tree("document('b.xml')/a"), ['x.xsl']))
        for select, more in (('document(@href)', ''), ('document($f)', ''), ('document($f)', variable + variable),
                             ("document('b.xml', /)", ''), ("document('b.xml')/a[document(@x)]", ''), ("doc('b.xml')", ''),
                             ("document ('b.xml')", ''), ("unparsed-text('b.xml')", '')):
            with self.assertRaises(ValueError, msg=select):
                builder.lookups(tree(select, more), ['x.xsl'])


if __name__ == '__main__':
    unittest.main()
