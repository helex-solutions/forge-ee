<?xml version="1.0" encoding="UTF-8"?>
<!--
  The strict renderer's lab-results view for the state of health description (tsk.xsl) of 8.1, 8.2 and 9.0, which are
  one file (sha256 e92b53e9…); the 8.0 entry adds labs-tsk-8.0.xsl beside it. The script stands in the page itself, and
  its template is LaboratoorsedUuringud. The script is a near copy of the one labs.xsl ports, so this module imports
  labs.xsl, with its corrections and its refusals, and changes only what the page does otherwise.

  As the page:
  - results stand under a date and a material; a group is one date, one material and one report;
  - no confirmation time is shown, so one that cannot be read refuses nothing;
  - the group date needs only a day;
  - these documents give a result as text in one value and its unit in a second, empty one. The script reads the text of
    the first and the unit of the second, and so does this module. Two values that both hold something have a row each
    when their units differ, and are refused otherwise, as in labs.xsl.

  Where the published page shows something wrong or not all, and this module does not follow it:
  - Sample date (product owner, 2026-12-22). The script looks for the sample date under "specimen", which the document
    calls ext:specimen, and groups by the time of the analysis instead: two samples of different days stand under the
    date of the first. Here each result stands under the date of its own sample, as in labs.xsl.
  - Notes (product owner, 2026-12-22). The page repeats the note of a main analysis under each analysis below it and
    leaves their own notes out. Here each note stands once, at its own analysis.
  - Long texts (product owner, 2026-12-22). The page cuts a result and an interpretation after 250 characters. Here
    they are whole; a run without a break may go on to the next line (wbr), which adds no character.
  - Material. The page names the material of a group's first analysis for all of them, though it groups by the
    material's code alone. Here two names are two groups. Product owner, 2026-12-22.
  - Results one level deeper than their analysis: as in labs.xsl (its correction row 14), which has the whole rule.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:fl="urn:forge-strict:labs"
    exclude-result-prefixes="xs urn fl">

  <xsl:import href="labs.xsl"/>

  <!-- A run of this many characters without white space may break. -->
  <xsl:variable name="fl:run" as="xs:integer" select="40"/>

  <!-- labs.xsl's fields without the confirmation time, which this page does not show. -->
  <xsl:template name="fl:common">
    <xsl:param name="a" as="element()"/>
    <xsl:param name="level" as="xs:integer"/>
    <xsl:param name="unit" as="xs:string"/>
    <xsl:param name="reference" as="xs:string"/>
    <xsl:param name="text" as="xs:string"/>
    <xsl:param name="remark" as="xs:string"/>
    <xsl:param name="part" as="element()?"/>
    <xsl:attribute name="level" select="$level"/>
    <xsl:attribute name="name" select="fl:row-name($a, $part)"/>
    <xsl:attribute name="unit" select="$unit"/>
    <xsl:attribute name="reference" select="$reference"/>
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

  <!-- labs.xsl's rule, but for a first value followed by values that hold nothing to show: the first. -->
  <xsl:function name="fl:single" as="element()?">
    <xsl:param name="set" as="element()*"/>
    <xsl:param name="what" as="xs:string"/>
    <xsl:sequence select="
        if (count($set) le 1) then $set
        else if ($what = 'lab results' and (every $v in tail($set) satisfies fl:holds-nothing($v))) then head($set)
        else fl:refuse('several ' || $what || ' where the script reads one')"/>
  </xsl:function>

  <xsl:function name="fl:holds-nothing" as="xs:boolean">
    <xsl:param name="v" as="element()"/>
    <xsl:sequence select="empty($v/*) and normalize-space(string-join(
        ($v, fl:attr($v, 'value'), fl:attr($v, 'displayName'), fl:attr($v, 'code')), '')) = ''"/>
  </xsl:function>

  <xsl:template name="fl:groups" as="element(fl:group)*">
    <xsl:param name="root" as="element()"/>
    <xsl:variable name="sections" select="$root/descendant::*[fl:is(., 'section')][not(ancestor::*[fl:is(., 'text')])]
        [fl:kids(., 'code')[fl:attr(., 'code') = 'ANA']]"/>
    <xsl:variable name="procedures" select="fl:path($sections, 'entry/procedure')"/>
    <xsl:variable name="keyed" as="element(fl:p)*">
      <xsl:for-each select="$procedures">
        <xsl:variable name="p" select="."/>
        <xsl:variable name="sampled" select="fl:path($p, 'ext:specimen/ext:productOf/ext:process/ext:effectiveTime')"/>
        <xsl:variable name="material" select="fl:path($p, 'ext:specimen/ext:specimenNatural/ext:code')"/>
        <xsl:variable name="times" select="if (fl:first-has($sampled, 'value')) then fl:attr-list($sampled, 'value')
            else (fl:attr-list(fl:kids($p, 'effectiveTime'), 'value'), fl:attr-list(fl:path($p, 'entryRelationship/*/effectiveTime'), 'value'),
                  fl:attr-list(fl:path($p, 'entryRelationship/*/entryRelationship/*/effectiveTime'), 'value'))"/>
        <fl:p index="{position()}" material="{upper-case((fl:first-attr($material, 'displayName'), '')[1])}"
            code="{(fl:first-attr($material, 'code'), '')[1]}"
            day="{if (exists($times)) then substring(fl:bmp($times[last()]), 1, 8) else ''}"
            report="{(fl:first-attr(fl:path($p, 'reference/externalDocument/id'), 'extension'), '')[1]}"/>
      </xsl:for-each>
    </xsl:variable>
    <xsl:variable name="groups" as="element(fl:group)*">
      <xsl:for-each-group select="$keyed" group-by="@day, @code, @material, @report" composite="yes"
          collation="http://www.w3.org/2005/xpath-functions/collation/codepoint">
        <xsl:variable name="first" select="$procedures[xs:integer(current-group()[1]/@index)]"/>
        <!-- getTime: the first analysis' sample, else its own time, else the last time below it. -->
        <xsl:variable name="time" select="fl:bmp((
            fl:first-attr(fl:path($first, 'ext:specimen/ext:productOf/ext:process/ext:effectiveTime'), 'value'),
            fl:first-attr(fl:kids($first, 'effectiveTime'), 'value'),
            fl:attr-list(fl:path($first, 'entryRelationship/*/effectiveTime'), 'value')[last()],
            fl:attr-list(fl:path($first, 'entryRelationship/*/entryRelationship/*/effectiveTime'), 'value')[last()])[. != ''][1] || '')"/>
        <fl:group time="{$time}" order="{position()}" date="{fl:day($time)}" material="{current-group()[1]/@material}">
          <xsl:for-each select="current-group()">
            <xsl:call-template name="fl:level1"><xsl:with-param name="p" select="$procedures[xs:integer(current()/@index)]"/></xsl:call-template>
          </xsl:for-each>
        </fl:group>
      </xsl:for-each-group>
    </xsl:variable>
    <!-- The page's order, as in labs.xsl: newest first by text, ties in reverse. -->
    <xsl:perform-sort select="$groups">
      <xsl:sort select="@time" order="descending" collation="http://www.w3.org/2005/xpath-functions/collation/codepoint"/>
      <xsl:sort select="xs:integer(@order)" order="descending"/>
    </xsl:perform-sort>
  </xsl:template>

  <!-- ===== The view ===== -->

  <xsl:template name="LaboratoorsedUuringud">
    <xsl:variable name="groups" as="element(fl:group)*">
      <xsl:call-template name="fl:groups"><xsl:with-param name="root" select="/*"/></xsl:call-template>
    </xsl:variable>
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
      <div>
        <hr/>
        <h2>Laboratoorsed uuringud</h2>
        <br/>
        <div>
          <table>
            <thead>
              <tr><th>Analüüs</th><th>Tulemus</th><th>Ühik</th><th>Ref.väärtus</th></tr>
            </thead>
            <xsl:for-each select="$groups">
              <tbody>
                <tr><th colspan="4">Kuupäev: <xsl:value-of select="@date"/><xsl:if test="@material != ''">, Materjal: <xsl:call-template name="fl:long"><xsl:with-param name="text" select="@material"/></xsl:call-template></xsl:if></th></tr>
                <xsl:apply-templates select="fl:row" mode="fl:row"/>
              </tbody>
            </xsl:for-each>
          </table>
        </div>
      </div>
    </xsl:for-each>
  </xsl:template>

  <xsl:template match="fl:row" mode="fl:row">
    <xsl:variable name="level" select="xs:integer(@level)"/>
    <xsl:variable name="shape" select="if (@unit != '') then 1 else if (@reference != '') then 2 else 3"/>
    <xsl:variable name="results">
      <xsl:choose>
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
      <xsl:if test="$shape le 2"><td><xsl:call-template name="fl:long"><xsl:with-param name="text" select="@reference"/></xsl:call-template></td></xsl:if>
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
