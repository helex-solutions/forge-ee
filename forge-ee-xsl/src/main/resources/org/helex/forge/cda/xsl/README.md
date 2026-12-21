# National CDA stylesheets

The national health IT centre's published XSL sets for national CDA documents, as served at
`https://pub.e-tervis.ee/standards2/Standards/{version}/XSL/`, fetched 2026-11-24 and unchanged, except four files
`NOTICE` lists: 2.0, 3.0, 4.0, 5.0, 5.1, 5.2, 6.0, 6.1, 7.0, 8.0, 8.1, 8.2, 9.0. They sit beside the XSD set of the same publication (forge-ee
`schema/`, formerly forge-cda). A document from TIS names its stylesheet in an `xml-stylesheet` processing instruction
(`http://pub.e-tervis.ee/standards2/Standards/7.0/XSL/main.xsl`, the national samples
`…/8.1/XSL/epikriis.xsl`); `CdaStylesheets` maps that to the copy here and renders the document with it.

The centre has since moved these collections, 1:1, to its catalogue AKK (`https://akk.tehik.ee`), and that is the
source for later copies. In its reply of 2026-12-16 the centre also said:
- Files missing from the publication do not exist anywhere else and will not be supplied. A missing file stays
  missing here; nothing substitutes for it.
- The stylesheets change over time. These copies are a snapshot of their fetch date, and need fetching again
  periodically.
- The stylesheets are free for everyone to use without a licence. They are not covered by the Apache License
  (see `NOTICE`).

`oendusepikriis.xsl` of 8.0, 8.1, 8.2 and 9.0 carries display fixes made here, which `NOTICE` describes.

The `1.0` collection (`0.9`, `0.91`, `1.0`) is here for research only. By the centre's reply as relayed, which this file
does not record in the centre's own words, its documents of all three variants use the `1.0/1.0` set. `CdaStylesheets.render` does not select it: it renders a 1.0 document of any
variant with `7.0/main.xsl`, as it did before the collection was vendored. Eight files in `1.0/0.9` (`epicrisis.xsl`,
`stat.xsl`, `ambEpicrisis.xsl`, `daycareEpicrisis.xsl`, `caseStart.xsl`, `caseEnd.xsl`, `birthEpicrisis.xsl`,
`trust.xsl`) are copies of their `0.91` counterparts, made before that reply. Nothing loads them; they are kept only
because a pinned build-input record lists them, and go when that record is retired.

The published stylesheets embed old jQuery builds (1.5.2 to 3.4.1, with known XSS flaws) and scripted extras.
`CdaStylesheets.render(cda)` therefore removes active content from the output by default: scripts, frames and
plug-in objects, `<base>` and `<link>`, whole `<svg>` and `<math>` subtrees (no published stylesheet writes either;
they can only come from a document's own narrative, which the 7.0+ sets copy through), SVG animation elements, the
`<form>` element (its content stays), `<meta http-equiv>` other than content type/language and `X-UA-Compatible`,
styles carrying `expression(`/`javascript:`/`behavior:`/`-moz-binding`, `on*` event attributes, `formaction`,
`xml:base`, and `javascript:`/`vbscript:`/non-image `data:` links. The full rule is the Javadoc of
`CdaStylesheets.Scripts.REMOVE`. `render(cda, Scripts.KEEP)` returns the published HTML unchanged. In both cases show the result in a sandboxed
`<iframe>` without `allow-scripts` and `allow-same-origin`, under a restrictive Content-Security-Policy; the filter is
a second line of defence, not a replacement for the sandbox. The vendored files are not changed beyond the four that `NOTICE` lists.

Each version holds the include graph of every entry stylesheet the site serves under a known name (`main.xsl` where
there is one; 5.2, 6.1, 8.1 and 8.2 have only per-type entries such as `epikriis.xsl`, `saatekiri.xsl`,
`healthcertificate.xsl`). An entry not vendored, any 1.0 entry, or a path with a `.`, `..` or empty segment renders with `7.0/main.xsl`; to add one, fetch its
include graph.

Why vendored: pub.e-tervis.ee refuses hosts outside Estonia (HTTP 403, its "Viga" page),
and a browser cannot load an `http:` stylesheet of another origin. Nothing is fetched at run time. `7.0/PS/` loads
`voc.xml`, `codes.xml` and `v40_unknownInfo.xml` with `document()`; the site answers 404 for them, and the centre
does not supply them, so they are absent and resolve to an empty document. The dental stylesheets (`hambastaatus.xsl`, `hambakaart.xsl`) embed their images,
~4 MB each.
