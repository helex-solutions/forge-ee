<?xml version="1.0" encoding="UTF-8"?>
<!--
  Texts that the published page cuts, whole (HTML policy rule 33).

  The template Remarks of the immunisation notice (section REM) takes urn:paragraph/urn:content/text(), and an XSLT 1.0
  stylesheet writes only the first of several nodes. So a second line, a second paragraph and a second part of a line are gone
  without a word, and one of them may say that the next dose is not to be given. The special instructions of the birth summary
  (section SPEC, template Erikorraldused) lose all but the first part in the same way. The product owner decided on
  2026-12-23 that the whole text stands there.

  These are the published templates but for what they write of the text: all its words, with a space between two parts that
  touch. The renderer sets lines, cells and raised characters apart, as in every text that a page takes by its words. A
  picture in the text has the unprocessable words in its place, since the page does not draw it, and so has a deleted part,
  which would read as valid.

  The third is the purpose of a referral in a footnote, which the page draws in the middle of a template: the renderer calls
  forge-purpose there with what the page draws, and only when that lacks something the whole footnote stands in its place.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:urn="urn:hl7-org:v3"
    exclude-result-prefixes="#all">

  <!-- The place of the unprocessable words needs it. -->
  <xsl:import href="nonce.xsl"/>

  <xsl:mode name="forge-remarks" on-no-match="text-only-copy"/>
  <xsl:mode name="forge-copy" on-no-match="shallow-copy"/>

  <xsl:template name="Remarks">
    <div class="data-block print-toggle">
      <a id="part-remarks" class="bookmarklink"/>
      <hr/>
      <h2>Märkused</h2>
      <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'REM']/urn:text">
        <xsl:if test="position() > 1"><br/></xsl:if>
        <xsl:apply-templates select="node()" mode="forge-remarks"/>
      </xsl:for-each>
    </div>
  </xsl:template>

  <xsl:template name="Erikorraldused">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'SPEC']">
      <div id="spec-data-block" class="data-block">
        <hr/>
        <a id="part-spec" class="bookmarklink"/>
        <h2>Erikorraldused</h2>
        <xsl:apply-templates select="urn:text/node()" mode="forge-remarks"/>
      </div>
    </xsl:for-each>
  </xsl:template>

  <xsl:template match="urn:content[preceding-sibling::node()[1][self::urn:content]]" mode="forge-remarks">
    <xsl:text> </xsl:text>
    <xsl:apply-templates select="node()" mode="forge-remarks"/>
  </xsl:template>

  <xsl:template match="urn:content[lower-case(normalize-space(@revised)) = 'delete']" mode="forge-remarks forge-line forge-copy" priority="2">
    <xsl:text> </xsl:text>
    <span data-forge-strict="{$forge-strict-nonce}:part"/>
    <xsl:text> </xsl:text>
  </xsl:template>

  <!-- White space that lays out the document: one space between two words, and nothing round the remark. -->
  <xsl:template match="text()[normalize-space(.) = '']" mode="forge-remarks">
    <xsl:variable name="blank" select="."/>
    <xsl:variable name="words" select="ancestor::urn:text[last()]//text()[normalize-space(.) != '']"/>
    <xsl:if test="$words[. &lt;&lt; $blank] and $words[. &gt;&gt; $blank]"><xsl:text> </xsl:text></xsl:if>
  </xsl:template>

  <xsl:template match="urn:renderMultiMedia" mode="forge-remarks">
    <xsl:text> </xsl:text>
    <span data-forge-strict="{$forge-strict-nonce}:part"/>
    <xsl:apply-templates select="node()" mode="forge-remarks"/>
  </xsl:template>

  <!-- ===== The purpose of a referral ===== -->

  <!--
    In the content element of the purpose. A deleted part has the words. Nor may a number touch one in a link: the page has
    no links, so 10 and 5 would read 105. Where the page copies the purpose as it is (copied), nothing else can be wrong. In a
    footnote the page's own drawing stands when it has every word, in the order of the document, and no block within another one,
    whose text would run on after the text before it. The renderer has set lines apart by then: its sign (\p{Co}) can stand between
    a number and a link.
  -->
  <xsl:template name="forge-purpose">
    <xsl:param name="drawn"/>
    <xsl:param name="copied" select="false()"/>
    <xsl:variable name="deleted" select="descendant-or-self::urn:content[lower-case(normalize-space(@revised)) = 'delete']"/>
    <xsl:variable name="touching" select=".//urn:linkHtml[matches(., '^\p{N}') and matches(string(preceding::text()[1]), '\p{N}\p{Co}?$') or matches(., '\p{N}\p{Co}?$') and matches(string(following::text()[1]), '^\p{N}')]"/>
    <xsl:choose>
      <xsl:when test="$deleted intersect .">
        <xsl:apply-templates select="." mode="forge-line"/>
      </xsl:when>
      <xsl:when test="$copied">
        <xsl:choose>
          <xsl:when test="$deleted or $touching"><xsl:apply-templates select="node()" mode="forge-line"/></xsl:when>
          <xsl:otherwise><xsl:copy-of select="$drawn"/></xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <xsl:when test="empty(($deleted, $touching)) and replace(string($drawn), '\s', '') = replace(string(.), '\s', '')
          and not(.//urn:renderMultiMedia or urn:footnote/*[not(self::urn:table)]//(urn:footnote | urn:paragraph | urn:list | urn:table))">
        <xsl:copy-of select="$drawn"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="forge-blocks"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- What an element holds: each block by itself, and what stands between two blocks as a paragraph. -->
  <xsl:template name="forge-blocks">
    <xsl:for-each-group select="node()" group-adjacent="exists(self::urn:footnote | self::urn:paragraph | self::urn:list | self::urn:item | self::urn:table | self::urn:caption)">
      <xsl:choose>
        <xsl:when test="current-grouping-key()"><xsl:apply-templates select="current-group()" mode="forge-block"/></xsl:when>
        <xsl:when test="normalize-space(string-join(current-group())) or current-group()/descendant-or-self::*[self::urn:linkHtml or self::urn:renderMultiMedia]">
          <p><xsl:apply-templates select="current-group()" mode="forge-line"/></p>
        </xsl:when>
      </xsl:choose>
    </xsl:for-each-group>
  </xsl:template>

  <xsl:template match="urn:footnote | urn:paragraph | urn:caption" mode="forge-block">
    <xsl:call-template name="forge-blocks"/>
  </xsl:template>

  <!-- The page takes the style of a list from the document. One that could hide or move its text has the words. -->
  <xsl:template match="urn:list[contains(@styleCode, ':')]" mode="forge-block" priority="1">
    <p><span data-forge-strict="{$forge-strict-nonce}:part"/></p>
  </xsl:template>

  <xsl:template match="urn:list" mode="forge-block">
    <xsl:apply-templates select="* except urn:item" mode="forge-block"/>
    <ol>
      <xsl:for-each select="urn:item"><li><xsl:call-template name="forge-blocks"/></li></xsl:for-each>
    </ol>
  </xsl:template>

  <xsl:template match="urn:table" mode="forge-block">
    <div class="table-list-padding"><xsl:apply-templates select="." mode="forge-copy"/></div>
  </xsl:template>

  <!-- The words of a link and its address, since a page without links shows only one of them. -->
  <xsl:template match="urn:linkHtml" mode="forge-line">
    <xsl:variable name="words" select="normalize-space(.)"/>
    <xsl:variable name="address" select="normalize-space(@href)"/>
    <xsl:if test="matches(string(preceding::text()[1]), '[\p{L}\p{N}]$')"><xsl:text> </xsl:text></xsl:if>
    <xsl:value-of select="if ($words = '') then $address else ."/>
    <xsl:if test="$words != '' and not($address = ('', $words))"><xsl:text> (</xsl:text><xsl:value-of select="$address"/><xsl:text>)</xsl:text></xsl:if>
    <xsl:if test="matches(string(following::text()[not(ancestor::urn:linkHtml intersect current())][1]), '^[\p{L}\p{N}]')"><xsl:text> </xsl:text></xsl:if>
  </xsl:template>

  <xsl:template match="urn:renderMultiMedia" mode="forge-line">
    <xsl:apply-templates select="." mode="forge-remarks"/>
  </xsl:template>

  <!-- A part is copied with its marks, as the page does, but for one that holds a link, a picture or a deleted part. -->
  <xsl:template match="urn:content[not(@style)]" mode="forge-line">
    <xsl:variable name="inside">
      <xsl:choose>
        <xsl:when test=".//urn:linkHtml or .//urn:renderMultiMedia"><xsl:apply-templates select="node()" mode="forge-line"/></xsl:when>
        <xsl:otherwise><xsl:apply-templates select="node()" mode="forge-copy"/></xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="@styleCode = 'bold'"><b><xsl:copy-of select="$inside"/></b></xsl:when>
      <xsl:when test="@styleCode = 'italic'"><i><xsl:copy-of select="$inside"/></i></xsl:when>
      <xsl:when test="@styleCode = 'italicBold'"><b><i><xsl:copy-of select="$inside"/></i></b></xsl:when>
      <xsl:otherwise><xsl:copy-of select="$inside"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="node()" mode="forge-line" priority="-1">
    <xsl:apply-templates select="." mode="forge-copy"/>
  </xsl:template>

</xsl:stylesheet>
