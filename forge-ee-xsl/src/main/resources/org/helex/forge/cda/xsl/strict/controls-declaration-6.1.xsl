<?xml version="1.0" encoding="UTF-8"?>
<!--
  strict/controls-declaration.xsl for the page of 6.1: it draws a cross-border declaration (270) from its entries, and says when it is a
  refusal; the declaration for the Ministry of Defence (298) came with it.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    exclude-result-prefixes="xs">

  <xsl:import href="controls-declaration.xsl"/>

  <xsl:variable name="forge-from-text" as="xs:string*" select="'1.3.6.1.4.1.28284.6.1.1.298'"/>

</xsl:stylesheet>
