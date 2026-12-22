#!/usr/bin/env python3
"""Write the synthetic cases for the state of health description for a health professional (tsk_t.xsl), 8.0 to 9.0.

Each case is the header of a published sample with synthetic sections, written once for 8.0 and once for 9.0 (8.1 and 8.2
are the 9.0 file). strict-tsk-t/differences says, for every case, where the strict page differs from the published one.

    python3 scripts/cda/make-tsk-t-cases.py
"""
import importlib.util
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
RESOURCES = HERE.parents[1] / 'forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl'
OUT = RESOURCES / 'strict-tsk-t/cases'
spec = importlib.util.spec_from_file_location('lab_tsk_cases', HERE / 'make-lab-tsk-cases.py')
labs = importlib.util.module_from_spec(spec)
spec.loader.exec_module(labs)
lab = labs.lab

EE = '1.3.6.1.4.1.28284.6.2.'
SCT = '2.16.840.1.113883.6.96'


def frame():
    base = (RESOURCES / 'strict-pages/cases/8.2/CDA_TSK_Tervishoiutootajale.xml').read_text(encoding='utf-8')
    base = re.sub(r'<!--.*?-->', '', base, flags=re.S)
    base = re.sub(r'\n\s*\n+', '\n', base)
    start = base.index('>', base.index('<ns:structuredBody')) + 1
    return base[:start], base[base.index('</ns:structuredBody>'):]


HEAD, TAIL = frame()


def a(**attributes):
    return ''.join(f' {k.rstrip("_").replace("__", ":")}="{v}"' for k, v in attributes.items() if v is not None)


def e(tag, *content, **attributes):
    inner = ''.join(content)
    return f'<{tag}{a(**attributes)}>{inner}</{tag}>' if inner else f'<{tag}{a(**attributes)}/>'


def code(c, name=None, system=SCT, tag='code', inner=''):
    return e(tag, inner, code=c, codeSystem=system, displayName=name)


def coded(name, c='1', system=EE + '1.13.3', inner='', original=None):
    return e('value', e('originalText', original) if original else '', inner, xsi__type='CD', code=c,
             codeSystem=system, displayName=name)


def pq(value, unit=None):
    return e('value', xsi__type='PQ', value=value, unit=unit)


def when(value, tag='effectiveTime'):
    return e(tag, value=value)


def rel(*inside):
    return ''.join(e('entryRelationship', x) for x in inside)


def obs(*inside, **more):
    return e('observation', *inside, **more)


def section(c, *entries, title='', text='', raw=''):
    return e('component', e('section', code(c, c, EE + '2.5.1'), e('title', title) if title else '',
                            e('text', text) if text else '', raw, *(e('entry', x) for x in entries)))


def author(given='Mari', family='Maasikas', time=None, org='Haigla', phone=None):
    return e('author', e('time', value=time) if time else '', e(
        'assignedAuthor', e('telecom', value=phone) if phone else '',
        e('assignedPerson', e('name', e('given', given), e('family', family))),
        e('representedOrganization', e('name', org))))


def source(name='Epikriis', c='1', system=EE + '1.3.1', inner=''):
    return e('reference', e('externalDocument', inner, code(c, name, system)))


def kind(c, name):
    return code(c, name, EE + '1.16.1', 'interpretationCode')


def diagnosis(name, c, *inside, k=('MAIN', 'Põhihaigus'), original=None):
    return obs(code('DGN', 'Diagnoos', EE + '2.5.1'), coded(name, c, original=original),
               kind(*k) if k else '', *inside)


def epicrisis(*sections, c='HOSP', stay=None):
    return e('component', e(
        'section', code(c, c, EE + '2.5.1'), author(), e('entry', e('act', source())),
        section(c, e('encounter', stay or e('effectiveTime', when('20240110', 'low'), when('20240115', 'high')))),
        *sections))


def negated(value):
    return {'negationInd': value} if value is not None else {}


def invasion(negation=None, inner=''):
    return obs(code('395553001', 'lümfovaskulaarse invasiooni olemasolu'), inner, **negated(negation))


def tnm(*values, inner=''):
    return rel(obs(code('DGN', 'Diagnoos', EE + '2.5.1'), *values, kind('TNM', 'Pahaloomulise kasvaja levik'), inner))


def stage(name, prefix=None):
    return coded(name, name, EE + '1.294.1',
                 inner=e('qualifier', code(prefix, prefix, EE + '1.295.1', 'value')) if prefix else '')


def tumours():
    final = section(
        'DGN',
        diagnosis('Vähk A', 'C18', tnm(stage('T2', 'c'), stage('N1', 'p'), stage('M0'),
                                       coded('Aste 2', 'G2', EE + '1.42.1'), coded('IIB', '20', EE + '1.296.1'),
                                       inner=rel(invasion('false')))),
        diagnosis('Vähk B', 'C50', tnm(stage('T1', 'p'), inner=rel(invasion('true')))),
        diagnosis('Vähk C', 'C61', tnm(stage('T3', 'p'), inner=rel(invasion(None, e('value', nullFlavor='UNK'))))),
        diagnosis('Vähk D', 'C73', tnm(stage('T4', 'p')), rel(obs(
            coded('Adenokartsinoom', '8140'), kind('PAT', 'Patomorfoloogiline diagnoos')))),
        diagnosis('Vähk E', 'C34', tnm(stage('T1', 'p'), inner=rel(
            obs(code('17964000', 'residuaaltuumor'), coded('R0', '0')),
            obs(code('999', 'kasvaja suurus'), pq('12', 'mm'))))),
        diagnosis('Kõrgvererõhk', 'I10', k=('BY_ILLNESS', 'Kaasuv haigus')),
        diagnosis('Liiguta liik', 'Z01', k=None),
        diagnosis('Muu liigiga', 'Z02', k=('PREV', 'Varasem haigus')),
        text='<paragraph>Diagnoosi vaba tekst.</paragraph>')
    old = section('DGN', diagnosis('Vähk F', 'C16'), obs(
        code('DGN', 'Diagnoos', EE + '2.5.1'), coded('Magu', '16', EE + '1.44.1'),
        coded('siire', 'N1', EE + '1.70.1', inner=e('qualifier', code('S1', 'II_T1_N1', EE + '1.75.1', 'value'))),
        coded('kasvaja', 'T2', EE + '1.71.1', inner=e('qualifier', code('S2', 'I_T2_N0', EE + '1.76.1', 'value'))),
        coded('2', '2', EE + '1.42.1'), kind('TNM', 'Pahaloomulise kasvaja levik')))
    return epicrisis(final) + epicrisis(old, c='AMBS')


def finding(c, name, *inside, abnormal=False, **more):
    return rel(obs(code(c, name), *inside, code('FINDING', 'leid', EE + '1.55.2', 'interpretationCode')
                   if abnormal else '', **more))


def findings():
    snore = {k: finding(k, n, **negated(v)) for k, n, v in (
        ('SNOR', 'Vali norskamine', None), ('TIRED', 'Sage väsimus', 'false'), ('BRHALTS', 'Hingamisseisakud', 'true'))}
    pressure = [finding('392570002', 'Vererõhk', finding('271649006', 'Süstoolne', pq(v, 'mm[Hg]'), code(
        '1', 'parem käsi', tag='targetSiteCode'))) for v in ('140', '190')]
    status = obs(
        code('64049009', 'Staatus'), when('20240110'),
        finding('363789004', 'Üldseisund', e('text', 'esimene')),
        finding('363789004', 'Üldseisund', e('text', 'teine')),
        finding('777', 'Uus elundkond', e('text', 'uue kirjeldus'), abnormal=True),
        finding('364066008', 'Süda ja veresoonkond', *pressure, abnormal=True),
        finding('364142000', 'Seedesüsteem', finding('TEETH', 'hambad', e('text', 'puuduvad'), abnormal=True),
                finding('LIVER', 'maks', e('text', 'suurenenud'))),
        finding('364048003', 'Hingamissüsteem', *snore.values()))
    weights = [obs(code('363809009', 'Kehakaal'), when('20240110'), pq(v, 'kg')) for v in ('80', '81')]
    other = obs(code('8867-4', 'Südame löögisagedus'), when('20240110'), pq('72', '/min'), e('text', 'puhkeolekus'))
    functions = obs(code('364644000', 'Funktsioonid'), when('20240110'), finding(
        '1', 'uus funktsioon', e('text', 'kirjeldus'), rel(e('supply', e('text', 'kepp')))))
    return epicrisis(section('OBJFIND', status, *weights, other, functions, title='Objektiivne leid',
                             text='<paragraph>Leiu vaba tekst.</paragraph>'), c='AMBS')


def texts():
    long = 'a' * 90
    body = ('<paragraph>Esimene lõik.</paragraph><paragraph><content>Kaebused</content><content>peavalu</content>'
            f'</paragraph>Lahtine tekst<list><caption>Ravimid</caption><item>üks 10{chr(0xA0)}000 ühikut</item><item>'
            '<caption>Teine</caption>kaks</item></list><table><tbody><tr><th>Näitaja</th><td>5</td></tr></tbody></table>'
            f'<paragraph>H<sub>2</sub>O 10<sup>9</sup><br/>uus rida {long}</paragraph>')
    return epicrisis(
        section('ANAM', title='Anamnees', text=body),
        section('SUM', title='Kokkuvõte', text='Ainult lahtine tekst'),
        section('STATE', obs(code('S', 'Seisund', EE + '2.5.1'), coded('paranenud', '1')),
                obs(code('W', 'Töövõime', EE + '2.5.1'), coded('säilinud', '2')), title='Seisund',
                text='<paragraph>Rahuldav.</paragraph>'),
        section('OBJFIND', title='Leid', text='<paragraph>Statsionaarne leid.</paragraph>'),
        section('XNEW', title='Uus osa', text='<paragraph>Uue osa tekst.</paragraph>'))


def dose(*inside, value=('1', 'tbl'), rate='2'):
    return rel(e('substanceAdministration', *inside[:1], e('doseQuantity', value=value[0], unit=value[1]),
                 e('rateQuantity', value=rate, unit='PV'), *inside[1:]))


def moment(c, name, negation=None):
    return rel(e('act', code('18629005', 'Ravimi kasutamine', inner=e('qualifier', code(c, name, tag='value'))),
                 **negated(negation)))


def medicine(name, *encounters, c='1', extra=''):
    return e('substanceAdministration', code('PRE', 'Retsept', EE + '2.25.1'), e('consumable', e(
        'manufacturedProduct', e('manufacturedMaterial', code('A01', name, '2.16.840.1.113883.6.73')))),
        author(time='20240110'), extra, *(rel(x) for x in encounters),
        source('Tavaretsept', c, EE + '2.41.1'))


def course(value, unit, *doses, period=None, extra=''):
    return e('encounter', code('F', 'Fikseeritud', EE + '1.280.2'), e(
        'effectiveTime', e('width', value=value, unit=unit), xsi__type='IVL_TS'), extra, *doses)


def medicines():
    def every(value, unit):
        return e('effectiveTime', e('period', value=value, unit=unit), xsi__type='PIVL_TS')
    words = rel(e('act', code('1', 'Kirjeldus', inner=e('qualifier', code('103335007', 'kestus', tag='value'))),
                  e('text', 'kuni valu möödub')))
    return section(
        'DRUG',
        medicine('päevades', course('1', 'd', dose(every('2', 'd'), moment('2546009', 'Öö', 'true'),
                                                  moment('73775008', 'Hommik', 'false'), moment('5', 'Pärast sööki')))),
        medicine('nädalates', course('6', 'wk', dose(every('1', 'mo'), words))),
        medicine('ühikuta', course('10', None, dose(every('8', None)))),
        medicine('kaks kuuri', course('7', 'd', dose(''), dose('', value=('2', 'tbl'))), course('3', 'd', dose(''))),
        medicine('oma annusega', extra=e('doseQuantity', value='50', unit='mg') + e('rateQuantity', value='3', unit='p')))


def vaccination(time, *inside, disease='Teetanus'):
    return e('procedure', code('IMM', 'Immuniseerimine', EE + '2.5.1'), when(time) if time else '',
             code('A35', disease, EE + '1.13.3', 'methodCode'), *inside)


def given(name, lot, value='0.5', number='1'):
    return e('entryRelationship', e('sequenceNumber', value=number), e(
        'substanceAdministration', e('doseQuantity', value=value, unit='ml'), e('consumable', e(
            'manufacturedProduct', e('manufacturedMaterial', e('name', name) if name else
                                     code('J07', 'koodiga vaktsiin'), e('lotNumberText', lot))))))


def vaccinations():
    def after(c, name, inner):
        return rel(e('procedure', code(c, name), inner))
    return section(
        'IMM',
        vaccination('20200101', given('Kaks A', 'L1'), given('Kaks B', 'L2', number='2')),
        vaccination('20210101', given('Lõpetatud', 'L3'), after('171258008', 'lõpetatud', e(
            'text', 'Immuniseerimine on lõpetatud.'))),
        vaccination('20210101', given('Sama päev', 'L4'), after('171279008', 'järgmine', when('20310101'))),
        vaccination('20190101', given(None, 'L5')))


def ambulance():
    def hospital(time, name):
        return rel(e('act', code('H', 'Hospitaliseerimine', EE + '2.5.1'), when(time), e('performer', e(
            'assignedEntity', e('representedOrganization', e('asOrganizationPartOf', e(
                'wholeOrganization', e('name', name))))))))

    def card(name, *assessed, original=None):
        return obs(code('DGN', 'Diagnoos', EE + '2.5.1'), when('20240110'), coded(name, 'R07', original=original),
                   *assessed, source('Kiirabikaart', '9'))

    def said(system, c, name, *inside):
        return rel(obs(code('A', 'Hinnang', EE + '2.5.1'), coded(name, c, EE + system), *inside))
    return section(
        'EC',
        card('Valu rinnus', said('1.216.1', 'A', 'kõrge'), said('1.215.1', '1', 'hospitaliseeriti', hospital(
            '202401101000', 'Esimene haigla'), hospital('202401101200', 'Teine haigla'),
            hospital('202401101100', 'Vahepealne haigla')), original='pigistav valu'),
        card('Peavalu', said('1.215.1', '2', 'ei hospitaliseeritud')),
        card('Kukkumine', said('1.9.9', '3', 'muu hinnang')))


def bookings():
    def booking(name, time, *inside, **more):
        return obs(code('AAA', name, EE + '1.293.4'), when(time), author(), *inside, **more)
    instruction = e('value', 'Tulge\nsöömata', xsi__type='ED')
    return section('BKG', booking('silmaarst', '202403121000', instruction),
                   booking('kirurg', '20240313', source('Saatekiri', inner=e('id', root='1.2.3', extension='77'))))


def measurements():
    def m(c, name, time, value):
        return obs(code(c, name), when(time), value)

    def index(top, bottom):
        return e('value', e('numerator', value=top, unit='kg'), e('denominator', value=bottom, unit='m2'),
                 xsi__type='RTO_PQ_PQ')
    return section(
        'METRICS',
        m('363809009', 'Kehakaal', '20240110', pq('80', 'kg')),
        m('363809009', 'Kehakaal', '20240110', pq('81', 'kg')),
        m('60621009', 'Kehamassiindeks', '20240110', index('80', '3.24')),
        m('60621009', 'Kehamassiindeks', '20240111', index('80', '0')),
        m('8867-4', 'Pulss', '20240110', pq('72', '/min')),
        m('50373000', 'Pikkus', '202301011030', pq('180', 'cm')),
        m('50373000', 'Pikkus', '20230101', pq('179', 'cm')))


def risks():
    def asked(name, value='', *details):
        return rel(obs(code('Q', name, EE + '2.5.1'), value, *details))

    def flag(value):
        return e('value', xsi__type='BL', value=value)
    more = [rel(obs(code('D', 'Mitu päevas?', EE + '2.5.1'), value)) for value in (pq('10', 'tk'), '')]
    return section(
        '228272008',
        obs(code('TD', 'Deklaratsioon', EE + '2.5.1'), when('20240110'), asked('Kas suitsetate?', flag('true'), *more),
            asked('Kas tarvitate alkoholi?', flag('false')), asked('Kas tarvitate narkootikume?'),
            asked('Kas olete sportlik?', e('value', xsi__type='BL', nullFlavor='NASK')),
            asked('Kas olete väsinud?', flag('vahel')), asked('Kas töötate öösel?', flag('1'))),
        obs(code('TD', 'Deklaratsioon', EE + '2.5.1'), when('20230110'), asked('Kas suitsetate?', flag('0'))))


def leave():
    def period(low, high):
        return rel(e('act', code('CIWPER', 'Periood', EE + '2.12.8'), e(
            'effectiveTime', when(low, 'low'), when(high, 'high'))))
    sheet = e('act', code('CIW', 'TVL', EE + '2.12.8'), author(), period('20240101', '20240110'),
              period('20240111', '20240120'), rel(diagnosis('Gripp', 'J10')))
    doctor = [e('encounter', author(phone=phone)) for phone in ('tel:+3725000010', 'mailto:asutus@example.org')]
    return section('DOC', sheet) + section('PRF', *doctor)


def studies():
    def study(name, *inside, tag='observation'):
        return e(tag, code('7000', name, EE + '1.6'), *inside, source())

    def part(*inside):
        return rel(obs(code('PROC', 'Uuring', EE + '2.5.3'), *inside))
    site = code('5', 'kops', tag='targetSiteCode')
    words = e('targetSiteCode', e('originalText', 'vasaku kopsu ülasagar'))
    return section(
        'PROC',
        study('leiuga', when('20240110'), site, coded('üldine tulemus', '1'),
              part(e('text', 'kirjeldus 1'), coded('tulemus 1', '2')),
              part(e('text', 'kirjeldus 2'), coded('tulemus 2', '3'))),
        study('sama tulemus', when('20240111'), coded('negatiivne', '1'), part(coded('negatiivne', '1'))),
        study('mõõdetud', when('20240112'), pq('5.5', 'mm')),
        study('paige sõnades', when('20240113'), part(words, e('text', 'leid'))),
        study('pikk kirjeldus', when('20240114'), e('text', 'rida 1<br/>rida 2 10<sup>9</sup>'), tag='procedure'),
        study('üle 255 märgi', when('20240114'), part(e('text', 'pikk ' * 60 + 'lõpp'))),
        study('tühi', e('effectiveTime', when('20240115', 'low'), when('20240116', 'high'))))


def diagnoses():
    def found(name, c, time, k=('MAIN', 'Põhihaigus'), by=author()):
        return obs(code('DGN', 'Diagnoos', EE + '2.5.1'), when(time) if time else '', coded(name, c),
                   kind(*k) if k else '', by, source())
    return section('64572001', found('Gripp', 'J10', '20240110'), found('Gripp', 'J10', '20230110', k=None),
                   found('Gripp, täpsustatud', 'J10', '20220110', by=''), found('Astma', 'J45', None))


def dates():
    found = [obs(code('DGN', 'Diagnoos', EE + '2.5.1'), when(value), coded(f'kuupäev {value}', f'D{i}'),
                 kind('MAIN', 'Põhihaigus'), source())
             for i, value in enumerate(('20240110', '202401101530', '202401', '2024', '20241345', 'eile'))]
    return section('64572001', *found)


def found(name, c, *inside, time='20240110', k=('MAIN', 'Põhihaigus'), by=None, original=None, **more):
    return obs(code('DGN', 'Diagnoos', EE + '2.5.1'), when(time), coded(name, c, original=original),
               kind(*k), by or author(), *inside, source(), **more)


def main_second():
    """The main diagnosis stands second, there are two, and there is none."""
    other = diagnosis('Diabeet', 'E10', k=('BY_ILLNESS', 'Kaasuv haigus'))
    return (epicrisis(section('DGN', other, diagnosis('Vähk', 'C18')))
            + epicrisis(section('DGN', other, diagnosis('Vähk A', 'C18'), diagnosis('Vähk B', 'C50')))
            + epicrisis(section('DGN', other), c='AMBS'))


def denied():
    """Each kind of entry that the document denies or has cancelled, beside one that stands."""
    no, off = {'negationInd': 'true'}, e('statusCode', code='cancelled')
    dgn = code('DGN', 'Diagnoos', EE + '2.5.1')

    def study(name, *inside, tag='observation', **more):
        return e(tag, code('7000', name, EE + '1.6'), when('20240110'), *inside, source(), **more)

    def drug(name, *inside, c='1', **more):
        return e('substanceAdministration', *inside, e('consumable', e('manufacturedProduct', e('manufacturedMaterial', code(
            'A01', name, '2.16.840.1.113883.6.73')))), author(time='20240110'), rel(obs(dgn, coded('Gripp', 'J10'), **no)),
            source('Tavaretsept', c, EE + '2.41.1'), **more)

    def shot(disease, **more):
        return e('procedure', code('IMM', 'Immuniseerimine', EE + '2.5.1'), when('20240110'),
                 code('A35', disease, EE + '1.13.3', 'methodCode'), given('Vaktsiin ' + disease, 'L1'), **more)

    def booking(name, *inside, **more):
        return obs(code('AAA', name, EE + '1.293.4'), *inside, when('202403121000'), author(), **more)

    def measured(value, **more):
        return obs(code('363809009', 'Kehakaal'), when('20240110'), pq(value, 'kg'), **more)

    def said(system, c, name, **more):
        return rel(obs(code('A', 'Hinnang', EE + '2.5.1'), coded(name, c, EE + system), **more))
    answer = rel(obs(code('Q', 'Kas suitsetate?', EE + '2.5.1'), e('value', xsi__type='BL', value='true'), **no))
    sheet = e('act', code('CIW', 'TVL', EE + '2.12.8'), off, author(), rel(e('act', code('CIWPER', 'Periood', EE + '2.12.8'), e(
        'effectiveTime', when('20240101', 'low'), when('20240110', 'high')))), rel(diagnosis('Gripp', 'J10')))
    status = obs(code('64049009', 'Staatus'), when('20240110'), rel(obs(code('363789004', 'Üldseisund'), e('text', 'halb'), **no)))
    return (
        section('64572001', found('Gripp', 'J10'), found('Gripp', 'J10', **no), found('Astma', 'J45', off))
        + section('PROC', study('kompuuter', coded('kasvaja', '1'), **no),
                  study('röntgen', rel(obs(code('PROC', 'Uuring', EE + '2.5.3'), e('text', 'murd'), **no))))
        + section('SUR', study('lõikus', tag='procedure', **no))
        + section('DRUG', drug('Paratsetamool', **no), drug('Ibuprofeen', off), drug('Ratastool', off, c='3'))
        + section('IMM', shot('Leetrid', **no), shot('Teetanus'))
        + epicrisis(section('DGN', diagnosis('Vähk', 'C18', tnm(stage('T4', 'p')), original='pahaloomuline').replace(
            '<observation>', '<observation negationInd="true">', 1), diagnosis('Vähk B', 'C50', tnm(stage('T1', 'p')).replace(
                '<observation>', '<observation negationInd="true">'))),
                    section('OBJFIND', status, measured('80', **no)))
        + section('EC', obs(dgn, when('20240110'), coded('Infarkt', 'I21'), said('1.216.1', 'A', 'kõrge', **no),
                            source('Kiirabikaart', '9'), **no))
        + section('BKG', booking('silmaarst', off), booking('kirurg'))
        + section('REF', booking('günekoloog', e('statusCode', code='nullified')))
        + section('METRICS', measured('80', **no), measured('81'))
        + section('228272008', obs(code('TD', 'Deklaratsioon', EE + '2.5.1'), when('20240110'), answer))
        + section('DOC', sheet) + section('PRF', e('encounter', author(phone='tel:+3725000010'), **no)))


KNOWN = ('64572001', 'PROC', 'SUR', 'DRUG', 'ANA', 'IMM', 'EC', 'BKG', 'REF', 'METRICS', '228272008', 'DOC', 'PRF')


def only_text():
    """Each known section with a text and no entry."""
    return ''.join(section(c, title=f'Osa {c}', text=f'<paragraph>Tekst {c}.</paragraph>') for c in (*KNOWN, 'HOSP', 'AMBS'))


def other_entries():
    """Each known section with an entry of a kind the page has no place for, and a section within; then what an entry has more of."""
    group = e('organizer', code('G', 'Rühm', EE + '2.5.1'))
    inner = e('component', e('section', code('IN', 'Sees', EE + '2.5.1'), e('text', '<paragraph>Sees olev tekst.</paragraph>')))
    sections = ''.join(section(c, group, title=f'Osa {c}', raw=inner) for c in KNOWN)
    epi = epicrisis(section('DGN', diagnosis('Gripp', 'J10'), group, title='Diagnoos'),
                    section('ANAM', title='Anamnees', text='Kaebused', raw=inner),
                    section('SUM', group, title='Kokkuvõte'),
                    section('STATE', obs(code('S', 'Seisund', EE + '2.5.1'), e('text', 'seisund sõnades')), title='Seisund'),
                    section('OBJFIND', group, title='Leid', raw=inner))
    risk = section('228272008', obs(code('TD', 'Deklaratsioon', EE + '2.5.1'), when('20240110'), e('text', 'riske ei ole')))
    drug = medicine('tekstiga', extra=e('text', 'võtta koos toiduga') + e('effectiveTime', e(
        'period', value='8', unit='h'), xsi__type='PIVL_TS'))
    return sections + epi + risk + section('DRUG', drug)


def repeated():
    """Two authors, two stays, two values, two times, and codes without a code."""
    uncoded = e('code', e('originalText', 'oma sõnadega leid'), nullFlavor='OTH')
    two = author() + author('Jaan', 'Tamm')
    diagnosed = obs(code('DGN', 'Diagnoos', EE + '2.5.1'), when('20240110'), coded('Gripp', 'J10', original='raske gripp'),
                    coded('Astma', 'J45'), kind('MAIN', 'Põhihaigus'), two, source())
    drug = e('substanceAdministration', when('20240301'), when('20240401'), e('consumable', e('manufacturedProduct', e(
        'manufacturedMaterial', e('code', nullFlavor='OTH'), e('name', 'Nimega ravim')))), author(time='20240110'),
        author(time='20240111'), rel(course('7', 'd', dose('', rel(e('act', code('1', 'enne sööki')))))),
        source('Tavaretsept', '1', EE + '2.41.1'))
    stay = e('encounter', e('effectiveTime', when('20240201', 'low'), when('20240203', 'high')))
    stays = epicrisis(
        section('OBJFIND', obs(code('64049009', 'Staatus'), when('20240110'), rel(obs(uncoded, e('text', 'kirjeldus')))),
                obs(uncoded, when('20240110'), pq('5', 'cm'))), title_section()).replace('</encounter></entry>', '</encounter></entry>' + e('entry', stay), 1)
    weights = obs(code('363809009', 'Kehakaal'), when('20240110'), pq('80', 'kg'), pq('81', 'kg'))
    return section('64572001', diagnosed) + section('DRUG', drug) + stays + section('METRICS', weights)


def title_section():
    return section('SUM', title='Kokkuvõte', text='Tekst')


def tumour_words():
    """Invasion in words, two answers that disagree, an answer without a code; a TNM value that is not known."""
    def of(c, *inside):
        return diagnosis('Vähk ' + c, 'C1' + c, tnm(stage('T' + c, 'p'), inner=''.join(rel(x) for x in inside)))

    def flag(value):
        return e('value', xsi__type='BL', value=value)
    unknown = e('value', e('qualifier', code('c', 'c', EE + '1.295.1', 'value')), xsi__type='CD', nullFlavor='UNK')
    return epicrisis(section(
        'DGN', of('1', invasion(None, e('text', 'ei ole hinnatud'))), of('2', invasion('false', e('text', 'vähene'))),
        of('3', invasion(None, flag('true') + flag('false'))), of('4', invasion(None, flag('false') + flag('0'))),
        of('5', obs(e('code', nullFlavor='UNK'))), diagnosis('Vähk 6', 'C16', tnm(unknown))))



def denied_parts():
    """What stands within an entry and is denied or cancelled there: each under a word of its own, beside one that stands."""
    no, odd, off = {'negationInd': 'true'}, {'negationInd': 'vahel'}, e('statusCode', code=' cancelled')
    dgn = code('DGN', 'Diagnoos', EE + '2.5.1')
    residual = rel(obs(code('17964000', 'residuaaltuumor'), coded('R1 jääk', '1')))

    def aid(name, *inside, **more):
        return rel(e('supply', *inside, e('text', name), **more))

    def next_hospital(name, *inside, **more):
        return rel(e('encounter', *inside, e('performer', e('assignedEntity', e('representedOrganization', e('name', name)))), **more))

    def booking(name, *inside):
        return obs(code('AAA', name, EE + '1.293.4'), *inside, when('202403121000'), author())
    stay = e('effectiveTime', when('20240110', 'low'), when('20240115', 'high'))
    vaccine = given('Vaktsiin keelatud', 'L1').replace('<substanceAdministration>', '<substanceAdministration negationInd="true">')
    taken = dose(when('20240110'), rel(e('act', off, code('1', 'Hommik', inner=e('qualifier', code('73775008', 'Hommik', tag='value'))))),
                 moment('71997007', 'Lõuna'))
    final = section('DGN', diagnosis('Vähk', 'C18', tnm(stage('T4', 'p'), inner=residual + rel(invasion('false'))).replace(
        '<observation>', '<observation negationInd="true">', 1)), diagnosis('Vähk B', 'C50', tnm(inner=residual).replace(
            '<observation>', '<observation negationInd="true">', 1)), diagnosis('Vähk C', 'C61', tnm(stage('T1', 'p'), inner=residual)))
    return (
        section('64572001', found('Gripp', 'J10'), found('Astma', 'J45', **odd))
        + section('DRUG', medicine('kuuriga', course('7', 'd', taken)), medicine('kuur keelatud', course('9', 'd', dose('')).replace(
            '<encounter>', '<encounter negationInd="true">')), medicine('lõpetatud ravim', extra=e('statusCode', code='aborted')))
        + section('IMM', vaccination('20200101', vaccine, given('Vaktsiin antud', 'L2')))
        + epicrisis(final, section('STATE', obs(code('S', 'Seisund', EE + '2.5.1'), coded('halvenenud', '1'), **no)),
                    section('OBJFIND', obs(code('363809009', 'Kehakaal'), when('20240110'), e('text', 'umbes sada'), **no),
                            obs(code('364644000', 'Funktsioonid'), when('20240110'), finding(
                                '1', 'kuulmine', e('text', 'nõrk'), aid('kuuldeaparaat', off), aid('kepp')))),
                    stay=stay + next_hospital('Keelatud haigla', **no) + next_hospital('Järgmine haigla'))
        + epicrisis(title_section(), stay=stay).replace('<encounter>', '<encounter negationInd="true">')
        + section('EC', obs(dgn, when('20240110'), coded('Infarkt', 'I21'), rel(obs(
            code('A', 'Hinnang', EE + '2.5.1'), coded('hospitaliseeriti', '1', EE + '1.215.1'), rel(e('act', e('performer', e(
                'assignedEntity', e('representedOrganization', e('name', 'Loobunud haigla')))), **no)))), source('Kiirabikaart', '9')))
        + section('BKG', booking('silmaarst', off), booking('kirurg', e('statusCode', code='aborted')), booking('hambaarst'))
        + section('REF', booking('günekoloog', e('statusCode', code='aborted')), booking('naistearst', e('statusCode', code=' completed')))
        + section('METRICS', obs(code('363809009', 'Kehakaal'), when('20240110'), e('text', 'umbes sada'), **no),
                  obs(code('50373000', 'Pikkus'), when('20240110'), pq('180', 'cm')))
        + section('SUR', e('procedure', code('7001', 'lõikus', EE + '1.6'), when('20240110'), source(), e('entryRelationship', obs(
            code('8', 'tüsistus'), coded('verejooks', '1')), **no))))


def other_parts():
    """What stands below an entry where the page looks for nothing, each under a word of its own."""
    aid = rel(e('supply', code('7', 'vahend'), e('text', 'vahendi tekst')))
    def more(word):
        return finding('9', 'lisa ' + word, coded('väärtus ' + word, '9'), finding('8', 'sügav ' + word, e('text', 'tekst ' + word)), aid)
    dgn = code('DGN', 'Diagnoos', EE + '2.5.1')
    named = rel(obs(code('X', 'Muu diagnoos', EE + '2.5.1'), coded('Nohu', 'J00')))
    status = obs(code('STAATUS', 'Tundmatu staatus'), when('20240110'), finding('364066008', 'Süda', finding(
        '271649006', 'Süstoolne', pq('140', 'mm[Hg]')), e('text', 'südame tekst')))
    known = obs(code('64049009', 'Staatus'), when('20240110'), finding('364066008', 'Veresoonkond', e('text', 'korras'), aid))
    within = e('component', e('section', code('IN', 'Sees', EE + '2.5.1'), e('text', '<paragraph>Sees olev tekst.</paragraph>')))
    sheet = e('act', code('CIW', 'TVL', EE + '2.12.8'), author(), rel(e('act', code('CIWPER', 'Periood', EE + '2.12.8'), e(
        'effectiveTime', when('20240101', 'low'), when('20240110', 'high')))), named)
    noted = rel(e('act', code('1', 'Hommik', inner=e('qualifier', code('73775008', 'Hommik', tag='value'))), e('text', 'enne kohvi')))
    group = e('organizer', code('G', 'Rühm', EE + '2.5.1'))
    return (
        section('64572001', found('Gripp', 'J10', more('diagnoosil')))
        + section('PROC', e('observation', code('7000', 'uuring', EE + '1.6'), when('20240110'), rel(obs(
            code('PROC', 'Uuring', EE + '2.5.3'), e('text', 'kirjeldus'), more('uuringul'))), source()), group, text='<paragraph>Uuringute tekst.</paragraph>')
        + section('SUR', e('procedure', code('7001', 'lõikus', EE + '1.6'), when('20240110'), more('operatsioonil'), aid, source()))
        + section('DRUG', medicine('Paratsetamool', course('7', 'd', dose(when('20240110'), noted)), extra=named))
        + epicrisis(section('DGN', diagnosis('Vähk', 'C18', rel(obs(code('MUU', 'muu kasvaja'), coded('muu väärtus', '1'), more('kasvajal'))))),
                    section('STATE', obs(code('S', 'Seisund', EE + '2.5.1'), coded('paranenud', '1'), more('seisundil'))),
                    section('OBJFIND', status, known, obs(code('364644000', 'Funktsioonid'), when('20240110'), finding(
                        '1', 'kuulmine', e('text', 'hea'), more('funktsioonil')))))
        + section('EC', obs(dgn, when('20240110'), coded('Infarkt', 'I21'), rel(obs(
            code('A', 'Hinnang', EE + '2.5.1'), e('text', 'hinnang sõnades'), more('kiirabil'))), source('Kiirabikaart', '9')))
        + section('METRICS', obs(code('363809009', 'Kehakaal'), when('20240110'), pq('80', 'kg'), more('mõõtmisel')),
                  obs(code('8867-4', 'Pulss'), when('20240110'), pq('72', '/min'), more('pulsil')), raw=within)
        + section('DOC', sheet))

def in_language(name):
    return lambda head: re.sub(r'(<ns:languageCode code=")[^"]*"', rf'\1{name}"', head)


def words():
    return section('64572001', found('Gripp', 'J10', time='eile'), obs(
        code('DGN', 'Diagnoos', EE + '2.5.1'), when('20240110'), coded('Astma', 'J45'), author(), source()))


def nested():
    return lab.section(labs.nested())


def header(head):
    """A patient of another country with one name, an unknown warning without a text and a case number."""
    head = re.sub(r'<ns:given>Ly</ns:given>\s*', '', head)
    head = re.sub(r'root="[\d.]+" extension="48905059995"', f'root="{EE}2.246.1" extension="FI-1234"', head)
    head, n = re.subn(r'<ext:completionCode.*?</ext:completionCode>',
                      '<ext:completionCode ext:code="TTSK-999" ext:codeSystem="1.2.3"/><ext:completionCode '
                      'ext:code="TLIN-004" ext:codeSystem="1.2.3"/>', head, flags=re.S)
    assert n == 1
    return re.sub(r'(<ns:languageCode[^>]*/>)', r'\1<ns:setId root="1.2.3" extension="H-1"/>', head, count=1)


CASES = {
    'header': ('The header without the usual parts', diagnoses, header),
    'diagnoses': ('A diagnosis without a kind, two names under one code, no author, no date', diagnoses, None),
    'dates': ('Dates without a day or a month, and values that are no dates', dates, None),
    'studies': ('Results beside descriptions, a site in words, a measured result, a study without a finding', studies, None),
    'medicines': ('Units of time, two courses and two doses, moments of the day', medicines, None),
    'vaccinations': ('Two substances, a completed vaccination, two on one day', vaccinations, None),
    'tumours': ('Tumour data with invasion found, denied, unknown and absent; other kinds; tumour data of old', tumours, None),
    'findings': ('Two general states, an unknown system, measurements repeated and unknown', findings, None),
    'texts': ('Paragraphs, lists, tables and bare text; two states; unknown sections', texts, None),
    'ambulance': ('Three hospitals, no priority, an unknown assessment', ambulance, None),
    'bookings': ('Bookings without referrals', bookings, None),
    'measurements': ('Two weights in one day, an unknown measurement, an index that cannot be divided', measurements, None),
    'risks': ('Answers yes, no, none and one that is neither', risks, None),
    'leave': ('Two periods of one sheet; a doctor without a telephone', leave, None),
    'other-section': ('A section the page has no place for', lambda: section(
        'NEWS', title='Uus osa', text='<paragraph>Uue osa tekst.</paragraph>') + section('CODED', diagnosis('Gripp', 'J10')), None),
    'less-than-in-attribute': ('A "<" in an attribute', lambda: section('64572001', obs(
        code('DGN', 'Diagnoos', EE + '2.5.1'), when('20240110'), coded('alla &lt;5', 'J10'), kind('MAIN', 'Põhihaigus'))), None),
    'main-second': ('The main diagnosis after another, two of them, none', main_second, None),
    'denied': ('Entries that the document denies or has cancelled', denied, None),
    'only-text': ('Known sections with a text and no entry', only_text, None),
    'other-entries': ('Known sections with entries of other kinds and sections within', other_entries, None),
    'repeated': ('Two authors, stays, values and times; codes without a code', repeated, None),
    'tumour-words': ('Invasion in words, answers that disagree, an unknown TNM value', tumour_words, None),
    'denied-parts': ('Parts of an entry that the document denies or has cancelled', denied_parts, None),
    'other-parts': ('Observations below an entry where the page looks for none', other_parts, None),
    'english': ('Our words in a document in English', words, in_language('ENG')),
    'russian': ('Our words in a document in Russian', words, in_language('rus')),
    'nested-labs': ('Results one level deeper, each with a reference of its own', nested, None),
}


def spaced(xml):
    """An entry a line."""
    return re.sub('(<component>|<entry>|<entryRelationship>)', r'\n\1', xml).lstrip()


def main():
    for version in ('8.0', '9.0'):
        target = OUT / version
        target.mkdir(parents=True, exist_ok=True)
        for old in target.glob('*.xml'):
            old.unlink()
        for name, (comment, body, change) in CASES.items():
            head = re.sub(r'Standards/[\d.]+/XSL', f'Standards/{version}/XSL', HEAD)
            xml = spaced(body())
            (target / f'{name}.xml').write_text(
                f'{change(head) if change else head}\n<!-- {comment} -->\n{xml}\n{TAIL}', encoding='utf-8')
    print(f'{len(CASES)} cases in {OUT}')


if __name__ == '__main__':
    main()
