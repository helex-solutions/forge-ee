<?xml version="1.0" encoding="UTF-8"?>
<!--
  How the modules read the status of an entry, and what they say of it.

  The status: in any case of letters, and without the spaces and the
  invisible characters in it, a no-break space too. An entry can have several; each counts, so what one of them withdraws does not hold.

  StrictDenied and labs.xsl read it in the same way for the other pages.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:fs="urn:forge-strict:status"
    xmlns:map="http://www.w3.org/2005/xpath-functions/map"
    exclude-result-prefixes="#all">

  <xsl:function name="fs:status" as="xs:string*">
    <xsl:param name="entry" as="element()"/>
    <xsl:sequence select="$entry/Q{urn:hl7-org:v3}statusCode/@code/lower-case(replace(., '[\s\p{Z}\p{Cf}]', ''))"/>
  </xsl:function>

  <!-- A status is there, but it is given as unknown or has no code: what it says otherwise, in words, nobody reads. -->
  <xsl:function name="fs:unknown" as="xs:boolean">
    <xsl:param name="act" as="element()"/>
    <xsl:sequence select="exists($act/Q{urn:hl7-org:v3}statusCode[@nullFlavor or not(@code)])"/>
  </xsl:function>

  <!--
    Whether a decision counts by its status: finished, in force, or nothing said of it. Any other one, also a word that nobody
    knows, or a status that is unknown or has no code, leaves the decision open: a consent that is only
    prepared (new) is none.
  -->
  <xsl:function name="fs:decided" as="xs:boolean">
    <xsl:param name="act" as="element()"/>
    <xsl:sequence select="(every $status in fs:status($act) satisfies $status = ('completed', 'active')) and not(fs:unknown($act))"/>
  </xsl:function>

  <!--
    What a page says of an entry that is no finished fact, by the Estonian words. The one place for all modules; StrictParts
    has the words that the renderer writes itself, and a test holds the two equal. The English and Russian forms are
    proposed until a native reader has seen them.
  -->
  <xsl:variable name="fs:WORDS" as="map(xs:string, map(xs:string, xs:string))" select="map{
      'tühistatud': map{'ENG': 'cancelled', 'RUS': 'отменено'},
      'katkestatud': map{'ENG': 'stopped', 'RUS': 'прервано'},
      'peatatud': map{'ENG': 'suspended', 'RUS': 'приостановлено'},
      'planeeritud': map{'ENG': 'planned', 'RUS': 'запланировано'},
      'tellitud': map{'ENG': 'ordered', 'RUS': 'заказано'},
      'Kood puudub': map{'ENG': 'Coding missing', 'RUS': 'Код отсутствует'},
      'alates': map{'ENG': 'from', 'RUS': 'с'},
      'kuni': map{'ENG': 'until', 'RUS': 'до'},
      'veel üks tulemus, katkestatud': map{'ENG': 'another result, stopped', 'RUS': 'ещё один результат, прервано'},
      'Tekst on esitatud nii, nagu see on dokumendis.': map{
        'ENG': 'The text is shown as it is in the document.',
        'RUS': 'Текст показан так, как он записан в документе.'},
      'Selles jaotises on katkestatud analüüs.': map{
        'ENG': 'This section has a stopped analysis.',
        'RUS': 'В этом разделе есть прерванный анализ.'},
      'Selles jaotises on eitatud või tühistatud kanne.': map{
        'ENG': 'This section has a denied or cancelled entry.',
        'RUS': 'В этом разделе есть отрицаемая или отменённая запись.'}}"/>

  <!-- These words in the language of the document that the node is in: Estonian, unless it is Russian or English. -->
  <xsl:function name="fs:word" as="xs:string">
    <xsl:param name="estonian" as="xs:string"/>
    <xsl:param name="node" as="node()"/>
    <xsl:variable name="language" select="upper-case(normalize-space((root($node)/*/Q{urn:hl7-org:v3}languageCode/@code)[1]))"/>
    <!-- Words that the table does not have are a mistake in a module, so they fail. -->
    <xsl:variable name="forms" as="map(xs:string, xs:string)" select="$fs:WORDS($estonian)"/>
    <xsl:sequence select="($forms($language), $estonian)[1]"/>
  </xsl:function>


  <!--
    A text of an element that has a table cell or a line for it: one with marks in it stands on one line, with a space where
    it breaks the line or begins an item, and with "^" before a raised number, so that 10<sup>9</sup> does not read as 109.
    In the text of a section the renderer has raised a number already, so neither a letter nor a digit is left in it. Signs in it
    are no reason: the general page has its tags there, and has to write the same with and without them. A reference in it stands
    for the part of that text that it points to.
  -->
  <xsl:function name="fs:line" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fs:line($e, true())"/>
  </xsl:function>
  <!-- $follow: whether a reference stands for that part, or for nothing, where the page has the text of the section too. -->
  <xsl:function name="fs:line" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:param name="follow" as="xs:boolean"/>
    <xsl:sequence select="if (empty($e/*)) then string($e)
        else normalize-space(string-join($e/descendant::node()[self::text() or local-name() = ('sup', 'br', 'item', 'paragraph', 'tr', 'td', 'th', 'reference')]
        ! (if (self::text()) then fs:apart(., $e) else if (local-name() = 'sup') then (if (ancestor::*[local-name() = 'entry'] or matches(., '[\p{L}\p{N}]')) then '^' else '') else if (local-name() = 'reference') then ' ' || string-join(fs:target(.)[$follow] ! fs:line(.)) || ' ' else ' ')))"/>
  </xsl:function>
  <!-- A text in such a line. A lowered number has its own signs, and one after a raised number a space before it. -->
  <xsl:function name="fs:apart" as="xs:string">
    <xsl:param name="text" as="text()"/>
    <xsl:param name="in" as="element()"/>
    <xsl:variable name="raised" select="$text/preceding::text()[normalize-space(.) != ''][1][. &gt;&gt; $in]/ancestor::*[local-name() = 'sup'][. &gt;&gt; $in] except $text/ancestor::*"/>
    <xsl:sequence select="(if (exists($raised) and matches($text, '^\p{Co}*\d')) then ' ' else '')
        || (if ($text/ancestor::*[local-name() = 'sub'][. &gt;&gt; $in]) then translate($text, '0123456789+-&#x2212;', '&#x2080;&#x2081;&#x2082;&#x2083;&#x2084;&#x2085;&#x2086;&#x2087;&#x2088;&#x2089;&#x208A;&#x208B;&#x208B;') else $text)"/>
  </xsl:function>
  <!-- The part of the text of its section that a reference points to, if it says something and nothing in it was deleted. -->
  <xsl:function name="fs:target" as="element()?">
    <xsl:param name="reference" as="element()"/>
    <xsl:variable name="id" select="substring-after(normalize-space($reference/@value), '#')"/>
    <xsl:sequence select="$reference[$id != '']/ancestor::*[local-name() = 'section']/*[local-name() = 'text']/descendant::*[@ID = $id][1]
        [normalize-space(.) != ''][empty(descendant-or-self::*[lower-case(normalize-space(@revised)) = 'delete'] | descendant::*[local-name() = 'reference'])][1]"/>
  </xsl:function>
  <!-- Whether a text says something, if only by a reference; and whether it has a reference to nothing that can be shown. -->
  <xsl:function name="fs:has-text" as="xs:boolean">
    <xsl:param name="text" as="element()"/>
    <xsl:sequence select="normalize-space($text) != '' or exists($text/descendant::*[local-name() = 'reference'][normalize-space(@value) != ''])"/>
  </xsl:function>
  <xsl:function name="fs:points-nowhere" as="xs:boolean">
    <xsl:param name="text" as="element()"/>
    <xsl:sequence select="exists($text/descendant::*[local-name() = 'reference'][normalize-space(@value) != ''][empty(fs:target(.))])"/>
  </xsl:function>

</xsl:stylesheet>
