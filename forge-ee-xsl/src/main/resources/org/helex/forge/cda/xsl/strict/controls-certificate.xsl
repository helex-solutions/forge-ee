<?xml version="1.0" encoding="UTF-8"?>
<!--
  Refuses a health declaration, a certificate or a declaration of will that the published page of any version shows
  wrongly or in part, and otherwise leaves the page to the published stylesheet.

  - A document of a type the page has no layout for, or without a structured body, shows its header alone.
  - A yes/no answer of a health declaration that is neither true, false nor unknown (nullFlavor) shows no box, only its
    question. An answer that contradicts itself, a second answer and a free text without its answer are refused with it.
    What the page does with an unknown answer, strict/controls-declaration.xsl corrects.
    Not questions of this kind: 1.5, a free text, and what is asked under a question of section 1, amounts and texts.
  - A declaration of will that records some of its decisions and leaves others out: the page does not say which. One
    without any decision is drawn by strict/controls-declaration.xsl, which says that it is not recorded.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:forge="urn:forge-strict"
    exclude-result-prefixes="#all">

  <xsl:template match="/urn:ClinicalDocument">
    <xsl:if test="not(urn:templateId/substring(@extension, 1, 27) = ('1.3.6.1.4.1.28284.6.1.1.249', '1.3.6.1.4.1.28284.6.1.1.250', '1.3.6.1.4.1.28284.6.1.1.251', '1.3.6.1.4.1.28284.6.1.1.265', '1.3.6.1.4.1.28284.6.1.1.266', '1.3.6.1.4.1.28284.6.1.1.267', '1.3.6.1.4.1.28284.6.1.1.270', '1.3.6.1.4.1.28284.6.1.1.298'))">
      <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'certificate: a type without a layout')"/>
    </xsl:if>
    <xsl:if test="not(urn:component/urn:structuredBody)">
      <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'certificate: no structured body')"/>
    </xsl:if>
    <xsl:if test="urn:templateId/substring(@extension, 1, 27) = '1.3.6.1.4.1.28284.6.1.1.251'
        and urn:component/urn:structuredBody/urn:component/urn:section/urn:entry/(urn:observation
        | urn:observation[not(../../urn:code/@code = '1')]/urn:entryRelationship/urn:observation)
        [not(../../urn:code/@code = '1' and urn:code/@code = '1.5')]
        [urn:value][count(urn:value[tokenize(@xsi:type, ':')[last()] = 'BL']) != 1
          or urn:value[tokenize(@xsi:type, ':')[last()] = 'BL'][not(@nullFlavor) and not(@value = ('true', 'false')) or @nullFlavor and @value]]">
      <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'declaration: an answer that is not yes, no or unknown')"/>
    </xsl:if>
    <xsl:if test="urn:templateId/substring(@extension, 1, 27) = ('1.3.6.1.4.1.28284.6.1.1.265', '1.3.6.1.4.1.28284.6.1.1.266', '1.3.6.1.4.1.28284.6.1.1.267', '1.3.6.1.4.1.28284.6.1.1.270', '1.3.6.1.4.1.28284.6.1.1.298')
        and urn:component/urn:structuredBody/urn:component/urn:section/urn:entry//urn:act[lower-case(normalize-space(@negationInd)) = ('true', 'false', '1', '0')]
        and (not(urn:component/urn:structuredBody/urn:component/urn:section/urn:entry/urn:act[lower-case(normalize-space(@negationInd)) = ('true', 'false', '1', '0')])
          or urn:component/urn:structuredBody/urn:component/urn:section/urn:entry/urn:act[not(lower-case(normalize-space(@negationInd)) = ('true', 'false', '1', '0'))])">
      <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'will: only some of its decisions')"/>
    </xsl:if>
    <xsl:apply-imports/>
  </xsl:template>

</xsl:stylesheet>
