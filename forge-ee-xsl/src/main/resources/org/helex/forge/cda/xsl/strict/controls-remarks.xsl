<?xml version="1.0" encoding="UTF-8"?>
<!--
  The remarks (section REM) of the immunisation notice, whole.

  The published template Remarks takes urn:paragraph/urn:content/text(), and an XSLT 1.0 stylesheet writes only the first
  of several nodes. So a second line, a second paragraph and a second part of a line are gone without a word, and one of
  them may say that the next dose is not to be given. The product owner decided on 2026-12-23 that the whole remark stands
  there (HTML policy rule 33).

  This is the published template but for what it writes of the text: all its words, with a space between two parts that
  touch. The renderer sets lines, cells and raised characters apart, as in every text that a page takes by its words. A
  picture in the text has the unprocessable words in its place, since the page does not draw it, and so has a deleted part,
  which would read as valid.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:urn="urn:hl7-org:v3"
    exclude-result-prefixes="#all">

  <!-- Set by the renderer for each render: the place of the unprocessable words needs it. -->
  <xsl:param name="forge-strict-nonce"/>

  <xsl:mode name="forge-remarks" on-no-match="text-only-copy"/>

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

  <xsl:template match="urn:content[preceding-sibling::node()[1][self::urn:content]]" mode="forge-remarks">
    <xsl:text> </xsl:text>
    <xsl:apply-templates select="node()" mode="forge-remarks"/>
  </xsl:template>

  <xsl:template match="urn:content[lower-case(normalize-space(@revised)) = 'delete']" mode="forge-remarks" priority="2">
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

</xsl:stylesheet>
