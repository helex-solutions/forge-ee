#!/usr/bin/env python3
"""Capture what the published state of health description for a health professional (tsk_t.xsl) draws in Chrome.

The published page is drawn by its script, so strict-pages cannot tell when it changed, and it compares neither order nor
place. This records the whole page as lines, in the order a reader has them:

    # Diagnoosid                          a heading, with a # for its level
    [Diagnoos | Viide]                    a row of column headings
    Viide: 15.06.2018 / Epikriis          a cell under its heading, its lines parted by " / "; " (!)" where the page has a
                                          red border
    any other line, a cell as wide as its table among them

What the page hides until a click is shown. Left out: its controls, and its laboratory table, which lab-tsk-baseline.py
records. StrictTskTTest reads the strict page the same way (TskTPage). Chrome is run by page-text-baseline.py.

    X=$PWD/forge-ee-xsl/src/test/resources/org/helex/forge/cda/xsl
    ./gradlew :forge-ee-xsl:labViewPages --args="$X/strict-pages/cases $X/strict-tsk-t/cases $PWD/build/tsk-t-pages"
    python3 scripts/cda/tsk-t-baseline.py build/tsk-t-pages $X/strict-tsk-t/baseline
    python3 scripts/cda/lab-tsk-baseline.py build/tsk-t-pages/tsk-t $X/strict-tsk-t/lab-baseline

It also captures the references of this page in strict-pages/baseline, which hold no lines but pieces of text. Delete one
to capture it again.

    ./gradlew :forge-ee-xsl:strictPages
    python3 scripts/cda/tsk-t-baseline.py --text forge-ee-xsl/build/strict-pages $X/strict-pages/baseline
"""
import importlib.util
import json
import re
import shutil
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

spec = importlib.util.spec_from_file_location('page_text', Path(__file__).resolve().parent / 'page-text-baseline.py')
page_text = importlib.util.module_from_spec(spec)
spec.loader.exec_module(page_text)

# Only tsk_t.xsl has this block.
MARK = 'render-each="group in Diagnoses.groupList"'
DRAWN = 'whole-Page-Wrapper'
# A name inside another analysis is a span here and a div in tsk.xsl, which is what the capture looks for.
NAME = re.compile(r'<span class="(analyse-name-level-[23])">([^<]*)</span>')
# The page closes the table until a click.
OPEN = '<style>table.sub-data-block { display: table !important; }</style>'

# The page writes the commas of a list by CSS.
COMMAS = r'''document.querySelectorAll('ul.comma-list').forEach(function (ul) {
    var text = [].map.call(ul.children, function (li) { return li.textContent.trim(); }).join(', ');
    ul.replaceWith(document.createTextNode(text));
  });'''
# What the script copies its parts from; no reader sees it.
TEMPLATES = '[id^=Template-]'

LINES = r'''
function extract() {
  var wrapper = document.getElementById('WRAPPER');
  if (getComputedStyle(wrapper).display === 'none') return {text: 'not drawn', revealed: 'not drawn'};
  document.querySelectorAll(CONTROLS_LIST.concat(COPY_LIST, '.show-hidden-link', 'TEMPLATES', '.analyseList',
      'script', 'style', 'input', 'label').join(',')).forEach(function (el) { el.remove(); });
  document.querySelectorAll('a').forEach(function (el) {
    if (/^(Vaata|Peida) kirjeldust$/.test(el.textContent.trim())) el.remove();
  });
  COMMAS
  document.body.querySelectorAll('*').forEach(function (el) {
    el.style.setProperty('text-transform', 'none', 'important');
    if (getComputedStyle(el).display === 'none')
      el.style.setProperty('display', /^T[ABDHR]/.test(el.tagName) ? 'revert' : 'block', 'important');
  });
  var out = [], line = '';
  function clean(s) { return s.replace(/[\s\u00a0]+/g, ' ').replace(/\( /g, '(').trim(); }
  function flush(to) { if (clean(line)) to.push(clean(line)); line = ''; }
  function own(table, what) {
    return [].filter.call(table.querySelectorAll(what), function (el) { return el.closest('table') === table; });
  }
  // names: the headings of the table around it, which are those of a table within a cell that has none.
  function walk(el, to, names) {
    el.childNodes.forEach(function (n) {
      if (n.nodeType === 3) {
        if (/pre/.test(getComputedStyle(el).whiteSpace)) n.data.split('\n').forEach(function (part, i) {
          if (i) flush(to);
          line += part;
        });
        else line += n.data;
      }
      else if (n.nodeType !== 1) return;
      else if (n.tagName === 'BR' || n.tagName === 'HR') flush(to);
      else if (n.tagName === 'TABLE') { flush(to); rows(n, to, names || []); }
      else if (/^H\d$/.test(n.tagName)) {
        flush(to);
        if (clean(n.textContent)) to.push('#'.repeat(+n.tagName[1]) + ' ' + clean(n.textContent));
      }
      else if (/^inline/.test(getComputedStyle(n).display)) walk(n, to, names);
      else { flush(to); walk(n, to, names); flush(to); }
    });
  }
  function rows(table, to, names) {
    own(table, 'caption').forEach(function (c) { walk(c, to); flush(to); });
    var all = own(table, 'tr');
    function wide(tr) { return [].reduce.call(tr.children, function (n, c) { return n + c.colSpan; }, 0); }
    var width = Math.max.apply(null, all.map(wide));
    all.forEach(function (tr) {
      if (tr.children.length > 1 && tr.children[0].tagName === 'TH') {
        names = [].map.call(tr.children, function (th) { return clean(th.textContent); });
        while (!names[names.length - 1]) names.pop();
        to.push('[' + names.join(' | ') + ']');
        return;
      }
      var column = 0;
      [].forEach.call(tr.children, function (td) {
        var at = column;
        column += td.colSpan;
        // A table of single cells within a cell is a list; one with more continues the columns, or is one below a title.
        var titled = td.querySelector('h1, h2, h3, h4');
        if (titled || [].some.call(td.querySelectorAll('tr'), function (row) { return row.children.length > 1; })) {
          walk(td, to, titled ? [] : names.slice(at));
          flush(to);
          return;
        }
        var lines = [];
        walk(td, lines);
        flush(lines);
        if (!lines.length) return;
        var whole = at === 0 && td.colSpan >= width;
        to.push((!whole && names[at] ? names[at] + ': ' : '') + lines.join(' / ')
            + (td.classList.contains('red-left-border') || td.querySelector('.red-left-border') ? ' (!)' : ''));
      });
    });
  }
  walk(wrapper, out);
  flush(out);
  return {text: out.join('\n'), revealed: out.join('\n')};
}
</script>
'''.replace('WRAPPER', DRAWN).replace('TEMPLATES', TEMPLATES).replace('COMMAS', COMMAS)

START = 'function extract() {'
assert page_text.EXTRACT.count(START) == 1


def text(pages, target):
    """The reference of StrictPageTextTest, without the parts the script copies from and with the commas."""
    page_text.COPY.append(TEMPLATES)
    page_text.EXTRACT = page_text.EXTRACT.replace(START, START + '\n  ' + COMMAS)
    for version in ('8.0', '8.1', '8.2', '9.0'):
        sys.argv = [sys.argv[0], pages, target, version + '-tsk_t__']
        page_text.main()


def main():
    if len(sys.argv) == 4 and sys.argv[1] == '--text':
        text(sys.argv[2], sys.argv[3])
        return
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    page_text.EXTRACT = page_text.EXTRACT[:page_text.EXTRACT.index(START)] + LINES.lstrip()
    pages, target = Path(sys.argv[1]), Path(sys.argv[2])
    target.mkdir(parents=True, exist_ok=True)
    wanted = [p for p in sorted(pages.glob('*.html')) if MARK in p.read_text(encoding='utf-8')]
    if not wanted:
        raise SystemExit(f'{pages}: no page of tsk_t.xsl')
    for old in target.glob('*.json'):
        old.unlink()
    # For the capture of the laboratory table, which takes a directory and reads what is on screen.
    alone = pages / 'tsk-t'
    shutil.rmtree(alone, ignore_errors=True)
    alone.mkdir()
    chrome = page_text.version()
    with ThreadPoolExecutor(4) as pool:
        for page, (lines, _) in zip(wanted, pool.map(page_text.capture, wanted)):
            source = page.read_text(encoding='utf-8')
            source = NAME.sub(r'<div class="\1">\2</div>', source)
            (alone / page.name).write_text(source.replace('</head>', OPEN + '</head>', 1), encoding='utf-8')
            (target / (page.stem + '.json')).write_text(
                json.dumps({'chrome': chrome, 'lines': lines}, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
            print(f'{page.stem}: {len(lines)} line(s)')


if __name__ == '__main__':
    main()
