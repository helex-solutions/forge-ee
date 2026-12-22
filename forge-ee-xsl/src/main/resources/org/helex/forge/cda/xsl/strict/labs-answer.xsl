<?xml version="1.0" encoding="UTF-8"?>
<!--
  The strict renderer's lab-results view for the referral answers 8.0, 8.1 and 9.0 (vastusSaatekirjale.xsl), whose page
  carries its lab script and template inline, the same in all three. labs.xsl reads values, references and flags as that
  script does; this module replaces what differs:
  - the analyses are grouped by specimen, in the order of the document, each specimen under its own lines (material,
    container, time taken; site; adequacy; remark), and a table has no confirmation time;
  - a row shows what the page shows of it in a box under the pointer, on a line of its own (owner's decision: its
    confirmation time and laboratory);
  - an analysis or sub-analysis shows its own value first, then its observation's;
  - an analysis that was not done shows the act's text as its interpretation, at levels 1 and 3.

  As in labs.xsl, what the page shows wrongly is never reproduced. The corrections, proposed 2026-12-22:
  - an analysis with several results shows them all, as the other lab pages do (the first only on the page);
  - a value or interpretation that belongs to a sub-analysis with a row of its own shows there only (on the page also on
    the row above it, where that row has none); one with no row of its own is refused;
  - each row shows its own confirmation time and laboratory (on the page a row keeps the box of the row before it when
    the two have the same name);
  - a specimen's site, adequacy and remark show also when it has no material, container or time (nowhere on the page);
  - two specimens that differ only in the name of their material, site or adequacy are two groups (one on the page,
    under the first one's name).
  The corrections labs.xsl lists for values, references, flags, times and prefixes hold here too.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:fl="urn:forge-strict:labs"
    xmlns:forge="urn:forge-strict"
    xmlns:map="http://www.w3.org/2005/xpath-functions/map"
    exclude-result-prefixes="xs urn fl forge map">

  <xsl:import href="labs.xsl"/>

  <xsl:variable name="fl:text-label" as="xs:string" select="'Tulemuse tõlgendus: '"/>
  <xsl:variable name="fl:time-column" as="xs:boolean" select="false()"/>

  <!-- ===== Specimens ===== -->

  <!-- What the page shows of an analysis's specimen: attributes of one element, '' for what it does not have. -->
  <xsl:function name="fl:specimen" as="element(fl:specimen)">
    <xsl:param name="a" as="element()"/>
    <xsl:variable name="natural" select="fl:path($a, 'ext:specimen/ext:specimenNatural')"/>
    <xsl:variable name="process" select="fl:path($a, 'ext:specimen/ext:productOf/ext:process')"/>
    <xsl:variable name="adequacy" select="fl:path($a, 'ext:specimen/ext:subjectOf1/ext:specimenObservationEvent/ext:value')"/>
    <fl:specimen substance="{upper-case(string(fl:first-attr(fl:kids($natural, 'ext:code'), 'displayName')))}"
        container="{fl:first-attr(fl:path($a, 'ext:specimen/ext:id'), 'extension')}"
        time="{fl:date(fl:bmp((fl:first-attr(fl:kids($process, 'ext:effectiveTime'), 'value'), '')[1]), true())}"
        site="{fl:first-attr(fl:kids($process, 'ext:targetSiteCode'), 'displayName')}"
        adequacy="{fl:first-attr($adequacy, 'displayName')}"
        remark="{fl:first-text(fl:kids($natural, 'ext:desc'))}"/>
  </xsl:function>

  <xsl:template name="fl:groups" as="element(fl:group)*">
    <xsl:param name="root" as="element()"/>
    <xsl:param name="code" as="xs:string" select="'ANA'"/>
    <xsl:variable name="sections" select="$root/descendant::*[fl:is(., 'section')][not(ancestor::*[fl:is(., 'text')])]
        [fl:kids(., 'code')[fl:attr(., 'code') = $code]]"/>
    <!-- The script's key, and the names the page shows (a specimen may have a name and no code). -->
    <xsl:for-each-group select="fl:path($sections, 'entry/procedure')" composite="yes"
        collation="http://www.w3.org/2005/xpath-functions/collation/codepoint"
        group-by="for $specimen in fl:specimen(.) return (
            string(fl:first-attr(fl:path(., 'ext:specimen/ext:specimenNatural/ext:code'), 'code')),
            string(fl:first-attr(fl:path(., 'ext:specimen/ext:id'), 'root')),
            string(fl:first-attr(fl:path(., 'ext:specimen/ext:productOf/ext:process/ext:effectiveTime'), 'value')),
            string(fl:first-attr(fl:path(., 'ext:specimen/ext:productOf/ext:process/ext:targetSiteCode'), 'code')),
            string(fl:first-attr(fl:path(., 'ext:specimen/ext:subjectOf1/ext:specimenObservationEvent/ext:value'), 'code')),
            $specimen/@* ! string(.))">
      <fl:group>
        <xsl:sequence select="fl:specimen(.)"/>
        <xsl:for-each select="current-group()">
          <xsl:call-template name="fl:level1"><xsl:with-param name="p" select="."/></xsl:call-template>
        </xsl:for-each>
      </fl:group>
    </xsl:for-each-group>
  </xsl:template>

  <!-- ===== Levels ===== -->

  <!-- An interpretation, or, for an analysis that was not done, the text of its act. -->
  <xsl:function name="fl:interpretation" as="xs:string">
    <xsl:param name="a" as="element()"/>
    <xsl:param name="found" as="element()*"/>
    <xsl:sequence select="(if (map:contains($fl:STATUS, fl:status($a)))
        then fl:first-text(fl:path($a, 'entryRelationship/act/text')) else fl:note-text($found), '')[1]"/>
  </xsl:function>

  <xsl:template name="fl:common">
    <xsl:param name="a" as="element()"/>
    <xsl:param name="level" as="xs:integer"/>
    <xsl:param name="unit" as="xs:string"/>
    <xsl:param name="reference" as="xs:string"/>
    <xsl:param name="text" as="xs:string"/>
    <xsl:param name="remark" as="xs:string"/>
    <xsl:variable name="confirmed" select="fl:date(fl:bmp((fl:first-attr(fl:path($a, 'performer/time'), 'value'),
        fl:first-attr(fl:kids($a, 'effectiveTime'), 'value'), '')[1]), true())"/>
    <xsl:variable name="performer" select="(fl:first-text(fl:path($a, 'performer/assignedEntity/representedOrganization/name')), '')[1]"/>
    <!-- The specimen of a sub-analysis is in its box only; that of an analysis is above its table. -->
    <xsl:variable name="specimen" select="if ($level = 1) then () else fl:specimen($a)"/>
    <xsl:attribute name="level" select="$level"/>
    <xsl:attribute name="name" select="(fl:first-attr(fl:kids($a, 'code'), 'displayName'), '')[1]"/>
    <xsl:attribute name="unit" select="$unit"/>
    <xsl:attribute name="reference" select="$reference"/>
    <xsl:attribute name="details" select="string-join((
        'Analüüsi kinnitamise aeg: '[$confirmed != ''] || $confirmed,
        'Teostanud: '[$performer != ''] || $performer,
        'Proovimaterjal: '[$specimen/@substance != ''] || $specimen/@substance,
        string($specimen/@adequacy), string($specimen/@remark),
        'Proovinõu ID: '[$specimen/@container != ''] || $specimen/@container,
        'Võetud: '[$specimen/@time != ''] || $specimen/@time)[. != ''], ', ')"/>
    <xsl:attribute name="procedure-text" select="(fl:first-text(fl:kids($a, 'text')), '')[1]"/>
    <xsl:attribute name="text" select="$text"/>
    <xsl:attribute name="remark" select="$remark"/>
  </xsl:template>

  <xsl:template name="fl:level1-row">
    <xsl:param name="p" as="element()"/>
    <xsl:param name="ana" as="element()*"/>
    <xsl:param name="children" as="xs:boolean"/>
    <xsl:variable name="status" select="fl:status($p)"/>
    <xsl:variable name="procedures" select="fl:path($p, 'entryRelationship/procedure')"/>
    <xsl:variable name="others" select="fl:path($p, 'entryRelationship/observation')[fl:kids(., 'code')[not(fl:attr(., 'code') = 'ANA')]]"/>
    <xsl:if test="exists($procedures) and exists((fl:kids($others, 'value'), fl:path($others, 'interpretationCode/originalText')))">
      <xsl:sequence select="fl:refuse('an analysis beside sub-procedures has no row of its own')"/>
    </xsl:if>
    <xsl:variable name="refs" select="fl:path($ana, 'referenceRange/observationRange/value')"/>
    <xsl:variable name="values" select="fl:either(fl:kids($p, 'value'), fl:either(fl:kids($ana, 'value'),
        fl:path($ana, 'entryRelationship/observation/value')))"/>
    <fl:row>
      <xsl:call-template name="fl:common">
        <xsl:with-param name="a" select="$p"/>
        <xsl:with-param name="level" select="1"/>
        <xsl:with-param name="unit" select="(fl:first-attr(fl:kids($ana, 'value'), 'unit'),
            fl:first-attr(fl:path($ana, 'entryRelationship/observation/value'), 'unit'), '')[1]"/>
        <xsl:with-param name="reference" select="fl:reference(fl:path($ana, 'referenceRange/observationRange'))"/>
        <xsl:with-param name="text" select="fl:interpretation($p, fl:either(fl:path($ana, 'interpretationCode/originalText'),
            fl:path($ana, 'entryRelationship/observation/interpretationCode/originalText')))"/>
        <xsl:with-param name="remark" select="(fl:first-text(fl:kids($ana, 'text')), fl:first-text(fl:path($ana, 'entryRelationship/observation/text')), '')[1]"/>
      </xsl:call-template>
      <xsl:call-template name="fl:results">
        <xsl:with-param name="status" select="$status"/>
        <xsl:with-param name="refs" select="$refs"/>
        <xsl:with-param name="values" select="$values"/>
      </xsl:call-template>
      <xsl:for-each select="if (not($children)) then () else if (exists($procedures)) then $procedures else $others">
        <xsl:call-template name="fl:level2"><xsl:with-param name="a" select="."/></xsl:call-template>
      </xsl:for-each>
    </fl:row>
  </xsl:template>

  <xsl:template name="fl:level2">
    <xsl:param name="a" as="element()"/>
    <xsl:variable name="refs" select="fl:either(fl:path($a, 'entryRelationship/observation/referenceRange/observationRange/value'),
        fl:path($a, 'referenceRange/observationRange/value'))"/>
    <xsl:variable name="found" select="fl:path($a, 'entryRelationship/observation/value')"/>
    <fl:row>
      <xsl:call-template name="fl:common">
        <xsl:with-param name="a" select="$a"/>
        <xsl:with-param name="level" select="2"/>
        <xsl:with-param name="unit" select="(fl:first-attr($found, 'unit'), fl:first-attr(fl:kids($a, 'value'), 'unit'), '')[1]"/>
        <xsl:with-param name="reference" select="fl:valued-reference(fl:path($a, 'entryRelationship/observation/referenceRange/observationRange'),
            fl:path($a, 'referenceRange/observationRange'))"/>
        <xsl:with-param name="text" select="(fl:note-text(fl:path($a, 'entryRelationship/observation/interpretationCode/originalText')), '')[1]"/>
        <xsl:with-param name="remark" select="(fl:first-text(fl:path($a, 'entryRelationship/observation/text')), '')[1]"/>
      </xsl:call-template>
      <xsl:call-template name="fl:results">
        <xsl:with-param name="status" select="fl:status($a)"/>
        <xsl:with-param name="refs" select="$refs"/>
        <xsl:with-param name="values" select="fl:kids($a, 'value'), $found"/>
        <xsl:with-param name="bold" select="$found[fl:bold(.)]"/>
      </xsl:call-template>
      <xsl:for-each select="fl:path($a, 'entryRelationship/procedure')">
        <xsl:call-template name="fl:level3"><xsl:with-param name="a" select="."/></xsl:call-template>
      </xsl:for-each>
    </fl:row>
  </xsl:template>

  <xsl:template name="fl:level3">
    <xsl:param name="a" as="element()"/>
    <xsl:variable name="status" select="fl:status($a)"/>
    <xsl:variable name="found" select="fl:path($a, 'entryRelationship/observation/value')"/>
    <xsl:variable name="v" select="fl:single((fl:kids($a, 'value'), $found), 'lab results')"/>
    <xsl:variable name="refs" select="fl:either(fl:path($a, 'referenceRange/observationRange/value'),
        fl:path($a, 'entryRelationship/observation/referenceRange/observationRange/value'))"/>
    <fl:row>
      <xsl:call-template name="fl:common">
        <xsl:with-param name="a" select="$a"/>
        <xsl:with-param name="level" select="3"/>
        <xsl:with-param name="unit" select="(fl:first-attr($found, 'unit'),
            fl:first-attr(fl:path(fl:ana($a), 'entryRelationship/observation/value'), 'unit'), '')[1]"/>
        <xsl:with-param name="reference" select="fl:valued-reference(fl:path($a, 'referenceRange/observationRange'),
            fl:path($a, 'entryRelationship/observation/referenceRange/observationRange'))"/>
        <xsl:with-param name="text" select="fl:interpretation($a, fl:path($a, 'entryRelationship/observation/interpretationCode/originalText'))"/>
        <xsl:with-param name="remark" select="(fl:first-text(fl:path($a, 'entryRelationship/observation/text')), '')[1]"/>
      </xsl:call-template>
      <fl:result value="{if (map:contains($fl:STATUS, $status)) then $fl:STATUS($status) else fl:result-value($v)}"
          normal="{$status != 'nullified' and fl:normal($refs, $v)}" bold="false"/>
    </fl:row>
  </xsl:template>

  <!--
    The reference of the first ranges with a value; a range that has only a text shows nothing at these levels. The
    script writes the line break before the text also when it has neither, and so draws a column for it.
  -->
  <xsl:function name="fl:valued-reference" as="xs:string">
    <xsl:param name="first" as="element()*"/>
    <xsl:param name="second" as="element()*"/>
    <xsl:variable name="ranges" select="if (exists(fl:kids($first, 'value'))) then $first
        else $second[exists(fl:kids($second, 'value'))]"/>
    <xsl:variable name="reference" select="fl:reference($ranges)"/>
    <xsl:sequence select="if (exists($ranges) and $reference = '') then '&#10;' else $reference"/>
  </xsl:function>

  <!-- The status text of an analysis that has one, else each of its values (those of $bold in bold). -->
  <xsl:template name="fl:results">
    <xsl:param name="status" as="xs:string"/>
    <xsl:param name="refs" as="element()*"/>
    <xsl:param name="values" as="element()*"/>
    <xsl:param name="bold" as="element()*"/>
    <xsl:choose>
      <xsl:when test="map:contains($fl:STATUS, $status)">
        <xsl:call-template name="fl:status-result">
          <xsl:with-param name="status" select="$status"/>
          <xsl:with-param name="refs" select="$refs"/>
          <xsl:with-param name="values" select="$values"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:for-each select="$values">
          <fl:result value="{fl:result-value(.)}" normal="{$status != 'nullified' and fl:normal($refs, .)}" bold="{exists(. intersect $bold)}"/>
        </xsl:for-each>
      </xsl:otherwise>
    </xsl:choose>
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
        <xsl:for-each select="$groups">
          <div>
            <xsl:for-each select="fl:specimen">
              <xsl:if test="@substance != '' or @container != '' or @time != ''">
                <p><b><xsl:value-of select="'Proovimaterjal: ' || @substance || ', Proovinõu ID: ' || @container || ', Võetud: ' || @time"/></b></p>
              </xsl:if>
              <xsl:if test="@site != ''"><p><xsl:value-of select="'Paige: ' || @site"/></p></xsl:if>
              <xsl:if test="@adequacy != ''"><p><xsl:value-of select="@adequacy"/></p></xsl:if>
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
      </div>
    </xsl:for-each>
  </xsl:template>

</xsl:stylesheet>
