#!/usr/bin/env python3
"""Write the synthetic cases for the laboratory table of the state of health description (tsk.xsl) of 8.0 to 9.0.

Each case is the header of a published sample with one synthetic lab section, written once for 8.0 and once for 9.0 (8.1
and 8.2 are the 9.0 file). LabTskViewTest names, for every case, whether the strict table reads as the page's or where the
two differ. The parts of a section come from make-lab-view-cases.py.

    python3 scripts/cda/make-lab-tsk-cases.py
"""
import importlib.util
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
RESOURCES = HERE.parents[1] / 'forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl'
OUT = RESOURCES / 'strict-labs-tsk/cases'
spec = importlib.util.spec_from_file_location('lab_view_cases', HERE / 'make-lab-view-cases.py')
lab = importlib.util.module_from_spec(spec)
spec.loader.exec_module(lab)
ana, rng, pq, ivl, report = lab.ana, lab.rng, lab.pq, lab.ivl, lab.report


def frame():
    base = (RESOURCES / 'strict-pages/cases/8.2/CDA_TSK_KM_1.xml').read_text(encoding='utf-8')
    base = re.sub(r'<!--.*?-->', '', base, flags=re.S)
    base = re.sub(r'\n\s*\n+', '\n', base)
    start = base.index('>', base.index('<ns:structuredBody')) + 1
    return base[:start], base[base.index('</ns:structuredBody>'):]


HEAD, TAIL = frame()


def doc(version, comment, entries):
    head = re.sub(r'Standards/[\d.]+/XSL', f'Standards/{version}/XSL', HEAD)
    return f'{head}\n<!-- {comment} -->\n{lab.section(entries)}\n{TAIL}'


def specimen(sample=None, code=None, name=None):
    material = ''
    if code or name:
        material = ('<ext:specimenNatural><ext:code' + (f' code="{code}"' if code else '')
                    + (f' displayName="{name}"' if name else '') + '/></ext:specimenNatural>')
    taken = (f'<ext:productOf><ext:process moodCode="EVN"><ext:effectiveTime value="{sample}"/></ext:process>'
             '</ext:productOf>') if sample else ''
    return f'<ext:specimen>{material}{taken}</ext:specimen>'


def proc(name, body, time='201405161030', sample='201405160900', material=('B', 'Veri'), extra='', **more):
    return lab.proc(name, body, time=time, sample=None, extra=specimen(sample, *material) + extra, **more)


def below(name, body, note='', status='completed', kind='procedure'):
    """An analysis below another: level 2 under a proc, level 3 under a level 2."""
    return (f'<entryRelationship typeCode="COMP"><{kind} classCode="PROC" moodCode="EVN">'
            f'<code code="{name}" codeSystem="2.16.840.1.113883.6.1" displayName="{name}"/>'
            + (f'<text>{note}</text>' if note else '') + f'<statusCode code="{status}"/>' + body
            + f'</{kind}></entryRelationship>')


def text(value):
    return f'<value xsi:type="ST">{value}</value>'


def coded(code, name):
    return f'<value xsi:type="CD" code="{code}" displayName="{name}"/>'


def named(entries, *left_out):
    return [e for e in entries if not any(f'displayName="{n}"' in e for n in left_out)]


# 300 characters with spaces, 300 without, and 300 on lines of their own.
WORDS = ('Kasv puudub kõikidel söötmetel. ' * 10)[:300].strip()
RUN = ''.join(chr(ord('A') + i % 26) for i in range(300))
LINES = '\n'.join(f'rida {i:02d} tekstiga' for i in range(1, 19))

ED = '<value xsi:type="ED">21.0</value>'
UNIT = '<value xsi:type="PQ" unit="%"/>'

RANGE = rng(ivl('3.5', '7.5', li='true', hi='true'))
NOT_GIVEN = '<value xsi:type="PQ" nullFlavor="NI" unit="mmol/L"/>'
OWN_DAY = proc('own day', below('below', '<effectiveTime value="201404031000"/>' + ana(pq('1'))), time='201404011000', sample=None)
ON_THE_THIRD = proc('sampled on the third', ana(pq('2')), time='201404051000', sample='201404030800')
OPEN = rng(ivl('3.5', '7.5', li='false', hi='false'))


def nested():
    """Results one level deeper than their analysis: a row each when units or references differ, when more than one has a
    remark, or beside a result of the analysis itself; else one row."""
    def inner(value, low=None, high=None, unit='mmol/L', remark=''):
        found = '' if value is None else f'<value xsi:type="PQ" value="{value}"' + (f' unit="{unit}"' if unit else '') + '/>'
        return ('<entryRelationship typeCode="REFR"><observation classCode="OBS" moodCode="EVN">'
                '<code code="R" codeSystem="1.3.6.1.4.1.28284.6.2.2.5.1" displayName="Tulemus"/>'
                + (f'<text>{remark}</text>' if remark else '') + found
                + (rng(ivl(low, high, li='true', hi='true')) if low else '') + '</observation></entryRelationship>')

    def answers(name, *results):
        return proc(name, ana(''.join(results)))
    two = inner('9', '3.5', '7.5') + inner('5', '6', '8')
    return [
        proc('panel', '<entryRelationship typeCode="COMP"><observation classCode="OBS" moodCode="EVN">'
             '<code code="X" codeSystem="2.16.840.1.113883.6.1" displayName="sees"/>' + two + inner('2', '1', '3')
             + '</observation></entryRelationship>'),
        proc('main', below('sub', two)),
        proc('main', below('sub', below('subsub', two))),
        answers('single', inner('9', '3.5', '7.5')),
        answers('own ranges', two, inner('2', '1', '3')),
        answers('one range', inner('9', '3.5', '7.5'), inner('9')),
        answers('two units', inner('9'), inner('9', unit='g/L')),
        answers('one without unit', inner('9'), inner('8', unit=None)),
        answers('two remarks', inner('1', remark='esimene'), inner('2', remark='teine')),
        answers('one remark', inner('1', remark='ainus'), inner('2')),
        answers('nothing own', inner('1'), inner('2')),
        answers('own and deeper', pq('4'), inner('9', '3.5', '7.5')),
        answers('reference deeper', pq('9'), inner(None, '3.5', '7.5'))]


cases = {
    # Read as the page.
    'values': lambda v: named(lab.VALUES, 'remarks', 'coded-match'),
    # 8.0 shows no note, and a "<" in an attribute stops its script: 'note-main' and 'less-than-in-attribute' below.
    'text': lambda v: lab.TEXT[2:] if v == '8.0' else [lab.TEXT[0].replace('"12"', '"1\u00a02"'), *lab.TEXT[1:]],
    'levels': lambda v: [
        proc('panel', ''.join(below(f'param {i}', ana(pq(str(i * 2)), RANGE)) for i in (1, 2, 4))),
        proc('culture', below(
            'organism', '<value xsi:type="CD" code="E1" codeSystem="1.3.6.1.4.1.28284.6.2.1.267.1" '
            'displayName="Escherichia coli"/>'
            + below('antibiotic one', ana(coded('R', 'resistentne'), text='märkus 3', interp='tõlgendus 3')
                    + rng(coded('S', 'tundlik')))
            + below('antibiotic two', ana(pq('2', 'mg/L')))
            + below('antibiotic three', ana(pq('1', 'mg/L')), status='nullified')
            + below('antibiotic four', ana(pq('1', 'mg/L')), status='aborted'))),
        proc('remarks', ana(pq('4'), RANGE, text='tulemuse märkus', interp='normi piires')),
    ],
    'groups': lambda v: [
        proc('blood', ana(pq('1'))),
        proc('blood too', ana(pq('2')), sample='201405161500'),
        proc('serum, same day', ana(pq('3')), material=('S', 'Seerum')),
        proc('blood, other report', ana(pq('4')), extra=report(2)),
        proc('blood, other day', ana(pq('5')), time='201405171030', sample='201405170900'),
        proc('no material', ana(pq('6')), material=()),
        proc('no sample date', ana(pq('7')), time='201405180800', sample=None),
        proc('day alone', ana(pq('8')), time='20140519', sample='20140519'),
        proc('hour alone', ana(pq('9')), time='2014052010', sample='2014052010'),
        lab.proc('no specimen', ana(pq('10')), time='201405210900', sample=None),
        lab.proc('no time', ana(pq('11')), time=None, sample=None),
    ],
    'bounds': lambda v: [
        proc('below', ana(pq('3.4'), RANGE)), proc('at the lower bound', ana(pq('3.5'), RANGE)),
        proc('at the lower bound, excluded', ana(pq('3.5'), OPEN)), proc('within', ana(pq('5'), RANGE)),
        proc('at the upper bound', ana(pq('7.5'), RANGE)),
        proc('at the upper bound, excluded', ana(pq('7.5'), OPEN)), proc('above', ana(pq('7.6'), RANGE)),
        proc('least: below', ana(pq('9'), rng(ivl(low='10', li='true')))),
        proc('least: at', ana(pq('10'), rng(ivl(low='10', li='true')))),
        proc('least: at, excluded', ana(pq('10'), rng(ivl(low='10')))),
        proc('least: above', ana(pq('11'), rng(ivl(low='10')))),
        proc('most: below', ana(pq('9'), rng(ivl(high='10')))),
        proc('most: at', ana(pq('10'), rng(ivl(high='10', hi='true')))),
        proc('most: at, excluded', ana(pq('10'), rng(ivl(high='10')))),
        proc('most: above', ana(pq('11'), rng(ivl(high='10', hi='true')))),
        proc('panel', below('in panel, at', ana(pq('7.5'), RANGE)) + below('in panel, above', ana(pq('7.6'), RANGE))),
    ],
    # The result in one value, the unit in a second, empty one, as the published samples have them.
    'unit-apart': lambda v: [
        proc('main', ana(ED + UNIT)), proc('panel', below('sub', ED + UNIT) + below('sub, answer', ana(ED + UNIT)))],
    'length-250': lambda v: [proc('250 characters', ana(text(RUN[:250]), interp=RUN[:250]))],
    # Read otherwise than the page: LabTskViewTest says how.
    'sample-dates': lambda v: [
        proc('sampled on the first', ana(pq('1')), time='201404051000', sample='201404010800'),
        proc('sampled on the third', ana(pq('2')), time='201404051000', sample='201404030800')],
    'sample-day-in-two-groups': lambda v: [
        proc('analysed on the fifth', ana(pq('1')), time='201404051000', sample='201404010800'),
        proc('analysed on the sixth', ana(pq('2')), time='201404061000', sample='201404010800')],
    # One analysis without a sample date, whose own day differs from that of the analysis below it.
    'own-day-first': lambda v: [OWN_DAY, ON_THE_THIRD],
    'own-day-second': lambda v: [ON_THE_THIRD, OWN_DAY],
    'own-days-differ': lambda v: [OWN_DAY, OWN_DAY.replace('own day', 'other day').replace('20140401', '20140402')],
    'material-codes': lambda v: [
        proc('first code', ana(pq('1')), material=('X', 'Veri')), proc('second code', ana(pq('2')), material=('Y', 'Veri'))],
    'result-not-given': lambda v: [
        proc('main', ana(NOT_GIVEN, RANGE)), proc('panel', below('sub', ana(NOT_GIVEN, RANGE)))],
    'note-main': lambda v: [
        proc('main', below('sub', ana(pq('1')) + below('subsub', ana(pq('2')))), ptext='main note')],
    'note-sub': lambda v: [
        proc('main', below('sub', ana(pq('1')) + below('subsub', ana(pq('2')), note='subsub note'), note='sub note'))],
    'note-both': lambda v: [
        proc('main', below('sub', ana(pq('1')) + below('subsub', ana(pq('2')), note='subsub note'), note='sub note'),
             ptext='main note')],
    'statuses': lambda v: [
        proc('main cancelled', ana(pq('1')), status='aborted'), proc('main ordered', ana(pq('9'), RANGE), status='active'),
        proc('main void', ana(pq('5'), RANGE), status='nullified'),
        proc('panel', below('sub cancelled', ana(pq('1')), status='aborted')
             + below('sub void', ana(pq('5'), RANGE), status='nullified'))],
    'several-results': lambda v: [
        proc('two answers', ana(pq('4'), RANGE, text='first remark') + ana(pq('9'), RANGE, text='second remark'))],
    'long-words': lambda v: [proc('words', ana(text(WORDS), interp=WORDS))],
    'long-run': lambda v: [
        proc('run', ana(text(RUN), interp=RUN) + below('sub', ana(text(RUN)) + below('subsub', ana(text(RUN)))))],
    'long-lines': lambda v: [proc('lines', ana(text(LINES), interp=LINES))],
    'material-names': lambda v: [
        proc('from blood', ana(pq('1')), material=('X', 'Veri')), proc('from urine', ana(pq('2')), material=('X', 'Uriin'))],
    'number-at-bound': lambda v: [proc('two decimals', ana(pq('3.50'), RANGE))],
    'nested': lambda v: nested(),
    'two-values': lambda v: [proc('two values', ana(ED + pq('7', '%')))],
    # The 8.0 script alone.
    'coded-normal': lambda v: [proc('coded', ana(coded('NEG', 'negatiivne'), rng(coded('NEG', 'negatiivne'))))],
    'less-than-in-attribute': lambda v: [proc('coded', ana(coded('L', 'alla &lt;5')))],
    'unit-first': lambda v: [proc('unit first', ana(UNIT + ED, RANGE))],
    # Not shown as the page has it.
    'two-specimens': lambda v: [
        proc('sampled twice', ana(pq('1')), time='201404051000', sample='201404010800',
             extra=specimen('201404030800', 'B', 'Veri')),
        ON_THE_THIRD],
    'refused-short-date': lambda v: [proc('month alone', ana(pq('1')), time='201405', sample='201405')],
    'refused-markup-in-result': lambda v: [proc('markup', ana('<value xsi:type="ED">5<br/>10</value>'))],
}

if __name__ == '__main__':
    for version in ('8.0', '9.0'):
        out = OUT / version
        out.mkdir(parents=True, exist_ok=True)
        for old in out.glob('*.xml'):
            old.unlink()
        for name, entries in cases.items():
            (out / f'{name}.xml').write_text(doc(version, name, entries(version)), encoding='utf-8')
    print(f'{len(cases)} cases written for each of 8.0 and 9.0 to {OUT}')
