#!/usr/bin/env python3
"""Builds the pinned strict-rendering catalogue from the reviewed per-entry classification sources.

    scripts/cda/build-strict-catalogue.py          # write the catalogue
    scripts/cda/build-strict-catalogue.py --check  # fail when the committed catalogue is stale or a source is wrong

Sources: forge-ee-xsl/strict-policy/catalogue/*.tsv, one per entry. Tab-separated, '#' comments:

    entry    ENTRY  STATUS  NOTE
    hide     class|id  TOKEN        a class or id the entry's screen CSS hides
    preline  class  TOKEN           a class the entry's screen CSS gives white-space: pre-line
    flag     class  TOKEN           a class by which alone the page marks an abnormal finding; shown as ' (!)'
    module   PATH  NOTE             a forge-owned stylesheet under strict/ compiled over the entry: the renderer
                                    imports the entry and includes the module, so the module's templates win
    site     FILE  LINE  TAG  ACTION  REASON  [STYLE  [EXPLANATION]]
    heading  FILE  LINE  TEXT       a heading put before the table a KEEP site keeps
    note     FILE  LINE  TEXT  [LINE...]  a note put before the table a KEEP site keeps, when one of the td kept at
                                    these lines (without any, a td of the table) has a value

A site names the stylesheet element of that local name that starts on that line of that file. The builder resolves
it to the namespace-aware element path the renderer instruments, so a reviewer reads a line number and the renderer
pins a path. Every element of the entry's compile-time closure that can hide or carry non-text content (a control,
an image, a script or style, a hidden class or id, an inline hiding style or popover, a dynamic element, a dynamic
class/style/id/dir attribute, or a style/dir/hidden/popover an attribute value template builds) must be classified or
lie inside a DROP or UNSUPPORTED site; a missing, duplicate, ambiguous or nested classification fails the build. So
does a literal style that HTML policy rule 8's allowlist refuses, outside a DROP or UNSUPPORTED site, unless its KEEP
site names that style. STYLE is the site's style attribute exactly as the stylesheet writes it, a computed value as its
template; one that differs fails the build. It must be a style a reviewer may accept at a place (PLACE_STYLES), and a
colour, a fixed height, a text size or a float needs an EXPLANATION: why nothing the reader needs is lost. Resource digests
come from the candidate dependency closure and are re-checked against the vendored bytes. A module is pinned by the
digest of its own bytes and checked like the closure: whatever it can emit must be classified too.

A stylesheet that reads a file while the page is drawn is accepted when each file is published for that version, and
pinned like the stylesheets, or when a module stands in place of every template that reads an unpublished one. The words
such a module writes are ours; a file from another version never fills the place.

A heading is one of HEADINGS, which the product owner decided, and must be a text of the same stylesheet. A note is one of
NOTES, decided likewise; no stylesheet writes it.

'follows FILE LINE LINE...' names a kept cell every row has, and the cells of the column before it. A row that has none
of them gets an empty cell there, so its later values stay under their own headings (HTML-POLICY.md rule 15). 'own-row FILE LINE' names a kept tr: a rowspan of 0 on its cells is
one row (rule 16). 'attribute-result FILE LINE' names a kept td that writes results alone: one without a text stands there too,
read from its attributes (rule 21).

A SINGLE, APART or REFERENCE site names an instruction that would write two values as one or mix two (rule 22), a
COMPARED site the reference an older lab table compares a result with (rule 24), a SPACE site an instruction that writes a
unit directly after its number (rule 25), a DATED
site the variable such a table takes its analyses or its times from (rule 26), a NARRATIVE site the variable
with the section whose table is that of the narrative (rule 21), a UNITS site the instruction that writes a
result or the unit of a reference in a table that marks by comparing (rule 28).

The catalogue also lists, per entry, the ids its page acts on ('select ENTRY id TOKEN') and the literal starts of
ids a template or script builds ('select ENTRY id-prefix TOKEN'): every #id its CSS selects, every #id or
getElementById its scripts name, and every id its own markup writes. A document carrying one fails the render.
"""
import functools
import hashlib
import importlib.util
import json
import posixpath
import re
import sys
import xml.parsers.expat
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
XSL_ROOT = REPO / 'forge-ee-xsl/src/main/resources/org/helex/forge/cda/xsl'
SOURCES = REPO / 'forge-ee-xsl/strict-policy/catalogue'
CLOSURE = REPO / 'forge-ee-xsl/strict-policy/dependency-closure.json'
OUTPUT = XSL_ROOT / 'strict/catalogue.tsv'
XSL = 'http://www.w3.org/1999/XSL/Transform'
ACTIONS = {'DROP', 'KEEP', 'CONTROL', 'IMAGE', 'UNSUPPORTED', 'ALWAYS', 'NAME', 'ADEQUACY', 'SINGLE', 'APART', 'REFERENCE',
           'COMPARED', 'SPACE', 'DATED', 'NARRATIVE', 'UNITS'}
# Those that mark no element of the page but add to it (StrictCatalogue.Action.addsToThePage).
ON_A_CONDITION = {'ALWAYS', 'NAME'}
# The actions that mark no element, with the instructions each may name (rules 22 to 28, StrictCatalogue.Action.guarded).
GUARDS = {'SINGLE': {'for-each', 'value-of', 'param'}, 'APART': {'for-each'}, 'REFERENCE': {'variable', 'param'},
          'COMPARED': {'variable'}, 'SPACE': {'for-each', 'value-of'},
          'DATED': {'variable'}, 'NARRATIVE': {'variable'}, 'UNITS': {'call-template', 'value-of'}}
GUARDED = set().union(*GUARDS.values())
CONTAINERS = {'DROP', 'UNSUPPORTED'}
# The reconstructor's element sets (StrictHtmlReconstructor.java, HTML-POLICY.md rule 1), which StrictRuleSyncTest
# holds equal to these: every element the renderer rejects or drops when unmarked needs a classification here first.
UNSAFE = {'input', 'select', 'textarea', 'button', 'img', 'image', 'portal', 'details', 'dialog', 'video', 'audio',
          'canvas', 'map', 'area', 'picture', 'source', 'track', 'plaintext', 'xmp', 'listing', 'option', 'optgroup',
          'datalist', 'meter', 'progress', 'output', 'marquee', 'slot'}
CONTAINER_TAGS = {'script', 'style', 'template', 'noscript', 'iframe', 'frameset', 'object', 'applet', 'svg', 'math',
                  'title', 'noembed', 'noframes'}
VOID_DROPPED = {'meta', 'link', 'base', 'param', 'embed', 'frame'}
# Reviewed here as well, though the reconstructor unwraps them: a form or a label can carry a control's answer.
REVIEWED_TOO = {'form', 'label'}
RISKY = UNSAFE | CONTAINER_TAGS | VOID_DROPPED | REVIEWED_TOO
# The rest of rule 1: elements kept, rebuilt as a div, or unwrapped. Any other element the stylesheet writes fails the
# render (a browser may draw it without its content), so the builder refuses it; the shell is the stylesheet's own.
ALLOWED = {'p', 'div', 'span', 'br', 'hr', 'b', 'strong', 'i', 'em', 'u', 's', 'sub', 'sup', 'small', 'h1', 'h2',
           'h3', 'h4', 'h5', 'h6', 'ul', 'ol', 'li', 'dl', 'dt', 'dd', 'table', 'caption', 'thead', 'tbody',
           'tfoot', 'tr', 'th', 'td', 'pre', 'code', 'blockquote', 'bdo', 'bdi', 'q', 'ruby', 'rt', 'rp', 'wbr'}
BLOCKS = {'address', 'article', 'aside', 'center', 'dir', 'fieldset', 'figcaption', 'figure', 'footer', 'form',
          'header', 'hgroup', 'legend', 'main', 'menu', 'nav', 'search', 'section', 'summary'}
UNWRAPPED = {'a', 'abbr', 'acronym', 'cite', 'dfn', 'kbd', 'samp', 'var', 'tt', 'big', 'mark', 'time', 'data',
             'ins', 'del', 'strike', 'font', 'label', 'nobr', 'rb', 'rtc', 'col', 'colgroup', 'text',
             'content', 'paragraph', 'list', 'item', 'footnote', 'footnoteref', 'linkhtml', 'rendermultimedia'}
KNOWN = ALLOWED | BLOCKS | UNWRAPPED | RISKY | {'html', 'head', 'body'}
# The reconstructor's inline-style rule (HTML-POLICY.md rule 8): the style without white space or control characters
# (Java's [\s\p{Cc}]), case folded, hides with one of these declarations, or holds a CSS escape or comment, which this
# reading cannot follow and so counts as hiding.
STYLE_SPACE = re.compile('[ \t\n\x0b\f\r\x00-\x1f\x7f-\x9f]')
HIDING_STYLES = ('display:none', 'visibility:hidden', 'visibility:collapse', 'content-visibility:hidden')
UNREADABLE_STYLES = ('\\', '/*')
DYNAMIC_ATTRIBUTES = {'style', 'class', 'hidden', 'popover', 'dir', 'id', 'type', 'checked', 'src'}
# Attributes whose value, built by an attribute value template, can carry document text into what the reader sees.
# A template-built class or id is not flagged: the pilots build them from counters (read 2026-12-16), and ids are
# bounded by their literal prefix in the select lines.
TEMPLATE_ATTRIBUTES = ('style', 'dir', 'hidden', 'popover')
# The reconstructor's inline-style allowlist (HTML-POLICY.md rule 8, StrictHtmlReconstructor.NEUTRAL_STYLES): a
# declaration that changes nothing a reader reads. Every other declaration fails the render, except display:block,
# which is carried. A literal style the strict page can reach must pass it, or the entry fails every such render.
NEUTRAL_STYLES = {'text-align:left', 'word-wrap:break-word', 'border:0px', 'line-height:1.6', 'padding:8px',
                  'min-width:220px', 'max-width:300px', 'padding-top:0px', 'color:brown', 'font-size:12px', 'line-height:17px'}
CARRIED_STYLES = {'display:block'}
STYLE_FORBIDDEN = ('{', '}', '(', ')', '[', ']', '"', "'", '\\', '!', '@', '<', '/*')
HTML_SPACE = ' \t\n\f\r'
# What a reviewer may accept at one place (HTML-POLICY.md rule 8, StrictPlaceStyle.java, which StrictRuleSyncTest holds
# equal to these): per property the values, matched whole; which of them need an explanation; what a template may compute.
PLACE_STYLES = {
    'width': r'[1-9][0-9]{1,3}px|[1-9][0-9]{0,2}(?:\.[0-9]+)?%',
    'min-width': r'[1-9][0-9]{1,3}px',
    'max-width': r'[1-9][0-9]{2,3}px',
    'height': r'[1-9][0-9]{1,3}px(?: ?!important)?',
    'min-height': r'[1-9][0-9]{1,3}px',
    'padding': r'0|[0-9]{1,2}px',
    'padding-top': r'0|[0-9]{1,2}px',
    'padding-right': r'0|[0-9]{1,2}px',
    'padding-bottom': r'0|[0-9]{1,2}px',
    'margin-top': r'0|[0-9]{1,2}px',
    'margin-left': r'0|[0-9]{1,2}px',
    'border-top': r'1px solid #000',
    'border-bottom': r'1px solid #000',
    'border-left': r'1px solid #000',
    'vertical-align': r'top|middle',
    'word-break': r'break-all',
    'display': r'inline-block|inline-table',
    'float': r'right',
    'font-size': r'[89]px|[1-9][0-9]px',
    'color': r'red',
    'background-color': r'#ebf1de|#f3f3f3',
}
PLACE_EXPLAINED = {'color', 'background-color', 'height', 'font-size', 'float'}
PLACE_COMPUTED = {'width', 'min-width', 'max-width'}
PLACE_EXPRESSION = r'\{[\w\s$*+.()-]+\}'
PLACE_IGNORED = r"(?:width='[0-9]+%')?"
# A name may use letters outside ASCII, as 'part-Töövõimetuslehed' does; one that starts with such a letter counts too.
IDENT = r'-?[^\W\d][\w-]*'
# HTML and CSS fold ASCII letters only; str.lower() would also turn U+212A KELVIN SIGN into 'k' (as Java's does), so
# 'display:bloc\u212a' would read as display:block, which a browser ignores. StrictHtmlReconstructor.asciiLower.
ASCII_LOWER = str.maketrans('ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'abcdefghijklmnopqrstuvwxyz')


def ascii_lower(value):
    return value.translate(ASCII_LOWER)


def style_passes(value):
    """Whether the reconstructor's allowlist accepts an inline style (StrictHtmlReconstructor.blockStyle)."""
    lowered = ascii_lower(value)
    if any(c in lowered for c in STYLE_FORBIDDEN):
        return False
    for piece in lowered.split(';'):
        piece = piece.strip(HTML_SPACE)
        if ':' not in piece:
            continue
        name, val = piece.split(':', 1)
        declaration = name.strip(HTML_SPACE) + ':' + val.strip(HTML_SPACE)
        if declaration not in NEUTRAL_STYLES | CARRIED_STYLES:
            return False
    return True


# The headings the product owner decided (HTML-POLICY.md rule 13, StrictCatalogue.HEADINGS).
HEADINGS = {'Täiendvaade'}
# The conditions an ALWAYS or NAME site may name (rules 17 and 18, StrictInstrumenter.VERSION).
REFERRAL_TYPE = "(urn:code/@code ='63.5') or (urn:code/@code ='63.6') or (urn:code/@code ='63.7')"
VERSION = re.compile(r'number\(\$documentVersion\) < [1-9]|' + re.escape(REFERRAL_TYPE))
VERSION_EITHER = re.compile(r'number\(\$documentVersion\) (<|>=) [1-9]')
# The notes the product owner decided (rule 14, StrictCatalogue.NOTES).
NOTES = {'Selles dokumendi versioonis ei ole normist kõrvalekalduvad analüüside tulemused esile tõstetud.'}


def place_style_problem(style, explained):
    """Why a reviewer may not accept this style at a place, or None (StrictPlaceStyle.acceptable)."""
    for piece in style.split(';'):
        if '{' in piece and ascii_lower(piece.split(':', 1)[0]).strip(HTML_SPACE) not in PLACE_COMPUTED:
            return f'{piece.strip()!r} is computed; only a width may be'
    seen = set()
    for raw in ascii_lower(re.sub(PLACE_EXPRESSION, '50', style)).split(';'):
        piece = raw.strip(HTML_SPACE)
        if ':' not in piece:
            if not re.fullmatch(PLACE_IGNORED, piece):
                return f'{piece!r} cannot be read'
            continue
        name, value = (part.strip(HTML_SPACE) for part in piece.split(':', 1))
        if name in PLACE_EXPLAINED and not explained:
            return f'{name} needs an explanation'
        seen.add(name)
        if not re.fullmatch(PLACE_STYLES.get(name, '(?!)'), value) and f'{name}:{value}' not in NEUTRAL_STYLES:
            return f'{name}:{value} cannot be accepted at a place'
    if {'color', 'background-color'} <= seen:
        return 'a text colour together with a background can make the text unreadable'
    return None


# Rules of the screen CSS that hide something but name no single class or id. Neither the page nor strict can tell from an
# element alone that one applies, so each was read and is listed with what strict does instead.
CELLS = 'a column or line of the lab table, which strict keeps or its lab module draws'
OTHER_HIDING = {
    '#analysis-table td hr:last-child': CELLS,
    '#analysis-table td:nth-child(4)': CELLS,
    '#analysis-table th:nth-child(4)': CELLS,
    '#analysis_table td:nth-child(4)': CELLS,
    '#analysis_table th:nth-child(4)': CELLS,
    '#analysis-table thead tr td': CELLS,
    'input[type="checkbox"]': 'a control: every input needs a site of its own',
    'input[type = "checkbox"]': 'a control: every input needs a site of its own',
}
KEEPS_LINES = {'pre', 'pre-line', 'pre-wrap', 'break-spaces'}
# Properties that draw something in an element without text.
DRAWS_BOX = re.compile(r'border|background|box-shadow|outline')


# CSS that a page loads from an address, and the published copy of it, which must be this file. It is read like a style element.
STYLES_1_0 = 'afa0f33dc49ea49c61c561f74ae0c4330252474f90f8d6c2eabab46551affb08'
LINKED_CSS = {
    'http://pub.e-tervis.ee/standards/CSS/0.9/styles.css': ('1.0/CSS/0.9/styles.css', STYLES_1_0),
    'http://pub.e-tervis.ee/standards/CSS/1.0/styles.css': ('1.0/CSS/1.0/styles.css', STYLES_1_0),
}


@functools.lru_cache(None)
def module_bytes(name):
    """The bytes of a stylesheet, or None. The pictures of the teeth are not in the repository: the build makes that
    module from the published stylesheets, and so does this."""
    if name == 'strict/teeth.xsl':
        spec = importlib.util.spec_from_file_location('teeth', Path(__file__).with_name('make-teeth.py'))
        teeth = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(teeth)
        return teeth.module(teeth.read()).encode('utf-8')
    path = XSL_ROOT / name
    return path.read_bytes() if path.is_file() else None


def linked_css(place, address):
    if address not in LINKED_CSS:
        raise ValueError(f'{place}: the page loads CSS that is not published with it')
    file, digest = LINKED_CSS[address]
    css = (XSL_ROOT / file).read_bytes()
    if hashlib.sha256(css).hexdigest() != digest:
        raise ValueError(f'{file}: not the CSS that was read')
    return css.decode('utf-8')


def screen_rules(trees):
    """The (selector, {property: value}) rules of the CSS an entry's page has on screen, one per selector of a list."""
    named = {}
    for tree in trees.values():
        for e in walk(tree):
            if e.is_xsl and e.local == 'template' and 'name' in e.attrs:
                named.setdefault(e.attrs['name'], []).append(e)

    def text(element, seen):
        parts = [element.text]
        for child in element.children:
            parts.append(text(child, seen))
            called = child.attrs.get('name') if child.is_xsl and child.local == 'call-template' else None
            if called in named and called not in seen:
                parts += [text(e, seen | {called}) for e in named[called]]
        return '\n'.join(parts)

    rules = []
    for file, tree in trees.items():
        for e in walk(tree):
            if e.is_xsl:
                continue
            attrs = {ascii_lower(k): ascii_lower(v).strip(HTML_SPACE) for k, v in e.attrs.items()}
            if attrs.get('media') == 'print':
                continue
            if ascii_lower(e.local) == 'link' and 'stylesheet' in attrs.get('rel', ''):
                css = linked_css(f'{file}:{e.line}', e.attrs.get('href'))
            elif ascii_lower(e.local) == 'style':
                css = text(e, frozenset())
            else:
                continue
            css = re.sub(r'/\*.*?\*/', ' ', css, flags=re.S)
            if css.count('{') != css.count('}'):
                raise ValueError(f'{file}:{e.line}: the braces of this CSS do not match, so it cannot be read')
            around = []
            for before, brace in re.findall(r'([^{}]*)([{}])', css):
                if brace == '{':
                    around.append(' '.join(before.split()))
                    continue
                selectors = around.pop()
                if selectors.startswith('@') or '@media print' in around:
                    continue
                declared = {}
                for piece in ascii_lower(before).split(';'):
                    name, _, value = piece.partition(':')
                    declared[name.strip()] = value.replace('!important', '').strip()
                rules += [(selector.strip(), declared) for selector in selectors.split(',')]
    return rules


def hides(declared):
    return (declared.get('display') == 'none' or declared.get('visibility') in ('hidden', 'collapse')
            or declared.get('content-visibility') == 'hidden'
            or re.fullmatch(r'0*\.?0*%?', declared.get('opacity', '1')) is not None)


def css_problems(rules, hide_lines, preline_lines, flag_lines):
    """Where the hide, preline and flag lines of an entry differ from its screen CSS."""
    hidden, lines = set(), set()
    for selector, declared in rules:
        simple = re.fullmatch('([.#])(' + IDENT + ')', selector)
        if hides(declared):
            if simple:
                hidden.add(('class' if simple.group(1) == '.' else 'id', simple.group(2)))
            elif selector not in OTHER_HIDING:
                yield f'its screen CSS hides {selector!r}, which no hide line can name; read it and list it in OTHER_HIDING'
        if declared.get('white-space') in KEEPS_LINES:
            if simple and simple.group(1) == '.':
                lines.add(simple.group(2))
            else:
                yield f'its screen CSS keeps the line breaks of {selector!r}, which no preline line can name'
    for kind, token in sorted(hidden - set(hide_lines)):
        yield f'its screen CSS hides the {kind} {token!r}, which has no hide line'
    for kind, token in sorted(set(hide_lines) - hidden):
        yield f'the {kind} {token!r} has a hide line, but the screen CSS does not hide it'
    for token in sorted(lines - set(preline_lines)):
        yield f'its screen CSS keeps the line breaks of the class {token!r}, which has no preline line'
    for token in sorted(set(preline_lines) - lines):
        yield f'the class {token!r} has a preline line, but the screen CSS does not keep its line breaks'
    for token in flag_lines:
        if not any(selector == '.' + written_once(token) for selector, _ in rules):
            yield f'the class {token!r} has a flag line, but the screen CSS has no rule for it'


def written_once(token):
    """The class itself, for one a stylesheet writes twice without a space when two of its checks are true (rule 12)."""
    half = token[:len(token) // 2]
    return half if token == half * 2 else token


def flag_kind(rules, token):
    """'box' if the class shows on an element without text, as a border does; 'text' if it only colours the text."""
    return 'box' if any(selector == '.' + written_once(token) and any(DRAWS_BOX.match(name) for name in declared)
                        for selector, declared in rules) else 'text'


def names_after(mark, text):
    """The names that follow a mark in CSS or a script. One cut short by a character this reading does not know (a
    combining mark, a joiner) would be another name, so it is refused."""
    for m in re.finditer(mark + '(' + IDENT + ')?', text):
        after = text[m.end():m.end() + 1]
        if after and not after.isascii():
            raise ValueError(f'the name at {text[m.start():m.end() + 1]!r} holds U+{ord(after):04X}, which cannot be read')
        if m.group(1):
            yield m


def selected_ids(files):
    """Ids the entry's page acts on: selected by its CSS or named by its scripts, or written by its own markup
    (exact), and the literal start of an id a template or script builds (prefix). A document id among them fails the
    render, since the page's CSS or script would act on the document's element."""
    exact, prefixes = set(), set()
    for f in files:
        text = module_bytes(f).decode('utf-8')
        css = text if '/css/' in f else ''.join(re.findall(r'<style[^>]*>(.*?)</style>', text, re.S))
        css = re.sub(r'/\*.*?\*/', '', css, flags=re.S)
        css = re.sub(r'\{[^{}]*\}', ' ', css)
        exact |= {m.group(1) for m in names_after('#', css)}
        # A script resource, and any script a stylesheet writes inline.
        script = text if '/js/' in f else ''.join(re.findall(r'<script[^>]*>(.*?)</script>', text, re.S))
        if script:
            for quoted in re.findall(r'"([^"\n]*)"|\'([^\'\n]*)\'', script):
                s = quoted[0] or quoted[1]
                for m in names_after('#', s):
                    token = m.group(1)
                    (prefixes if s.endswith(token) and token[-1] in '-_' else exact).add(token)
            exact |= {m.group(1) for m in names_after(r'getElementById\(\s*["\']', script)}
        if f.endswith('.xsl'):
            for e in walk(parse(text.encode('utf-8'))):
                value = None if e.is_xsl else e.attrs.get('id')
                if value is None:
                    continue
                if '{' in value:
                    if value.split('{', 1)[0]:
                        prefixes.add(value.split('{', 1)[0])
                    else:
                        passed = passed_literals(e, value, files)
                        if not passed:
                            raise ValueError(f'{f}:{e.line}: an id built wholly by a template cannot be bounded')
                        exact |= passed
                else:
                    exact.add(value)
    return exact, prefixes


def in_pathology(element):
    """Whether the element stands in the template that draws the pathology table (StrictInstrumenter.inPathology)."""
    while element is not None and not (element.is_xsl and element.local == 'template'):
        element = element.parent
    return element is not None and element.attrs.get('name') == 'PatoloogiaUuringud'


def writes_only_cells(instruction):
    """Whether all it can write is headings and cells (StrictInstrumenter.writesOnlyCells)."""
    return not instruction.text.strip() and all(
        (e.local == 'variable' or e.local in ('if', 'choose', 'when', 'otherwise', 'for-each') and writes_only_cells(e))
        if e.is_xsl else e.local in ('th', 'td') for e in instruction.children)


def writes_only_results(cell):
    """Whether it writes the text of urn:value elements and nothing else (StrictInstrumenter.addAttributeResults)."""
    return bool(cell.children) and not cell.text.strip() and all(
        e.is_xsl and e.local == 'value-of' and e.attrs.get('select', '').endswith('/urn:value') for e in cell.children)


def passed_literals(element, value, files):
    """The ids an id="{$name}" can be, when $name is a parameter without a default of the named template around it and
    every call of that template in the closure passes literal text; an empty set otherwise."""
    reference = re.fullmatch(r'\{\$([\w.-]+)\}', value)
    template = element
    while template is not None and not (template.is_xsl and template.local == 'template'):
        template = template.parent
    if not reference or template is None or 'name' not in template.attrs or 'match' in template.attrs:
        return set()
    declared = [c for c in walk(template) if c.is_xsl and c.local in ('param', 'variable')
                and c.attrs.get('name') == reference.group(1)]
    # A second one of the name would hide the parameter.
    if len(declared) != 1 or declared[0].local != 'param' or declared[0].parent is not template \
            or 'select' in declared[0].attrs or declared[0].children or declared[0].text.strip():
        return set()
    found = set()
    for f in files:
        if not f.endswith('.xsl'):
            continue
        for call in walk(parse(module_bytes(f))):
            if not (call.is_xsl and call.local == 'call-template' and call.attrs.get('name') == template.attrs['name']):
                continue
            given = [c for c in call.children if c.is_xsl and c.local == 'with-param'
                     and c.attrs.get('name') == reference.group(1)]
            if len(given) != 1 or given[0].children or 'select' in given[0].attrs \
                    or not re.fullmatch(IDENT, given[0].text.strip()):
                return set()
            found.add(given[0].text.strip())
    return found


class Element:
    def __init__(self, clark, attrs, line, parent):
        self.clark, self.attrs, self.line, self.parent = clark, attrs, line, parent
        self.children = []
        self.text = ''
        self.path = None

    @property
    def local(self):
        return self.clark.rsplit('}', 1)[-1]

    @property
    def is_xsl(self):
        return self.clark.startswith('{' + XSL + '}')


def parse(data):
    """Elements with Clark names, attributes, start lines and the renderer's path: /Clark[n] per same-name sibling."""
    parser = xml.parsers.expat.ParserCreate(namespace_separator='}')
    root = []
    stack = []

    def start(name, attrs):
        clark = '{' + name if '}' in name else name
        parent = stack[-1] if stack else None
        element = Element(clark, attrs, parser.CurrentLineNumber, parent)
        if parent is None:
            element.path = '/' + clark + '[1]'
            root.append(element)
        else:
            n = sum(1 for c in parent.children if c.clark == clark) + 1
            element.path = parent.path + '/' + clark + '[' + str(n) + ']'
            parent.children.append(element)
        stack.append(element)

    parser.StartElementHandler = start
    def characters(data):
        stack[-1].text += data

    parser.CharacterDataHandler = characters
    parser.EndElementHandler = lambda name: stack.pop()
    parser.Parse(data, True)
    return root[0]


def walk(element):
    yield element
    for child in element.children:
        yield from walk(child)


def in_head(element):
    """Inside a literal head element: a title there is the page title, which the reconstructor keeps as text."""
    parent = element.parent
    while parent is not None:
        if not parent.is_xsl and ascii_lower(parent.local) == 'head':
            return True
        parent = parent.parent
    return False


def must_record(element, hidden_classes, hidden_ids):
    """Why an element of the stylesheet needs a classification, or None."""
    if element.is_xsl:
        if element.local == 'element':
            return 'dynamic element'
        if element.local == 'attribute' and ascii_lower(element.attrs.get('name', '')) in DYNAMIC_ATTRIBUTES:
            return 'dynamic ' + ascii_lower(element.attrs['name']) + ' attribute'
        return None
    reasons = []
    tag = ascii_lower(element.local)
    if tag in RISKY and not (tag == 'title' and in_head(element)):
        reasons.append('tag')
    elif tag not in KNOWN and '}' not in element.clark:
        # Only a literal in no namespace is written to the page; the lab module's own data elements (fl:row) are
        # read inside the transform, and one that reached the page would fail the render.
        reasons.append('unlisted tag')
    classes = set(element.attrs.get('class', '').split())
    if classes & hidden_classes:
        reasons.append('hidden class')
    if element.attrs.get('id') in hidden_ids:
        reasons.append('hidden id')
    style = ascii_lower(STYLE_SPACE.sub('', element.attrs.get('style', '')))
    if any(s in style for s in HIDING_STYLES + UNREADABLE_STYLES):
        reasons.append('hidden style')
    if 'hidden' in element.attrs or 'popover' in element.attrs:
        reasons.append('hidden attribute')
    for name in TEMPLATE_ATTRIBUTES:
        if '{' in element.attrs.get(name, '').replace('{{', ''):
            reasons.append('template-built ' + name)
    return ', '.join(reasons) or None


def copies_document_id(attribute):
    """An xsl:attribute that does nothing but copy the id of the document's element."""
    return attribute.attrs == {'name': 'id'} and not attribute.text.strip() and [
        (c.clark, c.attrs, c.text.strip(), c.children) for c in attribute.children] in (
        [('{' + XSL + '}value-of', {'select': select}, '', [])] for select in ('@id', '@ID'))


def literal_parent(element):
    """The element the stylesheet writes this one into, past the instructions between them."""
    parent = element.parent
    while parent is not None and parent.is_xsl:
        parent = parent.parent
    return parent


def load_source(path, errors):
    entry = None
    hides, prelines, flags, modules, sites, headings, follows, own_rows, attributed = [], [], [], [], [], [], [], [], []
    for number, line in enumerate(path.read_text(encoding='utf-8').split('\n'), 1):
        if not line or line.startswith('#'):
            continue
        f = line.split('\t')
        where = f'{path.name}:{number}'
        if f[0] == 'entry' and len(f) == 4 and entry is None:
            entry = (f[1], f[2], f[3])
        elif f[0] == 'hide' and len(f) == 3 and f[1] in ('class', 'id'):
            hides.append((f[1], f[2]))
        elif f[0] == 'preline' and len(f) == 3 and f[1] == 'class':
            prelines.append(f[2])
        elif f[0] == 'flag' and len(f) == 3 and f[1] == 'class':
            flags.append(f[2])
        elif f[0] == 'module' and len(f) == 3 and f[1].startswith('strict/') and f[1].endswith('.xsl') \
                and '..' not in f[1] and f[2].strip():
            modules.append(f[1])
        elif f[0] == 'site' and 6 <= len(f) <= 8 and f[2].isdigit() and f[4] in ACTIONS \
                and all(value.strip() for value in f[5:]):
            sites.append((f[1], int(f[2]), f[3], f[4], tuple(f[5:]), where))
        elif f[0] in ('heading', 'note') and f[2:3] and f[2].isdigit() and (
                len(f) == 4 or f[0] == 'note' and len(f) > 4 and all(value.isdigit() for value in f[4:])):
            headings.append((f[0], f[1], int(f[2]), f[3], [int(value) for value in f[4:]], where))
        elif f[0] == 'own-row' and len(f) == 3 and f[2].isdigit():
            own_rows.append((f[1], int(f[2]), where))
        elif f[0] == 'attribute-result' and len(f) == 3 and f[2].isdigit():
            attributed.append((f[1], int(f[2]), where))
        elif f[0] == 'follows' and len(f) >= 4 and all(value.isdigit() for value in f[2:]):
            follows.append((f[1], int(f[2]), [int(value) for value in f[3:]], where))
        else:
            errors.append(f'{where}: malformed line')
    if entry is None:
        errors.append(f'{path.name}: no entry line')
    return entry, hides, prelines, flags, modules, sites, headings, follows, own_rows, attributed


# What reads a file while the page is drawn. Matched in every attribute: also in one that XSLT would not evaluate.
READS = re.compile(r'(?<![\w.-])(?:[\w.-]+:)?(document|doc|doc-available|collection|uri-collection|unparsed-text(?:-lines|-available)?|json-doc|'
                   r'stream-available|transform)\s*\(')
LITERAL = r"'([^']*)'"
CONCAT = re.compile(rf"concat\(\s*(?:{LITERAL}|\$([\w-]+))\s*,\s*{LITERAL}\s*\)")


def lookups(trees, files):
    """The files that the stylesheets read while a page is drawn: (stylesheet, named template, address from the stylesheet).

    Only the one form that the published stylesheets have can be read: document() of a literal, or of a variable of the
    same template that joins a literal, or a global parameter with a literal, with a literal. Raises ValueError otherwise.
    """
    literals = {}
    for file in files:
        for element in trees[file].children:
            if element.is_xsl and element.local in ('param', 'variable') and 'name' in element.attrs:
                literals.setdefault(element.attrs['name'], []).append(element.attrs.get('select', ''))
    found = []
    for file in files:
        for element in walk(trees[file]):
            for value in element.attrs.values():
                calls = READS.findall(value)
                if not calls:
                    continue
                where = f'{file}:{element.line}'
                call = re.fullmatch(rf"document\((?:{LITERAL}|\$([\w-]+))\)([^()]*)", value)
                if not call or not element.is_xsl or len(calls) != 1:
                    raise ValueError(f'{where}: a look-up of a file in a form that cannot be read')
                template = element
                while template and not (template.is_xsl and template.local == 'template'):
                    template = template.parent
                if not template or 'name' not in template.attrs:
                    raise ValueError(f'{where}: a look-up of a file outside a named template')
                target = call[1]
                if target is None:
                    named = [e for e in walk(template) if e.is_xsl and e.local in ('variable', 'param') and e.attrs.get('name') == call[2]]
                    joined = CONCAT.fullmatch(named[0].attrs.get('select', '')) if len(named) == 1 else None
                    start = joined and joined[1]
                    if joined and start is None:
                        given = literals.get(joined[2], [])
                        literal = re.fullmatch(LITERAL, given[0]) if len(given) == 1 else None
                        start = literal and literal[1]
                    if start is None:
                        raise ValueError(f'{where}: a look-up of a file whose address cannot be read')
                    target = start + joined[3]
                found.append((file, template.attrs['name'], target))
    return found


def lookup_problems(name, trees, compiled, modules, pins, out):
    """Pins each published file that the entry reads. An unpublished one needs a module in place of its reader."""
    problems = []
    try:
        if lookups(trees, [m for m in trees if m not in compiled]):
            problems.append(f'{name}: a module reads a file')
        read = lookups(trees, compiled)
    except ValueError as ex:
        return problems + [f'{name}: {ex}']
    for file, template, address in read:
        target = posixpath.normpath(posixpath.join(posixpath.dirname(file), address))
        version = file.split('/')[0] + '/'
        if target.startswith(version) and (XSL_ROOT / target).is_file():
            if target not in pins:
                pins[target] = hashlib.sha256((XSL_ROOT / target).read_bytes()).hexdigest()
                out.append('\t'.join(['resource', name, target, pins[target]]))
            continue
        published = [e for e in trees[file].children if e.is_xsl and e.local == 'template' and e.attrs.get('name') == template]
        replaced = [e for m in modules if m in trees for e in trees[m].children if e.is_xsl and e.local == 'template'
                    and e.attrs.get('name') == template and all(e.attrs.get('match') == p.attrs.get('match') for p in published)]
        if not replaced:
            problems.append(f'{name}: {template} of {file} reads {target}, which is not published, and no module stands in its place')
    return problems


def record_id(file, path):
    return 'R' + hashlib.sha256((file + '\0' + path).encode('utf-8')).hexdigest()[:12]


def build():
    errors = []
    closure = json.loads(CLOSURE.read_text(encoding='utf-8'))['entries']
    out = ['# Strict-rendering catalogue. Generated by scripts/cda/build-strict-catalogue.py from',
           '# forge-ee-xsl/strict-policy/catalogue/*.tsv; do not edit. Its SHA-256 is resourceManifestSha256.']
    records, followers, one_rows, attribute_results, heads = {}, {}, {}, {}, {}
    for source in sorted(SOURCES.glob('*.tsv')):
        entry, hides_declared, prelines, flags, modules, sites, headings, follows, own_rows, attributed = \
            load_source(source, errors)
        if entry is None:
            continue
        name, status, note = entry
        if name not in closure:
            errors.append(f'{source.name}: {name} is not a candidate entry')
            continue
        spec = closure[name]
        if spec.get('missing_compile'):
            errors.append(f'{source.name}: {name} has unresolved includes')
            continue
        out.append('\t'.join(['entry', name, status, note]))
        trees = {}
        for file, digest in sorted(spec['compile_files'].items()):
            data = (XSL_ROOT / file).read_bytes()
            if hashlib.sha256(data).hexdigest() != digest:
                errors.append(f'{source.name}: {file} does not match its pinned digest')
                continue
            out.append('\t'.join(['resource', name, file, digest]))
            trees[file] = parse(data)
        pins = dict(spec['compile_files'])
        for module in modules:
            data = module_bytes(module)
            if module in pins or data is None:
                errors.append(f'{source.name}: module {module} is missing or already in the closure')
                continue
            pins[module] = hashlib.sha256(data).hexdigest()
            out.append('\t'.join(['resource', name, module, pins[module]]))
            trees[module] = parse(data)
            # A module may import other forge modules, and these further ones; all are pinned, and only the named one is
            # compiled over the entry.
            imports = [(module, element) for element in walk(trees[module])]
            while imports:
                importing, element = imports.pop(0)
                if not (element.is_xsl and element.local in ('import', 'include')):
                    continue
                imported = posixpath.normpath(posixpath.join(posixpath.dirname(importing), element.attrs['href']))
                if imported.startswith('strict/') and imported in pins:
                    continue
                if not imported.startswith('strict/') or module_bytes(imported) is None:
                    errors.append(f'{source.name}: {importing} imports {imported}, which cannot be pinned')
                    continue
                data = module_bytes(imported)
                pins[imported] = hashlib.sha256(data).hexdigest()
                out.append('\t'.join(['resource', name, imported, pins[imported]]))
                trees[imported] = parse(data)
                imports += [(imported, further) for further in walk(trees[imported])]
        compiled = [file for file in trees if file in spec['compile_files']]
        errors += lookup_problems(name, trees, compiled, [m for m in trees if m not in compiled], pins, out)
        hidden_classes = {t for k, t in hides_declared if k == 'class'}
        hidden_ids = {t for k, t in hides_declared if k == 'id'}
        for kind, token in hides_declared:
            out.append('\t'.join(['hide', name, kind, token]))
        for token in prelines:
            out.append('\t'.join(['preline', name, 'class', token]))
        try:
            rules = screen_rules(trees)
        except ValueError as ex:
            errors.append(f'{name}: {ex}')
            rules = []
        else:
            errors += [f'{name}: {problem}' for problem in css_problems(rules, hides_declared, prelines, flags)]
        for token in flags:
            out.append('\t'.join(['flag', name, 'class', token, flag_kind(rules, token)]))
        for module in modules:
            if module in pins:
                out.append('\t'.join(['module', name, module]))
        # The renderer writes calls of these functions there; without them the page fails only when it is drawn.
        if any(site[3] in ('DATED', 'NARRATIVE', 'UNITS') for site in sites) and 'strict/units.xsl' not in modules:
            errors.append(f'{source.name}: DATED, NARRATIVE and UNITS sites need the module strict/units.xsl')
        classified = {}
        for file, line, tag, action, reason, where in sites:
            if file not in trees:
                errors.append(f'{where}: {file} is not in the closure of {name}')
                continue
            matches = [e for e in walk(trees[file]) if e.line == line and e.local == tag]
            if len(matches) != 1:
                errors.append(f'{where}: {len(matches)} <{tag}> elements start on {file}:{line}')
                continue
            element = matches[0]
            if action == 'ADEQUACY' and (element.local not in ('th', 'td') or len(reason) > 1):
                errors.append(f'{where}: ADEQUACY is for the heading or the cell of a specimen (rule 19)')
                continue
            if (action in ON_A_CONDITION) != (element.is_xsl and element.local == 'if') or action in ON_A_CONDITION and (
                    len(reason) > 1 or not VERSION.fullmatch(element.attrs.get('test', ''))):
                errors.append(f'{where}: ALWAYS and NAME are for an xsl:if on the version of the document alone (rules 17 and 18)')
                continue
            if action in ON_A_CONDITION | {'ADEQUACY'} and not in_pathology(element):
                errors.append(f'{where}: {action} is for the pathology table alone (rules 17 to 19)')
                continue
            if action == 'ALWAYS' and not writes_only_cells(element):
                errors.append(f'{where}: ALWAYS is for a condition round headings and cells alone (rule 17)')
                continue
            if (action in GUARDS) != (element.is_xsl and element.local in GUARDED) or (
                    action in GUARDS and (element.local not in GUARDS[action] or len(reason) > 1)):
                errors.append(f'{where}: {", ".join(sorted(GUARDS))} are for {sorted(GUARDED)} of a stylesheet (rules 22 to 28)')
                continue
            if element.is_xsl and element.local not in {'element', 'if'} | GUARDED:
                errors.append(f'{where}: an xsl:{element.local} cannot be marked; classify its element')
                continue
            if element in classified:
                errors.append(f'{where}: {file}:{line} is classified twice')
                continue
            if len(reason) > 1:
                problem = place_style_problem(reason[1], len(reason) == 3)
                if action != 'KEEP' or element.is_xsl:
                    problem = 'only a KEEP site of a literal element may name a style'
                elif element.attrs.get('style') != reason[1]:
                    problem = f"the stylesheet has {element.attrs.get('style')!r}, the site names {reason[1]!r}"
                if problem:
                    errors.append(f'{where}: {file}:{line} <{tag}> style: {problem}')
                    continue
            classified[element] = (file, tag, action, reason)
        headed = {}
        for kind, file, line, text, results, where in headings:
            kept = [e for e, (f, tag, action, _) in classified.items()
                    if f == file and e.line == line and tag == 'table' and action == 'KEEP']
            if len(kept) != 1:
                errors.append(f'{where}: no table is kept at {file}:{line}')
            elif text not in (HEADINGS if kind == 'heading' else NOTES):
                errors.append(f'{where}: the product owner did not decide the {kind} {text!r}')
            elif kind == 'heading' and not any(not e.is_xsl and e.text.strip() == text for e in walk(trees[file])):
                errors.append(f'{where}: {file} does not write {text!r}')
            elif kept[0] in headed:
                errors.append(f'{where}: {file}:{line} has a heading or note already')
            else:
                cells = [e for number in results for e, (f, tag, action, _) in classified.items()
                         if f == file and e.line == number and tag == 'td' and action == 'KEEP']
                if len(cells) != len(results) or len(set(cells)) != len(cells):
                    errors.append(f'{where}: each result must be one td kept in {file}')
                    continue
                headed[kept[0]] = (kind, text, *(record_id(file, e.path) for e in cells))
        for file, line, where in own_rows:
            rows = [e for e, (f, tag, action, _) in classified.items()
                    if f == file and e.line == line and tag == 'tr' and action == 'KEEP']
            if len(rows) != 1:
                errors.append(f'{where}: no row is kept at {file}:{line}')
                continue
            rid = record_id(file, rows[0].path)
            one_rows[rid] = ['own-row', rid]
        for file, line, where in attributed:
            cells = [e for e, (f, tag, action, _) in classified.items()
                     if f == file and e.line == line and tag == 'td' and action == 'KEEP']
            if len(cells) != 1 or not writes_only_results(cells[0]):
                errors.append(f'{where}: no cell that writes results alone is kept at {file}:{line}')
                continue
            rid = record_id(file, cells[0].path)
            attribute_results[rid] = ['attribute-result', rid]
        for file, line, others, where in follows:
            cells = [[e for e, (f, tag, action, _) in classified.items()
                      if f == file and e.line == number and tag == 'td' and action == 'KEEP']
                     for number in [line, *others]]
            if any(len(found) != 1 for found in cells):
                errors.append(f'{where}: {file}:{line} and the cells before it must each be one kept td')
                continue
            cell, *before = [found[0] for found in cells]
            # A cell written for some versions of the document only is there in all rows of a table or in none.
            row = cell.parent
            while row.is_xsl and row.local == 'if' and VERSION_EITHER.fullmatch(row.attrs.get('test', '')):
                row = row.parent
            if row.is_xsl or row.local != 'tr' or cell in before or any(
                    e.line >= line or literal_parent(e) is not row for e in before):
                errors.append(f'{where}: {file}:{line} must be written in every row, after the others of the same tr')
                continue
            rid = record_id(file, cell.path)
            line_out = ['follows', rid, *(record_id(file, e.path) for e in before)]
            if followers.setdefault(rid, line_out) != line_out:
                errors.append(f'{where}: {file}:{line} follows other cells in another entry')
        for element, (file, tag, action, reason) in classified.items():
            ancestor = element.parent
            while ancestor is not None:
                if ancestor in classified and classified[ancestor][2] in CONTAINERS:
                    errors.append(f'{file}:{element.line} lies inside the {classified[ancestor][2]} site at line '
                                  f'{ancestor.line}')
                    break
                ancestor = ancestor.parent
        for file, tree in trees.items():
            for element in walk(tree):
                why = must_record(element, hidden_classes, hidden_ids)
                if why is None or element in classified:
                    continue
                if element.is_xsl and element.local == 'attribute':
                    owner = element.parent
                    while owner is not None and owner.is_xsl and owner.local != 'element':
                        owner = owner.parent
                    if owner is not None and owner in classified:
                        continue
                    # In a template that writes no element of its own there is nothing to classify. The renderer refuses
                    # a document with an id the page acts on (the select and hide lines), so a copied one does nothing.
                    if owner is None and copies_document_id(element):
                        continue
                inside = element.parent
                while inside is not None and not (inside in classified and classified[inside][2] in CONTAINERS):
                    inside = inside.parent
                if inside is None:
                    errors.append(f'{name}: {file}:{element.line} <{element.local}> is unclassified ({why})')
        for file, tree in trees.items():
            for element in walk(tree):
                style = None if element.is_xsl else element.attrs.get('style')
                if style is None or '{' in style or style_passes(style):
                    continue
                if element in classified and (len(classified[element][3]) > 1 or classified[element][2]
                                              in ('DROP', 'UNSUPPORTED', 'CONTROL', 'IMAGE')):
                    continue
                inside = element.parent
                while inside is not None and not (inside in classified and classified[inside][2] in CONTAINERS):
                    inside = inside.parent
                if inside is None:
                    errors.append(f'{name}: {file}:{element.line} <{element.local}> has a style the strict page '
                                  f'refuses ({style!r})')
        try:
            exact, prefixes = selected_ids(list(pins))
        except ValueError as ex:
            errors.append(f'{source.name}: {ex}')
            exact, prefixes = set(), set()
        for token in sorted(exact):
            if re.fullmatch(r'[\w\[\]-]+', token):
                out.append('\t'.join(['select', name, 'id', token]))
            else:
                errors.append(f'{source.name}: selected id {token!r} is not a plain token')
        for token in sorted(prefixes):
            if re.fullmatch(r'[\w-]+', token):
                out.append('\t'.join(['select', name, 'id-prefix', token]))
            else:
                errors.append(f'{source.name}: selected id prefix {token!r} is not a plain token')
        for element, (file, tag, action, reason) in sorted(classified.items(), key=lambda kv: (kv[1][0], kv[0].line)):
            rid = record_id(file, element.path)
            previous = records.get(rid)
            row = ['record', rid, file, pins[file], element.path, tag, action, *reason]
            head = [headed[element][0], rid, *headed[element][1:]] if element in headed else None
            if previous is not None:
                if previous != row or heads[rid] != head:
                    errors.append(f'{file}:{element.line} is classified differently by two entries')
                continue
            records[rid], heads[rid] = row, head
    out.extend('\t'.join(row) for row in records.values())
    out.extend('\t'.join(row) for row in (*filter(None, heads.values()), *followers.values(), *one_rows.values(),
                                             *attribute_results.values()))
    return '\n'.join(out) + '\n', errors


def main():
    text, errors = build()
    for error in errors:
        print(error, file=sys.stderr)
    if errors:
        sys.exit(1)
    if '--check' in sys.argv[1:]:
        if not OUTPUT.exists() or OUTPUT.read_text(encoding='utf-8') != text:
            print(f'{OUTPUT.relative_to(REPO)} is stale; run {Path(__file__).relative_to(REPO)}', file=sys.stderr)
            sys.exit(1)
        return
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(text, encoding='utf-8')
    print(f'wrote {OUTPUT.relative_to(REPO)}: {len(text.splitlines())} lines')


if __name__ == '__main__':
    main()
