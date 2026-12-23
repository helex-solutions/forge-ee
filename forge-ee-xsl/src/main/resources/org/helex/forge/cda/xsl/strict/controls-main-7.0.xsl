<?xml version="1.0" encoding="UTF-8"?>
<!--
  strict/controls-main.xsl for main.xsl 7.0 to 9.0: a cross-border declaration has no line with its decision there, as on the
  certificates of these versions. A refusal has the words for a part that cannot be shown, with its country, and none of its text.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:fm="urn:forge-strict:main"
    exclude-result-prefixes="#all">

  <xsl:import href="controls-main.xsl"/>

  <xsl:variable name="fm:SAYS-DECISION" as="xs:boolean" select="false()"/>

</xsl:stylesheet>
