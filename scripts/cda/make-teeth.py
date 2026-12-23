#!/usr/bin/env python3
"""The pictures of the teeth that the dental pages load with a script (HTML policy rule 7).

    scripts/cda/make-teeth.py          # write strict-policy/teeth.tsv, the list of the pictures with their SHA-256
    scripts/cda/make-teeth.py --check  # fail when the list is not what the published stylesheets give

The pictures themselves are not kept a second time in the repository. The Gradle build (task strictTeeth) takes them from
the published stylesheets, compares each with the list, and writes strict/teeth.xsl into the jar. module() gives the same
text here, for the catalogue, which pins its SHA-256: were the two to differ by a byte, the renderer would refuse.

The published dental stylesheets keep the pictures as text in a script: $('.CLASS').attr('src', 'data:...'). This reads
those lines as text and runs nothing. Every published file must be the one pinned in the dependency closure, every such
line must be read, the same class twice must be the same picture, and all ten stylesheets must agree.
"""
import base64
import hashlib
import json
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
XSL_ROOT = REPO / 'forge-ee-xsl/src/main/resources/org/helex/forge/cda/xsl'
CLOSURE = REPO / 'forge-ee-xsl/strict-policy/dependency-closure.json'
OUTPUT = REPO / 'forge-ee-xsl/strict-policy/teeth.tsv'
ENTRIES = [f'{version}/{name}.xsl' for name in ('hambakaart', 'hambastaatus') for version in ('5.1', '6.0', '7.0', '8.0', '9.0')]
LINE = re.compile(r"\$\('\.((?:active-)?tooth-image-(?:l?[1-8][1-8]|full))'\)\.attr\('src'\s*,\s*'data:image/(jpg|jpeg|png);base64,([A-Za-z0-9+/=\s]+)'\)")
SIGNATURES = {'jpeg': b'\xff\xd8\xff', 'png': b'\x89PNG\r\n\x1a\n'}
MAX_BYTES = 262144
# The permanent teeth, as the chart has them; the milk teeth 51 to 85 share the pictures of 11 to 45.
PERMANENT = [f'{q}{n}' for q in '1234' for n in range(1, 9)]
MILK = [f'{q}{n}' for q in '5678' for n in range(1, 6)]


def pictures(text, place):
    found = {}
    lines = LINE.findall(text)
    if len(lines) != len(re.findall(r"\.attr\('src'", text)):
        raise ValueError(f'{place}: a picture is written in a way this does not read')
    for name, kind, data in lines:
        kind = 'jpeg' if kind == 'jpg' else kind
        data = re.sub(r'\s', '', data)
        raw = base64.b64decode(data, validate=True)
        if len(raw) > MAX_BYTES or not raw.startswith(SIGNATURES[kind]) or base64.b64encode(raw).decode() != data:
            raise ValueError(f'{place}: {name} is no picture that may be shown')
        if found.setdefault(name, (kind, data)) != (kind, data):
            raise ValueError(f'{place}: {name} has two pictures')
    return found


def read():
    closure = json.loads(CLOSURE.read_text(encoding='utf-8'))
    digests = json.dumps(closure)
    common = None
    for entry in ENTRIES:
        content = (XSL_ROOT / entry).read_bytes()
        if hashlib.sha256(content).hexdigest() not in digests:
            raise ValueError(f'{entry}: not the pinned file')
        found = pictures(content.decode('utf-8'), entry)
        if common not in (None, found):
            raise ValueError(f'{entry}: other pictures than the stylesheets before it')
        common = found
    names = PERMANENT + MILK
    expected = {f'{state}tooth-image-{side}{name}' for state in ('', 'active-') for side in ('', 'l') for name in names} | {'tooth-image-full'}
    if set(common) != expected:
        raise ValueError(f'not one picture for each tooth: {sorted(set(common) ^ expected)}')
    for name in expected - {'tooth-image-full'}:
        if common[name] != common[re.sub(r'image-l', 'image-', name)]:
            raise ValueError(f'{name}: another picture than the tooth itself')
    return {name: common[name] for name in sorted(common) if 'image-l' not in name}


def module(found):
    first, variables, entries = {}, [], []
    for name, (kind, data) in found.items():
        digest = hashlib.sha256(base64.b64decode(data)).hexdigest()
        if digest not in first:
            first[digest] = f'fd:p{len(first) + 1}'
            variables.append(f'  <!-- {digest} -->\n  <xsl:variable name="{first[digest]}" as="xs:string" select="\'data:image/{kind};base64,{data}\'"/>')
        entries.append(f"      '{name}': ${first[digest]}")
    return '''<?xml version="1.0" encoding="UTF-8"?>
<!--
  Written by the build (task strictTeeth). The pictures of the teeth, as the ten published dental stylesheets have
  them in their script, by the class of the place: active is a tooth with something recorded (blue), the others are
  grey. Before each picture stands the SHA-256 of its bytes (HTML policy rule 7).
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:fd="urn:forge-strict:dental"
    exclude-result-prefixes="#all">
''' + '\n'.join(variables) + '''
  <xsl:variable name="fd:pictures" as="map(xs:string, xs:string)" select="map{
''' + ',\n'.join(entries) + '''}"/>
</xsl:stylesheet>
'''


def manifest(found):
    rows = [f'{name}\t{kind}\t{hashlib.sha256(base64.b64decode(data)).hexdigest()}' for name, (kind, data) in found.items()]
    return ('# The pictures of the teeth: the class of the place, the kind, the SHA-256 of the bytes (HTML policy rule 7).\n'
            '# Written by scripts/cda/make-teeth.py; a picture that is not in this list fails the build.\n' + '\n'.join(rows) + '\n')


def main():
    text = manifest(read())
    if '--check' in sys.argv[1:]:
        if OUTPUT.read_text(encoding='utf-8') != text:
            sys.exit(f'{OUTPUT.name} is not what the published stylesheets give')
        return
    OUTPUT.write_text(text, encoding='utf-8')
    print(f'wrote {OUTPUT.relative_to(REPO)}')


if __name__ == '__main__':
    main()
