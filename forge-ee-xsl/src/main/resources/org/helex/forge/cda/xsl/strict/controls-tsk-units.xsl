<?xml version="1.0" encoding="UTF-8"?>
<!--
  The laboratory table of the description of the state of health (tsk.xsl) of 6.1 and 7.0, with a row for each result.
  It replaces the template LaboratoorsedUuringud (7.0/tsk.xsl:2433 to 2594, the same in 6.1) and has its headings, columns
  and cells. The published templates Kuupäev, Referents and LaboriVäärtus still write the dates, references and results.

  The published page writes the first unit it finds anywhere in the analysis into its first row, so a first result 5
  without a unit, before 72 mmol/L, reads 5 mmol/L. It writes several results of one parameter without a space, so 5 and
  72 read 572. Product owner, 2026-12-22: a result without a unit has an empty cell and none takes over the unit of
  another; several results of one parameter always have a row each, also when all else is the same. Each result
  stands beside its own date: its own time, else that of the observation round it, else that of its sample, else that of the
  analysis. The page writes one date beside them all, that of the first sample. Where a result has no time of its own and
  its analysis has samples of different times, nobody can say which one is its date, so the unprocessable words stand there.
  A result without any date says so: an empty cell below a date would read as that date.

  What cannot be given a right row refuses the document: see the calls of ft:refuse.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:ext="urn:hl7-EE-DL-Ext:v1"
    xmlns:ft="urn:forge-strict:tsk-units"
    xmlns:fu="urn:forge-strict:units"
    exclude-result-prefixes="#all">

  <!-- The renderer writes the word in place of a stopped result (StrictDenied); this has the lines for what no row says. -->
  <xsl:import href="units.xsl"/>

  <!-- Set by the renderer for each render: the place of the unprocessable words needs it. -->
  <xsl:param name="forge-strict-nonce"/>
  <!-- In place of a date or a result that the document does not have, in its language. -->
  <xsl:variable name="ft:NONE" as="xs:string" select="
      (map{'RUS': '[не указано]', 'ENG': '[not recorded]'}(upper-case(normalize-space((/urn:ClinicalDocument/urn:languageCode/@code)[1]))),
       '[ei ole märgitud]')[1]"/>
  <!-- Stands for a date that cannot be told. No time in a document has this form. -->
  <xsl:variable name="ft:MANY" as="xs:string" select="'?'"/>

  <xsl:function name="ft:refuse">
    <xsl:param name="reason" as="xs:string"/>
    <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), $reason)"/>
  </xsl:function>

  <!-- Whether a value says something: a number, a name, a code or a text. One that holds a unit alone does not. -->
  <xsl:function name="ft:says" as="xs:boolean">
    <xsl:param name="value" as="element()"/>
    <xsl:sequence select="normalize-space($value) != ''
        or exists($value/descendant-or-self::*/(@value | @code | @displayName)[normalize-space(.) != ''])"/>
  </xsl:function>

  <!-- What the published template draws of a value or reference that says something. Nothing but a sign loses it. -->
  <xsl:function name="ft:drawn" as="xs:string">
    <xsl:param name="value" as="element()"/>
    <xsl:param name="drawn" as="xs:string"/>
    <xsl:sequence select="if (ft:says($value) and translate(normalize-space($drawn), '&lt;&gt;= ', '') = '')
        then ft:refuse('a value or reference that the table would leave out') else $drawn"/>
  </xsl:function>

  <!-- The results of a parameter: its own, then those one level deeper, in the order of the document. -->
  <xsl:function name="ft:results" as="element()*">
    <xsl:param name="parameter" as="element()?"/>
    <xsl:sequence select="$parameter/urn:value[ft:says(.)],
        $parameter/urn:entryRelationship/urn:observation/urn:value[ft:says(.)]"/>
  </xsl:function>

  <!--
    The unit of a result: its own, or that of a value beside it which holds nothing else, as these documents give the
    unit of a result written as text. Such a unit beside several results belongs to none that can be told.
  -->
  <xsl:function name="ft:unit" as="xs:string">
    <xsl:param name="result" as="element()"/>
    <xsl:variable name="apart" select="distinct-values($result/../urn:value[not(ft:says(.))]/@unit[. != ''])"/>
    <xsl:variable name="within" select="distinct-values($result/(urn:low, urn:high, urn:center)/@unit[. != ''])"/>
    <xsl:variable name="own" select="string(($result/@unit[. != ''], $within)[1])"/>
    <xsl:sequence select="if ($within != $own or $result/(urn:numerator, urn:denominator)/descendant-or-self::*/@unit[not(. = ('', '1'))])
          then ft:refuse('a result of several units')
        else if (empty($apart)) then $own
        else if (count($result/../urn:value[ft:says(.)]) gt 1 or count($apart) gt 1 or not($own = ('', $apart)))
          then ft:refuse('a unit that may belong to several results')
        else string($apart)"/>
  </xsl:function>

  <!-- The time of a row: that of the result, else of its parameter; of a parameter without a result, any it has. -->
  <xsl:function name="ft:time" as="xs:string">
    <xsl:param name="row" as="element()"/>
    <xsl:variable name="times" select="if ($row/self::urn:value) then reverse($row/ancestor::urn:observation/ft:moment(urn:effectiveTime[1]))
        else ($row/urn:observation/urn:effectiveTime/ft:moment(.), $row/urn:observation/urn:entryRelationship/urn:observation/urn:effectiveTime/ft:moment(.))"/>
    <xsl:sequence select="string($times[normalize-space(.)][1])"/>
  </xsl:function>

  <!-- What a time says. One given as a range is there, but the column has no place for it, unless both ends are on one day. -->
  <xsl:function name="ft:moment" as="xs:string">
    <xsl:param name="time" as="element()?"/>
    <xsl:sequence select="if (normalize-space($time/@value)) then (if (ft:no-day(normalize-space($time/@value))) then $ft:MANY else string($time/@value))
        else if ($time/*[local-name() = ('low', 'high', 'center', 'width')]/@value[normalize-space(.)]) then (ft:one-day($time), $ft:MANY)[1] else ''"/>
  </xsl:function>
  <!-- Whether a time of eight digits or more begins with no day of the calendar, such as 20149999. -->
  <xsl:function name="ft:no-day" as="xs:boolean">
    <xsl:param name="value" as="xs:string"/>
    <xsl:sequence select="matches($value, '^[0-9]{8}') and not(replace(substring($value, 1, 8), '(....)(..)(..)', '$1-$2-$3') castable as xs:date)"/>
  </xsl:function>
  <xsl:function name="ft:one-day" as="xs:string?">
    <xsl:param name="time" as="element()"/>
    <xsl:variable name="ends" select="for $end in ('low', 'high') return normalize-space($time/*[local-name() = $end][1]/@value)"/>
    <xsl:sequence select="$ends[1][matches(., '^[0-9]{8}') and not(ft:no-day(.))][substring(., 1, 8) = substring($ends[2], 1, 8)] ! substring(., 1, 8)"/>
  </xsl:function>

  <!-- The time of the sample nearest to a row: at an observation round it, from the inside out, else at the analysis. -->
  <xsl:function name="ft:sampled" as="xs:string">
    <xsl:param name="row" as="element()"/>
    <xsl:variable name="near" select="($row/self::urn:entryRelationship/urn:observation | $row/ancestor-or-self::*[self::urn:observation or self::urn:procedure])
        [ext:specimen/ext:productOf/ext:process/ext:effectiveTime/ft:moment(.) != '']"/>
    <xsl:variable name="times" select="$near[last()]/ext:specimen/ext:productOf/ext:process/ext:effectiveTime/normalize-space(ft:moment(.))[. != '']"/>
    <!-- The column has the hour and the minute; what is the same to the minute is one time. -->
    <xsl:sequence select="if (count(distinct-values($times ! substring(., 1, 12))) gt 1) then $ft:MANY else string($times[1])"/>
  </xsl:function>

  <xsl:function name="ft:ranges" as="element()*">
    <xsl:param name="observation" as="element()?"/>
    <xsl:sequence select="$observation/urn:referenceRange[urn:observationRange/(urn:text | urn:value)[ft:says(.)]]"/>
  </xsl:function>

  <!-- The references of a result: its own or, where it has none, those of its parameter. -->
  <xsl:function name="ft:references" as="element()*">
    <xsl:param name="result" as="element()"/>
    <xsl:param name="parameter" as="element()"/>
    <xsl:sequence select="if (exists(ft:ranges($result/..))) then ft:ranges($result/..) else ft:ranges($parameter)"/>
  </xsl:function>

  <!--
    The unit of a reference, when it is another than that of the result beside it. The page leaves it out, so that 5 g/L
    beside 4 to 6 mg/L reads as within it. 10^9/L and 10*9/L are the same unit. Bounds of two units cannot be told apart.
  -->
  <xsl:function name="ft:other-unit" as="xs:string">
    <xsl:param name="reference" as="element()"/>
    <xsl:param name="unit" as="xs:string"/>
    <xsl:variable name="units" select="distinct-values($reference/descendant-or-self::*/@unit[not(normalize-space(.) = ('', '1'))] ! normalize-space(.))"/>
    <xsl:sequence select="if (every $each in $units satisfies translate($each, '^', '*') = translate(normalize-space($unit), '^', '*')) then ''
        else if (count(distinct-values($units ! translate(., '^', '*'))) gt 1) then ft:refuse('a reference of several units')
        else $units[1]"/>
  </xsl:function>

  <!-- A parameter whose results, references or names would be lost, or stand beside the wrong one. -->
  <xsl:template name="ft:check">
    <xsl:param name="parameter" as="element()"/>
    <xsl:variable name="results" select="ft:results($parameter)"/>
    <xsl:variable name="deeper" select="$parameter/urn:entryRelationship/urn:observation"/>
    <xsl:variable name="shown" select="$results ! ft:references(., $parameter)"/>
    <xsl:variable name="names" select="$parameter/urn:code/@code, 'ANA'"/>
    <xsl:choose>
      <xsl:when test="count($parameter/urn:code) gt 1">
        <xsl:sequence select="ft:refuse('a parameter with several names')"/>
      </xsl:when>
      <xsl:when test="$deeper[ft:says(.)]/urn:code/@code[not(. = $names)]">
        <xsl:sequence select="ft:refuse('a result with a name of its own, which the table has no place for')"/>
      </xsl:when>
      <xsl:when test="exists($results) and exists((ft:ranges($parameter), $deeper/ft:ranges(.)) except $shown)">
        <xsl:sequence select="ft:refuse('a reference that no result has')"/>
      </xsl:when>
      <xsl:when test="empty($results) and exists($deeper/ft:ranges(.))">
        <xsl:sequence select="ft:refuse('a reference without a result')"/>
      </xsl:when>
      <xsl:when test="exists($results) and exists(($parameter, $deeper)[not(urn:value[ft:says(.)])]/urn:value/@unit[. != ''])">
        <xsl:sequence select="ft:refuse('a unit apart from its result')"/>
      </xsl:when>
    </xsl:choose>
  </xsl:template>

  <xsl:template name="LaboratoorsedUuringud">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'ANA']">
      <div id="LaboratoorsedUuringud-block" class="data-block print-toggle">
        <a id="part-LaboratoorsedUuringud" class="bookmarklink"/>
        <hr/>
        <h2>Laboratoorsed uuringud</h2>
        <br/>
        <table class="white-table">
          <tr>
            <th>Kuupäev</th>
            <th colspan="2">Nimetus ja parameeter</th>
            <th>Referentsväärtus või otsustuspiir</th>
            <th>Tulemus</th>
            <th>Ühik</th>
            <th>Viide (link tervikdokumendile)</th>
          </tr>
          <xsl:for-each select="urn:entry/urn:procedure">
            <xsl:variable name="analysis" select="."/>
            <xsl:for-each select="urn:entryRelationship/urn:observation">
              <xsl:call-template name="ft:check"><xsl:with-param name="parameter" select="."/></xsl:call-template>
            </xsl:for-each>
            <!-- What stands in a row: a result, a parameter without one, or an analysis without a parameter. -->
            <xsl:variable name="rows" select="for $e in urn:entryRelationship
                return if (exists(ft:results($e/urn:observation))) then ft:results($e/urn:observation) else $e"/>
            <xsl:if test="exists(.//urn:value[not(ancestor::urn:observationRange)][ft:says(.)] except $rows)">
              <xsl:sequence select="ft:refuse('a result the table does not reach')"/>
            </xsl:if>
            <!-- The date of each row: its own, else that of its sample, else that of the analysis. -->
            <xsl:variable name="dates" as="xs:string*" select="for $row in (if (exists($rows)) then $rows else $analysis)
                return ((ft:time($row), ft:sampled($row), $analysis/urn:effectiveTime/ft:moment(.))[normalize-space(.)],
                    (: Elsewhere in the analysis there is a range, so the time is not missing. :)
                    $ft:MANY[$analysis//*:effectiveTime/ft:moment(.) = $ft:MANY], '')[1]"/>
            <xsl:for-each select="if (exists($rows)) then $rows else $analysis">
              <xsl:variable name="result" select="self::urn:value"/>
              <xsl:variable name="parameter" select="$analysis/urn:entryRelationship[. intersect current()/ancestor-or-self::*]/urn:observation"/>
              <xsl:variable name="unit" select="if ($result) then ft:unit($result)
                  else string-join(distinct-values(($parameter/urn:value, $parameter/urn:entryRelationship/urn:observation/urn:value)/@unit[. != '']), ' ')"/>
              <tr>
                <!-- Kuupäev -->
                <xsl:if test="position() = 1 or count(distinct-values($dates)) gt 1">
                  <td>
                    <xsl:if test="count(distinct-values($dates)) le 1"><xsl:attribute name="rowspan" select="count($rows)"/></xsl:if>
                    <xsl:variable name="place" select="position()"/>
                    <xsl:choose>
                      <xsl:when test="$dates[$place] = $ft:MANY"><span data-forge-strict="{$forge-strict-nonce}:part"/></xsl:when>
                      <xsl:when test="$dates[$place] = ''"><xsl:value-of select="$ft:NONE"/></xsl:when>
                      <xsl:otherwise>
                        <xsl:call-template name="Kuupäev">
                          <xsl:with-param name="kuupäev" select="$dates[$place]"/>
                        </xsl:call-template>
                      </xsl:otherwise>
                    </xsl:choose>
                  </td>
                </xsl:if>
                <xsl:if test="position() = 1">
                  <!-- Nimetus -->
                  <td rowspan="{count($rows)}">
                    <xsl:for-each select="$analysis/urn:code">
                      <span class="show-text-in-print"><xsl:value-of select="@code"/> - </span>
                      <xsl:value-of select="@displayName"/>
                    </xsl:for-each>
                  </td>
                </xsl:if>
                <!-- Parameeter -->
                <td>
                  <xsl:for-each select="$parameter/urn:code[not(@code = 'ANA')]">
                    <span class="show-text-in-print"><xsl:value-of select="@code"/> - </span>
                    <xsl:value-of select="@displayName"/>
                  </xsl:for-each>
                </td>
                <!-- Referentsväärtus või otsustuspiir -->
                <td>
                  <xsl:for-each select="for $last in (false(), true()) return (if ($result) then ft:references($result, $parameter) else ft:ranges($parameter))[(every $said in urn:observationRange/(urn:text, urn:value)[ft:says(.)] satisfies fu:half-ratio($said)) = $last]">
                    <xsl:if test="position() gt 1"><br/></xsl:if>
                    <xsl:for-each select="urn:observationRange/(urn:text, urn:value[not(fu:half-ratio(.))])">
                      <xsl:variable name="drawn" as="xs:string">
                        <xsl:value-of>
                          <xsl:call-template name="Referents">
                            <xsl:with-param name="ref" select="."/>
                          </xsl:call-template>
                        </xsl:value-of>
                      </xsl:variable>
                      <xsl:value-of select="ft:drawn(., $drawn)"/>
                      <xsl:value-of select="ft:other-unit(., $unit)"/>
                    </xsl:for-each><xsl:if test="urn:observationRange/urn:value[fu:half-ratio(.)]"><xsl:text> </xsl:text><span data-forge-strict="{$forge-strict-nonce}:part"/></xsl:if>
                  </xsl:for-each>
                </td>
                <!-- Tulemus -->
                <td>
                  <!-- An empty result and half a ratio, as in the other tables of these versions. -->
                  <xsl:if test="not($result) and fu:empty-result(($parameter, $parameter/urn:entryRelationship/urn:observation)/urn:value)">
                    <xsl:choose>
                      <xsl:when test="fu:not-recorded(($parameter, $parameter/urn:entryRelationship/urn:observation)/urn:value)"><xsl:value-of select="$ft:NONE"/></xsl:when>
                      <xsl:otherwise><span data-forge-strict="{$forge-strict-nonce}:part"/></xsl:otherwise>
                    </xsl:choose>
                  </xsl:if>
                  <xsl:if test="$result and fu:half-result($result)"><span data-forge-strict="{$forge-strict-nonce}:part"/></xsl:if>
                  <xsl:if test="$result and not(fu:half-result($result))">
                    <xsl:variable name="drawn" as="xs:string">
                      <xsl:value-of>
                        <xsl:call-template name="LaboriVäärtus">
                          <xsl:with-param name="andmed" select="$result"/>
                          <xsl:with-param name="kuva" select="'true'"/>
                        </xsl:call-template>
                      </xsl:value-of>
                    </xsl:variable>
                    <xsl:value-of select="ft:drawn($result, $drawn)"/>
                  </xsl:if>
                </td>
                <!-- Ühik -->
                <td>
                  <xsl:value-of select="$unit"/>
                </td>
                <!-- Viide (link tervikdokumendile) -->
                <xsl:if test="position() = 1">
                  <td rowspan="{count($rows)}">
                    <xsl:for-each select="if ($analysis/urn:reference) then $analysis/urn:reference else $analysis">
                      <xsl:if test="position() gt 1"><br/></xsl:if>
                      <a>
                        <xsl:value-of select="self::urn:reference/urn:externalDocument/urn:code/@displayName"/>
                        <xsl:text> nr </xsl:text>
                        <xsl:value-of select="self::urn:reference/urn:externalDocument/urn:id/@extension"/>
                      </a>
                    </xsl:for-each>
                  </td>
                </xsl:if>
              </tr>
            </xsl:for-each>
          </xsl:for-each>
        </table>
        <!-- The page looks for results in the analyses alone. Any other has its names and the unprocessable words, a line each. -->
        <!-- It does not look into a section inside this one either, not even for an analysis. -->
        <xsl:variable name="lost" select="(urn:entry | urn:component//urn:section/urn:entry)//(urn:observation | urn:procedure)[urn:value[ft:says(.)]] except urn:entry/urn:procedure/descendant-or-self::*"/>
        <!-- What was stopped and does not say so in a row. -->
        <xsl:for-each select="fu:stopped-lines((., urn:component//urn:section), $lost)"><p><xsl:value-of select="."/></p></xsl:for-each>
        <xsl:for-each select="$lost[not(fu:says-stopped(.))]">
          <p>
            <xsl:value-of select="distinct-values(ancestor-or-self::*[ancestor::urn:entry]/urn:code[1][not(@code = 'ANA')]/@displayName[normalize-space(.)]) ! (. || ': ')" separator=""/>
            <span data-forge-strict="{$forge-strict-nonce}:part"/>
          </p>
        </xsl:for-each>
      </div>
    </xsl:for-each>
  </xsl:template>

</xsl:stylesheet>
