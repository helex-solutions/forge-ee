#!/usr/bin/env python3
"""Capture what the published lab-results script draws, as the reference for the strict server-side port.

The published 8.x/9.0 pages fill their lab table in the browser: analysis.js reads a raw copy of the document and
fills the analyseList template. This script opens each published page (rendered by forge-ee with its scripts kept)
in headless Chrome, lets that script run, and records the table it drew as a logical JSON: groups by sample date,
rows with their level, name, results (and whether each is flagged abnormal or bold), unit, reference, confirmation
time and remark rows. The strict renderer must produce the same logical table.

    python3 scripts/cda/lab-view-baseline.py PAGES_DIR OUT_DIR

PAGES_DIR holds published pages (*.html) from `./gradlew :forge-ee-xsl:labViewPages`; OUT_DIR receives one JSON per
page. Chrome runs with no network access and a throwaway profile; nothing is fetched.
"""
import html
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

CHROME = os.environ.get('CHROME', '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome')

# jQuery 3 runs ready handlers asynchronously, possibly after the load event; this waits one more (virtual) second
# after load, then writes the table it finds. A page that has not finished drawing still shows its placeholders, which
# the result records.
EXTRACT = r'''
<script>
window.addEventListener('load', function () { setTimeout(report, 1000); });
function report() {
  var report;
  try { report = extract(); } catch (e) { report = {error: String(e && e.stack || e)}; }
  var pre = document.createElement('pre');
  pre.id = 'forge-lab-baseline';
  pre.textContent = JSON.stringify(report);
  document.body.appendChild(pre);
}
function extract() {
  // Each field is what a reader sees: innerText, after the page's CSS (white-space, display) has applied. The raw
  // textContent is kept beside it for diagnosis only.
  function seen(el) { return el ? {text: el.innerText, raw: el.textContent} : null; }
  function results(td, level) {
    if (level === 3) {
      return [{value: seen(td), abnormal: td.classList.contains('analyse-not-normal'), bold: false}];
    }
    var out = [];
    for (var i = 0; i < td.children.length; i++) {
      var div = td.children[i];
      out.push({value: seen(div), abnormal: div.classList.contains('analyse-not-normal'),
                bold: div.classList.contains('analyse-bold')});
    }
    return out;
  }
  // The lines of the box the answers' page shows under the pointer. The page keeps the box of the row before when the
  // two have one name, so a row of another name is pointed at first; without one, the box is what a reader gets.
  function box(tr) {
    var all = Array.prototype.slice.call(document.querySelectorAll('.analyse-row-1, .analyse-row-2, .analyse-row-3'));
    function name(row) { return row.querySelector('.analyse-name').textContent; }
    var other = all.filter(function (row) { return name(row) !== name(tr); })[0];
    [other, tr].forEach(function (row) { if (row) row.dispatchEvent(new MouseEvent('mouseover', {bubbles: true})); });
    var info = document.getElementById('analyse-info');
    // Read as shown: display and position follow the pointer, the text does not.
    var lines = Array.prototype.map.call(info.querySelectorAll('tr'), function (line) {
      return Array.prototype.map.call(line.children, function (td) { return td.textContent.trim(); }).join(' ').trim();
    });
    return {lines: lines, stale: !other && all.length > 1 && all[0] !== tr};
  }
  function answerRows(tbody, level, out) {
    for (var i = 0; i < tbody.children.length; i++) {
      var tr = tbody.children[i];
      var remark = tr.querySelector(':scope > td.analyse-remark');
      var nested = tr.querySelector(':scope > td > table > tbody');
      if (tr.classList.contains('analyse-row-' + level)) {
        var shape = 0, td = null;
        for (var s = 1; s <= 3 && !shape; s++) {
          td = tr.querySelector(':scope > td.analyse-result-' + s);
          if (td) shape = s;
        }
        out.push({level: level, shape: shape, name: seen(tr.querySelector(':scope > td.analyse-name')),
                  results: [{value: seen(td), abnormal: td.classList.contains('analyse-not-normal'),
                             bold: td.classList.contains('analyse-bold')}],
                  unit: seen(tr.querySelector(':scope > td.analyse-unit')),
                  reference: seen(tr.querySelector(':scope > td.analyse-reference')), box: box(tr)});
      } else if (remark) out.push({level: level, remark: seen(remark)});
      else if (nested) answerRows(nested, level + 1, out);
      else out.push({level: level, unknown: tr.outerHTML});
    }
  }
  // The answers' page: a specimen's lines, then its own table, for each group.
  function answerGroups(list) {
    var groups = [], lines = [];
    for (var i = 0; i < list.children.length; i++) {
      var child = list.children[i];
      if (child.tagName === 'DIV') {
        for (var j = 0; j < child.children.length; j++) lines.push(seen(child.children[j]));
        continue;
      }
      var group = {specimen: lines, rows: []};
      lines = [];
      var body = child.querySelectorAll(':scope > tbody > tr')[1].querySelector(':scope > td > table > tbody');
      if (body) answerRows(body, 1, group.rows);
      groups.push(group);
    }
    return groups;
  }
  function rows(tbody, level, out) {
    for (var i = 0; i < tbody.children.length; i++) {
      var tr = tbody.children[i];
      var cls = 'analyse-row-' + level;
      if (tr.classList.contains(cls)) {
        try {
        var nameTd = tr.querySelector(':scope > td.analyse-name');
        var name = level === 1 ? nameTd : nameTd.querySelector(':scope > div');
        var shape = 0, resultTd = null;
        for (var s = 1; s <= 3; s++) {
          resultTd = tr.querySelector(':scope > td.analyse-result-' + s);
          if (resultTd) { shape = s; break; }
        }
        out.push({level: level, shape: shape, name: seen(name), results: results(resultTd, level),
                  unit: seen(tr.querySelector(':scope > td.analyse-unit')),
                  reference: seen(tr.querySelector(':scope > td.analyse-reference')),
                  time: seen(tr.querySelector(':scope > td.analyse-result-date'))});
        } catch (e) { throw new Error(e + ' in ' + tr.outerHTML.substring(0, 600)); }
        continue;
      }
      var remark = tr.querySelector(':scope > td.analyse-remark');
      if (remark) { out.push({level: level, remark: seen(remark)}); continue; }
      var nested = tr.querySelector(':scope > td > table > tbody');
      if (nested) { rows(nested, level + 1, out); continue; }
      out.push({level: level, unknown: tr.outerHTML});
    }
  }
  var blocks = [];
  document.querySelectorAll('div.analyseList').forEach(function (list) {
    // A script that stopped before binding leaves its template (and every placeholder) in the page.
    if (list.querySelector('[render-each]')) { blocks.push({drawn: false}); return; }
    if (document.getElementById('analyse-info')) {
      blocks.push({drawn: true, groups: answerGroups(list), placeholders: list.textContent.indexOf('{') >= 0});
      return;
    }
    var groups = [];
    var outer = list.querySelector(':scope > table > tbody');
    for (var i = 0; outer && i < outer.children.length; i++) {
      var tr = outer.children[i];
      var inner = tr.querySelector(':scope > td > table > tbody');
      var group = {date: seen(tr.querySelector(':scope > td.analyse-date > div')), rows: []};
      if (inner) rows(inner, 1, group.rows);
      groups.push(group);
    }
    blocks.push({drawn: true, groups: groups, placeholders: list.textContent.indexOf('{') >= 0});
  });
  return {blocks: blocks};
}
</script>
'''


def version():
    out = subprocess.run([CHROME, '--version'], capture_output=True, text=True, timeout=60)
    return out.stdout.strip()


def capture(page, work):
    source = page.read_text(encoding='utf-8')
    i = source.rfind('</body>')
    if i < 0:
        raise SystemExit(f'{page}: no </body>')
    staged = work / page.name
    staged.write_text(source[:i] + EXTRACT + source[i:], encoding='utf-8')
    out = subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--no-first-run', '--no-default-browser-check',
                          '--disable-background-networking', '--disable-extensions', '--disable-sync',
                          '--proxy-server=127.0.0.1:9', '--proxy-bypass-list=<-loopback>',
                          f'--user-data-dir={work / "profile"}', '--virtual-time-budget=10000',
                          '--dump-dom', staged.as_uri()],
                         capture_output=True, text=True, timeout=120)
    m = re.search(r'<pre id="forge-lab-baseline">(.*?)</pre>', out.stdout, re.S)
    if not m:
        raise SystemExit(f'{page}: the extraction did not run')
    result = json.loads(html.unescape(m.group(1)))
    if 'error' in result:
        raise SystemExit(f'{page}: {result["error"]}')
    return result


def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    pages, target = Path(sys.argv[1]), Path(sys.argv[2])
    target.mkdir(parents=True, exist_ok=True)
    chrome = version()
    with tempfile.TemporaryDirectory() as tmp:
        for page in sorted(pages.glob('*.html')):
            result = capture(page, Path(tmp))
            result = {'chrome': chrome, **result}
            name = page.name[:-len('.html')] + '.json'
            (target / name).write_text(json.dumps(result, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
            rows = sum(len(g['rows']) for b in result['blocks'] for g in b.get('groups', []))
            drawn = ' NOT DRAWN' if not all(b['drawn'] for b in result['blocks']) else ''
            print(f'{name}: {len(result["blocks"])} block(s), {rows} row(s){drawn}')


if __name__ == '__main__':
    main()
