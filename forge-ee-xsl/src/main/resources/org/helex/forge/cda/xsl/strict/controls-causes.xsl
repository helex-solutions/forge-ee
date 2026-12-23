<?xml version="1.0" encoding="UTF-8"?>
<!--
  A cause of death that the published page leaves out without a word.

  The page has a table for each kind of cause it knows, by interpretationCode. A cause without a kind, of a kind the page
  does not know, or in a place where the page does not look for that kind, is nowhere on it. The product owner decided on
  2026-12-22 that the unprocessable words stand once for each such cause, each in a paragraph of its own after the last
  table of causes. Who determined the cause (184305005) is not a cause.

  Everything else is the published page.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:forge="urn:forge-strict"
    exclude-result-prefixes="#all">

  <!-- Set by the renderer for each render: the place of the unprocessable words needs it. -->
  <xsl:param name="forge-strict-nonce"/>

  <xsl:mode name="forge-causes" on-no-match="shallow-copy"/>

  <!-- The kinds that the page looks for in an entry; in an organizer it looks for DEATH_OTHER_COND alone. -->
  <xsl:variable name="forge-kinds" as="xs:string*" select="'DEATH_DIR_CAUSE', 'PRN_DEATH_MAIN_CAUSE', 'DEATH_PREV_CAUSE',
      'DEATH_UNDERL_CAUSE', 'OUTER', 'PRN_DEATH_OTHER_CAUSE', 'PRN_DEATH_MAIN_CAUSE_MOTHER', 'PRN_DEATH_OTHER_CAUSE_MOTHER',
      'PRN_DEATH_ACCOMP_COND'"/>

  <!-- The sections that the page draws, in its order. -->
  <xsl:function name="forge:cause-sections" as="element()*">
    <xsl:param name="document" as="element()"/>
    <xsl:sequence select="$document/urn:component/urn:structuredBody/urn:component/urn:section/urn:component/urn:section[urn:code/@code = ('DEATH_CAUSE', 'P_DEATH_CAUSE')]"/>
  </xsl:function>

  <xsl:function name="forge:lost-causes" as="element()*">
    <xsl:param name="section" as="element()?"/>
    <xsl:sequence select="$section/urn:entry/(urn:observation[not(urn:interpretationCode/@code = $forge-kinds)]
        | urn:organizer//urn:component/urn:observation[not(urn:interpretationCode/@code = 'DEATH_OTHER_COND' and parent::urn:component/parent::urn:organizer/parent::urn:entry)])
        [not(urn:code/@code = '184305005')]"/>
  </xsl:function>

  <xsl:template match="/urn:ClinicalDocument[forge:cause-sections(.)/forge:lost-causes(.)]" priority="1">
    <xsl:variable name="page">
      <xsl:next-match/>
    </xsl:variable>
    <xsl:apply-templates select="$page" mode="forge-causes">
      <xsl:with-param name="sections" select="forge:cause-sections(.)" tunnel="yes"/>
    </xsl:apply-templates>
  </xsl:template>

  <xsl:template match="div[h2[. = 'Surma põhjuse andmed']]" mode="forge-causes">
    <xsl:param name="sections" as="element()*" tunnel="yes"/>
    <xsl:variable name="place" select="count(preceding::div[h2[. = 'Surma põhjuse andmed']]) + 1"/>
    <xsl:copy>
      <xsl:copy-of select="@*, node()"/>
      <xsl:for-each select="forge:lost-causes($sections[$place])">
        <p><span data-forge-strict="{$forge-strict-nonce}:part"/></p>
      </xsl:for-each>
    </xsl:copy>
  </xsl:template>

</xsl:stylesheet>
