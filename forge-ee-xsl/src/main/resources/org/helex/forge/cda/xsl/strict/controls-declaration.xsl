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

  <!--
    A declaration of will without any decision: no act has a negationInd that is true or false. The published page then
    shows nothing of it, or its text alone, which may read as a consent. The product owner decided on 2026-12-22 that
    the page says "Otsus: [ei ole märgitud]" under the heading and shows the text of the document below. A declaration
    with its decision is left to the published templates.
  -->
  <xsl:template match="urn:structuredBody[not(urn:component/urn:section/urn:entry//urn:act[lower-case(normalize-space(@negationInd)) = ('true', 'false', '1', '0')])]"
      mode="willhealthcare willhealthcare_epSOS willhealthcare_record_sharing">
    <tr>
      <td class="rowValue">
        <xsl:for-each select="urn:component/urn:section">
          <table>
            <tr>
              <td>
                <span class="title">
                  <xsl:value-of select="if (/urn:ClinicalDocument/urn:templateId/substring(@extension, 1, 27) = ('1.3.6.1.4.1.28284.6.1.1.270', '1.3.6.1.4.1.28284.6.1.1.298'))
                      then urn:title else 'Tervishoiuteenuse tahteavalduse otsus'"/>
                </span>
              </td>
            </tr>
            <tr>
              <td>
                <xsl:text>Otsus: </xsl:text>
                <xsl:call-template name="forge-not-recorded"/>
              </td>
            </tr>
            <tr>
              <td>
                <xsl:apply-templates select="urn:text" mode="text"/>
              </td>
            </tr>
            <!-- A cross-border declaration has its countries and dates here as well. The published page takes them from
              here; the text has them in a table each, so only a country that the text leaves out is added, and the dates of an entry without a country. -->
            <xsl:for-each select="urn:entry/urn:act[/urn:ClinicalDocument/urn:templateId/substring(@extension, 1, 27) = '1.3.6.1.4.1.28284.6.1.1.270']
                [not(urn:participant/urn:participantRole/urn:code/@displayName = current()/urn:text//urn:td)]">
              <xsl:if test="urn:participant/urn:participantRole/urn:code/@displayName">
                <tr>
                  <td>
                    <xsl:text>Riik: </xsl:text>
                    <xsl:value-of select="urn:participant/urn:participantRole/urn:code/@displayName"/>
                  </td>
                </tr>
              </xsl:if>
              <xsl:if test="urn:effectiveTime/urn:low/@value">
                <tr>
                  <td>
                    <xsl:text>Kehtivuse algus: </xsl:text>
                    <xsl:call-template name="dateFormat">
                      <xsl:with-param name="date" select="urn:effectiveTime/urn:low/@value"/>
                      <xsl:with-param name="format" select="'time'"/>
                    </xsl:call-template>
                  </td>
                </tr>
              </xsl:if>
              <xsl:if test="urn:effectiveTime/urn:high/@value">
                <tr>
                  <td>
                    <xsl:text>Kehtiv kuni: </xsl:text>
                    <xsl:call-template name="dateFormat">
                      <xsl:with-param name="date" select="urn:effectiveTime/urn:high/@value"/>
                      <xsl:with-param name="format" select="'time'"/>
                    </xsl:call-template>
                  </td>
                </tr>
              </xsl:if>
            </xsl:for-each>
          </table>
        </xsl:for-each>
      </td>
    </tr>
    <tr>
      <td>&#160;</td>
    </tr>
  </xsl:template>

  <xsl:template name="forge-not-recorded">
    <xsl:variable name="language" select="//urn:languageCode/@code"/>
    <xsl:value-of select="if ($language = 'RUS') then '[не указано]'
        else if ($language = 'ENG') then '[not recorded]'
        else '[ei ole märgitud]'"/>
  </xsl:template>

</xsl:stylesheet>
