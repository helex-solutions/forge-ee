#!/usr/bin/env python3
"""Write the synthetic lab-view cases the strict lab port is checked against.

Each case is a real sample's header with one synthetic lab section (or several, for the section cases). Together with
forge-ee's real samples they are opened in headless Chrome (scripts/cda/lab-view-baseline.py) to record what the
published script draws; the strict port must draw the same logical table, or refuse where `expected.tsv` says so.

A case that the port must refuse, or where it corrects what the published page shows, sits in its own document, next
to a near-identical twin that renders the same as the page, so the refusal or correction is shown to come from the
trigger and nothing else.

    python3 scripts/cda/make-lab-view-cases.py
"""
import random
import re
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SAMPLES = ROOT / 'forge-ee/src/test/resources/org/helex/forge/cda/samples'
PAGES = ROOT / 'forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl/strict-pages/cases'
OUT = ROOT / 'forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl/strict-labs/cases'


def lab_section(path):
    """The top-level lab section of a real sample, its component wrapper included, as written."""
    text = (SAMPLES / path).read_text(encoding='utf-8')
    code = text.index('code="ANA" codeSystem="1.3.6.1.4.1.28284.6.2.2.11.4"')
    start = [m.start() for m in re.finditer(r'<component[\s>]', text[:text.rindex('<section', 0, code)])][-1]
    depth = 0
    for m in re.compile(r'<component[\s>]|</component>').finditer(text, start):
        depth += -1 if m.group().startswith('</') else 1
        if depth == 0:
            return text[start:m.end()]
    raise ValueError(path)


def frame(path, code=None, root=SAMPLES):
    base = (root / path).read_text(encoding='utf-8')
    if code:
        old, new = code
        assert base.count(old) >= 1, path
        base = base.replace(old, new)
    s = base.index('<structuredBody')
    s = base.index('>', s) + 1
    e = base.index('</structuredBody>')
    return base[:s], base[e:]


V81 = frame('CDA_Epikriis.xml')
# A 9.0 referral reaches the script lab view only with a document type other than 63.5/63.6/63.7.
V80 = frame('readable/EPICRISIS_INPATIENT_V9.xml')
V90 = frame('referral/saatekiri_analuusile.xml', ('code="63.6"', 'code="63.1"'))


def section(entries, nested='', code='ANA'):
    return ('<component><section classCode="DOCSECT" moodCode="EVN">'
            f'<code code="{code}" codeSystem="1.3.6.1.4.1.28284.6.2.2.11.4" displayName="Laboratoorsed uuringud"/>'
            '<title>Laboratoorsed uuringud</title><text>synthetic</text>\n' + '\n'.join(entries) + nested
            + '\n</section></component>')


def doc(entries, comment, version=V81, body=None):
    head, tail = version
    return head + '\n<!-- ' + comment + ' -->\n' + (body if body is not None else section(entries)) + '\n' + tail


def spec(t):
    return ('<ext:specimen><ext:productOf><ext:process moodCode="EVN"><ext:effectiveTime value="%s"/>'
            '</ext:process></ext:productOf></ext:specimen>' % t)


def ana(value='', ref='', text='', interp='', inner=''):
    return ('<entryRelationship typeCode="REFR"><observation classCode="OBS" moodCode="EVN">'
            '<code code="ANA" codeSystem="1.3.6.1.4.1.28284.6.2.2.5.1"/>' + (f'<text>{text}</text>' if text else '')
            + value + (f'<interpretationCode><originalText>{interp}</originalText></interpretationCode>' if interp else '')
            + ref + inner + '</observation></entryRelationship>')


def rng(value='', text=''):
    return ('<referenceRange typeCode="REFV"><observationRange>' + (f'<text>{text}</text>' if text else '') + value
            + '</observationRange></referenceRange>')


def proc(name, body, time='201405161030', sample='201405160900', status='completed', ptext='', extra='', code=None):
    code = code if code is not None else (
        f'<code code="X{zlib.crc32(name.encode()) % 100000}" codeSystem="2.16.840.1.113883.6.1" displayName="{name}"/>')
    return ('<entry typeCode="COMP"><procedure classCode="PROC" moodCode="EVN">' + code
            + (f'<text>{ptext}</text>' if ptext else '') + f'<statusCode code="{status}"/>'
            + (f'<effectiveTime value="{time}"/>' if time is not None else '') + (spec(sample) if sample else '')
            + extra + body + '</procedure></entry>')


def pq(v, unit='mmol/L'):
    return f'<value xsi:type="PQ" value="{v}" unit="{unit}"/>'


def ivl(low=None, high=None, li=None, hi=None, unit='mmol/L', t='IVL_PQ'):
    x = f'<value xsi:type="{t}"' + (f' unit="{unit}"' if unit else '') + '>'
    if low is not None:
        x += f'<low value="{low}"' + (f' inclusive="{li}"' if li else '') + '/>'
    if high is not None:
        x += f'<high value="{high}"' + (f' inclusive="{hi}"' if hi else '') + '/>'
    return x + '</value>'


def param(name, body, extra=''):
    return ('<entryRelationship typeCode="COMP"><observation classCode="OBS" moodCode="EVN">'
            f'<code code="P{zlib.crc32(name.encode()) % 100000}" codeSystem="2.16.840.1.113883.6.1" displayName="{name}"/>'
            + extra + body + '</observation></entryRelationship>')


def report(n):
    return f'<reference typeCode="REFR"><externalDocument><id root="1.2.3" extension="R-{n}"/></externalDocument></reference>'


def deeper(value='', ref='', text=''):
    """An observation inside the analysis (or parameter) that holds a result of its own."""
    return ana(value, ref, text).replace('code="ANA"', 'code="R"').replace('typeCode="REFR"', 'typeCode="COMP"')


def antibiotic(name, body):
    return ('<entryRelationship typeCode="COMP"><procedure classCode="PROC" moodCode="EVN">'
            f'<code code="AB" displayName="{name}"/><statusCode code="completed"/>' + body
            + '</procedure></entryRelationship>')


def culture(*antibiotics):
    return proc('culture', '<entryRelationship typeCode="COMP"><procedure classCode="PROC" moodCode="EVN">'
                '<code code="C1" displayName="samastamine"/><statusCode code="completed"/>' + ''.join(antibiotics)
                + '</procedure></entryRelationship>')


def nested(name, observation, outer=''):
    """The same observation inside an analysis with this reference, at each of the three levels."""
    return [proc(name, ana(ref=outer, inner=observation.replace('code="ANA"', 'code="R"'))),
            proc('paneel', param(name, observation + outer)), culture(antibiotic(name, observation + outer))]


def flat(name, observation):
    """What it must read like: the observation is the analysis."""
    return [proc(name, observation), proc('paneel', param(name, observation)), culture(antibiotic(name, observation))]


def named(name, observation):
    return observation.replace('code="R"', f'code="R" displayName="{name}"', 1)


HALF = '<value xsi:type="IVL_PQ"><low value="136" unit="mmol/L"/><high value="145"/></value>'
NA, K = rng(ivl('136', '145')), rng(ivl('3.5', '5.1'))
# References with nothing to compare a result with, and what is shown when that of the analysis is NA.
NO_REFERENCE = [('tühi', rng()), ('väärtuseta', rng('<value xsi:type="IVL_PQ"/>')),
                ('muu', rng('<value xsi:type="CD" nullFlavor="OTH" displayName="muu"/>')), ('teadmata', rng('<value xsi:type="IVL_PQ" nullFlavor="UNK"/>')), ('tekst', rng(text='vt markust'))]
# A text or a name as the value of a reference, and what is shown when that of the analysis is NA.
TEXT_REFERENCE = [('ED', rng('<value xsi:type="ED">vt markust</value>'), rng(ivl('136', '145'), 'vt markust')),
                  ('ST', rng('<value xsi:type="ST">vt markust</value>'), rng(ivl('136', '145'), 'vt markust')),
                  ('CD', rng('<value xsi:type="CD" code="N" displayName="norm"/>'), rng(ivl('136', '145'), 'norm'))]
CODED = rng('<value xsi:type="CD" code="NEG" displayName="negatiivne"/>')
# The page marks every number beside a code. The module does so only when the name of the code has a digit.
CODED_RANGE = rng('<value xsi:type="CD" code="N" displayName="tase 1"/>')
SAID = [('tühi', NA), ('väärtuseta', NA), ('muu', rng(ivl('136', '145'), 'muu')), ('teadmata', NA), ('tekst', rng(ivl('136', '145'), 'vt markust'))]

OWN = [('tekst', '<value xsi:type="ST">vt allpool</value>'), ('ühikuta', '<value xsi:type="INT" value="140"/>'),
       ('kood', '<value xsi:type="CD" code="Q" displayName="kvalitatiivne"/>'), ('teine ühik', pq('4.0', 'g/L'))]


def text(v, unit=''):
    """A result written as text. The page compares it with nothing."""
    return f'<value xsi:type="ED"' + (f' unit="{unit}"' if unit else '') + f'>{v}</value>'


def apart(v, unit):
    """As the published samples write one: the unit in a second value that holds nothing else."""
    return text(v) + f'<value xsi:type="PQ" unit="{unit}"/>'


def marked(v, unit, reference):
    """Drawn with a mark beside this reference: the page marks a number beside a name."""
    return ana(pq(v, unit), rng(f'<value xsi:type="CD" code="N" displayName="{reference}"/>'))


def unmarked(v, unit, reference):
    """Drawn without a mark beside this reference."""
    return ana(pq(v, unit), rng(text=reference))


def uncompared(v, unit, reference):
    """Drawn with the words for a result in another unit than its reference."""
    return ana(text(v + ' [võrdlemata: erinev ühik]', unit), rng(text=reference))


def unread(v, unit=''):
    """Drawn with the words for a text that cannot be compared with its reference, 3.5 - 7.5."""
    return ana(text(v + ' [võrdlemata]', unit), rng(text='3.5 - 7.5'))


def bounds(low, high):
    """A reference from 136 to 145 with a unit on each bound."""
    return (f'<value xsi:type="IVL_PQ"><low value="136" unit="{low}"/><high value="145" unit="{high}"/></value>'
            .replace(' unit=""', ''))


def ratio(numerator, denominator, one='', other=''):
    return (f'<value xsi:type="RTO"><numerator value="{numerator}" unit="{one}"/><denominator value="{denominator}"'
            f' unit="{other}"/></value>').replace(' unit=""', '')


def beside_words(v, unit='', said='3.5 - 7.5'):
    """Drawn with the words for a result that is not compared, beside a reference written as text."""
    return ana(text(v + ' [võrdlemata]', unit), rng(text=said))


FIO2 = rng(ivl('3.5', '7.5', unit='%'))
# Pairs of a result and a range in one unit, as the page takes them all to be: compared, the unit of the range shown
# only where it is written otherwise. A line for each kind of spelling that does not count, and for no unit.
ONE_UNIT = [('mmol/L', 'mmol/L', ''), ('', 'mmol/L', ''), (' ', 'mmol/L', ''), ('mmol/L', '', ''),
            (' mmol/L ', 'mmol/L', '')] + [(u, r, r) for u, r in (
                ('mmol / L', 'mmol/L'), ('mmol/l', 'mmol/L'), ('G/L', 'g/L'), ('10^9/L', '10*9/L'),
                ('10E9/L', '10*9/L'), ('10⁹/L', '10*9/L'), ('x10^9/L', '10*9/L'), ('×10⁹/L', '10*9/L'),
                ('*10^12/L', '10*12/L'), ('\u00b5mol/L', '\u03bcmol/L'), ('umol/L', '\u00b5mol/L'), ('mcg/L', '\u00b5g/L'),
                ('mg\u2044L', 'mg/L'), ('mg\u2215L', 'mg/L'), ('/min', '1/min'), ('1/L', '/L'), ('mmHg', 'mm[Hg]'),
                ('Cel', '\u00b0C'), ('IU/L', '[iU]/L'), ('m[iU]/L', 'mIU/L'))]
# Pairs in two units: not compared.
TWO_UNITS = [('g/L', 'mmol/L'), ('G/L', '10*9/L'), ('U/L', 'IU/L'), ('mg/L', 'g/L'), ('%', 'L/L'), ('m2', 'm\u00b2'),
             ('RÜ/L', 'IU/L'), ('10*9/L', '10*6/L'), ('mg/dL', 'mg/L')]
# Each with what the page draws for the document that reads as it should.
UNITS = [(f'{u} ja {r}', ana(pq('150', u), rng(ivl('136', '145', unit=r))),
          marked('150', u, '136 - 145' + (f' {shown}' if shown else ''))) for u, r, shown in ONE_UNIT]
UNITS += [(f'{v} {u} ja {r}', ana(pq(v, u), rng(ivl('136', '145', unit=r))), uncompared(v, u, f'136 - 145 {r}'))
          for u, r in TWO_UNITS for v in ('4.0', '140')]
# The unit "1" is another unit than a real one, but not than one that names a pure number.
UNITS += [
    ('1 ja mmol/L', ana(pq('150', '1'), NA), uncompared('150', '1', '136 - 145 mmol/L')),
    ('mmol/L ja 1', ana(pq('140'), rng(ivl('136', '145', unit='1'))), uncompared('140', 'mmol/L', '136 - 145')),
    ('1 ja 1', ana(pq('150', '1'), rng(ivl('136', '145', unit='1'))), marked('150', '1', '136 - 145')),
    ('1 ja ühikuta', ana(pq('150', '1'), rng(ivl('136', '145', unit=''))), marked('150', '1', '136 - 145')),
    ('1 ja {ratio}', ana(pq('1.3', '1'), rng(ivl('0.9', '1.2', unit='{ratio}'))), marked('1.3', '1', '0.9 - 1.2')),
    ('pH ja 1', ana(pq('7.4', 'pH'), rng(ivl('7.35', '7.45', unit='1'))), unmarked('7.4', 'pH', '7.35 - 7.45')),
    ('piir 1', ana(pq('5'), rng(bounds('1', '1'))), uncompared('5', 'mmol/L', '136 - 145')),
    ('tekst ja 1', ana(apart('21.0', '1'), FIO2), uncompared('21.0', '1', '3.5 - 7.5 %')),
]
UNITS += [
    ('piirides', ana(pq('4.0', 'g/L'), rng(bounds('mmol/L', 'mmol/L'))), uncompared('4.0', 'g/L', '136 - 145 mmol/L')),
    ('piirides aste', ana(pq('150', '10^9/L'), rng(bounds('10*9/L', '10*9/L'))), marked('150', '10^9/L', '136 - 145 10*9/L')),
    ('ühe piiri ühik', ana(pq('150'), rng(bounds('mmol/L', ''))), marked('150', 'mmol/L', '136 - 145')),
    ('ühe piiri muu ühik', ana(pq('150', 'g/L'), rng(bounds('', 'mmol/L'))), uncompared('150', 'g/L', '136 - 145 mmol/L')),
    ('piirid eri kirjas', ana(pq('150'), rng(bounds('mmol/L', 'mmol/l'))), marked('150', 'mmol/L', '136 mmol/L - 145 mmol/l')),
    ('piirid eri kirjas ühikuta', ana(pq('150', ''), rng(bounds('mmol/L', 'mmol/l'))), marked('150', '', '136 mmol/L - 145 mmol/l')),
    ('normis', ana(pq('140', 'mmol/l'), NA), unmarked('140', 'mmol/l', '136 - 145 mmol/L')),
    ('üks piir', ana(pq('4.0', 'g/L'), rng(ivl(low='10', li='true'))), uncompared('4.0', 'g/L', '&gt;=10 mmol/L')),
    ('vahemik', ana('<value xsi:type="IVL_PQ"><low value="10" unit="l/min"/><high value="12" unit="l/min"/></value>',
                    rng(ivl('2', '4', unit='mL/min'))), uncompared('&lt;12 &gt;10', 'l/min', '2 - 4 mL/min')),
    ('vahemik viiteta', ana('<value xsi:type="IVL_PQ"><low value="10" unit="l/min"/><high value="12" unit="mL/min"/></value>'),
     ana(text('&lt;12 &gt;10', 'l/min - mL/min'))),
    ('suhe', ana(ratio(5, 1, 'mg', 'mL')), ana(text('5:1', 'mg / mL'))),
    ('suhe ühe ühikuga', ana(ratio(5, 1, '', 'mL')), ana(text('5:1', '1 / mL'))),
    ('suhe ühikuta', ana(ratio(5, 1)), ana(text('5:1'))),
    ('suhe ja viide', ana(ratio(1, 80, 'mg', 'mL'), rng(ratio(1, 40, 'g', 'mL'))), uncompared('1:80', 'mg / mL', '1:40 g / mL')),
    ('suhe ja viide, nimetaja', ana(ratio(1, 80, 'mg', 'L'), rng(ratio(1, 40, 'mg', 'mL'))), uncompared('1:80', 'mg / L', '1:40 mg / mL')),
    ('suhe ja viide, üks ühik', ana(ratio(1, 80, 'mg', 'ml'), rng(ratio(1, 40, 'mg', 'mL'))), marked('1:80', 'mg / ml', '1:40 mg / mL')),
    # What says nothing, or is no quantity, is not compared by its unit, and there is nothing to add to it.
    ('tulemuseta', ana('<value xsi:type="PQ" unit="g/L"/>', NA), ana('<value xsi:type="PQ" unit="g/L"/>', rng('<value xsi:type="CD" code="N" displayName="136 - 145 mmol/L"/>'))),
    ('kood', ana('<value xsi:type="CD" code="NEG" displayName="negatiivne"/>', NA),
     beside_words('negatiivne', said='136 - 145')),
]


def in_words(said):
    return rng(f'<value xsi:type="ED">{said}</value>')


IN_WORDS = in_words('3.5 - 7.5')


TEXTS = [
    ('üle', ana(apart('21.0', '%'), FIO2), marked('21.0', '%', '3.5 - 7.5')),
    ('normis', ana(apart('5.0', '%'), FIO2), unmarked('5.0', '%', '3.5 - 7.5')),
    ('tühikutega', ana(apart(' 21.0 ', '%'), FIO2), marked('21.0', '%', '3.5 - 7.5')),
    ('teine ühik', ana(apart('21.0', 'g/L'), FIO2), uncompared('21.0', 'g/L', '3.5 - 7.5 %')),
    ('sõna', ana(apart('negatiivne', '%'), FIO2), beside_words('negatiivne', '%')),
    ('sõna teises ühikus', ana(apart('negatiivne', 'g/L'), FIO2), beside_words('negatiivne', 'g/L', '3.5 - 7.5 %')),
    ('ühikuta', ana(text('21.0'), FIO2), marked('21.0', '', '3.5 - 7.5')),
    ('märgiga', ana(text('-1'), FIO2), marked('-1', '', '3.5 - 7.5')),
    ('ühik samas', ana(text('21.0', '%'), FIO2), marked('21.0', '%', '3.5 - 7.5')),
    ('ST', ana(text('5').replace('ED', 'ST'), rng(ivl(high='10'))), unmarked('5', '', '&lt;10')),
    ('ülemine piir', ana(text('12'), rng(ivl(high='10'))), marked('12', '', '&lt;10')),
    ('piiril', ana(text('7.50'), rng(ivl('3.5', '7.5', hi='true'))), unmarked('7.50', '', '3.5 - 7.5')),
    # A comma is a decimal sign, but not where it can mean a thousand.
    ('koma', ana(text('9,5'), FIO2), marked('9,5', '', '3.5 - 7.5')),
    ('koma normis', ana(apart('3,6', '%').replace('ED', 'ST'), FIO2), unmarked('3,6', '%', '3.5 - 7.5')),
    ('koma nullist', ana(text('0,125'), FIO2), marked('0,125', '', '3.5 - 7.5')),
    ('koma ja miinus', ana(text('-0,125'), FIO2), marked('-0,125', '', '3.5 - 7.5')),
    ('tuhat', ana(text('1,234'), FIO2), unread('1,234')),
    ('tuhat plussiga', ana(text('+1,234').replace('ED', 'ST'), FIO2), unread('+1,234')),
    # Another text with a digit is not compared, and says so; two units come first.
    ('alla', ana(apart('&lt;5', '%'), FIO2), unread('&lt;5', '%')),
    ('üle piiri', ana(text('&gt;100').replace('ED', 'ST'), FIO2), unread('&gt;100')),
    ('tühik', ana(text('1 000'), FIO2), unread('1 000')),
    ('alla teises ühikus', ana(apart('&lt;5', 'g/L'), FIO2), uncompared('&lt;5', 'g/L', '3.5 - 7.5 %')),
    # A no-break space between two numbers stays a space; "INF" is a word; nothing is compared with numbers in a text.
    ('kõva tühik', ana(text('4&#xA0;5'), FIO2), unread('4 5')),
    ('kõva tühik arvus', ana('<value xsi:type="PQ" value="4&#xA0;5"/>'), ana('<value xsi:type="PQ" value="4 5"/>')),
    ('kitsas tühik', ana(text('4&#x2009;5'), FIO2), unread('4&#x2009;5')),
    ('nähtamatu', ana(text('4&#x200B;5'), FIO2), unread('4&#x200B;5')),
    ('lõpmatus', ana(text('INF'), FIO2), beside_words('INF')),
    # A reference written as text is compared when it is certain what it means, and else says that it is not.
    ('sõnades', ana(pq('5.0', '%'), IN_WORDS), unmarked('5.0', '%', '3.5 - 7.5')),
    ('sõnades väljas', ana(pq('9.5', '%'), IN_WORDS), marked('9.5', '%', '3.5 - 7.5')),
    ('sõnades tekst', ana(text('9.5'), IN_WORDS), marked('9.5', '', '3.5 - 7.5')),
    ('sõnades alla', ana(pq('5.0', '%'), in_words('alla 5,0')), marked('5.0', '%', 'alla 5,0')),
    ('sõnades kuni', ana(pq('5.0', '%'), in_words('kuni 5')), beside_words('5.0', '%', 'kuni 5')),
    ('sõnades vanusega', ana(pq('5.0', '%'), in_words('82..98 (18a ..)')), beside_words('5.0', '%', '82..98 (18a ..)')),
    ('sõnades ja alla', ana(text('&lt;5'), IN_WORDS), beside_words('&lt;5')),
    ('sõnades tulemuseta', ana('<value xsi:type="PQ" unit="%"/>', IN_WORDS), ana('<value xsi:type="PQ" unit="%"/>', IN_WORDS)),
    ('alla tekstväärtusega', ana(text('&lt;5'), rng('<value xsi:type="ED">vt markust</value>')),
     beside_words('&lt;5', said='vt markust')),
    ('alla tekstiga', ana(text('&lt;5'), rng(text='vt markust')), ana(text('&lt;5'), rng(text='vt markust'))),
    ('tekst viitena', ana(text('21.0'), rng(text='vt markust')), ana(text('21.0'), rng(text='vt markust'))),
]
def own_alone(own):
    """One of OWN beside its range, which only the number is compared with."""
    words = re.search('displayName="([^"]*)"|>([^<]+)<', own)
    if words:
        return beside_words(words[1] or words[2], said='136 - 145')
    return uncompared('4.0', 'g/L', '136 - 145 mmol/L') if own == pq('4.0', 'g/L') else ana(own, NA)


# An analysis of 1 April with a later time below it, beside samples of 3 April: the page writes one date over both.
APRIL = [('A', dict(time='201404011000', sample=None), '201404030900'), ('B', dict(time='201404031000', sample='201404030800'), '201404030900'),
         ('C', dict(time='201404021000', sample=None), '201404030900')]


def dated(order, day=None):
    out = []
    for n, name in enumerate(order):
        _, when, below = next(x for x in APRIL if x[0] == name)
        when = dict(when, sample=when['sample'] or when['time']) if day else when
        out.append(proc(name, param('osa', ana(pq('5')), f'<effectiveTime value="{below}"/>'), extra=report(order), **when))
    return out


def stopped(body):
    return culture(antibiotic('katkestatud', body).replace('completed', 'aborted'))


def twice(first, second):
    return proc('kaks proovi', ana(pq('5')), sample=None, extra=spec(first) + spec(second))


VALUES = [
    proc('within', ana(pq('5.5'), rng(ivl('3.5', '7.5')))),
    proc('above', ana(pq('8'), rng(ivl('3.5', '7.5')))),
    proc('low-inclusive-equal', ana(pq('3.5'), rng(ivl('3.5', '7.5', li='true')))),
    proc('low-exclusive-equal', ana(pq('3.5'), rng(ivl('3.5', '7.5', li='false')))),
    proc('high-inclusive-equal', ana(pq('7.5'), rng(ivl('3.5', '7.5', hi='true')))),
    proc('low-only', ana(pq('12'), rng(ivl(low='10')))),
    proc('low-only-below', ana(pq('8'), rng(ivl(low='10', li='true')))),
    proc('high-only', ana(pq('12'), rng(ivl(high='10')))),
    proc('high-only-inclusive-equal', ana(pq('10'), rng(ivl(high='10', hi='true')))),
    proc('interval-high-only', ana(ivl(high='0.5', unit=''), rng(ivl(high='1')))),
    proc('interval-low-exclusive', ana(ivl(low='5', unit=''))),
    proc('coded', ana('<value xsi:type="CD" code="POS" displayName="positiivne"/>',
                      rng('<value xsi:type="CD" code="NEG" displayName="negatiivne"/>'))),
    proc('coded-match', ana('<value xsi:type="CD" code="NEG" displayName="negatiivne"/>',
                            rng('<value xsi:type="CD" code="NEG" displayName="negatiivne"/>'))),
    proc('code-only', ana('<value xsi:type="CD" code="A12"/>')),
    proc('ratio', ana('<value xsi:type="RTO"><numerator value="1"/><denominator value="100"/></value>',
                      rng('<value xsi:type="RTO"><numerator value="1"/><denominator value="80"/></value>'))),
    proc('ratio-against-high', ana('<value xsi:type="RTO"><numerator value="1"/><denominator value="20"/></value>',
                                   rng('<value xsi:type="IVL_RTO"><numerator><high value="1" inclusive="true"/></numerator>'
                                       '<denominator><high value="40"/></denominator></value>'))),
    proc('text-value', ana('<value xsi:type="ST">kollakas, hägune</value>', rng('<value xsi:type="ED">läbipaistev</value>'))),
    proc('ed-value', ana('<value xsi:type="ED">vaata kirjeldust</value>', CODED)),
    proc('reference-text-only', ana(pq('4'), rng(text='vanuse järgi'))),
    proc('reference-and-text', ana(pq('4'), rng(ivl('1', '5'), text='täiskasvanu'))),
    proc('no-reference', ana(pq('4'))),
    proc('no-unit-reference', ana('<value xsi:type="PQ" value="0.8"/>', rng(ivl('0.5', '1', unit='')))),
    proc('no-unit-no-reference', ana('<value xsi:type="ST">rida üks\nrida kaks</value>')),
    proc('remarks', ana(pq('4'), rng(ivl('1', '5')), text='tulemuse märkus\nteine rida', interp='normi piires'),
         ptext='analüüsi märkus\nteine rida'),
    proc('several-results', '<entryRelationship typeCode="REFR"><observation classCode="OBS" moodCode="EVN">'
         '<code code="ANA" codeSystem="1.3.6.1.4.1.28284.6.2.2.5.1"/>'
         + ''.join(ana(pq(v)).replace('code="ANA"', 'code="R"') for v in ('1', '2', '3')).replace('typeCode="REFR"', 'typeCode="COMP"')
         + '</observation></entryRelationship>'),
]

LEVELS = [
    proc('panel', ''.join(param(f'param {i}', ana(pq(str(i * 2))) + rng(ivl('1', '5'))) for i in (1, 2, 3))),
    proc('culture', '<entryRelationship typeCode="COMP"><procedure classCode="PROC" moodCode="EVN">'
         '<code code="C1" codeSystem="2.16.840.1.113883.6.1" displayName="Mikroobide samastamine"/>'
         '<statusCode code="completed"/><effectiveTime value="201405171200"/>'
         '<value xsi:type="CD" code="E1" codeSystem="1.3.6.1.4.1.28284.6.2.1.267.1" displayName="Escherichia coli"/>'
         '<entryRelationship typeCode="COMP"><procedure classCode="PROC" moodCode="EVN">'
         '<code code="AB1" codeSystem="2.16.840.1.113883.6.1" displayName="Ampitsilliin"/>'
         '<statusCode code="completed"/><effectiveTime value="201405171300"/>'
         + ana('<value xsi:type="CD" code="R" displayName="resistentne"/>', text='märkus 3', interp='tõlgendus 3')
         + '<referenceRange><observationRange><value xsi:type="CD" code="S"/></observationRange></referenceRange>'
         '</procedure></entryRelationship>'
         '<entryRelationship typeCode="COMP"><procedure classCode="PROC" moodCode="EVN">'
         '<code code="AB2" codeSystem="2.16.840.1.113883.6.1" displayName="Gentamütsiin"/>'
         '<text>level 3 note</text><statusCode code="completed"/><effectiveTime value="201405171300"/>'
         + ana(pq('2', 'mg/L')) + '</procedure></entryRelationship>'
         '<entryRelationship typeCode="COMP"><procedure classCode="PROC" moodCode="EVN">'
         '<code code="AB3" codeSystem="2.16.840.1.113883.6.1" displayName="Tsiprofloksatsiin"/>'
         '<statusCode code="nullified"/>' + ana(pq('1', 'mg/L')) + '</procedure></entryRelationship>'
         '</procedure></entryRelationship>'),
    proc('level-2 own value', param('bold by translation',
         '<value xsi:type="CD" code="Q" displayName="kvalitatiivne"><translation code="T" codeSystem="1.3.6.1.4.1.28284.6.2.1.267.9"/></value>',
         extra='<text>level 2 note</text>')),
]

TEXT = [
    proc('nbsp name', ana(pq('12', 'g L')), ptext='märkus nbsp'),
    proc('markup &lt;b&gt; &amp; {braces}', ana(pq('3'), text='a &lt; b &amp;&amp; c &gt; d')),
    proc('quote &quot;x&quot; \'y\'', ana('<value xsi:type="ST">5 &lt; 6</value>')),
    proc('narrative', ana(pq('4'), text='rida <content>sees</content> ja <br/>edasi')),
    proc('line&#10;break', ana('<value xsi:type="CD" code="Q" displayName="kaks&#10;rida"/>')),
]

GROUPS = [
    proc('a-first', ana(pq('1')), time='201405200800', sample='201405190700'),
    proc('b-same-day', ana(pq('2')), time='201405201000', sample='201405191500'),
    proc('c-other-report', ana(pq('3')), time='201405201000', sample='201405190800', extra=report(2)),
    proc('d-no-specimen', ana(pq('4')), time='201405210900', sample=None),
    proc('e-observation-time', ana(pq('5')).replace('<code code="ANA" codeSystem="1.3.6.1.4.1.28284.6.2.2.5.1"/>',
         '<code code="ANA" codeSystem="1.3.6.1.4.1.28284.6.2.2.5.1"/><effectiveTime value="201405180600"/>'),
         time=None, sample=None),
    proc('f-tie', ana(pq('6')), time='201405221000', sample='201405221000'),
    proc('g-tie', ana(pq('7')), time='201405221000', sample='201405221000', extra=report(9)),
    proc('h-tie', ana(pq('8')), time='201405221000', sample='201405221000', extra=report(3)),
    proc('i-no-time', ana(pq('9')), time=None, sample=None),
]

JQUERY = [
    # [code/@code!="ANA"] keeps an observation whose code has no @code: undefined != 'ANA'.
    proc('uncoded parameter', ana(pq('1')) + param('x', ana(pq('2'))).replace(
        '<code code="P', '<code nullFlavor="UNK" xcode="P')),
    # The last time of the last non-empty path keys the group, even one with no @value.
    proc('empty last time', ana(pq('3')).replace(
        '<code code="ANA" codeSystem="1.3.6.1.4.1.28284.6.2.2.5.1"/>',
        '<code code="ANA" codeSystem="1.3.6.1.4.1.28284.6.2.2.5.1"/><effectiveTime nullFlavor="UNK"/>'),
        time='201405231000', sample=None),
    # exists() reads the first specimen time only; the second one's value is not the key.
    proc('first specimen without time', ana(pq('4')), time='201405241000', sample=None,
         extra='<ext:specimen><ext:productOf><ext:process moodCode="EVN"><ext:effectiveTime nullFlavor="UNK"/>'
               '</ext:process></ext:productOf></ext:specimen>' + spec('201405250900')),
    proc('nameless', ana(pq('5')), code='<code code="N1" codeSystem="2.16.840.1.113883.6.1"/>'),
]

cases = {
    'values': doc(VALUES, 'values, references and abnormal flags'),
    'levels': doc(LEVELS, 'levels 1-3, bold coded results, first-path rule'),
    'groups': doc(GROUPS, 'grouping by sample day and report, ordering, ties'),
    'text': doc(TEXT, 'escaping, non-breaking spaces, narrative markup'),
    'jquery': doc(JQUERY, 'where the script\'s path language is not XPath'),
    '9.0-values': doc(VALUES, '9.0 referral: values', V90),
    '9.0-levels': doc(LEVELS, '9.0 referral: levels', V90),
    '9.0-text': doc(TEXT, '9.0 referral: text', V90),
    # How the published page flags a status at level 3, the rule the port applies at levels 1 and 2 as well.
    'status-level3-flags': doc([proc('culture', '<entryRelationship typeCode="COMP"><procedure classCode="PROC" moodCode="EVN">'
                                     '<code code="C1" displayName="samastamine"/><statusCode code="completed"/>'
                                     + ''.join('<entryRelationship typeCode="COMP"><procedure classCode="PROC" moodCode="EVN">'
                                               f'<code code="AB{i}" displayName="{name}"/><statusCode code="{status}"/>'
                                               + ana(value, rng(ivl('1', '5'))) + '</procedure></entryRelationship>'
                                               for i, (name, status, value) in enumerate([
                                                   ('ordered, no value', 'active', ''),
                                                   ('aborted, value in range', 'aborted', pq('3')),
                                                   ('aborted, value out of range', 'aborted', pq('9')),
                                                   ('nullified, value in range', 'nullified', pq('3'))]))
                                     + '</procedure></entryRelationship>')], 'statuses at level 3 against a range'),
    'status-level3': doc([proc('culture', '<entryRelationship typeCode="COMP"><procedure classCode="PROC" moodCode="EVN">'
                               '<code code="C1" displayName="samastamine"/><statusCode code="completed"/>'
                               '<entryRelationship typeCode="COMP"><procedure classCode="PROC" moodCode="EVN">'
                               '<code code="AB" displayName="antibiootikum"/><statusCode code="active"/>' + ana(pq('1'))
                               + '</procedure></entryRelationship></procedure></entryRelationship>')], 'status at level 3'),
    'attr-lt': doc([proc('lt &lt;5', ana(pq('1')))], 'a < in an attribute'),
    # Blank results and bounds at an inclusive bound of a two-sided range: no value is not 0, on the page and here.
    'inclusive-blank': doc([
        proc('empty value at 0', ana(pq(''), rng(ivl('0', '5', li='true')))),
        proc('no value at 0', ana('<value xsi:type="PQ" unit="mmol/L"/>', rng(ivl('0', '5', li='true')))),
        proc('0 at 0', ana(pq('0'), rng(ivl('0', '5', li='true'))))], 'blanks at an inclusive bound'),
    # Where a correction agrees with the page: a ratio bound past a same-way reference bound, and intervals wholly
    # outside a two-sided range, are flagged by both.
    'corrections-agree': doc([
        proc('&lt;=1:80', ana('<value xsi:type="RTO"><numerator><high value="1" inclusive="true"/></numerator><denominator><high value="80"/></denominator></value>',
             rng('<value xsi:type="IVL_RTO"><numerator><high value="1" inclusive="true"/></numerator><denominator><high value="40"/></denominator></value>'))),
        proc('&gt;=1:20', ana('<value xsi:type="RTO"><numerator><low value="1" inclusive="true"/></numerator><denominator><low value="20"/></denominator></value>',
             rng('<value xsi:type="IVL_RTO"><numerator><low value="1" inclusive="true"/></numerator><denominator><low value="40"/></denominator></value>'))),
        proc('below 1-20', ana(ivl(low='0.1', high='0.9', unit=''), rng(ivl('1', '20')))),
        proc('above 1-20', ana(ivl(low='20', high='30', unit=''), rng(ivl('1', '20', hi='true'), )))], 'corrections that agree with the page'),
    'attr-lt-quot': doc([proc('lt &lt;5 &quot;q&quot;', ana(pq('1')))], 'a < and a quote in attributes'),
    'attr-comment-close': doc([proc('close --&gt; here', ana(pq('1')))], 'a comment close in an attribute'),
    'text-comment-close': doc([proc('text', ana(pq('1'), text='a --&gt; b'))], 'a comment close in text'),
    # One block per top-level lab section, each showing the analyses of every lab section, nested ones included.
    'sections': doc(None, 'two top-level lab sections and a nested one', body=(
        section([proc('top A', ana(pq('1')))]) + '\n'
        + '<component><section classCode="DOCSECT" moodCode="EVN"><code code="X" displayName="other"/><title>Muu</title>'
          '<text>x</text>' + section([proc('nested N', ana(pq('2')))]) + '</section></component>\n'
        + section([proc('top B', ana(pq('3')))]))),
}

# Ties: V8 sorts 64 or more elements with runs and merges, not one insertion pass.
cases['groups-many'] = doc([proc('g%02d' % i, ana(pq(str(i))), time='2014052%d1000' % (i % 4),
                                 sample='2014052%d1000' % (i % 4), extra=report(i)) for i in range(90)],
                           'ninety groups on four days')
shuffle = random.Random(20261216)
times = ['2014060%d1000' % shuffle.randrange(1, 6) for _ in range(110)]
cases['groups-shuffled'] = doc([proc('s%03d' % i, ana(pq(str(i))), time=t, sample=t, extra=report(1000 + i))
                                for i, t in enumerate(times)], 'a hundred and ten groups, ties scattered')


def statuses(*codes):
    """Statuses at levels 1 and 2, against a range: the page shows each as "undefined"; the port corrects them."""
    a, b, c, d, e, f = codes
    return [proc('ordered, value out of range', ana(pq('9'), rng(ivl('1', '5'))), status=a),
            proc('aborted, value in range', ana(pq('3'), rng(ivl('1', '5'))), status=b),
            proc('ordered, no value', ana('', rng(ivl('1', '5'))), status=c),
            proc('panel', param('nullified, value in range', ana(pq('3')) + rng(ivl('1', '5')),
                                extra=f'<statusCode code="{d}"/>')
                 + param('aborted, value in range', ana(pq('3')) + rng(ivl('1', '5')),
                         extra=f'<statusCode code="{e}"/>')
                 # A coded value with a translation is drawn bold; the status text in its place is not.
                 + param('aborted, bold coded value',
                         '<value xsi:type="CD" code="Q" displayName="kvalitatiivne">'
                         '<translation code="T" codeSystem="1.3.6.1.4.1.28284.6.2.1.267.9"/></value>',
                         extra=f'<statusCode code="{f}"/>'))]


# Portal defects (the port refuses or corrects these, as the owner decided on 2026-12-16) and the twin each one is
# checked beside.
POSITIVE = '<value xsi:type="CD" code="POS" displayName="positiivne"/>'
DEFECTS = {
    'defect-status-level1': ([proc('aborted', ana(pq('1')), status='aborted')],
                             [proc('aborted', ana(pq('1')), status='completed')]),
    'defect-status-level2': ([proc('panel', param('param', ana(pq('1')), extra='<statusCode code="nullified"/>'))],
                             [proc('panel', param('param', ana(pq('1')), extra='<statusCode code="completed"/>'))]),
    'defect-status-flags': (statuses('active', 'aborted', 'active', 'nullified', 'aborted', 'aborted'),
                            statuses(*['completed'] * 6)),
    'defect-short-date': ([proc('date only', ana(pq('1')), time='20140516', sample='20140516')],
                          [proc('date only', ana(pq('1')), time='201405160000', sample='201405160000')]),
    'defect-month-overflow': ([proc('month 13', ana(pq('1')), time='201413161030', sample='201405160900')],
                              [proc('month 13', ana(pq('1')), time='201412161030', sample='201405160900')]),
    'defect-lowest-sort': ([proc('interval vs low', ana(ivl(low='9', high='10', unit=''), rng(ivl(low='9.5'))))],
                           [proc('interval vs low', ana(ivl(low='2', high='3', unit=''), rng(ivl(low='2.5'))))]),
    'defect-string-equal': ([proc('3.50 at 3.5', ana(pq('3.50'), rng(ivl('3.5', '7.5', li='true'))))],
                            [proc('3.50 at 3.5', ana(pq('3.5'), rng(ivl('3.5', '7.5', li='true'))))]),
    'defect-interval-in-range': ([proc('interval in 1-20', ana(ivl(low='5', high='10', unit=''), rng(ivl('1', '20'))))],
                                 [proc('interval in 1-20', ana(ivl(low='5', high='10', unit=''), rng(ivl(high='20'))))]),
    'defect-inclusive-result': ([proc('at most 5', ana(ivl(high='5', hi='true', unit='')))],
                                [proc('at most 5', ana(ivl(high='5', hi='false', unit='')))]),
    'defect-ratio-bound-result': ([proc('&lt;=1:40', ana(
        '<value xsi:type="RTO"><numerator><high value="1" inclusive="true"/></numerator><denominator><high value="40"/></denominator></value>',
        rng('<value xsi:type="IVL_RTO"><numerator><high value="1" inclusive="true"/></numerator><denominator><high value="40"/></denominator></value>')))],
        [proc('&lt;=1:40', ana('<value xsi:type="RTO"><numerator value="1"/><denominator value="40"/></value>',
         rng('<value xsi:type="IVL_RTO"><numerator><high value="1" inclusive="true"/></numerator><denominator><high value="40"/></denominator></value>')))]),
    'defect-dollar': ([proc('dollar', ana(pq('1'), text='hind 5$&amp; ja $$'))],
                      [proc('dollar', ana(pq('1'), text='hind 5 &amp; ja $'))]),
    'defect-attr-amp-brace': ([proc('amp &amp;{x}', ana(pq('1')))],
                              [proc('amp &amp; {x}', ana(pq('1')))]),
    # Corrected to one row per observation: drawn as the page draws the same observations in procedures of their own.
    'defect-several-ana': ([proc('two ANA', ana(pq('125', 'g/L'), rng(ivl('120', '160', unit='g/L')), text='märkus 1')
                                 + ana(pq('7.8'), rng(ivl('7.4', '9.9')), text='märkus 2') + param('param', ana(pq('3'))))],
                           [proc('two ANA', ana(pq('125', 'g/L'), rng(ivl('120', '160', unit='g/L')), text='märkus 1')),
                            proc('two ANA', ana(pq('7.8'), rng(ivl('7.4', '9.9')), text='märkus 2') + param('param', ana(pq('3'))))]),
    # Still refused (owner decision 2026-12-16): the page shows the first of each and drops the rest.
    'defect-two-values': ([proc('Hemoglobiin', ana(pq('125', 'g/L') + pq('7.8'), rng(ivl('120', '160', unit='g/L'))))],
                          [proc('Hemoglobiin', ana(pq('125', 'g/L'), rng(ivl('120', '160', unit='g/L'))))]),
    'defect-two-ranges': ([proc('Hemoglobiin', ana(pq('125', 'g/L'), rng(ivl('130', '180', unit='g/L'), 'mehed')
                                                   + rng(ivl('120', '160', unit='g/L'), 'naised')))],
                          [proc('Hemoglobiin', ana(pq('125', 'g/L'), rng(ivl('130', '180', unit='g/L'), 'mehed')))]),
    # A refusal anywhere wins over every correction: a correctable date-only time beside a refused second range.
    'defect-refusal-wins': ([proc('date only', ana(pq('1')), time='20140516', sample='20140516'),
                             proc('Hemoglobiin', ana(pq('125', 'g/L'), rng(ivl('130', '180', unit='g/L'), 'mehed')
                                                     + rng(ivl('120', '160', unit='g/L'), 'naised')))],
                            [proc('date only', ana(pq('1')), time='201405160000', sample='201405160000'),
                             proc('Hemoglobiin', ana(pq('125', 'g/L'), rng(ivl('130', '180', unit='g/L'), 'mehed')))]),
    # Interval results against a two-sided range: corrected when wholly inside, flagged (as the page does) when wholly
    # outside, not compared when it can be either. Each twin is wholly outside, which the page already flags.
    'defect-interval-open': ([proc('open interval', ana(ivl(high='5', unit=''), rng(ivl('1', '20'))))],
                             [proc('open interval', ana(ivl(low='0.1', high='0.5', unit=''), rng(ivl('1', '20'))))]),
    'defect-interval-crossing': ([proc('crossing interval', ana(ivl(low='5', high='25', unit=''), rng(ivl('1', '20'))))],
                                 [proc('crossing interval', ana(ivl(low='21', high='25', unit=''), rng(ivl('1', '20'))))]),
    # An end of the reference without a value, as HL7 writes "no lower limit": the page compares with no number and flags
    # a normal result. The twin has only the end that has a value.
    'defect-end-without-value': (
        [proc('at most', ana(pq('5'), rng('<value xsi:type="IVL_PQ" unit="mmol/L"><low nullFlavor="NINF"/><high value="9" inclusive="true"/></value>'))),
         proc('at least', ana(pq('12'), rng('<value xsi:type="IVL_PQ" unit="mmol/L"><low value="3" inclusive="true"/><high nullFlavor="PINF"/></value>')))],
        [proc('at most', ana(pq('5'), rng('<value xsi:type="IVL_PQ" unit="mmol/L"><high value="9" inclusive="true"/></value>'))),
         proc('at least', ana(pq('12'), rng('<value xsi:type="IVL_PQ" unit="mmol/L"><low value="3" inclusive="true"/></value>')))]),
    # A limit that is not known: the page flags every number, and nobody can tell for one that the known limit allows.
    'defect-limit-unknown': (
        [proc('unknown', ana(pq('2'), rng('<value xsi:type="IVL_PQ" unit="mmol/L"><low nullFlavor="UNK"/><high value="5"/></value>'))),
         proc('empty', ana(pq('3'), rng('<value xsi:type="IVL_PQ" unit="mmol/L"><low value="" inclusive="true"/><high value="6"/></value>'))),
         proc('beyond', ana(pq('9'), rng('<value xsi:type="IVL_PQ" unit="mmol/L"><low nullFlavor="UNK"/><high value="7"/></value>')))],
        [proc('unknown', ana(pq('2'), rng('<value xsi:type="IVL_PQ" unit="mmol/L"><high value="5"/></value>'))),
         proc('empty', ana(pq('3'), rng('<value xsi:type="IVL_PQ" unit="mmol/L"><high value="6"/></value>'))),
         proc('beyond', ana(pq('9'), rng('<value xsi:type="IVL_PQ" unit="mmol/L"><high value="7"/></value>')))]),
    # A ratio with a number in one part alone: no limit can be read, and the page writes a sign and half a ratio.
    'defect-ratio-half': ([proc('poolik', ana('<value xsi:type="RTO"><numerator value="1"/><denominator value="20"/></value>',
        rng('<value xsi:type="IVL_RTO"><numerator><high value="17" inclusive="true"/></numerator><denominator><high nullFlavor="UNK"/></denominator></value>')))],
        [proc('poolik', ana('<value xsi:type="RTO"><numerator value="1"/><denominator value="20"/></value>',
         rng('<value xsi:type="IVL_RTO"><numerator><high value="1" inclusive="true"/></numerator><denominator><high value="40"/></denominator></value>')))]),
    # A ratio bound result against a reference bound the other way: refused. The twin's plain ratio is compared as such.
    'defect-ratio-opposite': ([proc('&gt;=1:80', ana(
        '<value xsi:type="RTO"><numerator><low value="1" inclusive="true"/></numerator><denominator><low value="80"/></denominator></value>',
        rng('<value xsi:type="IVL_RTO"><numerator><high value="1" inclusive="true"/></numerator><denominator><high value="40"/></denominator></value>')))],
        [proc('&gt;=1:80', ana('<value xsi:type="RTO"><numerator value="1"/><denominator value="80"/></value>',
         rng('<value xsi:type="IVL_RTO"><numerator><high value="1" inclusive="true"/></numerator><denominator><high value="40"/></denominator></value>')))]),
    # The conservative refusals: shapes where the module cannot draw what the page means, or cannot reproduce how the
    # page reads them, and refuses rather than guess. Each twin is the same without the trigger, which both draw alike.
    'defect-radix': ([proc('radix result', ana(pq('0x10', ''), rng(ivl('1', '20', li='true', unit=''))))],
                     [proc('radix result', ana(pq('16', ''), rng(ivl('1', '20', li='true', unit=''))))]),
    # The script reads "3,5" as 3, so 3.2 would stand unmarked although it is below the range.
    'defect-number-in-part': ([proc('comma in a bound', ana(pq('3.2', ''), rng(ivl('3,5', '5.1', li='true', hi='true', unit=''))))],
                              [proc('comma in a bound', ana(pq('3.2', ''), rng(ivl('3.5', '5.1', li='true', hi='true', unit=''))))]),
    'defect-bound-notation': ([proc('at the bound in exponent notation', ana(pq('1e2', ''), rng(ivl('100', '200', li='true', unit=''))))],
                              [proc('at the bound in exponent notation', ana(pq('100', ''), rng(ivl('100', '200', li='true', unit=''))))]),
    # A bound is read only where the answer depends on it (XPath may skip an operand that cannot change the result):
    # here the high bound decides whether 21-25 lies outside, so it is in exponent notation. A low bound of 1e0 would
    # not be read, and the table drawn would be right without it.
    'defect-bound-not-number': ([proc('interval against an exponent bound', ana(ivl(low='21', high='25', unit=''), rng(ivl('1', '2e1', unit=''))))],
                                [proc('interval against an exponent bound', ana(ivl(low='21', high='25', unit=''), rng(ivl('1', '20', unit=''))))]),
    'defect-interval-ratio': ([proc('&lt;1:40-80', ana(
        '<value xsi:type="RTO"><numerator><high value="1"/></numerator><denominator><low value="40"/><high value="80"/></denominator></value>',
        rng('<value xsi:type="IVL_RTO"><numerator><high value="1" inclusive="true"/></numerator><denominator><high value="40"/></denominator></value>')))],
        [proc('&lt;1:40-80', ana('<value xsi:type="RTO"><numerator><high value="1"/></numerator><denominator><high value="80"/></denominator></value>',
         rng('<value xsi:type="IVL_RTO"><numerator><high value="1" inclusive="true"/></numerator><denominator><high value="40"/></denominator></value>')))]),
    'defect-ratio-no-denominator': ([proc('number against a titre', ana(pq('80', ''),
        rng('<value xsi:type="IVL_RTO"><numerator><high value="1" inclusive="true"/></numerator><denominator><high value="40"/></denominator></value>')))],
        [proc('number against a titre', ana('<value xsi:type="RTO"><numerator value="1"/><denominator value="80"/></value>',
         rng('<value xsi:type="IVL_RTO"><numerator><high value="1" inclusive="true"/></numerator><denominator><high value="40"/></denominator></value>')))]),
    # A plain ratio at an inclusive bound, its denominator equal to the bound only as a plain decimal: the page compares
    # text and flags it; the module compares the decimals (correction row 13).
    'defect-ratio-notation': ([proc('1:40.0', ana('<value xsi:type="RTO"><numerator value="1"/><denominator value="40.0"/></value>',
        rng('<value xsi:type="IVL_RTO"><numerator><high value="1" inclusive="true"/></numerator><denominator><high value="40"/></denominator></value>')))],
        [proc('1:40.0', ana('<value xsi:type="RTO"><numerator value="1"/><denominator value="40"/></value>',
         rng('<value xsi:type="IVL_RTO"><numerator><high value="1" inclusive="true"/></numerator><denominator><high value="40"/></denominator></value>')))]),
    # The same ratio, its denominator equal to the bound only in another number notation: still refused (row 13).
    'defect-ratio-bound-notation': ([proc('1:1e2', ana('<value xsi:type="RTO"><numerator value="1"/><denominator value="1e2"/></value>',
        rng('<value xsi:type="IVL_RTO"><numerator><high value="1" inclusive="true"/></numerator><denominator><high value="100"/></denominator></value>')))],
        [proc('1:1e2', ana('<value xsi:type="RTO"><numerator value="1"/><denominator value="100"/></value>',
         rng('<value xsi:type="IVL_RTO"><numerator><high value="1" inclusive="true"/></numerator><denominator><high value="100"/></denominator></value>')))]),
    'defect-interval-not-number': ([proc('interval with a dash', ana(ivl(low='-', high='5', unit=''), rng(ivl(low='2', unit=''))))],
                                   [proc('interval with a dash', ana(ivl(low='1', high='5', unit=''), rng(ivl(low='2', unit=''))))]),
    'defect-time-supplementary': ([proc('astral digit in the time', ana(pq('1')), time='20140516103\U0001D7D8')],
                                  [proc('astral digit in the time', ana(pq('1')), time='201405161030')]),
    'defect-time-nan': ([proc('time to the hour', ana(pq('1')), time='2014051610')],
                        [proc('time to the hour', ana(pq('1')), time='201405161000')]),
    'defect-value-markup': ([proc('result with a break', ana('<value xsi:type="ST">5<br/>10</value>'))],
                            [proc('result with a break', ana('<value xsi:type="ST">5 10</value>'))]),
    'defect-two-reference-values': ([proc('Hemoglobiin', ana(pq('125', 'g/L'), rng(ivl('120', '160', unit='g/L') + ivl('130', '180', unit='g/L'))))],
                                    [proc('Hemoglobiin', ana(pq('125', 'g/L'), rng(ivl('120', '160', unit='g/L'))))]),
    'defect-two-results-level3': ([proc('culture', '<entryRelationship typeCode="COMP"><procedure classCode="PROC" moodCode="EVN">'
                                         '<code code="C1" displayName="samastamine"/><statusCode code="completed"/>'
                                         '<entryRelationship typeCode="COMP"><procedure classCode="PROC" moodCode="EVN">'
                                         '<code code="AB" displayName="antibiootikum"/><statusCode code="completed"/>'
                                         + ana(pq('1', 'mg/L')) + ana(pq('2', 'mg/L'))
                                         + '</procedure></entryRelationship></procedure></entryRelationship>')],
                                  [proc('culture', '<entryRelationship typeCode="COMP"><procedure classCode="PROC" moodCode="EVN">'
                                         '<code code="C1" displayName="samastamine"/><statusCode code="completed"/>'
                                         '<entryRelationship typeCode="COMP"><procedure classCode="PROC" moodCode="EVN">'
                                         '<code code="AB" displayName="antibiootikum"/><statusCode code="completed"/>'
                                         + ana(pq('1', 'mg/L'))
                                         + '</procedure></entryRelationship></procedure></entryRelationship>')]),
    # A result kept one level deeper than its analysis (owner decision 2026-12-22, row 14). The page leaves the first
    # unmarked beside its reference; it reads the normal one and the one with a reference above it as this module does.
    'defect-nested-level1': ([proc('Naatrium', ana(inner=deeper(pq('147'), NA))),
                              proc('normal', ana(inner=deeper(pq('140'), NA))),
                              proc('reference above', ana(ref=NA, inner=deeper(pq('149')))),
                              proc('reference below', ana(pq('151'), inner=deeper(ref=NA)))],
                             [proc('Naatrium', ana(inner=deeper(pq('141'), NA))),
                              proc('normal', ana(inner=deeper(pq('140'), NA))),
                              proc('reference above', ana(ref=NA, inner=deeper(pq('149')))),
                              proc('reference below', ana(pq('143'), inner=deeper(ref=NA)))]),
    # A reference above the result and one of its own: its own decides and is shown.
    'defect-nested-both': ([proc('Kaalium', ana(ref=NA, inner=deeper(pq('6.1'), K)) + param('teine', ana(pq('6.2'), K) + NA))],
                           [proc('Kaalium', ana(pq('6.1'), K) + param('teine', ana(pq('6.2'), K)))]),
    # Several, each with a reference of its own, or with none: a row each. 140 is no result of the range 3.5 to 5.1.
    'defect-nested-several': ([proc('paneel', ana(text='ühine', inner=deeper(pq('147'), NA, 'esimene')
                                                  + deeper(pq('4.0', 'mmol/kg'), rng(ivl('3.5', '5.1', unit='mmol/kg')), 'teine') + deeper(pq('140', 'g/L')))
                                    + param('param', ana(pq('3'))))],
                              [proc('paneel', ana(pq('147'), NA, 'ühine\nesimene')),
                               proc('paneel', ana(pq('4.0', 'mmol/kg'), rng(ivl('3.5', '5.1', unit='mmol/kg')), 'ühine\nteine')),
                               proc('paneel', ana(pq('140', 'g/L'), text='ühine') + param('param', ana(pq('3'))))]),
    # A reference that is empty, null or only a text has nothing to compare with: the one of the analysis decides, as on
    # the page, and is shown, with the text beside it.
    'defect-nested-empty-reference': (
        [proc(name, ana(ref=NA, inner=deeper(pq('147'), ref))) for name, ref in NO_REFERENCE]
        + [proc('paneel', ''.join(param(name, ana(pq('147'), ref) + NA) for name, ref in NO_REFERENCE))]
        + [culture(*(antibiotic(name, ana(pq('147'), ref) + NA) for name, ref in NO_REFERENCE))],
        [proc(name, ana(pq('147'), ref)) for name, ref in SAID]
        + [proc('paneel', ''.join(param(name, ana(pq('147'), ref)) for name, ref in SAID))]
        + [culture(*(antibiotic(name, ana(pq('147'), ref)) for name, ref in SAID))]),
    # A number is compared with a number: a text or a name written as the value of a reference is none.
    'defect-nested-text-reference': (
        [proc(f'{name} {v}', ana(ref=NA, inner=deeper(pq(v), ref))) for name, ref, _ in TEXT_REFERENCE for v in ('140', '147')]
        + [proc('paneel', ''.join(param(f'{name} {v}', ana(pq(v), ref) + NA) for name, ref, _ in TEXT_REFERENCE for v in ('140', '147')))]
        + [culture(*(antibiotic(f'{name} {v}', ana(pq(v), ref) + NA) for name, ref, _ in TEXT_REFERENCE for v in ('140', '147')))]
        + [proc('kood', ana(ref=NA, inner=deeper('<value xsi:type="CD" code="NEG" displayName="neg"/>',
                                                 rng('<value xsi:type="CD" code="NEG" displayName="neg"/>'))))],
        [proc(f'{name} {v}', ana(pq(v), ref)) for name, _, ref in TEXT_REFERENCE for v in ('140', '147')]
        + [proc('paneel', ''.join(param(f'{name} {v}', ana(pq(v), ref)) for name, _, ref in TEXT_REFERENCE for v in ('140', '147')))]
        + [culture(*(antibiotic(f'{name} {v}', ana(pq(v), ref)) for name, _, ref in TEXT_REFERENCE for v in ('140', '147')))]
        + [proc('kood', ana('<value xsi:type="CD" code="NEG" displayName="neg"/>',
                            rng('<value xsi:type="CD" code="NEG" displayName="neg"/>')))]),
    # The analysis has a result of its own, the only one the page shows: the others follow it, a row each.
    'defect-nested-own-result': (
        [proc('oma', ana('<value xsi:type="INT" value="147"/>', inner=named('Kaalium', deeper(pq('6.0'), K, 'teise märkus').replace(
                  '<referenceRange', '<interpretationCode><originalText>teise tõlgendus</originalText></interpretationCode><referenceRange', 1))
                  + deeper(pq('4.0'), K)) + param('all', ana(pq('3')))),
         proc('sama', ana(pq('140'), NA, 'oma märkus', inner=deeper(pq('149')) + deeper(pq('4.0', 'g/L')))),
         proc('teadmata', ana('<value xsi:type="PQ" nullFlavor="NI"/>', NA, 'ühine', inner=deeper(pq('148'))))],
        [proc('oma', ana('<value xsi:type="INT" value="147"/>')),
         proc('oma: Kaalium', ana(pq('6.0'), K, 'teise märkus', 'teise tõlgendus')),
         proc('oma', ana(pq('4.0'), K) + param('all', ana(pq('3')))),
         proc('sama', ana(pq('140'), NA, 'oma märkus')), proc('sama', ana(pq('149'), NA)), proc('sama', uncompared('4.0', 'g/L', '136 - 145 mmol/L')),
         proc('teadmata', ana(pq('148'), NA, 'ühine'))]),
    # Results in different units, or in none: a row each. In one unit they share a row, as published.
    # Numbers of two units are not compared, and both units stand on the page (row 15).
    'defect-units': (sum((flat(name, one) for name, one, _ in UNITS), []) + nested('ümber', ana(pq('4.0', 'g/L')), NA)
                     # A result that is not shown is neither compared nor called so.
                     + [stopped(ana(pq('4.0', 'g/L'), NA))],
                     sum((flat(name, one) for name, _, one in UNITS), []) + flat('ümber', uncompared('4.0', 'g/L', '136 - 145 mmol/L'))
                     + [stopped(ana(text('4.0', 'g/L'), rng(text='136 - 145 mmol/L')))]),
    'defect-units-two-bounds': ([proc('kaks', ana(pq('150'), rng(bounds('mmol/L', 'g/L'))))],
                                [proc('kaks', ana(pq('150'), rng(bounds('mmol/L', 'mmol/L'))))]),
    # A number written as text is compared like any other (row 17).
    'defect-text-results': (sum((flat(name, one) for name, one, _ in TEXTS), []) + nested('ümber', ana(apart('21.0', '%')), FIO2)
                            + nested('tekst ees', ana(apart('21.0', '%'), TEXT_REFERENCE[0][1]), FIO2),
                            sum((flat(name, one) for name, _, one in TEXTS), []) + flat('ümber', marked('21.0', '%', '3.5 - 7.5'))
                            + flat('tekst ees', ana(pq('21.0', '%'), rng(ivl('3.5', '7.5', unit='%'), 'vt markust')))),
    # Each analysis under its own date (row 16), whichever comes first.
    'defect-dates': (dated('AB') + dated('BA') + dated('AC') + dated('CA'), dated('AB', 1) + dated('BA', 1) + dated('AC', 1) + dated('CA', 1)),
    'defect-two-sample-days': ([twice('201404010800', '201404030800')], [twice('201404030800', '201404031200')]),
    'defect-sub-sample-days': (
        [proc('paneel', param('üks', ana(pq('1')), spec('201405140900')) + param('kaks', ana(pq('2')), spec('201405160900')), sample=None)],
        # A group for each day. The name above the results of the second has no time beside it.
        [proc('paneel', param('üks', ana(pq('1'))), sample='201405140900'), proc('paneel', param('kaks', ana(pq('2'))), sample='201405160900', time=None)]),
    'defect-nested-units': (
        [proc('ühikud', ana(inner=deeper(pq('5')) + deeper(pq('90', 'mg/dL')) + deeper('<value xsi:type="INT" value="7"/>'))),
         proc('üks ühikuta', ana(inner=deeper(pq('5')) + deeper('<value xsi:type="INT" value="8"/>'))),
         proc('ühes', ana(inner=deeper(pq('5') + pq('6') + pq('90', 'mg/dL')))),
         proc('ühikuta', ana(inner=deeper(pq('5')) + deeper('<value xsi:type="PQ" nullFlavor="NI"/>', text='hiljem') + deeper(pq('90', 'mg/dL')))),
         proc('paneel', param('kaks', ana(pq('5')) + ana(pq('90', 'mg/dL')) + pq('3', 'g/L') + '<interpretationCode><originalText>oma tõlgendus</originalText></interpretationCode>')),
         culture(antibiotic('kolm', ana(pq('5')) + ana(pq('90', 'mg/dL'))))],
        [proc('ühikud', ana(pq('5'))), proc('ühikud', ana(pq('90', 'mg/dL'))), proc('ühikud', ana('<value xsi:type="INT" value="7"/>')),
         proc('üks ühikuta', ana(pq('5'))), proc('üks ühikuta', ana('<value xsi:type="INT" value="8"/>')),
         proc('ühes', ana(inner=deeper(pq('5')) + deeper(pq('6')))), proc('ühes', ana(pq('90', 'mg/dL'))),
         proc('ühikuta', ana(pq('5'), text='hiljem')), proc('ühikuta', ana(pq('90', 'mg/dL'), text='hiljem')),
         proc('paneel', param('kaks', ana(pq('3', 'g/L'), interp='oma tõlgendus')) + param('kaks', ana(pq('5'))) + param('kaks', ana(pq('90', 'mg/dL')))),
         culture(antibiotic('kolm', ana(pq('5'))), antibiotic('kolm', ana(pq('90', 'mg/dL'))))]),
    # The analysis has a coded reference and the one of the result says nothing: the page marks the number by it.
    'defect-nested-coded-reference': (
        sum((nested(name, ana(pq('147'), ref), CODED_RANGE) for name, ref in NO_REFERENCE), []),
        sum((flat(name, ana(pq('147'), CODED_RANGE.replace('<value', f'<text>{text}</text><value') if text else CODED_RANGE))
             for (name, _), text in zip(NO_REFERENCE, ('', '', 'muu', '', 'vt markust'))), [])),
    # A result of the analysis that is no number, or has no unit, does not take the range away from a deeper one.
    'defect-nested-own-text': (
        [proc(name, ana(own, NA, inner=deeper(pq('150')))) for name, own in OWN]
        + [proc('paneel', param(name, own + NA + deeper(pq('150')))) for name, own in OWN],
        sum(([proc(name, own_alone(own)), proc(name, ana(pq('150'), NA))] for name, own in OWN), [])
        + [proc('paneel', param(name, own_alone(own)) + param(name, ana(pq('150'), NA))) for name, own in OWN]),
    # A remark on one of two results is a difference; the same one on both is not, and stands once.
    'defect-nested-one-remark': (
        [proc('ühel', ana(inner=deeper(pq('147'), text='hemolüüs') + deeper(pq('140')))),
         proc('ühine ja ühel', ana(text='ühine', inner=deeper(pq('5')) + deeper(pq('6'), text='teise'))),
         proc('ühine', ana(text='ühine', inner=deeper(pq('5')) + deeper(pq('6')))),
         proc('sama', ana(inner=deeper(pq('5'), text='sama') + deeper(pq('6'), text='sama'))),
         proc('sama ja ühine', ana(text='ühine', inner=deeper(pq('5'), text='sama') + deeper(pq('6'), text='sama'))),
         proc('paneel', param('ühel', ana(pq('5')) + ana(pq('6'), text='teise'))
              + param('sama', ana(pq('5'), text='sama') + ana(pq('6'), text='sama'))),
         culture(antibiotic('ühel', ana(pq('5')) + ana(pq('6'), text='teise')),
                 antibiotic('sama', ana(pq('5'), text='sama') + ana(pq('6'), text='sama')))],
        [proc('ühel', ana(pq('147'), text='hemolüüs')), proc('ühel', ana(pq('140'))),
         proc('ühine ja ühel', ana(pq('5'), text='ühine')), proc('ühine ja ühel', ana(pq('6'), text='ühine\nteise')),
         proc('ühine', ana(text='ühine', inner=deeper(pq('5')) + deeper(pq('6')))),
         proc('sama', ana(text='sama', inner=deeper(pq('5')) + deeper(pq('6')))),
         proc('sama ja ühine', ana(text='ühine\nsama', inner=deeper(pq('5')) + deeper(pq('6')))),
         proc('paneel', param('ühel', ana(pq('5'))) + param('ühel', ana(pq('6'), text='teise'))
              + param('sama', ana(pq('5')) + ana(pq('6')) + ana(text='sama'))),
         culture(antibiotic('ühel', ana(pq('5'))), antibiotic('ühel', ana(pq('6'), text='teise')),
                 antibiotic('sama', ana(pq('5'), text='sama')), antibiotic('sama', ana(pq('6'), text='sama')))]),
    # A null value beside a result is none: the page draws it as an empty result and marks it.
    'defect-nested-own-null': (
        [proc('paneel', param('kaks', ana(pq('150'), NA) + '<value xsi:type="PQ" nullFlavor="NI"/>'))],
        [proc('paneel', param('kaks', ana(pq('150'), NA)))]),
    # More than one of several results has a remark: a row each. One on the whole analysis stands in every row.
    'defect-nested-remarks': (
        [proc('märkused', ana(text='kõigi kohta', inner=deeper(pq('5'), text='esimese') + deeper(pq('6'), text='teise') + deeper(pq('7')))),
         proc('üks tulemus', ana(inner=deeper(pq('5'), text='tulemuse') + deeper('<value xsi:type="PQ" nullFlavor="NI"/>', text='hiljem'))),
         proc('paneel', param('kaks', ana(pq('5'), text='esimese') + ana(pq('6'), interp='teise'))),
         culture(antibiotic('kolm', ana(pq('5'), text='esimese') + ana(pq('6'), text='teise')))],
        [proc('märkused', ana(pq('5'), text='kõigi kohta\nesimese')), proc('märkused', ana(pq('6'), text='kõigi kohta\nteise')),
         proc('märkused', ana(pq('7'), text='kõigi kohta')),
         proc('üks tulemus', ana(text='tulemuse\nhiljem', inner=deeper(pq('5')) + deeper('<value xsi:type="PQ" nullFlavor="NI"/>'))),
         proc('paneel', param('kaks', ana(pq('5'), text='esimese')) + param('kaks', ana(pq('6'), interp='teise'))),
         culture(antibiotic('kolm', ana(pq('5'), text='esimese')), antibiotic('kolm', ana(pq('6'), text='teise')))]),
    # Level 3 is compared with the reference of the procedure: that one is shown, not none or another.
    'defect-nested-level3-reference': (
        [culture(antibiotic('ülal', ana(pq('9')) + rng(ivl(high='8'))),
                 antibiotic('kaks', ana(pq('9')) + ana(ref=rng(ivl(high='10'))) + rng(ivl(high='8'))))],
        [culture(antibiotic('ülal', ana(pq('9'), rng(ivl(high='8')))),
                 antibiotic('kaks', ana(pq('9'), rng(ivl(high='8')))))]),
    # What is said of the whole analysis, by itself or by an observation without a result, stands with each result.
    'defect-nested-whole': (
        [proc('paneel', ana(interp='kõik', inner=deeper(pq('147'), NA, 'esimene') + deeper(text='lisa')
                            + deeper(pq('4.0'), K)))],
        [proc('paneel', ana(pq('147'), NA, 'esimene\nlisa', 'kõik')), proc('paneel', ana(pq('4.0'), K, 'lisa', 'kõik'))]),
    'defect-nested-named': (
        [proc('paneel', ana(inner=named('Naatrium', deeper(pq('147'), NA)) + named('Kaalium', deeper(pq('4.0'), K))))],
        [proc('paneel: Naatrium', ana(pq('147'), NA)), proc('paneel: Kaalium', ana(pq('4.0'), K))]),
    # Different names are a difference too, when unit, reference and remarks are the same.
    'defect-nested-names': (
        [proc('paneel', ana(inner=named('DX', deeper(pq('92.2'))) + named('EX', deeper(pq('4.4')))))],
        [proc('paneel: DX', ana(pq('92.2'))), proc('paneel: EX', ana(pq('4.4')))]),
    # Beside a sub-analysis written as a procedure, the page leaves out one that is an observation.
    'defect-both-kinds': (
        [proc('paneel', antibiotic('esimene', ana(pq('140'), NA)) + param('teine', ana(pq('147'), NA)))],
        [proc('paneel', param('esimene', ana(pq('140'), NA)) + param('teine', ana(pq('147'), NA)))]),
    # A coded result has no place for its unit, as a text has none; "1" beside a text is no unit.
    'defect-coded-unit': (
        [proc('kood', ana(POSITIVE + '<value xsi:type="PQ" unit="%"/>')), proc('tekst', ana(text('21.0') + '<value xsi:type="PQ" unit="1"/>'))],
        [proc('kood', ana(POSITIVE.replace('/>', ' unit="%"/>'))), proc('tekst', ana(text('21.0', '1')))]),
    # The analyses below follow the last of the rows, once.
    'defect-nested-once': (
        [proc('paneel', param('kaks', ana(pq('147'), NA) + ana(pq('4.0'), K) + antibiotic('all', ana(pq('1')))))],
        [proc('paneel', param('kaks', ana(pq('147'), NA)) + param('kaks', ana(pq('4.0'), K) + antibiotic('all', ana(pq('1')))))]),
    # A status is flagged by the value it stands for, against the reference of that value.
    'defect-nested-status': (
        [proc('kõrge', ana(ref=K, inner=deeper(pq('147'), NA)), status='active'),
         proc('normis', ana(ref=K, inner=deeper(pq('140'), NA)), status='active')],
        [proc('kõrge', ana(pq('147'), NA)), proc('normis', ana(pq('140'), NA))]),
    # A result deeper still, one step and two: the page loses it without a sign. A document for each level.
    'defect-nested-too-deep': ([proc('üks', ana(inner=deeper(ref=deeper(pq('147'), NA))))], [proc('üks', ana(pq('147'), NA))]),
    'defect-nested-too-deep-2': ([proc('paneel', param('kaks', ana(inner=deeper(pq('147'), NA))))],
                                 [proc('paneel', param('kaks', ana(pq('147'), NA)))]),
    'defect-nested-too-deep-3': ([culture(antibiotic('kolm', ana(inner=deeper(pq('147'), NA))))],
                                 [culture(antibiotic('kolm', ana(pq('147'), NA)))]),
    'defect-nested-two-steps': ([proc('üks', ana(inner=deeper(ref=deeper(ref=deeper(pq('147'), NA)))))],
                                [proc('üks', ana(pq('147'), NA))]),
    # A null value there is no result: nothing is lost.
    'defect-nested-deep-null': (
        [proc('üks', ana(inner=deeper(pq('147'), NA + deeper('<value xsi:type="PQ" nullFlavor="NI"/>'))))],
        [proc('üks', ana(pq('147'), NA))]),
    'defect-nested-level2': ([proc('paneel', param('kaks', ana(pq('147'), NA) + ana(pq('4.0'), K))
                                   + param('oma', ana(pq('6.2'), K) + pq('7'))
                                   + param('üks', ana(pq('5.9'), K)) + param('omad', ana(ref=NA) + pq('4.2') + K))],
                             [proc('paneel', param('kaks', ana(pq('147'), NA)) + param('kaks', ana(pq('4.0'), K))
                                   + param('oma', pq('7')) + param('oma', ana(pq('6.2'), K))
                                   + param('üks', ana(pq('5.9'), K)) + param('omad', pq('4.2') + K))]),
    'defect-nested-level3': ([culture(antibiotic('kaks', ana(pq('1', 'mg/L'), rng(ivl(low='2', unit='mg/L')))
                                                 + ana(pq('3', 'mg/L'), rng(ivl(low='2', unit='mg/L')))),
                                      antibiotic('mõlemad', ana(pq('9', 'mg/L'), rng(ivl(high='8', unit='mg/L'))) + rng(ivl(high='10', unit='mg/L'))))],
                             [culture(antibiotic('kaks', ana(pq('1', 'mg/L'), rng(ivl(low='2', unit='mg/L')))),
                                      antibiotic('kaks', ana(pq('3', 'mg/L'), rng(ivl(low='2', unit='mg/L')))),
                                      antibiotic('mõlemad', ana(pq('9', 'mg/L'), rng(ivl(high='8', unit='mg/L')))))]),
    # What groups the rows cannot be read: no table. The row's own time is another cell, and stays out of it.
    'defect-group-time': ([proc('üks', ana(pq('1'))), proc('kaks', ana(pq('2')), sample='2014051709')],
                          [proc('üks', ana(pq('1'))), proc('kaks', ana(pq('2')), sample='201405170900')]),
    # One of several results of a cell, in one unit: the whole cell. The abnormal results beside it keep their marks.
    'defect-part-among-results': (
        [proc('enne', ana(pq('147'), NA)),
         proc('kaks', ana(ref=NA, inner=deeper(pq('149')) + deeper('<value xsi:type="ST" unit="mmol/L">5<br/>10</value>'))),
         proc('pärast', ana(pq('148'), NA))],
        [proc('enne', ana(pq('147'), NA)), proc('kaks', ana(ref=NA, inner=deeper(pq('149')) + deeper(pq('140')))),
         proc('pärast', ana(pq('148'), NA))]),
    # The result can be compared, but which of the two references it was compared with cannot be shown.
    'defect-range-and-text': ([proc('Hemoglobiin', ana(pq('125'), rng(ivl('120', '160')) + rng(text='mehed')))],
                              [proc('Hemoglobiin', ana(pq('125'), rng(ivl('120', '160'), 'mehed')))]),
    'defect-reference-markup': ([proc('viide', ana(pq('7'), rng('<value xsi:type="ED">5<br/>10</value>'))),
                                 proc('tulemuseta', ana(ref=rng('<value xsi:type="ED">5<br/>10</value>'))),
                                 culture(antibiotic('kolmas', ana(ref=rng('<value xsi:type="ED">5<br/>10</value>'))),
                                         antibiotic('mitu', ana(ref=NA + rng(text='mehed'))))],
                                [proc('viide', ana(pq('7'), rng('<value xsi:type="CD" code="N" displayName="viis kuni 10"/>'))),
                                 proc('tulemuseta', ana(ref=rng('<value xsi:type="ED">viis kuni kümme</value>'))),
                                 culture(antibiotic('kolmas', ana(ref=rng('<value xsi:type="ED">viis kuni kümme</value>'))),
                                         antibiotic('mitu', ana(ref=rng(ivl('136', '145'), 'mehed'))))]),
    # The copy is serialized with indentation, which the script reads as text inside markup.
    # The same, in a document indented at its source: the interpretation holds only white space around its markup.
    'defect-markup-indented': ([proc('indented interpretation', ana(pq('7'), interp='\n          <reference value="#x"/>\n        '))],
                               [proc('indented interpretation', ana(pq('7')))]),
    'defect-markup-text': ([proc('element interpretation', ana(pq('6'), interp='vaata <reference value="#x"/> lisa')),
                            proc('element-only interpretation', ana(pq('7'), interp='<reference value="#x"/>'))],
                           [proc('element interpretation', ana(pq('6'), interp='vaata lisa')),
                            proc('element-only interpretation', ana(pq('7')))]),
}
for name, (defect, twin) in DEFECTS.items():
    cases[name] = doc(defect, name)
    cases[name.replace('defect-', 'twin-')] = doc(twin, name.replace('defect-', 'twin of '))

# Every reference of the result against every one of its analysis, at each level: LabViewMatrixTest reads each alone, since
# one of them refused would take the others with it.
REFERENCES = {'none': '', 'empty': rng(), 'null': NO_REFERENCE[3][1], 'text': rng(text='vt markust'),
              'ed': rng('<value xsi:type="ED">vt markust</value>'), 'coded': CODED, 'one': rng(ivl(high='145')), 'two': NA}
RESULTS = {'147': pq('147'), '140': pq('140'), 'interval': ivl('146', '149', unit=''),
           'text': '<value xsi:type="ST">hägune</value>', 'code': '<value xsi:type="CD" code="POS" displayName="positiivne"/>'}
for level in range(3):
    cases[f'matrix-{level + 1}'] = doc(
        [nested(f'{inner}/{outer}/{result}', ana(value, own), round_it)[level]
         for inner, own in REFERENCES.items() for outer, round_it in REFERENCES.items()
         for result, value in RESULTS.items()], f'references of a result and its analysis at level {level + 1}')

# The official lab answer's section, whose analyses carry the statuses schema version 8 added, in the frames of the
# pilot entries: its own page (vastusSaatekirjale) runs another script.
ANSWER = lab_section('referral/Vastus_saatekirjale.xml')
cases['answer-in-epikriis'] = doc(None, 'the lab section of referral/Vastus_saatekirjale.xml', body=ANSWER)
cases['answer-in-8.0'] = doc(None, 'the lab section of referral/Vastus_saatekirjale.xml', V80, body=ANSWER)
cases['answer-in-referral'] = doc(None, 'the lab section of referral/Vastus_saatekirjale.xml', V90, body=ANSWER)

# The 8.0 lab script and template (strict/labs-8.0.xsl). A coded result that matches its coded reference is flagged by
# the 8.0 page, which compares it with a truth value; the twin does not match and is flagged by both.
MATCH = [entry for entry in VALUES if 'displayName="coded-match"' in entry]
assert len(MATCH) == 1
cases['8.0-values'] = doc([entry for entry in VALUES if entry not in MATCH], '8.0 epikriis: values', V80)
cases['8.0-levels'] = doc(LEVELS, '8.0 epikriis: levels', V80)
cases['8.0-groups'] = doc(GROUPS, '8.0 epikriis: groups', V80)
cases['8.0-text'] = doc(TEXT[2:], '8.0 epikriis: text', V80)
cases['8.0-nbsp'] = doc([proc('two\u00a0words', ana(pq('1')))], '8.0 epikriis: a non-breaking space', V80)
# The 8.0 script cannot parse its copy of a document with a "<" in an attribute, and draws no table at all; 8.1 repairs
# the copy first.
cases['defect-8.0-nested'] = doc([proc('Naatrium', ana(inner=deeper(pq('147'), NA)))], '8.0: a result one level deeper', V80)
cases['twin-8.0-nested'] = doc([proc('Naatrium', ana(inner=deeper(pq('141'), NA)))], 'twin of 8.0-nested', V80)
cases['defect-8.0-attr-lt'] = doc([proc('lt &lt;5', ana(pq('1')))], '8.0 page without a table: a < in an attribute', V80)
cases['twin-8.0-attr-lt'] = doc([proc('lt 5', ana(pq('1')))], 'twin of 8.0-attr-lt', V80)
cases['defect-8.0-coded'] = doc(MATCH, 'a coded result equal to its reference', V80)
cases['twin-8.0-coded'] = doc([e.replace('<value xsi:type="CD" code="NEG"', '<value xsi:type="CD" code="POS"', 1)
                               for e in MATCH], 'twin of 8.0-coded', V80)


def prefixed(text, hl7=None, ext=None, xsi=None):
    """The same document with its namespaces bound to other prefixes: the same XML infoset, other names as written.

    hl7 moves the default HL7 namespace to that prefix (every unprefixed element, and every unprefixed xsi:type value,
    which names an HL7 type); ext and xsi rename those prefixes, in names and in xsi:type values.
    """
    if hl7:
        assert text.count('xmlns="urn:hl7-org:v3"') == 1
        text = text.replace('xmlns="urn:hl7-org:v3"', f'xmlns:{hl7}="urn:hl7-org:v3"')
        text = re.sub(r'<(/?)([A-Za-z_][\w.-]*)(?=[\s/>])', rf'<\1{hl7}:\2', text)
        text = re.sub(r'(xsi:type=")([A-Za-z_][\w.-]*")', rf'\1{hl7}:\2', text)
    if ext:
        text = text.replace('xmlns:ext=', f'xmlns:{ext}=').replace('xsi:type="ext:', f'xsi:type="{ext}:')
        text = re.sub(r'<(/?)ext:', rf'<\1{ext}:', text)
        text = re.sub(r'(\s)ext:([\w.-]+=)', rf'\1{ext}:\2', text)
    if xsi:
        text = text.replace('xmlns:xsi=', f'xmlns:{xsi}=')
        text = re.sub(r'(\s)xsi:(type|schemaLocation|nil)=', rf'\1{xsi}:\2=', text)
    return text


# A document whose namespaces are bound to other prefixes. The page's script removes `ns:` from its copy as text and
# matches every other name as written, so the ns: document draws like the plain one; under any other HL7 or extension
# prefix the page misses what it looks for (owner decision 15, correction row 12): the port reads by namespace.
# Its unit is written as in its reference: what the port adds to the other spelling has cases of its own (row 15).
EPIKRIIS = (SAMPLES / 'CDA_Epikriis.xml').read_text(encoding='utf-8').replace('10^9/L', '10*9/L')
cases['prefix-ns-text'] = prefixed(cases['text'], hl7='ns')
cases['defect-prefix-ns-values'] = prefixed(cases['values'], hl7='ns')
cases['twin-prefix-ns-values'] = cases['values']
cases['defect-prefix-sample'] = prefixed(EPIKRIIS, hl7='hl7')
cases['twin-prefix-sample'] = EPIKRIIS
cases['defect-prefix-values'] = prefixed(cases['values'], hl7='hl7')
cases['twin-prefix-values'] = cases['values']
cases['defect-prefix-text'] = prefixed(cases['text'], hl7='hl7')
cases['twin-prefix-text'] = cases['text']
cases['defect-prefix-ext'] = prefixed(cases['values'], ext='ee', xsi='x')
cases['twin-prefix-ext'] = cases['values']
# An xsi:type with an empty prefix (":ED") is no type name: the page compares it as written and misses ED, and the port
# reads it the same way (row 12 reads a prefixed type by namespace, and an empty prefix names none).
# A cancelled analysis is marked whatever its reference says, so it does not read as normal.
cases['part-nullified'] = doc([proc('tühine', ana(pq('125'), rng(ivl('120', '160')) + rng(ivl('130', '180'))),
                                    status='nullified')], 'a cancelled analysis with two references')
cases['type-empty-prefix'] = doc([proc('empty type prefix', ana('<value xsi:type=":ED">vaata kirjeldust</value>',
                                                                  CODED))], 'xsi:type=":ED"')

# The referral answers' own lab script and template (strict/labs-answer.xsl), the same in 8.0, 8.1 and 9.0.
A81 = frame('referral/Vastus_saatekirjale.xml')
A80 = frame('readable/REFERRAL_ANSWER_V9.xml')
A90 = frame('referral/Vastus_saatekirjale.xml', ('/8.1/XSL/vastusSaatekirjale.xsl', '/9.0/XSL/vastusSaatekirjale.xsl'))


def specimen(name='', code='B', id='', time='', site='', adequacy='', remark=''):
    """A specimen as an answer writes it; each part only when given."""
    return ('<ext:specimen>' + (f'<ext:id root="1.2.4" extension="{id}"/>' if id else '')
            + '<ext:specimenNatural>' + (f'<ext:code code="{code}" displayName="{name}"/>' if name and code else
                                         f'<ext:code nullFlavor="OTH" displayName="{name}"/>' if name else '')
            + (f'<ext:desc>{remark}</ext:desc>' if remark else '') + '</ext:specimenNatural>'
            + (f'<ext:subjectOf1><ext:specimenObservationEvent><ext:value xsi:type="ext:CD" code="A{len(adequacy)}" '
               f'displayName="{adequacy}"/></ext:specimenObservationEvent></ext:subjectOf1>' if adequacy else '')
            + '<ext:productOf><ext:process moodCode="EVN">' + (f'<ext:effectiveTime value="{time}"/>' if time else '')
            + (f'<ext:targetSiteCode code="S{len(site)}" displayName="{site}"/>' if site else '')
            + '</ext:process></ext:productOf></ext:specimen>')


def performer(lab='', time=''):
    return ('<performer>' + (f'<time value="{time}"/>' if time else '') + '<assignedEntity><id root="1.2.5" extension="1"/>'
            + (f'<representedOrganization><name>{lab}</name></representedOrganization>' if lab else '')
            + '</assignedEntity></performer>')


def act(text):
    return ('<entryRelationship typeCode="COMP"><act classCode="ACT" moodCode="EVN"><code code="15220000"/>'
            f'<text>{text}</text></act></entryRelationship>')


def sub(name, body, status='completed', extra=''):
    return ('<entryRelationship typeCode="COMP"><procedure classCode="PROC" moodCode="EVN">'
            f'<code code="S{zlib.crc32(name.encode()) % 100000}" displayName="{name}"/><statusCode code="{status}"/>'
            + extra + body + '</procedure></entryRelationship>')


SINGLE = [entry for entry in VALUES if 'displayName="several-results"' not in entry]
assert len(SINGLE) == len(VALUES) - 1
# The page repeats a sub-analysis's own value on the row above it (case defect-answer-sub-value); here the value is its
# observation's, which the page also draws bold.
BOLD = ('<value xsi:type="CD" code="Q" displayName="kvalitatiivne">'
        '<translation code="T" codeSystem="1.3.6.1.4.1.28284.6.2.1.267.9"/></value>')
# A sub-analysis after the one that has a level below it.
LAST = ana(pq('1', 'mg/L')) + '</procedure></entryRelationship></procedure></entryRelationship>'
ANSWER_LEVELS = [entry.replace(BOLD, ana(BOLD)).replace(LAST, LAST + sub('second procedure', ana(pq('9')))) for entry in LEVELS]
assert sum(a != b for a, b in zip(ANSWER_LEVELS, LEVELS)) == 2
SPECIMENS = [
    proc('blood', ana(pq('1')), sample=None, extra=specimen('Veri', id='V-1', time='201405160900', site='vasak käsi',
                                                            adequacy='hemolüüs', remark='esimene rida\nteine rida')),
    proc('urine', ana(pq('2')), sample=None, extra=specimen('Uriin', 'U', id='U-1', time='201405150700')),
    proc('blood again', ana(pq('3')), sample=None, time='201405170900',
         extra=specimen('Veri', id='V-1', time='201405160900', site='vasak käsi', adequacy='hemolüüs',
                        remark='esimene rida\nteine rida')),
    proc('blood of another container', ana(pq('4')), sample=None, extra=specimen('Veri', id='V-2', time='201405160900')),
    proc('container only', ana(pq('5')), sample=None, extra=specimen(id='V-3')),
    proc('no specimen', ana(pq('6')), sample=None),
]
LABS = [
    proc('own time and laboratory', ana(pq('1')), extra=performer('Kesklabor', '201405181200')),
    proc('time of the analysis', ana(pq('2')), extra=performer('Verekeskus')),
    proc('no time', ana(pq('3')), time=None, extra=performer('Kesklabor')),
    proc('nothing', ana(pq('4')), time=None),
    proc('culture', ana('<value xsi:type="ST">kasv</value>')
         + sub('microbe', ana('<value xsi:type="ST">E. coli</value>')
               + sub('antibiotic', ana('<value xsi:type="ST">R</value>'), extra=performer('Kolmas labor', '201405201200')),
               extra=performer('Teine labor', '201405191200')
               + specimen('Kultuur', 'K', id='K-1', time='201405171000', adequacy='sobiv', remark='külv')),
         extra=performer('Esimene labor', '201405181300')),
]
NOT_DONE = [
    proc('aborted', act('katsuti purunes') + ana(interp='ei kehti'), status='aborted'),
    proc('nullified', act('vale patsient'), status='nullified'),
    proc('ordered', '', status='active'),
    proc('panel', sub('level 2, aborted', act('ei näidata') + sub('level 3, aborted', act('materjali ei jätkunud'),
                                                                  status='aborted'), status='aborted')),
]
for v, answer in (('8.0', A80), ('8.1', A81), ('9.0', A90)):
    cases[f'answer-{v}-values'] = doc(SINGLE, f'{v} answer: values, references and abnormal flags', answer)
    cases[f'answer-{v}-levels'] = doc(ANSWER_LEVELS, f'{v} answer: levels 1-3', answer)
    cases[f'answer-{v}-specimens'] = doc(SPECIMENS, f'{v} answer: groups by specimen', answer)
cases['answer-text'] = doc(TEXT, 'answer: escaping, non-breaking spaces, narrative markup', A81)
cases['answer-labs'] = doc(LABS, 'answer: the box with the time and laboratory of a row', A81)
cases['answer-not-done'] = doc(NOT_DONE, 'answer: analyses that were not done', A81)
cases['answer-statuses'] = doc(statuses('active', 'aborted', 'active', 'nullified', 'aborted', 'aborted'),
                               'answer: statuses at levels 1 and 2', A81)
cases['answer-parameters'] = (PAGES / '8.1/Vastus_saatekirjale_analuusid_parameetriga.xml').read_text(encoding='utf-8')
for name, (defect, twin) in {
    # The page shows the first of several results only; the twin is one result per analysis.
    'defect-answer-several': (
        [entry for entry in VALUES if entry not in SINGLE]
        + [proc('panel', param('two results', ana(pq('4')) + ana(pq('9')) + rng(ivl('0', '5'))))],
        [proc('several-results', ana(pq('1'))), proc('panel', param('two results', ana(pq('4')) + rng(ivl('0', '5'))))]),
    # The value of a sub-analysis, which the page also shows on the row above it.
    'defect-answer-sub-value': ([proc('panel', param('param', pq('7')))], [proc('panel', param('param', ana(pq('7'))))]),
    # Two rows of one name: the page's box keeps the first one's time and laboratory over the second.
    'defect-answer-same-name': (
        [proc('ALAT', ana(pq('1')), extra=performer('Kesklabor', '201405181200')),
         proc('ALAT', ana(pq('2')), extra=performer('Verekeskus', '201405191200'))],
        [proc('ALAT', ana(pq('1')), extra=performer('Kesklabor', '201405181200')),
         proc('ASAT', ana(pq('2')), extra=performer('Verekeskus', '201405191200'))]),
    # A specimen with no material, container or time: the page shows none of the rest.
    'defect-answer-bare-specimen': (
        [proc('x', ana(pq('1')), sample=None, extra=specimen(site='kõrv', adequacy='sobimatu', remark='vähe materjali'))],
        [proc('x', ana(pq('1')), sample=None, extra=specimen(id='V-9', time='201405160900', site='kõrv', adequacy='sobimatu', remark='vähe materjali'))]),
    # Two materials without a code: one group on the page, under the first one's name.
    'defect-answer-uncoded': (
        [proc('x', ana(pq('1')), sample=None, extra=specimen('Lima', None, id='V-9', time='201405160900')),
         proc('y', ana(pq('2')), sample=None, extra=specimen('Mäda', None, id='V-9', time='201405160900'))],
        [proc('x', ana(pq('1')), sample=None, extra=specimen('Lima', 'L', id='V-9', time='201405160900')),
         proc('y', ana(pq('2')), sample=None, extra=specimen('Mäda', 'M', id='V-9', time='201405160900'))]),
    'defect-answer-beside': ([proc('panel', sub('sub', ana(pq('1'))) + param('beside', pq('7')))],
                             [proc('panel', sub('sub', ana(pq('1'))) + sub('beside', ana(pq('7'))))]),
}.items():
    cases[name] = doc(defect, name, A81)
    cases[name.replace('defect-', 'twin-')] = doc(twin, name.replace('defect-', 'twin of '), A81)

# The birth summaries' lab script and template (strict/labs-birth.xsl): the mother's section and the newborn's.
BIRTH = 'CDA_Synniepikriis.xml'
B81 = frame('8.1/' + BIRTH, root=PAGES)
B90 = frame('8.1/' + BIRTH, ('/8.1/XSL/synniepikriis.xsl', '/9.0/XSL/synniepikriis.xsl'), root=PAGES)
cases['birth-sample'] = (PAGES / '8.1' / BIRTH).read_text(encoding='utf-8')
for v, birth in (('8.1', B81), ('9.0', B90)):
    cases[f'birth-{v}'] = doc(None, f'{v} birth summary: levels for the mother, groups for the newborn', birth,
                              body=section(LEVELS, code='MANA') + '\n' + section(GROUPS, code='BANA'))
cases['birth-text'] = doc(None, '9.0 birth summary: text, of the newborn only', B90, body=section(TEXT, code='BANA'))

if __name__ == '__main__':
    OUT.mkdir(parents=True, exist_ok=True)
    for old in OUT.glob('*.xml'):
        old.unlink()
    for name, text in sorted(cases.items()):
        (OUT / f'{name}.xml').write_text(text, encoding='utf-8')
    print(f'{len(cases)} cases written to {OUT}')
