<?xml version="1.0" encoding="UTF-8"?>
<!--
  The strict renderer's lab-results view for the state of health description of 8.0 (8.0/tsk.xsl, sha256 fe37f067…):
  the labels of the 8.0 template, which shows an interpretation without a label and labels a remark "Märkus: ". The entry
  names this module beside labs-tsk.xsl, which draws the table; both stand above labs.xsl, whose labels these replace.

  Where the published 8.0 page shows something wrong or not all, beside what labs-tsk.xsl names:
  - it shows no note of any analysis. Here each stands at its own analysis, with the label of the later versions
    (product owner, 2026-12-22).
  - it compares a coded result with whether the reference has a code, not with that code, and flags every such result
    abnormal. Here flagged by the 8.1 rule, as in labs-8.0.xsl. Product owner, 2026-12-22.
  - it does not repair a copy of the document it cannot parse (a "<" in an attribute), and then draws no table. This
    module reads the document itself and draws it, as labs-8.0.xsl does. Product owner, 2026-12-22.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:fl="urn:forge-strict:labs"
    exclude-result-prefixes="xs fl">

  <xsl:variable name="fl:text-label" as="xs:string" select="''"/>
  <xsl:variable name="fl:remark-label" as="xs:string" select="'Märkus: '"/>

</xsl:stylesheet>
