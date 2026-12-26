<?xml version="1.0" encoding="UTF-8"?>
<!--
  Draws the answers of a health declaration, in place of three templates of the published healthdeclaration.xsl.

  The published page draws boxes only for the values true and false, and two empty ones when there is no value. An answer
  whose value is unknown (nullFlavor) shows no box at all, and a reader cannot tell that the question was asked. The
  product owner decided on 2026-12-22 that it says "not recorded" where the boxes would be, in the language of the
  document as the labels are. The words stand in brackets, as the boxes do on the strict page, so that "ei ole märgitud"
  cannot be read as the answer "ei".

  An answer that is neither yes, no nor unknown, one that contradicts itself, a second answer and a free text without its
  answer have the unprocessable words in place of the boxes, beside their question; a free text stays in its own cell.
  Everything else is drawn as published, with a space around each box: "[x] jah [ ] ei", not "[x]jah[ ]ei"; no line breaks in or after a box.

  Two texts of one answer stand on lines of their own, and so do two values of a question below another; the page joins them
  into one. The questions 16 and 17, for whose free text the page has no place or only the second one, have it beside the
  answer. A section of the declaration that the page of its version does not draw, and a restriction of a health
  certificate from a list that the page does not know, have the words beside their name. The decision of a health certificate
  whose code has no name is its code with the words beside it: the published samples give the codes 2 and 3 one name.

  Of the other certificates of the page it draws what the published one shows wrongly, in part or not at all: a document
  of a type that the page has no layout for, and a declaration of will without a decision, with only some of its decisions,
  that refuses the sharing of data, or whose text is not on the page as a whole.

  This is the module of 7.0 to 9.0; controls-declaration-6.1.xsl and controls-declaration-4.0.xsl import it and say which
  layouts their page has.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:urn="urn:hl7-org:v3" xmlns:forge="urn:forge-strict" xmlns:fs="urn:forge-strict:status" xmlns:fc="urn:forge-strict:countries"
    exclude-result-prefixes="#all">
  <xsl:import href="status.xsl"/><xsl:import href="countries.xsl"/>
  <!-- Set by the renderer for each render: the place of the unprocessable words needs it. -->
  <xsl:param name="forge-strict-nonce"/>

  <!-- The types of a declaration of will that the page of this version draws from the text of the document alone: on data in
       another country (270) and for the Ministry of Defence (298). -->
  <xsl:variable name="forge-from-text" as="xs:string*" select="('1.3.6.1.4.1.28284.6.1.1.270', '1.3.6.1.4.1.28284.6.1.1.298')"/>

  <!-- The type of the document. The published page tests them in this order. -->
  <xsl:function name="forge:type" as="xs:string">
    <xsl:param name="node" as="node()"/>
    <xsl:variable name="types" select="root($node)/urn:ClinicalDocument/urn:templateId/substring(@extension, 1, 27)"/>
    <xsl:sequence select="string((for $n in ('251', '250', '249', '265', '266', '267', '270', '298') return $types[. = '1.3.6.1.4.1.28284.6.1.1.' || $n])[1])"/>
  </xsl:function>

  <xsl:template name="forge-words">
    <span data-forge-strict="{$forge-strict-nonce}:part"/>
  </xsl:template>

  <!-- What the page has no place for, by its name. -->
  <xsl:template name="forge-named-words">
    <xsl:param name="name"/>
    <tr>
      <td class="rowValue">
        <xsl:value-of select="if ($name) then concat($name, ': ') else ''"/>
        <xsl:call-template name="forge-words"/>
      </td>
    </tr>
  </xsl:template>

  <!--
    The layout of each type, as published. A type without one, or a document without a structured body, shows its header
    alone on the published page; here the words stand in place of the body.
  -->
  <xsl:template name="chooseCertificateDocument">
    <xsl:variable name="type" select="forge:type(.)"/>
    <xsl:variable name="body" select="urn:component/urn:structuredBody"/>
    <xsl:choose>
      <xsl:when test="not($body)"><xsl:call-template name="forge-words"/></xsl:when>
      <xsl:when test="ends-with($type, '.251')">
        <xsl:variable name="page"><xsl:apply-templates select="$body" mode="healthdeclaration"/></xsl:variable>
        <xsl:apply-templates select="$body" mode="healthdeclaration"/>
        <!-- The page writes the title of each section that it draws. -->
        <xsl:for-each select="$body/urn:component/urn:section[urn:entry or urn:component or normalize-space(urn:text)]
            [if (normalize-space(urn:title[1])) then not($page//text()/normalize-space(.) = normalize-space(urn:title[1])) else not(urn:code/@code = (1 to 21) ! string(.))]">
          <xsl:call-template name="forge-named-words">
            <xsl:with-param name="name" select="normalize-space(urn:title[1])"/>
          </xsl:call-template>
        </xsl:for-each>
      </xsl:when>
      <xsl:when test="ends-with($type, '.250') or ends-with($type, '.249')">
        <!-- The page has the restrictions of a driver (260) and of a weapon permit (261). Another one would be missing without
          a word, and the decision would read as one with fewer restrictions. It stands above the decision. -->
        <xsl:for-each select="$body/urn:component/urn:section[urn:code/@code = 'TTDEC']/urn:entry/urn:act/urn:precondition/urn:criterion
            [not(substring(urn:code/@codeSystem, 1, 27) = ('1.3.6.1.4.1.28284.6.2.1.260', '1.3.6.1.4.1.28284.6.2.1.261'))]
            [normalize-space(.) or urn:code/(@code | @displayName)]">
          <xsl:call-template name="forge-named-words">
            <xsl:with-param name="name" select="normalize-space(urn:code/@displayName)"/>
          </xsl:call-template>
        </xsl:for-each>
        <!--
          The page has the name of the decision alone, and nothing for one without a name. Whatever the section holds in its
          place counts, and so does a section that the page does not find: one inside another, or whose code is written otherwise.
        -->
        <xsl:variable name="sections" select="$body/urn:component/urn:section[urn:code/@code = 'TTDEC']"/>
        <xsl:variable name="astray" select="$body//urn:section[urn:code/@code/upper-case(forge:bare(.)) = 'TTDEC'] except $sections"/>
        <xsl:variable name="decisions" select="$sections/(urn:entry/(* except (urn:realmCode, urn:typeId, urn:templateId)), .[not(urn:entry/(* except (urn:realmCode, urn:typeId, urn:templateId)))]) | $astray"/>
        <xsl:choose>
          <!-- A certificate with its data (250) may stand without a decision; the decision (249) may not. -->
          <xsl:when test="not($sections) and ($astray or ends-with($type, '.249'))">
            <tr>
              <td class="title">
                <xsl:call-template name="forge-health-decision"><xsl:with-param name="decisions" select="$decisions"/></xsl:call-template>
              </td>
            </tr>
            <tr><td>&#160;</td></tr>
            <xsl:apply-templates select="$body" mode="healthcertificate"/>
          </xsl:when>
          <xsl:when test="$decisions[not(self::urn:act/urn:code/@displayName[forge:bare(.) != ''])]">
            <xsl:variable name="page"><xsl:apply-templates select="$body" mode="healthcertificate"/></xsl:variable>
            <xsl:apply-templates select="$page" mode="forge:decision"><xsl:with-param name="decisions" select="$decisions" tunnel="yes"/></xsl:apply-templates>
          </xsl:when>
          <xsl:otherwise><xsl:apply-templates select="$body" mode="healthcertificate"/></xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <xsl:when test="$type = $forge-from-text"><xsl:apply-templates select="$body" mode="willhealthcare_record_sharing"/></xsl:when>
      <xsl:when test="ends-with($type, '.270')"><xsl:apply-templates select="$body" mode="willhealthcare_epSOS"/></xsl:when>
      <xsl:when test="$type != '' and not(ends-with($type, '.298'))"><xsl:apply-templates select="$body" mode="willhealthcare"/></xsl:when>
      <xsl:otherwise><xsl:call-template name="forge-words"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- The decision of a health certificate in the place where the page has it. -->
  <xsl:mode name="forge:decision" on-no-match="shallow-copy"/>
  <xsl:template match="td[@class = 'title'][starts-with(normalize-space(.), 'Otsus :')]" mode="forge:decision">
    <xsl:param name="decisions" as="element()*" tunnel="yes"/>
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <xsl:call-template name="forge-health-decision"><xsl:with-param name="decisions" select="$decisions"/></xsl:call-template>
    </xsl:copy>
  </xsl:template>

  <!--
    Its name, as published. Else its code with the words: the published samples give the codes 2 and 3 the same name, so a
    number does not tell a reader anything certain. Else the words where the document has something in its place: a text, a
    translation, a statement below it, or no act at all, or where its section has a text, which may state the decision. Else the
    sign for "not recorded".
  -->
  <xsl:template name="forge-health-decision">
    <xsl:param name="decisions" as="element()*"/>
    <xsl:text>Otsus : </xsl:text>
    <xsl:if test="empty($decisions)"><xsl:call-template name="forge-not-recorded"/></xsl:if>
    <xsl:for-each select="$decisions">
      <xsl:variable name="code" select="self::urn:act/urn:code"/>
      <xsl:variable name="names" select="$code/@displayName[forge:bare(.) != '']"/>
      <xsl:variable name="numbers" select="$code/@code[forge:bare(.) != '']"/>
      <xsl:if test="position() gt 1"><xsl:text>; </xsl:text></xsl:if>
      <xsl:choose>
        <xsl:when test="$names"><xsl:value-of select="$names"/></xsl:when>
        <xsl:when test="$numbers"><xsl:value-of select="$numbers"/><xsl:text> </xsl:text><xsl:call-template name="forge-words"/></xsl:when>
        <xsl:when test="(self::urn:act and not($code/(urn:translation, urn:qualifier) or $code[forge:bare(.) != '']
                or urn:text[forge:bare(.) != ''] or urn:value or urn:component or urn:entryRelationship or urn:reference)
              or self::urn:section[urn:code/@code = 'TTDEC'][parent::urn:component/parent::urn:structuredBody])
            and not(ancestor-or-self::urn:section[1]/urn:text[forge:bare(.) != '' or .//urn:renderMultiMedia])">
          <xsl:call-template name="forge-not-recorded"/>
        </xsl:when>
        <xsl:otherwise><xsl:call-template name="forge-words"/></xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>

  <!-- A text without what nobody can see: a no-break space and a zero-width one are left by normalize-space. -->
  <xsl:function name="forge:bare" as="xs:string">
    <xsl:param name="text" as="item()?"/>
    <xsl:sequence select="replace(string($text), '[\s\p{Z}\p{C}]', '')"/>
  </xsl:function>

  <!-- Whether the answer to a yes/no question cannot be told: it needs one value of the type BL that is true, false or unknown. -->
  <xsl:function name="forge:unclear" as="xs:boolean">
    <xsl:param name="question" as="element()?"/>
    <xsl:variable name="answers" select="$question/urn:value[tokenize(@xsi:type, ':')[last()] = 'BL']"/>
    <xsl:sequence select="exists($question/urn:value) and (count($answers) != 1
        or exists($answers[not(@nullFlavor) and not(@value = ('true', 'false')) or @nullFlavor and @value]))"/>
  </xsl:function>

  <!-- A yes/no question: called for each value, of which the free text beside the answer is one. -->
  <xsl:template name="radiobutton">
    <xsl:text> </xsl:text>
    <xsl:choose>
      <xsl:when test="forge:unclear(..)">
        <xsl:if test="not(preceding-sibling::urn:value)"><xsl:call-template name="forge-words"/></xsl:if>
      </xsl:when>
      <xsl:when test="@value = 'true'">
        <input type="radio" checked="Y" disabled="disabled"/>
        <xsl:text>&#160;</xsl:text>
        <xsl:call-template name="jah"/>
        <xsl:text> </xsl:text>
        <input type="radio" disabled="disabled"/>
        <xsl:text>&#160;</xsl:text>
        <xsl:call-template name="ei"/>
      </xsl:when>
      <xsl:when test="@value = 'false'">
        <input type="radio" disabled="disabled"/>
        <xsl:text>&#160;</xsl:text>
        <xsl:call-template name="jah"/>
        <xsl:text> </xsl:text>
        <input type="radio" checked="Y" disabled="disabled"/>
        <xsl:text>&#160;</xsl:text>
        <xsl:call-template name="ei"/>
      </xsl:when>
      <xsl:when test="@nullFlavor and tokenize(@xsi:type, ':')[last()] = 'BL'">
        <xsl:call-template name="forge-not-recorded"/>
      </xsl:when>
    </xsl:choose>
    <!-- Question 16 has no place for a free text, and question 17 has one for the second value alone. -->
    <xsl:variable name="section" select="ancestor::urn:section[1]/urn:code/@code"/>
    <xsl:if test="normalize-space(.) and ($section = '16' or $section = '17' and count(preceding-sibling::urn:value) != 1)">
      <xsl:text> </xsl:text>
      <xsl:value-of select="."/>
    </xsl:if>
  </xsl:template>

  <!-- The free texts of an answer, a line each. -->
  <xsl:template name="forge-texts">
    <xsl:for-each select="urn:observation/urn:value[normalize-space(.)]">
      <xsl:if test="position() gt 1"><br/></xsl:if>
      <xsl:value-of select="."/>
    </xsl:for-each>
  </xsl:template>

  <!-- A question with its boxes and its free text, as published but for the lines of the latter. -->
  <xsl:template name="radio">
    <tr>
      <td colspan="3">&#160;</td>
    </tr>
    <tr>
      <td valign="top" width="40%">
        <xsl:value-of select="urn:observation/urn:code/@displayName"/>
        <xsl:for-each select="urn:observation/urn:entryRelationship/urn:encounter">
          <xsl:call-template name="TDencounters"/>
        </xsl:for-each>
        <xsl:for-each select="urn:observation/urn:entryRelationship/urn:procedure">
          <xsl:call-template name="TDprocedures"/>
        </xsl:for-each>
        <xsl:for-each select="urn:observation/urn:entryRelationship/urn:substanceAdministration">
          <xsl:call-template name="TDprescriptions"/>
        </xsl:for-each>
      </td>
      <td valign="top" width="10%">
        <xsl:for-each select="urn:observation/urn:value">
          <xsl:call-template name="radiobutton"/>
        </xsl:for-each>
        <xsl:if test="not(urn:observation/urn:value)">
          <xsl:call-template name="emptyRadiobutton"/>
        </xsl:if>
      </td>
      <td class="rowValue" valign="top" width="50%">
        <xsl:call-template name="forge-texts"/>
      </td>
    </tr>
  </xsl:template>

  <!--
    A question below another, with a value of any kind. The page writes a text 5 and a number 10 as 510. The unit is left out
    as published: the question names it, and the published document has "d" at the number of cigarettes a day.
  -->
  <xsl:template name="subdata">
    <tr>
      <td valign="top" width="40%">
        <xsl:text>&#160;&#160;&#160; </xsl:text>
        <xsl:value-of select="urn:code/@displayName"/>
      </td>
      <td colspan="2" valign="top" width="60%">
        <xsl:for-each select="urn:value">
          <xsl:if test="position() gt 1"><br/></xsl:if>
          <xsl:choose>
            <xsl:when test="@nullFlavor and not(normalize-space(.) or @value or @displayName)"><xsl:call-template name="forge-not-recorded"/></xsl:when>
            <xsl:otherwise><xsl:value-of select="(string(.), @value, @displayName)[normalize-space(.)]" separator=" "/></xsl:otherwise>
          </xsl:choose>
        </xsl:for-each>
        <xsl:if test="urn:code/@code='1.1.1'">
          <span class="infovalue">
            <xsl:choose>
              <xsl:when test="//urn:languageCode/@code='RUS'">
                <xsl:text> (1 единица =  40 мл  40% алкоголя или 120 мл 12% вина или 250 мл 5,2% пива)</xsl:text>
              </xsl:when>
              <xsl:when test="//urn:languageCode/@code='ENG'">
                <xsl:text>(1 unit = 40 ml of spirits (40% alcohol by volume) or 120 ml of wine (12% alcohol) or 250 ml of beer (5,2% alcohol))</xsl:text>
              </xsl:when>
              <xsl:otherwise>
                <xsl:text> (1 ühik = 40 ml 40% kanget alkoholi või 120 ml 12% veini või 250 ml 5,2% õlut)</xsl:text>
              </xsl:otherwise>
            </xsl:choose>
          </span>
        </xsl:if>
      </td>
    </tr>
  </xsl:template>

  <!-- A yes/no question without any value. -->
  <xsl:template name="emptyRadiobutton">
    <xsl:text> </xsl:text>
    <input type="radio" disabled="disabled"/>
    <xsl:text>&#160;</xsl:text>
    <xsl:call-template name="jah"/>
    <xsl:text> </xsl:text>
    <input type="radio" disabled="disabled"/>
    <xsl:text>&#160;</xsl:text>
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
            <xsl:when test="forge:unclear(.)"><xsl:call-template name="forge-words"/></xsl:when>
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
          <xsl:value-of select="if (urn:code/@code = ('19.2', '20.2') and not(urn:value/@value = ('true', 'false'))) then ' ' else '&#160;'"/>
        </xsl:for-each>
        <xsl:value-of select="urn:observation/urn:code/@displayName"/>
      </td>
      <td class="rowValue" valign="baseline">
        <xsl:call-template name="forge-texts"/>
      </td>
    </tr>
  </xsl:template>

  <!--
    A declaration of will without any decision: no act has a negationInd, of whatever value. The published page then
    shows nothing of it, or its text alone, which may read as a consent. The product owner decided on 2026-12-22 that
    the page says "Otsus: [ei ole märgitud]" under the heading and shows the text of the document below. A declaration
    with its decision is left to the template after this one.
  -->
  <xsl:template match="urn:structuredBody[not(urn:component/urn:section/urn:entry//urn:act[@negationInd])]"
      mode="willhealthcare willhealthcare_epSOS willhealthcare_record_sharing" priority="2">
    <xsl:call-template name="forge-will">
      <xsl:with-param name="undecided" select="true()"/>
    </xsl:call-template>
  </xsl:template>

  <!--
    A declaration that refuses the sharing of data, where the page draws the text alone and never says so: the words stand
    in place of the decision and of its text, which may read as a consent (product owner, 2026-12-22, until the national
    health IT centre has answered). Any negationInd but "false" counts, also 1 and TRUE.
  -->
  <xsl:template match="urn:structuredBody[.//@negationInd != 'false']" mode="willhealthcare_record_sharing" priority="4">
    <xsl:call-template name="forge-refused"/>
  </xsl:template>
  <xsl:template name="forge-refused">
    <tr>
      <td class="rowValue">
        <xsl:for-each select="urn:component/urn:section">
          <table>
            <tr><td><span class="title"><xsl:value-of select="urn:title"/></span></td></tr>
            <tr><td><xsl:call-template name="forge-words"/></td></tr>
          </table>
        </xsl:for-each>
      </td>
    </tr>
  </xsl:template>

  <!--
    A declaration of will of whose decisions some are missing, stand where the page does not look, or are written in another
    way than true or false: the words in place of each of these, with its country and dates, and the whole text below.
  -->
  <xsl:template match="urn:structuredBody[urn:component/urn:section/urn:entry//urn:act[@negationInd]
        and (not(urn:component/urn:section/urn:entry/urn:act) or urn:component/urn:section/urn:entry/urn:act[not(@negationInd = ('true', 'false'))])]"
      mode="willhealthcare_epSOS willhealthcare_record_sharing" priority="3">
    <xsl:call-template name="forge-will">
      <xsl:with-param name="unclear" select="true()"/>
    </xsl:call-template>
  </xsl:template>

  <!--
    Whether a section has a decision that the page does not read: below or beside the act of an entry.
  -->
  <xsl:function name="forge:astray" as="xs:boolean">
    <xsl:param name="section" as="element()"/>
    <xsl:sequence select="exists($section/urn:entry//@negationInd except $section/urn:entry/urn:act/@negationInd)"/>
  </xsl:function>

  <!-- Then the words stand above the text, and so in a second section without a decision of its own. -->
  <xsl:template match="urn:structuredBody[urn:component/urn:section/forge:astray(.) = true()
        or urn:component/urn:section/urn:entry//@negationInd and urn:component/urn:section[not(urn:entry//@negationInd)]]"
      mode="willhealthcare_epSOS" priority="5">
    <xsl:call-template name="forge-will">
      <xsl:with-param name="unclear" select="true()"/>
    </xsl:call-template>
  </xsl:template>

  <!--
    The same for an entry of a cross-border declaration up to 6.1 that holds no act of the consent to release data
    (64292-6). The published page takes it for a consent, also when its act is a refusal.
  -->
  <xsl:template match="urn:structuredBody[urn:component/urn:section/urn:entry//urn:act[@negationInd]
        and urn:component/urn:section/urn:entry[not(urn:act/urn:code/@code = '64292-6')]]"
      mode="willhealthcare_epSOS" priority="4">
    <xsl:call-template name="forge-will">
      <xsl:with-param name="unclear" select="true()"/>
    </xsl:call-template>
  </xsl:template>

  <!--
    Whether the decision of an entry cannot be told from its act: there is none or more than one, it is said to be unknown
    (nullFlavor), its status is not one that counts (fs:decided), it is only planned or asked for (moodCode),
    the entry itself is denied, or nobody can read until when it holds. The published page shows such a consent as a valid one.
  -->
  <xsl:function name="forge:doubtful" as="xs:boolean">
    <xsl:param name="entry" as="element()"/>
    <xsl:sequence select="count($entry/urn:act) != 1 or count($entry//urn:act) != 1 or $entry/urn:act/forge:void(.) = true() or forge:denied-entry($entry)"/>
  </xsl:function>
  <xsl:function name="forge:denied-entry" as="xs:boolean">
    <xsl:param name="entry" as="element()?"/>
    <xsl:sequence select="exists($entry/@negationInd[not(normalize-space(.) = ('false', '0'))])"/>
  </xsl:function>
  <xsl:function name="forge:void" as="xs:boolean">
    <xsl:param name="act" as="element()"/>
    <xsl:sequence select="exists($act[@nullFlavor or not(fs:decided(.))
            or @moodCode[upper-case(normalize-space(.)) != 'EVN'] or forge:unread-end(.)])"/>
  </xsl:function>

  <!--
    A declaration with a decision and such an entry, or with a section inside a section, of which the page shows nothing: the
    words for each, and the whole text of the others. So "Otsus: nõusolek" never stands over a decision that says something
    else. Where a refusal has the words alone, that rule comes first.
  -->
  <xsl:template match="urn:structuredBody[.//urn:act[@negationInd]]
        [urn:component/urn:section[urn:component/urn:section or urn:entry/forge:doubtful(.) = true()]]"
      mode="willhealthcare_epSOS" priority="6">
    <xsl:call-template name="forge-will">
      <xsl:with-param name="unclear" select="true()"/>
    </xsl:call-template>
  </xsl:template>
  <xsl:template match="urn:structuredBody[.//urn:act[@negationInd]]
        [urn:component/urn:section[urn:component/urn:section or urn:entry/forge:doubtful(.) = true()]]"
      mode="willhealthcare_record_sharing" priority="3.5">
    <xsl:call-template name="forge-will">
      <xsl:with-param name="unclear" select="true()"/>
    </xsl:call-template>
  </xsl:template>

  <!--
    A declaration of will with its decision. Each version of the published page leaves out other parts of the text: a
    paragraph, a footnote, a word in bold, whatever stands beside the list. The product owner decided on 2026-12-22 that
    the full text is shown then. The published page is drawn to see whether it is complete (forge:holds). If nothing is
    missing, the page stays.
  -->
  <xsl:template match="urn:structuredBody" mode="willhealthcare_record_sharing" priority="1">
    <xsl:variable name="published">
      <xsl:next-match/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="some $text in urn:component/urn:section/urn:text satisfies $text//urn:content/forge:deleted(.) = true() or not(forge:holds(forge:said($published), $text))">
        <xsl:call-template name="forge-will"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates select="$published" mode="forge:decided">
          <xsl:with-param name="heading" select="$published/tr/td/table/tr[1]" tunnel="yes"/>
          <xsl:with-param name="ending" select="urn:component/urn:section/urn:entry/urn:act" tunnel="yes"/>
        </xsl:apply-templates>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!--
    A declaration on organs, the body or blood (265 to 267), with the recorded decision under the heading: the text of a
    refusal can read as a consent, and the page says nothing of the decision (product owner, 2026-12-22). Several decisions
    have a line each, in the order of the document. The published page stays when it has one clear decision and the whole
    text; it repeats the text for each act, so with several the text stands once below the lines. A negationInd of any value
    and on any statement counts as something recorded, so that a refusal written in an unusual place is not "not recorded".
  -->
  <xsl:template match="urn:structuredBody[.//@negationInd or urn:component/urn:section/urn:entry/urn:act/forge:void(.) = true()]"
      mode="willhealthcare" priority="7">
    <xsl:variable name="published">
      <xsl:next-match/>
    </xsl:variable>
    <xsl:variable name="lines" select="forge:lines(.)"/>
    <xsl:choose>
      <xsl:when test="count($lines) = 1 and $lines/forge:clear(.) = true()
          and (every $text in urn:component/urn:section/urn:text satisfies not($text//urn:content/forge:deleted(.) = true()) and forge:holds(forge:said($published), $text))">
        <xsl:apply-templates select="$published" mode="forge:decided">
          <xsl:with-param name="heading" select="$published/tr/td/table/tr[1]" tunnel="yes"/>
          <xsl:with-param name="lines" select="$lines" tunnel="yes"/>
        </xsl:apply-templates>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="forge-will">
          <xsl:with-param name="lines" select="$lines"/>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!--
    What has a line of its own: each act of an entry; or the entry, when it has none, when its acts contradict each other or
    one of them is in doubt, or when another decision stands deeper in it; a section without an entry; and each section
    inside a section.
  -->
  <xsl:function name="forge:lines" as="element()*">
    <xsl:param name="body" as="element()"/>
    <xsl:for-each select="$body/urn:component/urn:section">
      <xsl:sequence select=".[not(urn:entry)]"/>
      <xsl:for-each select="urn:entry">
        <xsl:sequence select="if (count(urn:act) = 1 and count(.//urn:act) = 1 and empty(.//@negationInd except urn:act/@negationInd)
              or count(urn:act) gt 1 and count(.//@negationInd) = count(urn:act) and count(distinct-values(urn:act/@negationInd)) = 1
                and count(.//urn:act) = count(urn:act) and not(urn:act/forge:void(.) = true()))
            then urn:act else ."/>
      </xsl:for-each>
      <xsl:sequence select="urn:component//urn:section"/>
    </xsl:for-each>
  </xsl:function>

  <!-- What a decision is about, as the document names it. -->
  <xsl:function name="forge:matter" as="xs:string">
    <xsl:param name="line" as="element()"/>
    <xsl:sequence select="normalize-space(string-join(distinct-values($line[not(self::urn:section)]/descendant-or-self::urn:act/urn:code/@displayName), ', '))"/>
  </xsl:function>

  <!-- A name as a reader sees it: capitals, kinds of space and marks that do not show make no other name. -->
  <xsl:function name="forge:same" as="xs:string">
    <xsl:param name="name" as="xs:string"/>
    <xsl:sequence select="lower-case(normalize-space(replace(normalize-unicode($name, 'NFKC'), '\p{Cf}', '')))"/>
  </xsl:function>

  <!-- Whether a line can say its decision. Of a consent and a refusal under one name, or
       of which one has no name, nobody can say which holds for what. That goes for a decision anywhere in the document, also
       one that has no line of its own, and for a refusal in doubt or written in another way (1, TRUE); not for a consent in doubt. -->
  <xsl:function name="forge:clear" as="xs:boolean">
    <xsl:param name="line" as="element()"/>
    <xsl:sequence select="exists($line/self::urn:act[@negationInd = ('true', 'false')][not(forge:void(.))])
        and (every $other in $line/ancestor::urn:structuredBody//(urn:act | urn:entry/*)
              [if ($line/@negationInd = 'false') then forge:may-refuse(.) and not(forge:gone(.)) else @negationInd = 'false' and not(forge:void(.))]
              /forge:same(string(urn:code[1]/@displayName))
            satisfies not($other = '' or forge:same(forge:matter($line)) = ($other, '')))"/>
  </xsl:function>

  <!-- Whether a consent of a cross-border declaration, or of one for the Ministry of Defence, and a refusal in another entry are for one country or institution, or one of them names
       none. Nobody can say which holds, as for one name in forge:clear. A consent in an entry that is denied is a refusal here.
       A refusal that is itself in doubt may still hold; one that is withdrawn or replaced does not (product owner, 2026-12-24). -->
  <xsl:function name="forge:contradicted" as="xs:boolean">
    <xsl:param name="act" as="element()"/>
    <xsl:sequence select="$act/@negationInd = 'false' and (some $other in
        $act/ancestor::urn:structuredBody//(urn:act | urn:entry/*)[forge:refuses(.)]
        satisfies forge:one-place(forge:places($act), forge:places($other))
            and not(ends-with(forge:type($act), '.270') and fc:apart(forge:places($act)/parent::urn:code, forge:places($other)/parent::urn:code, forge:all-countries($act))) or ends-with(forge:type($act), '.270')
          and (fc:names-none(($other[.//urn:participant], $other/ancestor::urn:entry[1])[1]//urn:participantRole) or fc:may-be-refused(forge:places($act)/parent::urn:code, forge:places($other)/parent::urn:code,
            $act/ancestor::urn:structuredBody//urn:act[@negationInd = 'false'][not(forge:void(.) or forge:denied-entry(ancestor::urn:entry[1]))]/forge:places(.)/parent::urn:code,
            forge:all-countries($act))))"/>
  </xsl:function>
  <!-- A refusal, or an act that may be one, that nobody withdrew. -->
  <xsl:function name="forge:refuses" as="xs:boolean">
    <xsl:param name="act" as="element()"/>
    <xsl:sequence select="(forge:may-refuse($act) or forge:denied-entry($act/ancestor::urn:entry[1])) and not(forge:gone($act))"/>
  </xsl:function>
  <xsl:function name="forge:all-countries" as="element()*">
    <xsl:param name="node" as="element()"/>
    <xsl:sequence select="$node/ancestor-or-self::urn:structuredBody//urn:participantRole/urn:code"/>
  </xsl:function>

  <!--
    The country of an entry or an act of a cross-border declaration that neither the list nor the document knows (fc:unknown), or
    nothing. With its dates when it has the words: a reader then sees all that the document says of it (product owner, 2026-12-26). So
    has a consent for a known country beside a refusal for an unknown one, without the message that its code is missing.
  -->
  <xsl:function name="forge:unknown-country" as="xs:string?">
    <xsl:param name="node" as="element()"/>
    <xsl:param name="dates" as="xs:boolean"/>
    <xsl:variable name="codes" select="$node[self::urn:entry or self::urn:act][ends-with(forge:type(.), '.270')]//urn:participant/urn:participantRole/urn:code"/>
    <xsl:variable name="act" select="$node/descendant-or-self::urn:act[1]"/>
    <xsl:variable name="moments" as="xs:string*" select="if (not($dates)) then () else (
        $act/urn:effectiveTime/urn:low[1]/@value[matches(., '^\d{8}')] ! (fs:word('algus', $node) || ' ' || forge:date(.)),
        $act[forge:end(.) != ''][not(forge:unread-end(.))] ! (fs:word('lõpp', $node) || ' ' || forge:date(forge:end(.))))"/>
    <xsl:variable name="all" select="forge:all-countries($node)"/>
    <xsl:variable name="unknown" select="exists(if ($act/forge:refuses(.) = true()) then fc:unsaid($codes, $all) else fc:unknown($codes, $all))"/>
    <xsl:if test="$unknown or $dates and exists($codes/fc:signs(.)) and $act/@negationInd = 'false' and not(forge:void($act) or forge:denied-entry($act/ancestor::urn:entry[1]))
        and exists(fc:unsaid($node/ancestor::urn:structuredBody//(urn:act | urn:entry/*)[forge:refuses(.)]/forge:places(.)/parent::urn:code, $all))">
      <xsl:sequence select="'Riik: ' || string-join(($codes[exists(fc:signs(.))] ! fc:place(.), $moments), ', ') || (if ($unknown) then ' [' || fs:word('Kood puudub', $node) || ']' else '')"/>
    </xsl:if>
  </xsl:function>

  <!--
    A consent that stands for such a country, with nothing against it: the page as it is, and a line under its title. Where a
    refusal has the words alone (7.0 to 9.0), nothing of a consent is on the page.
  -->
  <xsl:function name="forge:unknown-consents" as="xs:string*">
    <xsl:param name="body" as="element()"/>
    <xsl:if test="ends-with(forge:type($body), '.270') and not(forge:type($body) = $forge-from-text and $body//@negationInd != 'false')">
      <xsl:sequence select="$body/urn:component/urn:section/urn:entry[not(forge:doubtful(.))]/urn:act[@negationInd = 'false'][not(forge:contradicted(.))]/forge:unknown-country(., false())"/>
    </xsl:if>
  </xsl:function>
  <xsl:template match="urn:structuredBody[exists(forge:unknown-consents(.))]" mode="willhealthcare_epSOS willhealthcare_record_sharing" priority="20">
    <xsl:variable name="page"><xsl:next-match/></xsl:variable>
    <xsl:apply-templates select="$page" mode="forge:decided">
      <xsl:with-param name="heading" select="($page/tr/td/table/tr[1])[1]" tunnel="yes"/>
      <xsl:with-param name="unknown" select="forge:unknown-consents(.)" tunnel="yes"/>
    </xsl:apply-templates>
  </xsl:template>
  <!-- One that has its code alone and one that has its name alone may be the same: the page has no list to tell, but for countries (fc:apart). -->
  <xsl:function name="forge:one-place" as="xs:boolean">
    <xsl:param name="one" as="attribute()*"/>
    <xsl:param name="other" as="attribute()*"/>
    <xsl:sequence select="empty($one) or empty($other) or $one/forge:same(.) = $other/forge:same(.)
        or empty(($one[name() != 'displayName'], $other[name() = 'displayName'])) or empty(($one[name() = 'displayName'], $other[name() != 'displayName']))"/>
  </xsl:function>
  <xsl:function name="forge:places" as="attribute()*">
    <xsl:param name="act" as="element()"/>
    <!-- An act within another is for the country of its entry, unless it names one. -->
    <xsl:sequence select="($act[.//urn:participant], $act/ancestor::urn:entry[1])[1]//urn:participant/urn:participantRole/(urn:code/(@code, @displayName), urn:id[ends-with(forge:type(.), '.298')]/@extension)[forge:same(.) != '']"/>
  </xsl:function>

  <xsl:template name="forge-lines">
    <xsl:param name="lines" as="element()*"/>
    <xsl:param name="all" as="element()*"/>
    <xsl:for-each select="$lines">
      <tr>
        <td>
          <xsl:value-of select="(forge:matter(.)[forge:same(.) != ''][count($all) gt 1], 'Otsus')[1] || ': '"/>
          <xsl:choose>
            <xsl:when test="forge:clear(.)"><xsl:value-of select="forge:decision(.) || forge:until(.)"/></xsl:when>
            <xsl:otherwise><xsl:call-template name="forge-words"/></xsl:otherwise>
          </xsl:choose>
        </td>
      </tr>
    </xsl:for-each>
  </xsl:template>

  <!--
    When the decision of an act ends, or ''. The published declaration on blood has the end at the document, not at the act:
    the time of a document is there the day it was written (low) and the day on which the decision ends (high), as the
    comments of that sample say, and the head of the page has it as "Kehtiv kuni". The act's own end goes before it. The page
    says so of the declarations on organs, the body and blood alone (code 18); of a cross-border one it does not show the
    end of the document, which may mean something else there, so it is not read.
  -->
  <xsl:function name="forge:high" as="element()?">
    <xsl:param name="act" as="element()"/>
    <xsl:sequence select="($act/urn:effectiveTime/urn:high[@value or not(@nullFlavor = ('NA', 'NI', 'PINF'))], root($act)/urn:ClinicalDocument[starts-with(urn:code/@code, '18')]/urn:effectiveTime/urn:high)[1]"/>
  </xsl:function>
  <xsl:function name="forge:end" as="xs:string">
    <xsl:param name="act" as="element()"/>
    <xsl:sequence select="string(forge:high($act)/@value)"/>
  </xsl:function>

  <!-- Whether an end is there that nobody can read: one said to be unknown, an empty one, or no date of the calendar. NA, NI
       and PINF say that the act has none, so that of the document counts where it is read. -->
  <xsl:function name="forge:unread-end" as="xs:boolean">
    <xsl:param name="act" as="element()"/>
    <xsl:variable name="end" select="forge:end($act)"/>
    <xsl:sequence select="if ($end = '') then exists(forge:high($act)[@value or not(@nullFlavor = ('NA', 'NI', 'PINF'))])
        else not(matches($end, '^\d{8}(\d\d){0,3}(\.\d+)?([+\-]\d{4})?$')
          and replace($end, '^(\d{4})(\d\d)(\d\d).*$', '$1-$2-$3') castable as xs:date
          and replace(replace($end, '\D.*$', '') || '0000', '^\d{8}(\d\d)(\d\d).*$', '$1:$2:00') castable as xs:time)"/>
  </xsl:function>

  <!--
    Until when a decision holds, or held, to stand beside it: "nõusolek" alone reads as one that holds. The words are
    proposed. The page may be read on any day, so only a decision that had ended before the day of the document itself is
    said to have held.
  -->
  <xsl:function name="forge:until" as="xs:string">
    <xsl:param name="act" as="element()"/>
    <xsl:variable name="end" select="forge:end($act)"/>
    <xsl:variable name="date" select="forge:date($end)"/>
    <xsl:sequence select="if ($end = '') then ''
        else concat(' (', lower-case(forge:until-label($act)), ' ', $date, ')')"/>
  </xsl:function>
  <xsl:function name="forge:date" as="xs:string">
    <xsl:param name="value" as="xs:string"/>
    <xsl:variable name="date">
      <xsl:call-template name="dateFormat">
        <xsl:with-param name="date" select="$value"/>
        <xsl:with-param name="format" select="'time'"/>
      </xsl:call-template>
    </xsl:variable>
    <xsl:sequence select="string($date)"/>
  </xsl:function>
  <xsl:function name="forge:until-label" as="xs:string">
    <xsl:param name="act" as="element()"/>
    <xsl:variable name="written" select="substring(string((root($act)/urn:ClinicalDocument/urn:effectiveTime/(@value, urn:low/@value))[1]), 1, 8)"/>
    <xsl:sequence select="forge:in-language($act, if (substring(forge:end($act), 1, 8) lt $written) then ('Kehtis kuni', 'Срок действия истёк', 'Was valid until')
        else ('Kehtiv kuni', 'Срок действия до', 'Valid until'))"/>
  </xsl:function>

  <!-- The words of a decision, in the language of the document: in all published declarations false is the consent and true
       the refusal. -->
  <xsl:function name="forge:decision" as="xs:string">
    <xsl:param name="act" as="element()"/>
    <xsl:sequence select="forge:in-language($act, if ($act/@negationInd = 'false') then ('nõusolek', 'согласие', 'consent') else ('keeldumine', 'отказ', 'refusal'))"/>
  </xsl:function>
  <xsl:function name="forge:in-language" as="xs:string">
    <xsl:param name="node" as="node()"/>
    <!-- Estonian, Russian and English. -->
    <xsl:param name="words" as="xs:string+"/>
    <xsl:variable name="language" select="upper-case(normalize-space((root($node)/urn:ClinicalDocument/urn:languageCode/@code)[1]))"/>
    <xsl:sequence select="$words[if ($language = 'RUS') then 2 else if ($language = 'ENG') then 3 else 1]"/>
  </xsl:function>

  <!--
    The page of a cross-border declaration up to 6.1 shows the paragraphs of the text, and countries and dates from the
    entries in place of its tables. The full text is shown when it has anything else, or a table that is not on the page
    as it stands; the page draws each country in a table with the same words. Words found elsewhere on the page do not count.

    The recorded decision stands under the title here too, when it is the same for every country: a refusal whose whole text
    the page shows keeps that text, which may read as a consent.
  -->
  <xsl:template match="urn:structuredBody" mode="willhealthcare_epSOS" priority="1">
    <xsl:variable name="published">
      <xsl:next-match/>
    </xsl:variable>
    <xsl:variable name="tables" select="$published//table[not(.//table)]/replace(forge:said(.), $forge-spaces, '')"/>
    <xsl:variable name="text" select="urn:component/urn:section/urn:text"/>
    <!-- One value when the acts agree; anything else has the words elsewhere, or no line. -->
    <xsl:variable name="decision" as="xs:string*" select="distinct-values(urn:component/urn:section/urn:entry/string(urn:act[urn:code/@code = '64292-6'][1]/@negationInd))[. = ('true', 'false')]
        [not(current()/urn:component/urn:section/urn:entry[not(urn:act[urn:code/@code = '64292-6']/@negationInd = ('true', 'false'))])]"/>
    <xsl:choose>
      <xsl:when test="count($decision) gt 1 or $text//text()[normalize-space()][not(forge:between(.))] except $text/(urn:paragraph/urn:content/text() | urn:table//text() | urn:list/urn:item/urn:table//text())
          or (some $table in $text//urn:table/replace(forge:said(.), $forge-spaces, '') satisfies not($table = $tables))">
        <xsl:call-template name="forge-will">
          <xsl:with-param name="entries" select="true()"/>
          <xsl:with-param name="decided" select="count($decision) = 1"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:when test="count($decision) = 1">
        <xsl:apply-templates select="$published" mode="forge:decided">
          <xsl:with-param name="heading" select="$published/tr/td/table/tr[1]" tunnel="yes"/>
          <xsl:with-param name="acts" select="urn:component/urn:section/urn:entry/urn:act" tunnel="yes"/>
        </xsl:apply-templates>
      </xsl:when>
      <xsl:otherwise>
        <xsl:next-match/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="node()" mode="forge:decided">
    <xsl:param name="heading" as="element()*" tunnel="yes"/>
    <xsl:param name="acts" as="element()*" tunnel="yes"/>
    <xsl:param name="lines" as="element()*" tunnel="yes"/>
    <xsl:param name="ending" as="element()*" tunnel="yes"/>
    <xsl:param name="unknown" as="xs:string*" tunnel="yes"/>
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <xsl:apply-templates mode="#current"/>
    </xsl:copy>
    <xsl:for-each select="$unknown[exists(current() intersect $heading)]"><tr><td><xsl:value-of select="."/></td></tr></xsl:for-each>
    <xsl:if test="exists(. intersect $heading) and exists($lines)">
      <xsl:call-template name="forge-lines">
        <xsl:with-param name="lines" select="$lines"/>
        <xsl:with-param name="all" select="$lines"/>
      </xsl:call-template>
    </xsl:if>
    <xsl:if test="exists(. intersect $heading)">
      <xsl:call-template name="forge-ends">
        <xsl:with-param name="acts" select="$ending"/>
      </xsl:call-template>
    </xsl:if>
    <xsl:if test="exists(. intersect $heading) and exists($acts)">
      <xsl:call-template name="forge-decision">
        <xsl:with-param name="acts" select="$acts"/>
      </xsl:call-template>
    </xsl:if>
  </xsl:template>
  <!--
    The end of the consents of a declaration that the page draws from its text alone, which has no line with the decision: a
    consent that has ended reads as one that holds. When not all have the same end each has a line, with its country; one
    without a country has the words, since nobody can say whose end it is.
  -->
  <xsl:template name="forge-ends">
    <xsl:param name="acts" as="element()*"/>
    <!-- Beside one in doubt each has a line in any case: one without a country would speak for both. -->
    <xsl:param name="each" as="xs:boolean" select="false()"/>
    <xsl:choose>
      <xsl:when test="$each or count(distinct-values($acts/forge:end(.))) gt 1">
        <xsl:for-each select="$acts">
          <tr>
            <td>
              <xsl:value-of select="if (ends-with(forge:type(.), '.270')) then 'Riik: ' else ''"/>
              <xsl:choose>
                <xsl:when test="normalize-space(forge:country(.))"><xsl:value-of select="forge:country(.) || forge:until(.)"/></xsl:when>
                <xsl:otherwise><xsl:call-template name="forge-words"/></xsl:otherwise>
              </xsl:choose>
            </td>
          </tr>
        </xsl:for-each>
      </xsl:when>
      <xsl:when test="$acts[1]/forge:end(.) != ''">
        <tr>
          <td>
            <xsl:value-of select="forge:until-label($acts[1]) || ': ' || forge:date(forge:end($acts[1]))"/>
          </td>
        </tr>
      </xsl:when>
    </xsl:choose>
  </xsl:template>

  <!--
    The decision of a cross-border declaration, with its end when all acts have the same. Else the page has the end of a
    consent beside its country. Each refusal has a line here, also one without an end, so that none that still holds is left out.
  -->
  <xsl:template name="forge-decision">
    <xsl:param name="acts" as="element()*"/>
    <xsl:variable name="agree" select="count(distinct-values($acts/forge:end(.))) = 1"/>
    <tr>
      <td>
        <xsl:text>Otsus: </xsl:text>
        <xsl:value-of select="forge:decision($acts[1]) || (if ($agree) then forge:until($acts[1]) else '')"/>
      </td>
    </tr>
    <xsl:for-each select="$acts[not($agree)][@negationInd = 'true']">
      <tr>
        <td>
          <xsl:text>Riik: </xsl:text>
          <xsl:choose>
            <xsl:when test="normalize-space(forge:country(.))"><xsl:value-of select="forge:country(.) || forge:until(.)"/></xsl:when>
            <!-- Nobody can say whose end it is, so it has none. -->
            <xsl:otherwise><xsl:call-template name="forge-words"/></xsl:otherwise>
          </xsl:choose>
        </td>
      </tr>
    </xsl:for-each>
  </xsl:template>

  <!-- The published templates of a free text drop these; in a declaration of will they are part of its text. -->
  <xsl:template match="(urn:title | urn:titleContent | urn:titleFootnote | urn:footnoteRef | urn:renderMultimedia[normalize-space()])[/urn:ClinicalDocument/urn:templateId/substring(@extension, 1, 27) = ('1.3.6.1.4.1.28284.6.1.1.265', '1.3.6.1.4.1.28284.6.1.1.266', '1.3.6.1.4.1.28284.6.1.1.267', '1.3.6.1.4.1.28284.6.1.1.270', '1.3.6.1.4.1.28284.6.1.1.298')]"
      mode="text" priority="1">
    <xsl:text> </xsl:text>
    <xsl:apply-templates select="node()" mode="text"/>
    <xsl:text> </xsl:text>
  </xsl:template>

  <!-- What the document marks as deleted, which would read as valid. It is no word of the text (forge:said, forge:drawn). -->
  <xsl:template match="urn:content[forge:deleted(.)][matches(forge:type(.), '\.(265|266|267|270|298)$')]" mode="text" priority="2">
    <xsl:text> </xsl:text>
    <xsl:call-template name="forge-words"/>
    <xsl:text> </xsl:text>
  </xsl:template>
  <xsl:function name="forge:deleted" as="xs:boolean">
    <xsl:param name="content" as="element()"/>
    <xsl:sequence select="lower-case(normalize-space($content/self::urn:content/@revised)) = 'delete'"/>
  </xsl:function>

  <!-- A superscript or subscript with markup in it, of which the published templates draw the text outside that markup alone. -->
  <xsl:template match="(urn:sub | urn:sup)[*][matches(forge:type(.), '\.(265|266|267|270|298)$')]" mode="text" priority="1">
    <span class="{if (self::urn:sub) then 'text_sub' else 'text_sup'}">
      <xsl:apply-templates select="node()" mode="text"/>
    </span>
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
    <xsl:sequence select="some $order in (forge:said($text), forge:drawn($text)) satisfies contains($words, replace($order, $forge-spaces, ''))"/>
  </xsl:function>

  <!-- The caption of a list twice, the foot of a table below its body, and the title of a link before it. -->
  <xsl:function name="forge:drawn" as="xs:string">
    <xsl:param name="node" as="node()"/>
    <xsl:sequence select="
        if ($node[self::comment() or self::processing-instruction()] or $node/self::urn:content/forge:deleted(.)) then ''
        else if ($node[self::text()]) then string($node[not(forge:between(.))])
        else string-join((
            $node/self::urn:list/urn:caption/forge:drawn(.),
            $node/self::urn:linkHtml/string(@title),
            $node/(node() except urn:tfoot)/forge:drawn(.),
            $node/urn:tfoot/forge:drawn(.)), '')"/>
  </xsl:function>

  <!--
    The heading and the whole text of a declaration of will.

    The published page of a cross-border declaration up to 6.1 tells a refusal from a consent by one thing: it has dates
    but no country. The countries listed here have no such form, so a country stands here for a consent alone, and an
    entry with another decision has the unprocessable words above the text, beside its country.

    When such a declaration refuses everything, the line with the decision stands directly above its text, which may read as
    a consent (product owner, 2026-12-23). From 7.0 on the text of a refusal is left out.
  -->
  <xsl:template name="forge-will">
    <xsl:param name="undecided" select="false()"/>
    <xsl:param name="unclear" select="false()"/>
    <xsl:param name="decided" select="false()"/>
    <xsl:param name="entries" select="$undecided or $unclear"/>
    <xsl:param name="lines" as="element()*"/>
    <!-- What the templates of a free text still leave out, such as an element within a superscript. -->
    <xsl:variable name="drawn">
      <xsl:apply-templates select="urn:component/urn:section/urn:text" mode="text"/>
    </xsl:variable>
    <xsl:variable name="cross-border" select="ends-with(forge:type(.), '.270') and not(forge:type(.) = $forge-from-text)"/>
    <xsl:variable name="whole" select="every $text in urn:component/urn:section/urn:text satisfies forge:holds(forge:said($drawn), $text)"/>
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
            <!-- What the words stand for: each decision that is not clear, else the section; and each section inside it. -->
            <xsl:variable name="marked" select="
                (if ($undecided or exists($lines)) then ()
                 else if ($cross-border) then (urn:entry[not($decided and .//@negationInd = 'true' and not(.//@negationInd != 'true') and not(forge:doubtful(.)))][not(urn:act[urn:code/@code = '64292-6']/@negationInd = 'false') or .//@negationInd != 'false' or forge:doubtful(.) or urn:act/forge:contradicted(.) = true()], .[not(urn:entry)][$unclear])
                 else if ($unclear) then (urn:entry/urn:act[not(@negationInd = ('true', 'false')) or forge:type(.) = $forge-from-text and not(forge:doubtful(..)) and forge:contradicted(.)], .[not(urn:entry/urn:act)],
                     .[urn:entry/urn:act]/urn:entry[not(urn:act[not(@negationInd = ('true', 'false'))])][forge:doubtful(.)])
                 else ()), urn:component//urn:section[empty($lines)]"/>
            <xsl:for-each select="$marked, .[empty($marked) and $unclear and forge:astray(.)]">
              <!-- An institution (298) has its name alone. -->
              <xsl:variable name="place" select="if (matches(forge:type(.), '\.(270|298)$')) then (forge:country(.)[normalize-space(.)], self::urn:entry/forge:country-codes(.), self::urn:act/forge:country-codes(.), '')[1] else ''"/>
              <tr>
                <td>
                  <xsl:variable name="unknown" select="forge:unknown-country(., true())"/>
                  <xsl:value-of select="if (exists($unknown)) then $unknown || ' ' else if (normalize-space($place)) then concat(if (ends-with(forge:type(.), '.270')) then 'Riik: ' else '', $place, ' ') else ''"/>
                  <xsl:call-template name="forge-words"/>
                </td>
              </tr>
            </xsl:for-each>
            <xsl:call-template name="forge-lines">
              <xsl:with-param name="lines" select="$lines[ancestor-or-self::urn:section intersect current()]"/>
              <xsl:with-param name="all" select="$lines"/>
            </xsl:call-template>
            <xsl:variable name="ends" select="forge:type(.) = $forge-from-text and not($undecided)"/>
            <xsl:if test="$ends">
              <xsl:call-template name="forge-ends">
                <xsl:with-param name="each" select="exists($marked)"/>
                <xsl:with-param name="acts" select="urn:entry[not(forge:doubtful(.))]/urn:act[@negationInd = 'false'][not(forge:contradicted(.))]"/>
              </xsl:call-template>
            </xsl:if>
            <xsl:if test="$decided">
              <xsl:call-template name="forge-decision">
                <xsl:with-param name="acts" select="../../urn:component/urn:section/urn:entry/urn:act"/>
              </xsl:call-template>
            </xsl:if>
            <!-- The text can still tell, with its country and its dates, a consent that has the words (product owner, 2026-12-24). -->
            <xsl:if test="$whole and (exists($marked) or $unclear and forge:astray(.) or exists($lines[ancestor-or-self::urn:section intersect current()][not(forge:clear(.) = true())])) and normalize-space(string-join(urn:text))">
              <tr><td><xsl:value-of select="fs:word('Tekst on esitatud nii, nagu see on dokumendis.', .)"/></td></tr>
            </xsl:if>
            <tr>
              <td>
                <xsl:choose>
                  <xsl:when test="$whole"><xsl:apply-templates select="urn:text" mode="text"/></xsl:when>
                  <xsl:otherwise><xsl:call-template name="forge-words"/></xsl:otherwise>
                </xsl:choose>
              </td>
            </tr>
            <!-- A cross-border declaration has its countries and dates in the entries as well. An entry is added unless
              the text has a table that says the same, so a reader sees both where they differ. -->
            <xsl:variable name="tables" select="urn:text//urn:table/replace(forge:said(.), $forge-spaces, '')"/>
            <xsl:for-each select="urn:entry[$undecided or not(forge:doubtful(.))]/urn:act[$entries and ($undecided or @negationInd = 'false' and not(.//@negationInd != 'false')) and ($undecided or not(forge:contradicted(.))) and (not($cross-border) or $undecided or urn:code/@code = '64292-6') and /urn:ClinicalDocument/urn:templateId/substring(@extension, 1, 27) = '1.3.6.1.4.1.28284.6.1.1.270']">
              <xsl:variable name="country" select="forge:country(.)"/>
              <xsl:variable name="document" select="/"/>
              <xsl:variable name="codes" select="forge:country-codes(.)"/>
              <xsl:variable name="from">
                <xsl:if test="urn:effectiveTime/urn:low/@value">
                  <xsl:call-template name="dateFormat">
                    <xsl:with-param name="date" select="urn:effectiveTime/urn:low/@value"/>
                    <xsl:with-param name="format" select="'time'"/>
                  </xsl:call-template>
                </xsl:if>
              </xsl:variable>
              <xsl:variable name="until">
                <!-- One that has its end above the text has none here. -->
                <xsl:if test="urn:effectiveTime/urn:high/@value and not($ends)">
                  <xsl:call-template name="dateFormat">
                    <xsl:with-param name="date" select="urn:effectiveTime/urn:high/@value"/>
                    <xsl:with-param name="format" select="'time'"/>
                  </xsl:call-template>
                </xsl:if>
              </xsl:variable>
              <xsl:variable name="same" select="replace(concat(if ($country or $cross-border) then concat('Riik:', $country) else '', if (string($from)) then concat('Kehtivuse algus:', $from) else '',
                  'Kehtiv kuni:', $until), $forge-spaces, '')"/>
              <xsl:if test="not(some $table in $tables satisfies (if (string($until)) then $table = $same else starts-with($table, $same)))">
                <xsl:for-each select="('Riik: '[$country or $cross-border], 'Kehtivuse algus: '[string($from)], 'Kehtiv kuni: '[string($until)])">
                  <tr>
                    <td>
                      <xsl:value-of select="."/>
                      <!-- A country without a name has its code, and one without either the words that say so. -->
                      <xsl:if test=". = 'Riik: ' and not(normalize-space($country)) and not($codes)"><xsl:call-template name="forge-not-recorded"><xsl:with-param name="of" select="$document"/></xsl:call-template></xsl:if>
                      <xsl:value-of select="if (. = 'Riik: ') then ($country[normalize-space(.)], $codes)[1] else if (. = 'Kehtiv kuni: ') then $until else $from"/>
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

  <!-- The country that an act, or an entry with one, is about. An institution (298) without a name has its registry number,
       which is all that the published samples give. -->
  <xsl:function name="forge:country" as="xs:string">
    <xsl:param name="node" as="element()"/>
    <xsl:sequence select="string-join(distinct-values($node[not(self::urn:section)]//urn:participant/urn:participantRole
        ! (urn:code/@displayName[normalize-space(.)], urn:id/@extension[ends-with(forge:type(.), '.298')][normalize-space(.)])[1]), ' ')"/>
  </xsl:function>

  <!-- The codes of the countries of a cross-border declaration, or nothing. -->
  <xsl:function name="forge:country-codes" as="xs:string?">
    <xsl:param name="node" as="element()"/>
    <xsl:sequence select="string-join(distinct-values($node[ends-with(forge:type(.), '.270')]//urn:participant/urn:participantRole/urn:code/@code ! normalize-space(.)), ' ')[. != '']"/>
  </xsl:function>

  <xsl:template name="forge-not-recorded">
    <xsl:param name="of" as="node()" select="/"/>
    <xsl:variable name="language" select="upper-case(normalize-space(($of/urn:ClinicalDocument/urn:languageCode/@code)[1]))"/>
    <xsl:value-of select="if ($language = 'RUS') then '[не указано]'
        else if ($language = 'ENG') then '[not recorded]'
        else '[ei ole märgitud]'"/>
  </xsl:template>

  <!--
    The sign that the renderer writes between two cells, or two rows, whose words a page could run together (HTML policy
    rule 33). It is no word of the text, and a template that takes the cells alone leaves it out.
  -->
  <xsl:function name="forge:between" as="xs:boolean">
    <xsl:param name="text" as="text()"/>
    <xsl:sequence select="matches($text, '^\s*\p{Co}\s*$') and local-name($text/..) = ('table', 'thead', 'tbody', 'tfoot', 'tr')"/>
  </xsl:function>
  <!-- The words of a text or of a page, without these signs. -->
  <xsl:function name="forge:said" as="xs:string">
    <xsl:param name="node" as="node()"/>
    <xsl:sequence select="string-join($node//text()[not(forge:between(.) or ancestor::urn:content/forge:deleted(.) = true())])"/>
  </xsl:function>

  <!-- Whether a decision was withdrawn or replaced by another. One that is paused, stopped or cannot be read may still hold,
       and so may one of whose statuses only some say it. -->
  <xsl:function name="forge:gone" as="xs:boolean">
    <xsl:param name="act" as="element()"/>
    <xsl:sequence select="exists(fs:status($act)) and not(fs:unknown($act)) and (every $status in fs:status($act) satisfies $status = ('cancelled', 'nullified', 'obsolete'))"/>
  </xsl:function>
  <!-- Whether an act has a mark that refuses or that nobody can read, or is the act of an entry and has none. -->
  <xsl:function name="forge:may-refuse" as="xs:boolean">
    <xsl:param name="act" as="element()"/>
    <xsl:sequence select="if ($act/@negationInd) then not(lower-case(normalize-space($act/@negationInd)) = ('false', '0')) else exists($act/parent::urn:entry)"/>
  </xsl:function>
</xsl:stylesheet>
