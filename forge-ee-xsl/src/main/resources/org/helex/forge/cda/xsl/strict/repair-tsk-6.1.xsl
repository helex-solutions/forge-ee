<?xml version="1.0" encoding="UTF-8"?>
<!--
  Repairs the published 6.1 page of a description of the state of health, which cannot be drawn when a psychiatric finding
  is abnormal: 6.1/tsk.xsl:3518 writes the text "Diagn " into the cell before the attribute that marks it, an XSLT error.
  The national health IT centre corrected the template in 7.0. This is its text of 7.0/tsk.xsl:3502 to 3540, word for word; it differs from 6.1 in
  the word "Diagn " alone, which a normal finding loses with it. The product owner decided on 2026-12-22 to repair it here,
  since the published file is not changed. The version stays 1.0, in which a value-of writes the first of several values.
-->
<xsl:stylesheet version="1.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:urn="urn:hl7-org:v3"
    exclude-result-prefixes="#all">

  <xsl:template name="ObjektiivneLeidPsyh">
    <xsl:param name="parentpos"/>
    <xsl:param name="values"/>
    <xsl:param name="parentcounts"/>
    <xsl:param name="kuup"/>
    <xsl:param name="readKokku"/>
    <xsl:for-each select="$values">
      <tr>
        <xsl:if test="position() = 1 and $parentcounts = 0">
          <td>
            <xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
            <xsl:call-template name="Kuupäev">
              <xsl:with-param name="kuupäev" select="$kuup"/>
            </xsl:call-template>
          </td>
        </xsl:if>
        <td><xsl:if test="urn:interpretationCode/@code = 'FINDING'">
            <xsl:attribute name="class">red-left-border</xsl:attribute>
          </xsl:if>
          <xsl:value-of select="urn:code/@displayName"/>
        </td>
        <td>
          <p id="cell-leid-{$parentpos}psyh{position()}" class="finding-openable finding-openable-leid{$parentpos} obj-finding ">
            <xsl:for-each select="urn:entryRelationship/urn:observation">
              <xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
              <br/>
            </xsl:for-each>
            <br/>
            <xsl:value-of select="urn:text"/>
            <span id="cell-cover-{$parentpos}psyh{position()}" class="table-cell-cover table-cell-cover-leid{$parentpos}"> </span>
          </p>
        </td>
        <td class="hide-in-print table-text-center">
          <input id="check-leid-{$parentpos}psyh{position()}" type="checkbox" class="leid-checkbox leid-checkbox-leid{$parentpos} opening-checkbox"/>
          <label for="check-leid-{$parentpos}psyh{position()}" class="nonselectable"/>
        </td>
      </tr>
    </xsl:for-each>
  </xsl:template>

</xsl:stylesheet>
