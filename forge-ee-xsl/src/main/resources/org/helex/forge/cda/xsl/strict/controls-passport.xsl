<?xml version="1.0" encoding="UTF-8"?>
<!--
  Refuses an immunisation passport the published page cannot show in full, and otherwise leaves the page to the published
  stylesheet.

  The page names a disease by the displayName of its methodCode alone. When that is missing, both Estonian tables leave
  the disease out, and the English one names it only for a known code: the vaccination would show against no disease. A
  vaccination without any methodCode shows so too, and the second Estonian table leaves it out.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:forge="urn:forge-strict"
    exclude-result-prefixes="#all">

  <xsl:template match="/urn:ClinicalDocument">
    <xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'IMM']/urn:entry
        /urn:procedure[not(urn:methodCode) or urn:methodCode[not(normalize-space(@displayName))]]">
      <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'passport: a disease without a name')"/>
    </xsl:if>
    <xsl:apply-imports/>
  </xsl:template>

</xsl:stylesheet>
