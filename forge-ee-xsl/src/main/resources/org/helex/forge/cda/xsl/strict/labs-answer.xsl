<?xml version="1.0" encoding="UTF-8"?>
<!--
  The strict renderer's lab-results view for the referral answers 8.0, 8.1 and 9.0 (vastusSaatekirjale.xsl), whose page
  carries its lab script and template inline, the same in all three. labs.xsl reads values, references and flags as that
  script does; this module replaces what differs:
  - the analyses are grouped by specimen, in the order of the document, each specimen under its own lines (material,
    container, time taken; site; adequacy; remark), and a table has no confirmation time;
  - a row shows what the page shows of it in a box under the pointer, on a line of its own (owner's decision: its
    confirmation time and laboratory);
  - an analysis that was not done shows the text of its act, which says why, as its interpretation.

  As in labs.xsl, what the page shows wrongly is never reproduced. The corrections, proposed 2026-12-22:
  - an analysis with several results shows them all, as the other lab pages do (the first only on the page);
  - a value or interpretation that belongs to a sub-analysis with a row of its own shows there only (on the page also on
    the row above it, where that row has none), and an observation beside sub-procedures has such a row (none on the
    page);
  - each row shows its own confirmation time and laboratory (on the page a row keeps the box of the row before it when
    the two have the same name);
  - a specimen's site, adequacy and remark show also when it has no material, container or time (nowhere on the page);
  - two specimens that differ only in the name of their material, site or adequacy are two groups (one on the page,
    under the first one's name), and every specimen of an analysis is shown (the first only on the page). When they are
    of different days, the unprocessable words stand in the place of their time;
  - a result of a specimen of its own, below that of the analysis, has it in its line (on the page it stands under that of
    the analysis);
  - a result of which the row above names another specimen than its own says its own again, or that it has none (nothing on
    the page);
  - a specimen without a time says so, and so does a result for which the document has no time at all;
  - the text of an act shows at every level, and beside an interpretation (on the page not at level 2, and one of both);
  - a reference that is only a text shows at every level (on the page only at level 1).
  The corrections labs.xsl lists for values, units, references, flags, times and prefixes hold here too.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:fu="urn:forge-strict:units"
    xmlns:fl="urn:forge-strict:labs"
    xmlns:forge="urn:forge-strict"
    xmlns:map="http://www.w3.org/2005/xpath-functions/map"
    exclude-result-prefixes="xs urn fl forge map fu">

  <xsl:import href="labs.xsl"/>

  <xsl:variable name="fl:text-label" as="xs:string" select="'Tulemuse tõlgendus: '"/>
  <xsl:variable name="fl:time-column" as="xs:boolean" select="false()"/>

  <!-- ===== Specimens ===== -->

  <!--
    Every specimen of an analysis with what the page shows of it, '' for what it does not have. A time that cannot be shown is
    missing here: one that cannot be read, one from one day to another, and those of specimens of different days, since
    nobody can say which of them a result is of.
  -->
  <!-- The number of a container; when another one in the document has the same, also what it is a number of (its root). -->
  <xsl:function name="fl:container" as="xs:string">
    <xsl:param name="specimen" as="element()"/>
    <xsl:variable name="id" select="fl:kids($specimen, 'ext:id')[1]"/>
    <xsl:variable name="number" select="string(fl:attr($id, 'extension'))"/>
    <xsl:variable name="root" select="string(fl:attr($id, 'root'))"/>
    <xsl:sequence select="$number || (if ($number != '' and $root != '' and (some $other in root($specimen)//*[local-name() = 'specimen'] ! fl:kids(., 'ext:id')[1]
        satisfies fl:attr($other, 'extension') = $number and not(fl:attr($other, 'root') = $root))) then ' (' || $root || ')' else '')"/>
  </xsl:function>

  <xsl:function name="fl:specimens" as="element(fl:specimen)*">
    <xsl:param name="a" as="element()"/>
    <xsl:variable name="all" as="element(fl:specimen)*">
      <xsl:for-each select="fl:kids($a, 'ext:specimen')">
        <xsl:variable name="natural" select="fl:kids(., 'ext:specimenNatural')"/>
        <xsl:variable name="process" select="fl:path(., 'ext:productOf/ext:process')"/>
        <xsl:variable name="adequacy" select="fl:path(., 'ext:subjectOf1/ext:specimenObservationEvent/ext:value')"/>
        <xsl:variable name="times" select="fl:specimen-times(.)"/>
        <xsl:variable name="time" as="xs:string?">
          <xsl:try>
            <xsl:variable name="read" select="distinct-values($times ! fl:sure-time(.))"/>
            <xsl:sequence select="if (count($read) le 1) then ($read, '')[1]
                else if (count(distinct-values($read ! substring(., 1, 10))) = 1) then substring($read[1], 1, 10) else ()"/>
            <xsl:catch errors="forge:UNSAFE_FIDELITY" select="()"/>
          </xsl:try>
        </xsl:variable>
        <!-- What the script groups by, and the names the page shows: a specimen may have a name and no code. -->
        <fl:specimen substance="{upper-case(string(fl:first-attr(fl:kids($natural, 'ext:code'), 'displayName')))}"
            container="{fl:container(.)}"
            site="{fl:first-attr(fl:kids($process, 'ext:targetSiteCode'), 'displayName')}"
            adequacy="{string-join(distinct-values($adequacy ! string(fl:attr(., 'displayName'))[normalize-space(.)]), '; ')}"
            remark="{fl:note-text(fl:kids($natural, 'ext:desc'))}"
            material="{fl:first-attr(fl:kids($natural, 'ext:code'), 'code')}"
            root="{fl:first-attr(fl:kids(., 'ext:id'), 'root')}"
            taken="{$times}"
            place="{fl:first-attr(fl:kids($process, 'ext:targetSiteCode'), 'code')}"
            fit="{$adequacy ! fl:attr(., 'code')}">
          <xsl:if test="$adequacy[not(normalize-space(fl:attr(., 'displayName')))][normalize-space(fl:attr(., 'code'))]"><xsl:attribute name="unnamed-fit" select="true()"/></xsl:if>
          <xsl:if test="exists($time)"><xsl:attribute name="time" select="$time"/></xsl:if>
        </fl:specimen>
      </xsl:for-each>
    </xsl:variable>
    <xsl:variable name="days" select="count(distinct-values($all/@time[. != ''] ! substring(., 1, 10))) gt 1"/>
    <xsl:for-each select="$all">
      <xsl:copy><xsl:copy-of select="if ($days) then @* except @time else @*"/></xsl:copy>
    </xsl:for-each>
  </xsl:function>

  <!-- The day and the hour as shown. A day that no calendar has, as 20149999, is refused as one that cannot be read. -->
  <xsl:function name="fl:sure-time" as="xs:string">
    <xsl:param name="value" as="xs:string"/>
    <xsl:sequence select="if ($value = $fl:SEVERAL or fu:impossible($value)) then fl:refuse('a day that no calendar has') else fl:date(fl:bmp($value), true())"/>
  </xsl:function>

  <!-- The times of one specimen, read as the shared table does: both ends of one that took a while, and no time when an end is missing. -->
  <xsl:function name="fl:specimen-times" as="xs:string*">
    <xsl:param name="specimen" as="element()"/>
    <xsl:sequence select="distinct-values(fl:times(fl:path($specimen, 'ext:productOf/ext:process/ext:effectiveTime')))"/>
  </xsl:function>

  <!-- Whether something of a specimen has a code and no name, which the page leaves out without a word. -->
  <xsl:function name="fl:unnamed" as="xs:boolean">
    <xsl:param name="specimen" as="element(fl:specimen)"/>
    <xsl:sequence select="$specimen ! (normalize-space(@substance) = '' and normalize-space(@material) != ''
        or normalize-space(@site) = '' and normalize-space(@place) != '' or exists(@unnamed-fit))"/>
  </xsl:function>

  <!--
    Whose specimen the results of a row are of: the nearest element with one, from the result outwards, or the document when
    there is none. Of a row without a result, its own.
  -->
  <xsl:function name="fl:nearest" as="node()*">
    <xsl:param name="a" as="element()"/>
    <xsl:param name="holders" as="element()*"/>
    <xsl:variable name="near" select="if (exists($holders)) then $holders ! (ancestor-or-self::*[fl:kids(., 'ext:specimen')][1], root(.))[1]
        else $a[fl:kids(., 'ext:specimen')]"/>
    <xsl:sequence select="$near/."/>
  </xsl:function>

  <!-- The observations that hold the results of a row. -->
  <xsl:function name="fl:holders" as="element()*">
    <xsl:param name="a" as="element()"/>
    <xsl:param name="ana" as="element()?"/>
    <xsl:param name="part" as="element()?"/>
    <xsl:variable name="read" select="$a[fl:is(., 'observation')], $ana, $a[fl:is(., 'procedure')][empty($ana)] ! fl:ana(.)"/>
    <xsl:sequence select="if (exists($part)) then $part/.. else ($read | fl:inner($read) | fl:inner($a[empty($ana)]))[exists(fl:said(.))]"/>
  </xsl:function>

  <xsl:template name="fl:groups" as="element(fl:group)*">
    <xsl:param name="root" as="element()"/>
    <xsl:param name="code" as="xs:string" select="'ANA'"/>
    <xsl:variable name="sections" select="$root/descendant::*[fl:is(., 'section')][not(ancestor::*[fl:is(., 'text')])]
        [fl:kids(., 'code')[fl:attr(., 'code') = $code]]"/>
    <xsl:variable name="procedures" select="fl:path($sections, 'entry/procedure')"/>
    <xsl:for-each-group select="$procedures" composite="yes"
        collation="http://www.w3.org/2005/xpath-functions/collation/codepoint"
        group-by="for $specimen in fl:specimens(.), $name in ('substance', 'container', 'site', 'adequacy', 'remark', 'material', 'root', 'taken', 'place', 'fit')
            return string($specimen/@*[name() = $name])">
      <fl:group>
        <xsl:sequence select="fl:specimens(.)"/>
        <xsl:for-each select="current-group()">
          <xsl:call-template name="fl:level1"><xsl:with-param name="p" select="."/></xsl:call-template>
        </xsl:for-each>
      </fl:group>
    </xsl:for-each-group>
  </xsl:template>

  <!-- ===== Rows ===== -->

  <!--
    The fields of a row in this table: labs.xsl's, but the confirmation time stands in the line of the box, and the text
    of an act, which says why an analysis was not done, before the interpretation.
  -->
  <xsl:template name="fl:common">
    <xsl:param name="a" as="element()"/>
    <xsl:param name="level" as="xs:integer"/>
    <xsl:param name="unit" as="xs:string"/>
    <xsl:param name="reference" as="xs:string?"/>
    <xsl:param name="half" as="xs:boolean"/>
    <xsl:param name="text" as="xs:string"/>
    <xsl:param name="remark" as="xs:string"/>
    <xsl:param name="part" as="element()?"/>
    <xsl:param name="ana" as="element()?" tunnel="yes"/>
    <xsl:variable name="performer" select="(fl:note-text(fl:path($a, 'performer/assignedEntity/representedOrganization/name')), '')[1]"/>
    <xsl:variable name="holders" select="fl:holders($a, $ana[$level = 1], $part)"/>
    <xsl:variable name="near" select="fl:nearest($a, $holders)"/>
    <!-- That of the analysis is above its table, and that of the sub-analysis above it in the row of that, if it is there. -->
    <xsl:variable name="shown-above" select="$near[self::*][. &lt;&lt; $a][some $row in . satisfies exists(fl:nearest($row, fl:holders($row, (), ())) intersect $row)]"/>
    <!-- A row without a specimen reads as one of the row above it. When that names another, this one says its own again. -->
    <xsl:variable name="astray" select="$near[some $n in ., $row in $a/ancestor::*[fl:is(., 'procedure') or fl:is(., 'observation')][. is $n or . &gt;&gt; $n]
        satisfies exists(fl:nearest($row, fl:holders($row, (), ())) except $n)]"/>
    <xsl:variable name="specimens" select="($near[self::*][not(parent::*[fl:is(., 'entry')])] except $shown-above | $astray[self::*]) ! fl:specimens(.)"/>
    <xsl:variable name="mixed" select="count($near) gt 1"/>
    <!-- When the document gives none here, the time of the results of the row, if it is one. -->
    <xsl:variable name="own" select="(fl:first-attr(fl:path($a, 'performer/time'), 'value')[normalize-space(.)], fl:first-attr(fl:kids($a, 'effectiveTime'), 'value')[normalize-space(.)])[1]"/>
    <xsl:variable name="below" select="distinct-values($holders ! (fl:first-attr(fl:kids(., 'effectiveTime'), 'value')[normalize-space(.)], '')[1])"/>
    <xsl:variable name="confirmed" as="xs:string?">
      <xsl:try select="if (exists($own)) then fl:sure-time($own)
          else if (count($below) gt 1) then ()
          else fl:sure-time(($below, '')[1])">
        <xsl:catch errors="forge:UNSAFE_FIDELITY" select="()"/>
      </xsl:try>
    </xsl:variable>
    <!-- Neither the analysis round a result nor its specimen has a time. -->
    <xsl:variable name="undated" select="$confirmed = '' and (some $o in $holders satisfies
        empty($o/ancestor-or-self::*[ancestor::*[fl:is(., 'entry')]][normalize-space(fl:first-attr(fl:kids(., 'effectiveTime'), 'value')) or normalize-space(fl:first-attr(fl:path(., 'performer/time'), 'value'))
            or exists(fl:kids(., 'ext:specimen') ! fl:specimen-times(.))]))"/>
    <xsl:attribute name="level" select="$level"/>
    <xsl:attribute name="name" select="fl:row-name($a, $part)"/>
    <xsl:attribute name="unit" select="$unit"/>
    <!-- The script gives a sub-analysis a column for its reference also when nothing of it can be read. -->
    <xsl:if test="exists($reference)">
      <xsl:attribute name="reference" select="if ($reference = '' and $level gt 1 and exists(fl:kids(fl:ranges(($a, fl:inner($a))), 'value')))
          then '&#10;' else $reference"/>
    </xsl:if>
    <xsl:if test="$half and exists($reference)"><xsl:attribute name="half" select="'true'"/></xsl:if>
    <xsl:choose>
      <xsl:when test="empty($confirmed) or $mixed or exists($specimens[not(@time)])"><xsl:attribute name="details-unshown" select="true()"/></xsl:when>
      <xsl:otherwise>
        <xsl:attribute name="details" select="string-join((
            'Analüüsi kinnitamise aeg: '[$confirmed != '' or $undated] || $confirmed || $fl:NONE[$undated],
            'Teostanud: '[$performer != ''] || $performer,
            'Proovimaterjal: '[$astray[not(self::*)]] || $fl:NONE[$astray[not(self::*)]],
            $specimens ! (if (@substance != '') then 'Proovimaterjal: ' || @substance else (),
                if (@site != '') then 'Paige: ' || @site else (), string(@adequacy), string(@remark),
                if (@container != '') then 'Proovinõu ID: ' || @container else (),
                if (@time != '') then 'Võetud: ' || @time else if (@substance != '' or @container != '') then 'Võetud: ' || $fl:NONE else ()))[. != ''], ', ')"/>
        <xsl:if test="$specimens ! fl:unnamed(.) = true()"><xsl:attribute name="details-unshown" select="true()"/></xsl:if>
      </xsl:otherwise>
    </xsl:choose>
    <xsl:if test="fl:lost-text($a)"><xsl:attribute name="details-unshown" select="true()"/></xsl:if>
    <xsl:attribute name="procedure-text" select="(fl:first-text(fl:kids($a, 'text')), '')[1]"/>
    <xsl:attribute name="text" select="fl:notes((fl:path($a, 'entryRelationship/act/text') ! fl:text(.), if ($text != '' and fl:status($a) = 'nullified') then $fl:STATUS('nullified') else $text))"/>
    <xsl:attribute name="remark" select="$remark"/>
  </xsl:template>

  <!-- The page draws the result of the observation below a sub-analysis in bold, never that of the sub-analysis itself. -->
  <xsl:function name="fl:bold" as="xs:boolean">
    <xsl:param name="v" as="element()"/>
    <xsl:sequence select="exists($v/../../../..[fl:is(., 'entryRelationship')])
        and (fl:attr($v, 'codeSystem'), fl:first-attr(fl:kids($v, 'translation'), 'codeSystem')) ! starts-with(., '1.3.6.1.4.1.28284.6.2.1.267.') = true()"/>
  </xsl:function>

  <!-- ===== The view ===== -->

  <xsl:template name="LaboratoorsedUuringud">
    <!-- What cannot be shown gives way in its own cell or line; the table does only where that cannot be told. -->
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
        <xsl:if test="$groups[self::fl:unshown]"><div><xsl:call-template name="fl:words"/></div></xsl:if>
        <xsl:for-each select="$groups[self::fl:group]">
          <div>
            <xsl:for-each select="fl:specimen">
              <xsl:variable name="no-material" select="normalize-space(@substance) = '' and normalize-space(@material) != ''"/>
              <xsl:if test="@substance != '' or $no-material or @container != '' or not(@time = '')">
                <p><b><xsl:value-of select="'Proovimaterjal: ' || @substance"/><xsl:if test="$no-material"><xsl:call-template name="fl:words"/></xsl:if><xsl:value-of select="', Proovinõu ID: ' || @container || ', Võetud: ' || (if (@time = '') then $fl:NONE else @time)"/><xsl:if test="not(@time)"><xsl:call-template name="fl:words"/></xsl:if></b></p>
              </xsl:if>
              <xsl:variable name="no-site" select="normalize-space(@site) = '' and normalize-space(@place) != ''"/>
              <xsl:if test="@site != '' or $no-site"><p><xsl:value-of select="'Paige: ' || @site"/><xsl:if test="$no-site"><xsl:call-template name="fl:words"/></xsl:if></p></xsl:if>
              <xsl:if test="@adequacy != '' or @unnamed-fit"><p><xsl:value-of select="@adequacy || ' '[current()/@adequacy != '' and current()/@unnamed-fit]"/><xsl:if test="@unnamed-fit"><xsl:call-template name="fl:words"/></xsl:if></p></xsl:if>
              <xsl:if test="@remark != ''"><p class="text-content"><i><xsl:value-of select="@remark"/></i></p></xsl:if>
            </xsl:for-each>
            <table>
              <thead>
                <tr><th>Analüüs</th><th>Tulemus</th><th>Ühik</th><th>Ref.väärtus</th></tr>
              </thead>
              <tbody><xsl:apply-templates select="fl:row" mode="fl:row"/></tbody>
            </table>
          </div>
        </xsl:for-each>
        <xsl:call-template name="fl:unplaced"/>
      </div>
    </xsl:for-each>
  </xsl:template>

</xsl:stylesheet>
