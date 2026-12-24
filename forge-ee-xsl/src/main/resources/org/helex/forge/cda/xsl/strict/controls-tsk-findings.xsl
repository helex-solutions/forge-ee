<?xml version="1.0" encoding="UTF-8"?>
<!--
  Refuses a description of the state of health (tsk.xsl 6.1 to 9.0) whose objective finding has several values in one
  observation or a value that is no number, and otherwise leaves the page to the published stylesheet.

  The page takes the first number and, apart from it, the first unit (7.0/tsk.xsl:2953, 2972, 2993, 3014, 3033, 3273,
  3280). So 80 without a unit before 176 cm reads 80 cm, and of two whole measurements the second is lost without a sign. A value
  written as text is lost too: a pulse of 65 in one value and its unit in the next reads "Pulss: 1/min", and a pulse given as a text, a
  range or a code reads "Pulss:". Where the document has no value itself, the place stays empty, as published.

  The body mass index is computed from a weight and a square of the height in m2, whatever the unit of the latter (:2991).
  Without two numbers it reads "NaN", and with the height in m it is a wrong number that looks right. So it is refused
  without two numbers or without that unit, and when it is given as one number, which the page leaves out.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:forge="urn:forge-strict"
    exclude-result-prefixes="#all">

  <xsl:template match="/urn:ClinicalDocument">
    <!-- The sex, the one coded value here, is not among the findings of the page. Of a finding that the document denies
         the page has the unprocessable words, whatever its value is. -->
    <xsl:if test=".//urn:section[urn:code/@code = 'OBJFIND']//urn:observation[not(ancestor-or-self::*/@forge:verdict)][count(urn:value) gt 1
        or not(urn:code/@code = ('263495000', '60621009')) and urn:value[not(normalize-space(@value))]
            [normalize-space(.) or .//(@value | @code | @displayName | @unit)[normalize-space(.)]]
        or urn:code/@code = '60621009' and not(urn:value[
            urn:numerator/@value[. castable as xs:decimal][number(.) gt 0]
            and urn:denominator[normalize-space(@unit) = ('m2', 'm^2', 'm²')]/@value[. castable as xs:decimal][number(.) gt 0]])]">
      <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'a finding with several values or a value that is no number')"/>
    </xsl:if>
    <xsl:apply-imports/>
  </xsl:template>

</xsl:stylesheet>
