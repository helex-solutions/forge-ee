<?xml version="1.0" encoding="UTF-8"?>
<!--
  Draws the answers of a health declaration, in place of three templates of the published healthdeclaration.xsl.

  The published page draws boxes only for the values true and false, and two empty ones when there is no value. An answer
  whose value is unknown (nullFlavor) shows no box at all, and a reader cannot tell that the question was asked. The
  product owner decided on 2026-12-22 that it says "not recorded" where the boxes would be, in the language of the
  document as the labels are. The words stand in brackets, as the boxes do on the strict page, so that "ei ole märgitud"
  cannot be read as the answer "ei".

  Everything else is drawn as published, with a space around each box: "[x] jah [ ] ei", not "[x]jah[ ]ei".
  strict/controls-certificate.xsl refuses every other value before this module draws anything.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xmlns:urn="urn:hl7-org:v3"
    exclude-result-prefixes="#all">

  <!-- A yes/no question: called for each value, of which the free text beside the answer is one. -->
  <xsl:template name="radiobutton">
    <xsl:text> </xsl:text>
    <xsl:choose>
      <xsl:when test="@value = 'true'">
        <input type="radio" checked="Y" disabled="disabled"/>
        <xsl:text> </xsl:text>
        <xsl:call-template name="jah"/>
        <xsl:text> </xsl:text>
        <input type="radio" disabled="disabled"/>
        <xsl:text> </xsl:text>
        <xsl:call-template name="ei"/>
      </xsl:when>
      <xsl:when test="@value = 'false'">
        <input type="radio" disabled="disabled"/>
        <xsl:text> </xsl:text>
        <xsl:call-template name="jah"/>
        <xsl:text> </xsl:text>
        <input type="radio" checked="Y" disabled="disabled"/>
        <xsl:text> </xsl:text>
        <xsl:call-template name="ei"/>
      </xsl:when>
      <xsl:when test="@nullFlavor and tokenize(@xsi:type, ':')[last()] = 'BL'">
        <xsl:call-template name="forge-not-recorded"/>
      </xsl:when>
    </xsl:choose>
  </xsl:template>

  <!-- A yes/no question without any value. -->
  <xsl:template name="emptyRadiobutton">
    <xsl:text> </xsl:text>
    <input type="radio" disabled="disabled"/>
    <xsl:text> </xsl:text>
    <xsl:call-template name="jah"/>
    <xsl:text> </xsl:text>
    <input type="radio" disabled="disabled"/>
    <xsl:text> </xsl:text>
    <xsl:call-template name="ei"/>
  </xsl:template>

  <!-- One line of a list of conditions, with a single box. -->
  <xsl:template name="option">
    <xsl:param name="subdata"/>
    <tr>
      <td valign="baseline" width="400">
        <xsl:for-each select="urn:observation">
          <xsl:if test="$subdata = 'true'">
            <xsl:text>&#160;&#160;&#160;&#160;&#160;&#160; </xsl:text>
          </xsl:if>
          <xsl:choose>
            <xsl:when test="urn:value/@value = 'true'">
              <input type="checkbox" checked="Y" disabled="disabled"/>
            </xsl:when>
            <xsl:when test="urn:value/@value = 'false'">
              <input type="checkbox" disabled="disabled"/>
            </xsl:when>
            <xsl:when test="urn:value/@nullFlavor">
              <xsl:call-template name="forge-not-recorded"/>
            </xsl:when>
            <!-- The two conditions that only head a list of their own have no box. -->
            <xsl:when test="urn:code/@code = ('19.2', '20.2')">
              <xsl:text>&#160;&#160;&#160;</xsl:text>
            </xsl:when>
            <xsl:otherwise>
              <input type="checkbox" disabled="disabled"/>
            </xsl:otherwise>
          </xsl:choose>
          <xsl:text> </xsl:text>
        </xsl:for-each>
        <xsl:value-of select="urn:observation/urn:code/@displayName"/>
      </td>
      <td class="rowValue" valign="baseline">
        <xsl:for-each select="urn:observation/urn:value">
          <xsl:value-of select="."/>
        </xsl:for-each>
      </td>
    </tr>
  </xsl:template>

  <xsl:template name="forge-not-recorded">
    <xsl:variable name="language" select="//urn:languageCode/@code"/>
    <xsl:value-of select="if ($language = 'RUS') then '[не указано]'
        else if ($language = 'ENG') then '[not recorded]'
        else '[ei ole märgitud]'"/>
  </xsl:template>

</xsl:stylesheet>
