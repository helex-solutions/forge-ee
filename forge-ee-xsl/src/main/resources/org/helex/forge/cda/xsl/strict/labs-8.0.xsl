<?xml version="1.0" encoding="UTF-8"?>
<!--
  The strict renderer's lab-results view for the 8.0 entries: labs.xsl with the remark rows of the 8.0 template
  (common/templates/analysis-template.xsl, sha256 ad9b219e…), whose script is common/js/analysis.js.xsl, sha256 5fb618de….

  The 8.0 script reads and groups the document as the 8.1 script does, and differs from it in three ways:
  - its template shows an interpretation without a label, and labels a remark "Märkus: ". Followed here: a reader of the
    8.0 page sees these rows. It has no row for a procedure's own text. Not followed: that text has a row without a label.
  - it compares a coded result with the truth value of the reference having a code, not with that code, and so flags
    every such result abnormal. 8.1 corrected its script; this module flags by the 8.1 rule. Correction, proposed
    2026-12-20.
  - it does not repair a copy of the document it cannot parse (a "<" in an attribute), and then draws no
    table. This module reads the document itself and draws the table. Correction, proposed 2026-12-20.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:fl="urn:forge-strict:labs"
    exclude-result-prefixes="xs fl">

  <xsl:import href="labs.xsl"/>

  <xsl:variable name="fl:procedure-label" as="xs:string" select="''"/>
  <xsl:variable name="fl:text-label" as="xs:string" select="''"/>
  <xsl:variable name="fl:remark-label" as="xs:string" select="'Märkus: '"/>

</xsl:stylesheet>
