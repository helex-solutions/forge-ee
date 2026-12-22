<?xml version="1.0" encoding="UTF-8"?>
<!--
  Refuses a description of the state of health (tsk.xsl 6.1 and 7.0) whose objective finding has several values in one
  observation, or a unit without a number, and otherwise leaves the page to the published stylesheet.

  The page takes the first number and, apart from it, the first unit (7.0/tsk.xsl:2953, 2972, 2993, 3014, 3033, 3273,
  3280). So 80 without a unit before 176 cm reads 80 cm, and of two whole measurements the second is lost without a sign. A value
  written as text is lost too: a pulse of 65 in one value and its unit in the next reads "Pulss: 1/min".
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:forge="urn:forge-strict"
    exclude-result-prefixes="#all">

  <xsl:template match="/urn:ClinicalDocument">
    <xsl:if test=".//urn:section[urn:code/@code = 'OBJFIND']//urn:observation[count(urn:value) gt 1
        or urn:value[normalize-space(@unit)][not(normalize-space(@value))]]">
      <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'a finding with several values or a unit without a number')"/>
    </xsl:if>
    <xsl:apply-imports/>
  </xsl:template>

</xsl:stylesheet>
