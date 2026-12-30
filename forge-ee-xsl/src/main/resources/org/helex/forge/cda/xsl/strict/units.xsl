<?xml version="1.0" encoding="UTF-8"?>
<!--
  Units in the lab tables that epikriis.xsl 4.0 to 7.0, ambulatoorne.xsl 5.1 to 7.0, saatekiri.xsl 6.0 to 7.0 and
  vastusSaatekirjale.xsl 5.0 to 5.2 draw themselves (HTML-POLICY.md rule 28).

  Those of 4.0 to 5.2 compare the bare numbers of a result and its reference, and show the unit of the reference alone. So
  4.0 g/L beside 136 - 145 mmol/L is marked as abnormal and reads as 4.0 mmol/L. The renderer calls these functions at the
  catalogued places: where the page decides on the mark, after a result, and where it writes the unit of a reference.
  Those of 6.0 to 7.0 compare nothing, and show the unit of the reference alone in the same way.

  The functions on rows say which results share one, and which have no place in the table at all (rules 26 and 28).

  The module has functions only. It writes no element of a page and replaces no template.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:fu="urn:forge-strict:units"
    xmlns:verdict="urn:forge-strict"
    xmlns:fs="urn:forge-strict:status"
    xmlns:ext="urn:hl7-EE-DL-Ext:v1"
    xmlns:map="http://www.w3.org/2005/xpath-functions/map"
    exclude-result-prefixes="#all">

  <xsl:import href="status.xsl"/>

  <!--
    What stands after a result that is not compared with its reference, because their units differ (decided by the
    owner, 2026-12-22): without it, a result without a mark reads as normal. Estonian, unless the document is Russian or
    English.
  -->
  <xsl:variable name="fu:WORDS" as="map(xs:string, xs:string)" select="map{
      'EST': '[võrdlemata: erinev ühik]',
      'ENG': '[not compared: different unit]',
      'RUS': '[не сравнивалось: другая единица]'}"/>

  <!-- The same after a text such as "<5", which is no number; these words are proposed. -->
  <xsl:variable name="fu:UNCOMPARED" as="map(xs:string, xs:string)" select="map{
      'EST': '[võrdlemata]',
      'ENG': '[not compared]',
      'RUS': '[не сравнивалось]'}"/>

  <!-- What stands after the table of a narrative that may lack a result; these words are proposed. -->
  <xsl:variable name="fu:MORE" as="map(xs:string, xs:string)" select="map{
      'EST': 'Dokumendis võib olla laborianalüüside tulemusi, mida see tabel ei näita.',
      'ENG': 'The document may have laboratory results that this table does not show.',
      'RUS': 'В документе могут быть результаты лабораторных анализов, которых нет в этой таблице.'}"/>

  <!-- What stands after an oldest table for a result under the date of the document; these words are proposed. -->
  <xsl:variable name="fu:DATED" as="map(xs:string, xs:string)" select="map{
      'EST': 'kuupäev [ei ole märgitud]; tabelis on dokumendi kuupäev.',
      'ENG': 'date [not recorded]; the table shows the date of the document.',
      'RUS': 'дата [не указана]; в таблице стоит дата документа.'}"/>

  <!-- What stands in such a line for a day that the document does not give. -->
  <xsl:variable name="fu:UNDATED" as="map(xs:string, xs:string)" select="map{
      'EST': 'kuupäev [ei ole märgitud]',
      'ENG': 'date [not recorded]',
      'RUS': 'дата [не указана]'}"/>

  <!-- And for a parameter that has neither a name nor a code. -->
  <xsl:variable name="fu:NAMELESS" as="map(xs:string, xs:string)" select="map{
      'EST': 'näitaja [ei ole märgitud]',
      'ENG': 'parameter [not recorded]',
      'RUS': 'показатель [не указан]'}"/>

  <!-- That of the document itself: a table can be drawn from a copy of a part of it, which has none. -->
  <xsl:variable name="fu:language" as="xs:string" select="upper-case(normalize-space((/*/urn:languageCode/@code)[1]))"/>

  <!-- What stands in place of a result that holds nothing, as on the other pages; these words are proposed. -->
  <xsl:function name="fu:none" as="xs:string">
    <xsl:param name="node" as="node()?"/>
    <xsl:sequence select="
      (map{'RUS': '[не указано]', 'ENG': '[not recorded]'}($fu:language),
       '[ei ole märgitud]')[1]"/>
  </xsl:function>

  <!-- What stands in place of a stopped result, as in the newer tables; fs:word gives it in the language of the document. -->
  <xsl:variable name="fu:STOPPED" as="xs:string" select="'katkestatud'"/>
  <!-- The same for a result beside a finished one of that name. Proposed for the clinical owner's approval. -->
  <xsl:variable name="fu:ANOTHER" as="xs:string" select="'veel üks tulemus, katkestatud'"/>

  <!-- ===== What the page shows ===== -->

  <!--
    What stands after a result: its unit, unless the reference beside it shows the same, written alike, and the words
    when the two are not compared. 'shown' is the reference of the row, which may be that of a result of another day and
    write the same unit otherwise, and 'results' are all results of the row. Without these a row has one result, beside its
    own reference.
  -->
  <xsl:function name="fu:beside" as="xs:string">
    <xsl:param name="values" as="element()*"/>
    <xsl:param name="shown" as="element()*"/>
    <xsl:param name="results" as="element()*"/>
    <xsl:variable name="v" select="fu:result($values)"/>
    <xsl:variable name="ranges" select="$v/../../../urn:referenceRange/urn:observationRange/urn:value"/>
    <xsl:variable name="own" select="fu:telling($ranges)"/>
    <xsl:variable name="unit" select="fu:counted-unit($v)"/>
    <xsl:variable name="read" select="fu:read-reference($own, $v)"/>
    <xsl:variable name="in-words" select="fu:in-words($read[1]) and fu:says($v) and not(fu:wordless($v))"/>
    <xsl:variable name="apart" select="fu:other-units($own[1], $v) or fu:own-apart($v)"/>
    <xsl:sequence select="string-join((
        if ($unit != '' and ($apart or fu:gives-way(if (exists($results)) then $shown else $own) or empty($results) and fu:several($ranges)
            or $unit != fu:trim(if (exists($results)) then fu:reference-unit($shown, $results) else fu:reference-unit($own, $v)))) then ' ' || $unit else (),
        if ($apart) then ' ' || fu:words($v, $fu:WORDS)
        else if ($in-words or fu:unread($v) and fu:measured($read[1]) or fu:other-reference($v) or fu:uncertain($own[1], $v) or fu:uncompared($own[1], $v)) then ' ' || fu:words($v, $fu:UNCOMPARED) else ()))"/>
  </xsl:function>

  <!--
    The same in a table that compares nothing (6.0 to 7.0): the unit of a result where the reference of its row does not
    show the same, and the words where the two are in different units.
  -->
  <xsl:function name="fu:unit-beside" as="xs:string">
    <xsl:param name="values" as="element()*"/>
    <xsl:param name="shown" as="element()*"/>
    <xsl:param name="results" as="element()*"/>
    <xsl:variable name="v" select="fu:result($values)"/>
    <xsl:variable name="unit" select="fu:counted-unit($v)"/>
    <xsl:variable name="apart" select="fu:other-units(fu:telling($shown)[1], $v) or fu:own-apart($v)"/>
    <xsl:sequence select="string-join((
        if ($unit != '' and ($apart or fu:gives-way($shown) or $unit != fu:trim(fu:reference-unit($shown, $results)))) then ' ' || $unit else (),
        if ($apart) then ' ' || fu:words($v, $fu:WORDS)
        else if (fu:other-reference($v)) then ' ' || fu:words($v, $fu:UNCOMPARED) else ()))"/>
  </xsl:function>

  <!-- The same in the oldest tables, whose row has the reference of its parameter as it stands: the unit always. -->
  <xsl:function name="fu:beside-alone" as="xs:string">
    <xsl:param name="v" as="element()"/>
    <!-- A text beside a value in attributes can name its unit itself. -->
    <xsl:variable name="unit" select="if (fu:written($v) or normalize-space($v) = '') then fu:counted-unit($v) else ''"/>
    <!-- Another kind of result has the unprocessable words, and nothing beside them. -->
    <xsl:sequence select="if (normalize-space($v) = '' and fu:trim($v/@value) = '') then '' else (if ($unit != '') then ' ' || $unit else '')
        || (if (fu:own-apart($v)) then ' ' || fu:words($v, $fu:WORDS) else if (fu:other-reference($v)) then ' ' || fu:words($v, $fu:UNCOMPARED) else '')"/>
  </xsl:function>

  <!--
    Whether a result has a reference of its own that says something else than that of its parameter. These tables read
    only the latter, so the result is not compared with it and has no mark. Bounds written as a text are the same as
    bounds, two bounds that do not say so are inside, 3.50 is 3.5, and a unit that only one of the two has is no difference.
    A "text" counts only where there is no value, and with a digit in it; else it is a remark.
  -->
  <xsl:function name="fu:other-reference" as="xs:boolean">
    <xsl:param name="values" as="element()*"/>
    <xsl:variable name="result" select="fu:result($values)/.."/>
    <xsl:variable name="own" select="fu:said-reference($result)"/>
    <xsl:variable name="read" select="fu:said-reference($result/../../self::urn:observation)"/>
    <xsl:variable name="known" select="($result, $read/..)/urn:value/descendant-or-self::*/@unit/string()"/>
    <xsl:variable name="units" select="($own, $read) ! string-join(distinct-values(.//@unit[not(fu:no-unit(.))] ! fu:spelled(.)), '|')"/>
    <xsl:sequence select="exists($result/../../self::urn:observation) and exists($own) and fu:says($result/urn:value[fu:says(.)][1])
        and not(fu:says-stopped($result))
        and (string-join($own ! fu:reference-key(fu:without-unit(., $known)), '|') != string-join($read ! fu:reference-key(fu:without-unit(., $known)), '|')
          or count(distinct-values($units[. != ''])) gt 1 or fu:own-apart($result/urn:value))"/>
  </xsl:function>

  <!-- Whether the reference that a result has itself is in another unit than the result. The table does not show it. -->
  <xsl:function name="fu:own-apart" as="xs:boolean">
    <xsl:param name="values" as="element()*"/>
    <xsl:variable name="v" select="fu:result($values)"/>
    <xsl:variable name="own" select="$v/../self::urn:observation[../../self::urn:observation]/fu:said-reference(.)[self::urn:value]"/>
    <xsl:try select="some $reference in $own satisfies fu:other-units($reference, $v)">
      <!-- Two bounds in two units: that they are not those of the parameter is seen by the units. -->
      <xsl:catch errors="*:UNSAFE_FIDELITY" select="false()"/>
    </xsl:try>
  </xsl:function>

  <!--
    A reference written as "100 - 200 g/L" without the unit at its end, when that is one of these: the unit of its result
    or of the other reference. So it is the same as the bounds 100 and 200.
  -->
  <xsl:function name="fu:without-unit" as="element()">
    <xsl:param name="reference" as="element()"/>
    <xsl:param name="units" as="xs:string*"/>
    <xsl:variable name="text" select="if (empty($reference/*) and fu:trim($reference/@value) = '') then fu:trim(string($reference)) else ''"/>
    <xsl:variable name="unit" select="($units ! fu:trim(.)[not(matches(., '^[0-9.,]*$'))][ends-with($text, .)]
        [matches(substring($text, 1, string-length($text) - string-length(.)), if (matches(., '^[0-9]')) then '[0-9]\s+$' else '[0-9]\s*$')])[1]"/>
    <xsl:choose>
      <xsl:when test="exists($unit)">
        <value xmlns="urn:hl7-org:v3"><xsl:value-of select="fu:trim(substring($text, 1, string-length($text) - string-length($unit)))"/></value>
      </xsl:when>
      <xsl:otherwise><xsl:sequence select="$reference"/></xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <xsl:function name="fu:said-reference" as="element()*">
    <xsl:param name="holder" as="element()?"/>
    <xsl:variable name="ranges" select="$holder/urn:referenceRange/urn:observationRange"/>
    <xsl:sequence select="if (exists($ranges/urn:value[fu:says(.)])) then $ranges/urn:value[fu:says(.)] else $ranges/urn:text[matches(., '[0-9]')]"/>
  </xsl:function>

  <xsl:function name="fu:reference-key" as="xs:string">
    <xsl:param name="reference" as="element()"/>
    <xsl:variable name="bounds" select="fu:bounds($reference)"/>
    <xsl:sequence select="string-join(((if ($bounds) then $bounds else $reference/descendant-or-self::*)
        ! (let $n := fu:trim(@value) return (
          if ($n != '') then (if (. is $reference) then '' else local-name()) || (if ((@inclusive, if (../urn:low and ../urn:high) then 'true' else 'false')[1] = 'true') then '=' else ' ')
            || (if (fu:number($n)) then string(fu:decimal($n)) else $n) else (),
          (@code, @displayName) ! fu:trim(.))),
        if ($bounds) then () else lower-case(normalize-space($reference)))[. != ''], ';')"/>
  </xsl:function>

  <!--
    Whether the page may not show this reference: there are several, also when one of them has only another unit, or it is given
    in two ways at once, such as a text beside bounds, or it is half a ratio. Then its unit is not on the page either, and stands after the result.
  -->
  <xsl:function name="fu:gives-way" as="xs:boolean">
    <xsl:param name="reference" as="element()*"/>
    <xsl:variable name="said" select="$reference[fu:says(.)]"/>
    <xsl:sequence select="count($said) gt 1 or fu:several($reference) or exists($said[fu:half-ratio(.)]) or exists($said[normalize-space(.) != ''][descendant-or-self::*/@value])
        or count($said ! (urn:low/@value or urn:high/@value, exists(urn:numerator), exists(@displayName))[.]) gt 1"/>
  </xsl:function>

  <!--
    What sets a result of such a table apart from others with its reference: a unit that the reference does not have. One
    whose units cannot be read has a row of its own; what the row does with it is not decided here.
  -->
  <xsl:function name="fu:own-row" as="xs:string">
    <xsl:param name="analysis" as="element()"/>
    <xsl:variable name="ref" select="($analysis/urn:referenceRange/urn:observationRange/urn:value)[1]"/>
    <xsl:variable name="results" select="$analysis/urn:entryRelationship/urn:observation ! fu:result(urn:value)[fu:says(.)]"/>
    <xsl:try select="string-join(sort(distinct-values($results !
        (if (fu:other-units($ref, .)) then 'other ' || fu:spelled(fu:counted-unit(.))
        else if (fu:unit-of($ref) = '') then fu:spelled(fu:counted-unit(.)) else ''))), '|')">
      <!-- By what it says: 4.0 compares an analysis with a copy of it, which is another node. -->
      <xsl:catch errors="*:UNSAFE_FIDELITY" select="string-join($analysis/descendant::*/(@* | text()), '|')"/>
    </xsl:try>
  </xsl:function>

  <!-- The same in a table that compares: it only sets results without a reference apart, whose units differ. -->
  <xsl:function name="fu:unit-alone" as="xs:string">
    <xsl:param name="analysis" as="element()"/>
    <xsl:sequence select="if ($analysis/urn:referenceRange/urn:observationRange/urn:value ! fu:says(.) = true()) then '' else fu:own-row($analysis)"/>
  </xsl:function>

  <!-- ===== Which row a result has, and which has none ===== -->

  <!--
    An analysis or a parameter by its code and its name: one code with two names has two rows. White space and the case of
    a letter are no other name. Nothing without a code and a name.
  -->
  <xsl:function name="fu:named" as="xs:string?">
    <xsl:param name="codes" as="element()*"/>
    <xsl:sequence select="if ($codes/(@code, @displayName) ! fu:trim(.) != '')
        then string-join($codes ! (fu:trim(@code) || '#' || fu:name(.)), '|') else ()"/>
  </xsl:function>

  <xsl:function name="fu:name" as="xs:string">
    <xsl:param name="code" as="element()"/>
    <xsl:sequence select="lower-case(normalize-space(translate($code/@displayName, '&#xA0;', ' ')))"/>
  </xsl:function>

  <!-- The parameter of a result; "ANA" says that it has none, as no code does. -->
  <xsl:function name="fu:parameter" as="xs:string">
    <xsl:param name="codes" as="element()*"/>
    <xsl:sequence select="if ($codes/@code = 'ANA') then 'ANA' else (fu:named($codes), 'ANA')[1]"/>
  </xsl:function>

  <!-- The first of each name, in the order of the document. -->
  <xsl:function name="fu:firsts" as="element()*">
    <xsl:param name="holders" as="element()*"/>
    <xsl:for-each-group select="$holders" group-by="fu:named(urn:code)" collation="http://www.w3.org/2005/xpath-functions/collation/codepoint">
      <xsl:sequence select="."/>
    </xsl:for-each-group>
  </xsl:function>

  <!-- Whether a row cannot say whose results it has: two names at once, or none where others give its code a name. -->
  <xsl:function name="fu:name-in-doubt" as="xs:boolean">
    <xsl:param name="codes" as="element()*"/>
    <xsl:variable name="names" select="distinct-values($codes ! fu:name(.)[. != ''])"/>
    <xsl:sequence select="count($names) gt 1 or empty($names) and (some $code in $codes[@code] satisfies
        exists(($code/ancestor::urn:section[1], root($code))[1]//urn:code[@code = $code/@code]
            [local-name(..) = local-name($code/..)][fu:name(.) != '']))"/>
  </xsl:function>

  <!--
    The results that have no place in the table of these sections, each by its observation. A row reads those one level
    below the observations of an analysis. "by" says what the columns go by: the sample, the analysis, or nothing in a
    table without columns for dates, which also needs no code.
  -->
  <xsl:function name="fu:unplaced" as="element()*">
    <xsl:param name="sections" as="element()*"/>
    <xsl:param name="by" as="xs:string"/>
    <xsl:sequence select="fu:unread-by($sections, $by)[urn:value ! fu:says(.) = true()]"/>
  </xsl:function>

  <!--
    The same for a parameter that has a place for a result and nothing in it. A place that the row does read has the words in
    its cell.
  -->
  <xsl:function name="fu:unplaced-empty" as="element()*">
    <xsl:param name="sections" as="element()*"/>
    <xsl:param name="by" as="xs:string"/>
    <xsl:sequence select="fu:without-a-cell(fu:unread-by($sections, $by)[urn:value])"/>
  </xsl:function>
  <!-- Of these observations, which their table does not read, those of a parameter in which it reads no other place for a result. -->
  <xsl:function name="fu:without-a-cell" as="element()*">
    <xsl:param name="unread" as="element()*"/>
    <xsl:sequence select="$unread[empty((ancestor-or-self::urn:observation)[1]/descendant-or-self::urn:observation[urn:value] except $unread)]"/>
  </xsl:function>

  <!-- The observations of these sections that no row of such a table reads. -->
  <xsl:function name="fu:unread-by" as="element()*">
    <xsl:param name="sections" as="element()*"/>
    <xsl:param name="by" as="xs:string"/>
    <xsl:variable name="analyses" select="$sections/urn:entry/urn:procedure[$by = '' or exists(fu:named(urn:code))
        and exists(if ($by = 'sample') then fu:sampled(.) else urn:effectiveTime/@value ! fu:trim(.)[. != ''][not(fu:impossible(.))])]"/>
    <xsl:sequence select="$sections/urn:entry//urn:observation
        except $analyses/urn:entryRelationship/urn:observation/urn:entryRelationship/urn:observation"/>
  </xsl:function>

  <!--
    Of these observations, which their table does not read, those of a parameter that has no result at all, but a place for one with
    nothing in it. The row has an empty cell, so a line after the table says it: that nothing was recorded, or the words for a part
    when the document says more.
  -->
  <xsl:function name="fu:empty-lost" as="element()*">
    <xsl:param name="observations" as="element()*"/>
    <xsl:sequence select="$observations[fu:empty-result(urn:value)][empty(ancestor::urn:observation/urn:value)][not(fu:is-stopped(.) or fu:no-fact(.))]
        [empty((ancestor-or-self::urn:observation)[1]/descendant-or-self::urn:observation[urn:value ! fu:says(.) = true()])]"/>
  </xsl:function>
  <xsl:function name="fu:empty-parts" as="element()*">
    <xsl:param name="observations" as="element()*"/>
    <xsl:sequence select="fu:empty-lost($observations)[not(fu:not-recorded(urn:value))]"/>
  </xsl:function>
  <xsl:function name="fu:empty-lines" as="xs:string*">
    <xsl:param name="observations" as="element()*"/>
    <xsl:param name="by" as="xs:string"/>
    <xsl:sequence select="distinct-values(fu:empty-lost($observations)[fu:not-recorded(urn:value)] ! (fu:day-title(., $by) || fu:none(.)))"/>
  </xsl:function>

  <!-- ===== What is said of a result ===== -->

  <!--
    The lines after a table for each text of an analysis, a parameter or a result, which no such table shows: a remark such
    as "hemolysed" can say that the result beside it is worth nothing. A text without a value stands here too: nobody can say
    whether it is the result, so the cell has the words. One of a statement that is denied stays with that. "by" says what the
    columns go by, as in fu:unplaced.
  -->
  <xsl:function name="fu:remark-lines" as="xs:string*">
    <xsl:param name="sections" as="element()*"/>
    <xsl:param name="by" as="xs:string"/>
    <xsl:variable name="several" select="fu:several-days($sections, $by)"/>
    <xsl:sequence select="distinct-values($sections/urn:entry//(urn:procedure | urn:observation)/urn:text[not(fu:no-fact(..))]
        ! (let $said := fu:spaced(.) return if ($said = '') then () else fu:day-title(.., $by, $several) || $said))"/>
  </xsl:function>

  <!--
    The names before such a line. When these sections have the same names more than once, the line also says of which day it
    is, or it could be read of the other result: "Panel: Sodium (02.04.2020 08:00): ".
  -->
  <xsl:function name="fu:day-title" as="xs:string">
    <xsl:param name="holder" as="element()"/>
    <xsl:param name="by" as="xs:string"/>
    <xsl:sequence select="fu:day-title($holder, $by, fu:several-days(root($holder)//urn:section[urn:code/@code = $holder/ancestor::urn:section/urn:code/@code], $by))"/>
  </xsl:function>
  <xsl:function name="fu:day-title" as="xs:string">
    <xsl:param name="holder" as="element()"/>
    <xsl:param name="by" as="xs:string"/>
    <xsl:param name="several" as="xs:string*"/>
    <xsl:variable name="title" select="fu:title($holder)"/>
    <xsl:sequence select="if ($title = $several) then normalize-space(replace($title, ': $', '') || ' (' || fu:day($holder, $by) || ')') || ': ' else $title"/>
  </xsl:function>

  <!-- The names that stand more than once in these sections: in two analyses or parameters, or in one with two times. -->
  <xsl:function name="fu:several-days" as="xs:string*">
    <xsl:param name="sections" as="element()*"/>
    <xsl:param name="by" as="xs:string"/>
    <xsl:for-each-group select="$sections/urn:entry//(urn:procedure | urn:observation)" group-by="fu:title(.)" collation="http://www.w3.org/2005/xpath-functions/collation/codepoint">
      <xsl:if test="count(current-group()[empty(ancestor::* intersect current-group())]) gt 1 or count(distinct-values(current-group() ! fu:day(., $by))) gt 1">
        <xsl:sequence select="current-grouping-key()"/>
      </xsl:if>
    </xsl:for-each-group>
  </xsl:function>

  <!--
    The time of a result as the column of its table has it: that of the sample, or that of the analysis. In the other tables
    that of the result itself, else the nearest there is. The date of the document, which the oldest documents get there, is not
    the time of a result.
  -->
  <xsl:function name="fu:day" as="xs:string">
    <xsl:param name="holder" as="element()"/>
    <xsl:param name="by" as="xs:string"/>
    <xsl:variable name="round" select="$holder/ancestor-or-self::*[ancestor::urn:entry]"/>
    <xsl:variable name="samples" select="reverse($round) ! ext:specimen/ext:productOf/ext:process/ext:effectiveTime"/>
    <xsl:variable name="times" as="element()*" select="if ($by = 'sample') then ($samples, reverse($round) ! urn:effectiveTime)
        else if ($by = 'analysis') then ($round[self::urn:procedure][1]/urn:effectiveTime, reverse($round) ! urn:effectiveTime, $samples)
        else ($holder/urn:effectiveTime, $holder//urn:observation/urn:effectiveTime, reverse($round) ! urn:effectiveTime, $samples)"/>
    <xsl:sequence select="($times[fu:has-time(.)][not(@fu:of-the-document)][1] ! string-join((@value, *[local-name() = ('low', 'high')]/@value) ! fu:trim(.)[. != ''] ! fu:day-written(.), ' - '), fu:words($holder, $fu:UNDATED))[1]"/>
  </xsl:function>
  <xsl:function name="fu:day-written" as="xs:string">
    <xsl:param name="time" as="xs:string"/>
    <xsl:sequence select="if (not(matches($time, '^[0-9]{8}')) or fu:impossible($time)) then $time
        else replace($time, '^(....)(..)(..).*$', '$3.$2.$1') || string-join(let $clock := replace($time, '^[0-9]{8}([0-9]*).*$', '$1') return for $at in (1, 3, 5[substring($clock, 5, 2) != '00']) return substring($clock, $at, 2)[string-length(.) = 2], ':') ! (if (. = '') then '' else ' ' || .)"/>
  </xsl:function>
  <!-- Those with a text that refers to nothing the page could show. -->
  <xsl:function name="fu:lost-texts" as="element()*">
    <xsl:param name="sections" as="element()*"/>
    <xsl:sequence select="$sections/urn:entry//(urn:procedure | urn:observation)[not(fu:no-fact(.))][urn:text ! fs:points-nowhere(.) = true()]"/>
  </xsl:function>

  <!-- ===== What was stopped ===== -->

  <!--
    Whether the word stands in place of the value of a result (product owner, 2026-12-24): the renderer writes it there
    before the page is drawn. Such a result is not compared with its reference. The status counts as well: the document
    itself can write the word as the text of a finished result, which no line would name otherwise.
  -->
  <xsl:function name="fu:says-stopped" as="xs:boolean">
    <xsl:param name="result" as="element()*"/>
    <xsl:sequence select="$result[fu:is-stopped(.)]/urn:value ! (fu:trim(.) = fs:word($fu:STOPPED, .)) = true()"/>
  </xsl:function>

  <!--
    Whether a result was stopped, by its own status or that of its parameter; that of an analysis counts for its own result
    alone. The renderer goes by the same.
  -->
  <xsl:function name="fu:is-stopped" as="xs:boolean">
    <xsl:param name="result" as="element()"/>
    <xsl:sequence select="exists($result/ancestor-or-self::urn:observation[fu:stopped(.)
        or urn:code/@code = 'ANA' and empty(fu:sample-name(.)) and ../../self::urn:procedure[fu:stopped(.)]])"/>
  </xsl:function>

  <!--
    The lines after a table for each analysis, parameter or result that was stopped and does not say so in a row. "lost"
    are the results without a place in the table. The results of a stopped analysis stay in their rows.
  -->
  <xsl:function name="fu:stopped-lines" as="xs:string*">
    <xsl:param name="sections" as="element()*"/>
    <xsl:param name="lost" as="element()*"/>
    <xsl:sequence select="distinct-values($sections/urn:entry//(urn:procedure | urn:observation)[fu:stopped(.)][not(fu:no-fact(.))]
        [not(fu:says-stopped((if (self::urn:procedure) then urn:entryRelationship/urn:observation[urn:code/@code = 'ANA'][empty(fu:sample-name(.))] else .)
          /(. | urn:entryRelationship/urn:observation) except $lost))]
        ! (fu:title(.) || fs:word(if (fu:beside-finished(., $sections)) then $fu:ANOTHER else $fu:STOPPED, .)))"/>
  </xsl:function>

  <!--
    Whether these sections have a finished result of the same name elsewhere, which the line would seem to call stopped:
    of that result, or of an analysis or a parameter round it, since a panel that was stopped can be done again. The
    finished parameters of the stopped analysis itself do not count; they have names of their own. What is planned, or stands
    in something planned, is not finished either, although it can have a value.
  -->
  <xsl:function name="fu:beside-finished" as="xs:boolean">
    <xsl:param name="holder" as="element()"/>
    <xsl:param name="sections" as="element()*"/>
    <xsl:sequence select="$sections/urn:entry//urn:observation[urn:value ! fu:says(.) = true()]
        [not(fu:no-fact(.))]
        [empty(ancestor::* intersect $holder)]
        [not(fu:is-stopped(.))]
        [empty((ancestor-or-self::urn:procedure | ancestor-or-self::urn:observation)[fu:planned(.)])]
        /(ancestor-or-self::urn:procedure | ancestor-or-self::urn:observation)[not(fu:stopped(.))] ! fu:title(.) = fu:title($holder)"/>
  </xsl:function>

  <xsl:function name="fu:planned" as="xs:boolean">
    <xsl:param name="holder" as="element()"/>
    <xsl:sequence select="not(lower-case(replace($holder/@moodCode, '[\s\p{Z}\p{Cf}]', '')) = ('', 'evn')) or fs:status($holder) = 'new'"/>
  </xsl:function>

  <xsl:function name="fu:stopped" as="xs:boolean">
    <xsl:param name="holder" as="element()"/>
    <xsl:sequence select="$holder/urn:statusCode/@code ! lower-case(replace(., '[\s\p{Z}\p{Cf}]', '')) = 'aborted'"/>
  </xsl:function>

  <xsl:function name="fu:sample-name" as="attribute()*">
    <xsl:param name="holder" as="element()"/>
    <xsl:sequence select="$holder/urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code/@displayName[normalize-space(.) != '']"/>
  </xsl:function>

  <!-- ===== Results that the table of the narrative does not have ===== -->

  <!--
    The oldest referrals show the table of the narrative and never look at the results themselves (rule 21). These are the
    analyses, one of each name, of which that table has nothing: no name and no value of any of their results. So are those
    with a result that is no fact (rule 32): the table is a text and can show it like a valid one.
  -->
  <xsl:function name="fu:narrative-lost" as="element()*">
    <xsl:param name="sections" as="element()*"/>
    <xsl:variable name="rows" select="fu:printed($sections)"/>
    <xsl:variable name="missing" select="fu:narrative-missing($sections, $rows)"/>
    <xsl:for-each-group select="$missing[fu:no-fact(.)]/fu:analysis(.) | $missing/fu:analysis(.)[fu:nowhere(., $rows)]" group-by="fu:withdrawn-title(.)">
      <xsl:sequence select="."/>
    </xsl:for-each-group>
  </xsl:function>

  <!-- Whether another result is not certain to stand in that table: its name is there, or its value. -->
  <xsl:function name="fu:narrative-unsure" as="xs:boolean">
    <xsl:param name="sections" as="element()*"/>
    <xsl:variable name="rows" select="fu:printed($sections)"/>
    <xsl:sequence select="exists(fu:narrative-missing($sections, $rows)[not(fu:no-fact(.))]/fu:analysis(.)[not(fu:nowhere(., $rows))])"/>
  </xsl:function>

  <!-- Whether a result, or what it stands in, is denied, cancelled or not known. -->
  <xsl:function name="fu:no-fact" as="xs:boolean">
    <xsl:param name="result" as="element()"/>
    <xsl:sequence select="exists($result/(ancestor-or-self::* | urn:value)/@verdict:verdict)"/>
  </xsl:function>

  <!-- A function, because the page can name no variable of a module. -->
  <xsl:function name="fu:narrative-line" as="xs:string">
    <xsl:param name="section" as="element()"/>
    <xsl:sequence select="fu:words($section, $fu:MORE)"/>
  </xsl:function>

  <!--
    The results without a place of their own in the rows of the table. One stands there when a row has the names of its
    analysis and its parameter, and its value outside the column of the references. Two alike need two places.
  -->
  <xsl:function name="fu:narrative-missing" as="element()*">
    <xsl:param name="sections" as="element()*"/>
    <xsl:param name="rows" as="map(*)*"/>
    <xsl:for-each-group select="$sections/urn:entry//urn:observation[urn:value ! fu:says(.) = true()]"
        group-by="string-join((fu:names(fu:analysis(.)), '#', fu:names(fu:holder(.)), '#', fu:tokens(.)), '|')"
        collation="http://www.w3.org/2005/xpath-functions/collation/codepoint">
      <xsl:variable name="analysis" select="fu:names(fu:analysis(.))"/>
      <xsl:variable name="names" select="fu:names(fu:holder(.))"/>
      <xsl:variable name="tokens" select="fu:tokens(.)"/>
      <xsl:variable name="places" select="$rows[fu:reads(?texts, $analysis) and fu:reads(?texts, $names)][?known or empty(current-group()/ancestor-or-self::*/urn:referenceRange)]
          ! ?values[not(fu:reads(., ($analysis, $names)))][every $token in $tokens satisfies fu:has-token(., $token)]"/>
      <xsl:if test="count($places) lt count(current-group())"><xsl:sequence select="current-group()"/></xsl:if>
    </xsl:for-each-group>
  </xsl:function>

  <xsl:function name="fu:nowhere" as="xs:boolean">
    <xsl:param name="analysis" as="element()"/>
    <xsl:param name="rows" as="map(*)*"/>
    <xsl:variable name="texts" select="distinct-values($rows ! ?texts)"/>
    <xsl:variable name="results" select="$analysis/descendant-or-self::urn:observation[urn:value ! fu:says(.) = true()]"/>
    <xsl:variable name="names" select="distinct-values(($analysis, $results ! fu:holder(.)) ! fu:names(.))"/>
    <xsl:sequence select="not(some $text in $texts satisfies ((some $name in $names satisfies (contains($text, $name) or fu:reads($text, $name)))
        or (some $result in $results satisfies (every $token in fu:tokens($result) satisfies fu:has-token($text, $token)))))"/>
  </xsl:function>

  <!-- The analysis of a result, or the result itself when it stands in none. -->
  <xsl:function name="fu:analysis" as="element()">
    <xsl:param name="result" as="element()"/>
    <xsl:sequence select="($result/ancestor::urn:procedure[last()], $result)[1]"/>
  </xsl:function>

  <!-- What names a result: its observation, or the nearest one round it that has a name. -->
  <xsl:function name="fu:holder" as="element()">
    <xsl:param name="result" as="element()"/>
    <xsl:sequence select="($result/ancestor-or-self::*[ancestor::urn:entry][exists(fu:names(.))][1], $result)[1]"/>
  </xsl:function>

  <xsl:function name="fu:names" as="xs:string*">
    <xsl:param name="holder" as="element()"/>
    <xsl:sequence select="distinct-values($holder/(urn:code[not(@code = 'ANA')] | urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code)
        /(. | urn:translation)/(@displayName, @code) ! fu:folded(.)[. != ''])"/>
  </xsl:function>

  <!-- What a reader must find of a result: its number, its text, its name, or both of its bounds. -->
  <xsl:function name="fu:tokens" as="xs:string*">
    <xsl:param name="result" as="element()"/>
    <xsl:sequence select="($result/urn:value[fu:says(.)] except fu:unit-holders($result)) ! (
        if (fu:trim(@value) != '') then @value
        else if (urn:numerator and urn:denominator) then urn:numerator/@value || ':' || urn:denominator/@value
        else if (count((urn:low, urn:high)/@value) = 1) then (urn:low, urn:high)[@value]
            ! ((if (self::urn:low) then '>' else '&lt;') || (if (@inclusive = 'true') then '=' else '') || fu:trim(@value))
        else if (*/@value) then */@value
        else if (normalize-space(.) != '') then string(.)
        else (@displayName, @code)[fu:trim(.) != ''][1]) ! fu:folded(.)"/>
  </xsl:function>

  <!-- A text without the differences that say nothing: case, spaces, a comma for a point, and 5.0 for 5. -->
  <xsl:function name="fu:folded" as="xs:string">
    <xsl:param name="text" as="item()?"/>
    <xsl:variable name="plain" select="replace(lower-case(normalize-space(translate(string($text), '&#xA0;', ' '))), '([0-9]),([0-9])', '$1.$2')"/>
    <xsl:variable name="short" select="replace(replace($plain, '(\.[0-9]*[1-9])0+($|[^0-9.])', '$1$2'), '\.0+($|[^0-9.])', '$1')"/>
    <xsl:sequence select="replace(replace(replace($short, '≤', '&lt;='), '≥', '>='), '([&lt;>=])\s+', '$1')"/>
  </xsl:function>

  <!-- Whether a value stands in a text by itself: 5 does in "12:31 - 5 g/l", and not in "15", "&lt;5", "1:5" or "5.5". -->
  <xsl:function name="fu:has-token" as="xs:boolean">
    <xsl:param name="text" as="xs:string"/>
    <xsl:param name="token" as="xs:string"/>
    <xsl:sequence select="matches($text, '(^|[\s(;])' || replace($token, '([\\.\[\](){}^$|?*+\-])', '\\$1') || '[.,;)]?($|[\s%(])')"/>
  </xsl:function>

  <!--
    The rows of the narrative as the page prints them, each with the texts of its cells, those that hold a value, and
    whether the table says which column has the references. A cell of several rows counts in each of them.
  -->
  <xsl:function name="fu:printed" as="map(*)*">
    <xsl:param name="sections" as="element()*"/>
    <xsl:for-each select="$sections/urn:text/urn:table">
      <xsl:variable name="heads" select="urn:thead/urn:tr ! fu:columns(urn:th, map{})"/>
      <xsl:variable name="references" select="distinct-values($heads ! (for $c in map:keys(.) return $c[matches(fu:folded($heads($c)), 'referen|norm')]))"/>
      <xsl:for-each select="urn:tbody">
        <xsl:iterate select="urn:tr">
          <xsl:param name="above" as="map(xs:integer, element())" select="map{}"/>
          <xsl:variable name="row" select="position()"/>
          <xsl:variable name="cells" select="fu:columns(urn:td, $above)"/>
          <xsl:sequence select="map{
              'texts': map:keys($cells) ! fu:cell($cells(.)),
              'values': map:keys($cells)[not(. = $references)] ! fu:cell($cells(.)),
              'known': exists($references)}"/>
          <xsl:next-iteration>
            <xsl:with-param name="above" select="map:merge(map:keys($cells)
                ! (let $cell := $cells(.), $from := count($cell/../preceding-sibling::urn:tr) + 1
                   return if ($from + fu:span($cell/@rowspan) - 1 gt $row) then map{.: $cell} else ()))"/>
          </xsl:next-iteration>
        </xsl:iterate>
      </xsl:for-each>
    </xsl:for-each>
  </xsl:function>

  <!-- The cells of a row by their column, after those that reach down into it. -->
  <xsl:function name="fu:columns" as="map(xs:integer, element())">
    <xsl:param name="cells" as="element()*"/>
    <xsl:param name="above" as="map(xs:integer, element())"/>
    <xsl:sequence select="fold-left($cells, map{'at': 1, 'cells': $above}, function($done, $cell) {
        let $free := (($done?at to $done?at + map:size($above))[not(map:contains($above, .))])[1]
        return map{'at': $free + fu:span($cell/@colspan), 'cells': map:put($done?cells, $free, $cell)}})?cells"/>
  </xsl:function>

  <xsl:function name="fu:span" as="xs:integer">
    <xsl:param name="span" as="item()?"/>
    <xsl:sequence select="if (matches(string($span), '^\s*[1-9][0-9]{0,3}\s*$')) then xs:integer(string($span)) else 1"/>
  </xsl:function>

  <!-- What the page writes of a cell: of one with a list its items alone. -->
  <xsl:function name="fu:cell" as="xs:string*">
    <xsl:param name="cell" as="element()"/>
    <xsl:sequence select="(if ($cell/urn:list and not($cell/@rowspan)) then $cell/urn:list/urn:item else $cell) ! fu:folded(fu:unsigned(.))[. != '']"/>
  </xsl:function>

  <!--
    The words of a cell without the signs of the renderer for the end of a line and for a raised or lowered character
    (rule 33). Which digit was raised a stylesheet cannot tell: U+FFFC stands for it, and fu:reads takes any digit there.
  -->
  <xsl:function name="fu:unsigned" as="xs:string">
    <xsl:param name="cell" as="element()"/>
    <xsl:value-of separator="">
      <xsl:for-each select="$cell//text()">
        <xsl:variable name="mark" select="ancestor::*[self::urn:sup or self::urn:sub][1]"/>
        <xsl:variable name="goes-on" select="$mark/preceding-sibling::node()[1][self::text()][matches(., '\p{Co}$')]"/>
        <xsl:sequence select="
            if ($mark) then replace(if ($goes-on) then replace(., '^\p{Co}', '') else ., '\p{Co}', '&#xFFFC;')
            else replace(if (following-sibling::node()[1][self::urn:sup or self::urn:sub]) then replace(., '\p{Co}$', '') else ., '\p{Co}', ' ')"/>
      </xsl:for-each>
    </xsl:value-of>
  </xsl:function>

  <!-- Whether one of the texts is one of the names, a raised or lowered digit being any. -->
  <xsl:function name="fu:reads" as="xs:boolean">
    <xsl:param name="texts" as="xs:string*"/>
    <xsl:param name="names" as="xs:string*"/>
    <xsl:sequence select="$texts = $names or (some $text in $texts[contains(., '&#xFFFC;')], $name in $names satisfies
        matches($name, '^' || replace(replace($text, '([\\.\[\](){}^$|?*+\-])', '\\$1'), '&#xFFFC;', '[0-9+\\-&#x2212;]') || '$'))"/>
  </xsl:function>

  <!-- The times of the samples that an analysis or a part of it has itself. -->
  <xsl:function name="fu:sampled" as="xs:string*">
    <xsl:param name="holder" as="element()?"/>
    <xsl:sequence select="distinct-values($holder/ext:specimen/ext:productOf/ext:process/ext:effectiveTime ! fu:moment(.))"/>
  </xsl:function>

  <!--
    The time that a sample was taken. One that took a while has the day alone when it began and ended on that day; when
    it did not, or when an end is missing or is no date, nobody can tell its day, and it has none. So it is for a day that
    no calendar has, as 20149999.
  -->
  <xsl:function name="fu:moment" as="xs:string?">
    <xsl:param name="time" as="element()"/>
    <xsl:variable name="days" select="($time/(urn:low | ext:low)[1], $time/(urn:high | ext:high)[1]) ! fu:trim(@value)[matches(., '^[0-9]{8}')][not(fu:impossible(.))] ! substring(., 1, 8)"/>
    <xsl:sequence select="if (fu:trim($time/@value) != '') then fu:trim($time/@value)[not(fu:impossible(.))]
        else if (count($days) = 2 and $days[1] = $days[2]) then $days[1] else ()"/>
  </xsl:function>

  <!-- Whether a time names a day, and no calendar has it. A shorter time, as a month, is not judged here. -->
  <xsl:function name="fu:impossible" as="xs:boolean">
    <xsl:param name="time" as="xs:string"/>
    <xsl:variable name="day" select="substring(normalize-space($time), 1, 8)"/>
    <xsl:sequence select="matches($day, '^[0-9]{8}$') and not(replace($day, '^(....)(..)(..)$', '$1-$2-$3') castable as xs:date)"/>
  </xsl:function>

  <!--
    The document that a table for the oldest documents or answers is drawn from (rule 26; decided by the owner,
    2026-12-23). A result without any time has the date of the document there, because such a table has no place for one
    without a time. 'result' says that the table goes by the time of the result, else by that of the analysis. The
    document itself, when every result has a time or when the document has no date that a calendar has.
  -->
  <xsl:function name="fu:dated" as="element()">
    <xsl:param name="document" as="element()"/>
    <xsl:param name="result" as="xs:boolean"/>
    <xsl:variable name="day" select="substring(fu:trim(string($document/urn:effectiveTime[1]/@value)), 1, 8)"/>
    <xsl:variable name="holders" select="$document//urn:entry/urn:procedure//urn:observation[urn:value ! fu:says(.) = true()]
        [every $e in ancestor::*[ancestor::urn:procedure] satisfies $e[self::urn:entryRelationship or self::urn:observation]]"/>
    <xsl:variable name="timeless" as="element()*" select="if (not(matches($day, '^[0-9]{8}$')) or fu:impossible($day)) then ()
        else if ($result) then $holders[not(fu:timed(.))]
        else $holders/ancestor::urn:procedure[empty(.//(urn:effectiveTime | ext:effectiveTime)[fu:has-time(.)])]"/>
    <xsl:choose>
      <xsl:when test="empty($timeless)"><xsl:sequence select="$document"/></xsl:when>
      <xsl:otherwise>
        <xsl:variable name="copy" as="document-node()">
          <xsl:document>
            <xsl:sequence select="fu:dated-copy($document, $timeless, $day)"/>
          </xsl:document>
        </xsl:variable>
        <xsl:sequence select="$copy/*"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <!--
    A copy in which these observations or analyses have this day, in place of a time that says nothing. Only what is
    round one of them is written again.
  -->
  <xsl:function name="fu:dated-copy" as="node()">
    <xsl:param name="node" as="node()"/>
    <xsl:param name="timeless" as="element()*"/>
    <xsl:param name="day" as="xs:string"/>
    <xsl:variable name="dated" select="exists($node intersect $timeless)"/>
    <xsl:variable name="time" as="element()"><effectiveTime xmlns="urn:hl7-org:v3" value="{$day}" fu:of-the-document="true"/></xsl:variable>
    <xsl:variable name="inside" as="node()*" select="if (empty($node/descendant-or-self::* intersect $timeless)) then ()
        else ($node/@*, $time[$dated], $node/node()[not($dated and self::urn:effectiveTime)] ! fu:dated-copy(., $timeless, $day))"/>
    <xsl:choose>
      <xsl:when test="empty($inside)"><xsl:sequence select="$node"/></xsl:when>
      <xsl:otherwise>
        <xsl:for-each select="$node"><xsl:choose>
          <xsl:when test="self::urn:ClinicalDocument"><ClinicalDocument xmlns="urn:hl7-org:v3"><xsl:sequence select="$inside"/></ClinicalDocument></xsl:when>
          <xsl:when test="self::urn:component"><component xmlns="urn:hl7-org:v3"><xsl:sequence select="$inside"/></component></xsl:when>
          <xsl:when test="self::urn:structuredBody"><structuredBody xmlns="urn:hl7-org:v3"><xsl:sequence select="$inside"/></structuredBody></xsl:when>
          <xsl:when test="self::urn:section"><section xmlns="urn:hl7-org:v3"><xsl:sequence select="$inside"/></section></xsl:when>
          <xsl:when test="self::urn:entry"><entry xmlns="urn:hl7-org:v3"><xsl:sequence select="$inside"/></entry></xsl:when>
          <xsl:when test="self::urn:procedure"><procedure xmlns="urn:hl7-org:v3"><xsl:sequence select="$inside"/></procedure></xsl:when>
          <xsl:when test="self::urn:entryRelationship"><entryRelationship xmlns="urn:hl7-org:v3"><xsl:sequence select="$inside"/></entryRelationship></xsl:when>
          <xsl:when test="self::urn:observation"><observation xmlns="urn:hl7-org:v3"><xsl:sequence select="$inside"/></observation></xsl:when>
        </xsl:choose></xsl:for-each>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <!--
    The line after the table for each of these results that stands there under the date of the document. Without it the
    reader would take that day for the day of the sample.
  -->
  <xsl:function name="fu:dated-lines" as="xs:string*">
    <xsl:param name="results" as="element()*"/>
    <xsl:sequence select="distinct-values($results[urn:value ! fu:says(.) = true()][ancestor-or-self::*/urn:effectiveTime/@fu:of-the-document]
        ! (fu:title(.) || fu:words(., $fu:DATED)))"/>
  </xsl:function>

  <!--
    Whether the cell of this time has several results of the analysis, or of its parameter, and one of them stands there
    under the date of the document.
  -->
  <xsl:function name="fu:undated-meets" as="xs:boolean">
    <xsl:param name="sections" as="element()*"/>
    <xsl:param name="analysis" as="item()*"/>
    <xsl:param name="parameter" as="item()*"/>
    <xsl:param name="time" as="item()*"/>
    <xsl:variable name="results" select="$sections/urn:entry/urn:procedure[urn:code/@code = $analysis][urn:effectiveTime/@value = $time]
        /urn:entryRelationship/urn:observation[urn:value ! fu:says(.) = true()]
        [empty($parameter) or urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code/@code = $parameter]"/>
    <xsl:sequence select="count($results) gt 1 and exists($results/../../urn:effectiveTime/@fu:of-the-document)"/>
  </xsl:function>

  <!-- Whether a result has a time: its own, or that of an analysis round it or of a sample of one of these. -->
  <xsl:function name="fu:timed" as="xs:boolean">
    <xsl:param name="holder" as="element()"/>
    <xsl:sequence select="exists($holder/ancestor-or-self::*[ancestor::urn:entry]
        /(urn:effectiveTime | (urn:specimen | ext:specimen)//(urn:effectiveTime | ext:effectiveTime))[fu:has-time(.)])"/>
  </xsl:function>

  <xsl:function name="fu:has-time" as="xs:boolean">
    <xsl:param name="time" as="element()"/>
    <xsl:sequence select="$time/descendant-or-self::*/@value ! fu:trim(.) != ''"/>
  </xsl:function>

  <!-- Whether a sample of an analysis or of a part has a time and nobody can tell its day. -->
  <xsl:function name="fu:no-day" as="xs:boolean">
    <xsl:param name="holder" as="element()?"/>
    <xsl:sequence select="exists($holder/ext:specimen/ext:productOf/ext:process/ext:effectiveTime[empty(fu:moment(.))][(@value, */@value) ! fu:trim(.) != ''])"/>
  </xsl:function>

  <!--
    Whether these results stand under a date that need not be theirs, in a table with a column for each sample: their
    analysis has samples of two times, or a part round them has one of another time or of a time without a day.
  -->
  <xsl:function name="fu:date-in-doubt" as="xs:boolean">
    <xsl:param name="values" as="element()*"/>
    <xsl:sequence select="some $v in $values satisfies (let $analysis := $v/ancestor::urn:procedure[1],
        $times := fu:sampled($analysis), $parts := $v/ancestor::*[ancestor::*[. is $analysis]]
        return count($times) gt 1 or ($parts ! fu:sampled(.))[not(. = $times)] != '' or ($analysis, $parts) ! fu:no-day(.) = true())"/>
  </xsl:function>

  <!--
    What stands before the words for a result without a place: the names of its analysis and its parameter. One without a name
    has its code, or the words when it has none either: the line would speak of the whole analysis.
  -->
  <xsl:function name="fu:title" as="xs:string">
    <xsl:param name="result" as="element()"/>
    <xsl:variable name="names" select="$result/ancestor-or-self::*[ancestor::urn:entry]
        ! (let $own := urn:code[not(@code = 'ANA')]/@displayName[fu:trim(.) != '']
           return if ($own) then $own else if (fu:sample-name(.)) then fu:sample-name(.) else if (urn:code/@code[fu:trim(.) != '']) then urn:code[1][not(@code = 'ANA')]/@code
             else if (self::urn:observation[empty(ancestor::urn:observation)]) then fu:words(., $fu:NAMELESS) else ())
        ! fu:trim(.)[. != '']"/>
    <xsl:sequence select="string-join(distinct-values($names) ! (. || ': '))"/>
  </xsl:function>

  <!--
    The same for an analysis that is withdrawn itself. The renderer has put its sign before each of the names, which would
    make the whole line give way; here the names stay and only the words follow them.
  -->
  <xsl:function name="fu:withdrawn-title" as="xs:string">
    <xsl:param name="result" as="element()"/>
    <xsl:sequence select="replace(fu:title($result), '\p{Co}', '')"/>
  </xsl:function>

  <!-- The unit of a result that holds a number; a name or a word has none to show. -->
  <xsl:function name="fu:counted-unit" as="xs:string">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="if (fu:measured($v) or fu:plain($v) or fu:unread($v)) then fu:unit-of($v) else ''"/>
  </xsl:function>

  <xsl:function name="fu:words" as="xs:string">
    <xsl:param name="in" as="node()"/>
    <xsl:param name="words" as="map(xs:string, xs:string)"/>
    <xsl:sequence select="($words($fu:language), $words('EST'))[1]"/>
  </xsl:function>

  <!--
    The unit after a reference: as published where it stands on the value itself. The page shows none that stands on
    the bounds; it is added when a result has a unit that is written otherwise, or when the two bounds differ.
  -->
  <xsl:function name="fu:reference-unit" as="xs:string">
    <xsl:param name="ref" as="element()*"/>
    <xsl:param name="results" as="element()*"/>
    <!-- The cell shows the range that says something: the unit of an empty one beside it is not on the page. -->
    <xsl:variable name="ref" select="fu:telling($ref)"/>
    <xsl:variable name="published" select="string(($ref/@unit)[1])"/>
    <xsl:variable name="unit" select="fu:unit-of($ref[1])"/>
    <xsl:sequence select="if (fu:each-bound($ref[1])) then fu:ends($ref[1])[last()]
        else if (not(fu:no-unit($published)) or $unit = '' or (every $said in $results[fu:says(.)][not(fu:says-stopped(..))] satisfies fu:unit-of($said) = $unit)) then $published
        else $unit"/>
  </xsl:function>

  <!-- What stands after the lower of two bounds whose units are not written alike. -->
  <xsl:function name="fu:low-unit" as="xs:string">
    <xsl:param name="ref" as="element()*"/>
    <xsl:sequence select="if (fu:each-bound($ref[1])) then ' ' || fu:ends($ref[1])[1] else ''"/>
  </xsl:function>

  <xsl:function name="fu:each-bound" as="xs:boolean">
    <xsl:param name="ref" as="element()?"/>
    <xsl:sequence select="exists($ref/urn:low/@value[normalize-space(.)]) and exists($ref/urn:high/@value[normalize-space(.)]) and count(distinct-values(fu:ends($ref))) gt 1"/>
  </xsl:function>

  <!-- ===== The unit of a value ===== -->

  <!--
    The first of these values that is a result. A result written as text has its unit in a second value, as in the
    published samples: <value xsi:type="ED">21.0</value><value xsi:type="PQ" unit="%"/>. That one is no result, nor is it
    beside a number without a unit.
  -->
  <xsl:function name="fu:result" as="element()?">
    <xsl:param name="values" as="element()*"/>
    <!-- One that says nothing must not hide the one after it. -->
    <xsl:variable name="results" select="$values except $values/.. ! fu:unit-holders(.)"/>
    <xsl:sequence select="($results[fu:says(.)], $results)[1]"/>
  </xsl:function>

  <!--
    Whether the document has a place for a result here and nothing in it: a number, a bound, a text or a code that is empty
    or only says why it is not known. An empty cell reads as if there were no such result. A value beside one that says
    something is not asked, nor is a result that was stopped, which says so itself.
  -->
  <xsl:function name="fu:empty-result" as="xs:boolean">
    <xsl:param name="values" as="element()*"/>
    <xsl:sequence select="exists($values) and not($values ! fu:says(.) = true()) and not($values/.. ! fu:says-stopped(.) = true())"/>
  </xsl:function>

  <!--
    Whether it is certain that nothing was recorded, where the cell of these values has nothing to show. A reason such as "a
    trace" or "withheld" says more than that, a text beside the value is not in the cell, and what the same parameter has on
    another level, a result, a text or such a reason, has no place on the page.
  -->
  <xsl:function name="fu:not-recorded" as="xs:boolean">
    <xsl:param name="values" as="element()*"/>
    <xsl:variable name="levels" select="$values/.. ! count(ancestor::urn:observation)"/>
    <xsl:sequence select="fu:says-unknown($values) and not($values/../urn:text ! fs:has-text(.) = true())
        and empty($values/ancestor::urn:observation[not(ancestor::urn:observation)]/descendant-or-self::urn:observation
          [not(count(ancestor::urn:observation) = $levels)][fu:says-more(urn:value)])"/>
  </xsl:function>

  <!-- Whether these values of one observation, or the text beside them, say anything but that nothing is known. -->
  <xsl:function name="fu:says-more" as="xs:boolean">
    <xsl:param name="values" as="element()*"/>
    <xsl:sequence select="$values ! fu:says(.) = true() or not(fu:says-unknown($values)) or $values/../urn:text ! fs:has-text(.) = true()"/>
  </xsl:function>

  <!-- Whether the reasons why these are empty, if they have any, say no more than that nothing is known. -->
  <xsl:function name="fu:says-unknown" as="xs:boolean">
    <xsl:param name="values" as="element()*"/>
    <xsl:sequence select="empty($values/descendant-or-self::*/@nullFlavor/upper-case(normalize-space(.))[not(. = ('', 'NI', 'UNK', 'NASK', 'ASKU', 'NAV', 'NA'))])"/>
  </xsl:function>

  <!--
    Whether a result is a ratio of which no page can write the whole: a number in one of its parts alone, or a number in the
    one and a bound in the other. The tables leave such a cell empty, or write "<=1:", which reads as another result.
  -->
  <xsl:function name="fu:half-result" as="xs:boolean">
    <xsl:param name="values" as="element()*"/>
    <xsl:variable name="v" select="$values[fu:says(.)]"/>
    <xsl:variable name="parts" select="$v/(urn:numerator, urn:denominator)"/>
    <xsl:sequence select="count($v) = 1 and exists($parts) and not(($v/(@value, @code, @displayName, urn:low/@value, urn:high/@value), $v) ! normalize-space(.) != '')
        and count($parts[normalize-space(@value) != '']) lt 2
        and (every $side in ('low', 'high') satisfies count($parts[*[local-name() = $side]/normalize-space(@value) != '']) lt 2)"/>
  </xsl:function>

  <xsl:function name="fu:unit-holders" as="element()*">
    <xsl:param name="observation" as="element()?"/>
    <xsl:sequence select="if ($observation/urn:value[fu:says(.)])
        then $observation/urn:value[fu:trim(@unit) != '' and not(@code or @displayName or normalize-space(.) or fu:measured(.))]
        else ()"/>
  </xsl:function>

  <!-- Whether a result is given as text. -->
  <xsl:function name="fu:written" as="xs:boolean">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="exists($v) and empty(($v/*, $v/@value, $v/@code, $v/@displayName)) and normalize-space($v) != ''"/>
  </xsl:function>

  <!--
    Whether that text is a number, which is compared like any other. A comma is read as a point, but not in "1,234", which
    can mean a thousand: three digits after it, and before it anything but 0.
  -->
  <xsl:function name="fu:plain" as="xs:boolean">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="fu:written($v) and fu:number(fu:trim($v))"/>
  </xsl:function>

  <xsl:function name="fu:number" as="xs:boolean">
    <xsl:param name="text" as="xs:string"/>
    <xsl:sequence select="matches($text, '^[+\-]?[0-9]+([.,][0-9]+)?$')
        and not(matches($text, ',[0-9]{3}$') and not(matches($text, '^[+\-]?0,')))"/>
  </xsl:function>

  <!-- Whether it is another text with a digit in it, such as "<5" or "1 000", which cannot be compared. -->
  <xsl:function name="fu:unread" as="xs:boolean">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="fu:written($v) and matches($v, '[0-9]') and not(fu:plain($v))"/>
  </xsl:function>

  <!-- ===== A reference written as text ===== -->

  <!--
    The bounds that a reference written as text names for this result, or the reference itself (HTML policy rule 28). The
    page compares the two as texts and marks even a normal 5.0. A text is read only when it can mean one thing: two
    numbers with "-", "–" or ".." between them, the lower one first, or one number after a sign or after "alla" (below) or
    "üle" (above). Any other text stays as it is, and nothing is compared with it, also "kuni 5", which does not say
    whether 5 is inside, and a text with a unit in it. So does the reference beside a ratio: beside "< 40" the result
    1:80 could be 80 or an eightieth.

    What is returned stands in a small copy of the analysis with this one result, because the published templates look
    for an interval from the reference on.
  -->
  <xsl:function name="fu:read-reference" as="element()*">
    <xsl:param name="references" as="element()*"/>
    <xsl:param name="values" as="element()*"/>
    <xsl:variable name="v" select="fu:result($values)"/>
    <xsl:variable name="references" select="fu:telling($references)"/>
    <xsl:variable name="ref" select="fu:result($references)"/>
    <xsl:variable name="bounds" select="if (fu:plain($v) or fu:measured($v) and not(fu:ratio($v))) then fu:bounds($ref) else ()"/>
    <xsl:variable name="blank" select="$ref/descendant::*[self::urn:low or self::urn:high][@value and normalize-space(@value) = '']"/>
    <xsl:choose>
      <xsl:when test="empty($bounds) and (empty($blank) or count($references[fu:says(.)]) gt 1)"><xsl:sequence select="$references"/></xsl:when>
      <xsl:otherwise>
        <xsl:variable name="copy">
          <analysis xmlns="urn:hl7-org:v3">
            <referenceRange><observationRange>
              <value unit="{(($ref, fu:unit-holders($ref/..))/@unit[fu:trim(.) != ''])[1]}">
                <!-- An end with an empty number is an end without one. -->
                <xsl:choose>
                  <xsl:when test="exists($bounds)"><xsl:sequence select="$bounds"/></xsl:when>
                  <xsl:otherwise><xsl:sequence select="$ref/node() ! fu:without-blank(.)"/></xsl:otherwise>
                </xsl:choose>
              </value>
            </observationRange></referenceRange>
            <entryRelationship><observation><xsl:sequence select="$v"/></observation></entryRelationship>
          </analysis>
        </xsl:variable>
        <xsl:sequence select="$copy/urn:analysis/urn:referenceRange/urn:observationRange/urn:value"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <xsl:function name="fu:without-blank" as="node()">
    <xsl:param name="node" as="node()"/>
    <xsl:variable name="inside" as="node()*" select="$node/@*[not(name() = 'value' and normalize-space(.) = '')], $node/node() ! fu:without-blank(.)"/>
    <xsl:choose>
      <xsl:when test="$node/self::urn:low"><low xmlns="urn:hl7-org:v3"><xsl:sequence select="$inside"/></low></xsl:when>
      <xsl:when test="$node/self::urn:high"><high xmlns="urn:hl7-org:v3"><xsl:sequence select="$inside"/></high></xsl:when>
      <xsl:when test="$node/self::urn:numerator"><numerator xmlns="urn:hl7-org:v3"><xsl:sequence select="$inside"/></numerator></xsl:when>
      <xsl:when test="$node/self::urn:denominator"><denominator xmlns="urn:hl7-org:v3"><xsl:sequence select="$inside"/></denominator></xsl:when>
      <xsl:otherwise><xsl:sequence select="$node"/></xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <!--
    Whether a reference has a limit that is not known: an end without a number that does not say "no lower limit" or "no
    upper limit". It is not the same as an end that is left out. Of a reference without any number nothing is asked. An end
    of a ratio is a number in both of its parts, so with one in a single part it is not known either.
  -->
  <xsl:function name="fu:unknown-limit" as="xs:boolean">
    <xsl:param name="ref" as="element()?"/>
    <xsl:sequence select="fu:measured($ref) and (some $end in ($ref, $ref/urn:numerator, $ref/urn:denominator)/(urn:low | urn:high)
        satisfies normalize-space($end/@value) = '' and not(normalize-space($end/@nullFlavor) = (if ($end/self::urn:low) then 'NINF' else 'PINF')))
        or (some $side in ('low', 'high') satisfies count($ref/(urn:numerator, urn:denominator)[*[local-name() = $side]/normalize-space(@value) != '']) = 1)"/>
  </xsl:function>

  <!--
    Whether a ratio has a number at an end, but no end with one in both of its parts: no limit can be read from it. Its cell
    says so, since an empty one would say that there is no reference.
  -->
  <xsl:function name="fu:half-ratio" as="xs:boolean">
    <xsl:param name="ref" as="element()?"/>
    <xsl:variable name="parts" select="$ref/(urn:numerator, urn:denominator)"/>
    <xsl:sequence select="exists($parts/(urn:low | urn:high)[normalize-space(@value) != '']) and count($parts[normalize-space(@value) != '']) lt 2
        and (every $side in ('low', 'high') satisfies count($parts[*[local-name() = $side]/normalize-space(@value) != '']) lt 2)"/>
  </xsl:function>

  <!-- What can be read of several references: those that are no half ratio, unless nothing else is said. -->
  <xsl:function name="fu:readable" as="element()*">
    <xsl:param name="references" as="element()*"/>
    <xsl:variable name="whole" select="$references[not(fu:half-ratio(.))]"/>
    <xsl:sequence select="if (count($whole) lt count($references) and exists($whole[fu:says(.)])) then $whole else $references"/>
  </xsl:function>

  <!-- The same without those that say nothing, unless none says anything: an empty range hides no other. -->
  <xsl:function name="fu:telling" as="element()*">
    <xsl:param name="references" as="element()*"/>
    <xsl:variable name="readable" select="fu:readable($references)"/>
    <xsl:sequence select="if ($readable ! fu:says(.) = true()) then $readable[fu:says(.)] else $readable"/>
  </xsl:function>

  <!-- Whether a range before this one in the same place gives the same reference with the same text. -->
  <xsl:function name="fu:repeats" as="xs:boolean">
    <xsl:param name="reference" as="element()"/>
    <xsl:variable name="key" select="function($one as element()) as xs:string {
        string-join((fu:reference-key($one), $one/../urn:text ! lower-case(fu:spaced(.))), '|')}"/>
    <xsl:sequence select="fu:says($reference) and $key($reference) = $reference/../../../urn:referenceRange/urn:observationRange/urn:value[. &lt;&lt; $reference][fu:says(.)] ! $key(.)"/>
  </xsl:function>

  <!--
    The reference as the title of a day. A title that cannot be shown takes the result with it, as no result beside such a
    reference can be called normal. Beside a half ratio, or a number that has the words in its place, the result itself
    says that it was not compared, and it stands without a title: that would have the other reference alone.
  -->
  <xsl:function name="fu:title" as="xs:string">
    <xsl:param name="title" as="item()*"/>
    <xsl:param name="references" as="element()*"/>
    <xsl:sequence select="if (exists($references[@verdict:told][matches(., '^\p{Co}$')])
          or exists($references[fu:half-ratio(.)]) and count($references[fu:says(.)][not(fu:half-ratio(.))]) le 1) then '' else string-join($title ! string(.), ' ')"/>
  </xsl:function>

  <!--
    The same of the reference that a result is compared with, or of its own, which the older tables do not read. Half a
    ratio beside the reference that is compared is a limit that is not known too.
  -->
  <xsl:function name="fu:unknown-beside" as="xs:boolean">
    <xsl:param name="ref" as="element()?"/>
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="fu:unknown-limit($ref) or (some $own in fu:said-reference($v/..)[self::urn:value] satisfies fu:unknown-limit($own))
        or exists($v/../../../urn:referenceRange/urn:observationRange/urn:value[fu:half-ratio(.)])"/>
  </xsl:function>

  <!--
    Whether the older tables mark this number or ratio by the limit that is known. They compare a ratio by its denominator,
    and one given as a bound without asking whether the bound belongs to it.
  -->
  <xsl:function name="fu:beyond-known" as="xs:boolean">
    <xsl:param name="ref" as="element()"/>
    <xsl:param name="number" as="xs:double"/>
    <xsl:param name="v" as="element()?"/>
    <xsl:variable name="ratio" select="fu:ratio($ref)"/>
    <xsl:variable name="limit" select="if ($ratio) then ('high', 'low') ! (let $side := . return $ref/urn:denominator/*[local-name() = $side][@value]
        [$ref/urn:numerator/*[local-name() = $side]/@value]) else $ref/(urn:low | urn:high)[@value]"/>
    <xsl:variable name="ends" select="if ($ratio) then $v/urn:denominator/(urn:low | urn:high)/@value/number(.) else ()"/>
    <xsl:variable name="of" select="if ($ratio) then number($v/urn:denominator[1]/@value) else $number"/>
    <xsl:sequence select="some $end in (if ($ratio) then $limit[1] else $limit) satisfies
        (let $at := number($end/@value), $in := (if ($ratio) then $ref/urn:numerator/*[local-name() = local-name($end)] else $end)/@inclusive = 'true',
             $beyond := function($n as xs:double) as xs:boolean { if ($end/self::urn:low) then $n lt $at else $n gt $at }
         return if (exists($ends)) then (some $n in $ends satisfies $beyond($n)) else $beyond($of) or $of = $at and not($in))"/>
  </xsl:function>

  <xsl:variable name="fu:NUMBER" as="xs:string" select="'([+\-]?[0-9]+(?:[.,][0-9]+)?)'"/>

  <!-- The bounds that a text names, as "low" and "high"; nothing when it is not certain. -->
  <xsl:function name="fu:bounds" as="element()*">
    <xsl:param name="ref" as="element()?"/>
    <xsl:variable name="text" select="if (fu:written($ref) and not($ref/@nullFlavor))
        then lower-case(normalize-space(normalize-unicode(translate($ref, '&#xA0;', ' ')))) else ''"/>
    <xsl:variable name="between" select="'^' || $fu:NUMBER || ' ?(?:-|–|\.\.) ?' || $fu:NUMBER || '$'"/>
    <xsl:variable name="one" select="'^(&lt;=|&gt;=|[&lt;&gt;≤≥] ?|(?:alla|üle) )' || ' ?' || $fu:NUMBER || '$'"/>
    <xsl:choose>
      <xsl:when test="matches($text, $between)">
        <xsl:variable name="ends" select="('$1', '$2') ! replace($text, $between, .)"/>
        <xsl:if test="(every $end in $ends satisfies fu:number($end)) and fu:decimal($ends[1]) le fu:decimal($ends[2])">
          <low xmlns="urn:hl7-org:v3" value="{fu:decimal($ends[1])}" inclusive="true"/>
          <high xmlns="urn:hl7-org:v3" value="{fu:decimal($ends[2])}" inclusive="true"/>
        </xsl:if>
      </xsl:when>
      <xsl:when test="matches($text, $one) and fu:number(replace($text, $one, '$2'))">
        <xsl:variable name="sign" select="normalize-space(replace($text, $one, '$1'))"/>
        <xsl:variable name="end" select="fu:decimal(replace($text, $one, '$2'))"/>
        <xsl:choose>
          <xsl:when test="$sign = ('&lt;', '&lt;=', '≤', 'alla')"><high xmlns="urn:hl7-org:v3" value="{$end}" inclusive="{$sign = ('&lt;=', '≤')}"/></xsl:when>
          <xsl:otherwise><low xmlns="urn:hl7-org:v3" value="{$end}" inclusive="{$sign = ('&gt;=', '≥')}"/></xsl:otherwise>
        </xsl:choose>
      </xsl:when>
    </xsl:choose>
  </xsl:function>

  <xsl:function name="fu:decimal" as="xs:decimal">
    <xsl:param name="number" as="xs:string"/>
    <xsl:sequence select="xs:decimal(translate($number, ',', '.'))"/>
  </xsl:function>

  <!--
    Whether a reference is written as text and holds a number. When fu:read-reference has left it so, nothing is compared
    with it.
  -->
  <xsl:function name="fu:in-words" as="xs:boolean">
    <xsl:param name="ref" as="element()?"/>
    <xsl:sequence select="exists($ref) and not(fu:measured($ref)) and matches($ref, '[0-9]')"/>
  </xsl:function>

  <!-- ===== A result and a reference that nothing can compare (product owner, 2026-12-24) ===== -->

  <!--
    Whether nothing can compare the two, so that the result says so and has no mark: a number or bounds beside words, words
    beside a number or bounds, bounds that can lie inside their reference or outside, bounds or a number beside half a ratio, any result beside two references that differ, and any beside a
    range that is not the normal one. The lab tables of 8.0 to 9.0 ask the same of the first two and of the last.
  -->
  <xsl:function name="fu:uncompared" as="xs:boolean">
    <xsl:param name="reference" as="element()?"/>
    <xsl:param name="values" as="element()*"/>
    <xsl:variable name="v" select="fu:result($values)"/>
    <xsl:sequence select="fu:says($v) and not(fu:says-stopped($v/..))
        and (fu:beside-told($v) or fu:number-beside-words($reference, $v) or fu:words-beside-number($reference, $v) or fu:place($reference, $v) = ''
          or fu:half-ratio($reference) and fu:measured($v)
          or fu:beside-text-alone($v)
          or fu:ranges-apart($v/../../../self::urn:observation/urn:referenceRange/urn:observationRange)
          or fu:other-range(($v/.., $v/../../..)/self::urn:observation/urn:referenceRange/urn:observationRange))"/>
  </xsl:function>

  <!--
    Whether a result or its reference is a text that the renderer put in the place of a value (StrictDenied): a result that
    the document has as a text alone, or a reference that is one number. Nothing is compared with either, not even the same words.
  -->
  <xsl:function name="fu:beside-told" as="xs:boolean">
    <xsl:param name="v" as="element()?"/>
    <xsl:variable name="ranges" select="($v/.., $v/../../..)/self::urn:observation/urn:referenceRange/urn:observationRange
        [urn:value ! fu:says(.) = true() or urn:text ! fs:has-text(.) = true()]"/>
    <xsl:sequence select="exists($ranges) and exists(($v, $ranges/urn:value)/@verdict:told)"/>
  </xsl:function>

  <!--
    Whether the reference is a text and nothing else, and the result says something else. The page does not read the text, so
    it marks nothing. The same words need none.
  -->
  <xsl:function name="fu:beside-text-alone" as="xs:boolean">
    <xsl:param name="v" as="element()"/>
    <xsl:variable name="ranges" select="$v/../../../self::urn:observation/urn:referenceRange/urn:observationRange"/>
    <xsl:variable name="texts" select="$ranges/urn:text ! lower-case(normalize-space(fu:trim(string(.))))[. != '']"/>
    <xsl:sequence select="exists($texts) and not($ranges/urn:value ! fu:says(.) = true())
        and not($texts = (string($v), $v/@displayName) ! lower-case(normalize-space(fu:trim(.))))"/>
  </xsl:function>

  <!--
    Whether a reference range says of itself that it is not the normal one: its code is another than N, such as A for a range
    that is diagnostic of a disease. A result inside it is not normal, and one outside it not abnormal. The published pages do
    not read the code. A range without one, or with a "nullFlavor" alone, is the normal one, as on the page.
  -->
  <xsl:function name="fu:other-range" as="xs:boolean">
    <xsl:param name="ranges" as="element()*"/>
    <xsl:sequence select="exists($ranges[urn:interpretationCode[not(upper-case(normalize-space(@code)) = 'N') or normalize-space(@nullFlavor) != '']]
        [urn:value ! fu:says(.) = true() or urn:text ! fs:has-text(.) = true()])"/>
  </xsl:function>

  <!--
    A plain number or bounds beside a text or the name of a code without a digit, such as "negatiivne". The page compares
    them as two texts and marks every one. Another text with a digit, such as "1+", and a ratio keep that mark: they can be
    a true finding.
  -->
  <xsl:function name="fu:number-beside-words" as="xs:boolean">
    <xsl:param name="reference" as="element()?"/>
    <xsl:param name="v" as="element()?"/>
    <xsl:variable name="words" select="if (fu:says($reference) and not(fu:measured($reference)))
        then ((normalize-space($reference), $reference/@displayName, $reference/@code) ! fu:trim(.))[. != ''][1] else ()"/>
    <xsl:sequence select="exists($words) and not(matches($words, '[0-9]'))
        and (fu:measured($v) and not(fu:ratio($v)) or fu:plain($v) or exists(fu:bounds($v)))"/>
  </xsl:function>

  <!-- A result that is a text without a digit or a code, beside a number, bounds or a text that names bounds. -->
  <xsl:function name="fu:words-beside-number" as="xs:boolean">
    <xsl:param name="reference" as="element()?"/>
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="(fu:measured($reference) or exists(fu:bounds($reference))) and not(fu:measured($v))
        and (fu:wordless($v) or exists($v/(@displayName, @code)[normalize-space(.) != '']))"/>
  </xsl:function>

  <!--
    Where bounds as a result, "<=5" or 3 to 5, lie beside one bound or two: "inside" or "outside" when all that they allow
    does, else ''. What is inside the one limit that is known can be outside another one. Nothing for any other pair, and where a bound is no plain number. A bound is inside only when it says so,
    as everywhere on these pages; but of two of which neither says anything, nobody can tell whether "<=3" beside 3 to 9
    reaches in. Beside one bound the page marks a result whose own end on that side lies beyond it, "<=5" beside "<=3",
    and so it stays: 'outside'.
  -->
  <xsl:function name="fu:place" as="xs:string?">
    <xsl:param name="reference" as="element()?"/>
    <xsl:param name="v" as="element()?"/>
    <xsl:variable name="ref" select="fu:read-reference($reference, $v)[1]"/>
    <xsl:variable name="bounds" select="$ref/(urn:low | urn:high)[@value]"/>
    <xsl:variable name="ends" select="$v[not(@value)]/(urn:low | urn:high)[@value]"/>
    <xsl:if test="exists($bounds) and exists($ends)
        and (every $n in ($bounds, $ends)/@value satisfies normalize-space($n) castable as xs:decimal)">
      <xsl:variable name="at" select="function($bound as element()?) as xs:decimal? { $bound/@value ! xs:decimal(normalize-space(.)) }"/>
      <xsl:variable name="in" select="function($bound as element()?) as xs:boolean { $bound/@inclusive = 'true' }"/>
      <xsl:variable name="low" select="$bounds/self::urn:low[1]"/>
      <xsl:variable name="high" select="$bounds/self::urn:high[1]"/>
      <xsl:variable name="from" select="$ends/self::urn:low[1]"/>
      <xsl:variable name="to" select="$ends/self::urn:high[1]"/>
      <!-- Two bounds that do not say whether they are inside, beside a result with one end. -->
      <xsl:variable name="silent" select="exists($low) and exists($high) and (empty($from) or empty($to)) and not($in($low) or $in($high))"/>
      <xsl:variable name="reaches" select="function($bound as element()?, $end as element()?) as xs:boolean {
          $at($bound) = $at($end) and $in($end) and ($in($bound) or $silent and not($bound/@inclusive = 'false')) }"/>
      <xsl:sequence select="if ((empty($low) or $at($from) gt $at($low) or $at($from) = $at($low) and ($in($low) or not($in($from))))
              and (empty($high) or $at($to) lt $at($high) or $at($to) = $at($high) and ($in($high) or not($in($to))))) then (if (fu:unknown-beside($ref, $v)) then '' else 'inside')
          else if ($at($to) lt $at($low) or $at($to) = $at($low) and not($reaches($low, $to))
              or $at($from) gt $at($high) or $at($from) = $at($high) and not($reaches($high, $from))) then 'outside'
          else if (empty($low) and exists($to) or empty($high) and exists($from)) then 'outside' else ''"/>
    </xsl:if>
  </xsl:function>

  <!-- ===== The table of 4.0, which prints a number and knows no other kind of result ===== -->

  <!-- A result or a reference of any kind: its number, text, name or code, else its bounds or its ratio. -->
  <xsl:function name="fu:shown" as="xs:string">
    <xsl:param name="values" as="element()*"/>
    <xsl:variable name="v" select="fu:result($values)"/>
    <xsl:variable name="said" select="(($v/@value, $v[fu:written(.)], $v/@displayName, $v/@code) ! fu:trim(.))[. != ''][1]"/>
    <xsl:variable name="n" select="if (fu:ratio($v)) then $v/urn:numerator[1] else $v"/>
    <xsl:variable name="of" select="function($side as element()?) as xs:string {
        ($n/*[name() = $side/name()]/@value, $side/@value)[1] || (if (fu:ratio($v)) then ':' || $v/urn:denominator[1]/*[name() = $side/name()]/@value else '')}"/>
    <xsl:variable name="sign" select="function($side as element()?) as xs:string { if ($side/@inclusive = 'true') then '=' else '' }"/>
    <!-- An end of a ratio is one of both parts. -->
    <xsl:variable name="ends" select="$n/(urn:low | urn:high)[normalize-space(@value) != '']
        [let $end := local-name() return not(fu:ratio($v)) or $v/urn:denominator[1]/*[local-name() = $end]/normalize-space(@value) != '']"/>
    <xsl:variable name="low" select="$ends/self::urn:low"/>
    <xsl:variable name="high" select="$ends/self::urn:high"/>
    <xsl:sequence select="if (count(($values except $values/.. ! fu:unit-holders(.))[fu:says(.)]) gt 1)
        then fu:refuse('several results in one cell')
        else if (exists($said)) then $said
        else if (exists($low) and exists($high)) then (if (fu:ratio($v)) then fu:refuse('a ratio between bounds') else $low/@value || ' - ' || $high/@value)
        else if (exists($low)) then '>' || $sign($low) || $of($low)
        else if (exists($high)) then '&lt;' || $sign($high) || $of($high)
        else if ($v/urn:numerator/@value and $v/urn:denominator/@value) then $v/urn:numerator/@value || ':' || $v/urn:denominator/@value
        else if (fu:says($v)) then fu:refuse('a result that its table cannot show') else ''"/>
  </xsl:function>

  <!--
    The reference of the oldest tables, which print only a text: the bounds with their unit, "3.5 - 7.5 g/L", "< 5" or
    "> 60"; of a ratio "< 1:100". '' when there is none, nothing when it is of a kind that this table has no form for or when several differ.
  -->
  <xsl:function name="fu:bounds-shown" as="xs:string?">
    <xsl:param name="references" as="element()*"/>
    <xsl:variable name="each" as="xs:string*">
      <xsl:for-each select="$references[fu:says(.)]">
        <xsl:variable name="unit" select="function($unit as item()?) as xs:string { if (fu:no-unit($unit)) then '' else ' ' || fu:trim($unit) }"/>
        <xsl:variable name="low" select="urn:low[fu:trim(@value) != ''][1]"/>
        <xsl:variable name="high" select="urn:high[fu:trim(@value) != ''][1]"/>
        <xsl:variable name="units" select="($low, $high) ! (@unit, ../@unit)[not(fu:no-unit(.))][1] ! fu:trim(.)"/>
        <xsl:variable name="one" select="$unit($units[1])"/>
        <xsl:variable name="sign" select="function($side as element()) as xs:string { if ($side/@inclusive = 'true') then '= ' else ' ' }"/>
        <xsl:variable name="sides" select="urn:numerator[1], urn:denominator[1]"/>
        <xsl:variable name="ratio" select="function($side as xs:string) as xs:string {
            string-join(let $ends := $sides/*[local-name() = $side][fu:trim(@value) != ''] return if (count($ends) = 2) then $ends/@value else (), ':')}"/>
        <xsl:sequence select="if (fu:written(.)) then fu:trim(.)
            else if (count(distinct-values($units)) gt 1) then $low/@value || $unit($units[1]) || ' - ' || $high/@value || $unit($units[2])
            else if (exists($low) and exists($high)) then $low/@value || ' - ' || $high/@value || $one
            else if (exists($low)) then '>' || $sign($low) || $low/@value || $one
            else if (exists($high)) then '&lt;' || $sign($high) || $high/@value || $one
            else if ($ratio('low') != '' and $ratio('high') = '') then '>' || $sign(urn:numerator[1]/urn:low[1]) || $ratio('low')
            else if ($ratio('high') != '' and $ratio('low') = '') then '&lt;' || $sign(urn:numerator[1]/urn:high[1]) || $ratio('high')
            else if (fu:trim(@value) != '') then fu:trim(@value) || $unit(@unit)
            else ((@displayName, @code) ! fu:trim(.))[. != ''][1]"/>
      </xsl:for-each>
    </xsl:variable>
    <!-- A unit without a number has no form here, and can be the one that the bounds beside it lack. -->
    <xsl:sequence select="if ($references ! fu:part-units(.) = true()) then ()
        else if (fu:lone-unit($references) and (exists($references[fu:says(.)]) or empty($references/../urn:text[fu:trim(.) != '']))) then ()
        else if (empty($references[fu:says(.)])) then ''
        else if (count($each) = count($references[fu:says(.)]) and count(distinct-values($each)) = 1) then $each[1] else ()"/>
  </xsl:function>

  <xsl:function name="fu:says" as="xs:boolean">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="($v/descendant-or-self::*/(@value, @code, @displayName), $v) ! normalize-space(.) != ''"/>
  </xsl:function>

  <!--
    What those tables leave out beside the text of a reference: "; 3.5 - 7.5 g/L", '' when there are no bounds or the text
    is certain to say the same, and nothing when the bounds have no form there or belong to another range, or there are two texts. The text and its bounds can contradict each
    other, so both stand.
  -->
  <xsl:function name="fu:bounds-beside" as="xs:string?">
    <xsl:param name="ranges" as="element()*"/>
    <xsl:variable name="text" select="distinct-values($ranges/urn:text ! fu:spaced(.)[. != ''])"/>
    <xsl:variable name="bounds" select="fu:bounds-shown($ranges/urn:value)"/>
    <xsl:sequence select="if (empty($text)) then '' else if (fu:text-with-half($ranges)) then '; ' || $fu:HALF else if (count($text) gt 1 or empty($bounds) or fu:text-apart($ranges)) then ()
        else if ($bounds = '' or fu:written-alike($text) = fu:written-alike($bounds)) then '' else '; ' || $bounds"/>
  </xsl:function>

  <!-- Stands for half a ratio in what these functions return; the table writes the words for a part in its place. -->
  <xsl:variable name="fu:HALF" as="xs:string" select="'&#xE001;'"/>
  <!-- Whether these say one text and beside it nothing but half a ratio: the text can be read, and stays. -->
  <xsl:function name="fu:text-with-half" as="xs:boolean">
    <xsl:param name="ranges" as="element()*"/>
    <xsl:variable name="said" select="$ranges/urn:value[fu:says(.)]"/>
    <xsl:sequence select="exists($said) and empty($said[not(fu:half-ratio(.))]) and count(distinct-values($ranges/urn:text ! fu:spaced(.)[. != ''])) = 1"/>
  </xsl:function>

  <!-- Whether a text stands in one range and a value in another: these are two references. -->
  <xsl:function name="fu:text-apart" as="xs:boolean">
    <xsl:param name="ranges" as="element()*"/>
    <xsl:variable name="with" select="$ranges[urn:text ! fu:trim(string(.)) != '']"/>
    <xsl:sequence select="exists($with) and exists(($ranges except $with)/urn:value[fu:says(.)])"/>
  </xsl:function>

  <!--
    A reference without white space and with a comma as a point: "3,5-7.5" is "3.5 - 7.5". A space between two digits stays,
    and so does a comma before three of them, which can stand for thousands: then nobody is certain.
  -->
  <xsl:function name="fu:written-alike" as="xs:string">
    <xsl:param name="reference" as="xs:string"/>
    <xsl:sequence select="$reference => replace('(\d)[\s&#xA0;]+(\d)', '$1_$2') => replace('[\s&#xA0;]', '')
        => replace('(\d),(\d{1,2}|\d{4,})(\D|$)', '$1.$2$3')"/>
  </xsl:function>

  <!--
    The reference of a row in the table for the first versions of an answer, which shows all the results of an analysis, or of its
    parameter, beside one reference: the texts of the reference, or its bounds. '' when no result has one, and nothing when it is not that
    of each result: when two differ, when one result has none, when one has a text and bounds in two ranges, or a kind without a form here.
    5 and 5.0 are the same. A result without a value lends its reference only when none of them has a value.
  -->
  <xsl:function name="fu:row-reference" as="xs:string?">
    <xsl:param name="observations" as="element()*"/>
    <xsl:variable name="results" select="$observations[some $value in urn:value satisfies fu:says($value)]"/>
    <xsl:variable name="each" as="xs:string*">
      <xsl:for-each select="if (exists($results)) then $results else $observations">
        <xsl:variable name="ranges" select="urn:referenceRange/urn:observationRange"/>
        <xsl:variable name="texts" select="distinct-values($ranges/urn:text ! fu:spaced(.)[. != ''])"/>
        <xsl:variable name="bounds" select="fu:bounds-shown($ranges/urn:value)"/>
        <xsl:sequence select="if (fu:text-with-half($ranges)) then $texts || '; ' || $fu:HALF else if (empty($bounds) or fu:text-apart($ranges)) then '&#xFFFD;'
            else string-join(($texts, $bounds[. != ''][not(count($texts) = 1 and fu:written-alike($texts) = fu:written-alike($bounds))]), '; ')"/>
      </xsl:for-each>
    </xsl:variable>
    <xsl:variable name="numbers" select="function($one as xs:string) as xs:string {
        string-join(tokenize($one, ' ') ! (if (. castable as xs:decimal) then string(xs:decimal(.)) else .), ' ')}"/>
    <xsl:sequence select="if (empty($each)) then '' else if ($each = '&#xFFFD;' or count(distinct-values($each ! $numbers(.))) gt 1) then () else $each[1]"/>
  </xsl:function>

  <!--
    Whether these are several references that say something, and not the same. Half a ratio says nothing that can be read. A range
    that has only a unit says something too, when it is not the unit of the other one: it can be the one that is missing there.
  -->
  <xsl:function name="fu:several" as="xs:boolean">
    <xsl:param name="references" as="element()*"/>
    <xsl:variable name="said" select="$references[fu:says(.)][not(fu:half-ratio(.))]"/>
    <xsl:sequence select="count(distinct-values($said ! (fu:reference-key(.) || fu:units-key(.)))) gt 1
        or exists($said) and fu:lone-unit($references)
        or count(distinct-values(($references except $said/../urn:value)[not(fu:says(.))]//@unit ! fu:trim(.)[not(. = ('', '1'))])) gt 1"/>
  </xsl:function>
  <!-- The units of a reference, wherever they stand in it. Bounds in two units are not the bounds in one of them. -->
  <xsl:function name="fu:units-key" as="xs:string">
    <xsl:param name="reference" as="element()"/>
    <xsl:sequence select="string-join(distinct-values($reference//@unit[fu:trim(.) != '']
        ! (string((ancestor::urn:numerator, ancestor::urn:denominator)/local-name()) || ' ' || fu:trim(.))), '|')"/>
  </xsl:function>
  <!-- Whether the two parts of a ratio have different units, or only one has any: "1:40" would be another ratio. -->
  <xsl:function name="fu:part-units" as="xs:boolean">
    <xsl:param name="reference" as="element()"/>
    <xsl:variable name="units" select="($reference/urn:numerator, $reference/urn:denominator)
        ! string-join(sort(distinct-values(descendant-or-self::*/@unit[not(fu:no-unit(.))] ! fu:spelled(fu:trim(.)))), '|')"/>
    <xsl:sequence select="count(distinct-values($units)) gt 1"/>
  </xsl:function>
  <!-- Whether a range has only a unit, and none that another one has. -->
  <xsl:function name="fu:lone-unit" as="xs:boolean">
    <xsl:param name="references" as="element()*"/>
    <xsl:variable name="said" select="$references[fu:says(.)][not(fu:half-ratio(.))]"/>
    <xsl:variable name="known" select="$said//@unit ! fu:trim(.)"/>
    <xsl:sequence select="exists(($references except $said/../urn:value)[not(fu:says(.))]//@unit[not(fu:trim(.) = ('', '1', $known))])"/>
  </xsl:function>

  <!--
    Whether these ranges are two references that can be read and differ: other bounds, another text, or a text in one and bounds in
    another. Nobody can tell which of them holds for the result, so nothing is compared. Other bounds have no place in the cell and give way; a text of its own
    stands beside them.
  -->
  <xsl:function name="fu:ranges-apart" as="xs:boolean">
    <xsl:param name="ranges" as="element()*"/>
    <xsl:variable name="with" select="$ranges[urn:value[fu:says(.)][not(fu:half-ratio(.))]]"/>
    <xsl:variable name="texts" select="distinct-values(($ranges except $with)/urn:text ! lower-case(fu:spaced(.))[. != ''])"/>
    <!-- The same bounds with two texts, as for men and for women, can be a slip in either. -->
    <xsl:variable name="beside" select="distinct-values($with ! string-join(urn:text ! lower-case(fu:spaced(.)), ' '))"/>
    <xsl:sequence select="fu:several($ranges/urn:value) or count($texts) gt 1 or exists($with) and exists($texts) or count($beside) gt 1"/>
  </xsl:function>

  <!-- The text of an element on one line, with a space where it breaks the line or begins an item. -->
  <xsl:function name="fu:spaced" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="normalize-space(fu:trim(fs:line($e)))"/>
  </xsl:function>

  <!-- The words of a reference, after its bounds; a sign between two numbers, as in "3 - 9 g/L; 4 - 8". -->
  <xsl:function name="fu:reference-words" as="xs:string">
    <xsl:param name="texts" as="element()*"/>
    <xsl:param name="after" as="element()*"/>
    <xsl:variable name="words" select="distinct-values($texts ! fu:spaced(.)[. != ''])"/>
    <xsl:sequence select="if (empty($words)) then ''
        else (if ($after ! fu:says(.) = true() and (matches($words[1], '^[^\p{L}]*[0-9]') or not($texts[normalize-space(.) != ''][1]/.. intersect $after/..))) then '; ' else ' ') || string-join($words, '; ')"/>
  </xsl:function>

  <!-- A reference that its table leaves empty: a ratio, a name or a number without bounds. -->
  <xsl:function name="fu:reference-shown" as="xs:string">
    <xsl:param name="ref" as="element()*"/>
    <xsl:sequence select="if (fu:other-kind($ref[1])) then fu:shown($ref[1]) else ''"/>
  </xsl:function>

  <xsl:function name="fu:other-kind" as="xs:boolean">
    <xsl:param name="ref" as="element()?"/>
    <xsl:sequence select="fu:says($ref) and empty($ref/(urn:low | urn:high)/@value) and normalize-space($ref) = ''"/>
  </xsl:function>

  <!-- Whether the table has no comparison for the two: bounds or a ratio as the result, or a reference of another kind. -->
  <xsl:function name="fu:no-comparison" as="xs:boolean">
    <xsl:param name="ref" as="element()?"/>
    <xsl:param name="values" as="element()*"/>
    <xsl:variable name="v" select="fu:result($values)"/>
    <xsl:sequence select="fu:says($v) and not(fu:says-stopped($v/..)) and (not($v/@value) and fu:measured($v) and fu:measured($ref) and not(fu:place($ref, $v) = ('inside', 'outside'))
        or fu:other-kind($ref) and not($v/@code = $ref/@code))"/>
  </xsl:function>

  <!--
    Whether nobody can tell if a number is inside its reference (product owner, 2026-12-24): one of the two has a
    number that cannot be read, such as "3,5" where the standard has 3.5, or the result is just on one of two bounds, and
    neither the bound says whether it is inside nor the other one that it is. So it is when one limit is not known and the
    other one gives no mark.
  -->
  <xsl:function name="fu:uncertain" as="xs:boolean">
    <xsl:param name="reference" as="element()?"/>
    <xsl:param name="values" as="element()*"/>
    <xsl:variable name="v" select="fu:result($values)"/>
    <xsl:variable name="ref" select="fu:read-reference($reference, $v)[1]"/>
    <xsl:variable name="number" select="number(if (fu:plain($v)) then translate(fu:trim($v), ',', '.') else $v/@value)"/>
    <xsl:variable name="bounds" select="$ref[urn:low/@value and urn:high/@value]/(urn:low | urn:high)"/>
    <xsl:sequence select="fu:measured($ref) and (fu:measured($v) or fu:plain($v)) and empty($v//@value[normalize-space(.) = ''])
        and not(fu:says-stopped($v/..))
        and ((some $n in ($ref, $v)//@value satisfies string(number($n)) = 'NaN')
          or not($bounds/@inclusive = 'true') and $bounds[not(@inclusive = 'false')]/number(@value) = $number
          or (fu:ratio($v) or string($number) != 'NaN') and fu:unknown-beside($ref, $v) and not(fu:beyond-known($ref, $number, $v)))"/>
  </xsl:function>

  <!-- fu:beside for that table. -->
  <xsl:function name="fu:beside-any" as="xs:string">
    <xsl:param name="values" as="element()*"/>
    <xsl:param name="shown" as="element()*"/>
    <xsl:param name="results" as="element()*"/>
    <xsl:variable name="beside" select="fu:beside($values, $shown, $results)"/>
    <xsl:variable name="v" select="fu:result($values)"/>
    <xsl:variable name="ref" select="fu:read-reference($v/../../../urn:referenceRange/urn:observationRange/urn:value, $v)[1]"/>
    <xsl:sequence select="$beside || (if (not(fu:other-units($ref, $v)) and fu:no-comparison($ref, $v)
        and not(ends-with($beside, fu:words($v, $fu:UNCOMPARED)))) then ' ' || fu:words($v, $fu:UNCOMPARED) else '')"/>
  </xsl:function>

  <!-- Whether a result is a text without a digit, such as "negatiivne": no words say that it was not compared. -->
  <xsl:function name="fu:wordless" as="xs:boolean">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="fu:written($v) and not(matches($v, '[0-9]'))"/>
  </xsl:function>

  <!--
    The text of a result as the page compares it with these references: "3,5" as 3.5 beside a number. Another text is no
    number there, also "INF", which the comparison would read as one.
  -->
  <xsl:function name="fu:read" as="xs:string">
    <xsl:param name="values" as="element()*"/>
    <xsl:param name="text" as="item()*"/>
    <xsl:param name="references" as="element()*"/>
    <xsl:variable name="v" select="fu:result($values)"/>
    <xsl:sequence select="if (fu:plain($v) and fu:measured($references[1])) then translate(fu:trim($v), ',', '.')
        else if (fu:written($v) and fu:measured($references[1])) then 'NaN' else string-join($text)"/>
  </xsl:function>

  <!-- Whether a value has something of a measured quantity: by itself, as a bound or in a ratio. -->
  <xsl:function name="fu:measured" as="xs:boolean">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="exists($v/descendant-or-self::*[normalize-space(@value) != ''])"/>
  </xsl:function>

  <xsl:function name="fu:trim" as="xs:string">
    <xsl:param name="s" as="item()?"/>
    <xsl:sequence select="replace(string($s), '^[\s&#xA0;]+|[\s&#xA0;]+$', '')"/>
  </xsl:function>

  <!-- "1" means that there is no unit; beside another unit see fu:number-beside. -->
  <xsl:function name="fu:no-unit" as="xs:boolean">
    <xsl:param name="unit" as="item()?"/>
    <xsl:sequence select="fu:trim($unit) = ('', '1')"/>
  </xsl:function>

  <!-- The unit an element has itself, or for a result written as text the one given beside it; '' for none. -->
  <xsl:function name="fu:own-unit" as="xs:string">
    <xsl:param name="e" as="element()?"/>
    <xsl:variable name="beside" select="if (fu:no-unit($e/@unit) and (fu:written($e) or fu:measured($e/self::urn:value)))
        then distinct-values(fu:unit-holders($e/..) ! fu:trim(@unit)) else ()"/>
    <xsl:sequence select="if (count($beside) gt 1) then fu:refuse('a result with two units')
        else if (exists($beside)) then $beside
        else if (fu:no-unit($e/@unit)) then '' else fu:trim($e/@unit)"/>
  </xsl:function>

  <!--
    The unit of each bound of a value, a numerator or a denominator, or of itself when it has none: that of the bound,
    else of the element that holds it, else of the other bound.
  -->
  <xsl:function name="fu:ends" as="xs:string*">
    <xsl:param name="e" as="element()?"/>
    <xsl:variable name="bounds" select="($e/urn:low, $e/urn:high)"/>
    <xsl:variable name="own" select="fu:own-unit($e)"/>
    <xsl:sequence select="if (empty($bounds)) then $own
        else for $bound in $bounds return ((fu:own-unit($bound), $own, $bounds ! fu:own-unit(.))[. != ''], '')[1]"/>
  </xsl:function>

  <xsl:function name="fu:ratio" as="xs:boolean">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="exists($v/(urn:numerator | urn:denominator))"/>
  </xsl:function>

  <!-- The unit of a value in words: of a ratio both, with "1" for a part without one; of two bounds each, if they differ. -->
  <xsl:function name="fu:unit-of" as="xs:string">
    <xsl:param name="v" as="element()?"/>
    <xsl:variable name="parts" select="if (fu:ratio($v)) then (fu:unit-of($v/urn:numerator[1]), fu:unit-of($v/urn:denominator[1])) else ()"/>
    <xsl:sequence select="if ($parts != '') then string-join($parts ! (if (. = '') then '1' else .), ' / ')
        else string-join(distinct-values(fu:ends($v)), ' - ')"/>
  </xsl:function>

  <!-- ===== Whether two units are compared ===== -->

  <!--
    Whether a result and its reference are in two units, so that their numbers are not compared. Where one has no unit
    they are compared, as on the page. When the two bounds of either have different units, nobody can say what the
    result is compared with: refused.
  -->
  <xsl:function name="fu:other-units" as="xs:boolean">
    <xsl:param name="reference" as="element()?"/>
    <xsl:param name="values" as="element()*"/>
    <xsl:variable name="v" select="fu:result($values)"/>
    <xsl:variable name="ref" select="fu:read-reference($reference, $v)[1]"/>
    <xsl:variable name="parts" select="($ref, $v) ! (if (fu:ratio(.)) then (urn:numerator[1], urn:denominator[1]) else .)"/>
    <xsl:choose>
      <xsl:when test="not(fu:measured($ref)) or not(fu:measured($v) or fu:plain($v) or fu:unread($v))">
        <xsl:sequence select="false()"/>
      </xsl:when>
      <xsl:when test="some $part in $parts satisfies count(distinct-values(fu:ends($part) ! fu:spelled(.))) gt 1">
        <xsl:sequence select="fu:refuse('bounds in two units') = ''"/>
      </xsl:when>
      <xsl:when test="fu:ratio($ref) and fu:ratio($v)">
        <xsl:sequence select="fu:two-units($ref/urn:numerator[1], $v/urn:numerator[1])
            or fu:two-units($ref/urn:denominator[1], $v/urn:denominator[1])"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:sequence select="fu:two-units($ref, $v)"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <!-- Of two values, two numerators or two denominators. -->
  <xsl:function name="fu:two-units" as="xs:boolean">
    <xsl:param name="one" as="element()?"/>
    <xsl:param name="other" as="element()?"/>
    <xsl:variable name="units" select="($one, $other) ! (if (fu:ratio(.)) then fu:unit-of(.) else fu:ends(.)[1])[. != '']"/>
    <xsl:sequence select="count(distinct-values($units ! fu:spelled(.))) gt 1
        or fu:number-beside($one, $other) or fu:number-beside($other, $one)"/>
  </xsl:function>

  <!--
    Whether the first has the unit "1" and the other a real one: 0.45 beside 40 - 50 % would read as 0.45 % (decided by
    the owner, 2026-12-22). A unit that only names a pure number is none here; the clinical owner confirms the list.
  -->
  <xsl:function name="fu:number-beside" as="xs:boolean">
    <xsl:param name="number" as="element()?"/>
    <xsl:param name="other" as="element()?"/>
    <xsl:variable name="unit" select="fu:unit-of($other)"/>
    <xsl:sequence select="$unit != '' and not(matches($unit, '^(\{[^{}]*\}|INR|pH|\[pH\])$', 'i')) and fu:unit-of($number) = ''
        and ($number/(. | urn:low | urn:high)/@unit, $number/self::urn:value/../fu:unit-holders(.)/@unit) ! fu:trim(.) = '1'"/>
  </xsl:function>

  <!--
    A unit in one spelling, to decide only whether numbers are compared; the page shows each as it is written. These
    differences do not count (decided by the owner, 2026-12-22): white space around a unit and beside a division sign;
    letter case, so also "G/L" and "g/L", which the page compares; the ways to write a power of ten, a division sign,
    "micro", mercury, degrees Celsius and the international unit; and "1/min" for "/min". Any other pair is two units. A
    new spelling needs an example from a document. "RÜ" and "TÜ" wait for the clinical owner.
  -->
  <xsl:function name="fu:spelled" as="xs:string">
    <xsl:param name="unit" as="xs:string"/>
    <xsl:variable name="small" select="replace(translate(lower-case($unit), '&#x2044;&#x2215;&#xA0;', '// '), '\s*/\s*', '/')"/>
    <xsl:variable name="raised" select="'^[x*×]?\s*10([⁺⁻]?[⁰¹²³⁴⁵⁶⁷⁸⁹]+)(.*)$'"/>
    <xsl:variable name="power" select="if (matches($small, $raised))
        then '10*' || translate(replace($small, $raised, '$1'), '⁺⁻⁰¹²³⁴⁵⁶⁷⁸⁹', '+-0123456789') || replace($small, $raised, '$2')
        else replace($small, '^[x*×]?\s*10[*^e]([+\-]?[0-9])', '10*$1')"/>
    <xsl:variable name="parts" select="tokenize($power, '/') ! replace(., '[&#xB5;&#x3BC;](\p{L}|\[)', 'u$1') ! replace(., '^mcg$', 'ug')
        ! replace(., '^cel$', '°c') ! replace(., 'mm\[hg\]', 'mmhg') ! replace(., '\[iu\]', 'iu')"/>
    <xsl:sequence select="replace(string-join($parts, '/'), '^1/', '/')"/>
  </xsl:function>

  <xsl:function name="fu:refuse" as="xs:string">
    <xsl:param name="reason" as="xs:string"/>
    <xsl:sequence select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'units: ' || $reason)"/>
  </xsl:function>

</xsl:stylesheet>
