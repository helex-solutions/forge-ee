<?xml version="1.0" encoding="UTF-8"?>
<!--
  Refuses a declaration of will that the published page of 4.0 to 6.0 shows wrongly or in part; strict/controls-certificate.xsl
  refuses what no version shows. It matches the document, that module its ClinicalDocument, so that each hands over to
  the next.

  - The type 298 came with 6.1; before it the page shows the header alone.
  - The page shows only the caption and the content of each list item. Any other text of the declaration is lost.
  - The page of a cross-border declaration (270) shows no country and no date when its decision is written in another way
    than true or false, as 1 or TRUE. A refusal is shown as such, in the words of the document.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:forge="urn:forge-strict"
    exclude-result-prefixes="#all">

  <xsl:template match="/">
    <xsl:if test="/urn:ClinicalDocument[urn:templateId/substring(@extension, 1, 27) = '1.3.6.1.4.1.28284.6.1.1.298']">
      <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'certificate: a type without a layout')"/>
    </xsl:if>
    <xsl:if test="/urn:ClinicalDocument[urn:templateId/substring(@extension, 1, 27) = ('1.3.6.1.4.1.28284.6.1.1.265', '1.3.6.1.4.1.28284.6.1.1.266', '1.3.6.1.4.1.28284.6.1.1.267')
        and urn:component/urn:structuredBody/urn:component/urn:section/urn:text[(.//text()[normalize-space()] except urn:list/urn:item/(urn:caption | urn:content)/text())]]">
      <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'will: a text the page does not show')"/>
    </xsl:if>
    <xsl:if test="/urn:ClinicalDocument[urn:templateId/substring(@extension, 1, 27) = '1.3.6.1.4.1.28284.6.1.1.270'
        and urn:component/urn:structuredBody/urn:component/urn:section/urn:entry/urn:act[lower-case(normalize-space(@negationInd)) = ('true', 'false', '1', '0') and not(@negationInd = ('true', 'false'))]]">
      <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'will: a cross-border decision the page does not show')"/>
    </xsl:if>
    <xsl:apply-imports/>
  </xsl:template>

</xsl:stylesheet>
