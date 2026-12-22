#!/usr/bin/env python3
"""Write the synthetic description of the state of health for the units of the laboratory table of tsk.xsl 6.1 and 7.0.

The published page writes the first unit it finds in an analysis into its first row. The document is the 7.0 sample with
its laboratory section and its colonoscopies alone. The analyses lack the unit of the first, a middle or the last result, or give it in
another way, or have several results of one parameter, which the page writes as one number. A
colonoscopy has several findings, which the page runs together too.

    python3 scripts/cda/make-tsk-units-case.py
"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SAMPLE = ROOT / 'forge-ee/src/test/resources/org/helex/forge/cda/samples/certificate/CDA_TSK_KM_1-7.0.xml'
OUT = (ROOT / 'forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl/strict-pages/cases/synthetic'
       / 'state_of_health_units.xml')
LOINC = 'codeSystem="2.16.840.1.113883.6.1" codeSystemName="LOINC"'


def value(number, unit=None):
    return f'<value xsi:type="PQ" value="{number}"' + (f' unit="{unit}"' if unit else '') + '/>'


def deeper(*values):
    return ('<entryRelationship typeCode="REFR"><observation classCode="OBS" moodCode="EVN">'
            '<code code="ANA" codeSystem="1.3.6.1.4.1.28284.6.2.2.5.1"/>' + ''.join(values)
            + '</observation></entryRelationship>')


def parameter(name, body=''):
    return (f'<entryRelationship typeCode="REFR"><observation classCode="OBS" moodCode="EVN">'
            f'<code code="{name}" {LOINC} displayName="{name}"/>{body}</observation></entryRelationship>')


def analysis(name, day, *parameters):
    return (f'<entry typeCode="COMP"><procedure classCode="PROC" moodCode="EVN"><code code="{name}" {LOINC} '
            f'displayName="{name}"/><statusCode code="completed"/><effectiveTime value="201606{day:02d}"/>'
            + ''.join(parameters)
            + '<reference typeCode="REFR"><externalDocument><id root="1.3.6.1.4.1.28284.1.1" extension="'
            f'{name}-allikas"/><code code="2" displayName="Ambulatoorne epikriis"/></externalDocument></reference>'
            '</procedure></entry>')


ANALYSES = [
    analysis('esimene', 1, parameter('A1', deeper(value(11))), parameter('A2', deeper(value(12, 'mmol/L'))),
             parameter('A3', deeper(value(13, 'g/L')))),
    analysis('keskmine', 2, parameter('B1', deeper(value(21, 'mmol/L'))), parameter('B2', deeper(value(22))),
             parameter('B3', deeper(value(23, 'g/L')))),
    analysis('viimane', 3, parameter('C1', deeper(value(31, 'mmol/L'))), parameter('C2', deeper(value(32, 'g/L'))),
             parameter('C3', deeper(value(33)))),
    # The results of the parameters themselves, and both kinds together.
    analysis('otse', 4, parameter('D1', value(41)), parameter('D2', value(42, 'mmol/L'))),
    analysis('segamini', 5, parameter('E1', value(51, 'g/L')), parameter('E2', deeper(value(52, 'mmol/L')))),
    analysis('tulemuseta', 6, parameter('F1'), parameter('F2', deeper(value(62, 'mmol/L')))),
    # A result as text, with its unit in a second value.
    analysis('tekstina', 7, parameter('G1', deeper('<value xsi:type="ED">71</value>',
                                                   '<value xsi:type="PQ" unit="%"/>')),
             parameter('G2', deeper(value(72, 'mmol/L')))),
    analysis('ilma', 8, parameter('H1', deeper(value(81))), parameter('H2', deeper(value(82)))),
    # Several results of one parameter, in the first row and in later ones.
    analysis('mitu', 9, parameter('J1', deeper(value(91)) + deeper(value(92, 'mmol/L'))),
             parameter('J2', deeper(value(93, 'g/L'), value(94))),
             parameter('J3', value(95) + deeper(value(96, '%')))),
]


def finding(name='', site='', detail=''):
    return ('<entryRelationship typeCode="GEVL"><observation classCode="OBS" moodCode="EVN">'
            '<code code="PROC" codeSystem="1.3.6.1.4.1.28284.6.2.2.5.4"/>'
            + (f'<text>{detail}</text>' if detail else '')
            + f'<value xsi:type="CD" code="{name}" codeSystem="1.3.6.1.4.1.28284.6.2.1.286.1" displayName="{name}"/>'
            + (f'<targetSiteCode code="{site}" displayName="{site}"/>' if site else '')
            + '</observation></entryRelationship>')


# Three findings of one colonoscopy, the middle one without a site or a detail, between examinations with one and none.
COLONOSCOPIES = [
    analysis('skoopia1', 11, finding('leid1', 'paik1', 'täpsustus1')),
    analysis('skoopia2', 12, finding('leid2', 'paik2', 'täpsustus2'), finding('leid3'),
             finding('leid4', 'paik4', 'täpsustus4')),
    analysis('skoopia3', 13),
]


def document():
    sample = re.sub(r'<!--.*?-->', '', SAMPLE.read_text(encoding='utf-8'), flags=re.S)
    start = sample.index('>', sample.index('<ns:structuredBody')) + 1
    end = sample.index('</ns:structuredBody>')
    section = ('<component><section><code code="ANA" codeSystem="1.3.6.1.4.1.28284.6.2.2.11.8" '
               'displayName="Laboratoorsed uuringud"/><title>Laboratoorsed uuringud</title><text/>\n'
               + '\n'.join(ANALYSES) + '\n</section></component>\n'
               '<component><section><code code="KOLO" codeSystem="1.3.6.1.4.1.28284.6.2.2.11.8" '
               'displayName="Koloskoopia"/><title>Koloskoopia</title><text/>\n'
               + '\n'.join(COLONOSCOPIES) + '\n</section></component>')
    return re.sub(r'\n\s*\n+', '\n', sample[:start] + '\n' + section + '\n' + sample[end:])


if __name__ == '__main__':
    OUT.write_text(document(), encoding='utf-8')
    print(f'{len(ANALYSES)} analyses written to {OUT}')
