<?xml version="1.0" encoding="UTF-8"?>
<!--
  The strict renderer's lab-results view: a server-side port of the published 8.1/8.2/9.0 lab script
  (common/js/analysis.js.xsl, sha256 5901bfd4…) and its template (the named template `Analüüsid` in
  common/templates/analysis-template.xsl, sha256 0ec10fd1…).

  The published page fills its lab table in the browser: the script reads a hidden copy of the document and fills the
  template's placeholders. A strict render runs no script, so this module replaces that template, by import precedence,
  in the entries whose catalogue names it, and draws the same logical table on the server: the same groups in the same
  order, the same rows, names, results, abnormal flags, units, references, times and remarks.

  It follows what the script does, not what it should do. Where the script shows something wrong, this module never
  reproduces it: it corrects it where the owner decided so (2026-12-16, each marked "Correction" below), and refuses
  that part, naming the reason, everywhere else. Where a part is refused, the renderer's unprocessable words stand
  (HTML policy rule 20): in the cell of a result that cannot be shown or cannot be compared with its reference, in the
  cell of a reference or a time that cannot be shown, and for the whole table when its groups cannot be formed.
  The corrections:
  - a status at level 1 or 2 shows its status text, flagged by the script's own level-3 rule ("undefined" on the page);
  - a time with only a date shows the date without an hour (NaN on the page);
  - a time out of range shows as written (rolled into another date on the page);
  - a value holding $$ $& $` $' shows as written (mangled by String.replace on the page);
  - an interpretation holding markup shows its text without the markup (the copy's indentation on the page);
  - an interval's lowest value against a lower bound is the lowest number (the first text in sort order on the page);
  - a result at an inclusive bound is compared as a number (as text on the page);
  - an interval result against a two-sided range is normal when wholly inside, flagged when wholly outside (always
    flagged on the page); an open or crossing interval is refused;
  - a ratio bound result is compared with a reference bound of the same direction (NaN on the page); the other way,
    refused;
  - an inclusive interval result shows its "=" (dropped on the page);
  - "&{" in an attribute no longer matters (the page draws no table);
  - a procedure with several analysis observations draws one row per observation (the first only on the page);
  - the HL7 namespace under a prefix other than ns: draws the rows the page draws for the default namespace, and a
    result type is read by namespace (no table, or a lost reference, on the page);
  - a result in another unit than its reference is not compared with it, and says so (compared by its bare number on
    the page); the unit of the reference stands beside it;
  - a result written as text is compared when it is a number (never on the page), and says that it is not compared when
    it is another text with a digit in it, such as "<5", beside a reference in numbers;
  - a result is compared with a reference written as text when that is certain, such as "3.5 - 7.5" (as text on the page);
  - each result stands under its own day: of its nearest sample, else of its analysis, else of its own nearest time. So an
    analysis with results of several days has a group for each, with its name above them (one date for all on the page);
  - a plain ratio result at an inclusive reference ratio bound compares its denominator as a number (as text on the
    page).

  Equivalence is checked against what headless Chrome draws from the published page (strict-labs/baseline), see
  scripts/cda/lab-view-baseline.py and LabViewEquivalenceTest.

  Presentation (approved by the owner, 2026-12-16): one table; a group header row per sample date and report;
  levels 2 and 3 indented with non-breaking spaces; an abnormal result in strong text followed by the marker below; a
  bold (organism) result in bold; remarks in italics. Line breaks follow each version's CSS through the catalogue's
  pre-line classes analyse-result-3 and analyse-remark (9.0 only).
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:fl="urn:forge-strict:labs"
    xmlns:fu="urn:forge-strict:units"
    xmlns:fs="urn:forge-strict:status"
    xmlns:forge="urn:forge-strict"
    xmlns:map="http://www.w3.org/2005/xpath-functions/map"
    xmlns:array="http://www.w3.org/2005/xpath-functions/array"
    exclude-result-prefixes="xs urn fl fu forge map array">

  <!-- For fu:read-reference: what a reference written as text means is decided once for all lab tables. -->
  <xsl:import href="units.xsl"/>

  <!-- Set by the renderer for each render: the place of the unprocessable words needs it. -->
  <xsl:param name="forge-strict-nonce"/>

  <!-- What marks an abnormal result, after the value in strong text (approved by the owner, 2026-12-16). -->
  <xsl:variable name="fl:abnormal-marker" as="xs:string" select="' (!)'"/>
  <!--
    What stands after a result that is not compared with its reference, because their units differ (decided by the
    owner, 2026-12-22): without it, a result without a mark reads as normal. Estonian, unless the document is Russian or
    English.
  -->
  <xsl:variable name="fl:language" as="xs:string" select="upper-case(normalize-space((/*/urn:languageCode/@code)[1]))"/>
  <xsl:variable name="fl:other-unit" as="xs:string"
      select="(map{'RUS': '[не сравнивалось: другая единица]', 'ENG': '[not compared: different unit]'}($fl:language),
               '[võrdlemata: erinev ühik]')[1]"/>
  <!-- The same after a text such as "<5", which is no number; these words are proposed. -->
  <xsl:variable name="fl:uncompared" as="xs:string"
      select="(map{'RUS': '[не сравнивалось]', 'ENG': '[not compared]'}($fl:language), '[võrdlemata]')[1]"/>
  <!-- The indentation of one level below the first. -->
  <xsl:variable name="fl:indent" as="xs:string" select="'&#xA0;&#xA0;&#xA0;&#xA0;'"/>

  <!-- The remark labels of the 8.1/8.2/9.0 template; labs-8.0.xsl overrides them. -->
  <xsl:variable name="fl:procedure-label" as="xs:string" select="'Analüüsi märkus: '"/>
  <xsl:variable name="fl:text-label" as="xs:string" select="'Tulemuse tõlgendus:'"/>
  <xsl:variable name="fl:remark-label" as="xs:string" select="'Tulemuse märkus: '"/>
  <!-- Whether a row ends in a confirmation time; labs-answer.xsl, whose page has no such column, sets it to false. -->
  <xsl:variable name="fl:time-column" as="xs:boolean" select="true()"/>
  <xsl:variable name="fl:remark-columns" as="xs:integer" select="if ($fl:time-column) then 4 else 3"/>
  <xsl:variable name="fl:NBSP" as="xs:string" select="'&#xA0;'"/>
  <xsl:variable name="fl:STATUS" as="map(xs:string, xs:string)"
      select="map{'aborted': fs:word('katkestatud', /), 'active': fs:word('tellitud', /), 'nullified': fs:word('tühistatud', /)}"/>
  <!-- JavaScript's StrWhiteSpaceChar: TAB SP NBSP ZWNBSP, Zs, and the line terminators (VT and FF cannot occur in XML). -->
  <xsl:variable name="fl:JSWS" as="xs:string"
      select="concat('[', codepoints-to-string((9, 10, 13, 32, 160, 5760, 8192 to 8202, 8232, 8233, 8239, 8287, 12288, 65279)), ']')"/>

  <!-- ===== Refusal ===== -->

  <!--
    Raised for what cannot be shown, and caught round the smallest part that holds it. Every reader below catches this
    error and no other: any other is a fault of the module and leaves no page.
  -->
  <xsl:function name="fl:refuse" as="item()*">
    <xsl:param name="reason" as="xs:string"/>
    <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'lab view: ' || $reason)"/>
  </xsl:function>

  <!--
    A value the script writes into its template with String.replace, where $$ $& $` $' are patterns and the page shows
    mangled text. Correction: shown as written.
  -->
  <xsl:function name="fl:out" as="xs:string">
    <xsl:param name="value" as="xs:string"/>
    <xsl:sequence select="$value"/>
  </xsl:function>

  <!-- ===== The script's path language over the document copy ===== -->

  <!--
    An element a path step names: its tag as the copy writes it ('ns:' dropped), compared without case (Sizzle); or, the
    correction of owner decision 15 (row 12), the same element under any other prefix, by namespace and name: an
    unprefixed step names an HL7 element, 'ext:' the Estonian extension. Where the page already finds an element, so does
    this; under another HL7 prefix the page finds nothing and draws no rows.
  -->
  <xsl:function name="fl:is" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:param name="step" as="xs:string"/>
    <xsl:sequence select="$step = '*' or lower-case(replace(name($e), '^ns:', '')) = lower-case($step)
                          or (namespace-uri($e) = fl:step-namespace($step)
                              and lower-case(local-name($e)) = lower-case(replace($step, '^[^:]*:', '')))"/>
  </xsl:function>

  <!-- The namespace a step or attribute name means by its prefix as the script writes it; '' for one it does not use. -->
  <xsl:function name="fl:step-namespace" as="xs:string">
    <xsl:param name="step" as="xs:string"/>
    <xsl:sequence select="if (not(contains($step, ':'))) then 'urn:hl7-org:v3'
                          else (map{'ext': 'urn:hl7-EE-DL-Ext:v1', 'xsi': 'http://www.w3.org/2001/XMLSchema-instance'}
                                   (substring-before($step, ':')), '')[1]"/>
  </xsl:function>

  <!-- A child step on a set: jQuery find('> step'), in document order. -->
  <xsl:function name="fl:kids" as="element()*">
    <xsl:param name="set" as="element()*"/>
    <xsl:param name="step" as="xs:string"/>
    <xsl:sequence select="$set/*[fl:is(., $step)]"/>
  </xsl:function>

  <!-- A path of plain child steps (no filters): findBy with one path. -->
  <xsl:function name="fl:path" as="element()*">
    <xsl:param name="set" as="element()*"/>
    <xsl:param name="path" as="xs:string"/>
    <xsl:iterate select="tokenize($path, '/')">
      <xsl:param name="current" as="element()*" select="$set"/>
      <xsl:on-completion select="$current"/>
      <xsl:next-iteration>
        <xsl:with-param name="current" select="fl:kids($current, .)"/>
      </xsl:next-iteration>
    </xsl:iterate>
  </xsl:function>

  <!--
    jQuery attr(): the attribute by its qualified name as written, as the copy carries it (no non-breaking spaces); or,
    correction row 12, a prefixed name such as 'xsi:type' under any other prefix, by namespace and name.
  -->
  <xsl:function name="fl:attr" as="xs:string?">
    <xsl:param name="e" as="element()?"/>
    <xsl:param name="name" as="xs:string"/>
    <xsl:sequence select="($e/@*[name() = $name], $e/@*[contains($name, ':') and namespace-uri() = fl:step-namespace($name)
                              and local-name() = substring-after($name, ':')])[1] ! translate(., $fl:NBSP, if ($name = 'value') then ' ' else '')"/>
  </xsl:function>

  <!--
    Whether an element's xsi:type is the HL7 type named. The page compares the value as written with the bare name, so
    it misses the type when the document writes it with an HL7 prefix (ns: included: the script removes ns: from
    element names only), then shows the value as another type. Correction row 12: the value is read as a type name in
    its namespace. A value with an empty prefix (":ED") is not a type name; it is read as written, as the page reads it.
  -->
  <xsl:function name="fl:type-is" as="xs:boolean">
    <xsl:param name="e" as="element()?"/>
    <xsl:param name="type" as="xs:string"/>
    <xsl:variable name="v" select="fl:attr($e, 'xsi:type')"/>
    <xsl:sequence select="$v = $type or (contains($v, ':') and substring-before($v, ':') != ''
                          and substring-after($v, ':') = $type
                          and exists($e) and namespace-uri-for-prefix(substring-before($v, ':'), $e) = 'urn:hl7-org:v3')"/>
  </xsl:function>

  <!-- valueBy over one attribute path: the attribute of the first element that has it. -->
  <xsl:function name="fl:first-attr" as="xs:string?">
    <xsl:param name="set" as="element()*"/>
    <xsl:param name="name" as="xs:string"/>
    <xsl:sequence select="(for $e in $set return fl:attr($e, $name))[1]"/>
  </xsl:function>

  <!-- valueListBy over one attribute path: each element's attribute, or '' where it has none. -->
  <xsl:function name="fl:attr-list" as="xs:string*">
    <xsl:param name="set" as="element()*"/>
    <xsl:param name="name" as="xs:string"/>
    <xsl:sequence select="for $e in $set return (fl:attr($e, $name), '')[1]"/>
  </xsl:function>

  <!--
    jQuery text() of one element as the copy holds it. Template A writes an element named exactly 'text' as its string
    value; any other element with markup inside is serialized with indentation that the script then reads as text, which
    this module does not reproduce: refused. An HL7 text element under a prefix (ns:text, which Template A copies with
    its markup) is read as text, its string value (correction row 12). The page removes a no-break space. In a result or a
    reference an ordinary one stands for it, or 4 and 5 would read 45.
  -->
  <xsl:function name="fl:text" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="if (not(fl:is($e, 'text')) and $e/*) then fl:refuse('a lab text field holds markup')
                          else translate(fs:line($e), $fl:NBSP, if (fl:is($e, 'value')) then ' ' else '')"/>
  </xsl:function>

  <!--
    An interpretation (interpretationCode/originalText) as a reader should see it. The page reads markup inside it with
    the copy's indentation, and draws an empty labelled row for one holding only markup. Correction: its text without
    the markup, and nothing when it has none but white space (an indented document). Without markup, as the page reads
    it. Values and references keep fl:text's refusal: joining their text across markup could change a number
    ("5<br/>10").
  -->
  <xsl:function name="fl:note-text" as="xs:string?">
    <xsl:param name="set" as="element()*"/>
    <xsl:sequence select="$set[1] ! (let $s := translate(string(.), $fl:NBSP, '')
                                     return if (* and normalize-space($s) = '') then '' else $s)"/>
  </xsl:function>

  <!-- valueBy over one element path: the text of its first element, or () when the path finds nothing. -->
  <xsl:function name="fl:first-text" as="xs:string?">
    <xsl:param name="set" as="element()*"/>
    <xsl:sequence select="$set[1] ! fl:text(.)"/>
  </xsl:function>

  <!-- findBy over several paths: what the first path that finds anything finds. -->
  <xsl:function name="fl:either" as="element()*">
    <xsl:param name="first" as="element()*"/>
    <xsl:param name="second" as="element()*"/>
    <xsl:sequence select="if (exists($first)) then $first else $second"/>
  </xsl:function>

  <!-- exists('a/b') for a plain path: something found. exists('a/@x'): the FIRST element found has @x. -->
  <xsl:function name="fl:first-has" as="xs:boolean">
    <xsl:param name="set" as="element()*"/>
    <xsl:param name="name" as="xs:string"/>
    <xsl:sequence select="exists(fl:attr($set[1], $name))"/>
  </xsl:function>

  <xsl:function name="fl:inclusive" as="xs:boolean">
    <xsl:param name="set" as="element()*"/>
    <xsl:sequence select="exists($set[fl:attr(., 'inclusive') = 'true'])"/>
  </xsl:function>

  <!-- ===== JavaScript numbers ===== -->

  <!-- parseFloat: the longest leading decimal literal after JavaScript white space, else NaN. -->
  <xsl:function name="fl:pf" as="xs:double">
    <xsl:param name="s" as="xs:string?"/>
    <xsl:variable name="t" select="replace(string($s), '^' || $fl:JSWS || '+', '')"/>
    <xsl:variable name="m" select="analyze-string($t, '^[+\-]?(Infinity|([0-9]+(\.[0-9]*)?|\.[0-9]+)([eE][+\-]?[0-9]+)?)')/*:match"/>
    <xsl:sequence select="if (empty($m)) then xs:double('NaN')
                          else if (contains($m, 'Infinity')) then (if (starts-with($m, '-')) then xs:double('-INF') else xs:double('INF'))
                          else xs:double(replace(string($m), '^\+', ''))"/>
  </xsl:function>

  <!--
    A number the page compares as parseFloat reads it. The script reads "3,5" as 3 and "1 000" as 1, so a result would
    stand without a mark, or with one, by a bound nobody wrote: refused. A coded result or a text beside a bound is no
    number at all, and the page marks it; a blank is no number either.
  -->
  <xsl:function name="fl:compared-number" as="xs:double">
    <xsl:param name="s" as="xs:string?"/>
    <xsl:param name="numeric" as="xs:boolean"/>
    <xsl:sequence select="if ($numeric and normalize-space($s) != '' and string(fl:num($s)) = 'NaN')
        then fl:refuse('a result or a bound that is not a plain number') else fl:pf($s)"/>
  </xsl:function>

  <!-- Number(): the whole string as a decimal literal after trimming, '' is 0, anything else NaN. -->
  <xsl:function name="fl:num" as="xs:double">
    <xsl:param name="s" as="xs:string?"/>
    <xsl:variable name="t" select="replace(replace(string($s), '^' || $fl:JSWS || '+', ''), $fl:JSWS || '+$', '')"/>
    <xsl:sequence select="
        if ($t = '') then 0e0
        else if (matches($t, '^[+\-]?0[xXbBoO]')) then fl:refuse('a number in radix notation')
        else if (matches($t, '^[+\-]?Infinity$')) then (if (starts-with($t, '-')) then xs:double('-INF') else xs:double('INF'))
        else if (matches($t, '^[+\-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)([eE][+\-]?[0-9]+)?$')) then xs:double(replace($t, '^\+', ''))
        else xs:double('NaN')"/>
  </xsl:function>

  <!--
    A result at an inclusive bound of a two-sided range, or a ratio result's denominator at an inclusive reference
    ratio bound, where the page compares the two as text. Corrections (rows 6 and 13): equal plain decimals are equal
    ("3.50" at "3.5", "1:40.0" at "<=1:40"). A blank is never equal to a number, as on the page (no value is not
    0). Equal only as JavaScript numbers in another notation ("1e2" at "100"): refused.
  -->
  <xsl:function name="fl:at-bound" as="xs:boolean">
    <xsl:param name="bound" as="xs:string"/>
    <xsl:param name="value" as="xs:string"/>
    <xsl:variable name="plain" select="'^[+\-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)$'"/>
    <xsl:sequence select="
        if ($bound = $value) then true()
        else if (normalize-space($bound) = '' or normalize-space($value) = '') then false()
        else if (matches($bound, $plain) and matches($value, $plain)) then xs:decimal($bound) = xs:decimal($value)
        else if (fl:num($bound) = fl:num($value)) then fl:refuse('a result at an inclusive bound is equal to it only in another number notation')
        else false()"/>
  </xsl:function>

  <!-- string == number: Number(string) == number. -->
  <xsl:function name="fl:eq-num" as="xs:boolean">
    <xsl:param name="s" as="xs:string?"/>
    <xsl:param name="n" as="xs:double"/>
    <xsl:sequence select="fl:num($s) = $n"/>
  </xsl:function>

  <!--
    lowestValue: the script sorts the candidates as text (Array.prototype.sort) and takes the first. Correction: the
    lowest number. A candidate that is not a number is refused.
  -->
  <xsl:function name="fl:lowest" as="xs:double">
    <xsl:param name="raw" as="xs:string*"/>
    <xsl:variable name="numbers" select="if (count($raw) = 1) then fl:compared-number($raw, true()) else $raw ! fl:pf(.)"/>
    <xsl:choose>
      <xsl:when test="empty($raw)"><xsl:sequence select="xs:double('NaN')"/></xsl:when>
      <xsl:when test="count($raw) = 1"><xsl:sequence select="$numbers"/></xsl:when>
      <xsl:otherwise>
        <!-- Correction: the lowest number, where the page takes the first in text order ("10" before "9"). -->
        <xsl:sequence select="if (some $n in $numbers satisfies string($n) = 'NaN')
            then fl:refuse('an interval with a value that is not a number against a lower bound')
            else min($raw ! fl:compared-number(., true()))"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <!-- highestValue: the last candidate (high, else low, else the value). -->
  <xsl:function name="fl:highest" as="xs:double">
    <xsl:param name="raw" as="xs:string*"/>
    <xsl:sequence select="if (empty($raw)) then xs:double('NaN') else fl:compared-number($raw[last()], true())"/>
  </xsl:function>

  <!-- ===== Dates ===== -->

  <!--
    Convert.format(value, 'yyyyMMddhhmm', …): the first twelve characters as local date and time. A valid value is shown
    as recorded. Corrections: a value with only a date (yyyyMMdd, optionally a zone), which the page shows as NaN, shows
    the date without an hour; a value out of range, which the page rolls into another date, shows as written. Any other
    value the page shows as NaN is refused.
  -->
  <xsl:function name="fl:date" as="xs:string">
    <xsl:param name="value" as="xs:string"/>
    <xsl:param name="with-time" as="xs:boolean"/>
    <xsl:variable name="date-only" select="matches($value, '^[0-9]{8}([+\-][0-9]{4})?$')"/>
    <xsl:choose>
      <xsl:when test="$value = ''"><xsl:sequence select="''"/></xsl:when>
      <xsl:when test="not(matches($value, '^[0-9]{12}')) and not($date-only)">
        <xsl:sequence select="fl:refuse('a time the script shows as NaN')"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="y" select="xs:integer(substring($value, 1, 4))"/>
        <xsl:variable name="mo" select="xs:integer(substring($value, 5, 2))"/>
        <xsl:variable name="d" select="xs:integer(substring($value, 7, 2))"/>
        <xsl:variable name="h" select="if ($date-only) then 0 else xs:integer(substring($value, 9, 2))"/>
        <xsl:variable name="mi" select="if ($date-only) then 0 else xs:integer(substring($value, 11, 2))"/>
        <xsl:variable name="leap" select="($y mod 4 = 0 and $y mod 100 != 0) or $y mod 400 = 0"/>
        <xsl:variable name="days" select="if ($mo ge 1 and $mo le 12) then (31, if ($leap) then 29 else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)[$mo] else 0"/>
        <xsl:sequence select="
            if ($y lt 100 or $mo lt 1 or $mo gt 12 or $d lt 1 or $d gt $days or $h gt 23 or $mi gt 59) then $value
            else substring($value, 7, 2) || '.' || substring($value, 5, 2) || '.' || string($y)
                 || (if ($with-time and not($date-only)) then ' ' || substring($value, 9, 2) || ':' || substring($value, 11, 2) else '')"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <!-- The script compares and cuts times by UTF-16 unit; for text without supplementary characters that is by codepoint. -->
  <xsl:function name="fl:bmp" as="xs:string">
    <xsl:param name="s" as="xs:string"/>
    <xsl:sequence select="if (some $c in string-to-codepoints($s) satisfies $c gt 65535) then fl:refuse('a time holds a supplementary character') else $s"/>
  </xsl:function>

  <!-- ===== Values and references ===== -->

  <xsl:function name="fl:single" as="element()?">
    <xsl:param name="set" as="element()*"/>
    <xsl:param name="what" as="xs:string"/>
    <xsl:sequence select="if (count($set) gt 1) then fl:refuse('several ' || $what || ' where the script reads one') else $set"/>
  </xsl:function>

  <!--
    Correction row 23: the ends of an interval that have a value. One without, as HL7 writes "no lower limit"
    (nullFlavor="NINF"), is none, as in the older tables; the script counts it and compares with no number. Another one is a
    limit that is not known, for which fl:beside has the words.
  -->
  <xsl:function name="fl:end" as="element()*">
    <xsl:param name="set" as="element()*"/>
    <xsl:param name="step" as="xs:string"/>
    <xsl:sequence select="fl:kids($set, $step)[exists(fl:attr(., 'value'))]"/>
  </xsl:function>

  <!-- resultValue -->
  <xsl:function name="fl:result-value" as="xs:string">
    <xsl:param name="v" as="element()?"/>
    <xsl:variable name="high" select="fl:end($v, 'high')[normalize-space(fl:attr(., 'value')) != '']"/>
    <xsl:variable name="low" select="fl:end($v, 'low')[normalize-space(fl:attr(., 'value')) != '']"/>
    <xsl:variable name="num" select="fl:kids($v, 'numerator')"/>
    <xsl:variable name="den" select="fl:kids($v, 'denominator')"/>
    <xsl:choose>
      <xsl:when test="empty($v)"><xsl:sequence select="''"/></xsl:when>
      <xsl:when test="exists(fl:attr($v, 'value'))"><xsl:sequence select="fl:attr($v, 'value')"/></xsl:when>
      <xsl:when test="exists(fl:attr($v, 'displayName'))"><xsl:sequence select="fl:attr($v, 'displayName')"/></xsl:when>
      <xsl:when test="exists(fl:attr($v, 'code'))"><xsl:sequence select="fl:attr($v, 'code')"/></xsl:when>
      <xsl:when test="exists($high) or exists($low)">
        <!-- The script asks numerator/high for the "=" of an interval's own high, so an inclusive bound loses its "=".
             Correction: the bound's own inclusive gives the "=", in the page's notation ("<=5"). -->
        <xsl:sequence select="(if (exists($high)) then ' &lt;' || (if (fl:inclusive($high)) then '=' else '') || (fl:first-attr($high, 'value'), '')[1] else '')
                              || (if (exists($low)) then ' &gt;' || (if (fl:inclusive($low)) then '=' else '') || (fl:first-attr($low, 'value'), '')[1] else '')"/>
      </xsl:when>
      <!-- The script asks only whether a part is written. An empty one leaves half a ratio, "1:", which has the words. -->
      <xsl:when test="fl:first-has($num, 'value') and fl:first-has($den, 'value')
          and normalize-space(fl:first-attr($num, 'value')) != '' and normalize-space(fl:first-attr($den, 'value')) != ''">
        <xsl:sequence select="fl:first-attr($num, 'value') || ':' || fl:first-attr($den, 'value')"/>
      </xsl:when>
      <xsl:when test="normalize-space(fl:first-attr(fl:kids($num, 'high'), 'value')) != '' and normalize-space(fl:first-attr(fl:kids($den, 'high'), 'value')) != ''">
        <xsl:sequence select="'&lt;' || (if (fl:inclusive(fl:kids($num, 'high'))) then '=' else '')
                              || (fl:first-attr(fl:kids($num, 'high'), 'value'), '')[1] || ':' || (fl:first-attr(fl:kids($den, 'high'), 'value'), '')[1]"/>
      </xsl:when>
      <xsl:when test="normalize-space(fl:first-attr(fl:kids($num, 'low'), 'value')) != '' and normalize-space(fl:first-attr(fl:kids($den, 'low'), 'value')) != ''">
        <xsl:sequence select="'&gt;' || (if (fl:inclusive(fl:kids($num, 'low'))) then '=' else '')
                              || (fl:first-attr(fl:kids($num, 'low'), 'value'), '')[1] || ':' || (fl:first-attr(fl:kids($den, 'low'), 'value'), '')[1]"/>
      </xsl:when>
      <xsl:otherwise><xsl:sequence select="fl:text($v)"/></xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <!--
    referenceValue, over the value of one observation range, beside this unit of a result. The page never shows the unit
    of a reference. Correction row 15: it stands after the last number where the result has a unit written otherwise,
    and after each number where the two bounds have units written otherwise.
  -->
  <xsl:function name="fl:reference-value" as="xs:string">
    <xsl:param name="r" as="element()?"/>
    <xsl:param name="beside" as="xs:string"/>
    <xsl:variable name="numbers" select="exists($r) and fl:measured($r) and exists((fl:kids($r, 'low'), fl:kids($r, 'high'), fl:kids($r, 'numerator')))"/>
    <xsl:variable name="ends" select="if (fl:ratio($r)) then () else fl:ends($r)"/>
    <xsl:variable name="each" select="$numbers and (every $end in ('low', 'high') satisfies fl:end($r, $end)/normalize-space(fl:attr(., 'value')) != '') and count(distinct-values($ends)) gt 1"/>
    <xsl:variable name="unit" select="if ($numbers) then fl:unit-of($r) else ''"/>
    <xsl:variable name="added" select="if ($each) then ' ' || $ends[last()]
        else if ($unit = '' or fl:trim($beside) = ('', $unit) or fl:trim($beside) = '1' and fl:pure-number($unit)) then '' else ' ' || $unit"/>
    <xsl:variable name="value" select="fl:published-reference($r, if ($each) then ' ' || $ends[1] else '')"/>
    <xsl:sequence select="if ($value = '') then '' else $value || $added"/>
  </xsl:function>

  <xsl:function name="fl:published-reference" as="xs:string">
    <xsl:param name="r" as="element()?"/>
    <!-- What stands after the lower one of two bounds. -->
    <xsl:param name="after-low" as="xs:string"/>
    <xsl:variable name="low" select="fl:end($r, 'low')[normalize-space(fl:attr(., 'value')) != '']"/>
    <xsl:variable name="high" select="fl:end($r, 'high')[normalize-space(fl:attr(., 'value')) != '']"/>
    <xsl:variable name="num" select="fl:kids($r, 'numerator')"/>
    <xsl:variable name="den" select="fl:kids($r, 'denominator')"/>
    <xsl:variable name="dl" select="fl:end($den, 'low')[normalize-space(fl:attr(., 'value')) != '']"/>
    <xsl:variable name="dh" select="fl:end($den, 'high')[normalize-space(fl:attr(., 'value')) != '']"/>
    <!-- A sign stands only beside a number, and that of a ratio is in both of its parts. -->
    <xsl:variable name="nl" select="if (exists($dl)) then fl:end($num, 'low')[normalize-space(fl:attr(., 'value')) != ''] else ()"/>
    <xsl:variable name="nh" select="if (exists($dh)) then fl:end($num, 'high')[normalize-space(fl:attr(., 'value')) != ''] else ()"/>
    <xsl:variable name="eq" select="if (fl:inclusive($low) or fl:inclusive($high) or fl:inclusive($nh) or fl:inclusive($nl)) then '=' else ''"/>
    <xsl:choose>
      <xsl:when test="empty($r)"><xsl:sequence select="''"/></xsl:when>
      <xsl:when test="fu:half-ratio($r)"><xsl:sequence select="fl:refuse('a ratio without a limit that can be read')"/></xsl:when>
      <xsl:when test="exists($low) and exists($high)">
        <xsl:sequence select="(fl:first-attr($low, 'value'), '')[1] || $after-low || ' - ' || (fl:first-attr($high, 'value'), '')[1]"/>
      </xsl:when>
      <xsl:when test="(exists($low) and empty($high)) or (exists($nl) and empty($nh))">
        <xsl:sequence select="' &gt;' || (if (fl:inclusive($low) or fl:inclusive($nh) or fl:inclusive($nl)) then '=' else '')
                              || (if (exists($low)) then (fl:first-attr($low, 'value'), '')[1] else '')
                              || (if (exists($nl) and exists($dl)) then (fl:first-attr($nl, 'value'), '')[1] || ':' || (fl:first-attr($dl, 'value'), '')[1] else '')"/>
      </xsl:when>
      <xsl:when test="(empty($low) and exists($high)) or (empty($nl) and exists($nh))">
        <xsl:sequence select="' &lt;' || (if (fl:inclusive($high) or fl:inclusive($nh) or fl:inclusive($nl)) then '=' else '')
                              || (if (exists($high)) then (fl:first-attr($high, 'value'), '')[1] else '')
                              || (if (exists($nh) and exists($dh)) then (fl:first-attr($nh, 'value'), '')[1] || ':' || (fl:first-attr($dh, 'value'), '')[1] else '')"/>
      </xsl:when>
      <xsl:when test="exists($num) and exists($den) and ($num, $den) ! normalize-space(fl:attr(., 'value')) != ''">
        <xsl:sequence select="(fl:first-attr($num, 'value'), '')[1] || ':' || (fl:first-attr($den, 'value'), '')[1]"/>
      </xsl:when>
      <xsl:when test="exists(fl:attr($r, 'displayName'))"><xsl:sequence select="fl:attr($r, 'displayName')"/></xsl:when>
      <xsl:when test="exists(fl:kids($r, 'text'))"><xsl:sequence select="fl:first-text(fl:kids($r, 'text'))"/></xsl:when>
      <!-- The page shows a text only with the type ED, so a result stands beside an empty cell. -->
      <xsl:when test="fl:type-is($r, 'ED') or fl:written($r)"><xsl:sequence select="fl:text($r)"/></xsl:when>
      <xsl:otherwise><xsl:sequence select="''"/></xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <!-- referenceValue2: the reference cell for the observation ranges the level reads, beside this unit of a result. -->
  <xsl:function name="fl:reference" as="xs:string">
    <xsl:param name="ranges" as="element()*"/>
    <xsl:param name="beside" as="xs:string"/>
    <xsl:variable name="range" select="fl:single($ranges, 'reference ranges')"/>
    <!-- Half a ratio has the words after what else the reference says; alone, it is refused here. -->
    <xsl:variable name="text" select="(fl:first-text(fl:kids($range, 'text')), '')[1]"/>
    <xsl:variable name="readable" select="fu:readable(fl:kids($range, 'value'))"/>
    <xsl:variable name="value" select="if (normalize-space($text) != '' and exists($readable) and (every $r in $readable satisfies fu:half-ratio($r))) then ''
        else fl:reference-value(fl:single($readable, 'reference values'), $beside)"/>
    <xsl:sequence select="$value || (if ($value != '') then '&#10;' else '') || $text"/>
  </xsl:function>

  <!--
    checkValue: whether a result is normal against the reference values the level reads. Where the script's answer
    comes from comparing text or NaN in a way that misreports the result, refused.
  -->
  <xsl:function name="fl:normal" as="xs:boolean">
    <xsl:param name="refs" as="element()*"/>
    <xsl:param name="v" as="element()?"/>
    <!-- "3.5 - 7.5" in one text has bounds like any other reference (HTML policy rule 28). -->
    <xsl:variable name="ref" as="element()?" select="fu:read-reference(fl:single($refs, 'reference values'), $v)"/>
    <xsl:variable name="low" select="fl:end($ref, 'low')"/>
    <xsl:variable name="high" select="fl:end($ref, 'high')"/>
    <xsl:variable name="rnum" select="fl:kids($ref, 'numerator')"/>
    <xsl:variable name="rden" select="fl:kids($ref, 'denominator')"/>
    <xsl:variable name="vden" select="fl:kids($v, 'denominator')"/>
    <xsl:choose>
      <!-- One that says nothing, as with a nullFlavor alone, is none (decided 2026-12-23). The page marks the result. -->
      <xsl:when test="not(fl:says($ref))"><xsl:sequence select="true()"/></xsl:when>
      <xsl:otherwise>
        <!-- Correction row 17: a plain number written as text is compared like any other result. -->
        <xsl:variable name="plain" select="fl:plain($v) and fl:measured($ref)"/>
        <xsl:variable name="value" select="if ($plain) then translate(fl:trim(fl:text($v)), ',', '.') else fl:result-value($v)"/>
        <xsl:variable name="candidates" select="if ($plain) then $value else (if (fl:first-has($v, 'value')) then fl:first-attr($v, 'value') else (),
            if (fl:first-has(fl:end($v, 'low'), 'value')) then fl:first-attr(fl:end($v, 'low'), 'value') else (),
            if (fl:first-has(fl:end($v, 'high'), 'value')) then fl:first-attr(fl:end($v, 'high'), 'value') else ())"/>
        <xsl:choose>
          <xsl:when test="fl:type-is($v, 'ED') and not($plain)"><xsl:sequence select="true()"/></xsl:when>
          <!-- Correction row 15: the page compares the bare numbers of two units. -->
          <xsl:when test="fl:in-words($ref) and fl:says($v) or fl:beside-known(fl:single($refs, 'reference values'), $v) != ''"><xsl:sequence select="true()"/></xsl:when>
          <!-- Bounds as a result, also with one end alone, are certainly inside or outside (provisional, 2026-12-26). -->
          <xsl:when test="exists(fl:place($ref, $v))"><xsl:sequence select="fl:place($ref, $v) = 'inside'"/></xsl:when>
          <xsl:when test="exists($low) and exists($high)">
            <xsl:variable name="lo" select="(fl:first-attr($low, 'value'), '')[1]"/>
            <xsl:variable name="hi" select="(fl:first-attr($high, 'value'), '')[1]"/>
            <!-- Correction: at an inclusive bound, equal as numbers ("3.50" at "3.5"); the page compares text. -->
            <xsl:variable name="numeric" select="$plain or exists(fl:attr($v, 'value'))"/>
            <xsl:variable name="n" select="fl:compared-number($value, $numeric)"/>
            <xsl:variable name="l" select="fl:compared-number($lo, $numeric)"/>
            <xsl:variable name="h" select="fl:compared-number($hi, $numeric)"/>
            <xsl:sequence select="($l lt $n and $n lt $h)
                                  or (fl:inclusive($low) and fl:at-bound($lo, $value))
                                  or (fl:inclusive($high) and fl:at-bound($hi, $value))"/>
          </xsl:when>
          <xsl:when test="exists($low) and empty($high)">
            <xsl:variable name="lo" select="(fl:first-attr($low, 'value'), '')[1]"/>
            <xsl:variable name="n" select="fl:lowest($candidates)"/>
            <xsl:sequence select="fl:compared-number($lo, exists($candidates)) lt $n or (fl:inclusive($low) and fl:eq-num($lo, $n))"/>
          </xsl:when>
          <xsl:when test="empty($low) and exists($high)">
            <xsl:variable name="hi" select="(fl:first-attr($high, 'value'), '')[1]"/>
            <xsl:variable name="n" select="fl:highest($candidates)"/>
            <xsl:sequence select="fl:compared-number($hi, exists($candidates)) gt $n or (fl:inclusive($high) and fl:eq-num($hi, $n))"/>
          </xsl:when>
          <xsl:when test="(exists(fl:end($rnum, 'high')) and exists(fl:end($rden, 'high')))
                          or (exists(fl:end($rnum, 'low')) and exists(fl:end($rden, 'low')))
                          or (fl:first-has($rnum, 'value') and fl:first-has($rden, 'value'))">
            <xsl:if test="exists(fl:end($vden, 'low')) and exists(fl:end($vden, 'high'))">
              <xsl:sequence select="fl:refuse('an interval ratio result is compared as text')"/>
            </xsl:if>
            <xsl:variable name="dv" select="fl:first-attr($vden, 'value')"/>
            <xsl:choose>
              <xsl:when test="empty($dv) and (exists(fl:end($vden, 'high')) or exists(fl:end($vden, 'low')))">
                <!-- A ratio result given as a bound ("<=1:40"): the page compares NaN and flags it. Correction. -->
                <xsl:sequence select="fl:ratio-bound-normal($v, $rnum, $rden)"/>
              </xsl:when>
              <xsl:when test="empty($dv)">
                <xsl:sequence select="fl:refuse('a ratio result without a denominator value is compared as NaN')"/>
              </xsl:when>
              <xsl:when test="exists(fl:end($rnum, 'high')) and exists(fl:end($rden, 'high'))">
                <xsl:variable name="rd" select="(fl:first-attr(fl:end($rden, 'high'), 'value'), '')[1]"/>
                <xsl:sequence select="fl:compared-number($dv, true()) lt fl:compared-number($rd, true()) or (fl:inclusive(fl:end($rnum, 'high')) and fl:at-bound($rd, $dv))"/>
              </xsl:when>
              <xsl:when test="exists(fl:end($rnum, 'low')) and exists(fl:end($rden, 'low'))">
                <xsl:variable name="rd" select="(fl:first-attr(fl:end($rden, 'low'), 'value'), '')[1]"/>
                <xsl:sequence select="fl:compared-number($dv, true()) gt fl:compared-number($rd, true()) or (fl:inclusive(fl:end($rnum, 'low')) and fl:at-bound($rd, $dv))"/>
              </xsl:when>
              <xsl:otherwise>
                <xsl:sequence select="fl:compared-number($dv, true()) lt fl:compared-number(fl:first-attr($rden, 'value'), true())"/>
              </xsl:otherwise>
            </xsl:choose>
          </xsl:when>
          <!-- No limit at all is known. -->
          <xsl:when test="fu:unknown-limit($ref) and empty(($low, $high))"><xsl:sequence select="true()"/></xsl:when>
          <xsl:when test="exists(fl:attr($ref, 'code')) and exists(fl:attr($v, 'code'))">
            <xsl:sequence select="fl:attr($ref, 'code') = fl:attr($v, 'code')"/>
          </xsl:when>
          <xsl:when test="fl:text($ref) != ''">
            <xsl:sequence select="$value = fl:text($ref)"/>
          </xsl:when>
          <xsl:otherwise><xsl:sequence select="false()"/></xsl:otherwise>
        </xsl:choose>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <!-- A bound value as a decimal, for the corrections that compare bounds; anything else is refused. -->
  <xsl:function name="fl:dec" as="xs:decimal">
    <xsl:param name="bound" as="element()*"/>
    <xsl:variable name="s" select="normalize-space((fl:first-attr($bound, 'value'), '')[1])"/>
    <xsl:sequence select="if ($s castable as xs:decimal) then xs:decimal($s) else fl:refuse('a bound that is not a plain number')"/>
  </xsl:function>

  <!--
    Correction: where bounds as a result lie beside their reference, as fu:place says: normal when "inside", flagged as on
    the page when "outside", and with '' fl:beside says that it is not compared (product owner, 2026-12-24; the bounds provisional, 2026-12-26).
    Beside two bounds one without a number that can be read is refused.
  -->
  <xsl:function name="fl:place" as="xs:string?">
    <xsl:param name="ref" as="element()?"/>
    <xsl:param name="v" as="element()?"/>
    <xsl:variable name="bounds" select="if (fl:interval-beside-range($ref, $v)) then ($ref, $v)/(fl:end(., 'low'), fl:end(., 'high')) else ()"/>
    <xsl:sequence select="if (exists($bounds[not(normalize-space(fl:attr(., 'value')) castable as xs:decimal)])) then fl:refuse('a bound that is not a plain number') else fu:place($ref, $v)"/>
  </xsl:function>

  <!--
    Correction: a ratio result given as a bound ("<=1:40": numerator and denominator high, or both low) against a
    reference bound of the same direction. As the script reads a titre, the denominator is the value: normal when every
    value the result allows is within the reference. A reference bound the other way, or a plain reference ratio, is
    refused.
  -->
  <xsl:function name="fl:ratio-bound-normal" as="xs:boolean">
    <xsl:param name="v" as="element()"/>
    <xsl:param name="rnum" as="element()*"/>
    <xsl:param name="rden" as="element()*"/>
    <xsl:variable name="vnum" select="fl:kids($v, 'numerator')"/>
    <xsl:variable name="vden" select="fl:kids($v, 'denominator')"/>
    <xsl:variable name="way" select="if (exists(fl:end($vnum, 'high')) and exists(fl:end($vden, 'high'))) then 'high'
        else if (exists(fl:end($vnum, 'low')) and exists(fl:end($vden, 'low'))) then 'low' else ''"/>
    <xsl:variable name="ref-way" select="if (exists(fl:end($rnum, 'high')) and exists(fl:end($rden, 'high'))) then 'high'
        else if (exists(fl:end($rnum, 'low')) and exists(fl:end($rden, 'low'))) then 'low' else ''"/>
    <xsl:if test="$way = '' or $way != $ref-way">
      <xsl:sequence select="fl:refuse('a ratio bound result against a reference that is not a bound the same way')"/>
    </xsl:if>
    <xsl:variable name="d" select="fl:dec(fl:kids($vden, $way))"/>
    <xsl:variable name="rd" select="fl:dec(fl:kids($rden, $way))"/>
    <xsl:variable name="incl" select="fl:inclusive(fl:kids($vnum, $way))"/>
    <xsl:variable name="ref-incl" select="fl:inclusive(fl:kids($rnum, $way))"/>
    <xsl:sequence select="(if ($way = 'high') then $d lt $rd else $d gt $rd) or ($d = $rd and ($ref-incl or not($incl)))"/>
  </xsl:function>

  <!-- ===== Levels ===== -->

  <!--
    The status of an analysis. What was withdrawn with all in it is not valid in any part, so the analyses in it are
    nullified too (product owner, 2026-12-23). The page says so for the outer one alone.
  -->
  <xsl:function name="fl:status" as="xs:string">
    <xsl:param name="a" as="element()"/>
    <xsl:sequence select="if ($a/ancestor-or-self::* ! fl:own-status(.) = 'nullified') then 'nullified' else fl:own-status($a)"/>
  </xsl:function>

  <!-- As StrictDenied reads it: in any case of letters, without the spaces and invisible characters in it. Withdrawn when one of several says so, else stopped when one does; the words stand for a cancelled one. -->
  <xsl:function name="fl:own-status" as="xs:string">
    <xsl:param name="a" as="element()"/>
    <xsl:variable name="all" select="fl:kids($a, 'statusCode') ! lower-case(replace(string(fl:attr(., 'code')), '[\s\p{Z}\p{Cf}]', ''))"/>
    <xsl:sequence select="if ($all = 'nullified') then 'nullified' else if ($all = 'cancelled') then 'cancelled' else if ($all = 'aborted') then 'aborted' else ($all[. != ''], '')[1]"/>
  </xsl:function>

  <!--
    Whether a result was broken off by its own status, in an analysis that was not. It says so in place of its value, as the
    analysis does (product owner, 2026-12-23), without a mark (2026-12-24); the results beside it stay. The published samples
    keep a result in an observation of its own inside another one without a name, whose status counts for it too. A
    parameter has a name and says it itself.
  -->
  <xsl:function name="fl:broken-off" as="xs:boolean">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="exists($v) and ($v/.. | $v/ancestor::*[local-name() = 'observation'][fl:kids(., 'code')[fl:attr(., 'code') = 'ANA']]) ! fl:own-status(.) = 'aborted'"/>
  </xsl:function>
  <xsl:function name="fl:told-value" as="xs:string">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="if (fl:broken-off($v)) then $fl:STATUS('aborted') else fl:result-value($v)"/>
  </xsl:function>

  <xsl:function name="fl:ana" as="element()*">
    <xsl:param name="a" as="element()"/>
    <xsl:sequence select="fl:path($a, 'entryRelationship/observation')[fl:kids(., 'code')[fl:attr(., 'code') = 'ANA']]"/>
  </xsl:function>

  <xsl:function name="fl:bold" as="xs:boolean">
    <xsl:param name="v" as="element()"/>
    <xsl:sequence select="starts-with((fl:attr($v, 'codeSystem'), '')[1], '1.3.6.1.4.1.28284.6.2.1.267.')
                          or starts-with((fl:first-attr(fl:kids($v, 'translation'), 'codeSystem'), '')[1], '1.3.6.1.4.1.28284.6.2.1.267.')"/>
  </xsl:function>

  <!-- The observations one level deeper, where the document may keep a result, its reference and its remarks. -->
  <xsl:function name="fl:inner" as="element()*">
    <xsl:param name="a" as="element()*"/>
    <xsl:sequence select="fl:path($a, 'entryRelationship/observation')"/>
  </xsl:function>

  <xsl:function name="fl:ranges" as="element()*">
    <xsl:param name="a" as="element()*"/>
    <xsl:sequence select="fl:path($a, 'referenceRange/observationRange')"/>
  </xsl:function>

  <!-- The results an observation holds: its values that say something. A null value is none, unless it has a name. -->
  <xsl:function name="fl:said" as="element()*">
    <xsl:param name="a" as="element()*"/>
    <xsl:sequence select="fl:kids($a, 'value')[fl:says(.)]"/>
  </xsl:function>

  <!--
    Whether these observations have a place for a result and nothing in it: the page leaves the cell empty, as if there
    were no such result, or writes a bare ":". One that was stopped or cancelled says that instead.
  -->
  <xsl:function name="fl:empty-result" as="xs:boolean">
    <xsl:param name="holders" as="element()*"/>
    <xsl:param name="status" as="xs:string"/>
    <xsl:variable name="values" select="fl:kids($holders, 'value')"/>
    <xsl:sequence select="exists($values) and empty(fl:said($holders)) and not(map:contains($fl:STATUS, $status)) and not($values ! fl:broken-off(.) = true())"/>
  </xsl:function>

  <!--
    Whether it is certain that they have none: no other reason and no text beside the empty value, and neither of these on
    another level of the same parameter, which no cell shows.
  -->
  <xsl:function name="fl:not-recorded" as="xs:boolean">
    <xsl:param name="holders" as="element()*"/>
    <xsl:sequence select="not(($holders, $holders/ancestor::urn:observation, $holders//urn:observation)/self::*[fu:says-more(fl:kids(., 'value'))])"/>
  </xsl:function>

  <xsl:function name="fl:says" as="xs:boolean">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="exists($v) and (normalize-space($v) != ''
        or $v/descendant-or-self::*/(@value, @code, @displayName) ! normalize-space(.) != '')"/>
  </xsl:function>

  <!--
    Whether a result is a number written as text. A comma is read as a point, but not in "1,234", which can mean a
    thousand: three digits after it, and before it anything but 0.
  -->
  <xsl:function name="fl:plain" as="xs:boolean">
    <xsl:param name="v" as="element()?"/>
    <xsl:variable name="text" select="if (fl:written($v)) then fl:trim(fl:text($v)) else ''"/>
    <xsl:sequence select="matches($text, '^[+\-]?[0-9]+([.,][0-9]+)?$')
        and not(matches($text, ',[0-9]{3}$') and not(matches($text, '^[+\-]?0,')))"/>
  </xsl:function>

  <!-- Whether it is another text with a digit in it, such as "<5" or "1 000", which cannot be compared with a number. -->
  <xsl:function name="fl:inexact" as="xs:boolean">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="fl:written($v) and matches(fl:text($v), '[0-9]') and not(fl:plain($v))"/>
  </xsl:function>

  <!--
    The reference that the observation of a result gives as a text alone, when it says something else than this reference
    of another observation. It is the one that belongs to the result, and nothing is compared with it.
  -->
  <xsl:function name="fl:own-texts" as="element()*">
    <xsl:param name="reference" as="element()?"/>
    <xsl:param name="v" as="element()?"/>
    <xsl:variable name="own" select="fl:ranges($v/..)"/>
    <xsl:variable name="units" select="($v/.., $reference/..)/fl:kids(., 'value')/descendant-or-self::*/@unit/string()"/>
    <xsl:variable name="texts" select="if (exists($own ! fl:said(.)) or $own intersect $reference/..) then () else fl:kids($own, 'text')[matches(., '[0-9]')]"/>
    <xsl:sequence select="if (exists($reference) and exists($texts) and fl:says($v)
        and string-join($texts ! fu:reference-key(fu:without-unit(., $units)), '|') != fu:reference-key(fu:without-unit($reference, $units))) then $texts else ()"/>
  </xsl:function>

  <!--
    What stands after a result that is not compared with this reference, or '' for one that is. One that the known limit
    does not mark is not compared either when the reference has another one that is not known.
  -->
  <xsl:function name="fl:beside" as="xs:string">
    <xsl:param name="reference" as="element()?"/>
    <xsl:param name="v" as="element()?"/>
    <xsl:variable name="known" select="fl:beside-known($reference, $v)"/>
    <xsl:sequence select="if ($known = '' and fl:says($v) and (fu:unknown-limit($reference) or fl:beside-half($reference, $v)) and fl:normal($reference, $v)) then $fl:uncompared else $known"/>
  </xsl:function>

  <!-- Whether half a ratio stands beside this reference, or in place of one: a limit that nobody can read. -->
  <xsl:function name="fl:beside-half" as="xs:boolean">
    <xsl:param name="reference" as="element()?"/>
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="exists(fl:kids(fl:ranges(if (exists($reference)) then $reference/../../.. else ($v/.., $v/../../..)), 'value')[fu:half-ratio(.)])"/>
  </xsl:function>

  <!-- The ranges to read: without those that have half a ratio alone, unless there is no other. -->
  <xsl:function name="fl:readable" as="element()*">
    <xsl:param name="ranges" as="element()*"/>
    <xsl:variable name="halves" select="$ranges[exists(fl:kids(., 'value')[fu:half-ratio(.)])]"/>
    <!-- An empty range beside half a ratio is no other one. -->
    <xsl:variable name="others" select="$ranges[exists(fl:kids(., 'value')[not(fu:half-ratio(.))][fu:says(.)])
        or normalize-space((fl:first-text(fl:kids(., 'text')), '')[1]) != '']"/>
    <xsl:sequence select="if (empty($halves)) then $ranges else if (exists($others)) then $others else $halves[1]"/>
  </xsl:function>

  <xsl:function name="fl:beside-known" as="xs:string">
    <xsl:param name="reference" as="element()?"/>
    <xsl:param name="v" as="element()?"/>
    <xsl:variable name="ref" as="element()?" select="fu:read-reference($reference, $v)"/>
    <xsl:sequence select="if (fl:other-units($ref, $v)) then $fl:other-unit
        else if (fl:says($v) and fu:beside-told($v) or fl:says($v) and fu:other-range(if (exists($reference)) then $reference/.. else fl:ranges(($v/.., $v/../../..)))
          or exists(fl:own-texts($reference, $v)) or fl:says($v) and fl:in-words($ref) and not(fl:written($v) and not(matches(fl:text($v), '[0-9]'))) or fl:inexact($v) and exists($ref) and fl:measured($ref)
          or fu:number-beside-words($ref, $v) or fu:words-beside-number($ref, $v) or fl:place($ref, $v) = '') then $fl:uncompared else ''"/>
  </xsl:function>

  <!-- Whether a result is given as bounds and its reference has two of them. -->
  <xsl:function name="fl:interval-beside-range" as="xs:boolean">
    <xsl:param name="ref" as="element()?"/>
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="exists(fl:end($ref, 'low')) and exists(fl:end($ref, 'high')) and exists((fl:end($v, 'low'), fl:end($v, 'high')))
        and empty($v/@*[name() = ('value', 'displayName', 'code')])"/>
  </xsl:function>

  <!--
    Whether a reference is written as text and holds a number. When fu:read-reference has left it so, because it is not
    certain what it means, nothing is compared with it.
  -->
  <xsl:function name="fl:in-words" as="xs:boolean">
    <xsl:param name="ref" as="element()?"/>
    <xsl:sequence select="exists($ref) and not(fl:measured($ref)) and matches($ref, '[0-9]')"/>
  </xsl:function>

  <!-- Whether a result is given as text. -->
  <xsl:function name="fl:written" as="xs:boolean">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="exists($v) and empty($v/*) and normalize-space($v) != ''
        and empty((fl:attr($v, 'value'), fl:attr($v, 'displayName'), fl:attr($v, 'code')))"/>
  </xsl:function>

  <!-- Whether a result is given as text or by a code, which have no place for a unit. -->
  <xsl:function name="fl:worded" as="xs:boolean">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="fl:written($v) or exists((fl:attr($v, 'displayName'), fl:attr($v, 'code'))) and empty(fl:attr($v, 'value'))"/>
  </xsl:function>

  <!-- Whether a value has something of a measured quantity: by itself, as a bound or in a ratio. -->
  <xsl:function name="fl:measured" as="xs:boolean">
    <xsl:param name="v" as="element()"/>
    <xsl:sequence select="exists($v/descendant-or-self::*[normalize-space(@value) != ''])"/>
  </xsl:function>

  <!--
    The values of an observation that only give the unit of a result written as text, as in the published samples:
    <value xsi:type="ED">21.0</value><value xsi:type="PQ" unit="%"/>, or of a coded one or a number without a unit. They
    are no results, also with the unit "1".
  -->
  <xsl:function name="fl:unit-holders" as="element()*">
    <xsl:param name="a" as="element()?"/>
    <xsl:sequence select="if (exists(fl:said($a)))
        then (fl:kids($a, 'value') except fl:said($a))[fl:attr(., 'unit')] else ()"/>
  </xsl:function>

  <!-- The values of these observations that stand for a result. -->
  <xsl:function name="fl:values" as="element()*">
    <xsl:param name="a" as="element()*"/>
    <xsl:sequence select="fl:kids($a, 'value') except $a ! fl:unit-holders(.)"/>
  </xsl:function>

  <xsl:function name="fl:trim" as="xs:string">
    <xsl:param name="s" as="xs:string?"/>
    <xsl:sequence select="replace(string($s), '^\s+|\s+$', '')"/>
  </xsl:function>

  <!-- "1" means that there is no unit. -->
  <xsl:function name="fl:no-unit" as="xs:boolean">
    <xsl:param name="unit" as="xs:string"/>
    <xsl:sequence select="fl:trim($unit) = ('', '1')"/>
  </xsl:function>

  <!-- The unit an element has itself, or for a result written as text the one given beside it; '' for none. -->
  <xsl:function name="fl:own-unit" as="xs:string">
    <xsl:param name="e" as="element()?"/>
    <xsl:variable name="own" select="fl:trim(fl:attr($e, 'unit'))"/>
    <xsl:variable name="holders" select="if (fl:no-unit($own) and (fl:worded($e) or $e[fl:is(., 'value')] ! fl:measured(.)))
        then fl:unit-holders($e/..)[not(fl:no-unit(fl:attr(., 'unit')))] else ()"/>
    <xsl:sequence select="
        if (count(distinct-values($holders ! fl:trim(fl:attr(., 'unit')))) gt 1) then fl:refuse('several lab results where the script reads one')
        else if (exists($holders)) then fl:trim(fl:attr($holders[1], 'unit'))
        else if (fl:no-unit($own)) then '' else $own"/>
  </xsl:function>

  <xsl:function name="fl:ratio" as="xs:boolean">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="exists((fl:kids($v, 'numerator'), fl:kids($v, 'denominator')))"/>
  </xsl:function>

  <!--
    The unit of each bound of a value, a numerator or a denominator, or of itself when it has none: that of the bound,
    else of the element that holds it, else of the other bound.
  -->
  <xsl:function name="fl:ends" as="xs:string*">
    <xsl:param name="e" as="element()?"/>
    <xsl:variable name="bounds" select="(fl:kids($e, 'low'), fl:kids($e, 'high'))"/>
    <xsl:variable name="own" select="fl:own-unit($e)"/>
    <xsl:sequence select="if (empty($bounds)) then $own
        else for $bound in $bounds return ((fl:own-unit($bound), $own, $bounds ! fl:own-unit(.))[. != ''], '')[1]"/>
  </xsl:function>

  <!-- The unit of a value in words: of a ratio both, with "1" for a part without one; of two bounds each, if they differ. -->
  <xsl:function name="fl:unit-of" as="xs:string">
    <xsl:param name="v" as="element()?"/>
    <xsl:variable name="parts" select="if (fl:ratio($v)) then ('numerator', 'denominator') ! (fl:kids($v, .)[1] ! fl:unit-of(.), '')[1] else ()"/>
    <xsl:sequence select="if (exists($parts)) then (if ($parts != '') then string-join($parts ! (if (. = '') then '1' else .), ' / ') else '')
        else string-join(distinct-values(fl:ends($v)), ' - ')"/>
  </xsl:function>

  <!--
    The unit of a result as the document writes it; none is another unit than any. The page finds only one that stands
    on the value itself, and leaves the cell of an interval or a ratio empty that has it on its parts (row 15).
  -->
  <xsl:function name="fl:unit" as="xs:string">
    <xsl:param name="v" as="element()?"/>
    <xsl:variable name="written" select="(fl:attr($v, 'unit'), '')[1]"/>
    <xsl:sequence select="if (normalize-space($written) != '') then $written else (fl:unit-of($v)[. != ''], if (fl:worded($v) and fl:one($v)) then '1' else (), $written)[1]"/>
  </xsl:function>

  <!-- The unit cell: as the page finds it, else the unit of the results in the row. -->
  <xsl:function name="fl:unit-cell" as="xs:string">
    <xsl:param name="published" as="xs:string"/>
    <xsl:param name="results" as="element()*"/>
    <xsl:sequence select="if (normalize-space($published) != '') then $published
        else (($results ! fl:unit(.))[normalize-space(.) != ''], $published)[1]"/>
  </xsl:function>

  <!--
    A unit in one spelling, to decide only whether numbers are compared; the page shows each as it is written. These
    differences do not count (decided by the owner, 2026-12-22): white space around a unit and beside a division sign;
    letter case, so also "G/L" and "g/L", which the page compares; the ways to write a power of ten, a division sign,
    "micro", mercury, degrees Celsius and the international unit; and "1/min" for "/min". Any other pair is two units. A
    new spelling needs an example from a document. "RÜ" and "TÜ" wait for the clinical owner.
  -->
  <xsl:function name="fl:spelled" as="xs:string">
    <!-- As fl:own-unit gives it, without white space around it. -->
    <xsl:param name="unit" as="xs:string"/>
    <xsl:variable name="small" select="replace(translate(lower-case($unit), '&#x2044;&#x2215;', '//'), '\s*/\s*', '/')"/>
    <xsl:variable name="raised" select="'^[x*×]?10([⁺⁻]?[⁰¹²³⁴⁵⁶⁷⁸⁹]+)(.*)$'"/>
    <xsl:variable name="power" select="if (matches($small, $raised))
        then '10*' || translate(replace($small, $raised, '$1'), '⁺⁻⁰¹²³⁴⁵⁶⁷⁸⁹', '+-0123456789') || replace($small, $raised, '$2')
        else replace($small, '^[x*×]?10[*^e]([+\-]?[0-9])', '10*$1')"/>
    <xsl:variable name="parts" select="tokenize($power, '/') ! replace(., '[&#xB5;&#x3BC;](\p{L}|\[)', 'u$1') ! replace(., '^mcg$', 'ug')
        ! replace(., '^cel$', '°c') ! replace(., 'mm\[hg\]', 'mmhg') ! replace(., '\[iu\]', 'iu')"/>
    <xsl:sequence select="replace(string-join($parts, '/'), '^1/', '/')"/>
  </xsl:function>

  <!--
    Correction row 15: whether a result and its reference are in two units, so that their numbers are not compared. The
    page compares them as if they were in one. Where one has no unit they are compared, as on the page. When the two
    bounds of either have different units, nobody can say what the result is compared with: refused.
  -->
  <xsl:function name="fl:other-units" as="xs:boolean">
    <xsl:param name="ref" as="element()?"/>
    <xsl:param name="v" as="element()?"/>
    <xsl:variable name="parts" select="function($e as element()) as element()* {
        if (fl:ratio($e)) then (fl:kids($e, 'numerator')[1], fl:kids($e, 'denominator')[1]) else $e}"/>
    <xsl:choose>
      <xsl:when test="empty($ref) or empty($v) or not(fl:measured($ref)) or not(fl:measured($v) or fl:plain($v) or fl:inexact($v))">
        <xsl:sequence select="false()"/>
      </xsl:when>
      <xsl:when test="some $part in ($parts($ref), $parts($v)) satisfies count(distinct-values(fl:ends($part) ! fl:spelled(.))) gt 1">
        <xsl:sequence select="fl:refuse('bounds in two units')"/>
      </xsl:when>
      <xsl:when test="fl:ratio($ref) and fl:ratio($v)">
        <xsl:sequence select="some $part in ('numerator', 'denominator') satisfies
            fl:two-units(fl:kids($ref, $part)[1], fl:kids($v, $part)[1])"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:sequence select="fl:two-units($ref, $v)"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <!-- Of two values, two numerators or two denominators. -->
  <xsl:function name="fl:two-units" as="xs:boolean">
    <xsl:param name="one" as="element()?"/>
    <xsl:param name="other" as="element()?"/>
    <xsl:variable name="units" select="($one, $other) ! (if (fl:ratio(.)) then fl:unit-of(.) else fl:ends(.)[1])[. != '']"/>
    <xsl:sequence select="count(distinct-values($units ! fl:spelled(.))) gt 1
        or fl:number-beside($one, $other) or fl:number-beside($other, $one)"/>
  </xsl:function>

  <!--
    Whether the first has the unit "1" and the other a real one: a pure number is not compared with 3.5 - 7.5 mmol/L, as
    in the older tables (HTML policy rule 28). A unit that only names a pure number is none here.
  -->
  <xsl:function name="fl:number-beside" as="xs:boolean">
    <xsl:param name="number" as="element()?"/>
    <xsl:param name="other" as="element()?"/>
    <xsl:variable name="unit" select="fl:unit-of($other)"/>
    <xsl:sequence select="$unit != '' and not(fl:pure-number($unit)) and fl:one($number)"/>
  </xsl:function>

  <xsl:function name="fl:pure-number" as="xs:boolean">
    <xsl:param name="unit" as="xs:string"/>
    <xsl:sequence select="matches($unit, '^(\{[^{}]*\}|INR|pH|\[pH\])$', 'i')"/>
  </xsl:function>

  <!-- Whether a value has the unit "1" and no other, itself, on a bound or in the value beside a text. -->
  <xsl:function name="fl:one" as="xs:boolean">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="exists($v) and fl:unit-of($v) = ''
        and ($v, fl:kids($v, 'low'), fl:kids($v, 'high'), $v[fl:is(., 'value')]/.. ! fl:unit-holders(.)) ! fl:trim(fl:attr(., 'unit')) = '1'"/>
  </xsl:function>

  <!-- Whether a value gives a number: by itself, as a bound or in a ratio. -->
  <xsl:function name="fl:has-number" as="xs:boolean">
    <xsl:param name="v" as="element()"/>
    <xsl:sequence select="some $n in $v/descendant-or-self::*/@value satisfies string(fl:pf($n)) != 'NaN'"/>
  </xsl:function>

  <!--
    Whether a reference has something to compare these results with: a value that is neither empty nor null, and for a
    number one that gives a number or a text with one, which has the last word also when nobody can tell what it means.
    One that has only another text, or nothing, must not stand in the way of the reference of
    the analysis: an abnormal result would lose its mark or its range, and a normal one would be marked.
  -->
  <xsl:function name="fl:compares" as="xs:boolean">
    <xsl:param name="range" as="element()"/>
    <xsl:param name="results" as="element()*"/>
    <xsl:sequence select="some $v in fl:said($range)[not(@nullFlavor)] satisfies
        (fl:has-number($v) or fl:in-words($v) or not(some $result in $results satisfies
            (fl:has-number($result) or fl:plain($result)) and not(fl:measured(fu:read-reference($v, $result)))))"/>
  </xsl:function>

  <!--
    Correction row 14: a result is compared with the reference of its own observation, and that reference stands beside
    it. The published script takes the references of a level by a path of their own. So it leaves an abnormal result
    one level deeper unmarked beside its reference, or compares a result with the reference of another one.

    The reference a row compares with, and shows: of the first of these sets of observations that has one to compare
    with, else of the first that says something, else of the first with a text where one has only a null value, else of the
    first with a value, else of the first that has any. For a number the second step finds a
    coded reference of the analysis ("negatiivne") round an empty one of the result.
  -->
  <xsl:function name="fl:compared" as="element()*">
    <xsl:param name="first" as="element()*"/>
    <xsl:param name="second" as="element()*"/>
    <xsl:param name="third" as="element()*"/>
    <xsl:param name="results" as="element()*"/>
    <xsl:variable name="number" select="fl:comparing($first, $second, $third, $results)"/>
    <xsl:variable name="any" select="if (exists($number)) then $number else fl:comparing($first, $second, $third, ())"/>
    <!-- A null value has nothing to show, and no result is compared with it. -->
    <xsl:variable name="null" select="(($first, $second, $third)[fl:kids(fl:ranges(.), 'value')])[1]"/>
    <xsl:variable name="text" select="(($first, $second, $third)[fl:kids(fl:ranges(.), 'text') ! normalize-space(.) != ''])[1]"/>
    <xsl:sequence select="if (exists($any)) then $any else if (exists($null)) then fl:ranges(($null[fl:kids(fl:ranges(.), 'text') ! normalize-space(.) != ''], $text, $null)[1])
        else fl:either(fl:ranges($first), fl:either(fl:ranges($second), fl:ranges($third)))"/>
  </xsl:function>

  <!-- The references of the first set that has one to compare these results with, or none. -->
  <xsl:function name="fl:comparing" as="element()*">
    <xsl:param name="first" as="element()*"/>
    <xsl:param name="second" as="element()*"/>
    <xsl:param name="third" as="element()*"/>
    <xsl:param name="results" as="element()*"/>
    <xsl:variable name="in" select="function($set as element()*) as element()* {
        fl:ranges($set[fl:ranges(.)[fl:compares(., $results)]])}"/>
    <xsl:sequence select="fl:either($in($first), fl:either($in($second), $in($third)))"/>
  </xsl:function>

  <!--
    The reference cell: the reference compared with, and any name or text the results' own observations give for theirs.
    Beside results that have another one of their own as a text, that one stands alone (HTML policy rule 28).
  -->
  <xsl:function name="fl:reference-cell" as="xs:string">
    <xsl:param name="ranges" as="element()*"/>
    <xsl:param name="results" as="element()*"/>
    <!-- The unit in the same row. -->
    <xsl:param name="unit" as="xs:string"/>
    <xsl:variable name="holders" select="$results/.."/>
    <!-- A result without a unit has not that of the reference, which then stands there. -->
    <xsl:variable name="shown" select="fl:reference($ranges, if (normalize-space($unit) = '' and $results ! fl:says(.) = true()) then '-' else $unit)"/>
    <xsl:variable name="texts" select="fl:notes((fl:ranges($holders) except $ranges) ! (fl:kids(., 'value')[1] ! (fl:attr(., 'displayName'), if (normalize-space(.) = '') then () else fl:text(.))[1],
         fl:first-text(fl:kids(., 'text'))))"/>
    <xsl:variable name="read" select="fl:single(fu:readable(fl:kids(fl:single($ranges, 'reference ranges'), 'value')), 'reference values')"/>
    <xsl:variable name="own" select="if (exists($results) and (every $v in $results satisfies exists(fl:own-texts($read, $v))))
        then fl:notes($results ! fl:own-texts($read, .) ! fl:first-text(.)) else ''"/>
    <xsl:sequence select="if ($own != '') then $own else $shown || (if ($texts = '' or $shown = '' or ends-with($shown, '&#10;')) then '' else '&#10;') || $texts"/>
  </xsl:function>

  <!-- What is said of the result of an observation. The text of $a itself stands with the name of its row. -->
  <xsl:function name="fl:remarks" as="xs:string">
    <xsl:param name="holder" as="element()"/>
    <xsl:param name="a" as="element()?"/>
    <xsl:sequence select="fl:notes((fl:note-text(fl:path($holder, 'interpretationCode/originalText')),
        if ($holder is $a) then () else fl:first-text(fl:kids($holder, 'text'))))"/>
  </xsl:function>

  <!--
    The results that get a row each, or none when one row is enough. $a holds the results or the observations that do;
    $holders are those with a result to show, in the order of the rows. One cell cannot say which of several units,
    references, remarks or days belongs to which result. So several results have a row each when their units differ, when an
    observation deeper than $a has a reference of its own, or when their remarks differ, as they do when only one has
    any, when they are of different days, or when their observations have different names. Results of one observation in one unit share a row, and the first of them stands for it.
  -->
  <xsl:function name="fl:parts" as="element()*">
    <xsl:param name="holders" as="element()*"/>
    <xsl:param name="a" as="element()?"/>
    <!-- Whose name the row has. -->
    <xsl:param name="named" as="element()"/>
    <xsl:variable name="with" select="$holders[exists(fl:said(.))]"/>
    <xsl:variable name="own" select="fl:ranges($with[not(. is $a)])[fl:compares(., ()) or normalize-space((fl:first-text(fl:kids(., 'text')), '')[1]) != '']"/>
    <xsl:sequence select="
        if (count(distinct-values(fl:said($with) ! fl:unit(.))) gt 1
            or count($with) gt 1 and (exists($own) or count(distinct-values($with ! fl:remarks(., $a))) gt 1
                or count(distinct-values($with ! fl:day-of(.))) gt 1
                or count(distinct-values($with ! normalize-space(fl:own-name($named, .)))) gt 1))
        then fl:rows($with) else ()"/>
  </xsl:function>

  <xsl:function name="fl:rows" as="element()*">
    <xsl:param name="holders" as="element()*"/>
    <xsl:sequence select="for $holder in $holders, $v in fl:said($holder)
        return $v[. is fl:said($holder)[exists(fl:ranges($holder)) or fl:unit(.) = fl:unit($v)][1]]"/>
  </xsl:function>

  <!--
    The results of a row of its own: those of its observation in its unit. One observation with results in several units
    and a reference is refused: nobody can say which result the reference belongs to.
  -->
  <xsl:function name="fl:results" as="element()*">
    <xsl:param name="part" as="element()"/>
    <xsl:variable name="said" select="fl:said($part/..)"/>
    <xsl:sequence select="if (exists(fl:ranges($part/..)) and exists($said[fl:unit(.) != fl:unit($part)]))
        then fl:refuse('several lab results where the script reads one') else $said[fl:unit(.) = fl:unit($part)]"/>
  </xsl:function>

  <!-- The observations deeper than $a that one row reads: all; or the one of its own result, with those without one. -->
  <xsl:function name="fl:deeper" as="element()*">
    <xsl:param name="a" as="element()*"/>
    <xsl:param name="part" as="element()?"/>
    <xsl:variable name="inner" select="fl:inner($a)"/>
    <xsl:sequence select="if (empty($part)) then $inner else $inner[. is $part/.. or empty(fl:said(.))]"/>
  </xsl:function>

  <!-- The sub-analyses of an analysis. Beside one written as a procedure the page leaves out those that are observations. -->
  <xsl:function name="fl:sub-analyses" as="element()*">
    <xsl:param name="p" as="element()"/>
    <xsl:sequence select="fl:path($p, 'entryRelationship/procedure')
        | fl:path($p, 'entryRelationship/observation')[fl:kids(., 'code')[not(fl:attr(., 'code') = 'ANA')]]"/>
  </xsl:function>

  <!-- What holds a result: an observation, or a procedure with a value. -->
  <xsl:function name="fl:holds" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="(fl:is($e, 'observation') or fl:is($e, 'procedure')) and exists(fl:said($e))"/>
  </xsl:function>

  <!-- What holds a result of an analysis that no row reads: one in an act, below the third level, or on a procedure that a
       row takes the name of alone. -->
  <xsl:function name="fl:elsewhere" as="element()*">
    <xsl:param name="p" as="element()"/>
    <xsl:variable name="second" select="fl:sub-analyses($p)"/>
    <xsl:variable name="top" select="fl:ana($p), $second"/>
    <xsl:sequence select="$p/descendant-or-self::*[fl:holds(.)] except ($top, fl:below(($top, fl:path($second, 'entryRelationship/procedure'))))"/>
  </xsl:function>

  <!-- Every observation below these. -->
  <xsl:function name="fl:below" as="element()*">
    <xsl:param name="set" as="element()*"/>
    <xsl:variable name="inner" select="fl:inner($set)"/>
    <xsl:sequence select="if (empty($inner)) then () else ($inner, fl:below($inner))"/>
  </xsl:function>

  <!-- Nothing; or refused, when a result stands below the observations a row reads and would be lost without a sign. -->
  <xsl:function name="fl:nothing-below" as="item()*">
    <xsl:param name="read" as="element()*"/>
    <xsl:sequence select="if (exists(fl:below($read)[fl:said(.)])) then fl:refuse('a result deeper than the script reads') else ()"/>
  </xsl:function>

  <!-- The name of a row: of its analysis, and of its own part when that has another one than the code of a result. -->
  <xsl:function name="fl:row-name" as="xs:string">
    <xsl:param name="a" as="element()"/>
    <xsl:param name="part" as="element()?"/>
    <!-- Several results share a row only when they have one name. The parts of an analysis have rows of their own. -->
    <!-- A procedure within an analysis has its result under any code. -->
    <xsl:variable name="read" select="if (not(fl:is($a, 'procedure'))) then $a else if (fl:is($a/.., 'entry')) then fl:ana($a) else fl:inner($a)"/>
    <xsl:variable name="own" select="(if (exists($part)) then fl:own-name($a, $part/..)
        else ($read | fl:inner($read))[exists(fl:said(.))] ! fl:own-name($a, .)[. != ''], '')[1]"/>
    <xsl:sequence select="(fl:first-attr(fl:kids($a, 'code'), 'displayName'), '')[1] || (if ($own = '') then '' else ': ' || $own)"/>
  </xsl:function>

  <!-- The name of an observation that holds a result of $a, when that has another one; else ''. -->
  <xsl:function name="fl:own-name" as="xs:string">
    <xsl:param name="a" as="element()"/>
    <xsl:param name="holder" as="element()"/>
    <xsl:variable name="own" select="if ($holder is $a) then ''
        else (fl:first-attr(fl:kids($holder, 'code')[not(fl:attr(., 'code') = 'ANA')], 'displayName'), '')[1]"/>
    <xsl:sequence select="if (normalize-space($own) = ('', normalize-space(fl:first-attr(fl:kids($a, 'code'), 'displayName')))) then '' else $own"/>
  </xsl:function>

  <!-- The texts of a row of its own: every one, once. The page draws no such row whose choice could be followed. -->
  <xsl:function name="fl:notes" as="xs:string">
    <xsl:param name="notes" as="xs:string*"/>
    <xsl:sequence select="string-join(distinct-values($notes[normalize-space(.) != '']), '&#10;')"/>
  </xsl:function>

  <!-- The texts of a shared row: as the page chooses; or all of them, when it would leave one out without a word. -->
  <!-- These observations with those below them that have no result: no other row has the text of one. -->
  <xsl:function name="fl:with-unread" as="element()*">
    <xsl:param name="told" as="element()*"/>
    <xsl:sequence select="$told, fl:below($told)[empty(fl:said(.))]"/>
  </xsl:function>
  <!-- Those of them whose text stands: one that is withdrawn gives way alone, and would take the row with it. -->
  <xsl:function name="fl:standing" as="element()*">
    <xsl:param name="told" as="element()*"/>
    <xsl:param name="path" as="xs:string"/>
    <xsl:variable name="live" select="$told[not(fu:no-fact(.))][fl:path(., $path) ! string(.) ! normalize-space(.) != '']"/>
    <xsl:sequence select="if (exists($live)) then $live else $told"/>
  </xsl:function>
  <!-- Whether a text of the row refers to nothing the page could show. $a is what the row is of. -->
  <xsl:function name="fl:lost-text" as="xs:boolean">
    <xsl:param name="a" as="element()"/>
    <xsl:variable name="top" select="$a, fl:ana($a)"/>
    <xsl:sequence select="($top, fl:below($top[not(. is $a and fl:is(., 'procedure') and exists(fl:ana($a)))])) ! fl:kids(., 'text') ! fs:points-nowhere(.) = true()"/>
  </xsl:function>
  <xsl:function name="fl:shared-notes" as="xs:string">
    <xsl:param name="published" as="xs:string"/>
    <xsl:param name="notes" as="xs:string*"/>
    <xsl:sequence select="if (count(distinct-values($notes[normalize-space(.) != ''])) gt 1 or normalize-space($published) = '') then fl:notes($notes) else $published"/>
  </xsl:function>

  <!--
    What stands after a result: as above; or, where its reference cannot be shown, that it was not compared. One without a
    word would read as normal. A result that was broken off has its own word.
  -->
  <xsl:function name="fl:beside-shown" as="xs:string">
    <xsl:param name="reference" as="xs:string?"/>
    <xsl:param name="refs" as="element()*"/>
    <xsl:param name="v" as="element()"/>
    <xsl:sequence select="if (fl:broken-off($v)) then '' else if (empty($reference) and fl:says($v)) then $fl:uncompared else fl:beside($refs, $v)"/>
  </xsl:function>

  <!-- Whether a result has no mark. Beside a reference that cannot be shown nobody could check one. -->
  <xsl:function name="fl:unmarked" as="xs:boolean">
    <xsl:param name="reference" as="xs:string?"/>
    <xsl:param name="refs" as="element()*"/>
    <xsl:param name="v" as="element()"/>
    <xsl:sequence select="fl:broken-off($v) or empty($reference) or fl:normal($refs, $v)"/>
  </xsl:function>

  <!-- The fields every level shares. A reference or a time that cannot be shown is missing here. -->
  <xsl:template name="fl:common">
    <xsl:param name="a" as="element()"/>
    <xsl:param name="level" as="xs:integer"/>
    <xsl:param name="unit" as="xs:string"/>
    <xsl:param name="reference" as="xs:string?"/>
    <!-- Whether it has half a ratio, which gets the words after what else it says. -->
    <xsl:param name="half" as="xs:boolean"/>
    <xsl:param name="text" as="xs:string"/>
    <xsl:param name="remark" as="xs:string"/>
    <xsl:param name="part" as="element()?"/>
    <!-- The observations whose results stand in this row. They are of one day, or the words stand for it. -->
    <xsl:param name="fl:holders" as="element()*" tunnel="yes"/>
    <xsl:variable name="analysis" select="($a/ancestor-or-self::*[fl:is(., 'procedure')][fl:is(.., 'entry')])[last()]"/>
    <xsl:variable name="times" select="(if (exists($fl:holders)) then $fl:holders else $a) ! fl:time-of(., $analysis)"/>
    <xsl:variable name="days" select="distinct-values($times ! (if (. = $fl:SEVERAL) then . else substring(., 1, 8)), $fl:CODEPOINTS)"/>
    <xsl:attribute name="day" select="if (count($days) = 1) then $days else $fl:SEVERAL"/>
    <xsl:attribute name="at" select="$times[1]"/>
    <xsl:attribute name="said" select="exists($fl:holders)"/>
    <xsl:attribute name="stopped" select="map:contains($fl:STATUS, fl:status($a))"/>
    <xsl:attribute name="of" select="generate-id($a)"/>
    <xsl:attribute name="plain-name" select="fl:row-name($a, ())"/>
    <xsl:attribute name="level" select="$level"/>
    <xsl:attribute name="name" select="fl:row-name($a, $part)"/>
    <xsl:attribute name="unit" select="$unit"/>
    <xsl:if test="exists($reference)"><xsl:attribute name="reference" select="$reference"/></xsl:if>
    <xsl:if test="$half and exists($reference)"><xsl:attribute name="half" select="'true'"/></xsl:if>
    <xsl:variable name="time" as="xs:string?">
      <xsl:try select="fl:first-attr(fl:kids($a, 'effectiveTime'), 'value')[1] ! (if (fu:impossible(.)) then fl:refuse('a day that no calendar has') else ()), fl:date(fl:bmp((fl:first-attr(fl:kids($a, 'effectiveTime'), 'value'), '')[1]), true())">
        <xsl:catch errors="forge:UNSAFE_FIDELITY" select="()"/>
      </xsl:try>
    </xsl:variable>
    <xsl:if test="exists($time)"><xsl:attribute name="time" select="$time"/></xsl:if>
    <xsl:if test="fl:lost-text($a)"><xsl:attribute name="details-unshown" select="true()"/></xsl:if>
    <xsl:attribute name="procedure-text" select="(fl:first-text(fl:kids($a, 'text')), '')[1]"/>
    <!-- "Anaemia" is a conclusion from the value that was withdrawn. A remark stays: it may say why it was. -->
    <xsl:attribute name="text" select="if ($text != '' and fl:status($a) = 'nullified') then $fl:STATUS('nullified') else $text"/>
    <xsl:attribute name="remark" select="$remark"/>
  </xsl:template>

  <!--
    A procedure with several analysis observations: the page draws the first only. Correction: one row per observation,
    each with its own unit, reference and remarks; the sub-procedures follow the last.
  -->
  <xsl:template name="fl:level1">
    <xsl:param name="p" as="element()"/>
    <xsl:variable name="analyses" select="fl:ana($p)"/>
    <xsl:choose>
      <xsl:when test="count($analyses) le 1">
        <xsl:call-template name="fl:level1-rows">
          <xsl:with-param name="p" select="$p"/>
          <xsl:with-param name="ana" select="$analyses"/>
          <xsl:with-param name="children" select="true()"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:for-each select="$analyses">
          <xsl:call-template name="fl:level1-rows">
            <xsl:with-param name="p" select="$p"/>
            <xsl:with-param name="ana" select="."/>
            <xsl:with-param name="children" select="position() = last()"/>
          </xsl:call-template>
        </xsl:for-each>
      </xsl:otherwise>
    </xsl:choose>
    <xsl:if test="exists(fl:elsewhere($p))">
      <xsl:call-template name="fl:level1-row">
        <xsl:with-param name="p" select="$p"/>
        <xsl:with-param name="ana" select="()"/>
        <xsl:with-param name="children" select="false()"/>
        <xsl:with-param name="unread" select="true()"/>
      </xsl:call-template>
    </xsl:if>
  </xsl:template>

  <!--
    Stands for the rows of an analysis when its results cannot be told apart. Then, and when those of one row cannot, the
    words stand for them, beside the unit and the reference as the page finds them.
  -->
  <xsl:variable name="fl:unread" as="xs:string" select="'unread'"/>

  <xsl:template name="fl:level1-rows">
    <xsl:param name="p" as="element()"/>
    <xsl:param name="ana" as="element()?"/>
    <xsl:param name="children" as="xs:boolean"/>
    <!-- Beside a value of the analysis itself the page leaves the results one level deeper out: a row each. -->
    <xsl:variable name="all" select="$ana, fl:inner($ana)"/>
    <xsl:variable name="parts" as="item()*">
      <xsl:try select="if (exists(fl:kids($ana, 'value')) and exists(fl:said(fl:inner($ana)))) then fl:rows($all)
        else fl:parts($all, (), $p)">
        <xsl:catch errors="forge:UNSAFE_FIDELITY" select="$fl:unread"/>
      </xsl:try>
    </xsl:variable>

    <xsl:variable name="unread" select="$parts = $fl:unread"/>
    <xsl:if test="empty($parts) or $unread">
      <xsl:call-template name="fl:level1-row">
        <xsl:with-param name="p" select="$p"/>
        <xsl:with-param name="ana" select="$ana"/>
        <xsl:with-param name="children" select="$children"/>
        <xsl:with-param name="unread" select="$unread"/>
      </xsl:call-template>
    </xsl:if>
    <xsl:for-each select="$parts[. instance of element()]">
      <xsl:call-template name="fl:level1-row">
        <xsl:with-param name="p" select="$p"/>
        <xsl:with-param name="ana" select="$ana"/>
        <xsl:with-param name="children" select="$children and position() = last()"/>
        <xsl:with-param name="part" select="."/>
      </xsl:call-template>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="fl:level1-row">
    <xsl:param name="p" as="element()"/>
    <xsl:param name="ana" as="element()?"/>
    <xsl:param name="children" as="xs:boolean"/>
    <xsl:param name="part" as="element()?"/>
    <xsl:param name="unread" as="xs:boolean" select="false()"/>
    <xsl:variable name="status" select="fl:status($p)"/>
    <xsl:variable name="values" select="fl:kids($ana, 'value')"/>
    <xsl:variable name="inner" select="fl:deeper($ana, $part)"/>
    <!-- Its own reference, else that of the analysis it belongs to, else one that no result has. -->
    <xsl:variable name="read" as="map(*)?">
      <xsl:try>
        <xsl:if test="not($unread)">
          <xsl:variable name="results" select="if (exists($part)) then fl:results($part) else fl:either(fl:values($ana), fl:values($inner))"/>
          <xsl:sequence select="map{
              'results': $results,
              'unit': if (exists($part)) then fl:unit($part)
                  else fl:unit-cell((fl:first-attr($values, 'unit'), fl:first-attr(fl:kids($inner, 'value'), 'unit'), '')[1], $results),
              'ranges': fl:compared($results/.., $ana, $inner, $results)}"/>
        </xsl:if>
        <xsl:catch errors="forge:UNSAFE_FIDELITY" select="()"/>
      </xsl:try>
    </xsl:variable>
    <xsl:variable name="results" select="$read?results"/>
    <xsl:variable name="unit" select="if (exists($read)) then $read?unit else (fl:first-attr($values, 'unit'), fl:first-attr(fl:kids($inner, 'value'), 'unit'), '')[1]"/>
    <xsl:variable name="ranges" select="if (exists($read)) then $read?ranges else fl:compared(($ana, $inner)[exists(fl:kids(., 'value'))], $ana, $inner, ())"/>
    <!-- Whose remarks stand in a row of its own: a remark of an analysis without a result is one on all of them. -->
    <xsl:variable name="told" select="($ana, $inner)[. is $part/.. or empty(fl:said(.))]"/>
    <xsl:variable name="half" select="exists(fl:kids($ranges, 'value')[fu:half-ratio(.)])"/>
    <xsl:variable name="ranges" select="fl:readable($ranges)"/>
    <xsl:variable name="refs" select="fu:readable(fl:kids($ranges, 'value'))"/>
    <xsl:variable name="reference" as="xs:string?">
      <xsl:try select="fl:reference-cell($ranges, $results, $unit)">
        <xsl:catch errors="forge:UNSAFE_FIDELITY" select="()"/>
      </xsl:try>
    </xsl:variable>
    <xsl:variable name="shown" as="element(fl:result)*">
      <xsl:try>
        <xsl:sequence select="if ($status = 'nullified') then () else fl:nothing-below($inner)"/>
        <xsl:choose>
          <!-- "Cancelled" can be read whatever the results are. -->
          <xsl:when test="$status = 'nullified'"><fl:result value="{$fl:STATUS($status)}" normal="true" bold="false"/></xsl:when>
          <xsl:when test="fl:empty-result(($ana, $inner), $status) and not(fl:not-recorded(($ana, $inner)))"><fl:result unshown="true"/></xsl:when>
          <xsl:when test="fl:empty-result(($ana, $inner), $status)"><fl:result value="{$fl:NONE}" normal="true" bold="false" none="true"/></xsl:when>
          <xsl:when test="empty($read)"><fl:result unshown="true"/></xsl:when>
          <xsl:when test="map:contains($fl:STATUS, $status)">
            <xsl:call-template name="fl:status-result">
              <xsl:with-param name="status" select="$status"/>
            </xsl:call-template>
          </xsl:when>
          <xsl:otherwise>
            <xsl:for-each select="if (empty($part) and exists($values)) then fl:single($results, 'lab results') else $results">
              <fl:result value="{fl:told-value(.)}" normal="{fl:unmarked($reference, $refs, .)}" bold="false" beside="{fl:beside-shown($reference, $refs, .)}"/>
            </xsl:for-each>
          </xsl:otherwise>
        </xsl:choose>
        <xsl:catch errors="forge:UNSAFE_FIDELITY"><fl:result unshown="true"/></xsl:catch>
      </xsl:try>
    </xsl:variable>
    <fl:row>
      <xsl:call-template name="fl:common">
        <xsl:with-param name="a" select="$p"/>
        <xsl:with-param name="ana" select="$ana" tunnel="yes"/>
        <xsl:with-param name="level" select="1"/>
        <xsl:with-param name="fl:holders" tunnel="yes" select="if (exists($part)) then $part/.. else if (empty($ana) and $unread) then fl:elsewhere($p) else ($ana, fl:below($ana))[exists(fl:said(.))]"/>
        <xsl:with-param name="part" select="$part"/>
        <xsl:with-param name="unit" select="$unit"/>
        <xsl:with-param name="reference" select="$reference"/>
        <xsl:with-param name="half" select="$half"/>
        <xsl:with-param name="text" select="if (exists($part))
            then fl:notes(fl:standing($told, 'interpretationCode/originalText') ! fl:note-text(fl:path(., 'interpretationCode/originalText')))
            else fl:shared-notes((fl:note-text(fl:path($ana[not(fu:no-fact(.))], 'interpretationCode/originalText')), fl:note-text(fl:path(fl:standing($inner, 'interpretationCode/originalText'), 'interpretationCode/originalText')), '')[1],
                fl:standing(($ana, $inner), 'interpretationCode/originalText') ! fl:note-text(fl:path(., 'interpretationCode/originalText')))"/>
        <xsl:with-param name="remark" select="if (exists($part))
            then fl:notes(fl:standing(fl:with-unread($told), 'text') ! fl:first-text(fl:kids(., 'text')))
            else fl:shared-notes((fl:first-text(fl:kids($ana[not(fu:no-fact(.))], 'text')), fl:first-text(fl:kids(fl:standing($inner, 'text'), 'text')), '')[1], fl:standing(($ana, fl:below($ana)), 'text') ! fl:first-text(fl:kids(., 'text')))"/>
      </xsl:call-template>
      <xsl:sequence select="$shown"/>
      <xsl:for-each select="if ($children) then fl:sub-analyses($p) else ()">
        <xsl:call-template name="fl:level2"><xsl:with-param name="a" select="."/></xsl:call-template>
      </xsl:for-each>
    </fl:row>
  </xsl:template>

  <xsl:template name="fl:level2">
    <xsl:param name="a" as="element()"/>
    <xsl:variable name="parts" as="item()*">
      <xsl:try select="fl:parts(($a, fl:inner($a)), $a, $a)">
        <xsl:catch errors="forge:UNSAFE_FIDELITY" select="$fl:unread"/>
      </xsl:try>
    </xsl:variable>

    <xsl:variable name="unread" select="$parts = $fl:unread"/>
    <xsl:if test="empty($parts) or $unread">
      <xsl:call-template name="fl:level2-row"><xsl:with-param name="a" select="$a"/><xsl:with-param name="unread" select="$unread"/></xsl:call-template>
    </xsl:if>
    <xsl:for-each select="$parts[. instance of element()]">
      <xsl:call-template name="fl:level2-row">
        <xsl:with-param name="a" select="$a"/>
        <xsl:with-param name="part" select="."/>
        <xsl:with-param name="children" select="position() = last()"/>
      </xsl:call-template>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="fl:level2-row">
    <xsl:param name="a" as="element()"/>
    <xsl:param name="part" as="element()?"/>
    <xsl:param name="children" as="xs:boolean" select="true()"/>
    <xsl:param name="unread" as="xs:boolean" select="false()"/>
    <xsl:variable name="status" select="fl:status($a)"/>
    <xsl:variable name="own" select="fl:kids($a, 'value')"/>
    <xsl:variable name="inner" select="fl:deeper($a, $part)"/>
    <!-- The reference of the observations that hold the results, else as the page reads them. -->
    <xsl:variable name="read" as="map(*)?">
      <xsl:try>
        <xsl:if test="not($unread)">
          <xsl:variable name="results" select="if (exists($part)) then fl:results($part)
              else fl:either(fl:said(($inner, $a)), (fl:kids($inner, 'value'), fl:single(fl:values($a), 'lab results')))"/>
          <xsl:sequence select="map{
              'results': $results,
              'unit': if (exists($part)) then fl:unit($part)
                  else fl:unit-cell((fl:first-attr(fl:kids($inner, 'value'), 'unit'), fl:first-attr($own, 'unit'), '')[1], $results),
              'ranges': fl:compared($results/.., $inner, $a, $results)}"/>
        </xsl:if>
        <xsl:catch errors="forge:UNSAFE_FIDELITY" select="()"/>
      </xsl:try>
    </xsl:variable>
    <xsl:variable name="results" select="$read?results"/>
    <xsl:variable name="unit" select="if (exists($read)) then $read?unit else (fl:first-attr(fl:kids($inner, 'value'), 'unit'), fl:first-attr($own, 'unit'), '')[1]"/>
    <xsl:variable name="ranges" select="if (exists($read)) then $read?ranges else fl:compared(($inner, $a)[exists(fl:kids(., 'value'))], $inner, $a, ())"/>
    <xsl:variable name="told" select="($a[. is $part/..], $inner)"/>
    <xsl:variable name="half" select="exists(fl:kids($ranges, 'value')[fu:half-ratio(.)])"/>
    <xsl:variable name="ranges" select="fl:readable($ranges)"/>
    <xsl:variable name="refs" select="fu:readable(fl:kids($ranges, 'value'))"/>
    <xsl:variable name="reference" as="xs:string?">
      <xsl:try select="fl:reference-cell($ranges, $results, $unit)">
        <xsl:catch errors="forge:UNSAFE_FIDELITY" select="()"/>
      </xsl:try>
    </xsl:variable>
    <xsl:variable name="shown" as="element(fl:result)*">
      <xsl:try>
        <xsl:sequence select="if ($status = 'nullified') then () else fl:nothing-below($inner)"/>
        <xsl:choose>
          <!-- "Cancelled" can be read whatever the results are. -->
          <xsl:when test="$status = 'nullified'"><fl:result value="{$fl:STATUS($status)}" normal="true" bold="false"/></xsl:when>
          <xsl:when test="fl:empty-result(($a, $inner), $status) and not(fl:not-recorded(($a, $inner)))"><fl:result unshown="true"/></xsl:when>
          <xsl:when test="fl:empty-result(($a, $inner), $status)"><fl:result value="{$fl:NONE}" normal="true" bold="false" none="true"/></xsl:when>
          <xsl:when test="empty($read)"><fl:result unshown="true"/></xsl:when>
          <xsl:when test="map:contains($fl:STATUS, $status)">
            <xsl:call-template name="fl:status-result">
              <xsl:with-param name="status" select="$status"/>
            </xsl:call-template>
          </xsl:when>
          <xsl:otherwise>
            <xsl:for-each select="$results">
              <fl:result value="{fl:told-value(.)}" normal="{fl:unmarked($reference, $refs, .)}" bold="{fl:bold(.)}" beside="{fl:beside-shown($reference, $refs, .)}"/>
            </xsl:for-each>
          </xsl:otherwise>
        </xsl:choose>
        <xsl:catch errors="forge:UNSAFE_FIDELITY"><fl:result unshown="true"/></xsl:catch>
      </xsl:try>
    </xsl:variable>
    <fl:row>
      <xsl:call-template name="fl:common">
        <xsl:with-param name="a" select="$a"/>
        <xsl:with-param name="level" select="2"/>
        <xsl:with-param name="fl:holders" tunnel="yes" select="if (exists($part)) then $part/.. else ($a, fl:below($a))[exists(fl:said(.))]"/>
        <xsl:with-param name="part" select="$part"/>
        <xsl:with-param name="unit" select="$unit"/>
        <xsl:with-param name="reference" select="$reference"/>
        <xsl:with-param name="half" select="$half"/>
        <xsl:with-param name="text" select="if (exists($part)) then fl:notes(fl:standing($told, 'interpretationCode/originalText') ! fl:note-text(fl:path(., 'interpretationCode/originalText')))
            else fl:shared-notes((fl:note-text(fl:path(fl:standing($inner, 'interpretationCode/originalText'), 'interpretationCode/originalText')), '')[1], fl:standing($inner, 'interpretationCode/originalText') ! fl:note-text(fl:path(., 'interpretationCode/originalText')))"/>
        <xsl:with-param name="remark" select="if (exists($part)) then fl:notes(fl:standing(fl:with-unread($inner), 'text') ! fl:first-text(fl:kids(., 'text')))
            else fl:shared-notes((fl:first-text(fl:kids(fl:standing($inner, 'text'), 'text')), '')[1], fl:standing(fl:below($a), 'text') ! fl:first-text(fl:kids(., 'text')))"/>
      </xsl:call-template>
      <xsl:sequence select="$shown"/>
      <xsl:for-each select="if ($children) then fl:path($a, 'entryRelationship/procedure') else ()">
        <xsl:call-template name="fl:level3"><xsl:with-param name="a" select="."/></xsl:call-template>
      </xsl:for-each>
    </fl:row>
  </xsl:template>

  <!--
    A level-1 or level-2 analysis with a status. The script returns [STATUS_TEXT[status]] here, a bare string where its
    template reads {value, normal}, so the published page shows "undefined", flagged abnormal. Shown instead as level 3
    shows a status: the status text in place of the results (owner decision, 2026-12-16). It is never flagged, since the
    word is no value, also when a value that it hides is abnormal (product owner, 2026-12-24). A cancelled one does not
    come here.
  -->
  <xsl:template name="fl:status-result">
    <xsl:param name="status" as="xs:string"/>
    <fl:result value="{$fl:STATUS($status)}" normal="true" bold="false"/>
  </xsl:template>

  <xsl:template name="fl:level3">
    <xsl:param name="a" as="element()"/>
    <!-- A row of this level holds one result: several with one remark have a row each, or it could not be shown. -->
    <xsl:variable name="inner" select="fl:inner($a)"/>
    <xsl:variable name="parts" as="item()*">
      <xsl:try select="if (count(fl:said($inner)) gt 1 and (some $o in $inner satisfies fl:remarks($o, $a) != ''))
        then fl:rows($inner) else fl:parts($inner, $a, $a)">
        <xsl:catch errors="forge:UNSAFE_FIDELITY" select="$fl:unread"/>
      </xsl:try>
    </xsl:variable>

    <xsl:variable name="unread" select="$parts = $fl:unread"/>
    <xsl:if test="empty($parts) or $unread">
      <xsl:call-template name="fl:level3-row"><xsl:with-param name="a" select="$a"/><xsl:with-param name="unread" select="$unread"/></xsl:call-template>
    </xsl:if>
    <xsl:for-each select="$parts[. instance of element()]">
      <xsl:call-template name="fl:level3-row">
        <xsl:with-param name="a" select="$a"/>
        <xsl:with-param name="part" select="."/>
      </xsl:call-template>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="fl:level3-row">
    <xsl:param name="a" as="element()"/>
    <xsl:param name="part" as="element()?"/>
    <xsl:param name="unread" as="xs:boolean" select="false()"/>
    <xsl:variable name="status" select="fl:status($a)"/>
    <xsl:variable name="inner" select="fl:deeper($a, $part)"/>
    <!-- The page compares with the reference of the procedure itself and does not show it, or shows another one. -->
    <xsl:variable name="read" as="map(*)?">
      <xsl:try>
        <xsl:if test="not($unread)">
          <xsl:variable name="results" select="if (exists($part)) then fl:results($part) else fl:values($inner)"/>
          <xsl:sequence select="map{
              'results': $results,
              'unit': fl:unit-cell((fl:first-attr($results, 'unit'), '')[1], $results),
              'ranges': fl:compared($results/.., $a, $inner, $results)}"/>
        </xsl:if>
        <xsl:catch errors="forge:UNSAFE_FIDELITY" select="()"/>
      </xsl:try>
    </xsl:variable>
    <xsl:variable name="results" select="$read?results"/>
    <xsl:variable name="unit" select="if (exists($read)) then $read?unit else (fl:first-attr(fl:kids($inner, 'value'), 'unit'), '')[1]"/>
    <xsl:variable name="ranges" select="if (exists($read)) then $read?ranges else fl:compared($inner[exists(fl:kids(., 'value'))], $a, $inner, ())"/>
    <xsl:variable name="half" select="exists(fl:kids($ranges, 'value')[fu:half-ratio(.)])"/>
    <xsl:variable name="ranges" select="fl:readable($ranges)"/>
    <xsl:variable name="refs" select="fu:readable(fl:kids($ranges, 'value'))"/>
    <xsl:variable name="reference" as="xs:string?">
      <xsl:try select="fl:reference-cell($ranges, $results, $unit)">
        <xsl:catch errors="forge:UNSAFE_FIDELITY" select="()"/>
      </xsl:try>
    </xsl:variable>
    <xsl:variable name="shown" as="element(fl:result)*">
      <xsl:try>
        <xsl:sequence select="if ($status = 'nullified') then () else fl:nothing-below($inner)"/>
        <xsl:choose>
          <!-- "Cancelled" can be read whatever the results are. -->
          <xsl:when test="$status = 'nullified'"><fl:result value="{$fl:STATUS($status)}" normal="true" bold="false"/></xsl:when>
          <xsl:when test="fl:empty-result($inner, $status) and not(fl:not-recorded($inner))"><fl:result unshown="true"/></xsl:when>
          <xsl:when test="fl:empty-result($inner, $status)"><fl:result value="{$fl:NONE}" normal="true" bold="false" none="true"/></xsl:when>
          <xsl:when test="empty($read)"><fl:result unshown="true"/></xsl:when>
          <xsl:otherwise>
            <xsl:variable name="v" select="fl:single($results, 'lab results')"/>
            <!-- Without a result there is none to compare. The page flags the empty cell beside a reference; nobody sees it. -->
            <fl:result value="{if (map:contains($fl:STATUS, $status)) then $fl:STATUS($status) else fl:told-value($v)}"
                normal="{map:contains($fl:STATUS, $status) or (if (empty($v)) then empty($refs) else fl:unmarked($reference, $refs, $v))}" bold="false"
                beside="{if (empty($v) or map:contains($fl:STATUS, $status)) then '' else fl:beside-shown($reference, $refs, $v)}"/>
          </xsl:otherwise>
        </xsl:choose>
        <xsl:catch errors="forge:UNSAFE_FIDELITY"><fl:result unshown="true"/></xsl:catch>
      </xsl:try>
    </xsl:variable>
    <fl:row>
      <xsl:call-template name="fl:common">
        <xsl:with-param name="a" select="$a"/>
        <xsl:with-param name="level" select="3"/>
        <xsl:with-param name="fl:holders" tunnel="yes" select="if (exists($part)) then $part/.. else fl:below($a)[exists(fl:said(.))]"/>
        <xsl:with-param name="part" select="$part"/>
        <xsl:with-param name="unit" select="$unit"/>
        <xsl:with-param name="reference" select="$reference"/>
        <xsl:with-param name="half" select="$half"/>
        <xsl:with-param name="text" select="if (exists($part)) then fl:notes(fl:standing($inner, 'interpretationCode/originalText') ! fl:note-text(fl:path(., 'interpretationCode/originalText')))
            else fl:shared-notes((fl:note-text(fl:path(fl:standing($inner, 'interpretationCode/originalText'), 'interpretationCode/originalText')), '')[1], fl:standing($inner, 'interpretationCode/originalText') ! fl:note-text(fl:path(., 'interpretationCode/originalText')))"/>
        <xsl:with-param name="remark" select="if (exists($part)) then fl:notes(fl:standing(fl:with-unread($inner), 'text') ! fl:first-text(fl:kids(., 'text')))
            else fl:shared-notes((fl:first-text(fl:kids(fl:standing($inner, 'text'), 'text')), '')[1], fl:standing(fl:below($a), 'text') ! fl:first-text(fl:kids(., 'text')))"/>
      </xsl:call-template>
      <xsl:sequence select="$shown"/>
    </fl:row>
  </xsl:template>

  <!-- ===== Groups ===== -->

  <xsl:variable name="fl:CODEPOINTS" as="xs:string" select="'http://www.w3.org/2005/xpath-functions/collation/codepoint'"/>

  <!-- In place of the day of a result for which the document has no time at all, in its language. -->
  <xsl:variable name="fl:NONE" as="xs:string" select="
      (map{'RUS': '[не указано]', 'ENG': '[not recorded]'}(upper-case(normalize-space((/urn:ClinicalDocument/urn:languageCode/@code)[1]))),
       '[ei ole märgitud]')[1]"/>

  <!--
    What these times say. An interval says both its ends, so one that begins and ends on one day has that day; when an
    end is missing or is no date, nobody can tell its day. Nor can anyone when no calendar has the day, as 20149999.
  -->
  <xsl:function name="fl:times" as="xs:string*">
    <xsl:param name="times" as="element()*"/>
    <xsl:for-each select="$times">
      <xsl:variable name="time" select="."/>
      <xsl:variable name="end" select="function($names as xs:string*) as xs:string* { $names ! fl:kids($time, .) ! normalize-space(fl:attr(., 'value'))[. != ''] }"/>
      <xsl:variable name="ends" select="($end(('low', 'ext:low'))[1], $end(('high', 'ext:high'))[1])"/>
      <xsl:choose>
        <xsl:when test="normalize-space(fl:attr(., 'value')) != ''"><xsl:sequence select="if (fu:impossible(fl:attr(., 'value'))) then $fl:SEVERAL else fl:attr(., 'value')"/></xsl:when>
        <xsl:when test="count($ends) = 2 and (every $e in $ends satisfies matches($e, '^[0-9]{8}') and not(fu:impossible($e)))"><xsl:sequence select="$ends"/></xsl:when>
        <xsl:when test="exists(($ends, $end(('center', 'ext:center', 'width', 'ext:width'))))"><xsl:sequence select="$fl:SEVERAL"/></xsl:when>
      </xsl:choose>
    </xsl:for-each>
  </xsl:function>
  <xsl:variable name="fl:SEVERAL" as="xs:string" select="'several days'"/>

  <xsl:function name="fl:sampled" as="xs:string*">
    <xsl:param name="holder" as="element()?"/>
    <xsl:sequence select="fl:times(fl:path($holder, 'ext:specimen/ext:productOf/ext:process/ext:effectiveTime'))"/>
  </xsl:function>

  <!--
    The time whose day a result of the analysis $p stands under; $fl:SEVERAL when nobody can tell which day, '' when the
    document gives none. It is that of the nearest sample with one, looked for from the observation of the result
    outwards; without any, that of the analysis; and without that too the nearest one of the result and the parts round
    it. A part beside it never gives it a day.
  -->
  <xsl:function name="fl:time-of" as="xs:string">
    <xsl:param name="holder" as="element()"/>
    <xsl:param name="p" as="element()?"/>
    <xsl:variable name="round" select="reverse($holder/ancestor-or-self::*[. is $p or ancestor::*[. is $p]])"/>
    <xsl:variable name="own" select="fl:kids($p, 'effectiveTime')[exists(fl:times(.))][1]"/>
    <xsl:variable name="found" select="($round[exists(fl:sampled(.))][1] ! array{fl:sampled(.)}, $own ! array{fl:times(.)},
        $round[fl:is(., 'observation') or fl:is(., 'procedure')][exists(fl:times(fl:kids(., 'effectiveTime')))][1]
            ! array{fl:times(fl:kids(., 'effectiveTime'))})[1]"/>
    <xsl:variable name="times" select="$found ! array:flatten(.)"/>
    <xsl:sequence select="if (empty($times)) then ''
        else if ($times = $fl:SEVERAL or count(distinct-values($times ! substring(., 1, 8))) gt 1) then $fl:SEVERAL
        else $times[1]"/>
  </xsl:function>

  <!-- That day, to tell the results of one day from those of another. -->
  <xsl:function name="fl:day-of" as="xs:string">
    <xsl:param name="holder" as="element()"/>
    <xsl:variable name="time" select="fl:time-of($holder, ($holder/ancestor-or-self::*[fl:is(., 'procedure')][fl:is(.., 'entry')])[last()])"/>
    <xsl:sequence select="if ($time = $fl:SEVERAL) then $time else substring($time, 1, 8)"/>
  </xsl:function>

  <!--
    The day that a row of an analysis stands under, of the days ($days) of its results. A row without a result goes with
    the first result below it; without one, under the day of its own sample when a result stands there or when it says
    something itself, as "cancelled"; else with the first result of the analysis.
  -->
  <xsl:function name="fl:stands" as="xs:string">
    <xsl:param name="row" as="element(fl:row)"/>
    <xsl:param name="days" as="xs:string*"/>
    <xsl:variable name="below" select="$row/descendant::fl:row[@said = 'true']"/>
    <xsl:sequence select="if ($row/@said = 'true') then $row/@day
        else if (exists($below)) then $below[1]/@day
        else if ($row/@day = $days or $row/@day != '' and exists($row/fl:result[@unshown or normalize-space(@value) != ''])) then $row/@day
        else $days[1]"/>
  </xsl:function>

  <!--
    The rows of an analysis that stand under one of its days, each below the names of what is round it. Such a name has
    the status of the analysis, as "cancelled", and what is said of all that stands below; what is said of a result stays
    with it.
  -->
  <xsl:template name="fl:rows-under" as="element(fl:row)*">
    <xsl:param name="rows" as="element(fl:row)*"/>
    <xsl:param name="days" as="xs:string*"/>
    <xsl:param name="day" as="xs:string"/>
    <xsl:for-each select="$rows">
      <xsl:variable name="row" select="."/>
      <xsl:variable name="below" as="element(fl:row)*">
        <xsl:call-template name="fl:rows-under">
          <xsl:with-param name="rows" select="fl:row"/>
          <xsl:with-param name="days" select="$days"/>
          <xsl:with-param name="day" select="$day"/>
        </xsl:call-template>
      </xsl:variable>
      <xsl:choose>
        <xsl:when test="fl:stands($row, $days) = $day">
          <xsl:copy><xsl:copy-of select="@*, fl:result"/><xsl:sequence select="$below"/></xsl:copy>
        </xsl:when>
        <xsl:when test="empty($below)"/>
        <!-- A row of the same analysis with another result stands above already. -->
        <xsl:when test="$rows[. &lt;&lt; $row][@of = $row/@of][fl:stands(., $days) = $day]"><xsl:sequence select="$below"/></xsl:when>
        <xsl:otherwise>
          <xsl:copy>
            <xsl:copy-of select="@level, @procedure-text"/>
            <xsl:attribute name="name" select="@plain-name"/>
            <xsl:attribute name="unit"/>
            <xsl:attribute name="reference"/>
            <xsl:attribute name="time"/>
            <xsl:attribute name="text" select="@text[$row/@said = 'false']"/>
            <xsl:attribute name="remark" select="@remark[$row/@said = 'false']"/>
            <xsl:copy-of select="fl:result[$row/@stopped = 'true']"/>
            <xsl:sequence select="$below"/>
          </xsl:copy>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="fl:groups" as="element(fl:group)*">
    <xsl:param name="root" as="element()"/>
    <xsl:param name="code" as="xs:string" select="'ANA'"/>
    <!-- Template A copies everything under the root; an attribute with &{ in it is written unescaped and the
         script's XML parse of the copy fails: the published page never draws its lab table. Correction: drawn. -->
    <xsl:variable name="sections" select="$root/descendant::*[fl:is(., 'section')][not(ancestor::*[fl:is(., 'text')])]
        [fl:kids(., 'code')[fl:attr(., 'code') = $code]]"/>
    <xsl:variable name="procedures" select="fl:path($sections, 'entry/procedure')"/>
    <xsl:variable name="keyed" as="element(fl:p)*">
      <xsl:for-each select="$procedures">
        <xsl:variable name="p" select="."/>
        <xsl:variable name="specimen" select="fl:path($p, 'ext:specimen/ext:productOf/ext:process/ext:effectiveTime')"/>
        <!--
          Correction row 16: the date in the heading of a group is part of what makes it. The page groups by the last
          time of an analysis and writes the first time of the first one above all of them, so a result can stand under
          the date of another sample.
        -->
        <xsl:variable name="t1" select="(fl:first-attr($specimen, 'value'), fl:first-attr(fl:kids($p, 'effectiveTime'), 'value'), '')[1]"/>
        <xsl:variable name="t2" select="if ($t1 != '') then $t1 else (fl:attr-list(fl:path($p, 'entryRelationship/*/effectiveTime'), 'value')[last()], '')[1]"/>
        <xsl:variable name="published" select="fl:bmp(if ($t2 != '') then $t2
            else (fl:attr-list(fl:path($p, 'entryRelationship/*/entryRelationship/*/effectiveTime'), 'value')[last()], '')[1])"/>
        <xsl:variable name="id2" select="(fl:first-attr(fl:path($p, 'reference/externalDocument/id'), 'extension'), '')[1]"/>
        <!-- The rows are made as for one group and then divided, so each result keeps its mark and its reference. -->
        <xsl:variable name="made" as="element(fl:p)">
          <fl:p><xsl:call-template name="fl:level1"><xsl:with-param name="p" select="$p"/></xsl:call-template></fl:p>
        </xsl:variable>
        <xsl:variable name="said" select="$made//fl:row[@said = 'true']"/>
        <!-- Without any result nothing can stand under a wrong day: the one of the page. -->
        <xsl:variable name="alone" select="(fl:time-of($p, $p)[. != ''], $published)[1]"/>
        <xsl:variable name="days" select="if (exists($said)) then distinct-values($said/@day, $fl:CODEPOINTS)
            else if ($alone = $fl:SEVERAL) then $alone else substring($alone, 1, 8)"/>
        <xsl:variable name="index" select="position()"/>
        <xsl:for-each select="distinct-values(($days, if (exists($said)) then $made//fl:row ! fl:stands(., $days) else ()), $fl:CODEPOINTS)">
          <xsl:variable name="day" select="."/>
          <!-- Results of several days, or of none, stand in a group of their own analysis. -->
          <xsl:variable name="unknown" select="$day = ($fl:SEVERAL, '')"/>
          <fl:p key="{$day};{$id2};{if ($unknown) then $index else ''};" unknown="{$unknown}" several="{$day = $fl:SEVERAL}"
              time="{if ($unknown) then '' else if (substring($published, 1, 8) = $day) then $published
                  else fl:bmp(string(($made//fl:row[@day = $day]/@at, $alone)[1]))}">
            <xsl:choose>
              <xsl:when test="empty($said)"><xsl:sequence select="$made/fl:row"/></xsl:when>
              <xsl:otherwise>
                <xsl:call-template name="fl:rows-under">
                  <xsl:with-param name="rows" select="$made/fl:row"/>
                  <xsl:with-param name="days" select="$days"/>
                  <xsl:with-param name="day" select="$day"/>
                </xsl:call-template>
              </xsl:otherwise>
            </xsl:choose>
          </fl:p>
        </xsl:for-each>
      </xsl:for-each>
    </xsl:variable>
    <xsl:variable name="groups" as="element(fl:group)*">
      <xsl:for-each-group select="$keyed" group-by="@key" collation="http://www.w3.org/2005/xpath-functions/collation/codepoint">
        <!-- A time that cannot be read is caught for the whole table; days that nobody can tell apart, here. -->
        <xsl:variable name="date" select="fl:date(string(@time), false())"/>
        <xsl:variable name="shown" as="xs:string?">
          <xsl:try select="if (@several = 'true') then fl:refuse('a result of an unknown day') else $date">
            <xsl:catch errors="forge:UNSAFE_FIDELITY" select="()"/>
          </xsl:try>
        </xsl:variable>
        <fl:group time="{@time}" order="{position()}" unknown="{@unknown}">
          <xsl:if test="exists($shown)"><xsl:attribute name="date" select="$shown"/></xsl:if>
          <xsl:sequence select="current-group()/fl:row"/>
        </fl:group>
      </xsl:for-each-group>
    </xsl:variable>
    <!-- sort((a, b) => a.time < b.time ? 1 : -1): newest first by text; V8 puts ties in reverse insertion order.
         Those without a date come last, in the order of the document. -->
    <xsl:perform-sort select="$groups[@unknown = 'false']">
      <xsl:sort select="@time" order="descending" collation="http://www.w3.org/2005/xpath-functions/collation/codepoint"/>
      <xsl:sort select="xs:integer(@order)" order="descending"/>
    </xsl:perform-sort>
    <xsl:sequence select="$groups[@unknown = 'true']"/>
  </xsl:template>

  <!-- ===== The view ===== -->

  <xsl:template name="Analüüsid">
    <xsl:call-template name="fl:view">
      <xsl:with-param name="code" select="'ANA'"/>
      <xsl:with-param name="title" select="'Laboratoorsed uuringud'"/>
    </xsl:call-template>
  </xsl:template>

  <!-- One table under the title for each section with the code, each showing the analyses of every such section. -->
  <xsl:template name="fl:view">
    <xsl:param name="code" as="xs:string"/>
    <xsl:param name="title" as="xs:string"/>
    <!-- A row keeps what cannot be shown in it to itself, so what is caught here is the date of a group: without it
         nobody can say which results belong together, nor in which order. -->
    <xsl:variable name="groups" as="element()*">
      <xsl:try>
        <xsl:call-template name="fl:groups">
          <xsl:with-param name="root" select="/*"/>
          <xsl:with-param name="code" select="$code"/>
        </xsl:call-template>
        <xsl:catch errors="forge:UNSAFE_FIDELITY"><fl:unshown/></xsl:catch>
      </xsl:try>
    </xsl:variable>
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code=$code]">
      <div>
        <hr/>
        <h2><xsl:value-of select="$title"/></h2>
        <br/>
        <div>
          <xsl:choose>
            <xsl:when test="$groups[self::fl:unshown]"><xsl:call-template name="fl:words"/></xsl:when>
            <xsl:otherwise>
              <table>
                <thead>
                  <tr><th>Analüüs</th><th>Tulemus</th><th>Ühik</th><th>Ref.väärtus</th><th>Kinnitamise aeg</th></tr>
                </thead>
                <xsl:for-each select="$groups">
                  <tbody>
                    <tr><th colspan="5"><xsl:value-of select="'Proovi kuupäev: ' || (if (normalize-space(@date)) then fl:out(@date) else $fl:NONE[current()/@date])"/><xsl:if test="not(@date)"><xsl:call-template name="fl:words"/></xsl:if></th></tr>
                    <xsl:apply-templates select="fl:row" mode="fl:row"/>
                  </tbody>
                </xsl:for-each>
              </table>
              <xsl:call-template name="fl:unplaced"><xsl:with-param name="code" select="$code"/></xsl:call-template>
            </xsl:otherwise>
          </xsl:choose>
        </div>
      </div>
    </xsl:for-each>
  </xsl:template>

  <!--
    After the table of the section in the context, the words for each result that no analysis holds, with its names: the
    page looks for results in the procedures of a section alone, and leaves out any other without a word. The table reads
    the laboratory sections inside others too. Those in this one have their lines here, and those elsewhere have them after
    the first table. A section of another kind in this one is not read at all.
  -->
  <xsl:template name="fl:unplaced">
    <xsl:param name="code" as="xs:string" select="'ANA'"/>
    <xsl:variable name="tables" select="../../urn:component/urn:section[urn:code/@code = $code]"/>
    <xsl:variable name="read" select="/*/descendant::*[fl:is(., 'section')][not(ancestor::*[fl:is(., 'text')])][fl:kids(., 'code')[fl:attr(., 'code') = $code]]"/>
    <xsl:variable name="sections" select="descendant-or-self::*[fl:is(., 'section')][not(ancestor::*[fl:is(., 'text')])]
        | (if (. is $tables[1]) then $read except $tables/descendant-or-self::* else ())"/>
    <xsl:variable name="analyses" select="fl:path($sections intersect $read, 'entry/procedure')"/>
    <xsl:for-each select="(fl:path($sections, 'entry')/descendant::*[fl:holds(.)] except $analyses/descendant-or-self::*) | ($analyses ! fl:unread(.))">
      <xsl:variable name="names" select="ancestor-or-self::*[ancestor::*[fl:is(., 'entry')]] ! fl:kids(., 'code')[not(fl:attr(., 'code') = 'ANA')] ! fl:attr(., 'displayName')[normalize-space(.) != '']"/>
      <p><xsl:value-of select="fl:out(string-join(distinct-values($names) ! (. || ': ')))"/><xsl:call-template name="fl:words"/></p>
    </xsl:for-each>
  </xsl:template>

  <!-- Results inside an analysis that need a line after the table. Here there are none: such an analysis has a row with the words. -->
  <xsl:function name="fl:unread" as="element()*">
    <xsl:param name="p" as="element()"/>
  </xsl:function>

  <xsl:template match="fl:row" mode="fl:row">
    <xsl:variable name="level" select="xs:integer(@level)"/>
    <xsl:variable name="shape" select="if (@unit != '') then 1 else if (not(@reference = '')) then 2 else 3"/>
    <tr>
      <td><xsl:value-of select="string-join((for $i in 2 to $level return $fl:indent), '') || fl:out(@name)"/></td>
      <xsl:variable name="results">
        <xsl:choose>
          <xsl:when test="fl:result/@unshown"><xsl:call-template name="fl:words"/></xsl:when>
          <xsl:when test="$level = 3"><xsl:apply-templates select="fl:result" mode="fl:result"/></xsl:when>
          <xsl:otherwise>
            <xsl:for-each select="fl:result">
              <div><xsl:apply-templates select="." mode="fl:result"/></div>
            </xsl:for-each>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:variable>
      <!-- Literal cells, so the catalogue builder sees every class this module emits. -->
      <xsl:choose>
        <xsl:when test="$shape = 1"><td><xsl:sequence select="$results"/></td></xsl:when>
        <xsl:when test="$shape = 2"><td colspan="2"><xsl:sequence select="$results"/></td></xsl:when>
        <xsl:otherwise><td colspan="3" class="analyse-result-3"><xsl:sequence select="$results"/></td></xsl:otherwise>
      </xsl:choose>
      <xsl:if test="$shape = 1"><td><xsl:value-of select="fl:out(@unit)"/></td></xsl:if>
      <xsl:if test="$shape le 2"><td><xsl:apply-templates select="." mode="fl:field"><xsl:with-param name="field" select="@reference"/></xsl:apply-templates><xsl:if test="@half"><xsl:text> </xsl:text><xsl:call-template name="fl:words"/></xsl:if></td></xsl:if>
      <xsl:if test="$fl:time-column"><td><xsl:apply-templates select="." mode="fl:field"><xsl:with-param name="field" select="@time"/></xsl:apply-templates></td></xsl:if>
    </tr>
    <xsl:variable name="sep" select="if ($level = 1 or $fl:text-label = '' or ends-with($fl:text-label, ' ')) then '' else ' '"/>
    <!-- What the answers' page shows of a row in a box under the pointer (labs-answer.xsl). -->
    <xsl:if test="@details != ''">
      <xsl:call-template name="fl:remark"><xsl:with-param name="text" select="fl:out(@details)"/></xsl:call-template>
    </xsl:if>
    <xsl:if test="@details-unshown">
      <tr><td/><td colspan="{$fl:remark-columns}" class="analyse-remark"><i><xsl:call-template name="fl:words"/></i></td></tr>
    </xsl:if>
    <xsl:if test="@procedure-text != ''">
      <xsl:call-template name="fl:remark"><xsl:with-param name="text" select="$fl:procedure-label || fl:out(@procedure-text)"/></xsl:call-template>
    </xsl:if>
    <xsl:if test="@text != ''">
      <xsl:call-template name="fl:remark"><xsl:with-param name="text" select="$fl:text-label || $sep || fl:out(@text)"/></xsl:call-template>
    </xsl:if>
    <xsl:if test="@remark != ''">
      <xsl:call-template name="fl:remark"><xsl:with-param name="text" select="$fl:remark-label || fl:out(@remark)"/></xsl:call-template>
    </xsl:if>
    <xsl:apply-templates select="fl:row" mode="fl:row"/>
  </xsl:template>

  <xsl:template match="fl:row" mode="fl:field">
    <xsl:param name="field" as="attribute()?"/>
    <xsl:choose>
      <xsl:when test="empty($field)"><xsl:call-template name="fl:words"/></xsl:when>
      <xsl:otherwise><xsl:value-of select="fl:out($field)"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- The place of the unprocessable words, which the renderer writes. -->
  <xsl:template name="fl:words">
    <span data-forge-strict="{$forge-strict-nonce}:part"/>
  </xsl:template>

  <xsl:template match="fl:result" mode="fl:result">
    <xsl:variable name="value" select="fl:out(@value)"/>
    <!-- The page only colours the text, so it shows nothing for a result that is not given (HTML policy rule 12). -->
    <xsl:variable name="marker" select="if (matches($value, '[^\s\p{Z}\p{Cc}\p{Cf}]')) then $fl:abnormal-marker else ''"/>
    <xsl:choose>
      <xsl:when test="@normal = 'false' and @bold = 'true'"><strong><b><xsl:value-of select="$value"/></b></strong><xsl:value-of select="$marker"/></xsl:when>
      <xsl:when test="@normal = 'false'"><strong><xsl:value-of select="$value"/></strong><xsl:value-of select="$marker"/></xsl:when>
      <xsl:when test="@bold = 'true'"><b><xsl:value-of select="$value"/></b></xsl:when>
      <xsl:otherwise><xsl:value-of select="$value"/></xsl:otherwise>
    </xsl:choose>
    <xsl:if test="@beside != ''"><xsl:value-of select="' ' || @beside"/></xsl:if>
  </xsl:template>

  <xsl:template name="fl:remark">
    <xsl:param name="text" as="xs:string"/>
    <tr><td/><td colspan="{$fl:remark-columns}" class="analyse-remark"><i><xsl:value-of select="$text"/></i></td></tr>
  </xsl:template>

</xsl:stylesheet>
