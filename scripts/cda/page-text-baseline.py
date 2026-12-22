#!/usr/bin/env python3
"""Capture the text a reader sees on a published page, as the reference for the strict page.

The strict catalogue says which parts of a page are dropped, so a comparison that applies the catalogue to the page
cannot see a part that should have been kept. This opens each published page (rendered by forge-ee with its scripts
kept) in headless Chrome, lets its scripts run, hides the print and navigation controls named in CONTROLS below, and
records the text on screen, one piece per line and table cell, and beside it the text the page hides until a click or
in print. StrictPageTextTest finds every piece of both in the strict page, or a line in strict-pages/*.tsv that says why it is not there.

    python3 scripts/cda/page-text-baseline.py PAGES_DIR OUT_DIR [NAME_PREFIX]

PAGES_DIR holds the pages (*.html, with *.sha256) from `./gradlew :forge-ee-xsl:strictPages`; OUT_DIR receives one
JSON per page. A baseline captured from the same page is kept as it is; delete it to capture it again. NAME_PREFIX
limits the run to one family's pages. Chrome runs with no network access and a throwaway profile.
"""
import html
import json
import os
import re
import subprocess
import sys
import tempfile
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

CHROME = os.environ.get('CHROME', '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome')

# Named here by what they are on the page, not by the catalogue's DROP sites, so that a wrong DROP still shows.
CONTROLS = ['#side-bar', '#side_bar', '#menu-list-container', '#print-select', '#print_select', '#floating-scrollbar']
# The page's own copy of the document, which its lab script reads and no reader ever sees.
COPY = ['#xml']

EXTRACT = r'''
<script>
window.addEventListener('load', function () { setTimeout(report, 1000); });
function report() {
  var out;
  try { out = extract(); } catch (e) { out = {error: String(e && e.stack || e)}; }
  var pre = document.createElement('pre');
  pre.id = 'forge-page-text';
  pre.textContent = JSON.stringify(out);
  document.body.appendChild(pre);
}
function extract() {
  var controls = CONTROLS_LIST;
  document.querySelectorAll(controls.join(',')).forEach(function (el) {
    el.style.setProperty('display', 'none', 'important');
  });
  // The page's CSS writes names in capitals; the letters are what is compared, not their case on screen.
  document.body.querySelectorAll('*').forEach(function (el) {
    el.style.setProperty('text-transform', 'none', 'important');
  });
  var seen = document.body.innerText;
  // What a click or the print view would add: every element the page hides, shown. An element shown as a block may
  // split a line in two, never join two.
  document.querySelectorAll(COPY_LIST.join(',')).forEach(function (el) { el.remove(); });
  var again = true;
  while (again) {
    again = false;
    document.body.querySelectorAll('*').forEach(function (el) {
      if (el.closest('script,style,template,noscript,' + controls.join(','))) return;
      if (getComputedStyle(el).display !== 'none') return;
      el.style.setProperty('display', /^T[DHR]$/.test(el.tagName) ? 'revert' : 'block', 'important');
      if (getComputedStyle(el).display !== 'none') again = true;
    });
  }
  return {text: seen, revealed: document.body.innerText};
}
</script>
'''


def version():
    out = subprocess.run([CHROME, '--version'], capture_output=True, text=True, timeout=60)
    return out.stdout.strip()


def script():
    return EXTRACT.replace('CONTROLS_LIST', json.dumps(CONTROLS)).replace('COPY_LIST', json.dumps(COPY))


def split(text):
    """innerText separates cells with a tab and lines with a newline; a no-break space reads as a space."""
    pieces = [' '.join(p.split()) for p in re.split(r'[\t\n]', text)]
    return [p for p in pieces if p]


def capture(page):
    """One page in a Chrome of its own, with a throwaway profile."""
    with tempfile.TemporaryDirectory() as tmp:
        return read(page, Path(tmp))


def read(page, work):
    source = page.read_text(encoding='utf-8')
    i = source.rfind('</body>')
    if i < 0:
        raise SystemExit(f'{page}: no </body>')
    staged = work / page.name
    staged.write_text(source[:i] + script() + source[i:],
                      encoding='utf-8')
    out = subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--no-first-run', '--no-default-browser-check',
                          '--disable-background-networking', '--disable-extensions', '--disable-sync',
                          '--proxy-server=127.0.0.1:9', '--proxy-bypass-list=<-loopback>',
                          f'--user-data-dir={work / "profile"}', '--virtual-time-budget=10000',
                          '--dump-dom', staged.as_uri()],
                         capture_output=True, text=True, timeout=120)
    m = re.search(r'<pre id="forge-page-text">(.*?)</pre>', out.stdout, re.S)
    if not m:
        raise SystemExit(f'{page}: the capture did not run')
    result = json.loads(html.unescape(m.group(1)))
    if 'error' in result:
        raise SystemExit(f'{page}: {result["error"]}')
    pieces = split(result['text'])
    # The hidden pieces, in page order: those of the revealed page beyond the ones already on screen.
    seen = Counter(pieces)
    hidden = []
    for piece in split(result['revealed']):
        if seen[piece]:
            seen[piece] -= 1
        else:
            hidden.append(piece)
    if not pieces:
        raise SystemExit(f'{page}: the page shows no text')
    return pieces, hidden


def main():
    if len(sys.argv) not in (3, 4):
        raise SystemExit(__doc__)
    pages, target = Path(sys.argv[1]), Path(sys.argv[2])
    prefix = sys.argv[3] if len(sys.argv) == 4 else ''
    target.mkdir(parents=True, exist_ok=True)
    chrome = version()
    wanted = {}
    for page in sorted(pages.glob(prefix + '*.html')):
        digest = page.with_suffix('.sha256').read_text(encoding='utf-8').strip()
        out = target / (page.name[:-len('.html')] + '.json')
        if not out.exists() or json.loads(out.read_text(encoding='utf-8')).get('pageTextSha256') != digest:
            wanted[page] = (out, digest)
    with ThreadPoolExecutor(3) as pool:
        for (out, digest), (pieces, hidden) in zip(wanted.values(), pool.map(capture, wanted)):
            out.write_text(json.dumps({'chrome': chrome, 'pageTextSha256': digest, 'text': pieces, 'hidden': hidden},
                                      ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
            print(f'{out.name}: {len(pieces)} piece(s), {len(hidden)} hidden')


if __name__ == '__main__':
    main()
