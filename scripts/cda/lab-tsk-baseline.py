#!/usr/bin/env python3
"""Capture the laboratory table the published state of health description (tsk.xsl, 8.0 to 9.0) draws in Chrome.

As lab-view-baseline.py, whose extraction this uses. The table differs in two things: a group has a material beside its
date, recorded here as "date | material", and a row has no confirmation time.

    X=$PWD/forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl
    ./gradlew :forge-ee-xsl:labViewPages --args="$X/strict-pages/cases $X/strict-labs-tsk/cases $PWD/build/lab-tsk-pages"
    python3 scripts/cda/lab-tsk-baseline.py build/lab-tsk-pages $X/strict-labs-tsk/baseline
"""
import importlib.util
import json
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

spec = importlib.util.spec_from_file_location('lab_view', Path(__file__).resolve().parent / 'lab-view-baseline.py')
view = importlib.util.module_from_spec(spec)
spec.loader.exec_module(view)

DATE = "date: seen(tr.querySelector(':scope > td.analyse-date > div'))"
assert view.EXTRACT.count(DATE) == 1
view.EXTRACT = view.EXTRACT.replace(
    DATE, "date: joined(tr.querySelector(':scope > td.analyse-date > div'), "
          "tr.querySelector(':scope > td.analyse-specimen > div'))").replace(
    'function seen(el)', "function joined(a, b) { return {text: a.innerText + ' | ' + b.innerText}; }\n  "
                         'function seen(el)', 1)


def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    pages, target = Path(sys.argv[1]), Path(sys.argv[2])
    target.mkdir(parents=True, exist_ok=True)
    wanted = [p for p in sorted(pages.glob('*.html')) if 'class="analyse-specimen"' in p.read_text(encoding='utf-8')]
    if not wanted:
        raise SystemExit(f'{pages}: no page has this table')
    for old in target.glob('*.json'):
        old.unlink()
    chrome = view.version()

    def capture(page):
        with tempfile.TemporaryDirectory() as tmp:
            return view.capture(page, Path(tmp))

    with ThreadPoolExecutor(4) as pool:
        for page, result in zip(wanted, pool.map(capture, wanted)):
            (target / (page.stem + '.json')).write_text(
                json.dumps({'chrome': chrome, **result}, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
            rows = sum(len(g['rows']) for b in result['blocks'] for g in b.get('groups', []))
            drawn = '' if all(b['drawn'] for b in result['blocks']) else ' NOT DRAWN'
            print(f'{page.stem}: {rows} row(s){drawn}')


if __name__ == '__main__':
    main()
