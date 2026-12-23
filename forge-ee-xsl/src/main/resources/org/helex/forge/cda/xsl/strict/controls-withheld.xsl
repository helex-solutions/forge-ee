<?xml version="1.0" encoding="UTF-8"?>
<!--
  Entries that the birth summaries (synniepikriis.xsl 8.1, 9.0) and the referral answers (vastusSaatekirjale.xsl 8.0 to 9.0)
  would show as facts although the document denies, cancels or does not know them, and what those pages lose.

  The published templates still draw the page, from a copy of the document:
  - An entry that is denied (negationInd), cancelled or marked as unknown (nullFlavor), or a vaccination or a dose of one that was
    not given, is not in the copy. What counts as such is what counts so on the general page (controls-main.xsl). After the page
    stands its name with the words for a part that cannot be shown; for a vaccination its date and the reason too.
  - Whether a colonoscopy reached the caecum: the page writes "jah" unless the document says no, so also when it says nothing.
    Strict writes the words for a part that cannot be shown, unless the document has one answer.
  - A lab result where the table for the oldest documents does not look: that table leaves its cell empty. The name of its
    analysis stands after the page, with the words for a part that cannot be shown.
  A document without any of these is drawn as it is.

  A cancelled result in a table of the lab module stays there, because that module marks it.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:ns="urn:hl7-org:v3"
    xmlns:fw="urn:forge-strict:withheld"
    exclude-result-prefixes="#all">

  <xsl:param name="forge-strict-nonce" as="xs:string" select="''"/>

  <xsl:mode name="fw:copy" on-no-match="shallow-copy"/>
  <xsl:mode name="fw:page" on-no-match="shallow-copy"/>

  <!-- The place of a part that cannot be shown: the renderer writes the words and counts it. -->
  <xsl:variable name="fw:UNREADABLE" as="element()"><span data-forge-strict="{$forge-strict-nonce}:part"/></xsl:variable>

  <xsl:variable name="fw:statements" as="xs:string*"
      select="'observation', 'procedure', 'act', 'substanceAdministration', 'supply', 'encounter', 'organizer', 'observationMedia', 'regionOfInterest'"/>

  <!-- ===== What is withheld ===== -->

  <!-- true, false, or unclear when the mark is neither. -->
  <xsl:function name="fw:negation" as="xs:string">
    <xsl:param name="e" as="element()?"/>
    <xsl:variable name="said" select="$e/@negationInd/normalize-space(.)"/>
    <xsl:sequence select="if (empty($said) or $said = ('false', '0')) then 'false' else if ($said = ('true', '1')) then 'true' else 'unclear'"/>
  </xsl:function>

  <xsl:function name="fw:status" as="xs:string*">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="$e/ns:statusCode/@code/lower-case(normalize-space(.))"/>
  </xsl:function>

  <xsl:function name="fw:section" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="string($e/ancestor::ns:section[1]/ns:code[1]/@code)"/>
  </xsl:function>

  <!-- A question whose yes or no the page writes itself: whether the caecum was reached, and whether tissue was sent for histology. -->
  <xsl:function name="fw:own-mark" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fw:section($e) = 'KOLO' and exists($e/parent::ns:entryRelationship)
        and (exists($e/self::ns:observation[ns:code/@code = 'REACH_CECUM']) or exists($e/self::ns:act))"/>
  </xsl:function>

  <!-- The lab module draws this section, and marks what is cancelled in it. The oldest documents have the table of the page. -->
  <xsl:function name="fw:lab" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="section" select="fw:section($e)"/>
    <xsl:sequence select="$section = 'ANA' and not(number($documentVersion) lt 3)
        or $section = ('MANA', 'BANA') and not(number($documentVersion) lt 4)"/>
  </xsl:function>

  <!-- A stopped order or booking counts as cancelled. What was stopped while it was done was done in part, and stays; so does a
       medicine that was stopped, because it was taken. -->
  <xsl:function name="fw:cancelled" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fw:status($e) = ('cancelled', 'nullified')
        or fw:status($e) = ('aborted', 'held') and $e[not(self::ns:substanceAdministration)]/@moodCode = ('INT', 'RQO', 'APT', 'ARQ', 'PRP', 'PRMS')"/>
  </xsl:function>

  <!-- An examination of which the page itself says why it was not done. -->
  <xsl:function name="fw:explained" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fw:section($e) = 'KOLO' and $e/self::ns:procedure/ns:entryRelationship/ns:observation[ns:code/@code = '416237000']/ns:value/@displayName/normalize-space(.) != ''"/>
  </xsl:function>

  <xsl:function name="fw:vaccination" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fw:section($e) = ('IMM', '11369-6') and exists($e/self::ns:procedure/parent::ns:entry | $e/self::ns:substanceAdministration)"/>
  </xsl:function>

  <!-- Planned, stopped or paused, or not begun. Most published samples mark a vaccination that was given as active, so that stays. -->
  <xsl:function name="fw:not-given" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fw:vaccination($e) and not(fw:end($e)) and ($e/@moodCode != 'EVN' or fw:status($e) = ('aborted', 'held', 'suspended', 'new'))"/>
  </xsl:function>

  <!-- An allergy, a contraindication or a vaccination of which no medicine is left would not say what it is about. -->
  <xsl:function name="fw:lost-its-substance" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="substances" select="$e[self::ns:observation or self::ns:procedure][parent::ns:entry][fw:section(.) = ('ALL', 'CIND', 'IMM')]/ns:entryRelationship/ns:substanceAdministration"/>
    <xsl:sequence select="exists($substances) and (every $s in $substances satisfies fw:withheld($s))"/>
  </xsl:function>

  <!-- That the vaccinations have ended: the standard writes it as planned and denied. -->
  <xsl:function name="fw:end" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists($e/self::ns:procedure[ns:code/@code = '171258008'])"/>
  </xsl:function>

  <!-- Marked as unknown. "Not applicable" and "no information" also stand on entries without a value, whose text the page shows. -->
  <xsl:function name="fw:unknown" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="reason" select="normalize-space($e/@nullFlavor)"/>
    <xsl:sequence select="$reason != ''
        and (fw:own-mark($e) or not($reason = ('NA', 'NI')) or exists($e/ns:value[@value or @code or * or normalize-space(.)]))"/>
  </xsl:function>

  <!-- A relation to the entry above it that is denied: what is related then does not hold. -->
  <xsl:function name="fw:unrelated" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fw:negation($e/parent::*[not(local-name() = $fw:statements)]) != 'false'"/>
  </xsl:function>

  <xsl:function name="fw:withheld" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="
        fw:negation($e) = 'unclear' or fw:unrelated($e) or fw:unknown($e) or fw:not-given($e) or fw:lost-its-substance($e)
        or fw:cancelled($e) and not(fw:lab($e) or fw:explained($e))
        or (if (fw:end($e)) then fw:negation($e) = 'false'
            else fw:negation($e) = 'true' and not(fw:own-mark($e) or fw:explained($e)))"/>
  </xsl:function>

  <xsl:function name="fw:all-withheld" as="element()*">
    <xsl:param name="document" as="element()"/>
    <xsl:sequence select="$document/ns:component/ns:structuredBody//*[local-name() = $fw:statements][fw:withheld(.)]"/>
  </xsl:function>

  <!-- The quality marks of a colonoscopy that do not say, or say in two ways, whether the caecum was reached. -->
  <xsl:function name="fw:unanswered" as="xs:boolean">
    <xsl:param name="quality" as="element()"/>
    <xsl:sequence select="count(distinct-values($quality/ns:entryRelationship/ns:observation[ns:code/@code = 'REACH_CECUM'][not(fw:withheld(.))]
        ! fw:negation(.))) != 1"/>
  </xsl:function>

  <xsl:function name="fw:unanswered-in" as="element()*">
    <xsl:param name="document" as="element()"/>
    <xsl:sequence select="$document/ns:component/ns:structuredBody//ns:observation[ns:code/@code = 'PROC_QUAL_INDIC'][fw:section(.) = 'KOLO'][fw:unanswered(.)]"/>
  </xsl:function>

  <!--
    The table for the oldest documents reads one place. That of the answers has the value of the analysis itself; that of the birth
    summaries the text of a value, not its number or code, there or one step deeper.
  -->
  <xsl:function name="fw:unread" as="element()*">
    <xsl:param name="document" as="element()"/>
    <xsl:for-each select="$document/ns:component/ns:structuredBody//ns:section[ns:code/@code = ('ANA', 'MANA', 'BANA')]/ns:entry//ns:observation[not(fw:lab(.))]
        [ns:value[normalize-space(.) or @value or @code or @displayName or .//@value]][not(ancestor-or-self::*[local-name() = $fw:statements][fw:withheld(.)])]">
      <xsl:variable name="own" select="exists(parent::ns:entryRelationship/parent::ns:procedure/parent::ns:entry)"/>
      <xsl:variable name="deeper" select="exists(parent::ns:entryRelationship/parent::ns:observation/parent::ns:entryRelationship/parent::ns:procedure/parent::ns:entry)"/>
      <xsl:if test="not(if (fw:section(.) = 'ANA') then $own else ($own or $deeper) and (every $v in ns:value satisfies normalize-space($v)))">
        <xsl:sequence select="."/>
      </xsl:if>
    </xsl:for-each>
  </xsl:function>

  <!-- The page reads one dose of a vaccination, in the first place. The first that was given stands there in the copy. -->
  <xsl:function name="fw:doses" as="element()*">
    <xsl:param name="vaccination" as="element()"/>
    <xsl:sequence select="$vaccination/ns:entryRelationship[ns:substanceAdministration[not(fw:withheld(.))]]"/>
  </xsl:function>
  <!-- Another given dose is lost on the page, except for the oldest documents, whose page has each. -->
  <xsl:function name="fw:further-doses" as="element()*">
    <xsl:param name="document" as="element()"/>
    <xsl:sequence select="$document[not(number($documentVersion) lt 7)]/ns:component/ns:structuredBody//ns:section[ns:code/@code = 'IMM']/ns:entry/ns:procedure[not(fw:withheld(.))]
        ! fw:doses(.)[position() gt 1]/ns:substanceAdministration"/>
  </xsl:function>

  <!-- ===== The copy ===== -->

  <!-- A character for the answer the page would invent; the document does not have it. -->
  <xsl:variable name="fw:sign" as="xs:string" select="
      let $said := string-join((//text(), //@*))
      return (for $c in 57344 to 63743 return codepoints-to-string($c)[not(contains($said, .))])[1]"/>

  <xsl:template match="/ns:ClinicalDocument" mode="fw:copy">
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <xsl:attribute name="fw-copy" select="'true'"/>
      <xsl:apply-templates mode="#current"/>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="ns:structuredBody//*[local-name() = $fw:statements][fw:withheld(.)]" mode="fw:copy" priority="3"/>

  <!-- What held only such entries goes with them, since the page counts its rows by it. The page finds the parts of a vaccination
       and of a finding of a colonoscopy by their place, so there it stays, empty. -->
  <xsl:template mode="fw:copy" priority="2" match="ns:structuredBody//*[self::ns:entry or self::ns:entryRelationship or self::ns:component]
      [*[local-name() = $fw:statements]][every $s in *[local-name() = $fw:statements] satisfies fw:withheld($s)]
      [not(self::ns:entryRelationship and fw:section(.) = ('IMM', 'KOLO'))]"/>

  <xsl:template mode="fw:copy" priority="5" match="ns:section[ns:code/@code = 'IMM']/ns:entry/ns:procedure/ns:entryRelationship[1]
      [ns:substanceAdministration][every $dose in ns:substanceAdministration satisfies fw:withheld($dose)]">
    <xsl:variable name="given" select="fw:doses(..)[1]"/>
    <xsl:choose>
      <xsl:when test="$given"><xsl:copy select="$given"><xsl:apply-templates select="@*, node()" mode="#current"/></xsl:copy></xsl:when>
      <xsl:otherwise><xsl:next-match/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <!-- Its old place stays, empty. -->
  <xsl:template mode="fw:copy" priority="4" match="ns:section[ns:code/@code = 'IMM']/ns:entry/ns:procedure[ns:entryRelationship[1]/ns:substanceAdministration[fw:withheld(.)]]
      /ns:entryRelationship[position() gt 1][. is fw:doses(..)[1]]"><xsl:copy/></xsl:template>

  <!-- The older lab table has a row for each code of an analysis, drawn by the first one with that code. One without anything left
       would take away the results of the others. -->
  <xsl:template mode="fw:copy" priority="4" match="ns:entry[fw:section(.) = ('ANA', 'MANA', 'BANA')][not(fw:lab(.))]
      [ns:procedure/ns:entryRelationship/*[local-name() = $fw:statements]]
      [every $s in ns:procedure/ns:entryRelationship/*[local-name() = $fw:statements] satisfies fw:withheld($s)]"/>

  <!-- The page knows "true" and "false" only. -->
  <xsl:template match="ns:structuredBody//@negationInd" mode="fw:copy">
    <xsl:attribute name="negationInd" select="fw:negation(..)"/>
  </xsl:template>

  <!-- The minutes stand in the cell after the invented answer: the sign there says which cell that is. -->
  <xsl:template match="ns:observation[ns:code/@code = 'PROC_QUAL_INDIC'][fw:section(.) = 'KOLO'][not(fw:withheld(.))][fw:unanswered(.)]" mode="fw:copy">
    <xsl:copy>
      <xsl:apply-templates select="@*" mode="#current"/>
      <entryRelationship xmlns="urn:hl7-org:v3">
        <observation>
          <code code="REM_OF_COLO"/>
          <value value="{$fw:sign}{(ns:entryRelationship/ns:observation[ns:code/@code = 'REM_OF_COLO'][not(fw:withheld(.))]/ns:value/@value)[1]}"/>
        </observation>
      </entryRelationship>
      <xsl:apply-templates mode="#current"/>
    </xsl:copy>
  </xsl:template>

  <!-- ===== The page ===== -->

  <xsl:template match="/ns:ClinicalDocument[not(@fw-copy)]" priority="10">
    <xsl:variable name="withheld" select="fw:all-withheld(.)"/>
    <xsl:variable name="unread" select="fw:unread(.), fw:further-doses(.)"/>
    <xsl:choose>
      <xsl:when test="exists(($withheld, $unread, fw:unanswered-in(.))) or .//ns:structuredBody//@negationInd[not(. = ('true', 'false'))]">
        <xsl:variable name="copy"><xsl:apply-templates select="." mode="fw:copy"/></xsl:variable>
        <xsl:variable name="page"><xsl:apply-templates select="$copy/ns:ClinicalDocument"/></xsl:variable>
        <xsl:apply-templates select="$page" mode="fw:page">
          <!-- An entry within a withheld one is not named again. -->
          <xsl:with-param name="withheld" select="$withheld[not(ancestor::* intersect $withheld)]" tunnel="yes"/>
          <xsl:with-param name="unread" select="$unread" tunnel="yes"/>
        </xsl:apply-templates>
      </xsl:when>
      <xsl:otherwise><xsl:next-match/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="td[following-sibling::td[1][contains(., $fw:sign)]]" mode="fw:page">
    <xsl:copy>
      <xsl:copy-of select="@*, $fw:UNREADABLE"/>
    </xsl:copy>
  </xsl:template>
  <xsl:template match="text()[contains(., $fw:sign)]" mode="fw:page"><xsl:value-of select="translate(., $fw:sign, '')"/></xsl:template>

  <xsl:template match="/html/body" mode="fw:page">
    <xsl:param name="withheld" as="element()*" tunnel="yes"/>
    <xsl:param name="unread" as="element()*" tunnel="yes"/>
    <xsl:copy>
      <xsl:apply-templates select="@*, node()" mode="#current"/>
      <xsl:if test="$withheld or $unread">
        <div>
          <h3>Dokumendi ülejäänud andmed</h3>
          <xsl:for-each-group select="$withheld | $unread" group-by="generate-id(ancestor::ns:section[1])">
            <h4><xsl:value-of select="ancestor::ns:section[1]/(ns:title, ns:code/@displayName, ns:code/@code)[normalize-space(.)][1]/normalize-space(.)"/></h4>
            <ul>
              <xsl:for-each select="current-group()">
                <li><xsl:apply-templates select="." mode="fw:item"/></li>
              </xsl:for-each>
            </ul>
          </xsl:for-each-group>
        </div>
      </xsl:if>
    </xsl:copy>
  </xsl:template>

  <xsl:mode name="fw:item" on-no-match="fail"/>

  <xsl:template match="*[local-name() = $fw:statements]" mode="fw:item">
    <!-- A result has the technical code "ANA": its analysis says what it is. -->
    <xsl:variable name="name" select="(if (ns:code/@code = 'ANA') then ancestor::*[local-name() = $fw:statements][not(ns:code/@code = 'ANA')][1] else (), .)
        /(ns:code/@displayName, ns:code/ns:originalText, ns:code/@code, ns:consumable/ns:manufacturedProduct/*/ns:name,
        ns:consumable/ns:manufacturedProduct/*/ns:code/@displayName, ns:consumable/ns:manufacturedProduct/*/ns:code/@code)[normalize-space(.)][1]/normalize-space(.)"/>
    <b><xsl:value-of select="($name, 'Kanne')[1]"/></b>
    <xsl:if test="fw:vaccination(.) and ns:effectiveTime/@value">
      <xsl:text> </xsl:text>
      <xsl:call-template name="Kuupäev"><xsl:with-param name="kuupäev" select="string(ns:effectiveTime[@value][1]/@value)"/></xsl:call-template>
    </xsl:if>
    <xsl:text>: </xsl:text>
    <xsl:copy-of select="$fw:UNREADABLE"/>
    <xsl:if test="fw:vaccination(.)">
      <xsl:for-each select="ns:entryRelationship[@typeCode = 'RSON']/*[local-name() = $fw:statements]
          ! (ns:value ! (ns:originalText[normalize-space(.)], @displayName, .[not(*)][normalize-space(.)])[1], ns:text)[normalize-space(.)]">
        <xsl:value-of select="'; ' || normalize-space(.)"/>
      </xsl:for-each>
    </xsl:if>
  </xsl:template>

</xsl:stylesheet>
