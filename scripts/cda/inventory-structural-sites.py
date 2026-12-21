#!/usr/bin/env python3
"""Inventory candidate XSLT risk sites; output is not a trusted clinical catalogue."""
import argparse
import hashlib
import json
from pathlib import Path
import sys
import xml.etree.ElementTree as ET
import xml.parsers.expat

REPO = Path(__file__).resolve().parents[2]
ROOT = REPO / 'forge-ee-xsl/src/main/resources/org/helex/forge/cda/xsl'
CLOSURE = REPO / 'forge-ee-xsl/strict-policy/dependency-closure.json'
OUTPUT = REPO / 'forge-ee-xsl/build/strict-structural-inventory.json'
XSL = '{http://www.w3.org/1999/XSL/Transform}'


def digest(data):
    return hashlib.sha256(data).hexdigest()


def inventory():
    closure_bytes = CLOSURE.read_bytes()
    closure = json.loads(closure_bytes)
    files = {}
    entries = {}
    for entry, details in sorted(closure['entries'].items()):
        if details['missing_compile']:
            raise ValueError('missing static include in ' + entry)
        entries[entry] = sorted(details['compile_files'])
        for path, expected in details['compile_files'].items():
            previous = files.setdefault(path, expected)
            if previous != expected:
                raise ValueError('conflicting resource digest: ' + path)
    if len(entries) != 97:
        raise ValueError('unexpected candidate count')
    sites = {}
    for path, expected in sorted(files.items()):
        resource = (ROOT / path).resolve()
        if not resource.is_relative_to(ROOT.resolve()):
            raise ValueError('resource outside root')
        data = resource.read_bytes()
        if digest(data) != expected:
            raise ValueError('resource digest mismatch: ' + path)
        verifier = xml.parsers.expat.ParserCreate()
        def reject_doctype(*_):
            raise ValueError('doctype in resource: ' + path)
        verifier.StartDoctypeDeclHandler = reject_doctype
        verifier.ExternalEntityRefHandler = lambda *_: 0
        verifier.Parse(data, True)
        document = ET.fromstring(data)
        found = []
        def visit(element, location):
            tag = element.tag
            if not isinstance(tag, str):
                return
            local = tag.rsplit('}', 1)[-1]
            attrs = element.attrib
            reasons = set()
            if tag in (XSL + 'copy-of', XSL + 'copy', XSL + 'element', XSL + 'attribute'):
                reasons.add('dynamic-or-copied-output')
            if attrs.get('disable-output-escaping') == 'yes':
                reasons.add('disable-output-escaping')
            if not tag.startswith(XSL) and local.lower() in ('script', 'style', 'form', 'input', 'select', 'textarea', 'button', 'img', 'iframe', 'object'):
                reasons.add('ui-active-or-image')
            if not tag.startswith(XSL) and any(k.lower() in ('id', 'class', 'style') or k.lower().startswith('on') for k in attrs):
                reasons.add('presentation-or-selector')
            if any('document(' in value or 'doc(' in value for value in attrs.values()):
                reasons.add('resource-expression')
            if tag == XSL + 'result-document':
                reasons.add('secondary-output')
            if reasons:
                found.append({'location': location, 'name': tag, 'attributes': dict(sorted(attrs.items())),
                              'signals': sorted(reasons), 'classification': 'unreviewed'})
            counts = {}
            for child in element:
                counts[child.tag] = counts.get(child.tag, 0) + 1
                visit(child, location + '/' + child.tag + '[' + str(counts[child.tag]) + ']')
        visit(document, '/' + document.tag + '[1]')
        sites[path] = found
    return {'status': 'unreviewed research inventory; not a runtime or clinical catalogue',
            'closure_sha256': digest(closure_bytes), 'resources': dict(sorted(files.items())),
            'candidate_entries': entries, 'sites_by_resource': sites,
            'limitations': ['Signals are not exhaustive and are not trust classifications.',
                            'An empty site list is not proof of safe output.',
                            'No entry is approved by this inventory.']}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    data = (json.dumps(inventory(), ensure_ascii=False, indent=2) + '\n').encode()
    if args.check:
        if not OUTPUT.exists() or OUTPUT.read_bytes() != data:
            print('candidate inventory differs from generated output', file=sys.stderr)
            return 1
    else:
        OUTPUT.write_bytes(data)
    print('sha256=' + digest(data))
    return 0


if __name__ == '__main__':
    sys.exit(main())
