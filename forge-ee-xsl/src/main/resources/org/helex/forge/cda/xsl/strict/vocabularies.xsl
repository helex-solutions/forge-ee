<?xml version="1.0" encoding="UTF-8"?>
<!--
  The vocabularies that main.xsl 4.0 to 9.0 looks up and that were never published (PS/cdaCommon.xsl): the words for a missing
  value, for unknown information and for the units. Product owner, 2026-12-22: the document is shown, and where such a file would
  have supplied something, the words of fv:UNDEFINED stand beside the code or unit of the document. No other version's
  file takes the place of a missing one.

  For a missing value the page has words of its own (commonBlocks.xsl, show-noneFlavor): "Informatsioon puudub", whatever the
  reason. They stay. The reason stands beside them, because "information is missing" is not the whole truth of a value that
  is withheld (MSK) or was never asked for (NASK).

  Of the other three templates none is called on a page of main.xsl. They are here so that no look-up is left.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:n1="urn:hl7-org:v3"
    xmlns:fv="urn:forge-strict:vocabularies"
    exclude-result-prefixes="#all">

  <xsl:variable name="fv:UNDEFINED" as="xs:string" select="
      let $language := lower-case(normalize-space((/n1:ClinicalDocument/n1:languageCode/@code)[1]))
      return if ($language = 'est' or matches($language, '^et([-_].*)?$')) then 'Ei ole riiklikult määratletud'
             else if ($language = 'rus' or matches($language, '^ru([-_].*)?$')) then 'Не определено на национальном уровне'
             else 'Not defined nationally'"/>

  <xsl:template name="show-noneFlavor">
    <xsl:param name="data"/>
    <xsl:variable name="reason" select="normalize-space(string-join($data, ' '))"/>
    <xsl:value-of select="' Informatsioon puudub ' || (if ($reason = ('', 'NI')) then '' else '(' || $reason || ') ')"/>
  </xsl:template>

  <xsl:template name="show-unknownInfo" match="/n1:SNOMEDCTInformation/n1:SNOMEDCTEntry">
    <xsl:param name="data"/>
    <xsl:value-of select="$data || ': ' || $fv:UNDEFINED"/>
  </xsl:template>

  <xsl:template name="show-unitMeasures">
    <xsl:param name="val"/>
    <xsl:value-of select="$val || ': ' || $fv:UNDEFINED"/>
  </xsl:template>

  <!-- It says whether a unit is in the file. Without the file no unit is. -->
  <xsl:template name="check-unitMeasures">
    <xsl:param name="val"/>
  </xsl:template>

</xsl:stylesheet>
