<?xml version="1.0" encoding="UTF-8"?>
<!--
  How the modules read the status of an entry, and what they say of it; and which country a refusal is for.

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
    Whether a consent to share data across the border may be for a country that is refused: France beside FR, Prantsusmaa. The
    page has no list of countries, so the document must say it. All the entries that have a name or a code of the refused
    country, whatever their status, say what other names and codes it has, and so on (fs:country). A refused country
    without any code, under a name that no valid consent has ($valid), can be that of each consent; and a consent without
    any code can be for each refused one. Two codes that differ are two countries only when they are of one list (fs:list): FR
    and AT are, FR and FRA may be one. A refused country that is given as unknown beside its code can be any.
  -->
  <xsl:function name="fs:may-be-refused" as="xs:boolean">
    <xsl:param name="consent" as="element()*"/>
    <xsl:param name="refusal" as="element()*"/>
    <xsl:param name="valid" as="element()*"/>
    <xsl:param name="all" as="element()*"/>
    <xsl:sequence select="some $refused in $refusal[exists(fs:signs(.))] satisfies (
        let $country := fs:country(fs:signs($refused), $all), $codes := fs:codes($country, $all) return
          exists($refused/@nullFlavor) and fs:signs($refused) ! starts-with(., 'code ') = true()
          or empty($codes) and not($valid/fs:signs(.) = $country)
          or (some $given in $consent[exists(fs:signs(.))] satisfies (
            let $own := fs:country(fs:signs($given), $all), $its := fs:codes($own, $all) return
              $own = $country or empty($its) or exists($codes) and not($its ! fs:list(.) = $codes ! fs:list(.)))))"/>
  </xsl:function>
  <!-- The codes of a country that the document does not give as unknown (nullFlavor). -->
  <xsl:function name="fs:codes" as="xs:string*">
    <xsl:param name="country" as="xs:string*"/>
    <xsl:param name="all" as="element()*"/>
    <xsl:sequence select="$all[not(@nullFlavor)]/fs:signs(.)[starts-with(., 'code ')][. = $country]"/>
  </xsl:function>
  <!-- The list that a code is of: that of two letters, that of three, or another one. -->
  <xsl:function name="fs:list" as="xs:integer">
    <xsl:param name="code" as="xs:string"/>
    <xsl:sequence select="if (matches($code, '^code [a-z]{2,3}$')) then string-length($code) else 0"/>
  </xsl:function>
  <xsl:function name="fs:country" as="xs:string*">
    <xsl:param name="signs" as="xs:string*"/>
    <xsl:param name="all" as="element()*"/>
    <xsl:variable name="more" select="distinct-values(($signs, $all[fs:signs(.) = $signs]/fs:signs(.)))"/>
    <xsl:sequence select="if (count($more) = count(distinct-values($signs))) then $more else fs:country($more, $all)"/>
  </xsl:function>
  <!-- The code and the name of a country as a reader sees them: capitals, kinds of space and marks that do not show make no other one. -->
  <xsl:function name="fs:signs" as="xs:string*">
    <xsl:param name="code" as="element()"/>
    <xsl:for-each select="$code/(@code | @displayName)">
      <xsl:variable name="text" select="lower-case(normalize-space(replace(normalize-unicode(., 'NFKC'), '\p{Cf}', '')))"/>
      <xsl:sequence select="if ($text = '') then () else (if (name() = 'code') then 'code ' else 'name ') || $text"/>
    </xsl:for-each>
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

</xsl:stylesheet>
