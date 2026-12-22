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
    recorded, and of three teeth in one place the page draws two. Such a tooth has its number and the words for a part that
    cannot be shown.
  - The visits. The page finds the work of a visit by its time, so two visits at one time would share their work, and the work of
    one without a time would be lost. In the copy that the page is drawn from each visit has a time of its own.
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

  <xsl:include href="teeth.xsl"/>

  <!-- The class by which the published script would find the picture of this place. -->
  <xsl:function name="fd:place" as="xs:string?">
    <xsl:param name="img" as="element()"/>
    <xsl:sequence select="$img/@class[matches(., '^(table-)?tooth-image (active-)?tooth-image-([1-8][1-8]|full)$')]/substring-after(., ' ')[map:contains($fd:pictures, .)]" xmlns:map="http://www.w3.org/2005/xpath-functions/map"/>
  </xsl:function>

  <xsl:template match="img[tokenize(@class) = ('tooth-image', 'table-tooth-image')]" mode="fm:clean" priority="5">
    <xsl:variable name="place" select="fd:place(.)"/>
    <xsl:choose>
      <xsl:when test="empty($place)"><xsl:copy-of select="$fm:UNREADABLE"/></xsl:when>
      <xsl:otherwise>
        <xsl:variable name="words" select="
            if ($place = 'tooth-image-full') then 'Kogu hammaskond'
            else 'Hammas ' || (fd:tooth(ancestor::div[@id][1]), preceding-sibling::p[tokenize(@class) = 'table-tooth-number']/fm:untagged(normalize-space(.)), replace($place, '^.*-', ''))[1] || (if (starts-with($place, 'active-')) then ', andmed olemas' else ', andmeteta')"/>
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
      <xsl:for-each select="$codes[fd:is-missing(., $document, $teeth ! fd:tooth(.))]">
        <p><b><xsl:value-of select="."/></b><xsl:text> </xsl:text><xsl:copy-of select="$fm:UNREADABLE"/></p>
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

  <!-- Whether something about this tooth is held back, or its status stands in no box of the place. -->
  <xsl:function name="fd:is-missing" as="xs:boolean">
    <xsl:param name="code" as="xs:string"/>
    <xsl:param name="document" as="element()"/>
    <xsl:param name="drawn" as="xs:string*"/>
    <xsl:variable name="about" select="$document//ns:structuredBody//*[fm:is-statement(.)][ns:targetSiteCode/@code = $code]"/>
    <xsl:sequence select="exists($about/descendant-or-self::*[fm:is-statement(.)][fm:withheld(.)] | $about/ancestor::*[fm:is-statement(.)][fm:withheld(.)])
        or not($code = $drawn) and exists($about[ns:code/@code = '270479002'][parent::ns:entry])"/>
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

  <!-- The time of a visit with a mark of its own behind it; a visit without a time has the mark alone. No date is written with it. -->
  <xsl:variable name="fd:VISIT" as="xs:string" select="'&#xF8FE;'"/>
  <xsl:template match="ns:section[ns:code/@code = 'DENTDISE']/ns:entry/ns:encounter/ns:effectiveTime/@value" mode="fm:copy" priority="5">
    <xsl:attribute name="value" select=". || $fd:VISIT || generate-id(../..)"/>
  </xsl:template>
  <xsl:template match="ns:section[ns:code/@code = 'DENTDISE']/ns:entry/ns:encounter[not(ns:effectiveTime/@value)]" mode="fm:copy" priority="2">
    <xsl:copy>
      <xsl:apply-templates select="@*" mode="#current"/>
      <xsl:attribute name="fm-id" select="generate-id()"/>
      <xsl:apply-templates mode="#current"/>
      <ns:effectiveTime value="{$fd:VISIT || generate-id()}"/>
    </xsl:copy>
  </xsl:template>

  <!-- The published template of these two pages. -->
  <xsl:template name="Kuupäev">
    <xsl:param name="kuupäev"/>
    <xsl:variable name="date" select="$kuupäev[1]"/>
    <xsl:variable name="value" select="replace(string($date), $fd:VISIT || '[^' || $fd:VISIT || ']*$', '')"/>
    <xsl:if test="normalize-space($value) != ''">
      <xsl:sequence select="fm:time($value)"/>
      <xsl:if test="fm:is-moment($value)"><xsl:value-of select="$date[. instance of attribute()]/../@fm-id ! fm:tag(. || 'v')"/></xsl:if>
    </xsl:if>
  </xsl:template>
</xsl:stylesheet>
