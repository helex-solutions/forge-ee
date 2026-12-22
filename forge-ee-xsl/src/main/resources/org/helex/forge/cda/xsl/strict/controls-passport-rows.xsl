<?xml version="1.0" encoding="UTF-8"?>
<!--
  Writes the name of the disease in every vaccination row of the second table of the immunisation passport, "Täiendvaade".

  The published page writes it once, in a cell that spans all rows of the disease, and draws borders with its CSS. The
  strict page has no CSS, so a reader cannot see where a disease begins and may read a row under the disease beside it.
  The product owner decided on 2026-12-22 that the name stands in every row.

  The published stylesheet draws the page, and strict/controls-passport.xsl puts the unprocessable words where it leaves a
  part out. This module copies that page and changes only this cell: each vaccination has its own, which spans its row and the row of its source.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:urn="urn:hl7-org:v3"
    exclude-result-prefixes="#all">

  <xsl:mode name="forge-rows" on-no-match="shallow-copy"/>

  <xsl:template match="/urn:ClinicalDocument" priority="1">
    <xsl:variable name="page" as="node()*">
      <xsl:next-match/>
    </xsl:variable>
    <xsl:apply-templates select="$page" mode="forge-rows"/>
  </xsl:template>

  <xsl:template match="table[@id = 'immunization-additional-table']/tr[@class = 'info-row']" mode="forge-rows">
    <xsl:copy>
      <xsl:apply-templates select="@*" mode="forge-rows"/>
      <td rowspan="2">
        <xsl:apply-templates select="(. | preceding-sibling::tr)[td/@rowspan][last()]/td[@rowspan]/node()" mode="forge-rows"/>
      </td>
      <xsl:apply-templates select="node()[not(self::td[@rowspan])]" mode="forge-rows"/>
    </xsl:copy>
  </xsl:template>

</xsl:stylesheet>
