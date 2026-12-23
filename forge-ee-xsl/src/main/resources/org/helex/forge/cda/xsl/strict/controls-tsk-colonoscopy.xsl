<?xml version="1.0" encoding="UTF-8"?>
<!--
  The colonoscopy table of the description of the state of health (tsk.xsl 6.1 to 9.0), with a row for each finding.

  It replaces the template KoloskoopiaUuringud (7.0/tsk.xsl:2096 to 2156, the same in the others) and has its headings,
  columns and cells. A colonoscopy may have any number of findings, and the page writes their names without a space and
  their sites and details in lists of their own, so that a site cannot be told from that of another finding. Product owner,
  2026-12-22: each finding has a row. Each source document has a line.

  An examination that was not done, or was broken off, has the reason as an observation of its own (416237000, 394908001).
  This page has no place for it and writes it as a finding. It stands behind the words with which the published epicrises of
  the same versions head it. The renderer leaves an examination that was not done alone when its reason holds; any other
  denied one has the unprocessable words (HTML policy rule 32).
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:fk="urn:forge-strict:tsk-colonoscopy"
    exclude-result-prefixes="#all">

  <!-- The place of the unprocessable words needs $forge-strict-nonce, which the module of the laboratory table declares. -->
  <!-- In place of a reason without a name, in the language of the document. -->
  <xsl:variable name="fk:NONE" as="xs:string" select="
      (map{'RUS': '[не указано]', 'ENG': '[not recorded]'}(upper-case(normalize-space((/urn:ClinicalDocument/urn:languageCode/@code)[1]))),
       '[ei ole märgitud]')[1]"/>

  <xsl:template name="KoloskoopiaUuringud">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'KOLO']">
      <div id="KoloskoopiaUuringud-block" class="data-block print-toggle">
        <a id="part-KoloskoopiaUuringud" class="bookmarklink"/>
        <hr/>
        <h2 class="no-bottom-margin">Koloskoopia uuringud</h2>
        <table class="white-table no-bottom-margin">
          <tr>
            <th>Kuupäev</th>
            <th>Uuringu kood ja nimetus</th>
            <th>Uuringu leid</th>
            <th>Uuringu leiu paige</th>
            <th>Uuringu leiu täpsustus</th>
            <th>Viide (link tervikdokumendile)</th>
          </tr>
          <xsl:for-each select="urn:entry/urn:procedure">
            <xsl:variable name="examination" select="."/>
            <!-- One that was not done stays for its reason alone. What was found in it cannot hold as well. -->
            <xsl:variable name="undone" select="exists(@negationInd[not(normalize-space(.) = ('false', '0'))])"/>
            <xsl:variable name="findings" select="urn:entryRelationship/urn:observation"/>
            <xsl:for-each select="if (exists($findings)) then $findings else $examination">
              <xsl:variable name="finding" select="self::urn:observation"/>
              <xsl:variable name="reason" select="$finding/urn:code/@code = ('416237000', '394908001')"/>
              <xsl:variable name="lost" select="$undone and exists($finding) and not($reason)"/>
              <xsl:variable name="span" select="count($findings)[. gt 1]"/>
              <tr>
                <xsl:if test="position() = 1">
                  <td>
                    <xsl:if test="exists($span)"><xsl:attribute name="rowspan" select="$span"/></xsl:if>
                    <xsl:call-template name="Kuupäev">
                      <xsl:with-param name="kuupäev" select="$examination/urn:effectiveTime/@value"/>
                    </xsl:call-template>
                  </td>
                  <td>
                    <xsl:if test="exists($span)"><xsl:attribute name="rowspan" select="$span"/></xsl:if>
                    <xsl:value-of select="$examination/urn:code/@code"/> - <xsl:value-of select="$examination/urn:code/@displayName"/>
                  </td>
                </xsl:if>
                <td>
                  <xsl:variable name="names" select="$finding/urn:value/@displayName[normalize-space(.)]"/>
                  <xsl:choose>
                    <xsl:when test="$lost"><span data-forge-strict="{$forge-strict-nonce}:part"/></xsl:when>
                    <!-- A reason without a name: the heading alone would say nothing. -->
                    <xsl:when test="$reason and empty($names)"><xsl:value-of select="$fk:NONE"/></xsl:when>
                    <xsl:otherwise>
                      <xsl:if test="$reason">Uuringu ärajäämise või katkestamise põhjus: </xsl:if>
                      <xsl:value-of select="$names" separator=", "/>
                    </xsl:otherwise>
                  </xsl:choose>
                </td>
                <td>
                  <xsl:for-each select="$finding[not($lost)]/urn:targetSiteCode">
                    <xsl:if test="position() gt 1"><br/></xsl:if>
                    <xsl:value-of select="@displayName"/>, <xsl:value-of select="urn:originalText"/>
                  </xsl:for-each>
                </td>
                <td><xsl:value-of select="$finding[not($lost)]/urn:text"/></td>
                <xsl:if test="position() = 1">
                  <td>
                    <xsl:if test="exists($span)"><xsl:attribute name="rowspan" select="$span"/></xsl:if>
                    <xsl:for-each select="if ($examination/urn:reference) then $examination/urn:reference else $examination">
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
      </div>
    </xsl:for-each>
  </xsl:template>

</xsl:stylesheet>
