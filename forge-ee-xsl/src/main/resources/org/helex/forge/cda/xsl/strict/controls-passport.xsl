<?xml version="1.0" encoding="UTF-8"?>
<!--
  What the page of the immunisation passport leaves out without a word: a part of a vaccination that does not stand where
  the page looks for it, and a disease without a name.

  The published page takes the first entryRelationship for the vaccine and the second for the next vaccination, and leaves
  out anything else without a word: a passport that writes the next vaccination first shows neither. The product owner
  decided on 2026-12-22 that the unprocessable words then stand in the cells of that part: vaccine, batch, dose and dose
  number, or the next vaccination. A part that the document does not have leaves its cells empty, and no cell shows a value
  of the other part.

  The page names a disease by the displayName of its methodCode alone. When that is missing, both Estonian tables leave the
  disease out, and a vaccination without any methodCode shows against no disease. The words stand in place of the disease.
  The English table names a disease by its code, as published, and leaves the cell empty for a code it does not know.

  The published templates draw the page, from a copy of the document in which each such vaccination has a mark in place of
  what is missing; the words replace every cell with that mark. The mark is a character that the document does not have.
  Any other passport is drawn as published, from the document itself.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:forge="urn:forge-strict"
    exclude-result-prefixes="#all">

  <!-- Set by the renderer for each render: the place of the unprocessable words needs it. -->
  <xsl:param name="forge-strict-nonce"/>

  <xsl:mode name="forge-parts" on-no-match="shallow-copy"/>
  <xsl:mode name="forge-marks" on-no-match="shallow-copy"/>

  <xsl:function name="forge:vaccine-elsewhere" as="xs:boolean">
    <xsl:param name="vaccination" as="element()"/>
    <xsl:sequence select="exists($vaccination/urn:entryRelationship[position() != 1][urn:substanceAdministration])"/>
  </xsl:function>

  <xsl:function name="forge:next-elsewhere" as="xs:boolean">
    <xsl:param name="vaccination" as="element()"/>
    <xsl:sequence select="exists($vaccination/urn:entryRelationship[position() != 2][urn:procedure])"/>
  </xsl:function>

  <!-- Whether the page would leave a part or a disease out, or show the number of another part as the number of the dose. -->
  <xsl:function name="forge:incomplete" as="xs:boolean">
    <xsl:param name="vaccination" as="element()"/>
    <xsl:sequence select="forge:vaccine-elsewhere($vaccination) or forge:next-elsewhere($vaccination)
        or exists($vaccination/urn:entryRelationship[1][not(urn:substanceAdministration)]/urn:sequenceNumber)
        or not($vaccination/urn:methodCode) or exists($vaccination/urn:methodCode[not(normalize-space(@displayName))])"/>
  </xsl:function>

  <xsl:template match="/urn:ClinicalDocument[urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'IMM']/urn:entry/urn:procedure[forge:incomplete(.)]]"
      priority="1">
    <xsl:variable name="said" select="string-join((.//text(), .//@*), '')"/>
    <xsl:variable name="mark" as="xs:string"
        select="string((for $c in 57344 to 63743 return codepoints-to-string($c)[not(contains($said, .))])[1])"/>
    <xsl:variable name="document">
      <xsl:apply-templates select="/" mode="forge-parts">
        <xsl:with-param name="mark" select="$mark" tunnel="yes"/>
      </xsl:apply-templates>
    </xsl:variable>
    <xsl:variable name="page">
      <xsl:apply-templates select="$document/urn:ClinicalDocument"/>
    </xsl:variable>
    <xsl:apply-templates select="$page" mode="forge-marks">
      <xsl:with-param name="mark" select="$mark" tunnel="yes"/>
    </xsl:apply-templates>
  </xsl:template>

  <xsl:template match="urn:section[urn:code/@code = 'IMM']/urn:entry/urn:procedure[forge:incomplete(.)]" mode="forge-parts">
    <xsl:param name="mark" as="xs:string" tunnel="yes"/>
    <xsl:variable name="number" select="(urn:entryRelationship/urn:sequenceNumber/@value)[1]"/>
    <xsl:copy>
      <xsl:copy-of select="@*, node() except (urn:methodCode, urn:entryRelationship)"/>
      <xsl:for-each select="urn:methodCode">
        <xsl:copy>
          <xsl:copy-of select="@*"/>
          <xsl:if test="not(normalize-space(@displayName))">
            <xsl:attribute name="displayName" select="$mark"/>
          </xsl:if>
          <xsl:copy-of select="node()"/>
        </xsl:copy>
      </xsl:for-each>
      <xsl:if test="not(urn:methodCode)">
        <methodCode xmlns="urn:hl7-org:v3" displayName="{$mark}"/>
      </xsl:if>
      <xsl:choose>
        <xsl:when test="forge:vaccine-elsewhere(.)">
          <entryRelationship xmlns="urn:hl7-org:v3">
            <!-- The page sorts by this number, so the vaccination keeps its place among the others. -->
            <sequenceNumber value="{$number}{$mark}"/>
            <substanceAdministration>
              <doseQuantity value="{$mark}"/>
              <consumable><manufacturedProduct><manufacturedMaterial>
                <name><xsl:value-of select="$mark"/></name>
                <lotNumberText><xsl:value-of select="$mark"/></lotNumberText>
              </manufacturedMaterial></manufacturedProduct></consumable>
            </substanceAdministration>
          </entryRelationship>
        </xsl:when>
        <xsl:when test="urn:entryRelationship[1]/urn:substanceAdministration">
          <xsl:copy-of select="urn:entryRelationship[1]"/>
        </xsl:when>
        <xsl:otherwise>
          <entryRelationship xmlns="urn:hl7-org:v3"/>
        </xsl:otherwise>
      </xsl:choose>
      <xsl:choose>
        <xsl:when test="forge:next-elsewhere(.)">
          <!-- As a date: of a text the English table only says "Vaccination completed". -->
          <entryRelationship xmlns="urn:hl7-org:v3">
            <procedure><effectiveTime value="{string-join((1 to 8) ! $mark)}"/></procedure>
          </entryRelationship>
        </xsl:when>
        <xsl:when test="urn:entryRelationship[2]/urn:procedure">
          <xsl:copy-of select="urn:entryRelationship[2]"/>
        </xsl:when>
        <xsl:otherwise>
          <entryRelationship xmlns="urn:hl7-org:v3"/>
        </xsl:otherwise>
      </xsl:choose>
      <xsl:if test="$number">
        <entryRelationship xmlns="urn:hl7-org:v3">
          <sequenceNumber value="{$number}"/>
        </entryRelationship>
      </xsl:if>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="td" mode="forge-marks">
    <xsl:param name="mark" as="xs:string" tunnel="yes"/>
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <xsl:choose>
        <xsl:when test="contains(string(.), $mark) and not(.//td)">
          <span data-forge-strict="{$forge-strict-nonce}:part"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:apply-templates select="node()" mode="#current"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:copy>
  </xsl:template>

</xsl:stylesheet>
