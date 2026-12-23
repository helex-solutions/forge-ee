<?xml version="1.0" encoding="UTF-8"?>
<!--
  The chart of teeth on the dental pages (hambakaart.xsl and hambastaatus.xsl), HTML policy rule 7. The published templates
  decide what each place of the chart shows. This module takes their finished page, inside the last step of
  controls-main.xsl, and does what the page leaves to a script and to its CSS:

  - The pictures. A script gives each picture its source by the class of its place. Here the class must be exactly one that
    the published script knows. Work on anything that is no tooth, such as a quarter of the mouth, has the words for a part that
    cannot be shown in the place of the picture, beside its code.
  - A status of something that is no tooth (l18, 19), or of two teeth, is in no place of the chart. Its codes stand below the chart with
    the words for a part that cannot be shown, and so does each tooth that they may mean, in its place.
  - The places. The CSS sets 32 boxes in two rows of 16. Here they are a table: the upper teeth 18 to 28, the lower 48 to 38.
  - What the chart cannot say. A tooth whose status is denied, cancelled or not known would be grey, as one of which nothing is
    recorded; a finding without a usable code would look like a healthy tooth; of three teeth in one place the page draws two; a
    finding can name another tooth than its status, or stand below another finding. Such a tooth has its number and the words for a part that cannot be shown. A
    tooth that only a diagnosis or work names has its number and says that no status is recorded.
  - The work of the visits. The page finds it by the time of the visit and by its code, so two visits at one time would share their
    work, and of two equal works each would have the texts of both. It calls a diagnosis of one tooth without work one of the whole
    mouth, leaves out the surfaces of work without a diagnosis, and does not say that work is planned or was stopped. Here the table is drawn from
    each visit itself.
  - The dates. The page cuts the characters of any text into a date; what is no date has the words.
  - The colour. A tooth with something recorded is blue, the others are grey. The text of a picture says it in words.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:ns="urn:hl7-org:v3"
    xmlns:fm="urn:forge-strict:main"
    xmlns:fd="urn:forge-strict:dental"
    exclude-result-prefixes="#all">

  <xsl:import href="controls-main.xsl"/>
  <xsl:include href="teeth.xsl"/>

  <!-- These pages write another yes or no than the general one (fm:own-mark). -->
  <xsl:variable name="fm:DENTAL" as="xs:boolean" select="true()"/>

  <!-- The class by which the published script would find the picture of this place. -->
  <xsl:function name="fd:place" as="xs:string?">
    <xsl:param name="img" as="element()"/>
    <xsl:sequence select="$img/@class[matches(., '^(table-)?tooth-image (active-)?tooth-image-([1-8][1-8]|full)$')]/substring-after(., ' ')[map:contains($fd:pictures, .)]" xmlns:map="http://www.w3.org/2005/xpath-functions/map"/>
  </xsl:function>

  <xsl:template match="img[tokenize(@class) = ('tooth-image', 'table-tooth-image')]" mode="fm:clean" priority="5">
    <xsl:param name="document" as="element()" tunnel="yes"/>
    <!-- The number beside a picture is the code of the document; the page finds the picture without any L in it. -->
    <xsl:variable name="number" select="preceding-sibling::p[tokenize(@class) = 'table-tooth-number']/fm:untagged(normalize-space(.))"/>
    <xsl:variable name="place" select="fd:place(.)[every $n in $number satisfies $n = (1 to 32) ! fd:codes(.)]"/>
    <xsl:choose>
      <xsl:when test="empty($place)"><xsl:copy-of select="$fm:UNREADABLE"/></xsl:when>
      <xsl:otherwise>
        <xsl:variable name="words" select="
            if ($place = 'tooth-image-full') then 'Kogu hammaskond'
            else let $tooth := (fd:tooth(ancestor::div[@id][1]), $number, replace($place, '^.*-', ''))[1]
                 return 'Hammas ' || $tooth || (if (starts-with($place, 'active-')) then ', andmed olemas' else if (fd:is-missing($tooth, $document, ())) then ', andmeid ei saa näidata'
                    else if (exists(fd:about($tooth, $document))) then ', staatus märkimata' else ', andmeteta')"/>
        <img src="{$fd:pictures($place)}" alt="{$words}"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- ===== The chart ===== -->

  <xsl:template match="div[tokenize(@class) = 'teeth-container']" mode="fm:clean" priority="5">
    <xsl:param name="document" as="element()" tunnel="yes"/>
    <xsl:variable name="teeth" select="div[tokenize(@class) = 'tooth-container']"/>
    <xsl:variable name="status" select="$document//ns:section[ns:code/@code = 'DENTCLINOBS']/ns:entry/ns:observation[ns:code/@code = '270479002'][ns:targetSiteCode or ns:entryRelationship]"/>
    <xsl:choose>
      <xsl:when test="count($teeth) = 32 and empty(text()[normalize-space(.)])
          and (every $i in 1 to 32 satisfies fm:untagged(normalize-space($teeth[$i]/div[starts-with(@class, 'number-container')])) = fd:numbers($i))">
        <xsl:copy>
          <xsl:apply-templates select="@*" mode="#current"/>
          <table>
            <tbody>
              <xsl:for-each select="0, 1">
                <xsl:variable name="row" select="."/>
                <tr><xsl:apply-templates select="$teeth[position() gt 16 * $row and position() le 16 * ($row + 1)]" mode="fd:cell"><xsl:with-param name="before" select="16 * $row"/></xsl:apply-templates></tr>
              </xsl:for-each>
            </tbody>
          </table>
          <xsl:for-each select="$status[not(fd:is-of-one-tooth(.))]">
            <p><b><xsl:value-of select="ns:targetSiteCode/@code" separator=", "/></b><xsl:text> </xsl:text><xsl:copy-of select="$fm:UNREADABLE"/></p>
          </xsl:for-each>
        </xsl:copy>
      </xsl:when>
      <!-- A chart of other places: nobody can say which tooth is which, so what the document says of the teeth is listed. -->
      <xsl:otherwise>
        <xsl:variable name="all" as="element()*">
          <xsl:for-each select="$status/..">
            <xsl:call-template name="fm:items">
              <xsl:with-param name="shown" select="map{}" tunnel="yes"/>
              <xsl:with-param name="headings" select="map{}" tunnel="yes"/>
            </xsl:call-template>
          </xsl:for-each>
        </xsl:variable>
        <p><xsl:copy-of select="$fm:UNREADABLE"/></p>
        <xsl:if test="$all"><ul><xsl:apply-templates select="$all" mode="#current"/></ul></xsl:if>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!--
    One place: the number, then each tooth that stands there with its codes. A milk tooth or an additional tooth can share
    the place of a permanent one. The page tells them apart by where it draws them, so here each of them has its number.
  -->
  <xsl:template match="div" mode="fd:cell">
    <xsl:param name="before" as="xs:integer"/>
    <xsl:param name="document" as="element()" tunnel="yes"/>
    <xsl:variable name="codes" select="fd:codes($before + position())"/>
    <xsl:variable name="number" select="div[starts-with(@class, 'number-container')]"/>
    <xsl:variable name="teeth" select="* except $number"/>
    <td>
      <xsl:apply-templates select="$number" mode="fm:clean"/>
      <xsl:for-each select="$teeth">
        <xsl:if test="count($teeth) gt 1"><p><b><xsl:value-of select="fd:tooth(.)"/></b></p></xsl:if>
        <xsl:apply-templates select="." mode="fm:clean"/>
      </xsl:for-each>
      <xsl:variable name="blue" select="$teeth[.//img[contains(@class, ' active-')]] ! fd:tooth(.)"/>
      <xsl:for-each select="$codes">
        <xsl:choose>
          <xsl:when test="fd:is-missing(., $document, $blue)"><p><b><xsl:value-of select="."/></b><xsl:text> </xsl:text><xsl:copy-of select="$fm:UNREADABLE"/></p></xsl:when>
          <xsl:when test="not(. = $blue) and exists(fd:about(., $document))"><p><b><xsl:value-of select="."/></b> staatus märkimata</p></xsl:when>
        </xsl:choose>
        <!-- The chart has only the letter of a finding, also of one that was stopped. -->
        <xsl:variable name="code" select="."/>
        <xsl:for-each select="fd:about($code, $document)[fd:is-status(.)][not(fm:withheld(.))]/ns:entryRelationship/ns:observation[not(fm:withheld(.))]">
          <xsl:variable name="state" select="fd:state(.)"/>
          <xsl:if test="$state"><p><b><xsl:value-of select="$code"/></b><xsl:text> </xsl:text><xsl:value-of select="fm:name((ns:value[not($fd:named-by-code = current()/ns:code/@code)][fm:name(.)], ns:code)[1]) || $state"/></p></xsl:if>
        </xsl:for-each>
      </xsl:for-each>
    </td>
  </xsl:template>

  <!-- The teeth that can stand in a place of the chart, counted from 18: the permanent one, an additional one, a milk tooth. -->
  <xsl:function name="fd:codes" as="xs:string+">
    <xsl:param name="place" as="xs:integer"/>
    <xsl:variable name="column" select="($place - 1) mod 16"/>
    <xsl:variable name="quarter" select="if ($place le 16) then (if ($column lt 8) then 1 else 2) else if ($column lt 8) then 4 else 3"/>
    <xsl:variable name="nth" select="if ($column lt 8) then 8 - $column else $column - 7"/>
    <xsl:sequence select="$quarter || $nth, 'L' || $quarter || $nth, $nth[. le 5] ! ($quarter + 4 || '' || .)"/>
  </xsl:function>
  <!-- What the page can write as the number of a place. -->
  <xsl:function name="fd:numbers" as="xs:string+">
    <xsl:param name="place" as="xs:integer"/>
    <xsl:variable name="codes" select="fd:codes($place)"/>
    <xsl:sequence select="$codes[1], $codes[3], $codes[position() gt 1] ! ($codes[1] || '(' || . || ')')"/>
  </xsl:function>

  <!-- What the document says of this tooth. A code that is written in another way may mean it (fd:meant). -->
  <xsl:function name="fd:about" as="element()*">
    <xsl:param name="code" as="xs:string"/>
    <xsl:param name="document" as="element()"/>
    <xsl:sequence select="$document//ns:structuredBody//*[fm:is-statement(.)][ns:targetSiteCode/@code/fd:meant(.) = $code]"/>
  </xsl:function>
  <xsl:variable name="fd:all" as="xs:string+" select="(1 to 32) ! fd:codes(.)"/>
  <!--
    The teeth that a code may mean: the code of a tooth that tooth alone. Any other has every tooth whose two digits stand in it (l18,
    " 17", 017, 17,18), also the additional one when it has an L (1L7), and from one tooth to another all between them (11-13).
  -->
  <xsl:function name="fd:meant" as="xs:string*">
    <xsl:param name="written" as="xs:string"/>
    <xsl:variable name="code" select="upper-case(replace($written, '[\s\p{Zs}]', ''))"/>
    <xsl:variable name="digits" select="tokenize(translate($code, 'L', ''), '[^0-9]+'), replace($code, '[^0-9]', '')[not(matches($code, '[^L0-9]'))]"/>
    <xsl:variable name="pairs" select="distinct-values(for $d in $digits, $i in 1 to string-length($d) - 1 return substring($d, $i, 2))"/>
    <xsl:variable name="ends" select="if (matches($code, '^[1-8][1-8]\p{Pd}[1-8][1-8]$')) then for $end in (substring($code, 1, 2), substring($code, 4)) return (1 to 32)[fd:codes(.) = $end] else ()"/>
    <xsl:variable name="milk" select="matches($code, '^[5-8]')"/>
    <xsl:sequence select="if ($written = $fd:all) then $written else distinct-values((
        ($pairs, $pairs[contains($code, 'L')] ! ('L' || .))[. = $fd:all],
        if (count($ends) = 2) then (min($ends) to max($ends)) ! fd:codes(.)[matches(., if ($milk) then '^[5-8]' else '^[1-4]')] else ()))"/>
  </xsl:function>
  <!-- Whether the chart has a place for this status: that of one tooth. -->
  <xsl:function name="fd:is-of-one-tooth" as="xs:boolean">
    <xsl:param name="status" as="element()"/>
    <xsl:sequence select="count($status/ns:targetSiteCode) = 1 and $status/ns:targetSiteCode/@code = (1 to 32) ! fd:codes(.)"/>
  </xsl:function>
  <!-- The findings that the page names by their code, not by their value. All but the first can have measures below them, as a prosthesis can. -->
  <xsl:variable name="fd:named-by-code" as="xs:string+" select="'256532008', '286546002', '4356008', '66383009'"/>
  <xsl:variable name="fd:measured" as="xs:string+" select="'278615005', '286546002', '4356008', '66383009'"/>

  <!-- The status of a tooth that the chart reads. -->
  <xsl:function name="fd:is-status" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists($e/self::ns:observation[ns:code/@code = '270479002'][fm:section-code(.) = 'DENTCLINOBS']/parent::ns:entry)"/>
  </xsl:function>

  <!--
    Whether the chart lacks something that the document says of this tooth: an entry that is held back; a status or a finding that is
    in no blue box of the place, such as one outside a status or in the status of another tooth; a status without a finding, or with
    one that has no code to write, which would look like that of a healthy tooth; a finding below another one, or in a group, which the
    page does not read, unless it is a measure of its own finding; a status of two teeth, or of a code written in another way. Three findings have a letter of their own.
  -->
  <xsl:function name="fd:is-missing" as="xs:boolean">
    <xsl:param name="code" as="xs:string"/>
    <xsl:param name="document" as="element()"/>
    <xsl:param name="blue" as="xs:string*"/>
    <xsl:variable name="about" select="fd:about($code, $document)"/>
    <xsl:variable name="statuses" select="$about[fd:is-status(.)]"/>
    <xsl:variable name="findings" select="$statuses/ns:entryRelationship/ns:observation"/>
    <xsl:sequence select="exists($about/descendant-or-self::*[fm:is-statement(.)][fm:withheld(.)] | $about/ancestor::*[fm:is-statement(.)][fm:withheld(.)])
        or exists($about[self::ns:observation][not(ns:code/@code = 'DGN')][not($code = $blue and ancestor-or-self::*[. intersect $about][fd:is-status(.)])])
        or exists($statuses[not(fd:is-of-one-tooth(.) and ns:targetSiteCode/@code = $code)])
        or exists($statuses[not(ns:entryRelationship/ns:observation)])
        or exists(($statuses//*[fm:is-statement(.)] except $findings)[not(ancestor::ns:observation[. intersect $findings]/ns:code/@code = $fd:measured)])
        or exists($findings[ns:targetSiteCode[fm:has(@code)][not(@code = $code)]])
        or exists($findings[not(ns:code/@code = ('286546002', '4356008', '66383009'))][not(ns:value[1][fm:has(@code)]) or ns:value/fm:has(@nullFlavor) = true()])"/>
  </xsl:function>

  <!-- The code of a tooth in the chart, from the name of its box; L stands before the code of an additional tooth. -->
  <xsl:function name="fd:tooth" as="xs:string?">
    <xsl:param name="box" as="element()?"/>
    <xsl:sequence select="$box/@id[matches(., '^status-tooth-L?[1-8][1-8]$')]/substring-after(., 'status-tooth-')"/>
  </xsl:function>

  <!-- ===== The rest of the page ===== -->

  <!-- Whether the mouth is treated: the page writes no when the document does not say yes or no, where the standard has yes. -->
  <xsl:template match="p[b[normalize-space(.) = 'Saneerimine:']]/text()[normalize-space(.) = 'EI']" mode="fm:clean" priority="5">
    <xsl:param name="document" as="element()" tunnel="yes"/>
    <xsl:choose>
      <xsl:when test="$document//ns:section[ns:code/@code = 'SUM']/ns:entry/ns:observation[ns:code/@code = '90910008'][empty(@negationInd)]"><xsl:copy-of select="$fm:UNREADABLE"/></xsl:when>
      <xsl:otherwise><xsl:value-of select="."/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- The teeth of a diagnosis or of work: ? for one that is not known, nothing in quotes for the whole mouth. -->
  <xsl:function name="fd:teeth" as="xs:string+">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="codes" select="distinct-values($e/ns:targetSiteCode ! (if (fm:has(@code)) then string(@code) else '?'))"/>
    <xsl:sequence select="if (exists($codes)) then $codes else ''"/>
  </xsl:function>

  <!-- The published template of the work done, with a row for each work of a tooth under each of its diagnoses, and one below it for its texts. -->
  <xsl:template name="TeostatudTöö">
    <xsl:variable name="visits" select="ns:component/ns:structuredBody/ns:component/ns:section[ns:code/@code = 'DENTDISE']/ns:entry/ns:encounter[ns:code/@code = 'DENT']"/>
    <xsl:if test="$visits">
      <div>
        <hr/>
        <h2>Teostatud töö</h2>
        <table>
          <tr><th>Visiidi kuupäev</th><th>Hamba nr.</th><th>Diagnoos</th><th>Töö</th><th><b>Vaata töö sisu</b></th></tr>
          <xsl:for-each select="$visits">
            <xsl:variable name="visit" select="."/>
            <xsl:variable name="diagnoses" select="ns:entryRelationship/ns:observation[ns:code/@code = 'DGN']"/>
            <xsl:variable name="works" select="ns:entryRelationship/ns:procedure"/>
            <xsl:variable name="named" select="distinct-values(($diagnoses | $works) ! fd:teeth(.))"/>
            <xsl:variable name="teeth" select="sort($named[not(. = ('', '?'))]), $named[. = '?'], $named[. = '']"/>
            <xsl:variable name="rows" select="function($tooth) {max((1, 2 * count($works[fd:teeth(.) = $tooth])))}"/>
            <xsl:variable name="all" select="sum(for $tooth in $teeth return max((1, count($diagnoses[fd:teeth(.) = $tooth]))) * $rows($tooth))"/>
            <xsl:for-each select="$teeth">
              <xsl:variable name="tooth" select="."/>
              <xsl:variable name="first-tooth" select="position() = 1"/>
              <xsl:variable name="work" select="$works[fd:teeth(.) = $tooth]"/>
              <xsl:for-each select="$diagnoses[fd:teeth(.) = $tooth], $visit[not($diagnoses/fd:teeth(.) = $tooth)]">
                <xsl:variable name="diagnosis" select="self::ns:observation"/>
                <xsl:variable name="first-diagnosis" select="position() = 1"/>
                <xsl:for-each select="$work, $visit[empty($work)]">
                  <xsl:variable name="done" select="self::ns:procedure"/>
                  <tr>
                    <xsl:if test="$first-tooth and $first-diagnosis and position() = 1">
                      <td rowspan="{$all}">
                        <xsl:call-template name="fd:visit-time"><xsl:with-param name="time" select="$visit/ns:effectiveTime[1]"/></xsl:call-template>
                        <xsl:value-of select="fm:state($visit)"/>
                      </td>
                    </xsl:if>
                    <xsl:if test="position() = 1">
                      <td rowspan="{$rows($tooth)}">
                        <xsl:choose>
                          <xsl:when test="$tooth = '?'"><xsl:copy-of select="$fm:UNREADABLE"/></xsl:when>
                          <xsl:when test="$tooth = ''"><img class="table-tooth-image tooth-image-full" alt="..."/></xsl:when>
                          <xsl:otherwise>
                            <p class="table-tooth-number"><xsl:value-of select="$tooth"/></p>
                            <img class="table-tooth-image active-tooth-image-{translate($tooth, 'L', '')}" alt="..."/>
                          </xsl:otherwise>
                        </xsl:choose>
                      </td>
                      <td rowspan="{$rows($tooth)}">
                        <xsl:for-each select="$diagnosis/ns:value"><xsl:choose><xsl:when test="fm:has(@code) or fm:has(@displayName)"><b><xsl:value-of select="@code"/><xsl:text> </xsl:text></b> - <xsl:value-of select="@displayName"/></xsl:when><xsl:otherwise><xsl:value-of select="$fm:NONE"/></xsl:otherwise></xsl:choose><xsl:for-each select="ns:qualifier/ns:value"><xsl:text> (</xsl:text><xsl:value-of select="@displayName"/><xsl:text>)</xsl:text></xsl:for-each></xsl:for-each>
                        <xsl:if test="$diagnosis[not(ns:value)]"><xsl:value-of select="$fm:NONE"/></xsl:if>
                        <xsl:value-of select="$diagnosis ! fm:state(.)"/>
                        <xsl:for-each select="$diagnosis/ns:value/ns:originalText"><br/><xsl:value-of select="."/></xsl:for-each>
                      </td>
                    </xsl:if>
                    <td><xsl:for-each select="$done/ns:code"><xsl:choose><xsl:when test="fm:has(@code) or fm:has(@displayName)"><xsl:value-of select="@code"/> - <xsl:value-of select="@displayName"/></xsl:when><xsl:otherwise><xsl:value-of select="$fm:NONE"/></xsl:otherwise></xsl:choose></xsl:for-each><xsl:value-of select="$done ! fm:state(.)"/></td>
                    <td/>
                  </tr>
                  <xsl:if test="$done">
                    <tr>
                      <td colspan="2">
                        <xsl:for-each select="$done/ns:code/ns:originalText"><p><b>Sisu: </b><xsl:value-of select="."/></p></xsl:for-each>
                        <xsl:for-each select="$done/ns:text"><p><b>Märkus: </b><xsl:value-of select="."/></p></xsl:for-each>
                        <xsl:for-each select="$done/ns:targetSiteCode[@code = $tooth][ns:qualifier/ns:value]">
                          <p><b>Hamba pind: </b><xsl:value-of select="ns:qualifier/ns:value ! (if (fm:has(@code)) then string(@code) else $fm:NONE)" separator=""/></p>
                        </xsl:for-each>
                      </td>
                    </tr>
                  </xsl:if>
                </xsl:for-each>
              </xsl:for-each>
            </xsl:for-each>
          </xsl:for-each>
        </table>
      </div>
    </xsl:if>
  </xsl:template>

  <!-- The state of a finding, or that of the status of its tooth. -->
  <xsl:function name="fd:state" as="xs:string">
    <xsl:param name="finding" as="element()"/>
    <xsl:sequence select="string((fm:state($finding), $finding/parent::ns:entryRelationship/parent::ns:observation[fd:is-status(.)] ! fm:state(.))[. != ''][1])"/>
  </xsl:function>
  <!--
    The table of the teeth has each finding beside the first tooth of its status. So a status of two teeth has all its codes there: the
    table takes the first code, which here is that of all, while the chart still finds each of them.
  -->
  <xsl:template match="ns:section[ns:code/@code = 'DENTCLINOBS']/ns:entry/ns:observation[ns:code/@code = '270479002'][count(ns:targetSiteCode) gt 1]/ns:targetSiteCode[1]" mode="fm:copy" priority="6">
    <targetSiteCode xmlns="urn:hl7-org:v3" code="{string-join(../ns:targetSiteCode ! (if (fm:has(@code)) then string(@code) else '?'), ', ')}"/>
    <xsl:next-match/>
  </xsl:template>
  <!-- What the row of a finding does not say: that it was stopped, or that it names not exactly the tooth of its status, with the words when that is another one. -->
  <xsl:function name="fd:remark" as="xs:string">
    <xsl:param name="finding" as="element()"/>
    <xsl:variable name="status" select="$finding/parent::ns:entryRelationship/parent::ns:observation[fd:is-status(.)]"/>
    <xsl:variable name="own" select="distinct-values($finding/ns:targetSiteCode/@code[fm:has(.)])"/>
    <xsl:variable name="over" select="distinct-values($status/ns:targetSiteCode/@code)"/>
    <xsl:sequence select="fd:state($finding) || (if (empty($status) or empty($own) or deep-equal($own, $over)) then ''
        else ' (hammas ' || string-join($own, ', ') || (if ($own = $over and (every $o in $own satisfies $o = $over)) then ')' else ') ' || $fd:other))"/>
  </xsl:function>
  <!-- A tag after which the words stand. -->
  <xsl:variable name="fd:other" as="xs:string" select="fm:tag('other')"/>
  <xsl:template match="text()[contains(., $fd:other)]" mode="fm:clean" priority="5">
    <xsl:analyze-string select="." regex="{$fd:other}">
      <xsl:matching-substring><xsl:copy-of select="$fm:UNREADABLE"/></xsl:matching-substring>
      <xsl:non-matching-substring><xsl:value-of select="fm:untagged(.)"/></xsl:non-matching-substring>
    </xsl:analyze-string>
  </xsl:template>
  <!-- The findings of the table of the teeth, with that remark after the name. -->
  <xsl:template match="ns:section[ns:code/@code = 'DENTCLINOBS']/ns:entry/descendant-or-self::*/ns:observation[fd:remark(.) != '']/(ns:value[not($fd:named-by-code = ../ns:code/@code)] | ns:code[$fd:named-by-code = @code])/@displayName[normalize-space(.)]" mode="fm:copy" priority="6">
    <xsl:variable name="named" as="attribute()"><xsl:next-match/></xsl:variable>
    <xsl:attribute name="displayName" select="$named || fd:remark(../..)"/>
  </xsl:template>
  <!-- A finding that has a code and no name. -->
  <xsl:template match="ns:section[ns:code/@code = 'DENTCLINOBS']/ns:entry/descendant-or-self::*/ns:observation[fd:remark(.) != '']/(ns:value[not($fd:named-by-code = ../ns:code/@code)][@code][not(@displayName[normalize-space(.)])] | ns:code[$fd:named-by-code = @code][not(@displayName[normalize-space(.)])])" mode="fm:copy" priority="6">
    <xsl:variable name="drawn" as="element()"><xsl:next-match/></xsl:variable>
    <xsl:copy>
      <xsl:copy-of select="$drawn/@*"/>
      <xsl:attribute name="displayName" select="normalize-space(fd:remark(..))"/>
      <xsl:copy-of select="$drawn/node()"/>
    </xsl:copy>
  </xsl:template>

  <!-- The time of a visit; the page has none for a visit from one day to another. -->
  <xsl:template name="fd:visit-time">
    <xsl:param name="time" as="element()?"/>
    <xsl:choose>
      <xsl:when test="$time[not(fm:has(@value))]/(ns:low | ns:high)/fm:has(@value) = true()">
        <xsl:call-template name="Kuupäev"><xsl:with-param name="kuupäev" select="$time/ns:low/@value"/></xsl:call-template>
        <xsl:text> - </xsl:text>
        <xsl:call-template name="Kuupäev"><xsl:with-param name="kuupäev" select="$time/ns:high/@value"/></xsl:call-template>
      </xsl:when>
      <xsl:otherwise><xsl:call-template name="Kuupäev"><xsl:with-param name="kuupäev" select="$time/@value"/></xsl:call-template></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- The published template of these two pages. -->
  <xsl:template name="Kuupäev">
    <xsl:param name="kuupäev"/>
    <xsl:variable name="date" select="$kuupäev[1]"/>
    <xsl:variable name="value" select="string($date)"/>
    <xsl:if test="normalize-space($value) != ''">
      <xsl:sequence select="fm:time($value)"/>
      <xsl:if test="fm:is-moment($value)"><xsl:value-of select="$date[. instance of attribute()]/../@fm-id ! fm:tag(. || 'v')"/></xsl:if>
    </xsl:if>
  </xsl:template>
</xsl:stylesheet>
