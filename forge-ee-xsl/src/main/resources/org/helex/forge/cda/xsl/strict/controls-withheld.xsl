<?xml version="1.0" encoding="UTF-8"?>
<!--
  Entries that the birth summaries (synniepikriis.xsl 8.1, 9.0) and the referral answers (vastusSaatekirjale.xsl 8.0 to 9.0)
  would show as facts although the document denies, cancels or does not know them, and what those pages lose.

  The published templates still draw the page, from a copy of the document:
  - An entry that is denied (negationInd), cancelled or marked as unknown (nullFlavor), or a vaccination or a dose of one that was
    not given, is not in the copy. What counts as such is what counts so on the general page (controls-main.xsl). After the page
    stands its name with the words for a part that cannot be shown; for a vaccination its date and the reason too.
  - Three questions whose yes or no the page writes itself: whether a colonoscopy reached the caecum, whether tissue was sent for
    histology, and whether a tumour has grown into the vessels. The page takes silence and two contrary answers for one of them, or
    has an empty cell for a no. Strict writes the answer of the document, that it has none, or the words for a part that cannot be
    shown when it has two.
  - From version 7 on, the page of a birth summary reads the dose of a vaccination in the first place and the next vaccination in the
    second. In the copy they stand there. What there is no place for is named after the page.
  - A lab result where the table for the oldest documents does not look: that table leaves its cell empty. The name of its
    analysis stands after the page, with the words for a part that cannot be shown.
  A document without any of these is drawn as it is.

  A withdrawn (nullified) analysis with a row in a table of the lab module stays there, because that row says so. That module has
  no word for anything else that is cancelled.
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

  <!-- What the document itself leaves open. The pages are in Estonian alone. -->
  <xsl:variable name="fw:NONE" as="xs:string" select="'[ei ole märgitud]'"/>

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
    <xsl:sequence select="$e/ns:statusCode/@code/lower-case(replace(., '[\s\p{Z}\p{Cf}]', ''))"/>
  </xsl:function>

  <xsl:function name="fw:section" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="string($e/ancestor::ns:section[1]/ns:code[1]/@code)"/>
  </xsl:function>

  <!-- Whether a tumour has grown into the vessels. With a value it is no question but a finding. -->
  <xsl:function name="fw:invasion" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists($e/self::ns:observation[ns:code/@code = '395553001'][empty(ns:value)]
        /parent::ns:entryRelationship/parent::ns:observation[ns:interpretationCode/@code = 'TNM'])"/>
  </xsl:function>

  <!-- A question whose yes or no the page writes itself: whether the caecum was reached, tissue was sent, vessels were invaded. -->
  <xsl:function name="fw:own-mark" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fw:invasion($e) or fw:section($e) = 'KOLO' and exists($e/parent::ns:entryRelationship)
        and (exists($e/self::ns:observation[ns:code/@code = 'REACH_CECUM']) or exists($e/self::ns:act))"/>
  </xsl:function>

  <!-- Such a question that the document leaves open. -->
  <xsl:function name="fw:silent" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fw:own-mark($e) and normalize-space($e/@nullFlavor) != '' and not(fw:withheld($e))"/>
  </xsl:function>

  <!-- The lab module draws this section. The oldest documents have the table of the page. -->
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

  <!-- The lab table says "tühistatud" in the row of an analysis, a parameter or a sub-analysis with this status. The observation
       of a result (ANA) has no row. -->
  <xsl:function name="fw:said-in-table" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="place" select="string-join($e/ancestor-or-self::*[local-name() = $fw:statements]/local-name(), ' ')"/>
    <xsl:sequence select="fw:lab($e) and exists($e/ns:statusCode) and (every $s in $e/ns:statusCode satisfies lower-case(replace($s/@code, '^[\s\p{Z}]+|[\s\p{Z}]+$', '')) = 'nullified')
        and not($e/ns:code/@code = 'ANA')
        and $place = ('procedure', 'procedure observation', 'procedure procedure', 'procedure observation procedure', 'procedure procedure procedure')"/>
  </xsl:function>

  <!-- Why a colonoscopy was not done. The page draws another table by it. -->
  <xsl:function name="fw:reasons" as="element()*">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="$e/self::ns:procedure[fw:section(.) = 'KOLO']/ns:entryRelationship/ns:observation[ns:code/@code = '416237000']"/>
  </xsl:function>

  <!-- An examination of which the page itself says why it was not done. -->
  <xsl:function name="fw:explained" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fw:reasons($e)[not(fw:withheld(.))]/ns:value/@displayName/normalize-space(.) != ''"/>
  </xsl:function>

  <!-- Without its reason, which is no fact itself, the page would show the examination as done. -->
  <xsl:function name="fw:lost-its-reason" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists(fw:reasons($e)) and (every $r in fw:reasons($e) satisfies fw:withheld($r))"/>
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

  <!-- Marked as unknown. "Not applicable" and "no information" also stand on entries without a value, whose text the page shows. A
       procedure and a medicine need no value to read as done or given. -->
  <xsl:function name="fw:unknown" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="reason" select="normalize-space($e/@nullFlavor)"/>
    <xsl:sequence select="$reason != '' and not(fw:own-mark($e))
        and (not($reason = ('NA', 'NI')) or exists($e[self::ns:procedure or self::ns:substanceAdministration])
             or exists($e/ns:value[@value or @code or * or normalize-space(.)]))"/>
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
        or fw:lost-its-reason($e)
        or fw:cancelled($e) and not(fw:said-in-table($e))
        or (if (fw:end($e)) then fw:negation($e) = 'false'
            else fw:negation($e) = 'true' and not(fw:own-mark($e) or fw:explained($e)))"/>
  </xsl:function>

  <xsl:function name="fw:all-withheld" as="element()*">
    <xsl:param name="document" as="element()"/>
    <xsl:sequence select="$document/ns:component/ns:structuredBody//*[local-name() = $fw:statements][fw:withheld(.)]"/>
  </xsl:function>

  <!-- What a cell should say that has the answer to these questions: nothing when the document has one answer, which the page
       writes; none when it leaves them open; unclear when it has two, or one that is no fact. -->
  <xsl:function name="fw:verdict" as="xs:string">
    <xsl:param name="questions" as="element()*"/>
    <xsl:variable name="answers" select="distinct-values($questions[not(fw:withheld(.) or fw:silent(.))] ! fw:negation(.))"/>
    <xsl:sequence select="if (count($answers) = 1) then '' else if (empty($answers) and (every $q in $questions satisfies fw:silent($q))) then 'none' else 'unclear'"/>
  </xsl:function>

  <!-- Whether the caecum was reached: the page has one answer for all the quality marks of an examination. The first of these marks
       brings the verdict. -->
  <xsl:function name="fw:caecum" as="xs:string">
    <xsl:param name="quality" as="element()"/>
    <xsl:variable name="all" select="$quality/../../ns:entryRelationship/ns:observation[ns:code/@code = 'PROC_QUAL_INDIC'][not(fw:withheld(.))]"/>
    <xsl:sequence select="if ($all[1] is $quality) then fw:verdict($all/ns:entryRelationship/ns:observation[ns:code/@code = 'REACH_CECUM']) else ''"/>
  </xsl:function>
  <xsl:function name="fw:caecum-in" as="element()*">
    <xsl:param name="document" as="element()"/>
    <xsl:sequence select="$document/ns:component/ns:structuredBody//ns:observation[ns:code/@code = 'PROC_QUAL_INDIC'][fw:section(.) = 'KOLO'][not(fw:withheld(.))][fw:caecum(.) != '']"/>
  </xsl:function>

  <!-- Whether tissue of a finding was sent for histology. The page asks only when the document does. -->
  <xsl:function name="fw:tissue" as="xs:string">
    <xsl:param name="finding" as="element()"/>
    <xsl:variable name="orders" select="$finding/ns:entryRelationship/ns:act"/>
    <xsl:sequence select="if ($orders) then fw:verdict($orders) else ''"/>
  </xsl:function>
  <xsl:function name="fw:tissue-in" as="element()*">
    <xsl:param name="document" as="element()"/>
    <xsl:sequence select="$document/ns:component/ns:structuredBody//ns:observation[ns:code/@code = 'PROC'][fw:section(.) = 'KOLO'][not(fw:withheld(.))][fw:tissue(.) != '']"/>
  </xsl:function>

  <!--
    The table of the birth summaries for the oldest documents reads the text of a value on an analysis or one step deeper. A number or
    a code there leaves its cell empty. What stands anywhere else has its line below the table, and the table of the answers names all
    that it does not read (HTML policy rule 26).
  -->
  <xsl:function name="fw:unread" as="element()*">
    <xsl:param name="document" as="element()"/>
    <xsl:for-each select="$document/ns:component/ns:structuredBody//ns:section[ns:code/@code = ('MANA', 'BANA')]/ns:entry//ns:observation[not(fw:lab(.))]
        [ns:value[normalize-space(.) or @value or @code or @displayName or .//@value]][not(ancestor-or-self::*[local-name() = $fw:statements][fw:withheld(.)])]">
      <xsl:variable name="own" select="exists(parent::ns:entryRelationship/parent::ns:procedure/parent::ns:entry)"/>
      <xsl:variable name="deeper" select="exists(parent::ns:entryRelationship/parent::ns:observation/parent::ns:entryRelationship/parent::ns:procedure/parent::ns:entry)"/>
      <xsl:if test="($own or $deeper) and not(every $v in ns:value satisfies normalize-space($v))">
        <xsl:sequence select="."/>
      </xsl:if>
    </xsl:for-each>
  </xsl:function>

  <!-- The page reads one dose of a vaccination, in the first place. The first that was given stands there in the copy. -->
  <xsl:function name="fw:doses" as="element()*">
    <xsl:param name="vaccination" as="element()"/>
    <xsl:sequence select="$vaccination/ns:entryRelationship[ns:substanceAdministration[not(fw:withheld(.))]]"/>
  </xsl:function>
  <!-- The page takes the first value below an examination for the reason, and shows no findings beside one. -->
  <xsl:function name="fw:not-finished" as="element()*">
    <xsl:param name="document" as="element()"/>
    <xsl:sequence select="$document/ns:component/ns:structuredBody//ns:procedure[fw:explained(.)][not(fw:withheld(.))]"/>
  </xsl:function>
  <xsl:function name="fw:reason-behind" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="empty(($e/ns:entryRelationship/ns:observation[ns:value/@displayName])[1] intersect fw:reasons($e)[not(fw:withheld(.))])"/>
  </xsl:function>

  <!-- The page of the oldest documents reads every dose, and no next vaccination. -->
  <xsl:variable name="fw:PLACES" as="xs:boolean" select="not(number($documentVersion) lt 7)"/>

  <!-- A referral answer. Only there a no to the invasion of vessels is said in words; elsewhere its cell stays empty, as published. -->
  <xsl:variable name="fw:ANSWER" as="xs:boolean" select="/ns:ClinicalDocument/ns:code/@code = '64'"/>
  <xsl:function name="fw:vaccinations" as="element()*">
    <xsl:param name="document" as="element()"/>
    <xsl:sequence select="$document/ns:component/ns:structuredBody//ns:section[ns:code/@code = 'IMM']/ns:entry/ns:procedure[not(fw:withheld(.))]"/>
  </xsl:function>
  <!-- The next vaccination, or that there will be none. -->
  <xsl:function name="fw:next" as="element()*">
    <xsl:param name="vaccination" as="element()"/>
    <xsl:sequence select="$vaccination/ns:entryRelationship[ns:procedure[not(fw:withheld(.))]]"/>
  </xsl:function>
  <xsl:function name="fw:displaced" as="xs:boolean">
    <xsl:param name="vaccination" as="element()"/>
    <xsl:variable name="dose" select="fw:doses($vaccination)[1]"/>
    <xsl:variable name="next" select="fw:next($vaccination)[1]"/>
    <xsl:sequence select="exists($dose) and not($dose is $vaccination/ns:entryRelationship[1]) or exists($next) and not($next is $vaccination/ns:entryRelationship[2])
        or count(fw:doses($vaccination)) gt 1 or count(fw:next($vaccination)) gt 1"/>
  </xsl:function>
  <!-- The end of the vaccinations with a day alone would read as the day of the next one. -->
  <xsl:function name="fw:wordless-end" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="$fw:PLACES and fw:end($e) and normalize-space($e/ns:text[1]) = ''"/>
  </xsl:function>
  <xsl:function name="fw:day" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="substring(string($e/ns:effectiveTime/(@value, ns:low/@value)[normalize-space(.)][1]), 1, 8)"/>
  </xsl:function>

  <!-- What the page loses beside what it shows. Of an examination that was not finished: its findings. Of a vaccination: a dose or a next vaccination after the first, an end without words, and the day of a dose when
       the row has another one. -->
  <xsl:function name="fw:beside" as="element()*">
    <xsl:param name="document" as="element()"/>
    <xsl:for-each select="fw:vaccinations($document)">
      <xsl:variable name="day" select="fw:day(.)"/>
      <xsl:sequence select="fw:doses(.)/ns:substanceAdministration[fw:day(.) != '' and $day != '' and not(starts-with(fw:day(.), $day) or starts-with($day, fw:day(.)))]"/>
      <xsl:if test="$fw:PLACES">
        <xsl:sequence select="fw:doses(.)[position() gt 1]/ns:substanceAdministration, fw:next(.)[position() gt 1]/ns:procedure, fw:next(.)[1]/ns:procedure[fw:wordless-end(.)]"/>
      </xsl:if>
    </xsl:for-each>
    <xsl:sequence select="fw:not-finished($document)/ns:entryRelationship/ns:observation[ns:code/@code = 'PROC'][not(fw:withheld(.))]"/>
  </xsl:function>
  <!-- ===== The copy ===== -->

  <!-- Characters that the document does not have. In the copy they say which cell needs another answer than the page would write:
       two for the caecum, two for tissue, three for the vessels. -->
  <xsl:variable name="fw:signs" as="xs:string*" select="
      let $said := string-join((//text(), //@*))
      return subsequence(for $c in 57344 to 63743 return codepoints-to-string($c)[not(contains($said, .))], 1, 7)"/>
  <xsl:variable name="fw:all-signs" as="xs:string" select="string-join($fw:signs)"/>
  <xsl:function name="fw:has" as="xs:boolean">
    <xsl:param name="text" as="xs:string?"/>
    <xsl:param name="places" as="xs:integer*"/>
    <xsl:sequence select="some $p in $places satisfies contains($text, $fw:signs[$p])"/>
  </xsl:function>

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

  <!-- The dose goes to the first place and the next vaccination to the second. A place without anything stays empty. Every
       other one is named after the page, so it is not in the copy: the page would say that it cannot show several. -->
  <xsl:template mode="fw:copy" priority="1" match="ns:section[ns:code/@code = 'IMM']/ns:entry/ns:procedure[$fw:PLACES][fw:displaced(.)]">
    <xsl:variable name="next" select="fw:next(.)[1]"/>
    <xsl:variable name="first" select="(fw:doses(.), ns:entryRelationship[1][not(. is $next)])[1]"/>
    <xsl:copy>
      <xsl:apply-templates select="@*, node() except ns:entryRelationship" mode="#current"/>
      <xsl:for-each select="1, 2">
        <xsl:variable name="part" select="if (. = 1) then $first else $next"/>
        <xsl:choose>
          <xsl:when test="$part"><xsl:apply-templates select="$part" mode="#current"/></xsl:when>
          <xsl:otherwise><entryRelationship xmlns="urn:hl7-org:v3"/></xsl:otherwise>
        </xsl:choose>
      </xsl:for-each>
      <xsl:apply-templates select="ns:entryRelationship except ($first, $next, fw:doses(.), fw:next(.))" mode="#current"/>
    </xsl:copy>
  </xsl:template>
  <xsl:template mode="fw:copy" match="ns:procedure[fw:wordless-end(.)]/ns:effectiveTime"/>

  <!-- The older lab table has a row for each code of an analysis, drawn by the first one with that code. One without anything left
       would take away the results of the others. -->
  <xsl:template mode="fw:copy" priority="4" match="ns:entry[fw:section(.) = ('ANA', 'MANA', 'BANA')][not(fw:lab(.))]
      [ns:procedure/ns:entryRelationship/*[local-name() = $fw:statements]]
      [every $s in ns:procedure/ns:entryRelationship/*[local-name() = $fw:statements] satisfies fw:withheld($s)]"/>

  <!-- The page knows "true" and "false" only. -->
  <xsl:template match="ns:structuredBody//@negationInd" mode="fw:copy">
    <xsl:attribute name="negationInd" select="fw:negation(..)"/>
  </xsl:template>

  <xsl:template mode="fw:copy" match="ns:procedure[fw:explained(.)][not(fw:withheld(.))][fw:reason-behind(.)]">
    <xsl:variable name="reasons" select="ns:entryRelationship[ns:observation intersect fw:reasons(current())]"/>
    <xsl:copy>
      <xsl:apply-templates select="@*, node() except ns:entryRelationship, $reasons, ns:entryRelationship except $reasons" mode="#current"/>
    </xsl:copy>
  </xsl:template>

  <!-- The minutes stand in the cell after the invented answer: the sign there says which cell that is. -->
  <xsl:template match="ns:observation[ns:code/@code = 'PROC_QUAL_INDIC'][fw:section(.) = 'KOLO'][not(fw:withheld(.))][fw:caecum(.) != '']" mode="fw:copy">
    <xsl:copy>
      <xsl:apply-templates select="@*" mode="#current"/>
      <entryRelationship xmlns="urn:hl7-org:v3">
        <observation>
          <code code="REM_OF_COLO"/>
          <value value="{$fw:signs[if (fw:caecum(current()) = 'none') then 2 else 1]}{(../../ns:entryRelationship/ns:observation[ns:code/@code = 'PROC_QUAL_INDIC'][not(fw:withheld(.))]
              /ns:entryRelationship/ns:observation[ns:code/@code = 'REM_OF_COLO'][not(fw:withheld(.))]/ns:value/@value)[1]}"/>
        </observation>
      </entryRelationship>
      <xsl:apply-templates mode="#current"/>
    </xsl:copy>
  </xsl:template>

  <!-- The name of the finding has the sign, and there is an order, so that the page has the column. -->
  <xsl:template match="ns:observation[ns:code/@code = 'PROC'][fw:section(.) = 'KOLO'][not(fw:withheld(.))][fw:tissue(.) != '']" mode="fw:copy">
    <xsl:variable name="sign" select="$fw:signs[if (fw:tissue(current()) = 'none') then 4 else 3]"/>
    <xsl:copy>
      <xsl:apply-templates select="@*" mode="#current"/>
      <value xmlns="urn:hl7-org:v3" displayName="{ns:value[1]/@displayName}{$sign}"><xsl:apply-templates select="ns:value[1]/(@* except @displayName, node())" mode="#current"/></value>
      <xsl:apply-templates select="node() except ns:value[1]" mode="#current"/>
      <entryRelationship xmlns="urn:hl7-org:v3"><act/></entryRelationship>
    </xsl:copy>
  </xsl:template>
  <xsl:template match="ns:section[ns:code/@code = 'KOLO']//*[self::ns:observation or self::ns:act][fw:silent(.)]" mode="fw:copy" priority="3"/>

  <!-- The page has a column for the invasion of vessels only beside a yes. So each answer is a yes in the copy, and the spread of
       the tumour, the first column, says what it was. -->
  <xsl:template match="ns:observation[fw:invasion(.)][not(fw:withheld(.))]" mode="fw:copy">
    <xsl:copy>
      <xsl:apply-templates select="@* except (@negationInd, @nullFlavor)" mode="#current"/>
      <xsl:attribute name="negationInd" select="'false'"/>
      <xsl:apply-templates mode="#current"/>
    </xsl:copy>
  </xsl:template>
  <xsl:template match="ns:observation[ns:interpretationCode/@code = 'TNM'][not(fw:withheld(.))][ns:entryRelationship/ns:observation[fw:invasion(.)][not(fw:withheld(.))]]" mode="fw:copy">
    <xsl:copy>
      <xsl:apply-templates select="@*, node()" mode="#current"/>
      <value xmlns="urn:hl7-org:v3"><qualifier><value displayName="{string-join(for $q in ns:entryRelationship/ns:observation[fw:invasion(.)][not(fw:withheld(.))]
          return $fw:signs[if (fw:silent($q)) then 7 else if (fw:negation($q) = 'true') then 6 else 5])}"/></qualifier></value>
    </xsl:copy>
  </xsl:template>

  <!-- ===== The page ===== -->

  <xsl:template match="/ns:ClinicalDocument[not(@fw-copy)]" priority="10">
    <xsl:variable name="withheld" select="fw:all-withheld(.)"/>
    <xsl:variable name="unread" select="fw:unread(.), fw:beside(.)"/>
    <xsl:choose>
      <xsl:when test="exists(($withheld, $unread, fw:caecum-in(.), fw:tissue-in(.), fw:vaccinations(.)[$fw:PLACES][fw:displaced(.)],
          fw:not-finished(.)[fw:reason-behind(.)]))
          or .//ns:structuredBody//*[self::ns:observation or self::ns:act][fw:silent(.) or fw:invasion(.) and fw:negation(.) = 'true'] or .//ns:structuredBody//@negationInd[not(. = ('true', 'false'))]">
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

  <!-- The heading over this cell. -->
  <xsl:function name="fw:under" as="xs:boolean">
    <xsl:param name="cell" as="element()"/>
    <xsl:param name="heading" as="xs:string"/>
    <xsl:variable name="th" select="$cell/ancestor::table[1]//th[normalize-space(.) = $heading][1]"/>
    <xsl:sequence select="exists($th) and count($cell/preceding-sibling::td) = count($th/preceding-sibling::th)"/>
  </xsl:function>

  <xsl:template match="td[fw:has(following-sibling::td[1], (1, 2))]" mode="fw:page">
    <xsl:copy>
      <xsl:copy-of select="@*, if (fw:has(following-sibling::td[1], 2)) then $fw:NONE else $fw:UNREADABLE"/>
    </xsl:copy>
  </xsl:template>
  <xsl:template match="tr[fw:has(td[1], (3, 4))]/td[fw:under(., 'Histoloogia tellimus')]" mode="fw:page">
    <xsl:copy>
      <xsl:copy-of select="@*, if (fw:has(../td[1], 4)) then $fw:NONE else $fw:UNREADABLE"/>
    </xsl:copy>
  </xsl:template>
  <xsl:template match="tr[td[fw:has(., (6, 7))]]/td[fw:under(., 'Lümfovaskulaarne invasioon')]" mode="fw:page">
    <xsl:variable name="yes" select="fw:has(string(..), 5)"/>
    <xsl:variable name="no" select="fw:has(string(..), 6)"/>
    <xsl:copy>
      <xsl:copy-of select="@*, if ($yes and $no) then $fw:UNREADABLE else if ($no) then 'Ei'[$fw:ANSWER] else if ($yes) then node() else $fw:NONE"/>
    </xsl:copy>
  </xsl:template>
  <!-- The column that only the sign has opened. -->
  <xsl:template mode="fw:page" match="table[tr[1]/td[normalize-space(.) = 'Kasvaja andmed']]/tr[position() gt 1]/*[1]
      [some $c in ancestor::table[1]/tr/td[1] satisfies (fw:has($c, (5, 6, 7)) and normalize-space(translate($c, $fw:all-signs, '')) = '')]" priority="2"/>
  <xsl:template match="text()[fw:has(., 1 to 7)]" mode="fw:page"><xsl:value-of select="translate(., $fw:all-signs, '')"/></xsl:template>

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

  <!-- A result has the technical code "ANA": its analysis says what it is. -->
  <xsl:function name="fw:name" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="name" select="$e/(if (ns:code/@code = 'ANA') then ancestor::*[local-name() = $fw:statements][not(ns:code/@code = 'ANA')][1] else (), .)
        /(ns:code/@displayName, ns:code/ns:originalText, ns:code/@code, ns:consumable/ns:manufacturedProduct/*/ns:name,
        ns:consumable/ns:manufacturedProduct/*/ns:code/@displayName, ns:consumable/ns:manufacturedProduct/*/ns:code/@code)[normalize-space(.)][1]/normalize-space(.)"/>
    <xsl:sequence select="($name, 'Kanne')[1]"/>
  </xsl:function>

  <xsl:template match="*[local-name() = $fw:statements]" mode="fw:item">
    <b><xsl:value-of select="fw:name(.)"/></b>
    <xsl:if test="fw:vaccination(.)">
      <xsl:if test="fw:day(.) != ''">
        <xsl:text> </xsl:text>
        <xsl:call-template name="Kuupäev"><xsl:with-param name="kuupäev" select="fw:day(.)"/></xsl:call-template>
      </xsl:if>
      <!-- The entry is named as a vaccination only: its doses, or what it is against, say which one. -->
      <xsl:variable name="of" select="self::ns:procedure/(if (ns:entryRelationship/ns:substanceAdministration) then ns:entryRelationship/ns:substanceAdministration ! fw:name(.)
          else ns:methodCode/@displayName/normalize-space(.)[. != ''])"/>
      <xsl:if test="exists($of)"><xsl:value-of select="' (' || string-join(distinct-values($of), '; ') || ')'"/></xsl:if>
    </xsl:if>
    <xsl:text>: </xsl:text>
    <xsl:copy-of select="$fw:UNREADABLE"/>
    <xsl:if test="fw:vaccination(.)">
      <xsl:for-each select="(. | ns:entryRelationship/ns:substanceAdministration)/ns:entryRelationship[@typeCode = 'RSON']/*[local-name() = $fw:statements]
          ! (ns:value ! (ns:originalText[normalize-space(.)], @displayName, .[not(*)][normalize-space(.)])[1], ns:text)[normalize-space(.)]">
        <xsl:value-of select="'; ' || normalize-space(.)"/>
      </xsl:for-each>
    </xsl:if>
  </xsl:template>

</xsl:stylesheet>
