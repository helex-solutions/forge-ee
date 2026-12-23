<?xml version="1.0" encoding="UTF-8"?>
<!--
  The table of operations of the description of the state of health (tsk.xsl 6.1 to 9.0). It replaces the template
  Operatsioonid (9.0/tsk.xsl:3714 to 3752, the same in all six versions) and has its headings, columns and cells.

  The published page writes the name of the main code alone. The side of an operation is a further code of the same
  operation (a qualifier, in the national samples "Parem pool"), so the page shows an operation of one side without saying
  which. Here each further code stands on a line of its own below the name, as the discharge summary (epikriis.xsl) has it,
  and so does the site of the body when it is recorded apart. A code without a name stands as its code.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:fo="urn:forge-strict:tsk-operations"
    exclude-result-prefixes="#all">

  <!-- What a code says: its name, else its text, else the code; for one that is said to be unknown, or a side that says nothing, that. -->
  <xsl:function name="fo:name" as="xs:string">
    <xsl:param name="code" as="element()"/>
    <xsl:variable name="said" select="($code/@displayName, $code/urn:originalText, $code/text(), $code/@code) ! normalize-space(.)[. != '']"/>
    <xsl:variable name="language" select="upper-case(normalize-space(root($code)/*/urn:languageCode[1]/@code))"/>
    <xsl:sequence select="if (exists($said)) then $said[1]
        else if ($code/@nullFlavor or $code/parent::urn:qualifier or $code/self::urn:code) then (map{'RUS': '[не указано]', 'ENG': '[not recorded]'}($language), '[ei ole märgitud]')[1]
        else ''"/>
  </xsl:function>

  <xsl:template name="Operatsioonid">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'SUR']">
      <div id="Operatsioonid-block" class="data-block print-toggle">
        <a id="part-Operatsioonid" class="bookmarklink"/>
        <hr/>
        <h2 class="no-bottom-margin">Operatsioonid</h2>
        <table class="white-table no-bottom-margin">
          <tr>
            <th>Kuupäev</th>
            <th>Nimetus</th>
            <th>Kirjeldus</th>
            <th>Viide (link tervikdokumendile)</th>
          </tr>
          <xsl:for-each select="urn:entry/urn:procedure">
            <tr>
              <td>
                <xsl:call-template name="Kuupäev">
                  <xsl:with-param name="kuupäev" select="urn:effectiveTime[1]/@value"/>
                </xsl:call-template>
              </td>
              <td>
                <xsl:value-of select="urn:code[1]/fo:name(.)"/>
                <xsl:for-each select="(urn:code[1]/urn:qualifier/urn:value/(., urn:qualifier/urn:value), (urn:approachSiteCode, urn:targetSiteCode)/(., urn:qualifier/urn:value/(., urn:qualifier/urn:value)))[fo:name(.) != '']">
                  <br/>
                  <xsl:value-of select="fo:name(.)"/>
                </xsl:for-each>
              </td>
              <td>
                <xsl:value-of select="urn:text"/>
              </td>
              <td>
                <xsl:for-each select="if (urn:reference) then urn:reference else .">
                  <xsl:if test="position() gt 1"><br/></xsl:if>
                  <a>
                    <xsl:value-of select="self::urn:reference/urn:externalDocument/urn:code/@displayName"/>
                    <xsl:text> nr </xsl:text>
                    <xsl:value-of select="self::urn:reference/urn:externalDocument/urn:id/@extension"/>
                  </a>
                </xsl:for-each>
              </td>
            </tr>
          </xsl:for-each>
        </table>
      </div>
    </xsl:for-each>
  </xsl:template>

</xsl:stylesheet>
