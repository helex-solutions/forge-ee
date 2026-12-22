<?xml version="1.0" encoding="UTF-8"?>
<!--
  Refuses a declaration of will that the published page of 8.0 and 8.2 shows wrongly or in part; strict/controls-certificate.xsl
  refuses what no version shows. It matches the document, that module its ClinicalDocument, so that each hands over to
  the next.

  - The page never says that a cross-border declaration (270) is a refusal: it reads the same as a consent.
  - Of a declaration on personal data (270, 298) the page shows the caption and the content of each list item and
    paragraph; any other text is lost.
  - Of the other declarations it shows the whole text when a list item holds a paragraph or a footnote, and otherwise
    only the caption and the content of each list item.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:forge="urn:forge-strict"
    exclude-result-prefixes="#all">

  <xsl:template match="/">
    <xsl:if test="/urn:ClinicalDocument[urn:templateId/substring(@extension, 1, 27) = '1.3.6.1.4.1.28284.6.1.1.270'
        and urn:component/urn:structuredBody/urn:component/urn:section/urn:entry//urn:act[lower-case(normalize-space(@negationInd)) = ('true', 'false', '1', '0') and @negationInd != 'false']]">
      <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'will: a cross-border refusal that reads as a consent')"/>
    </xsl:if>
    <xsl:if test="/urn:ClinicalDocument[urn:templateId/substring(@extension, 1, 27) = ('1.3.6.1.4.1.28284.6.1.1.270', '1.3.6.1.4.1.28284.6.1.1.298')
        and urn:component/urn:structuredBody/urn:component/urn:section/urn:text[(.//text()[normalize-space()] except (urn:list/urn:item | urn:paragraph)/(urn:caption | urn:content)/text())]]">
      <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'will: a text the page does not show')"/>
    </xsl:if>
    <xsl:if test="/urn:ClinicalDocument[urn:templateId/substring(@extension, 1, 27) = ('1.3.6.1.4.1.28284.6.1.1.265', '1.3.6.1.4.1.28284.6.1.1.266', '1.3.6.1.4.1.28284.6.1.1.267')
        and urn:component/urn:structuredBody/urn:component/urn:section/urn:text[not(urn:list//urn:item/urn:paragraph/urn:content/text() or urn:list//urn:footnote)][(.//text()[normalize-space()] except urn:list/urn:item/(urn:caption | urn:content)/text())]]">
      <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'will: a text the page does not show')"/>
    </xsl:if>
    <xsl:apply-imports/>
  </xsl:template>

</xsl:stylesheet>
