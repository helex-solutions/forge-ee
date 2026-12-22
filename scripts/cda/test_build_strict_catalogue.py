#!/usr/bin/env python3
"""The builder's rule for a style accepted at one place, on the stylesheets it is needed for.

    python3 scripts/cda/test_build_strict_catalogue.py

StrictPlaceStyleTest covers the same rule in the renderer, StrictRuleSyncTest that both hold the same lists.
"""
import importlib.util
import tempfile
import unittest
from pathlib import Path

SPEC = importlib.util.spec_from_file_location('builder', Path(__file__).with_name('build-strict-catalogue.py'))
builder = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(builder)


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


if __name__ == '__main__':
    unittest.main()
