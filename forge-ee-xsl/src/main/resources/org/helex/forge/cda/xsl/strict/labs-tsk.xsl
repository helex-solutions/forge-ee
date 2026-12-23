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
    first, so a result can stand under the date of another; here one date is both. An analysis with samples of different
    days, its own or below it, has the unprocessable words in the place of the date: nobody can say there which result has
    which day. It stands alone, after all others. Two samples of one day are of that day.
  - Notes (product owner, 2026-12-22). The page repeats the note of a main analysis under each analysis below it and
    leaves their own notes out. Here each note stands at its own analysis alone; one with several results has a row for
    each, and the note after each.
  - Long texts (product owner, 2026-12-22). The page cuts a result and an interpretation after 250 characters. Here
    they are whole; a run without a break may go on to the next line (wbr), which adds no character.
  - Material. The page names the material of a group's first analysis for all of them, though it groups by the
    material's code alone. Here two names are two groups. Product owner, 2026-12-22. An analysis of several materials, its own or below it, has
    all their names in the heading, where the page has the first: its results do not say which one they come from. One with a code and no name has the
    unprocessable words there.
  - Results one level deeper than their analysis: as in labs.xsl (its correction row 14), which has the whole rule.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:fl="urn:forge-strict:labs"
    xmlns:forge="urn:forge-strict"
    exclude-result-prefixes="xs urn fl forge">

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

  <xsl:template name="fl:groups" as="element(fl:group)*">
    <xsl:param name="root" as="element()"/>
    <xsl:variable name="sections" select="$root/descendant::*[fl:is(., 'section')][not(ancestor::*[fl:is(., 'text')])]
        [fl:kids(., 'code')[fl:attr(., 'code') = 'ANA']]"/>
    <xsl:variable name="procedures" select="fl:path($sections, 'entry/procedure')"/>
    <xsl:variable name="keyed" as="element(fl:p)*">
      <xsl:for-each select="$procedures">
        <xsl:variable name="p" select="."/>
        <xsl:variable name="below" select="$p/descendant::*[fl:is(., 'ext:specimen')] except fl:kids($p, 'ext:specimen')"/>
        <xsl:variable name="material" select="fl:path($p, 'ext:specimen/ext:specimenNatural/ext:code'), fl:path($below, 'ext:specimenNatural/ext:code')"/>
        <xsl:variable name="sampled" select="fl:path($p, 'ext:specimen/ext:productOf/ext:process/ext:effectiveTime')"/>
        <!-- getTime: the analysis' first sample, else its own time, else the last time below it. Its day is the key of the group
             and the heading, so that no result stands under the date of another. Samples of different days have no one date. -->
        <xsl:variable name="time" select="fl:bmp((
            fl:first-attr($sampled, 'value'),
            fl:first-attr(fl:kids($p, 'effectiveTime'), 'value'),
            fl:attr-list(fl:path($p, 'entryRelationship/*/effectiveTime'), 'value')[last()],
            fl:attr-list(fl:path($p, 'entryRelationship/*/entryRelationship/*/effectiveTime'), 'value')[last()])[. != ''][1] || '')"/>
        <xsl:variable name="days" select="distinct-values((($time, fl:attr-list($sampled, 'value'),
            fl:attr-list(fl:path($below, 'ext:productOf/ext:process/ext:effectiveTime'), 'value')) ! normalize-space(.))[. != ''] ! substring(., 1, 8))"/>
        <!-- The place in the document of an analysis that has no one day; 0 for all others. -->
        <xsl:variable name="undated" select="if (count($days) gt 1) then position() else 0"/>
        <fl:p index="{position()}" undated="{$undated}" material="{string-join(distinct-values(fl:attr-list($material, 'displayName')[normalize-space(.) != ''] ! upper-case(.)), ', ')}"
            code="{string-join(distinct-values(fl:attr-list($material, 'code')), ' ')}" nameless="{exists($material[fl:attr(., 'code') != ''][normalize-space(fl:attr(., 'displayName')) = ''])}" time="{$time}" day="{substring($time, 1, 8)}"
            report="{(fl:first-attr(fl:path($p, 'reference/externalDocument/id'), 'extension'), '')[1]}"/>
      </xsl:for-each>
    </xsl:variable>
    <xsl:variable name="groups" as="element(fl:group)*">
      <xsl:for-each-group select="$keyed" group-by="@undated, @day, @code, @material, @nameless, @report" composite="yes"
          collation="http://www.w3.org/2005/xpath-functions/collation/codepoint">
        <xsl:variable name="time" select="string(current-group()[1]/@time)"/>
        <fl:group undated="{current-group()[1]/@undated}" time="{$time}" order="{position()}" date="{fl:day($time)}" material="{current-group()[1]/@material}" nameless="{current-group()[1]/@nameless}">
          <xsl:for-each select="current-group()">
            <xsl:call-template name="fl:level1"><xsl:with-param name="p" select="$procedures[xs:integer(current()/@index)]"/></xsl:call-template>
          </xsl:for-each>
        </fl:group>
      </xsl:for-each-group>
    </xsl:variable>
    <!-- The page's order, as in labs.xsl: newest first by text, ties in reverse. Those without one day come last, in the
         order of the document. -->
    <xsl:perform-sort select="$groups">
      <xsl:sort select="xs:integer(@undated)"/>
      <xsl:sort select="@time" order="descending" collation="http://www.w3.org/2005/xpath-functions/collation/codepoint"/>
      <xsl:sort select="xs:integer(@order)" order="descending"/>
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
                    <tr><th colspan="4">Kuupäev: <xsl:choose><xsl:when test="@undated = '0'"><xsl:value-of select="@date"/></xsl:when><xsl:otherwise><xsl:call-template name="fl:words"/></xsl:otherwise></xsl:choose><xsl:if test="@material != '' or @nameless = 'true'">, Materjal: <xsl:call-template name="fl:long"><xsl:with-param name="text" select="@material"/></xsl:call-template></xsl:if><xsl:if test="@nameless = 'true'"><xsl:if test="@material != ''">, </xsl:if><xsl:call-template name="fl:words"/></xsl:if></th></tr>
                    <xsl:apply-templates select="fl:row" mode="fl:row"/>
                  </tbody>
                </xsl:for-each>
              </table>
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
