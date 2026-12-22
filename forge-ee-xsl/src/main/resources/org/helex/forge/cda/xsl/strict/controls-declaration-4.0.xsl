<?xml version="1.0" encoding="UTF-8"?>
<!--
  strict/controls-declaration.xsl for the page of 4.0 to 6.0: it draws a cross-border declaration (270) from its entries, and says when it is
  a refusal; it has no layout for the declaration for the Ministry of Defence (298).
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    exclude-result-prefixes="xs">

  <xsl:import href="controls-declaration.xsl"/>

  <xsl:variable name="forge-from-text" as="xs:string*" select="()"/>

</xsl:stylesheet>
