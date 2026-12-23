<?xml version="1.0" encoding="UTF-8"?>
<!--
  The chart of teeth on the dental pages (hambakaart.xsl and hambastaatus.xsl), HTML policy rule 7. The published templates
  decide what each place of the chart shows. This module takes their finished page, inside the last step of
  controls-main.xsl, and does what the page leaves to a script and to its CSS:

  - The pictures. A script gives each picture its source by the class of its place. Here the class must be exactly one that
    the published script knows. Work on anything that is no tooth, such as a quarter of the mouth, has the words for a part that
    cannot be shown in the place of the picture, beside its code.
  - A status of something that is no tooth (l18, 19) refuses the document: the chart would show the tooth that was meant grey.
  - The places. The CSS sets 32 boxes in two rows of 16. Here they are a table: the upper teeth 18 to 28, the lower 48 to 38.
  - What the chart cannot say. A tooth whose status is denied, cancelled or not known would be grey, as one of which nothing is
    recorded; a finding without a usable code would look like a healthy tooth; of three teeth in one place the page draws two; a
    finding can name another tooth than its status. Such a tooth has its number and the words for a part that cannot be shown. A
    tooth that only a diagnosis or work names has its number and says that no status is recorded.
  - The work of the visits. The page finds it by the time of the visit and by its code, so two visits at one time would share their
    work, and of two equal works each would have the texts of both. It calls a diagnosis of one tooth without work one of the whole
    mouth, leaves out the surfaces of work without a diagnosis, and does not say that work is planned. Here the table is drawn from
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
    <xsl:variable name="place" select="fd:place(.)"/>
    <xsl:choose>
      <xsl:when test="empty($place)"><xsl:copy-of select="$fm:UNREADABLE"/></xsl:when>
      <xsl:otherwise>
        <xsl:variable name="words" select="
            if ($place = 'tooth-image-full') then 'Kogu hammaskond'
            else let $tooth := (fd:tooth(ancestor::div[@id][1]), preceding-sibling::p[tokenize(@class) = 'table-tooth-number']/fm:untagged(normalize-space(.)), replace($place, '^.*-', ''))[1]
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
      <xsl:when test="exists($status[not(count(ns:targetSiteCode) = 1 and ns:targetSiteCode/@code = (1 to 32) ! fd:codes(.))])">
        <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'the status of something that is no tooth')"/>
      </xsl:when>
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
        </xsl:copy>
      </xsl:when>
      <xsl:otherwise><xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'a chart of other places')"/></xsl:otherwise>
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

  <!-- What the document says of this tooth. -->
  <xsl:function name="fd:about" as="element()*">
    <xsl:param name="code" as="xs:string"/>
    <xsl:param name="document" as="element()"/>
    <xsl:sequence select="$document//ns:structuredBody//*[fm:is-statement(.)][ns:targetSiteCode/@code = $code]"/>
  </xsl:function>

  <!-- The status of a tooth that the chart reads. -->
  <xsl:function name="fd:is-status" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists($e/self::ns:observation[ns:code/@code = '270479002'][fm:section-code(.) = 'DENTCLINOBS']/parent::ns:entry)"/>
  </xsl:function>

  <!--
    Whether the chart lacks something that the document says of this tooth: an entry that is held back; a status or a finding that is
    in no blue box of the place, such as one outside a status or in the status of another tooth; a status without a finding, or with
    one that has no code to write, which would look like that of a healthy tooth. Three findings have a letter of their own.
  -->
  <xsl:function name="fd:is-missing" as="xs:boolean">
    <xsl:param name="code" as="xs:string"/>
    <xsl:param name="document" as="element()"/>
    <xsl:param name="blue" as="xs:string*"/>
    <xsl:variable name="about" select="fd:about($code, $document)"/>
    <xsl:variable name="findings" select="$about[fd:is-status(.)]/ns:entryRelationship/ns:observation"/>
    <xsl:sequence select="exists($about/descendant-or-self::*[fm:is-statement(.)][fm:withheld(.)] | $about/ancestor::*[fm:is-statement(.)][fm:withheld(.)])
        or exists($about[self::ns:observation][not(ns:code/@code = 'DGN')][not($code = $blue and ancestor-or-self::*[. intersect $about][fd:is-status(.)])])
        or exists($about[fd:is-status(.)][not(ns:entryRelationship/ns:observation)])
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
                        <xsl:value-of select="fd:planned($visit)"/>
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
                        <xsl:for-each select="$diagnosis/ns:value"><b><xsl:value-of select="@code"/><xsl:text> </xsl:text></b> - <xsl:value-of select="@displayName"/><xsl:for-each select="ns:qualifier/ns:value"><xsl:text> (</xsl:text><xsl:value-of select="@displayName"/><xsl:text>)</xsl:text></xsl:for-each></xsl:for-each>
                        <xsl:for-each select="$diagnosis/ns:value/ns:originalText"><br/><xsl:value-of select="."/></xsl:for-each>
                      </td>
                    </xsl:if>
                    <td><xsl:for-each select="$done/ns:code"><xsl:value-of select="@code"/> - <xsl:value-of select="@displayName"/></xsl:for-each><xsl:value-of select="$done ! fd:planned(.)"/></td>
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

  <!-- What is not done yet: the page has it under the work done. -->
  <xsl:function name="fd:planned" as="xs:string?">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="' (planeeritud)'[$e/@moodCode != 'EVN']"/>
  </xsl:function>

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
