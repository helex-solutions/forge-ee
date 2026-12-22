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
    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:urn="urn:hl7-org:v3" xmlns:forge="urn:forge-strict"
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
    with its decision is left to the template after this one.
  -->
  <xsl:template match="urn:structuredBody[not(urn:component/urn:section/urn:entry//urn:act[lower-case(normalize-space(@negationInd)) = ('true', 'false', '1', '0')])]"
      mode="willhealthcare willhealthcare_epSOS willhealthcare_record_sharing" priority="2">
    <xsl:call-template name="forge-will">
      <xsl:with-param name="undecided" select="true()"/>
    </xsl:call-template>
  </xsl:template>

  <!--
    A declaration of will with its decision. Each version of the published page leaves out other parts of the text: a
    paragraph, a footnote, a word in bold, whatever stands beside the list. The product owner decided on 2026-12-22 that
    the full text is shown then. The published page is drawn to see whether it is complete (forge:holds). If nothing is
    missing, the page stays.
  -->
  <xsl:template match="urn:structuredBody" mode="willhealthcare willhealthcare_record_sharing" priority="1">
    <xsl:variable name="published">
      <xsl:apply-imports/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="some $text in urn:component/urn:section/urn:text satisfies not(forge:holds(string($published), $text))">
        <xsl:call-template name="forge-will"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-imports/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!--
    The page of a cross-border declaration up to 6.1 shows the paragraphs of the text, and countries and dates from the
    entries in place of its tables. The full text is shown when it has anything else, or a table that is not on the page
    as it stands; the page draws each country in a table with the same words. Words found elsewhere on the page do not count.
  -->
  <xsl:template match="urn:structuredBody" mode="willhealthcare_epSOS" priority="1">
    <xsl:variable name="published">
      <xsl:apply-imports/>
    </xsl:variable>
    <xsl:variable name="tables" select="$published//table[not(.//table)]/replace(string(.), $forge-spaces, '')"/>
    <xsl:variable name="text" select="urn:component/urn:section/urn:text"/>
    <xsl:choose>
      <xsl:when test="$text//text()[normalize-space()] except $text/(urn:paragraph/urn:content/text() | urn:table//text() | urn:list/urn:item/urn:table//text())
          or (some $table in $text//urn:table/replace(string(.), $forge-spaces, '') satisfies not($table = $tables))">
        <xsl:call-template name="forge-will">
          <xsl:with-param name="entries" select="true()"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-imports/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- The published templates of a free text drop these; in a declaration of will they are part of its text. -->
  <xsl:template match="(urn:title | urn:titleContent | urn:titleFootnote | urn:footnoteRef | urn:renderMultimedia[normalize-space()])[/urn:ClinicalDocument/urn:templateId/substring(@extension, 1, 27) = ('1.3.6.1.4.1.28284.6.1.1.265', '1.3.6.1.4.1.28284.6.1.1.266', '1.3.6.1.4.1.28284.6.1.1.267', '1.3.6.1.4.1.28284.6.1.1.270', '1.3.6.1.4.1.28284.6.1.1.298')]"
      mode="text" priority="1">
    <xsl:text> </xsl:text>
    <xsl:apply-templates select="node()" mode="text"/>
    <xsl:text> </xsl:text>
  </xsl:template>

  <xsl:variable name="forge-will-heading" select="'Tervishoiuteenuse tahteavalduse otsus'"/>
  <xsl:variable name="forge-spaces" select="'[\s&#160;]+'"/>

  <!--
    Whether the page has the words of the text in their order, with nothing left out or added between them; white space
    does not count. Words found one by one would not do: a lost "ei" may stand in another sentence. The order is that of
    the document or that in which the templates of a free text draw it (forge:drawn), and no other.
  -->
  <xsl:function name="forge:holds" as="xs:boolean">
    <xsl:param name="page" as="xs:string"/>
    <xsl:param name="text" as="element()"/>
    <xsl:variable name="words" select="replace($page, $forge-spaces, '')"/>
    <xsl:sequence select="some $order in (string($text), forge:drawn($text)) satisfies contains($words, replace($order, $forge-spaces, ''))"/>
  </xsl:function>

  <!-- The caption of a list twice, the foot of a table below its body, and the title of a link before it. -->
  <xsl:function name="forge:drawn" as="xs:string">
    <xsl:param name="node" as="node()"/>
    <xsl:sequence select="
        if ($node[self::comment() or self::processing-instruction()]) then ''
        else if ($node[self::text()]) then string($node)
        else string-join((
            $node/self::urn:list/urn:caption/forge:drawn(.),
            $node/self::urn:linkHtml/string(@title),
            $node/(node() except urn:tfoot)/forge:drawn(.),
            $node/urn:tfoot/forge:drawn(.)), '')"/>
  </xsl:function>

  <!-- The heading and the whole text of a declaration of will. -->
  <xsl:template name="forge-will">
    <xsl:param name="undecided" select="false()"/>
    <xsl:param name="entries" select="$undecided"/>
    <!-- What the templates of a free text still leave out, such as an element within a superscript. -->
    <xsl:variable name="drawn">
      <xsl:apply-templates select="urn:component/urn:section/urn:text" mode="text"/>
    </xsl:variable>
    <xsl:if test="some $text in urn:component/urn:section/urn:text satisfies not(forge:holds(string($drawn), $text))">
      <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'will: a text that cannot be drawn')"/>
    </xsl:if>
    <tr>
      <td class="rowValue">
        <xsl:for-each select="urn:component/urn:section">
          <table>
            <tr>
              <td>
                <span class="title">
                  <xsl:value-of select="if (/urn:ClinicalDocument/urn:templateId/substring(@extension, 1, 27) = ('1.3.6.1.4.1.28284.6.1.1.270', '1.3.6.1.4.1.28284.6.1.1.298'))
                      then urn:title else $forge-will-heading"/>
                </span>
              </td>
            </tr>
            <xsl:if test="$undecided">
              <tr>
                <td>
                  <xsl:text>Otsus: </xsl:text>
                  <xsl:call-template name="forge-not-recorded"/>
                </td>
              </tr>
            </xsl:if>
            <tr>
              <td>
                <xsl:apply-templates select="urn:text" mode="text"/>
              </td>
            </tr>
            <!-- A cross-border declaration has its countries and dates in the entries as well. An entry is added unless
              the text has a table that says the same, so a reader sees both where they differ. -->
            <xsl:variable name="tables" select="urn:text//urn:table/replace(string(.), $forge-spaces, '')"/>
            <xsl:for-each select="urn:entry/urn:act[$entries and /urn:ClinicalDocument/urn:templateId/substring(@extension, 1, 27) = '1.3.6.1.4.1.28284.6.1.1.270']">
              <xsl:variable name="country" select="string-join(urn:participant/urn:participantRole/urn:code/@displayName, ' ')"/>
              <xsl:variable name="from">
                <xsl:if test="urn:effectiveTime/urn:low/@value">
                  <xsl:call-template name="dateFormat">
                    <xsl:with-param name="date" select="urn:effectiveTime/urn:low/@value"/>
                    <xsl:with-param name="format" select="'time'"/>
                  </xsl:call-template>
                </xsl:if>
              </xsl:variable>
              <xsl:variable name="until">
                <xsl:if test="urn:effectiveTime/urn:high/@value">
                  <xsl:call-template name="dateFormat">
                    <xsl:with-param name="date" select="urn:effectiveTime/urn:high/@value"/>
                    <xsl:with-param name="format" select="'time'"/>
                  </xsl:call-template>
                </xsl:if>
              </xsl:variable>
              <xsl:variable name="same" select="replace(concat(if ($country) then concat('Riik:', $country) else '', if (string($from)) then concat('Kehtivuse algus:', $from) else '',
                  'Kehtiv kuni:', $until), $forge-spaces, '')"/>
              <xsl:if test="not(some $table in $tables satisfies (if (string($until)) then $table = $same else starts-with($table, $same)))">
                <xsl:for-each select="('Riik: '[$country], 'Kehtivuse algus: '[string($from)], 'Kehtiv kuni: '[string($until)])">
                  <tr>
                    <td>
                      <xsl:value-of select="."/>
                      <xsl:value-of select="if (. = 'Riik: ') then $country else if (. = 'Kehtiv kuni: ') then $until else $from"/>
                    </td>
                  </tr>
                </xsl:for-each>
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
