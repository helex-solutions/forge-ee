<?xml version="1.0" encoding="UTF-8"?>
<!--
  main.xsl 4.0 also misses the labels of the patient summary (PS/epSOSDisplayLabels.xml), which 5.0 to 9.0 have. The published page
  then shows the number of the label: "27 8.0 [h]" for "every 8.0 [h]", where the number reads as a part of the dose.
  The words of fv:UNDEFINED stand for each label. The labels of 5.0 are not used: they are the file of another version.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:fv="urn:forge-strict:vocabularies"
    exclude-result-prefixes="#all">

  <xsl:import href="vocabularies.xsl"/>

  <xsl:template name="show-displayLabels">
    <xsl:param name="data"/>
    <xsl:value-of select="$fv:UNDEFINED || ' '"/>
  </xsl:template>

</xsl:stylesheet>
