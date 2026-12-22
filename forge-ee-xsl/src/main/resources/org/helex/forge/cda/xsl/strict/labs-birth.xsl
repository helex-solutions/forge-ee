<?xml version="1.0" encoding="UTF-8"?>
<!--
  The strict renderer's lab-results view for the birth summaries (synniepikriis 8.1 and 9.0): labs.xsl for the two lab
  sections of that document, the mother's (MANA) and the newborn's (BANA).

  The page's template (common/templates/generic-analysis-template.xsl, sha256 e767f356…) takes the section's code and title
  from its caller, and its script (common/js/generic-analysis.js.xsl, sha256 d78a1db9…) runs the script labs.xsl ports
  once for each code. Both draw a section exactly as the 8.1 page draws its one.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:fl="urn:forge-strict:labs"
    exclude-result-prefixes="xs fl">

  <xsl:import href="labs.xsl"/>

  <xsl:template name="Analüüsid">
    <xsl:param name="title"/>
    <xsl:param name="type"/>
    <xsl:param name="block-id"/>
    <xsl:call-template name="fl:view">
      <xsl:with-param name="code" select="string($type)"/>
      <xsl:with-param name="title" select="string($title)"/>
    </xsl:call-template>
  </xsl:template>

</xsl:stylesheet>
