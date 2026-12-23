<?xml version="1.0" encoding="UTF-8"?>
<!--
  The strict renderer's lab-results view for the state of health description (tsk.xsl) of 8.1, 8.2 and 9.0, which are
  one file (sha256 e92b53e9…); the 8.0 entry adds labs-tsk-8.0.xsl beside it. The script stands in the page itself, and
  its template is LaboratoorsedUuringud. The script is a near copy of the one labs.xsl ports, so this module imports
  labs.xsl, with its corrections and its refusals, and changes only what the page does otherwise.

  As the page:
  - results stand under a date and a material; a group is one date, one material and one report;
  - no confirmation time is shown, so one that cannot be read has no words;
  - the group date needs only a day;
  - these documents give a result as text in one value and its unit in a second, empty one. The script reads the text of
    the first and the unit of the second, as labs.xsl does.

  Where the published page shows something wrong or not all, and this module does not follow it:
  - Sample date (product owner, 2026-12-22). The script looks for the sample date under "specimen", which the document
    calls ext:specimen, and groups by the time of the analysis instead: two samples of different days stand under the
    date of the first. Here each result stands under the date of its own sample. An analysis without one stands under its
    own time, else under the last time below it. The page groups by the last of these times and heads the group with the
    first, so a result can stand under the date of another; here one date is both. Each
    result has the day of the sample nearest to it: at its own observation, at a sub-analysis round it, from the inside out,
    or at the analysis. So the results of one analysis can stand in several groups. In each of them the names of the analysis
    and of the sub-analyses round the results stand above them, without a result, a unit or a reference; a status such as
    "cancelled" and a remark on the whole stay with the name. Where the nearest place has samples of several days, nobody can
    say which one is meant, and the unprocessable words stand for the date, in a group of that analysis alone, after all
    others. The rows are made as for one group and only then divided, so each result keeps its mark and its reference.
  - Notes (product owner, 2026-12-22). The page repeats the note of a main analysis under each analysis below it and
    leaves their own notes out. Here each note stands at its own analysis alone; one with several results has a row for
    each, and the note after each.
  - Long texts (product owner, 2026-12-22). The page cuts a result and an interpretation after 250 characters. Here
    they are whole; a run without a break may go on to the next line (wbr), which adds no character.
  - Material. The page names the material of a group's first analysis for all of them, though it groups by the
    material's code alone. Here two names are two groups. Product owner, 2026-12-22. The material is looked for like the date,
    on its own, with a time or without. Several in one place have the words, in a group like that for several days. One with a
    code and no name has the words too.
  - Results one level deeper than their analysis: as in labs.xsl (its correction row 14), which has the whole rule.
  - A result that no analysis holds has its names and the words below the table, as in labs.xsl.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:map="http://www.w3.org/2005/xpath-functions/map"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:fl="urn:forge-strict:labs"
    xmlns:forge="urn:forge-strict"
    exclude-result-prefixes="xs map urn fl forge">

  <xsl:import href="labs.xsl"/>

  <!-- A run of this many characters without white space may break. -->
  <xsl:variable name="fl:run" as="xs:integer" select="40"/>

  <!-- labs.xsl's fields without the confirmation time, which this page does not show. -->
  <xsl:template name="fl:common">
    <xsl:param name="a" as="element()"/>
    <xsl:param name="level" as="xs:integer"/>
    <xsl:param name="unit" as="xs:string"/>
    <xsl:param name="reference" as="xs:string?"/>
    <xsl:param name="text" as="xs:string"/>
    <xsl:param name="remark" as="xs:string"/>
    <xsl:param name="part" as="element()?"/>
    <xsl:param name="fl:analysis" as="element()" tunnel="yes"/>
    <xsl:param name="fl:fallback" as="xs:string+" tunnel="yes"/>
    <xsl:param name="fl:answer" as="element()?" tunnel="yes"/>
    <!-- The observations whose results stand in this row, else the one that it is of. -->
    <xsl:variable name="of" select="if ($level = 1) then ($fl:answer, $a)[1] else $a"/>
    <xsl:variable name="holders" select="if (exists($part)) then $part/.. else ($of, fl:inner($of))[exists(fl:said(.))]"/>
    <xsl:sequence select="fl:sample(if (exists($holders)) then $holders else $of, $fl:analysis, $fl:fallback)"/>
    <!-- What a name alone needs, in a group that has none of the results of this row. -->
    <xsl:attribute name="of" select="generate-id($a)"/>
    <xsl:attribute name="plain-name" select="fl:row-name($a, ())"/>
    <xsl:attribute name="said" select="exists($holders)"/>
    <xsl:attribute name="stopped" select="map:contains($fl:STATUS, fl:status($a))"/>
    <xsl:attribute name="level" select="$level"/>
    <xsl:attribute name="name" select="fl:row-name($a, $part)"/>
    <xsl:attribute name="unit" select="$unit"/>
    <xsl:if test="exists($reference)"><xsl:attribute name="reference" select="$reference"/></xsl:if>
    <xsl:attribute name="procedure-text" select="(fl:first-text(fl:kids($a, 'text')), '')[1]"/>
    <xsl:attribute name="text" select="$text"/>
    <xsl:attribute name="remark" select="$remark"/>
  </xsl:template>

  <!-- Convert.format(value, 'yyyyMMdd', 'dd.MM.yyyy'): the day alone. One out of range shows as written, as in labs.xsl. -->
  <xsl:function name="fl:day" as="xs:string">
    <xsl:param name="value" as="xs:string"/>
    <xsl:variable name="digits" select="substring($value, 1, 8)"/>
    <xsl:variable name="day" select="fl:date($digits, false())"/>
    <xsl:sequence select="if ($day = $digits) then $value else $day"/>
  </xsl:function>

  <!--
    As in labs.xsl, and a result of another sample than what is round it is told from others, so that it does not share
    their row. A sample that only repeats the day and the material changes nothing.
  -->
  <xsl:function name="fl:remarks" as="xs:string">
    <xsl:param name="holder" as="element()"/>
    <xsl:param name="a" as="element()?"/>
    <xsl:variable name="notes" select="fl:notes((fl:note-text(fl:path($holder, 'interpretationCode/originalText')),
        if ($holder is $a) then () else fl:first-text(fl:kids($holder, 'text'))))"/>
    <xsl:variable name="p" select="$holder/ancestor::*[fl:is(., 'procedure')][last()]"/>
    <xsl:variable name="own" select="if (empty($p)) then '' else string-join((fl:sample($holder, $p, '')[not(name() = 'time')] ! string(.), substring(fl:sample($holder, $p, '')[name() = 'time'], 1, 8)), '&#10;')"/>
    <xsl:variable name="round" select="if (empty($p)) then '' else string-join((fl:sample($holder/ancestor::*[fl:is(., 'procedure') or fl:is(., 'observation')][1], $p, '')[not(name() = 'time')] ! string(.), substring(fl:sample($holder/ancestor::*[fl:is(., 'procedure') or fl:is(., 'observation')][1], $p, '')[name() = 'time'], 1, 8)), '&#10;')"/>
    <xsl:sequence select="string-join(($notes, if ($own = $round) then () else $own,
        (: A result without a time does not share the row of one that has one. :)
        'undated'[exists($p) and fl:undated($holder, $p) and exists(fl:part-times($p))])[. != ''], '&#10;')"/>
  </xsl:function>

  <!-- The results of an analysis that no row reads have a line each after the table: a row would need a day and a material. -->
  <xsl:function name="fl:unread" as="element()*">
    <xsl:param name="p" as="element()"/>
    <xsl:sequence select="fl:elsewhere($p)"/>
  </xsl:function>

  <!-- As in labs.xsl. Each row is told which observation of the analysis it is of. -->
  <xsl:template name="fl:level1">
    <xsl:param name="p" as="element()"/>
    <xsl:variable name="analyses" select="fl:ana($p)"/>
    <xsl:choose>
      <xsl:when test="empty($analyses)">
        <xsl:call-template name="fl:level1-rows">
          <xsl:with-param name="p" select="$p"/>
          <xsl:with-param name="ana" select="()"/>
          <xsl:with-param name="children" select="true()"/>
          <xsl:with-param name="fl:answer" select="()" tunnel="yes"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:for-each select="$analyses">
          <xsl:call-template name="fl:level1-rows">
            <xsl:with-param name="p" select="$p"/>
            <xsl:with-param name="ana" select="."/>
            <xsl:with-param name="children" select="position() = last()"/>
            <xsl:with-param name="fl:answer" select="." tunnel="yes"/>
          </xsl:call-template>
        </xsl:for-each>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- ===== Samples ===== -->

  <xsl:function name="fl:sample-times" as="xs:string*">
    <xsl:param name="specimens" as="element()*"/>
    <xsl:sequence select="fl:moments(fl:path($specimens, 'ext:productOf/ext:process/ext:effectiveTime'))"/>
  </xsl:function>
  <!-- What times say. One given as a range with both ends on one day is that day. Any other is there, but names no day: like
       samples of several days it has the words. -->
  <xsl:function name="fl:moments" as="xs:string*">
    <xsl:param name="times" as="element()*"/>
    <xsl:sequence select="for $time in $times return
        if (normalize-space(fl:attr($time, 'value')) != '') then fl:attr($time, 'value')
        else if ($time/*[local-name() = ('low', 'high', 'center', 'width')] ! normalize-space(fl:attr(., 'value')) != '') then (fl:one-day($time), $fl:RANGE)[1]
        else ()"/>
  </xsl:function>
  <xsl:function name="fl:one-day" as="xs:string?">
    <xsl:param name="time" as="element()"/>
    <xsl:variable name="ends" select="for $end in ('low', 'high') return string(($time/*[local-name() = $end] ! fl:attr(., 'value'))[1]) ! normalize-space(.)"/>
    <xsl:sequence select="$ends[1][matches(., '^[0-9]{8}')][substring(., 1, 8) = substring($ends[2], 1, 8)] ! substring(., 1, 8)"/>
  </xsl:function>
  <xsl:variable name="fl:RANGE" as="xs:string" select="'a range'"/>
  <xsl:function name="fl:days" as="xs:string*">
    <xsl:param name="specimens" as="element()*"/>
    <xsl:sequence select="distinct-values(fl:sample-times($specimens) ! substring(., 1, 8))"/>
  </xsl:function>

  <!-- What stands below an analysis, at any depth, and is or holds a result. One may stand on a procedure too. -->
  <xsl:function name="fl:result-parts" as="element()*">
    <xsl:param name="p" as="element()"/>
    <xsl:sequence select="fl:path($p, 'entryRelationship/*')/descendant-or-self::*[fl:is-part(.)][some $o in descendant-or-self::*[fl:is-part(.)] satisfies exists(fl:said($o))]"/>
  </xsl:function>
  <xsl:function name="fl:is-part" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fl:is($e, 'observation') or fl:is($e, 'procedure')"/>
  </xsl:function>

  <!-- The times of those: a result below a part can have another day than the part. -->
  <xsl:function name="fl:part-times" as="xs:string*">
    <xsl:param name="p" as="element()"/>
    <xsl:sequence select="fl:moments(fl:kids(fl:result-parts($p), 'effectiveTime'))"/>
  </xsl:function>

  <!-- Whether neither a result nor anything round it within its analysis has a time. -->
  <xsl:function name="fl:undated" as="xs:boolean">
    <xsl:param name="holder" as="element()"/>
    <xsl:param name="p" as="element()"/>
    <xsl:sequence select="empty(fl:moments(fl:kids($holder/ancestor-or-self::*[. is $p or . >> $p][fl:is-part(.)], 'effectiveTime')))"/>
  </xsl:function>

  <!-- The materials, each once by its code and its name. -->
  <xsl:function name="fl:materials" as="map(*)*">
    <xsl:param name="specimens" as="element()*"/>
    <xsl:for-each-group select="fl:path($specimens, 'ext:specimenNatural/ext:code')[normalize-space(string(fl:attr(., 'code')) || fl:attr(., 'displayName')) != '']"
        group-by="string(fl:attr(., 'code')) || '&#10;' || upper-case(string(fl:attr(., 'displayName')))" collation="http://www.w3.org/2005/xpath-functions/collation/codepoint">
      <xsl:sequence select="map{'code': string(fl:attr(., 'code')), 'name': upper-case(string(fl:attr(., 'displayName')))}"/>
    </xsl:for-each-group>
  </xsl:function>

  <!-- The specimens of the place nearest to an observation that has one of the kind, within its analysis. -->
  <xsl:function name="fl:nearest" as="element()*">
    <xsl:param name="holder" as="element()"/>
    <xsl:param name="p" as="element()"/>
    <xsl:param name="kind" as="function(element()*) as item()*"/>
    <xsl:sequence select="fl:kids($holder/ancestor-or-self::*[. is $p or . >> $p][exists($kind(fl:kids(., 'ext:specimen')))][1], 'ext:specimen')"/>
  </xsl:function>

  <!--
    The sample of a row: its day and its material, or that there are several. "several" makes the group of a row one of its
    own analysis. Without a sample time the day is that of the analysis, or
    one of its parts when it has none; parts of several days are like samples of several days. A result without any time
    beside others of one day has no day (proposed 2026-12-23).
  -->
  <xsl:function name="fl:sample" as="attribute()*">
    <xsl:param name="holders" as="element()+"/>
    <xsl:param name="p" as="element()"/>
    <xsl:param name="fallback" as="xs:string+"/>
    <!-- The one day of the others is not that of a result without any time. -->
    <xsl:variable name="one-day" select="not($fallback = $fl:RANGE) and count(distinct-values($fallback ! substring(., 1, 8))) = 1"/>
    <xsl:variable name="times" select="$holders ! (let $t := fl:sample-times(fl:nearest(., $p, fl:sample-times#1)) return if (exists($t)) then $t else if ($one-day and fl:undated(., $p)) then '' else $fallback)"/>
    <xsl:variable name="days" select="distinct-values($times ! (if (. = $fl:RANGE) then ('from', 'to') else substring(., 1, 8)))"/>
    <xsl:variable name="found" select="$holders ! fl:materials(fl:nearest(., $p, fl:materials#1))"/>
    <xsl:variable name="materials" select="distinct-values($found ! (?code || '&#10;' || ?name))"/>
    <xsl:attribute name="time" select="if (count($days) gt 1) then '' else $times[1]"/>
    <xsl:attribute name="days" select="count($days)"/>
    <xsl:attribute name="materials" select="count($materials)"/>
    <xsl:attribute name="code" select="if (count($materials) = 1) then $found[1]?code else ''"/>
    <xsl:attribute name="material" select="if (count($materials) = 1) then $found[1]?name[normalize-space(.) != ''] else ''"/>
  </xsl:function>

  <xsl:function name="fl:group-key" as="xs:string">
    <xsl:param name="row" as="element()"/>
    <xsl:sequence select="string-join((if (number($row/@days) gt 1) then 'several' else substring($row/@time, 1, 8), $row/@code, $row/@material,
        if (number($row/@materials) gt 1) then 'several' else ''), '&#10;')"/>
  </xsl:function>

  <!-- Whether a row has something of its own to show, so that it must stand in the group of its own sample. -->
  <xsl:function name="fl:own" as="xs:boolean">
    <xsl:param name="row" as="element(fl:row)"/>
    <xsl:sequence select="$row/@said = 'true' or empty($row/fl:row) or $row/@unit != '' or not($row/@reference = '')
        or exists($row/fl:result[@unshown or normalize-space(@value) != ''])"/>
  </xsl:function>

  <!-- The rows of one analysis that belong to a group, each below the names of what is round it. -->
  <xsl:template name="fl:rows-of" as="element(fl:row)*">
    <xsl:param name="rows" as="element(fl:row)*"/>
    <xsl:param name="key" as="xs:string"/>
    <xsl:for-each select="$rows">
      <xsl:variable name="row" select="."/>
      <xsl:variable name="here" select="fl:own(.) and fl:group-key(.) = $key"/>
      <xsl:variable name="below" as="element(fl:row)*">
        <xsl:call-template name="fl:rows-of"><xsl:with-param name="rows" select="fl:row"/><xsl:with-param name="key" select="$key"/></xsl:call-template>
      </xsl:variable>
      <xsl:choose>
        <xsl:when test="$here">
          <xsl:copy><xsl:copy-of select="@*, fl:result"/><xsl:sequence select="$below"/></xsl:copy>
        </xsl:when>
        <xsl:when test="empty($below)"/>
        <!-- A row of the same analysis with another result stands above already. -->
        <xsl:when test="$rows[. &lt;&lt; $row][@of = $row/@of][fl:own(.) and fl:group-key(.) = $key]"><xsl:sequence select="$below"/></xsl:when>
        <xsl:otherwise>
          <xsl:copy>
            <xsl:copy-of select="@level, @procedure-text"/>
            <xsl:attribute name="name" select="@plain-name"/>
            <xsl:attribute name="unit"/>
            <xsl:attribute name="reference"/>
            <!-- What is said of a result stays with it; without one it is said of all that stands below. -->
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
    <xsl:variable name="sections" select="$root/descendant::*[fl:is(., 'section')][not(ancestor::*[fl:is(., 'text')])]
        [fl:kids(., 'code')[fl:attr(., 'code') = 'ANA']]"/>
    <!-- Each analysis once for each group that it has results in. -->
    <xsl:variable name="keyed" as="element(fl:p)*">
      <xsl:for-each select="fl:path($sections, 'entry/procedure')">
        <xsl:variable name="p" select="."/>
        <xsl:variable name="index" select="position()"/>
        <!-- getTime without a sample: the time of the analysis, else the last time below it. The page puts parts of several
             days under the last; here the parts that have a result decide, and all their days are kept. -->
        <xsl:variable name="own" select="fl:moments(fl:kids($p, 'effectiveTime')[1])"/>
        <!-- Where a part with a result has a sample, the day of that sample says nothing of the others: they have the words. -->
        <xsl:variable name="below" select="if (exists($own)) then ()
            else if (fl:result-parts($p)[exists(fl:sample-times(fl:kids(., 'ext:specimen')))]) then $fl:RANGE
            else fl:part-times($p)"/>
        <xsl:variable name="fallback" select="if ($below = $fl:RANGE or count(distinct-values($below ! substring(., 1, 8))) gt 1) then $below else (($own, $below[last()])[. != ''], '')[1]"/>
        <xsl:variable name="made" as="element(fl:p)">
          <fl:p>
            <xsl:call-template name="fl:level1">
              <xsl:with-param name="p" select="$p"/>
              <xsl:with-param name="fl:analysis" select="$p" tunnel="yes"/>
              <xsl:with-param name="fl:fallback" select="$fallback" tunnel="yes"/>
            </xsl:call-template>
          </fl:p>
        </xsl:variable>
        <xsl:variable name="report" select="(fl:first-attr(fl:path($p, 'reference/externalDocument/id'), 'extension'), '')[1]"/>
        <xsl:for-each-group select="$made//fl:row[fl:own(.)]" group-by="fl:group-key(.)" collation="http://www.w3.org/2005/xpath-functions/collation/codepoint">
          <xsl:variable name="alone" select="number(@days) gt 1 or number(@materials) gt 1"/>
          <fl:p key="{string-join((current-grouping-key(), $report, if ($alone) then $index else 0), '&#10;')}" alone="{if ($alone) then $index else 0}" several-days="{number(@days) gt 1}"
              time="{fl:bmp(@time)}" material="{@material}" nameless="{number(@materials) gt 1 or @code != '' and @material = ''}">
            <xsl:call-template name="fl:rows-of">
              <xsl:with-param name="rows" select="$made/fl:row"/>
              <xsl:with-param name="key" select="current-grouping-key()"/>
            </xsl:call-template>
          </fl:p>
        </xsl:for-each-group>
      </xsl:for-each>
    </xsl:variable>
    <xsl:variable name="groups" as="element(fl:group)*">
      <xsl:for-each-group select="$keyed" group-by="@key" collation="http://www.w3.org/2005/xpath-functions/collation/codepoint">
        <fl:group order="{position()}" date="{if (@several-days = 'true') then '' else fl:day(string(@time))}">
          <xsl:copy-of select="@time, @material, @nameless, @alone, @several-days, current-group()/fl:row"/>
        </fl:group>
      </xsl:for-each-group>
    </xsl:variable>
    <!-- The page's order, as in labs.xsl: newest first by text, ties in reverse. Those of one analysis alone come last, in
         the order of the document. -->
    <xsl:perform-sort select="$groups">
      <xsl:sort select="xs:integer(@alone)"/>
      <xsl:sort select="if (@alone = '0') then string(@time) else ''" order="descending" collation="http://www.w3.org/2005/xpath-functions/collation/codepoint"/>
      <xsl:sort select="if (@alone = '0') then -xs:integer(@order) else xs:integer(@order)"/>
    </xsl:perform-sort>
  </xsl:template>

  <!-- ===== The view ===== -->

  <xsl:template name="LaboratoorsedUuringud">
    <!-- As in labs.xsl: a row keeps what cannot be shown in it to itself, and without the date of a group nobody can say
         which results belong together, so then the words stand for the table. -->
    <xsl:variable name="groups" as="element()*">
      <xsl:try>
        <xsl:call-template name="fl:groups"><xsl:with-param name="root" select="/*"/></xsl:call-template>
        <xsl:catch errors="forge:UNSAFE_FIDELITY"><fl:unshown/></xsl:catch>
      </xsl:try>
    </xsl:variable>
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
      <div>
        <hr/>
        <h2>Laboratoorsed uuringud</h2>
        <br/>
        <div>
          <xsl:choose>
            <xsl:when test="$groups[self::fl:unshown]"><xsl:call-template name="fl:words"/></xsl:when>
            <xsl:otherwise>
              <table>
                <thead>
                  <tr><th>Analüüs</th><th>Tulemus</th><th>Ühik</th><th>Ref.väärtus</th></tr>
                </thead>
                <xsl:for-each select="$groups">
                  <tbody>
                    <tr><th colspan="4">Kuupäev: <xsl:choose><xsl:when test="@several-days = 'false'"><xsl:value-of select="if (normalize-space(@date)) then @date else $fl:NONE"/></xsl:when><xsl:otherwise><xsl:call-template name="fl:words"/></xsl:otherwise></xsl:choose><xsl:if test="@material != '' or @nameless = 'true'">, Materjal: <xsl:call-template name="fl:long"><xsl:with-param name="text" select="@material"/></xsl:call-template></xsl:if><xsl:if test="@nameless = 'true'"><xsl:if test="@material != ''">, </xsl:if><xsl:call-template name="fl:words"/></xsl:if></th></tr>
                    <xsl:apply-templates select="fl:row" mode="fl:row"/>
                  </tbody>
                </xsl:for-each>
              </table>
              <xsl:call-template name="fl:unplaced"/>
            </xsl:otherwise>
          </xsl:choose>
        </div>
      </div>
    </xsl:for-each>
  </xsl:template>

  <xsl:template match="fl:row" mode="fl:row">
    <xsl:variable name="level" select="xs:integer(@level)"/>
    <xsl:variable name="shape" select="if (@unit != '') then 1 else if (not(@reference = '')) then 2 else 3"/>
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
    <tr>
      <td>
        <xsl:value-of select="string-join((for $i in 2 to $level return $fl:indent), '')"/>
        <xsl:call-template name="fl:long"><xsl:with-param name="text" select="@name"/></xsl:call-template>
      </td>
      <xsl:choose>
        <xsl:when test="$shape = 1"><td><xsl:sequence select="$results"/></td></xsl:when>
        <xsl:when test="$shape = 2"><td colspan="2"><xsl:sequence select="$results"/></td></xsl:when>
        <xsl:otherwise><td colspan="3"><xsl:sequence select="$results"/></td></xsl:otherwise>
      </xsl:choose>
      <xsl:if test="$shape = 1"><td><xsl:call-template name="fl:long"><xsl:with-param name="text" select="@unit"/></xsl:call-template></td></xsl:if>
      <xsl:if test="$shape le 2">
        <td>
          <xsl:choose>
            <xsl:when test="empty(@reference)"><xsl:call-template name="fl:words"/></xsl:when>
            <xsl:otherwise><xsl:call-template name="fl:long"><xsl:with-param name="text" select="@reference"/></xsl:call-template></xsl:otherwise>
          </xsl:choose>
        </td>
      </xsl:if>
    </tr>
    <xsl:if test="@procedure-text != ''">
      <xsl:call-template name="fl:remark"><xsl:with-param name="text" select="$fl:procedure-label || @procedure-text"/></xsl:call-template>
    </xsl:if>
    <xsl:if test="@text != ''">
      <xsl:call-template name="fl:remark"><xsl:with-param name="text" select="$fl:text-label || (if ($fl:text-label = '') then '' else ' ') || @text"/></xsl:call-template>
    </xsl:if>
    <xsl:if test="@remark != ''">
      <xsl:call-template name="fl:remark"><xsl:with-param name="text" select="$fl:remark-label || @remark"/></xsl:call-template>
    </xsl:if>
    <xsl:apply-templates select="fl:row" mode="fl:row"/>
  </xsl:template>

  <xsl:template match="fl:result" mode="fl:result">
    <xsl:variable name="value">
      <xsl:call-template name="fl:long"><xsl:with-param name="text" select="@value"/></xsl:call-template>
    </xsl:variable>
    <!-- The page only colours the text, so it shows nothing for a result that is not given (HTML policy rule 12). -->
    <xsl:variable name="marker" select="if (matches(@value, '[^\s\p{Z}\p{Cc}\p{Cf}]')) then $fl:abnormal-marker else ''"/>
    <xsl:choose>
      <xsl:when test="@normal = 'false' and @bold = 'true'"><strong><b><xsl:sequence select="$value"/></b></strong><xsl:value-of select="$marker"/></xsl:when>
      <xsl:when test="@normal = 'false'"><strong><xsl:sequence select="$value"/></strong><xsl:value-of select="$marker"/></xsl:when>
      <xsl:when test="@bold = 'true'"><b><xsl:sequence select="$value"/></b></xsl:when>
      <xsl:otherwise><xsl:sequence select="$value"/></xsl:otherwise>
    </xsl:choose>
    <xsl:if test="@beside != ''"><xsl:value-of select="' ' || @beside"/></xsl:if>
  </xsl:template>

  <xsl:template name="fl:remark">
    <xsl:param name="text" as="xs:string"/>
    <tr><td/><td colspan="3"><i><xsl:call-template name="fl:long"><xsl:with-param name="text" select="$text"/></xsl:call-template></i></td></tr>
  </xsl:template>

  <!-- The text as it is, with a place to break after every $fl:run characters of a run without white space. -->
  <xsl:template name="fl:long">
    <xsl:param name="text" as="xs:string"/>
    <xsl:analyze-string select="$text" regex="\S{{{$fl:run + 1},}}">
      <xsl:matching-substring>
        <xsl:variable name="run" select="."/>
        <xsl:for-each select="0 to (string-length($run) - 1) idiv $fl:run">
          <xsl:if test=". gt 0"><wbr/></xsl:if>
          <xsl:value-of select="substring($run, . * $fl:run + 1, $fl:run)"/>
        </xsl:for-each>
      </xsl:matching-substring>
      <xsl:non-matching-substring><xsl:value-of select="."/></xsl:non-matching-substring>
    </xsl:analyze-string>
  </xsl:template>

</xsl:stylesheet>
