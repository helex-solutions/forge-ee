<?xml version="1.0" encoding="UTF-8"?>
<!--
  The pages of main.xsl 1.0 to 9.0, with what they leave out or show wrongly.

  main.xsl draws some fifty types of document with templates that take the first of several values, that know some codes and not
  others, and that hardly ever look at a denied or cancelled entry. The published templates still draw the page, from a copy of the
  document:
  - An entry that is denied (negationInd) or cancelled is not in the copy, because the page would show it as a fact. After the
    page its name stands with [ei saa töödelda]. An entry whose yes or no the page itself writes stays (fm:own-mark); the no of
    any other question stands after the page (fm:is-question).
  - A consent to share data across the border has its decision under the title. A refusal has nothing else.
  - What the page leaves out stands after it, under the headings of the document: a second value, a unit, a result with a code that
    the page does not know, a question without an answer.
  - Two values that the page writes with nothing between them are set apart.

  How a left-out value is found: in the copy every name, text, number and unit has a tag of characters that the document does not
  have. The tags on the drawn page tell which values are on it; then they are taken away. The page is also drawn from a copy
  without tags. When the two differ in more than the length of a white space, a tag has changed the page: then only the numbers
  and units get one, or only the names and texts, and what has none is listed. So a tag can show a value twice, and never
  changes or hides one. A unit that the page leaves out is found by the tag of its number. When no page with those is the
  same and the document has a unit, the document is refused: without them a number would stand without its unit, and nothing
  would say so.

  The technique and the list are those of controls-resuscitation.xsl.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xmlns:map="http://www.w3.org/2005/xpath-functions/map"
    xmlns:ns="urn:hl7-org:v3"
    xmlns:fm="urn:forge-strict:main"
    xmlns:fs="urn:forge-strict:status" xmlns:fc="urn:forge-strict:countries"
    exclude-result-prefixes="#all">

  <xsl:import href="status.xsl"/><xsl:import href="countries.xsl"/>

  <xsl:param name="forge-strict-nonce" as="xs:string" select="''"/>

  <xsl:mode name="fm:copy" on-no-match="shallow-copy"/>
  <xsl:mode name="fm:clean" on-no-match="shallow-copy"/>
  <xsl:mode name="fm:bare" on-no-match="shallow-copy"/>

  <!-- Our own words, in the language of the document: Russian, English, else Estonian. -->
  <xsl:variable name="fm:NONE" as="xs:string" select="
      let $language := upper-case(normalize-space((/ns:ClinicalDocument/ns:languageCode/@code)[1]))
      return if ($language = 'RUS') then '[не указано]' else if ($language = 'ENG') then '[not recorded]' else '[ei ole märgitud]'"/>

  <!-- The place of a part that cannot be shown: the renderer writes the words and counts it. -->
  <xsl:variable name="fm:UNREADABLE" as="element()"><span data-forge-strict="{$forge-strict-nonce}:part"/></xsl:variable>

  <!-- ===== Tags ===== -->

  <!-- 65 characters of the private use area that the document does not have: 62 for letters and digits, then those before a value,
       before its key and after it. -->
  <xsl:variable name="fm:signs" as="xs:string" select="
      let $said := string-join((//text(), //@*))
      return string((for $block in 0 to 97
                     return codepoints-to-string((57344 + 65 * $block) to (57408 + 65 * $block))[translate($said, ., '') = $said])[1])"/>
  <xsl:variable name="fm:begin" as="xs:string" select="substring($fm:signs, 63, 1)"/>
  <xsl:variable name="fm:key" as="xs:string" select="substring($fm:signs, 64, 1)"/>
  <xsl:variable name="fm:end" as="xs:string" select="substring($fm:signs, 65, 1)"/>
  <xsl:variable name="fm:letters" as="xs:string" select="'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'"/>

  <!-- The key of a part of an element: n its name (displayName), t its text, x its number (extension), v its value, u its unit. -->
  <xsl:function name="fm:tag" as="xs:string">
    <xsl:param name="key" as="xs:string"/>
    <xsl:sequence select="$fm:key || translate($key, $fm:letters, $fm:signs) || $fm:end"/>
  </xsl:function>

  <xsl:function name="fm:tagged" as="xs:string">
    <xsl:param name="text" as="xs:string"/>
    <xsl:param name="key" as="xs:string"/>
    <xsl:sequence select="$fm:begin || $text || fm:tag($key)"/>
  </xsl:function>

  <xsl:function name="fm:untagged" as="xs:string">
    <xsl:param name="text" as="xs:string?"/>
    <xsl:sequence select="replace($text, $fm:begin || '|' || $fm:key || '[^' || $fm:end || ']*' || $fm:end, '')"/>
  </xsl:function>

  <!-- What is on the page: the keys of its tags, and all its text without white space, by which a contact is found. -->
  <xsl:function name="fm:shown" as="map(xs:string, item())">
    <xsl:param name="text" as="xs:string"/>
    <xsl:variable name="keys" as="xs:string*">
      <xsl:for-each select="tokenize($text, $fm:key)[position() gt 1]">
        <xsl:variable name="key" select="translate(substring-before(., $fm:end), $fm:signs, $fm:letters)"/>
        <xsl:sequence select="$key"/>
        <!-- A number of years, months, weeks or days: w says that its unit follows. -->
        <xsl:if test="ends-with($key, 'v') and matches(substring-after(., $fm:end), '^[\s\p{Zs}\[]{0,3}(aasta|kuu|näda|päev|(a|y|k|mo|p|d|n|wk)([^\p{L}]|$))')">
          <xsl:sequence select="substring($key, 1, string-length($key) - 1) || 'w'"/>
        </xsl:if>
      </xsl:for-each>
    </xsl:variable>
    <xsl:sequence select="map:merge((map{'': replace(fm:untagged($text), '[\s\p{Zs}]', '')}, distinct-values($keys) ! map{.: true()}))"/>
  </xsl:function>

  <!--
    For each key the words of the page from the last date before it up to it. A group of values has its date and age once, above it.
    With # after the key, the last kind of an entry before it, such as main illness, which the page writes above a group too.
    The words are joined only when they are asked for: a page without a date would have all of its text for each key.
  -->
  <xsl:function name="fm:headings" as="map(xs:string, function() as xs:string)">
    <xsl:param name="text" as="xs:string"/>
    <xsl:param name="kinds" as="xs:string*"/>
    <xsl:variable name="date" as="xs:string" select="'^.*[^\d](\d\d\.\d\d\.\d{4})'"/>
    <xsl:variable name="tokens" as="xs:string*" select="tokenize($text, $fm:end)[contains(., $fm:key)]"/>
    <!-- The words before each key, of one with a date from the last date on. -->
    <xsl:variable name="pieces" as="xs:string*" select="$tokens ! fm:untagged(replace(' ' || substring-before(., $fm:key), $date, '$1', 's'))"/>
    <xsl:iterate select="$tokens">
      <xsl:param name="since" as="xs:integer" select="1"/>
      <xsl:param name="kind" as="xs:string" select="''"/>
      <xsl:param name="found" as="map(xs:string, function() as xs:string)" select="map{}"/>
      <xsl:on-completion select="$found"/>
      <xsl:variable name="here" as="xs:integer" select="position()"/>
      <xsl:variable name="now" as="xs:integer" select="if (matches(' ' || substring-before(., $fm:key), $date, 's')) then $here else $since"/>
      <xsl:variable name="key" select="translate(substring-after(., $fm:key), $fm:signs, $fm:letters)"/>
      <xsl:variable name="words" select="fm:words(substring-before(., $fm:key))"/>
      <xsl:variable name="last" select="(sort($kinds[contains($words, .)], (), function($k) {string-length(tokenize($words, $k, 'q')[last()])})[1], $kind)[1]"/>
      <xsl:next-iteration>
        <xsl:with-param name="since" select="$now"/>
        <xsl:with-param name="kind" select="$last"/>
        <xsl:with-param name="found" select="map:put(map:put($found, $key, function() as xs:string {string-join(subsequence($pieces, $now, $here - $now + 1))}), $key || '#', function() as xs:string {$last})"/>
      </xsl:next-iteration>
    </xsl:iterate>
  </xsl:function>

  <xsl:function name="fm:is-lost" as="xs:boolean">
    <xsl:param name="fact" as="map(*)"/>
    <xsl:param name="shown" as="map(*)"/>
    <xsl:sequence select="if (exists($fact?contact)) then (some $part in $fact?contact satisfies not(contains($shown(''), replace($part, '[\s\p{Zs}]', ''))))
        else if (exists($fact?phrase)) then not(contains($shown(' '), ' ' || normalize-space(fm:words(string-join($fact?phrase ! string(.))))))
        else empty($fact?keys) or (some $key in $fact?keys satisfies not(map:contains($shown, $key)))"/>
  </xsl:function>

  <xsl:variable name="fm:statements" as="xs:string*"
      select="'observation', 'procedure', 'act', 'substanceAdministration', 'supply', 'encounter', 'organizer', 'observationMedia', 'regionOfInterest'"/>

  <xsl:function name="fm:is-statement" as="xs:boolean">
    <xsl:param name="e" as="node()"/>
    <xsl:sequence select="local-name($e) = $fm:statements"/>
  </xsl:function>

  <!-- An element that says something in its own text; it is taken as one. -->
  <xsl:function name="fm:is-text" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists($e/text()[normalize-space(.)] | $e[local-name() = ('text', 'originalText', 'desc')])
        and not($e/descendant-or-self::*[fm:is-statement(.)] or $e/self::ns:section or $e/self::ns:entry)"/>
  </xsl:function>

  <!-- ===== What is denied or cancelled ===== -->

  <xsl:function name="fm:negation" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="said" select="normalize-space($e/@negationInd)"/>
    <xsl:sequence select="if ($said = ('true', '1')) then 'true' else if ($said = ('false', '0') or empty($e/@negationInd)) then 'false' else 'unclear'"/>
  </xsl:function>

  <xsl:function name="fm:cancelled" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="status" select="fs:status($e)"/>
    <xsl:sequence select="$status = ('cancelled', 'nullified')
        or $status = ('aborted', 'held') and $e[not(self::ns:substanceAdministration)][@moodCode = ('INT', 'RQO', 'APT', 'ARQ', 'PRP', 'PRMS')]"/>
  </xsl:function>

  <!-- A relation to the entry above it that is denied: what is related then does not hold. -->
  <xsl:function name="fm:unrelated" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists($e/parent::*[not(fm:is-statement(.))]/@negationInd) and fm:negation($e/..) != 'false'"/>
  </xsl:function>

  <xsl:function name="fm:section-code" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="string($e/ancestor::ns:section[1]/ns:code[1]/@code)"/>
  </xsl:function>

  <!--
    A vaccination, or the dose of one, that was planned, stopped or paused, or has not begun; the page would show it as given. Most
    published samples mark a given one as active, so that stays.
  -->
  <xsl:function name="fm:is-vaccination" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fm:section-code($e) = ('IMM', '11369-6') and exists($e/self::ns:procedure/parent::ns:entry | $e/self::ns:substanceAdministration)"/>
  </xsl:function>
  <xsl:function name="fm:not-given" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fm:is-vaccination($e)
        and ($e/@moodCode != 'EVN' or fs:status($e) = ('aborted', 'held', 'suspended', 'new'))"/>
  </xsl:function>

  <!--
    An allergy, a contraindication or a vaccination says in an entry within it to what. Without any of these, the page would have a
    row that does not say what it is about.
  -->
  <xsl:function name="fm:lost-its-substance" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="substances" select="$e[self::ns:observation or self::ns:procedure][parent::ns:entry][fm:section-code(.) = ('ALL', 'CIND', 'IMM')]/ns:entryRelationship/ns:substanceAdministration"/>
    <xsl:sequence select="exists($substances) and (every $s in $substances satisfies fm:withheld($s))"/>
  </xsl:function>

  <!-- That the vaccinations have ended: the standard writes it with these very marks, planned and denied, and the page has its text. -->
  <xsl:function name="fm:is-end" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists($e/self::ns:procedure[ns:code/@code = '171258008'])"/>
  </xsl:function>

  <!--
    An entry that says itself that it is not known, and has a value all the same. "Not applicable" and "no information" also stand on
    entries without one, whose text the page shows; but a procedure or a medicine has no value, and would read as done or given
    as soon as it says which or when. The European summary writes an empty one for "no data".
  -->
  <xsl:function name="fm:is-named-work" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists(($e/self::ns:procedure | $e/self::ns:substanceAdministration)/(descendant::*[not(self::ns:templateId or self::ns:statusCode or self::ns:reference)]/(@code | @displayName | @value)[normalize-space(.)]
        | descendant::ns:originalText[normalize-space(.)] | ns:consumable//*:name[normalize-space(.)]))"/>
  </xsl:function>
  <xsl:function name="fm:unknown" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="reason" select="normalize-space($e/@nullFlavor)"/>
    <xsl:sequence select="$reason != '' and not(fm:own-mark($e))
        and (not($reason = ('NA', 'NI')) or fm:is-question($e) or fm:is-named-work($e) or exists($e/ns:value[@value or @code or * or normalize-space(.)]))"/>
  </xsl:function>

  <!--
    An entry whose yes or no the page itself writes beside the question: whether a finding is negative, a movement clicks, teeth are
    intact, the mouth is treated, a bitten person's animal is watched, a mother was treated. The page knows only "true" and "false";
    the copy has these words for 1 and 0 too. A finding of a tooth with a value is a diagnosis and no question: denied, it is no fact.
    The dental pages write the yes or no of two questions about all the teeth, and never one of a finding (dental.xsl).
  -->
  <xsl:variable name="fm:DENTAL" as="xs:boolean" select="false()"/>
  <xsl:function name="fm:own-mark" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="code" select="$e/ns:code/@code"/>
    <xsl:variable name="section" select="$e/ancestor::ns:section[1]/ns:code/@code"/>
    <xsl:variable name="over" select="$e/../../ns:code/@code"/>
    <xsl:sequence select="
        exists($e/self::ns:observation) and (
             starts-with($e/ns:code[1]/@codeSystem, '1.3.6.1.4.1.28284.6.2.1.37') and $e/parent::ns:entry
             or $code = '51481005' and $e/parent::ns:entryRelationship
             or $code = '276396009' and $e/ns:methodCode/@code = ('109638009', '1284000')
             or $over = '298376001' and $e/ns:targetSiteCode/@code = ('362626009', '362627000') and $e/ns:methodCode/@code = ('109638009', '1284000')
             or (if ($fm:DENTAL) then $over = '34043003' and $code = ('163151002', '251333000')
                 else $over = '270479002' and $code = ('278651003', '251333000') and empty($e/ns:value))
             or $section = 'SUM' and $code = '90910008'
             or $code = '278430006'
             or $over = ('95898004', '31986002') and $code = '159828007'
             or $over = '288252009' and $code = ('416234007', '129429009', '69840006')
             or $section = '420721002' and $code = '416234007'
             or $section = '64572001' and $code = ('289908002', '427314002'))
        or exists($e/self::ns:procedure) and ($section = '64572001' and $code = '171074006' or $section = '304250009' and $e/parent::ns:entry)"/>
  </xsl:function>

  <!--
    Another question whose negationInd is its answer, as the standard says of each: whether the patient snores, is tired by day,
    stops breathing or has a receding chin; whether the caecum was reached and tissue was sent for histology; whether the teeth
    are intact; the use of drugs; whether MRSA or ESBL is carried; whether a medicine is taken at this time of day. The page does
    not write the answer.
  -->
  <xsl:function name="fm:is-question" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="code" select="$e/ns:code/@code"/>
    <xsl:sequence select="fm:own-mark($e)
        or exists($e/self::ns:observation) and $code = ('SNOR', 'TIRED', 'BRHALTS', 'VMR', 'REACH_CECUM', '163151002', '251333000', '228366006', '432415000', '762988003')
        or exists($e/self::ns:act) and $code = ('168395004', '18629005')"/>
  </xsl:function>
  <!-- Such a question with the answer no. It is not on the page, which would show it without the no. -->
  <xsl:function name="fm:is-no" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fm:is-question($e) and not(fm:own-mark($e)) and fm:negation($e) = 'true'
        and not(fm:cancelled($e) or fm:unrelated($e) or normalize-space($e/@nullFlavor) != '')"/>
  </xsl:function>

  <!-- The answers to one question, of which the page shows one, or all in one place. -->
  <xsl:function name="fm:same-question" as="element()*">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="$e/../../*/*[node-name(.) = node-name($e)][fm:own-mark(.)][string(ns:code/@code) = string($e/ns:code/@code)]
        [string(ns:methodCode[1]/@code) = string($e/ns:methodCode[1]/@code)][string(ns:targetSiteCode[1]/@code) = string($e/ns:targetSiteCode[1]/@code)]"/>
  </xsl:function>

  <!--
    Not on the page as a fact: denied, cancelled, or a mark that is neither yes nor no. An answer that the page writes itself stays
    when it is yes or no; without either (nullFlavor) the page would write yes, and with two different ones it would write one of them.
  -->
  <xsl:function name="fm:withheld" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fm:cancelled($e) or fm:unrelated($e) or fm:not-given($e) or fm:negation($e) = 'unclear' or fm:unknown($e)
        or fm:lost-its-substance($e) or fm:is-undecided($e) or fm:is-no-will($e)
        or (if (fm:is-end($e)) then fm:negation($e) = 'false'
            else if (fm:own-mark($e)) then fm:unanswered($e) or not($e/parent::ns:entryRelationship and $e/ns:code/@code = '51481005')
                and count(distinct-values(fm:same-question($e)[not(fm:cancelled(.) or fm:unanswered(.))] ! fm:negation(.))) gt 1
            else fm:negation($e) = 'true')"/>
  </xsl:function>

  <!-- A question to which the document has no answer. The page has words of its own for one reason, no information (NI). -->
  <xsl:function name="fm:unanswered" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fm:is-question($e) and normalize-space($e/@nullFlavor) != ''
        and not($e/@nullFlavor = 'NI' and ($e/ns:code/@code = '159828007' or $e/self::ns:procedure[ancestor::ns:section[1]/ns:code/@code = '304250009']))"/>
  </xsl:function>

  <!-- ===== A consent to share data across the border ===== -->

  <xsl:function name="fm:is-consent" as="xs:boolean">
    <xsl:param name="document" as="element()?"/>
    <xsl:sequence select="$document/ns:code/@code = '57016-8' or $document/ns:templateId/@extension/matches(., '^1\.3\.6\.1\.4\.1\.28284\.6\.1\.1\.270(\.|$)') = true()"/>
  </xsl:function>

  <!--
    The decision of one entry: false is the consent and true the refusal. It is unclear when the entry has not one act with one mark,
    or its act is unknown, planned or has a status that does not count (fs:decided), its end cannot be read, or something within it is denied. The certificates have the same rule.
    A consent to share data across the border must say "true" or "false" there: the page knows no other mark, so 1 and 0 are unclear,
    but they still contradict another entry. A consent holds beside a refusal that was withdrawn (fm:withdrawn), and beside no other: one that
    is stopped, paused, planned or unknown, or whose mark, status or end cannot be read, may still hold.
    Where the page has no line with the decision (7.0 to 9.0), any mark but "false" makes the whole declaration a refusal, as on the certificates
    of these versions (rule 9g of the specification): the title and the words alone, and nothing of a consent beside it.
  -->
  <xsl:function name="fm:is-refused-whole" as="xs:boolean">
    <xsl:param name="document" as="element()?"/>
    <xsl:sequence select="not($fm:SAYS-DECISION) and exists($document) and fm:is-consent($document)
        and exists($document//ns:structuredBody/descendant-or-self::*/@negationInd[normalize-space(.) != 'false'])"/>
  </xsl:function>
  <xsl:function name="fm:decision" as="xs:string">
    <xsl:param name="entry" as="element()"/>
    <xsl:variable name="own" select="fm:own-decision($entry)"/>
    <xsl:sequence select="if (fm:is-refused-whole(root($entry)/ns:ClinicalDocument)) then 'true' else if ($own = 'unclear' or fm:is-consent(root($entry)/ns:ClinicalDocument) and not($entry/ns:act/@negationInd/normalize-space(.) = ('true', 'false'))
        or (some $other in $entry/ancestor::ns:structuredBody//ns:entry[fm:same-matter(., $entry)] satisfies (if ($own = 'true') then fm:own-decision($other) = 'false' else fm:may-refuse($other)))
        or $own = 'false' and fm:is-consent(root($entry)/ns:ClinicalDocument)
          and (some $other in $entry/ancestor::ns:structuredBody//ns:entry[fm:may-refuse(.)] satisfies fc:names-none($other//ns:participantRole) or fc:may-be-refused($entry//ns:participantRole/ns:code, $other//ns:participantRole/ns:code,
            $entry/ancestor::ns:structuredBody//ns:participantRole/ns:code))) then 'unclear' else $own"/>
  </xsl:function>
  <!-- Any act that is not marked as a consent throughout, unless each act of the entry was withdrawn. -->
  <xsl:function name="fm:may-refuse" as="xs:boolean">
    <xsl:param name="entry" as="element()"/>
    <xsl:variable name="acts" select="$entry/*[fm:is-statement(.)]"/>
    <xsl:sequence select="exists($acts) and not(every $act in $acts satisfies fm:withdrawn($act))
        and ((some $act in $acts satisfies empty($act/@negationInd)) or (some $mark in $entry//@negationInd satisfies fm:negation($mark/..) != 'false'))"/>
  </xsl:function>
  <!-- Cancelled, or replaced by another. Of two statuses that do not agree nobody can tell. -->
  <xsl:function name="fm:withdrawn" as="xs:boolean">
    <xsl:param name="act" as="element()"/>
    <xsl:variable name="status" select="fs:status($act)"/>
    <xsl:sequence select="exists($status) and not(fs:unknown($act)) and (every $one in $status satisfies $one = ('cancelled', 'nullified', 'obsolete'))"/>
  </xsl:function>
  <!--
    Whether two entries decide on one matter: for the same country or institution, or by the same act when one of them names none.
    When they do not agree, nobody can tell which of them holds. An act without a code may be on anything. Of two countries
    one of which has its code alone and the other its name alone nobody can tell either, unless the list of countries knows both, as on
    the certificates. The same letters in two code systems are not one country then.
  -->
  <xsl:function name="fm:same-matter" as="xs:boolean">
    <xsl:param name="a" as="element()"/>
    <xsl:param name="b" as="element()"/>
    <xsl:variable name="code-a" select="$a/ns:act/ns:code/@code/normalize-space(.)"/>
    <xsl:variable name="code-b" select="$b/ns:act/ns:code/@code/normalize-space(.)"/>
    <xsl:variable name="for-a" select="fm:parties($a)"/>
    <xsl:variable name="for-b" select="fm:parties($b)"/>
    <xsl:variable name="named-a" select="fm:party-names($a)"/>
    <xsl:variable name="named-b" select="fm:party-names($b)"/>
    <xsl:sequence select="if (exists(($for-a, $named-a)) and exists(($for-b, $named-b))) then ($for-a = $for-b or $named-a = $named-b
            or empty(($for-a, $named-b)) or empty(($for-b, $named-a))) and not(fc:apart($a//ns:participantRole/ns:code, $b//ns:participantRole/ns:code,
              root($a)//ns:structuredBody//ns:participantRole/ns:code)) else $code-a = $code-b or empty($code-a) or empty($code-b)"/>
  </xsl:function>
  <xsl:function name="fm:parties" as="xs:string*">
    <xsl:param name="entry" as="element()"/>
    <xsl:sequence select="$entry//ns:participantRole/(ns:code/@code | ns:id/@extension)/fm:same-text(.)[. != '']"/>
  </xsl:function>
  <!-- A name or a code as a reader sees it: capitals, kinds of space and marks that do not show make no other one. -->
  <xsl:function name="fm:same-text" as="xs:string">
    <xsl:param name="text" as="xs:string"/>
    <xsl:sequence select="lower-case(normalize-space(replace(normalize-unicode($text, 'NFKC'), '\p{Cf}', '')))"/>
  </xsl:function>
  <xsl:function name="fm:party-names" as="xs:string*">
    <xsl:param name="entry" as="element()"/>
    <xsl:sequence select="$entry/descendant-or-self::ns:participantRole/ns:code/@displayName/fm:same-text(.)[. != '']"/>
  </xsl:function>
  <!-- What an entry says itself. -->
  <xsl:function name="fm:own-decision" as="xs:string">
    <xsl:param name="entry" as="element()"/>
    <xsl:variable name="act" select="$entry/*[fm:is-statement(.)]"/>
    <xsl:sequence select="
        if (count($act) = 1 and count($entry//ns:act) = 1 and $act/self::ns:act[normalize-space(@negationInd) = ('true', 'false', '1', '0')] and not($entry//@nullFlavor[parent::ns:act or parent::ns:entry])
            and not($act/@moodCode != 'EVN') and $act/fs:decided(.) and not($entry//*/fs:status(.) = ('cancelled', 'nullified', 'aborted', 'held', 'suspended', 'obsolete'))
            and not(fm:unread-end($act)) and (every $mark in $entry//@negationInd except $act/@negationInd satisfies fm:negation($mark/..) = fm:negation($act)))
        then fm:negation($act) else 'unclear'"/>
  </xsl:function>

  <!--
    A will on organs, the body after death or blood, or on data for the Ministry of Defence. An entry without one clear decision
    is no consent there either: its name and its text would read as one.
  -->
  <xsl:function name="fm:is-will" as="xs:boolean">
    <xsl:param name="document" as="element()?"/>
    <xsl:sequence select="$document/ns:code/@code = ('18', '18.1', '18.2', '18.3', '88') or $document/ns:templateId/@extension/matches(., '^1\.3\.6\.1\.4\.1\.28284\.6\.1\.1\.(129|265|266|267|298)(\.|$)') = true()"/>
  </xsl:function>
  <xsl:function name="fm:is-no-will" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists($e/parent::ns:entry) and fm:is-will(root($e)/ns:ClinicalDocument) and fm:decision($e/..) = 'unclear'"/>
  </xsl:function>

  <!--
    The end of a decision, and whether there is one that nobody can read. NA, NI and PINF say that it has none. A will on organs,
    the body or blood has it in the time of its document, whose low is the day on which it was written; the page has neither.
  -->
  <xsl:function name="fm:high" as="element()*">
    <xsl:param name="act" as="element()"/>
    <xsl:sequence select="$act/ns:effectiveTime/ns:high, root($act)/ns:ClinicalDocument[starts-with(ns:code[1]/@code, '18')][fm:is-will(.)]/ns:effectiveTime/ns:high"/>
  </xsl:function>
  <xsl:function name="fm:end" as="xs:string">
    <xsl:param name="act" as="element()"/>
    <xsl:sequence select="string((fm:high($act)/@value/normalize-space(.))[. != ''][1])"/>
  </xsl:function>
  <xsl:function name="fm:unread-end" as="xs:boolean">
    <xsl:param name="act" as="element()"/>
    <xsl:sequence select="exists(fm:high($act)[if (fm:has(@value)) then not(fm:is-moment(@value)) else not(@nullFlavor = ('NA', 'NI', 'PINF'))])"/>
  </xsl:function>
  <!-- The page may be read on any day, so only a decision that had ended before the day of its document is said to have held. -->
  <xsl:function name="fm:until" as="xs:string">
    <xsl:param name="act" as="element()"/>
    <xsl:variable name="end" select="fm:end($act)"/>
    <xsl:variable name="written" select="substring(root($act)/ns:ClinicalDocument/ns:effectiveTime/(@value, ns:low/@value)[1], 1, 8)"/>
    <xsl:sequence select="if ($end = '') then '' else (if (substring($end, 1, 8) lt $written) then ' (kehtis kuni ' else ' (kehtiv kuni ') || fm:time($end) || ')'"/>
  </xsl:function>
  <!-- A country without a name has its code, as on the certificates. -->
  <xsl:function name="fm:countries" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="string-join($e//ns:participantRole/ns:code/(@displayName, @code)[normalize-space(.)][1] ! normalize-space(.), ', ')"/>
  </xsl:function>

  <!--
    The country of an entry that neither the list nor the document knows (fc:unknown), or nothing. With its dates when the entry has
    the words: a reader then sees all that the document says of it (product owner, 2026-12-26). So has a consent for a known country
    beside a refusal for an unknown one, without the message that its code is missing.
  -->
  <xsl:function name="fm:unknown-country" as="xs:string?">
    <xsl:param name="entry" as="element()"/>
    <xsl:param name="dates" as="xs:boolean"/>
    <xsl:variable name="codes" select="$entry//ns:participantRole/ns:code"/>
    <xsl:variable name="time" select="$entry/ns:act[1]/ns:effectiveTime"/>
    <xsl:variable name="moments" as="xs:string?" select="if (not($dates)) then () else fc:period(
        $time[1]/ns:low[1]/@value[fm:is-moment(.)] ! fm:time(.),
        $time[1]/ns:high[1]/@value[fm:is-moment(.)] ! fm:time(.), fs:word('alates', $entry), fs:word('kuni', $entry))"/>
    <xsl:variable name="body" select="$entry/ancestor::ns:structuredBody"/>
    <xsl:variable name="all" select="$body//ns:participantRole/ns:code"/>
    <xsl:variable name="unknown" select="exists(if (fm:may-refuse($entry)) then fc:unsaid($codes, $all) else fc:unknown($codes, $all))"/>
    <xsl:if test="$unknown or $dates and exists($codes/fc:signs(.)) and fm:own-decision($entry) = 'false'
        and exists(fc:unsaid($body//ns:entry[fm:may-refuse(.)]//ns:participantRole/ns:code, $all))">
      <xsl:sequence select="'Riik: ' || string-join(($codes[exists(fc:signs(.))] ! fc:place(.), $moments), ', ') || (if ($unknown) then ' [' || fs:word('Kood puudub', $entry) || ']' else '')"/>
    </xsl:if>
  </xsl:function>

  <!--
    Whether the decision has its line. From 7.0 on the certificates have none, and a refusal has the words, with its country, until
    the publisher has said how it is to be read (controls-main-7.0.xsl). The page has the end of each consent beside its country.
  -->
  <xsl:variable name="fm:SAYS-DECISION" as="xs:boolean" select="true()"/>

  <!-- The decision of the document: that of all its entries, none when it has no mark at all, else unclear. -->
  <xsl:function name="fm:decided" as="xs:string">
    <xsl:param name="body" as="element()"/>
    <xsl:variable name="sections" select="$body//ns:section"/>
    <xsl:variable name="entries" select="$sections/ns:entry"/>
    <xsl:variable name="decisions" select="distinct-values($entries ! fm:decision(.))"/>
    <xsl:sequence select="if (fm:is-refused-whole(root($body)/ns:ClinicalDocument)) then 'true'
        else if (empty($body//@negationInd) and empty($entries//@nullFlavor)) then 'none'
        else if (count($decisions) = 1 and (every $s in $sections satisfies $s/ns:entry)
            and (every $mark in $body//@negationInd satisfies fm:negation($mark/..) = $decisions)) then $decisions else 'unclear'"/>
  </xsl:function>

  <!-- An entry of such a document that is no plain consent. -->
  <xsl:function name="fm:is-undecided" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists($e/parent::ns:entry) and fm:is-consent(root($e)/ns:ClinicalDocument) and fm:decision($e/..) != 'false'"/>
  </xsl:function>

  <xsl:template match="ns:structuredBody[fm:is-consent(ancestor::ns:ClinicalDocument)]" mode="fm:copy">
    <xsl:copy>
      <xsl:apply-templates select="@*" mode="#current"/>
      <xsl:attribute name="fm-decision" select="fm:decided(.)"/>
      <xsl:apply-templates mode="#current"/>
    </xsl:copy>
  </xsl:template>

  <!-- What stands under the title: the decision, or for each entry without a plain consent its country and the words. -->
  <xsl:template name="fm:decision-lines">
    <xsl:param name="body" as="element()"/>
    <xsl:param name="sections" as="element()*" select="$body//ns:section"/>
    <xsl:variable name="decision" select="fm:decided($body)"/>
    <xsl:choose>
      <xsl:when test="$decision = 'none'"><li>Otsus: <xsl:value-of select="$fm:NONE"/></li></xsl:when>
      <xsl:when test="$decision = 'true' and not($fm:SAYS-DECISION)"><li><xsl:copy-of select="$fm:UNREADABLE"/></li></xsl:when>
      <xsl:when test="$decision != 'unclear' and $fm:SAYS-DECISION">
        <xsl:variable name="acts" select="$body//ns:entry/ns:act"/>
        <xsl:variable name="agree" select="count(distinct-values($acts ! fm:end(.))) = 1"/>
        <li>Otsus: <xsl:value-of select="(if ($decision = 'true') then 'keeldumine' else 'nõusolek') || (if ($agree) then fm:until($acts[1]) else '')"/></li>
        <!-- The page has the end of a consent beside its country, and nothing of a refusal. -->
        <xsl:for-each select="$acts[not($agree)][$decision = 'true']">
          <li>Riik: <xsl:value-of select="fm:countries(.)"/><xsl:if test="not(fm:countries(.))"><xsl:copy-of select="$fm:UNREADABLE"/></xsl:if><xsl:value-of select="fm:until(.)"/></li>
        </xsl:for-each>
        <!-- The whole text of a refusal, below its decision; without that it would read as a consent. -->
        <xsl:for-each select="$sections[$decision = 'true']">
          <xsl:call-template name="fm:section-text"><xsl:with-param name="whole" select="true()"/></xsl:call-template>
        </xsl:for-each>
      </xsl:when>
      <xsl:when test="$decision = 'false'"/>
      <xsl:otherwise>
        <xsl:variable name="unclear" select="$body//ns:entry[fm:decision(.) != 'false']"/>
        <xsl:for-each select="$unclear, $body[empty($unclear)]">
          <xsl:variable name="country" select="string(self::ns:entry/fm:countries(.))"/>
          <xsl:variable name="unknown" select="self::ns:entry/fm:unknown-country(., true())"/>
          <li><xsl:value-of select="if (exists($unknown)) then $unknown || ' ' else if ($country) then 'Riik: ' || $country || ' ' else 'Otsus: '"/><xsl:copy-of select="$fm:UNREADABLE"/></li>
        </xsl:for-each>
      </xsl:otherwise>
    </xsl:choose>
    <!-- A consent that stands, for a country that nobody knows. -->
    <xsl:for-each select="$body//ns:entry[fm:decision(.) = 'false']/fm:unknown-country(., false())"><li><xsl:value-of select="."/></li></xsl:for-each>
  </xsl:template>

  <!--
    Whether the page would cut the text. It has only what stands in the content of a paragraph itself, so of "I do <b>not</b> agree" it
    would have "I do agree". The lists and tables of the text repeat the entries; what they say beyond these stands in the list after the page.
  -->
  <xsl:function name="fm:is-cut" as="xs:boolean">
    <xsl:param name="body" as="element()"/>
    <xsl:sequence select="exists($body//ns:section/ns:text//text()[normalize-space(.)][not(ancestor::ns:list or ancestor::ns:table)]
        [not(parent::ns:content/parent::ns:paragraph/parent::ns:text)])"/>
  </xsl:function>

  <!--
    The page of the published template: a refusal has the title alone, since the text of the page would read as a consent. A text that
    the page would cut stands there as a whole, in place of its rows.
  -->
  <xsl:template match="ns:structuredBody[@fm-decision]" mode="willhealthcare_epSOS" priority="5">
    <xsl:param name="fm:document" as="element()" tunnel="yes"/>
    <xsl:variable name="drawn"><xsl:next-match/></xsl:variable>
    <xsl:variable name="lines" as="element()*">
      <xsl:call-template name="fm:decision-lines"><xsl:with-param name="body" select="($fm:document//ns:structuredBody)[1]"/></xsl:call-template>
    </xsl:variable>
    <xsl:variable name="body" select="($fm:document//ns:structuredBody)[1]"/>
    <xsl:variable name="text" as="element()*">
      <xsl:for-each select="$body[not(current()/@fm-decision = 'true')][fm:is-cut(.)]//ns:section">
        <xsl:call-template name="fm:section-text"><xsl:with-param name="whole" select="true()"/></xsl:call-template>
      </xsl:for-each>
    </xsl:variable>
    <xsl:apply-templates select="$drawn" mode="fm:decided">
      <xsl:with-param name="unclear" select="@fm-decision = 'unclear'" tunnel="yes"/>
      <xsl:with-param name="text" select="$text" tunnel="yes"/>
      <xsl:with-param name="title" select="($drawn//tr[td/span[@class = 'title']])[1]" tunnel="yes"/>
      <xsl:with-param name="lines" select="$lines" tunnel="yes"/>
      <xsl:with-param name="refused" select="@fm-decision = 'true'" tunnel="yes"/>
    </xsl:apply-templates>
  </xsl:template>
  <xsl:mode name="fm:decided" on-no-match="shallow-copy"/>
  <xsl:template match="tr" mode="fm:decided">
    <xsl:param name="title" as="element()?" tunnel="yes"/>
    <xsl:param name="lines" as="element()*" tunnel="yes"/>
    <xsl:param name="refused" as="xs:boolean" tunnel="yes"/>
    <xsl:param name="text" as="element()*" tunnel="yes"/>
    <xsl:param name="unclear" as="xs:boolean" tunnel="yes"/>
    <!-- A row of the text, and the empty one above it. -->
    <xsl:variable name="is-text" select="function($row) {exists($row[.. is $title/..]/td[@class = 'rowValue'][not(.//table)])}"/>
    <xsl:variable name="replaced" select="exists($text) and ($is-text(.) or not(matches(., '[^\s\p{Zs}]')) and $is-text(following-sibling::tr[1]))"/>
    <xsl:if test="not($refused or $replaced) or . is $title or .//tr[. is $title]"><xsl:next-match/></xsl:if>
    <xsl:if test=". is $title">
      <xsl:for-each select="$lines"><tr><td><xsl:copy-of select="node()"/><xsl:value-of select="fm:tag('decision')"/></td></tr></xsl:for-each>
      <!-- The text can still name the country and the dates of a consent that has the words (product owner, 2026-12-24). -->
      <xsl:if test="$unclear and (exists($text) or ../tr[$is-text(.)][matches(., '[^\s\p{Zs}]')])"><tr><td><xsl:value-of select="$fm:AS-WRITTEN"/></td></tr></xsl:if>
      <xsl:for-each select="$text"><tr><td class="rowValue"><xsl:copy-of select="node()"/><xsl:value-of select="fm:tag('whole')"/></td></tr></xsl:for-each>
    </xsl:if>
  </xsl:template>

  <!-- ===== The copy for the page ===== -->

  <!-- What gets a tag: 3 numbers and units; 2 these and names and texts; 1 names and texts; 0 nothing. -->
  <xsl:template match="/ns:ClinicalDocument" mode="fm:copy">
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <xsl:attribute name="fm-copy" select="'true'"/>
      <xsl:apply-templates mode="#current"/>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="ns:structuredBody//*" mode="fm:copy">
    <xsl:param name="back" as="xs:string" tunnel="yes" select="''"/>
    <xsl:copy>
      <xsl:apply-templates select="@*" mode="#current"/>
      <!-- A question without an answer has none that would fill its place. -->
      <xsl:if test="$back and not(@negationInd) and fm:is-statement(.) and fm:own-mark(.)"><xsl:attribute name="negationInd" select="'true'"/></xsl:if>
      <xsl:attribute name="fm-id" select="generate-id()"/>
      <!-- Said by the document itself: the copy can also lack what is withheld. -->
      <xsl:if test="fm:is-empty-result(.) and not(fm:is-stopped(..))"><xsl:attribute name="fm-empty" select="if (fm:not-recorded(.)) then 'true' else 'part'"/></xsl:if>
      <xsl:apply-templates mode="#current"/>
    </xsl:copy>
  </xsl:template>

  <!-- Whether a statement has a place for a value and nothing in it: no number, text or code, also not in a bound or a part. -->
  <xsl:function name="fm:is-empty-result" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists($e/self::ns:value/parent::ns:observation) and normalize-space($e) = ''
        and not($e/descendant-or-self::*/(@value, @code, @displayName) ! normalize-space(.) != '')"/>
  </xsl:function>

  <!--
    Whether it is certain that nothing was recorded there: no reason that says more, no text beside it, and none of these and no
    result of the same parameter on another level, which the cell of the table does not show.
  -->
  <xsl:function name="fm:not-recorded" as="xs:boolean">
    <xsl:param name="value" as="element()"/>
    <xsl:variable name="level" select="count($value/ancestor::ns:observation)"/>
    <xsl:sequence select="not(fm:says-more($value))
        and empty($value/ancestor::ns:observation[not(ancestor::ns:observation)]/descendant-or-self::ns:observation
          [count(ancestor-or-self::ns:observation) != $level]/ns:value[fm:says-more(.)])"/>
  </xsl:function>
  <!--
    The same for the list after the page, which has observations of every kind: another level counts only when it has no name
    of its own, so that it can be nothing but a result of the same thing.
  -->
  <xsl:function name="fm:none-of-parameter" as="xs:boolean">
    <xsl:param name="value" as="element()"/>
    <xsl:variable name="nameless" select="function($o as element()) as xs:boolean { empty($o/ns:code[normalize-space(@code) != ''][not(@code = 'ANA')]) }"/>
    <xsl:variable name="holder" select="($value/ancestor::ns:observation[not($nameless(.))][1], $value/..)[1]"/>
    <xsl:sequence select="not(fm:says-more($value))
        and empty($holder/descendant-or-self::ns:observation[every $o in (ancestor-or-self::ns:observation intersect $holder/descendant::*) satisfies $nameless($o)]
          [not(. is $value/..)]/ns:value[fm:says-more(.)])"/>
  </xsl:function>
  <xsl:function name="fm:says-more" as="xs:boolean">
    <xsl:param name="value" as="element()"/>
    <xsl:sequence select="not(fm:is-empty-result($value)) or not(fm:says-unknown($value)) or $value/../ns:text ! fs:has-text(.) = true()"/>
  </xsl:function>
  <xsl:function name="fm:says-unknown" as="xs:boolean">
    <xsl:param name="value" as="element()"/>
    <xsl:sequence select="empty($value/descendant-or-self::*/@nullFlavor/upper-case(normalize-space(.))[not(. = ('', 'NI', 'UNK', 'NASK', 'ASKU', 'NAV', 'NA'))])"/>
  </xsl:function>

  <!--
    For the laboratory table of the page. A ratio is whole when both of its parts have a number, or the same end. Of a half
    one the page writes nothing, or a sign alone.
  -->
  <xsl:function name="fm:is-half" as="xs:boolean">
    <xsl:param name="ratio" as="element()"/>
    <xsl:variable name="parts" select="$ratio/(ns:numerator, ns:denominator)"/>
    <xsl:sequence select="exists($parts/descendant-or-self::*/@value[normalize-space(.)]) and count($parts[fm:has(@value)]) lt 2
        and (every $side in ('low', 'high') satisfies count($parts[*[local-name() = $side][fm:has(@value)]]) lt 2)"/>
  </xsl:function>
  <!-- Whether a reference range says something that the page can write: a text, or a value that is no half ratio. -->
  <xsl:function name="fm:is-told" as="xs:boolean">
    <xsl:param name="range" as="element()"/>
    <xsl:sequence select="exists($range/ns:text[normalize-space(.)]) or exists($range/ns:value[not(fm:is-half(.))]
        [normalize-space(.) or descendant-or-self::*/(@value, @displayName)[normalize-space(.)]])"/>
  </xsl:function>

  <!--
    Whether these ranges are two references that can be read and differ: other values, another text, or a text in one and a value in
    another. The table has one place for them.
  -->
  <xsl:function name="fm:ranges-apart" as="xs:boolean">
    <xsl:param name="ranges" as="element()*"/>
    <xsl:variable name="values" select="$ranges/ns:value[fm:is-whole(.)]"/>
    <xsl:variable name="texts" select="distinct-values(($ranges except $values/..)/ns:text ! lower-case(fm:plain(.))[. != ''])"/>
    <xsl:sequence select="count(distinct-values($values ! fm:range-key(.))) gt 1 or exists($values) and fm:lone-unit($ranges) or count($texts) gt 1 or exists($values) and exists($texts)"/>
  </xsl:function>
  <!-- Whether a range has only a unit, and none that another one has: it can be the unit that is missing there. -->
  <xsl:function name="fm:lone-unit" as="xs:boolean">
    <xsl:param name="ranges" as="element()*"/>
    <xsl:variable name="whole" select="$ranges/ns:value[fm:is-whole(.)]"/>
    <xsl:variable name="known" select="$whole//@unit ! fm:plain(.)"/>
    <xsl:sequence select="exists(($ranges except $whole/..)/ns:value[not(fm:is-half(.))]//@unit ! fm:plain(.)[not(. = ('', '1', $known))])"/>
  </xsl:function>
  <!-- What the document says. The page is drawn with tags too, and has to be the same page then: values are compared without them. -->
  <xsl:function name="fm:plain" as="xs:string">
    <xsl:param name="said" as="node()"/>
    <xsl:sequence select="normalize-space(fm:untagged(string($said)))"/>
  </xsl:function>
  <!-- Whether a value of a range says something, and not half a ratio. An empty one hides no other. -->
  <xsl:function name="fm:is-whole" as="xs:boolean">
    <xsl:param name="value" as="element()"/>
    <xsl:sequence select="not(fm:is-half($value)) and (normalize-space($value) != ''
        or exists($value/descendant-or-self::*/(@value, @displayName, @code)[normalize-space(.)]))"/>
  </xsl:function>
  <!-- The same bounds in the same unit are the same range, wherever the unit stands. -->
  <xsl:function name="fm:range-key" as="xs:string">
    <xsl:param name="value" as="element()"/>
    <xsl:sequence select="string-join(($value/descendant-or-self::*[(@value, @code, @displayName)[normalize-space(.)]]
        ! string-join((ancestor-or-self::*[. >> $value]/local-name(), (@value, @code, @displayName, @inclusive) ! (local-name() || '=' || fm:plain(.))), ' '),
        fm:plain($value), distinct-values($value//@unit[fm:has(.)] ! (string((ancestor::ns:numerator, ancestor::ns:denominator)/local-name()) || ' ' || fm:plain(.)))), '|')"/>
  </xsl:function>

  <!--
    What is withheld is not in the copy. The page that only tells where such a thing would stand (fm:gaps) has it, of one kind at
    a time: those that say that they know nothing, whose place says "not recorded", or all else.
  -->
  <xsl:function name="fm:way" as="xs:string">
    <xsl:param name="withheld" as="element()"/>
    <xsl:sequence select="if (fm:is-statement($withheld) and fm:unanswered($withheld) and not(fm:cancelled($withheld) or fm:unrelated($withheld))) then 'unknown' else 'withheld'"/>
  </xsl:function>
  <xsl:template match="ns:structuredBody//*[fm:is-statement(.)][fm:withheld(.)]" mode="fm:copy" priority="3">
    <xsl:param name="back" as="xs:string" tunnel="yes" select="''"/>
    <xsl:if test="$back = fm:way(.)"><xsl:next-match/></xsl:if>
  </xsl:template>

  <!-- A right or a count that is marked as unknown and has a value all the same: the page would give the value. -->
  <xsl:function name="fm:is-unknown-criterion" as="xs:boolean">
    <xsl:param name="e" as="element()?"/>
    <xsl:sequence select="exists($e/self::ns:criterion[(.., ., ns:value)/@nullFlavor[normalize-space(.)]]/ns:value[@value or @code or @displayName or * or normalize-space(.)])"/>
  </xsl:function>
  <xsl:template match="ns:structuredBody//ns:precondition[fm:is-unknown-criterion(ns:criterion[1])]" mode="fm:copy" priority="3">
    <xsl:param name="back" as="xs:string" tunnel="yes" select="''"/>
    <xsl:if test="$back = 'withheld'"><xsl:next-match/></xsl:if>
  </xsl:template>

  <!-- What held only such entries goes with them: the page counts its rows by it, and takes an empty one for a consent. -->
  <xsl:template match="ns:structuredBody//*[self::ns:entry or self::ns:entryRelationship or self::ns:component][*[fm:is-statement(.)]]
      [every $s in *[fm:is-statement(.)] satisfies fm:withheld($s)]" mode="fm:copy" priority="4">
    <xsl:param name="back" as="xs:string" tunnel="yes" select="''"/>
    <xsl:if test="$back != '' and *[fm:is-statement(.)]/fm:way(.) = $back"><xsl:next-match/></xsl:if>
  </xsl:template>

  <xsl:template match="ns:structuredBody//*/@negationInd" mode="fm:copy">
    <xsl:param name="back" as="xs:string" tunnel="yes" select="''"/>
    <xsl:attribute name="negationInd" select="if ($back and fm:negation(..) = 'unclear') then 'true' else fm:negation(..)"/>
  </xsl:template>

  <!-- The page compares the name of a section, so that has no tag. -->
  <xsl:template match="ns:structuredBody//@displayName[normalize-space(.)][not(../parent::ns:section)] | ns:structuredBody//ns:id/@extension[normalize-space(.)]" mode="fm:copy">
    <xsl:param name="level" as="xs:integer" tunnel="yes"/>
    <xsl:attribute name="{name()}" select="if ($level = (1, 2)) then fm:tagged(., if (name() = 'displayName') then fm:name-key(..) else fm:id-key(..)) else ."/>
  </xsl:template>

  <xsl:template match="ns:structuredBody//@value[normalize-space(.)] | ns:structuredBody//@unit[normalize-space(.)]" mode="fm:copy">
    <xsl:param name="level" as="xs:integer" tunnel="yes"/>
    <xsl:attribute name="{name()}" select="if ($level ge 2 and fm:has-tag(.)) then fm:tagged(., fm:number-id(..) || (if (name() = 'value') then 'v' else 'u')) else ."/>
  </xsl:template>

  <!-- An upper bound equal to the lower one has the same key: the page compares them, and writes one. -->
  <xsl:function name="fm:number-id" as="xs:string">
    <xsl:param name="q" as="element()"/>
    <xsl:variable name="low" select="$q[local-name() = 'high']/../*:low[1][string(@value) = string($q/@value) and string(@unit) = string($q/@unit)]"/>
    <xsl:sequence select="generate-id(($low, $q)[1])"/>
  </xsl:function>

  <!-- The same number in two places has one key: the page finds an entry by the number of another. -->
  <xsl:key name="fm:id" match="ns:id" use="@root || ' ' || @extension"/>
  <xsl:function name="fm:id-key" as="xs:string">
    <xsl:param name="id" as="element()"/>
    <xsl:sequence select="generate-id(key('fm:id', $id/@root || ' ' || $id/@extension, root($id))[1]) || 'x'"/>
  </xsl:function>

  <!--
    A number or a unit has no tag when the page compares it or counts with it: a yes or no, a date, a unit of time, a single one of
    these, the parts of the body mass index, a contact, and the 1 of a strength. Nor has a reference to a part of the text, such as
    "#a1", which would not be found by it; one to a file has a tag.
  -->
  <xsl:variable name="fm:time-units" as="xs:string*" select="'a', 'y', 'k', 'mo', 'p', 'd', 'n', 'wk'"/>
  <xsl:function name="fm:has-tag" as="xs:boolean">
    <xsl:param name="a" as="attribute()"/>
    <xsl:variable name="e" select="$a/.."/>
    <xsl:variable name="said" select="normalize-space($a)"/>
    <xsl:sequence select="not($said = ('true', 'false') or fm:is-time($e) or $e/self::ns:telecom or $e/self::ns:reference[starts-with($said, '#')]
        or (if (name($a) = 'unit') then $said = $fm:time-units else $said = '1' and ($e/@unit = $fm:time-units or namespace-uri($e) != 'urn:hl7-org:v3'))
        or $e[self::ns:numerator or self::ns:denominator][parent::ns:value/parent::*[fm:is-index(.)]])"/>
  </xsl:function>

  <!-- An address: addr, or in the older documents any element with a country. -->
  <xsl:key name="fm:address" match="*:addr | *[*:country]" use="generate-id()"/>
  <xsl:function name="fm:address" as="element()?">
    <xsl:param name="e" as="node()"/>
    <!-- By a key: to look for a country among the rows of a table, for each of its cells, takes the square of its length. -->
    <xsl:sequence select="$e/ancestor-or-self::*[key('fm:address', generate-id(), root($e))][1]"/>
  </xsl:function>

  <!-- Each such element once: whether the text of a section is one takes a look at all of it, and each of its parts asks. -->
  <xsl:key name="fm:text" match="*[fm:is-text(.)]" use="generate-id()"/>
  <!--
    A text as the white space before its words, the words, and the white space after them. In a text with elements, and in the
    part that a reference points to, the tags stand at the words: these become one line, with one space between them.
  -->
  <xsl:function name="fm:apart" as="xs:string+">
    <xsl:param name="text" as="xs:string"/>
    <xsl:sequence select="replace($text, '\S.*$', '', 's'), replace($text, '^\s+|\s+$', ''), replace($text, '^.*\S', '', 's')"/>
  </xsl:function>
  <xsl:key name="fm:pointed" match="ns:entry//ns:reference[starts-with(normalize-space(@value), '#')]" use="substring-after(normalize-space(@value), '#')"/>
  <!-- The page compares the words of an address, so those have no tag. -->
  <xsl:template match="ns:structuredBody//text()[normalize-space(.)][not(fm:address(.))]" mode="fm:copy">
    <xsl:param name="level" as="xs:integer" tunnel="yes"/>
    <xsl:variable name="unit" select="ancestor::*[key('fm:text', generate-id())][last()]"/>
    <xsl:choose>
      <xsl:when test="not($level = (1, 2)) or not($unit)"><xsl:value-of select="."/></xsl:when>
      <!-- The text of a section, by its parts: the page takes parts of it. -->
      <xsl:when test="$unit/parent::ns:section">
        <xsl:variable name="apart" select="if (key('fm:pointed', ancestor::*/@ID)) then fm:apart(.) else ('', string(.), '')"/>
        <xsl:value-of select="$apart[1] || fm:tagged($apart[2], fm:part-key(.)) || $apart[3]"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="apart" select="if ($unit/*) then fm:apart(.) else ('', string(.), '')"/>
        <xsl:value-of select="$apart[1]"/>
        <xsl:if test=". is ($unit//text()[normalize-space(.)])[1]"><xsl:value-of select="$fm:begin"/></xsl:if>
        <xsl:value-of select="$apart[2]"/>
        <xsl:if test=". is ($unit//text()[normalize-space(.)])[last()]"><xsl:value-of select="fm:tag(fm:text-key($unit))"/></xsl:if>
        <xsl:value-of select="$apart[3]"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- The page finds the end of a consent in the text by the name of its country, so both have one key. -->
  <xsl:key name="fm:country" match="ns:participantRole/ns:code[fm:is-consent(ancestor::ns:ClinicalDocument)]" use="normalize-space(@displayName)"/>
  <xsl:function name="fm:name-key" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="generate-id(($e/self::ns:code/parent::ns:participantRole/key('fm:country', normalize-space($e/@displayName), root($e))[1], $e)[1]) || 'n'"/>
  </xsl:function>

  <!-- A part of a text. When the next part follows it in the same line without a space of its own, as in H₂O, the page may not put a sign between them. -->
  <xsl:function name="fm:part-key" as="xs:string">
    <xsl:param name="part" as="text()"/>
    <xsl:variable name="country" select="$part/ancestor::ns:td[1]/key('fm:country', normalize-space(.), root($part))[1]"/>
    <xsl:sequence select="if ($country) then generate-id($country) || 'n' else generate-id($part) || (if (fm:goes-on($part)) then 'w' else 't')"/>
  </xsl:function>
  <xsl:function name="fm:as-written" as="xs:string">
    <xsl:param name="parts" as="text()*"/>
    <xsl:sequence select="string-join(for $part in $parts return if (fm:goes-on($part)) then string($part) else $part || ' ')"/>
  </xsl:function>
  <xsl:function name="fm:goes-on" as="xs:boolean">
    <xsl:param name="part" as="text()"/>
    <!-- One step for both: a search for the next break alone would go to the end of a document without one. -->
    <xsl:variable name="next" select="$part/following::node()[self::text() or self::ns:br][1]/self::text()"/>
    <xsl:sequence select="normalize-space($next) != '' and fm:line($next) is fm:line($part)"/>
  </xsl:function>
  <xsl:function name="fm:line" as="element()">
    <xsl:param name="part" as="text()"/>
    <xsl:sequence select="$part/ancestor::*[not(self::ns:content or self::ns:sub or self::ns:sup or self::ns:linkHtml or self::ns:footnote or self::ns:footnoteRef)][1]"/>
  </xsl:function>

  <!-- The page compares the words of a diagnosis with the name of its code. When both say the same they have the same key. -->
  <xsl:function name="fm:text-key" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="if ($e[self::ns:originalText]/../@displayName/lower-case(normalize-space(.)) = lower-case(normalize-space($e))) then generate-id($e/..) || 'n' else generate-id($e) || 't'"/>
  </xsl:function>

  <xsl:function name="fm:is-time" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="local-name($e) = ('effectiveTime', 'time', 'birthTime', 'availabilityTime', 'expectedUseTime', 'activityTime')
        and not($e/@unit) or $e[self::ns:low or self::ns:high or self::ns:center][fm:is-time(..)] or contains($e/@xsi:type, 'TS') and not($e/@unit)"/>
  </xsl:function>

  <!--
    The body mass index. The page divides the weight by the second number and does not look at the units: with a height in
    metres, or a weight in grams, it would show a wrong index. The value then stands after the page as the document has it.
  -->
  <xsl:function name="fm:is-index" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists($e/ns:value/ns:numerator) and $e/ns:code/@code = ('KMI', '60621009')"/>
  </xsl:function>
  <xsl:template match="*[fm:is-index(.)]/ns:value[not(ns:numerator/@unit/lower-case(normalize-space(.)) = 'kg' and ns:denominator/@unit/lower-case(normalize-space(.)) = ('m2', 'm²', 'm^2', '[m2]', '[m^2]')
      and ns:numerator/@value castable as xs:double and ns:denominator/@value castable as xs:double and number(ns:denominator/@value) gt 0)]" mode="fm:copy" priority="3">
    <xsl:param name="back" as="xs:string" tunnel="yes" select="''"/>
    <xsl:if test="$back = 'withheld'"><xsl:next-match/></xsl:if>
  </xsl:template>

  <!--
    An interval whose lower end is above its upper one says nothing. In a part of a ratio an end counts only when the other
    part has the same one: a half limit does not take the whole one with it.
  -->
  <xsl:function name="fm:is-impossible" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="($e/ns:low/@value)[1] castable as xs:double and ($e/ns:high/@value)[1] castable as xs:double
        and string($e/ns:low[1]/@unit) = string($e/ns:high[1]/@unit) and not(fm:is-time($e)) and number($e/ns:low[1]/@value) gt number($e/ns:high[1]/@value)
        and (not($e[self::ns:numerator or self::ns:denominator]) or (every $part in $e/../(ns:numerator, ns:denominator) satisfies
          fm:has($part/ns:low[1]/@value) and fm:has($part/ns:high[1]/@value)))"/>
  </xsl:function>
  <xsl:template match="ns:structuredBody//*[self::ns:low or self::ns:high][fm:is-impossible(..)]" mode="fm:copy" priority="3">
    <xsl:param name="back" as="xs:string" tunnel="yes" select="''"/>
    <xsl:if test="$back = 'withheld'"><xsl:next-match/></xsl:if>
  </xsl:template>

  <!-- ===== Empty cells ===== -->

  <!--
    A cell that is empty since its value is withheld would read as if nothing had been recorded, so it says why. Which cells
    these are is told by the same page drawn with what is withheld in its places. Of that page nothing is shown. The numbers of the
    cells of the page, among all its cells, with the way of what is missing.
  -->
  <xsl:function name="fm:gaps" as="map(xs:integer, xs:string)">
    <xsl:param name="document" as="element()"/>
    <xsl:param name="page" as="document-node()"/>
    <xsl:variable name="ways" select="distinct-values(($document//ns:structuredBody//*[fm:is-statement(.)][fm:withheld(.)] ! fm:way(.),
        $document//ns:structuredBody//*[self::ns:criterion[fm:is-unknown-criterion(.)] or ns:low and fm:is-impossible(.) or fm:is-index(.)] ! 'withheld'))"/>
    <xsl:variable name="cells" as="element(td)*" select="$page//td"/>
    <!-- Of a range that is withheld the page can leave the unit alone. -->
    <xsl:variable name="units" as="map(xs:string, xs:boolean)" select="map:merge(distinct-values($document//ns:structuredBody//@unit/normalize-space(.)) ! map{.: true()})"/>
    <xsl:variable name="number" as="map(xs:string, xs:integer)">
      <xsl:map><xsl:for-each select="$cells"><xsl:map-entry key="generate-id()" select="position()"/></xsl:for-each></xsl:map>
    </xsl:variable>
    <xsl:variable name="found" as="map(xs:integer, xs:string)*">
      <xsl:for-each select="$ways[exists($cells)]">
        <xsl:variable name="way" select="."/>
        <xsl:variable name="full" as="document-node()?" select="fm:full($document, $way)"/>
        <xsl:for-each-group select="$page//tr[empty(.//table)][td/fm:cell(.) ! (fm:may-lack(.) or map:contains($units, .)) = true()]" group-by="string-join(td ! fm:cell(.), $fm:end)">
          <xsl:variable name="texts" as="xs:string*" select="current-group()[1]/td ! fm:cell(.)"/>
          <xsl:variable name="named" select="(for $n in 1 to count($texts) return $n[$texts[$n] != ''])[1]"/>
          <xsl:variable name="rows" select="if (empty($full) or empty($named)) then () else key('fm:row', count($texts) || ' ' || $named || ' ' || $texts[$named], $full)
              [every $n in 1 to count($texts) satisfies fm:is-same-cell($texts[$n], fm:cell(td[$n])) or map:contains($units, $texts[$n]) and ends-with(fm:cell(td[$n]), ' ' || $texts[$n])]"/>
          <xsl:variable name="many" select="count(current-group())"/>
          <xsl:for-each select="current-group()">
            <xsl:variable name="here" select="position()"/>
            <!-- When the other page has more such rows, only what they all have tells of this one. -->
            <xsl:variable name="others" select="if (count($rows) = $many) then $rows[$here] else $rows"/>
            <xsl:sequence select="if (empty($others)) then () else td ! (let $n := position() return
                if (empty(.//(img | input)) and (every $row in $others satisfies fm:cell($row/td[$n]) != $texts[$n])) then map{$number(generate-id()): $way} else ())"/>
          </xsl:for-each>
        </xsl:for-each-group>
      </xsl:for-each>
    </xsl:variable>
    <xsl:sequence select="map:merge($found, map{'duplicates': 'use-last'})"/>
  </xsl:function>
  <!-- The page with what is withheld in this way. When it cannot be drawn, no cell is known. -->
  <xsl:function name="fm:full" as="document-node()?">
    <xsl:param name="document" as="element()"/>
    <xsl:param name="way" as="xs:string"/>
    <xsl:try>
      <xsl:document>
        <xsl:for-each select="$document"><xsl:call-template name="fm:draw"><xsl:with-param name="level" select="0" tunnel="yes"/><xsl:with-param name="back" select="$way" tunnel="yes"/></xsl:call-template></xsl:for-each>
      </xsl:document>
      <xsl:catch select="()"/>
    </xsl:try>
  </xsl:function>
  <!-- What a cell says. The words for a part come with the last step, so a place for them counts as a word of its own. -->
  <xsl:function name="fm:cell" as="xs:string">
    <xsl:param name="cell" as="element()"/>
    <xsl:sequence select="normalize-space(replace(fm:untagged(string($cell)), '\p{Z}', ' '))
        || $cell[.//span[ends-with(@data-forge-strict, ':part')]]/'&#xE001;'"/>
  </xsl:function>
  <!-- The words of the page for a patient summary where it has no reason for a value that is missing. -->
  <xsl:variable name="fm:NO-INFORMATION" as="xs:string" select="'Informatsioon puudub'"/>
  <xsl:function name="fm:may-lack" as="xs:boolean">
    <xsl:param name="text" as="xs:string"/>
    <xsl:sequence select="$text = ('', $fm:NO-INFORMATION) or ends-with($text, ':')"/>
  </xsl:function>
  <xsl:function name="fm:is-same-cell" as="xs:boolean">
    <xsl:param name="text" as="xs:string"/>
    <xsl:param name="full" as="xs:string"/>
    <xsl:sequence select="$text = $full or $text = '' or ends-with($text, ':') and starts-with($full, $text) or $text = $fm:NO-INFORMATION and ends-with($full, $text)"/>
  </xsl:function>
  <!-- The rows by their number of cells and the words of each cell, also those before its value. -->
  <xsl:key name="fm:row" match="tr[empty(.//table)]" use="let $row := . return td ! (let $n := position(), $text := fm:cell(.) return
      ($text, $text[contains(., ':')] ! (substring-before(., ':') || ':'), $fm:NO-INFORMATION[ends-with($text, .)]) ! (count($row/td) || ' ' || $n || ' ' || .))"/>

  <!-- ===== The page ===== -->

  <xsl:template match="/ns:ClinicalDocument[not(@fm-copy)]" priority="10">
    <xsl:variable name="plain"><xsl:call-template name="fm:draw"><xsl:with-param name="level" select="0" tunnel="yes"/></xsl:call-template></xsl:variable>
    <xsl:variable name="bare"><xsl:apply-templates select="$plain" mode="fm:bare"/></xsl:variable>
    <xsl:variable name="all" as="document-node()?" select="fm:drawn(., 2, $bare)"/>
    <xsl:variable name="numbers" as="document-node()?" select="if ($all) then () else fm:drawn(., 3, $bare)"/>
    <xsl:variable name="names" as="document-node()?" select="if ($all) then () else fm:drawn(., 1, $bare)"/>
    <xsl:variable name="page" as="document-node()" select="if (empty(($all, $numbers)) and exists(ns:component/ns:structuredBody//*[fm:has-unit(.)]))
        then error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'general page: a number without its unit') else ($all, $numbers, $names, $plain)[1]"/>
    <xsl:variable name="found" select="map:put(map:merge((fm:shown(string($page)), $names[$numbers] ! fm:shown(string(.)))), ' ', fm:words(string-join($page//text(), ' ')))"/>
    <!-- The units that the page leaves out beside a number it shows, by the key of the number. The last step writes them there. -->
    <xsl:variable name="units" as="map(xs:string, xs:string)" select="fm:left-out-units(., $found, string($page))"/>
    <xsl:variable name="shown" select="map:merge(($found, map:keys($units) ! map{replace(., 'v$', 'u'): true()}))"/>
    <xsl:variable name="headings" select="fm:headings(string-join($page//text(), ' '), distinct-values(//ns:interpretationCode[@codeSystem = $fm:KINDS] ! fm:words(fm:name(.))))"/>
    <xsl:variable name="rest" as="element()*">
      <xsl:call-template name="fm:rest">
        <xsl:with-param name="shown" select="$shown" tunnel="yes"/>
        <xsl:with-param name="headings" select="$headings" tunnel="yes"/>
      </xsl:call-template>
    </xsl:variable>
    <xsl:variable name="gaps" select="fm:gaps(., $bare)"/>
    <xsl:variable name="cells" select="$page//td"/>
    <xsl:apply-templates select="$page" mode="fm:clean">
      <xsl:with-param name="gaps" select="map:merge(map:keys($gaps) ! (let $n := . return map{generate-id($cells[$n]): $gaps($n)}))" tunnel="yes"/>
      <xsl:with-param name="rest" select="$rest" tunnel="yes"/>
      <xsl:with-param name="document" select="." tunnel="yes"/>
      <xsl:with-param name="units" select="$units" tunnel="yes"/>
    </xsl:apply-templates>
  </xsl:template>

  <!-- Whether it is a number with a unit that has to stand beside it. -->
  <xsl:function name="fm:has-unit" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fm:has($e/@value) and fm:has($e/@unit) and not(normalize-space($e/@unit) = ($fm:time-units, '1'))"/>
  </xsl:function>

  <xsl:function name="fm:left-out-units" as="map(xs:string, xs:string)">
    <xsl:param name="document" as="element()"/>
    <xsl:param name="found" as="map(*)"/>
    <xsl:param name="page" as="xs:string"/>
    <!-- The page between the ends of its tags, and for each key where its first tag is. -->
    <xsl:variable name="pieces" as="xs:string*" select="tokenize($page, $fm:end)"/>
    <xsl:variable name="places" as="map(xs:string, xs:integer)" select="map:merge(for $n in 1 to count($pieces) return $pieces[$n][contains(., $fm:key)] ! map:entry(translate(substring-after(., $fm:key), $fm:signs, $fm:letters), $n))"/>
    <xsl:map>
      <xsl:for-each-group select="$document//ns:structuredBody//*[fm:has-unit(.)]" group-by="fm:number-id(.)">
        <xsl:variable name="unit" select="normalize-space(@unit)"/>
        <xsl:variable name="after" select="substring(replace(fm:untagged(substring(string-join($places(current-grouping-key() || 'v') ! subsequence($pieces, . + 1, 200), $fm:end), 1, 200)), '^[\s\p{Zs}]+', ''), 1, string-length($unit))"/>
        <xsl:if test="$found(current-grouping-key() || 'v') and not($found(current-grouping-key() || 'u')) and $after != $unit">
          <xsl:map-entry key="current-grouping-key() || 'v'" select="$unit"/>
        </xsl:if>
      </xsl:for-each-group>
    </xsl:map>
  </xsl:function>

  <xsl:template name="fm:draw">
    <xsl:variable name="copy"><xsl:apply-templates select="/" mode="fm:copy"/></xsl:variable>
    <xsl:apply-templates select="$copy/ns:ClinicalDocument"><xsl:with-param name="fm:document" select="root(.)/ns:ClinicalDocument" tunnel="yes"/></xsl:apply-templates>
  </xsl:template>

  <!-- The page with this many tags, or nothing when they have changed it. -->
  <xsl:function name="fm:drawn" as="document-node()?">
    <xsl:param name="document" as="element()"/>
    <xsl:param name="level" as="xs:integer"/>
    <xsl:param name="bare" as="document-node()"/>
    <xsl:variable name="page" as="document-node()">
      <xsl:document>
        <xsl:for-each select="$document"><xsl:call-template name="fm:draw"><xsl:with-param name="level" select="$level" tunnel="yes"/></xsl:call-template></xsl:for-each>
      </xsl:document>
    </xsl:variable>
    <xsl:variable name="mine"><xsl:apply-templates select="$page" mode="fm:bare"/></xsl:variable>
    <xsl:sequence select="$page[deep-equal($mine, $bare)]"/>
  </xsl:function>
  <!-- One white space reads as another, and at the edge of a cell or paragraph as none. Between two words none is not one. -->
  <xsl:template match="text()" mode="fm:bare">
    <xsl:variable name="alone" select="parent::td or parent::th or parent::p or parent::li or parent::div"/>
    <xsl:variable name="one" select="replace(fm:untagged(.), '[\s\p{Zs}]+', ' ')"/>
    <xsl:variable name="begun" select="if ($alone and empty(preceding-sibling::node())) then replace($one, '^ ', '') else $one"/>
    <xsl:value-of select="if ($alone and empty(following-sibling::node())) then replace($begun, ' $', '') else $begun"/>
  </xsl:template>
  <xsl:template match="@*[contains(., $fm:key)]" mode="fm:bare"><xsl:attribute name="{name()}" select="fm:untagged(.)"/></xsl:template>

  <!-- ===== The last step ===== -->

  <xsl:template match="/html/body" mode="fm:clean">
    <xsl:param name="rest" as="element()*" tunnel="yes"/>
    <xsl:copy>
      <xsl:apply-templates select="@*, node()" mode="#current"/>
      <xsl:if test="$rest">
        <div>
          <h3>Dokumendi ülejäänud andmed</h3>
          <xsl:apply-templates select="$rest" mode="#current"/>
        </div>
      </xsl:if>
    </xsl:copy>
  </xsl:template>

  <!--
    No table of these pages marks a result outside its reference, neither one that the page draws nor one from the text of the
    document. The note says so before each with a reference and a value (HTML policy rule 14).
  -->
  <xsl:variable name="fm:UNMARKED" as="xs:string" select="'Selles dokumendi versioonis ei ole normist kõrvalekalduvad analüüside tulemused esile tõstetud.'"/>
  <xsl:template match="table[fm:is-lab(.)]" mode="fm:clean" priority="2">
    <p><xsl:value-of select="$fm:UNMARKED"/></p>
    <xsl:next-match/>
  </xsl:template>
  <!-- The published page calls every finding of the code 278651003 "teeth intact: yes"; one with a value is a diagnosis. The list has it. -->
  <xsl:template match="tr[normalize-space(fm:untagged(string(td[1]))) = 'Intaktne hammaskond']" mode="fm:clean" priority="2">
    <xsl:param name="document" as="element()" tunnel="yes"/>
    <xsl:if test="$fm:DENTAL or empty($document//ns:observation[ns:code/@code = '270479002']/ns:entryRelationship/ns:observation[ns:code/@code = '278651003'][ns:value])"><xsl:next-match/></xsl:if>
  </xsl:template>
  <xsl:function name="fm:is-lab" as="xs:boolean">
    <xsl:param name="table" as="element()"/>
    <xsl:variable name="rows" select="$table/(tr | thead/tr | tbody/tr | tfoot/tr)"/>
    <xsl:variable name="head" select="$rows[(th | td)[not(.//table)][matches(fm:untagged(string(.)), '^[\s\p{Zs}]*(referents|norm(id)?[\s\p{Zs}]*$)', 'i')]][1]"/>
    <xsl:sequence select="exists($head) and exists($rows[. >> $head][td[matches(fm:untagged(string(.)), '[^\s\p{Zs}]')]])"/>
  </xsl:function>

  <!-- PS/cdaCurrentProblems.xsl writes body where a table has its tbody; a browser reads it as that. -->
  <xsl:template match="table/body" mode="fm:clean">
    <tbody><xsl:apply-templates select="node()" mode="#current"/></tbody>
  </xsl:template>

  <xsl:template match="td" mode="fm:clean" priority="4">
    <xsl:param name="gaps" as="map(xs:string, xs:string)" tunnel="yes" select="map{}"/>
    <xsl:variable name="way" select="$gaps(generate-id())"/>
    <xsl:choose>
      <xsl:when test="empty($way)"><xsl:next-match/></xsl:when>
      <xsl:otherwise>
        <xsl:variable name="words" select="if ($way = 'unknown') then $fm:NONE else $fm:UNREADABLE"/>
        <xsl:variable name="before" select="ends-with(fm:cell(.), ':')"/>
        <xsl:copy>
          <xsl:apply-templates select="@*" mode="#current"/>
          <xsl:if test="$before"><xsl:apply-templates mode="#current"/><xsl:text> </xsl:text></xsl:if>
          <xsl:sequence select="$words"/>
          <xsl:if test="fm:cell(.) = $fm:NO-INFORMATION"><xsl:text> </xsl:text><xsl:apply-templates mode="#current"/></xsl:if>
        </xsl:copy>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- The telephones of the image documents stand in rows without a cell, where a browser writes them together. -->
  <xsl:template match="tr/text()[normalize-space(.)]" mode="fm:clean" priority="3">
    <td><xsl:value-of select="fm:untagged(.)"/></td>
  </xsl:template>

  <xsl:template match="@*[contains(., $fm:key)]" mode="fm:clean"><xsl:attribute name="{name()}" select="fm:untagged(.)"/></xsl:template>

  <!-- Two values with nothing between them: a number and its own unit get a space, any other two a semicolon. -->
  <xsl:template match="text()" mode="fm:clean">
    <xsl:param name="units" as="map(*)" tunnel="yes" select="map{}"/>
    <xsl:variable name="n" select="translate('n', $fm:letters, $fm:signs)"/>
    <xsl:variable name="t" select="translate('t', $fm:letters, $fm:signs)"/>
    <xsl:variable name="v" select="translate('v', $fm:letters, $fm:signs)"/>
    <xsl:variable name="u" select="translate('u', $fm:letters, $fm:signs)"/>
    <xsl:variable name="w" select="translate('w', $fm:letters, $fm:signs)"/>
    <xsl:variable name="before" select="preceding::text()[1][ends-with(., $fm:end)][not(ends-with(., $w || $fm:end))]"/>
    <xsl:variable name="after-words" select="$before[matches(., '[' || $n || $t || ']' || $fm:end || '$')]"/>
    <xsl:if test="(starts-with(., $fm:begin) and $before or $after-words and matches(., '^[\p{L}\p{N}]')) and fm:block(.) is fm:block($before) and empty($before/following::node()[self::text() or self::br][1]/self::br)"><xsl:text>; </xsl:text></xsl:if>
    <xsl:variable name="spaced" select="replace(., $fm:key || '([^' || $fm:end || ']+)' || $v || $fm:end || $fm:begin || '([^' || $fm:key || ']*)' || $fm:key || '\1' || $u || $fm:end, ' $2')"/>
    <xsl:variable name="apart" select="replace(replace($spaced, '([^' || $w || ']' || $fm:end || ')' || $fm:begin, '$1; ' || $fm:begin), '([' || $n || $t || ']' || $fm:end || ')([\p{L}\p{N}])', '$1; $2')"/>
    <!-- A unit that the page leaves out, after its number. -->
    <xsl:variable name="complete" as="xs:string*">
      <xsl:analyze-string select="$apart" regex="{$fm:key}([^{$fm:end}]+){$fm:end}">
        <xsl:matching-substring><xsl:sequence select="$units(translate(regex-group(1), $fm:signs, $fm:letters)) ! (' ' || .)"/></xsl:matching-substring>
        <xsl:non-matching-substring><xsl:sequence select="."/></xsl:non-matching-substring>
      </xsl:analyze-string>
    </xsl:variable>
    <xsl:value-of select="fm:untagged(string-join($complete))"/>
  </xsl:template>

  <xsl:function name="fm:block" as="node()?">
    <xsl:param name="text" as="node()"/>
    <xsl:sequence select="$text/ancestor::*[not(local-name() = ('span', 'b', 'i', 'u', 'font', 'a', 'em', 'strong', 'sub', 'sup'))][1]"/>
  </xsl:function>

  <!-- A quotient of something that is no number. -->
  <xsl:template match="text()[matches(., '^\s*(NaN|-?Infinity)\s*(kg/m²)?\s*$')]" mode="fm:clean" priority="2"><xsl:copy-of select="$fm:UNREADABLE"/></xsl:template>

  <!-- A referral says "Ei" beside CITO! for every priority but one, also for an unknown one. -->
  <xsl:template match="text()[normalize-space(.) = 'Ei'][preceding-sibling::span[1][normalize-space(.) = 'CITO!']]" mode="fm:clean" priority="2">
    <xsl:param name="document" as="element()" tunnel="yes"/>
    <xsl:choose>
      <xsl:when test="$document//ns:structuredBody//ns:encounter/ns:priorityCode[not(@code = ('S', 'R'))]"><xsl:text> </xsl:text><xsl:copy-of select="$fm:UNREADABLE"/></xsl:when>
      <xsl:otherwise><xsl:value-of select="."/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- ===== Dates ===== -->

  <!-- A date and time as far as the document has it. -->
  <xsl:function name="fm:is-moment" as="xs:boolean">
    <xsl:param name="value" as="xs:string"/>
    <xsl:variable name="digits" select="replace(normalize-space($value), '^(\d{4,14})(\.\d+)?(Z|[+\-]\d{2}:?\d{0,2})?$', '$1')"/>
    <xsl:variable name="full" select="$digits || substring('00000101000000', string-length($digits) + 1)"/>
    <xsl:sequence select="matches($digits, '^\d{4}(\d\d){0,5}$') and replace($full, '^(....)(..)(..)(..)(..)(..)$', '$1-$2-$3T$4:$5:$6') castable as xs:dateTime"/>
  </xsl:function>

  <xsl:function name="fm:time" as="item()">
    <xsl:param name="value" as="xs:string"/>
    <xsl:variable name="d" select="replace(normalize-space($value), '^(\d+).*$', '$1')"/>
    <xsl:sequence select="if (not(fm:is-moment($value))) then $fm:UNREADABLE else
        normalize-space(string-join((substring($d, 7, 2), substring($d, 5, 2), substring($d, 1, 4))[. != ''], '.') || ' '
            || string-join((substring($d, 9, 2), substring($d, 11, 2), substring($d, 13, 2))[. != ''], ':'))"/>
  </xsl:function>

  <!-- The published template (formatting.xsl), which cuts the characters of any text. What is no date gets the words. -->
  <xsl:template name="dateFormat">
    <xsl:param name="date"/>
    <xsl:param name="format"/>
    <xsl:variable name="value" select="string($date[1])"/>
    <xsl:variable name="id" select="$date[1][. instance of attribute()]/../@fm-id"/>
    <xsl:choose>
      <xsl:when test="empty($date) or normalize-space($value) = ''"/>
      <xsl:when test="not(fm:is-moment($value))"><xsl:copy-of select="$fm:UNREADABLE"/></xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="string-join((substring($value, 7, 2), substring($value, 5, 2), substring($value, 1, 4))[. != ''], '.')"/>
        <xsl:variable name="clock" select="string-join((substring($value, 9, 2), substring($value, 11, 2), substring($value, 13, 2))[. != ''], ':')"/>
        <xsl:if test="$format = ('time', 'millis') and string-length($value) ge 12"><xsl:value-of select="' ' || $clock"/></xsl:if>
        <xsl:if test="string-length($value) gt 14"><xsl:value-of select="substring($value, 15)"/></xsl:if>
        <xsl:if test="$format = 'break'"><br/><xsl:value-of select="$clock"/></xsl:if>
        <!-- The time of day is on the page only when this place writes it. -->
        <xsl:value-of select="$id ! fm:tag(. || (if (string-length($value) lt 12 or $format = ('time', 'millis', 'break')) then 'v' else 'd'))"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- The published template of the index (commonBlocks.xsl), with the tag of its two numbers. -->
  <xsl:template name="KMI">
    <xsl:for-each select="ns:value[ns:numerator/@value and ns:denominator/@value][1]">
      <xsl:value-of select="round(100 * number(ns:numerator/@value) div number(ns:denominator/@value)) div 100 || ' kg/m²' || string-join((ns:numerator, ns:denominator) ! (fm:tag(@fm-id || 'v'), fm:tag(@fm-id || 'u')))"/>
    </xsl:for-each>
  </xsl:template>

  <!-- ===== What the page leaves out ===== -->

  <!-- The code systems of the kind of a diagnosis, an assessment or a decision: main illness, allergy, need of work changes. -->
  <xsl:variable name="fm:KINDS" as="xs:string*" select="'1.3.6.1.4.1.28284.6.2.2.57.1', '1.3.6.1.4.1.28284.6.2.2.57.2', '1.3.6.1.4.1.28284.6.2.1.2.1', '1.3.6.1.4.1.28284.6.2.2.8.1', '1.3.6.1.4.1.28284.6.2.2.8.2'"/>

  <!-- What an element is called in the list. One that is not here stands without a label. -->
  <xsl:variable name="fm:labels" as="map(xs:string, xs:string)" select="map{
      'effectiveTime': 'Aeg', 'methodCode': 'Meetod', 'targetSiteCode': 'Koht', 'approachSiteCode': 'Juurdepääs', 'routeCode': 'Manustamistee',
      'administrationUnitCode': 'Ravimvorm', 'doseQuantity': 'Annus', 'rateQuantity': 'Manustamise kiirus', 'repeatNumber': 'Kordade arv',
      'quantity': 'Kogus', 'reasonCode': 'Põhjus', 'priorityCode': 'Prioriteet', 'id': 'Nr', 'lotNumberText': 'Partii', 'telecom': 'Kontakt',
      'addr': 'Aadress', 'birthTime': 'Sünniaeg', 'observationRange': 'Referentsväärtus', 'interpretationCode': 'Hinnang'}"/>

  <xsl:function name="fm:has" as="xs:boolean">
    <xsl:param name="a" as="attribute()?"/>
    <xsl:sequence select="normalize-space($a) != ''"/>
  </xsl:function>

  <xsl:function name="fm:number" as="xs:string">
    <xsl:param name="q" as="element()"/>
    <xsl:sequence select="normalize-space($q/@value) || $q/@unit[not(normalize-space(.) = ('', '1'))] ! (' ' || normalize-space(.))"/>
  </xsl:function>
  <xsl:function name="fm:number-keys" as="xs:string*">
    <xsl:param name="q" as="element()*"/>
    <xsl:sequence select="$q ! (@value[fm:has(.)] ! (fm:number-id(..) || 'v'), @unit[not(normalize-space(.) = ('', '1'))] ! (fm:number-id(..) || (if (. = $fm:time-units) then 'w' else 'u')))"/>
  </xsl:function>

  <xsl:function name="fm:name" as="xs:string">
    <xsl:param name="c" as="element()?"/>
    <xsl:sequence select="normalize-space((string-join(($c/@displayName[not(lower-case(normalize-space(.)) = $c/ns:originalText/lower-case(normalize-space(.)))], $c/ns:originalText) ! fm:one-line(.)[. != ''], ': ')[. != ''], $c/@code/string(), '')[1])"/>
  </xsl:function>

  <!-- What a name or a text of an entry says, on one line: a raised number is told from the one before it.
    A reference in it adds nothing, since this page draws the text of the section itself. -->
  <xsl:function name="fm:one-line" as="xs:string">
    <xsl:param name="said" as="node()"/>
    <xsl:sequence select="normalize-space(if ($said/self::*) then fs:line($said, false()) else $said)"/>
  </xsl:function>

  <!--
    What a statement is about. An assessment, a decision or a diagnosis says so by its kind: "hinnang" of the kind "Maksimaalne
    energia" is the energy.
  -->
  <xsl:function name="fm:kind" as="element()?">
    <xsl:param name="s" as="element()"/>
    <xsl:sequence select="$s[ns:code/@codeSystem = '1.3.6.1.4.1.28284.6.2.2.5.2']/ns:interpretationCode[@codeSystem = $fm:KINDS][fm:name(.)][1]"/>
  </xsl:function>
  <xsl:function name="fm:statement-name" as="xs:string">
    <xsl:param name="s" as="element()"/>
    <!-- A result has the technical code of a result: its analysis says what it is. A medicine whose code has no name is named itself. -->
    <xsl:variable name="technical" select="$s/ns:code/@code = 'ANA' and exists($s/ancestor::*[fm:is-statement(.)])"/>
    <xsl:variable name="named" select="if ($technical) then ($s/ancestor::*[fm:is-statement(.)][not(ns:code/@code = 'ANA')][fm:name(ns:code[1])][1], $s)[1] else $s"/>
    <xsl:variable name="code" select="(fm:kind($named), $named/ns:code[1])[1]"/>
    <xsl:variable name="medicine" select="fm:substance($s)"/>
    <xsl:sequence select="if ($medicine and not($code/(@displayName | ns:originalText)[normalize-space(.)])) then $medicine else fm:name($code)"/>
  </xsl:function>
  <!--
    What was begun and not finished, and in a dental document also what is paused, planned or not begun (new). The renderer
    writes the same after the name of an operation, an examination or an analysis before the page is drawn (HTML policy rule
    34). A stopped medicine was taken. The laboratory table and the preventive treatment of an infection say it themselves.
  -->
  <xsl:variable name="fm:PLANNED" as="xs:string" select="fs:word('planeeritud', /)"/>
  <xsl:variable name="fm:STOPPED" as="xs:string" select="fs:word('katkestatud', /)"/>
  <xsl:variable name="fm:PAUSED" as="xs:string" select="fs:word('peatatud', /)"/>
  <xsl:function name="fm:state" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="status" select="fs:status($e)"/>
    <xsl:variable name="stopped" as="xs:boolean" select="$status = 'aborted' and ($fm:DENTAL or not($e/self::ns:substanceAdministration or $e/self::ns:supply
        or fm:section-code($e) = $fm:LABORATORY or $e/ns:code/@code = '171074006'))"/>
    <xsl:variable name="words" select="$fm:PLANNED[$fm:DENTAL and fm:is-planned($e)], $fm:STOPPED[$stopped], $fm:PAUSED[$fm:DENTAL and $status = ('held', 'suspended')]"/>
    <xsl:variable name="said" select="$e/(ns:code[1] | ns:value)/(@displayName | ns:originalText)[matches(., '\([^()]*\)\s*$')] ! tokenize(replace(., '^.*\(|\)\s*$', '', 's'), ', ')"/>
    <xsl:sequence select="$words[not(. = $said)] => string-join(', ') => replace('^(.+)$', ' ($1)')"/>
  </xsl:function>
  <!-- The words that the renderer wrote after a name, on a page that does not show the name. -->
  <xsl:function name="fm:marked" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists($e/ns:code[1]/(@displayName | ns:originalText)[some $words in ($fm:PLANNED, $fm:STOPPED, $fm:PLANNED || ', ' || $fm:STOPPED) satisfies ends-with(normalize-space(.), '(' || $words || ')')])"/>
  </xsl:function>
  <!--
    A laboratory analysis or parameter that was stopped, when no result says so: the renderer writes the word in place of the
    value of a stopped result before the page is drawn (HTML policy, laboratory results). The finished results of a stopped
    analysis stay, so its own line says it.
  -->
  <xsl:function name="fm:says-stopped" as="xs:boolean">
    <xsl:param name="results" as="element()*"/>
    <xsl:sequence select="$results/ns:value ! normalize-space(.) = $fm:STOPPED"/>
  </xsl:function>
  <!-- A result that was stopped, by its own status or that of its parameter; the status of an analysis counts for its own result alone. -->
  <xsl:function name="fm:is-stopped" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fm:section-code($e) = $fm:LABORATORY and exists($e/self::ns:observation)
        and (some $s in ($e, $e/parent::ns:entryRelationship/parent::ns:observation, $e[ns:code/@code = 'ANA'][not(ns:specimen/ns:specimenRole/ns:specimenPlayingEntity/ns:code/@displayName[normalize-space(.)])]/parent::ns:entryRelationship/parent::ns:procedure)
            satisfies fs:status($s) = 'aborted')"/>
  </xsl:function>
  <xsl:function name="fm:stopped-unsaid" as="xs:boolean">
    <xsl:param name="s" as="element()"/>
    <xsl:variable name="own" select="if ($s/self::ns:procedure) then $s/ns:entryRelationship/ns:observation[ns:code/@code = 'ANA']
        [not(ns:specimen/ns:specimenRole/ns:specimenPlayingEntity/ns:code/@displayName[normalize-space(.)])] else $s"/>
    <xsl:sequence select="fm:section-code($s) = $fm:LABORATORY and exists($s[self::ns:procedure or self::ns:observation]) and fs:status($s) = 'aborted'
        and not(fm:says-stopped($own/(. | ns:entryRelationship/ns:observation)))"/>
  </xsl:function>
  <!--
    A panel that was stopped can be done again: beside a finished result of the same names the word alone would seem to call that
    one stopped. The finished parameters of the stopped panel itself do not count; they have names of their own.
    A result has the names of its analysis and its parameter, and in the oldest documents that of its sample.
  -->
  <xsl:variable name="fm:ANOTHER" as="xs:string" select="fs:word('veel üks tulemus, katkestatud', /)"/>
  <xsl:key name="fm:finished" match="ns:observation[fm:section-code(.) = $fm:LABORATORY][ns:value ! (@value, @code, @displayName, string()) ! normalize-space() != '']
      [not(fm:is-stopped(.))][empty(ancestor-or-self::*[fm:is-statement(.)][fm:withheld(.) or fm:is-planned(.)])]"
      use="(ancestor-or-self::ns:procedure | ancestor-or-self::ns:observation)[not(fs:status(.) = 'aborted')] ! fm:names(.)"/>
  <xsl:function name="fm:is-planned" as="xs:boolean">
    <xsl:param name="s" as="element()"/>
    <xsl:sequence select="not(lower-case(replace($s/@moodCode, '[\s\p{Z}\p{Cf}]', '')) = ('', 'evn')) or fs:status($s) = 'new'"/>
  </xsl:function>
  <xsl:function name="fm:names" as="xs:string">
    <xsl:param name="s" as="element()"/>
    <xsl:sequence select="string-join(($s/ancestor-or-self::ns:procedure | $s/ancestor-or-self::ns:observation)
        ! (if (self::ns:observation[ns:code/@code = 'ANA']) then normalize-space(ns:specimen[1]/ns:specimenRole/ns:specimenPlayingEntity/ns:code/@displayName) else fm:statement-name(.))[. != ''], '&#10;')"/>
  </xsl:function>
  <xsl:function name="fm:stopped-word" as="xs:string">
    <xsl:param name="s" as="element()"/>
    <xsl:sequence select="if (exists(key('fm:finished', fm:names($s)[. != ''], root($s))[empty(ancestor::* intersect $s)])) then $fm:ANOTHER else $fm:STOPPED"/>
  </xsl:function>
  <xsl:variable name="fm:LABORATORY" as="xs:string*" select="'ANA', 'MANA', 'BANA'"/>
  <!-- The name of the medicine or the vaccine in an entry. That of the European summary has a namespace of its own. -->
  <xsl:function name="fm:substance" as="xs:string">
    <xsl:param name="s" as="element()"/>
    <xsl:sequence select="string(($s/ns:consumable//(*:code ! fm:name(.), *:name ! normalize-space(.)))[. != ''][1])"/>
  </xsl:function>
  <!-- The name before the words: without one of its own, that of the entry above it or of the section. -->
  <xsl:function name="fm:any-name" as="xs:string">
    <xsl:param name="s" as="element()"/>
    <xsl:sequence select="string((($s/ancestor-or-self::*[fm:is-statement(.)] ! fm:statement-name(.)[. != ''])[last()],
        $s/ancestor::ns:section[1]/(ns:title, ns:code/@displayName, ns:code/@code) ! normalize-space(.)[. != ''], 'Kanne')[1])"/>
  </xsl:function>

  <!-- A right in an authorization: its name stands beside its template, and its code says for each the same. -->
  <xsl:function name="fm:right" as="xs:string?">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="($e/self::ns:criterion/ns:templateId/@assigningAuthorityName ! normalize-space(.))[. != ''][1]"/>
  </xsl:function>

  <!-- A tooth with its surfaces is one fact: each surface has only a digit, which says nothing without the tooth. -->
  <xsl:function name="fm:has-surfaces" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists($e/self::ns:targetSiteCode[fm:has(@code)]/ns:qualifier/ns:value[fm:is-surface(.)])"/>
  </xsl:function>
  <!-- Another qualifier of the tooth, such as its side, is a fact of its own. -->
  <xsl:function name="fm:is-surface" as="xs:boolean">
    <xsl:param name="value" as="element()"/>
    <xsl:sequence select="$value/@codeSystem = '1.3.6.1.4.1.28284.6.2.1.220.1'"/>
  </xsl:function>

  <!--
    The sign of an interval with one end, "<" or ">=", and nothing for one with two. An end belongs to it only when it says
    so, as in the laboratory tables: the same value stands in both on one page.
  -->
  <xsl:function name="fm:sign" as="xs:string">
    <xsl:param name="ends" as="element()*"/>
    <xsl:sequence select="if (count($ends) != 1) then '' else (if ($ends/self::ns:low) then '>' else '&lt;') || (if ($ends/@inclusive = 'true') then '=' else '')"/>
  </xsl:function>

  <!--
    A ratio, "<=1 / 40" as in the tables, where the sign of the first part is that of both. The second part has its own when
    the first has none or another one: 1 to at most 20 is not 1 to 20.
  -->
  <xsl:function name="fm:ratio" as="xs:string">
    <xsl:param name="ratio" as="element()"/>
    <xsl:variable name="signs" select="('numerator', 'denominator') ! (let $part := . return fm:sign($ratio/*[local-name() = $part]/(ns:low, ns:high)[fm:has(@value)]))"/>
    <xsl:variable name="part" select="function($part as element()?) as xs:string {
        let $ends := $part/(ns:low, ns:high)[fm:has(@value)] return
        if (fm:has($part/@value)) then fm:number($part)
        else if (empty($ends)) then $fm:NONE
        else if (count($ends) = 2 and number($ends[1]/@value) gt number($ends[2]/@value)) then string-join($ends ! (fm:sign(.) || fm:number(.)), ', ')
        else string-join($ends ! fm:number(.), ' - ')}"/>
    <xsl:sequence select="$signs[1] || $part($ratio/ns:numerator[1]) || ' / '
        || (if (substring($signs[1], 1, 1) = substring($signs[2], 1, 1)) then '' else $signs[2]) || $part($ratio/ns:denominator[1])"/>
  </xsl:function>

  <!-- What an element says itself and in its parts, without the statements within: text and the keys of its tags. -->
  <xsl:function name="fm:facts" as="map(*)*">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="id" select="generate-id($e)"/>
    <xsl:variable name="name" select="local-name($e)"/>
    <xsl:variable name="type" select="replace(normalize-space($e/@xsi:type), '^.*:', '')"/>
    <xsl:variable name="ends" select="$e/(ns:low, ns:high)[fm:has(@value)]"/>
    <xsl:variable name="says" as="map(*)*">
      <xsl:choose>
        <xsl:when test="fm:is-statement($e) or $name = ('statusCode', 'realmCode', 'templateId', 'typeId', 'languageCode')"/>
        <xsl:when test="$name = 'value' and fm:is-unknown-criterion($e/..)"><xsl:sequence select="map{'text': $fm:UNREADABLE, 'keys': ()}"/></xsl:when>
        <xsl:when test="$name = 'name' and $e/*">
          <xsl:sequence select="map{'text': normalize-space(string-join($e/*, ' ')), 'keys': $e/*[normalize-space(.)] ! (generate-id(.) || 't')}[normalize-space($e)]"/>
        </xsl:when>
        <xsl:when test="fm:address($e) is $e">
          <!-- The page writes the name of a country for its code. -->
          <xsl:sequence select="map{'text': string-join(($e/*, $e[not(*)])[normalize-space(.)] ! normalize-space(.), ', '), 'contact': (($e/*, $e[not(*)])[normalize-space(.)][not(self::*:country)], $e/*:country)[self::* and (not(self::*:country) or count($e/*[normalize-space(.)]) = 1)] ! string(.)}[normalize-space($e)]"/>
        </xsl:when>
        <xsl:when test="fm:has-surfaces($e)"><xsl:sequence select="map{'text': fm:name($e) || (if (count($e/ns:qualifier/ns:value[fm:is-surface(.)]) gt 1) then ', pinnad ' else ', pind ') || string-join($e/ns:qualifier/ns:value[fm:is-surface(.)] ! (normalize-space(@code), $fm:NONE)[. != ''][1], ', '), 'keys': ()}"/></xsl:when>
        <xsl:when test="fm:has($e/@displayName) or normalize-space($e/ns:originalText[1])">
          <xsl:sequence select="map{'text': fm:name($e), 'keys': ($e/@displayName[fm:has(.)] ! fm:name-key(..), $e/ns:originalText[normalize-space(.)] ! fm:text-key(.))},
              map{'text': fm:number($e), 'keys': fm:number-keys($e)}[fm:has($e/@value)]"/>
        </xsl:when>
        <xsl:when test="$name = 'id'"><xsl:sequence select="map{'text': string($e/@extension), 'keys': fm:id-key($e)}[fm:has($e/@extension)]"/></xsl:when>
        <xsl:when test="fm:is-text($e)"><xsl:sequence select="map{'text': fm:one-line($e), 'keys': $id || 't'}[normalize-space($e)]"/></xsl:when>
        <xsl:when test="fm:is-time($e) and (fm:has($e/@value) or $ends)">
          <xsl:variable name="moments" select="($e[fm:has(@value)], $ends)"/>
          <xsl:sequence select="map{'text': for $m in $moments return (' - '[not($m is $moments[1])], fm:time($m/@value)), 'keys': $moments ! (generate-id(.) || 'v')}"/>
        </xsl:when>
        <xsl:when test="$name = 'telecom'"><xsl:sequence select="map{'text': string($e/@value), 'contact': replace($e/@value, '^[a-zA-Z]+:', '')}[fm:has($e/@value)]"/></xsl:when>
        <xsl:when test="$e/@value/normalize-space(.) = ('true', 'false') or $type = 'BL' and $e/@value/normalize-space(.) = ('1', '0')">
          <xsl:sequence select="map{'text': if (normalize-space($e/@value) = ('true', '1')) then 'Jah' else 'Ei', 'keys': ()}"/>
        </xsl:when>
        <xsl:when test="fm:has($e/@value)"><xsl:sequence select="map{'text': fm:number($e), 'keys': fm:number-keys($e)}"/></xsl:when>
        <xsl:when test="fm:is-empty-result($e)"><xsl:sequence select="map{'text': if (fm:none-of-parameter($e)) then $fm:NONE else $fm:UNREADABLE, 'keys': ()}"/></xsl:when>
        <xsl:when test="$e/ns:numerator or $e/ns:denominator">
          <xsl:sequence select="map{'text': fm:ratio($e),
              'keys': fm:number-keys($e/(ns:numerator, ns:denominator)/(self::*, ns:low, ns:high))}[$e//@value[fm:has(.)]]"/>
        </xsl:when>
        <xsl:when test="fm:is-impossible($e)"><xsl:sequence select="map{'text': $fm:UNREADABLE, 'keys': ()}"/></xsl:when>
        <xsl:when test="$ends">
          <xsl:sequence select="map{'text': if (count($ends) = 2) then string-join($ends ! fm:number(.), ' - ')
              else fm:sign($ends) || fm:number($ends),
              'keys': fm:number-keys($ends)}"/>
        </xsl:when>
        <xsl:when test="$name = 'value' and fm:has($e/@code) or $name = map:keys($fm:labels) and fm:has($e/@code)"><xsl:sequence select="map{'text': string($e/@code), 'keys': ()}"/></xsl:when>
        <xsl:when test="$name = 'value' and empty($e/*)"><xsl:sequence select="map{'text': $fm:NONE, 'keys': ()}"/></xsl:when>
      </xsl:choose>
    </xsl:variable>
    <!-- The page has the kind of an entry, and who did it in what role, in words of its own: these are found by the words. -->
    <xsl:variable name="kind" select="$name = 'interpretationCode' and $e/@codeSystem = $fm:KINDS"/>
    <xsl:variable name="role" select="$e[self::ns:code or self::ns:functionCode or self::ns:id]/ancestor::*[fm:is-statement(.) or self::ns:performer or self::ns:author or self::ns:participant or self::ns:informant][1][not(fm:is-statement(.))]"/>
    <xsl:variable name="says" select="if ($kind) then $says ! map:put(., 'kind', true()) else if ($role) then $says ! map:put(., 'phrase', ?text) else
        if (fm:is-time($e) and $e/parent::*[fm:is-statement(.)] or $e/self::ns:value[fm:has(@displayName)]/parent::ns:qualifier) then $says ! map:put(., 'group', true()) else $says"/>
    <xsl:sequence select="$says ! map:put(map:put(., 'label', ($fm:labels($name), $e/self::ns:value/fm:right(..), $e/parent::ns:observationRange ! $fm:labels('observationRange'))[1]),
        'value', exists($e/self::ns:value/parent::*[fm:is-statement(.)]))"/>
    <!-- The parts, unless they are said already. -->
    <xsl:if test="fm:has-surfaces($e)"><xsl:sequence select="$e/ns:qualifier/ns:value[not(fm:is-surface(.))] ! fm:facts(.)"/></xsl:if>
    <xsl:if test="not(fm:is-text($e) or $name = ('name', 'addr') or $ends or fm:has-surfaces($e) or $e/ns:numerator or $e/ns:denominator)">
      <xsl:sequence select="$e/*[not(fm:is-statement(.) or self::ns:originalText or . is fm:kind($e))]
          [not((fm:is-statement($e) or fm:right($e)) and self::ns:code)]
          (: The assessment of a stopped result would read as its value. :)
          [not(self::ns:interpretationCode and fm:is-stopped($e))] ! fm:facts(.)"/>
      <xsl:sequence select="$e[fm:is-statement(.)]/ns:code/(ns:qualifier, ns:translation) ! fm:facts(.)"/>
    </xsl:if>
  </xsl:function>

  <xsl:template name="fm:rest">
    <xsl:param name="shown" as="map(*)" tunnel="yes"/>
    <xsl:for-each select="//ns:structuredBody//ns:section">
      <xsl:variable name="items" as="element()*">
        <!-- The older pages have no layout for a consent. -->
        <xsl:if test="fm:is-consent(root(.)/ns:ClinicalDocument) and not(map:contains($shown, 'decision'))">
          <xsl:call-template name="fm:decision-lines"><xsl:with-param name="body" select="ancestor::ns:structuredBody"/><xsl:with-param name="sections" select="."/></xsl:call-template>
        </xsl:if>
        <xsl:variable name="entries" as="element()*"><xsl:for-each select="ns:entry"><xsl:call-template name="fm:items"/></xsl:for-each></xsl:variable>
        <xsl:sequence select="$entries"/>
        <xsl:if test="fm:is-will(root(.)/ns:ClinicalDocument) and empty(ns:entry/*[fm:is-statement(.)])"><li>Otsus: <xsl:value-of select="$fm:NONE"/></li></xsl:if>
        <xsl:variable name="wills" select="ns:entry/ns:act[fm:is-will(root(.)/ns:ClinicalDocument)][not(fm:withheld(.))]"/>
        <xsl:for-each select="$wills[not(ns:effectiveTime/ns:high)][1][fm:end(.)]"><li>Otsus<xsl:value-of select="replace(fm:until(.), '^ \((.*)\)$', ': $1')"/></li></xsl:for-each>
        <xsl:call-template name="fm:section-text"/>
      </xsl:variable>
      <xsl:if test="$items">
        <h4><xsl:value-of select="(ns:title/normalize-space(.), ns:code/@displayName/string(), ns:code/@code/string())[normalize-space(.)][1]"/></h4>
        <ul><xsl:copy-of select="$items"/></ul>
      </xsl:if>
    </xsl:for-each>
  </xsl:template>

  <xsl:function name="fm:words" as="xs:string">
    <xsl:param name="text" as="xs:string"/>
    <xsl:sequence select="' ' || normalize-space(lower-case(replace(fm:untagged($text), '[^\p{L}\p{N}+.,&lt;&gt;%/-]+|[.,]+(\s|$)', ' '))) || ' '"/>
  </xsl:function>

  <!--
    What each entry of a section says, for the text of the section: the names and the data that the page or the list has, and each
    name together with its data. An entry that is withheld is not among them.
  -->
  <xsl:function name="fm:said" as="map(*)">
    <xsl:param name="entry" as="element()"/>
    <xsl:variable name="all" as="map(*)*">
      <xsl:for-each select="$entry//*[fm:is-statement(.)][not(ancestor-or-self::*[fm:is-statement(.)][fm:withheld(.)][not(fm:is-no(.))])]">
        <xsl:variable name="name" select="fm:statement-name(.)"/>
        <xsl:variable name="data" select="fm:facts(.)?text ! string(.), .//(@value | @unit | @displayName | ns:originalText)[ancestor::*[fm:is-statement(.)][1] is current()] ! fm:one-line(.)"/>
        <xsl:sequence select="map{'alone': ($name, $data) ! fm:words(.), 'pairs': ($data, fm:answer(.)) ! fm:words($name || ' ' || .)}"/>
      </xsl:for-each>
    </xsl:variable>
    <!-- As maps, since a text can have as many lines as an entry has data. -->
    <xsl:sequence select="map{'alone': map:merge($all?alone ! map:entry(., true())), 'pairs': map:merge($all?pairs ! map:entry(., true()))}"/>
  </xsl:function>

  <!--
    Whether an entry says what the page does not show of this line of the text. Each part must be a name or a datum of that one entry, or a label with a datum.
    A cell that ends in a colon is a label. What denies something, and a line of nothing but short parts, such as a number, must stand together with its name.
    Words that stand elsewhere on the page do not count: a remark can name the medicine to which the patient is allergic.
  -->
  <xsl:function name="fm:is-said" as="xs:boolean">
    <xsl:param name="cells" as="map(*)*"/>
    <xsl:param name="entries" as="map(*)*"/>
    <xsl:param name="by-words" as="map(xs:string, xs:integer*)"/>
    <xsl:variable name="line" select="fm:words(string-join($cells?text, ' '))"/>
    <xsl:variable name="parts" as="map(*)*" select="$cells[not(?shown)]?text ! tokenize(., '[;\n]')[normalize-space(fm:words(.))][not(matches(., ':\s*$'))]
        ! map{'words': fm:words(.), 'datum': fm:words(substring-after(., ':'))[normalize-space(.)], 'long': string-length(fm:words(replace(., '^.*:', ''))) ge 6,
            'denies': matches(fm:words(.), ' (ei|ega|pole|mitte|puudu\w*|negat\w*|eita\w*|välista\w*|нет|не|no|not) ')}"/>
    <xsl:variable name="shown" select="$cells?shown = true()"/>
    <!-- Only an entry that says each of the parts counts, so those that say the rarest of them are all there is to ask. -->
    <xsl:variable name="rarest" as="map(*)?" select="sort($parts, (), function($part) {count($by-words($part?words)) + sum($part?datum ! count($by-words(.)))})[1]"/>
    <xsl:variable name="speakers" as="xs:integer*" select="distinct-values($rarest ! (?words, ?datum) ! $by-words(.))"/>
    <xsl:sequence select="(some $n in $by-words($line) satisfies map:contains($entries[$n]?pairs, $line))
        or empty($parts) and $shown and exists($entries)
        or (some $n in $speakers, $entry in $entries[$n] satisfies
            ($shown or (some $part in $parts satisfies $part?long or map:contains($entry?pairs, $part?words)))
            and (every $part in $parts satisfies map:contains($entry?pairs, $part?words)
              or not($part?denies) and (some $words in ($part?words, $part?datum) satisfies map:contains($entry?alone, $words))))"/>
  </xsl:function>

  <!--
    The text of a section, as far as the page does not have it: when a line of a table, a list or a paragraph is on neither the page
    nor in the entries, or has a deleted text that the page does not show, all of that table, list or paragraph, with its headings. In a section with a denied or cancelled entry all
    of it: the text can say in its own words why, or give the entry as a fact, which the sentence before it lets the reader see.
  -->
  <xsl:variable name="fm:AS-WRITTEN" as="xs:string" select="fs:word('Tekst on esitatud nii, nagu see on dokumendis.', /)"/>
  <!-- The text can have the value of a result that was stopped. -->
  <xsl:variable name="fm:TEXT-OF-STOPPED" as="xs:string" select="fs:word('Selles jaotises on katkestatud analüüs.', /) || ' ' || $fm:AS-WRITTEN"/>
  <xsl:variable name="fm:TEXT-OF-DENIED" as="xs:string" select="fs:word('Selles jaotises on eitatud või tühistatud kanne.', /) || ' ' || $fm:AS-WRITTEN"/>
  <xsl:template name="fm:section-text">
    <xsl:param name="shown" as="map(*)" tunnel="yes" select="map{}"/>
    <!-- Every line of it, also one that the page has or an entry says. -->
    <xsl:param name="whole" as="xs:boolean" select="false()"/>
    <xsl:variable name="denied" select="exists(ns:entry//*[fm:is-statement(.)][fm:withheld(.)][not(fm:is-no(.))][fm:cancelled(.) or not(fm:unanswered(.))] | ns:entry//ns:criterion[fm:is-unknown-criterion(.)])"/>
    <!-- What the document knows nothing of, or a consent that is not in force yet, is neither denied nor cancelled. -->
    <xsl:variable name="refused" select="exists(ns:entry//*[fm:is-statement(.)][fm:withheld(.)][not(fm:is-no(.))][fm:cancelled(.) or not(fm:unanswered(.))]
        [fm:cancelled(.) or fm:unrelated(.) or fm:not-given(.) or not(fm:own-mark(.)) and not(fm:is-end(.)) and fm:negation(.) = 'true' or not(fm:unknown(.) or fm:is-undecided(.) or fm:is-no-will(.))])"/>
    <xsl:variable name="entries" as="map(*)*" select="ns:entry ! fm:said(.)"/>
    <!-- Which entries say these words, by their number. -->
    <xsl:variable name="by-words" as="map(xs:string, xs:integer*)">
      <xsl:map>
        <xsl:for-each-group select="for $n in 1 to count($entries) return distinct-values($entries[$n] ! (map:keys(?alone), map:keys(?pairs))) ! map{'words': ., 'entry': $n}" group-by="?words">
          <xsl:map-entry key="current-grouping-key()" select="current-group()?entry"/>
        </xsl:for-each-group>
      </xsl:map>
    </xsl:variable>
    <!-- In which line of the text each part of it stands, counted by the breaks before it, in one pass over the text. -->
    <xsl:variable name="line" as="map(xs:string, xs:integer)">
      <xsl:map>
        <xsl:for-each-group select="ns:text//(text()[normalize-space(.)] | ns:br[not(ancestor::ns:td)])" group-starting-with="ns:br">
          <xsl:variable name="number" select="position()"/>
          <xsl:for-each select="current-group()[self::text()]"><xsl:map-entry key="generate-id()" select="$number"/></xsl:for-each>
        </xsl:for-each-group>
      </xsl:map>
    </xsl:variable>
    <xsl:variable name="lost" as="element()*">
      <xsl:for-each-group select="ns:text//text()[normalize-space(.)][not(fm:between(.))]" group-adjacent="generate-id((ancestor::*[parent::ns:text][self::ns:paragraph or self::ns:list or self::ns:table], ancestor::ns:text[last()])[1])">
        <xsl:variable name="lines" as="map(*)*">
          <xsl:for-each-group select="current-group()" group-adjacent="generate-id((ancestor::*[self::ns:paragraph or self::ns:item or self::ns:tr or self::ns:caption[parent::ns:table or parent::ns:list]][1], ancestor::ns:text[last()])[1]) || $line(generate-id())">
            <xsl:variable name="cells" as="map(*)*">
              <xsl:for-each-group select="current-group()" group-adjacent="generate-id((ancestor::*[self::ns:td or self::ns:th or self::ns:caption][1], ancestor::ns:text[last()])[1])">
                <xsl:sequence select="map{'text': fm:as-written(current-group()), 'shown': every $part in current-group() satisfies map:contains($shown, fm:part-key($part))}"/>
              </xsl:for-each-group>
            </xsl:variable>
            <!-- Headings alone say nothing. -->
            <xsl:variable name="heading" select="every $part in current-group() satisfies $part/(ancestor::ns:th | ancestor::ns:caption)"/>
            <!-- What the document marks as deleted is a sign without a word, so no entry can say it. -->
            <xsl:variable name="deleted" select="current-group()[ancestor::ns:content[lower-case(normalize-space(@revised)) = 'delete']]"/>
            <xsl:sequence select="map{'cells': $cells, 'lost': $whole or (some $part in $deleted satisfies not(map:contains($shown, fm:part-key($part)))) or not($heading) and $cells?shown = false()
                and not(fm:is-said($cells, $entries, $by-words))}"/>
          </xsl:for-each-group>
        </xsl:variable>
        <xsl:if test="$denied or $lines?lost = true()">
          <xsl:for-each select="$lines">
            <li><xsl:value-of select="string-join(?cells?text ! normalize-space(.)[. != ''], ' | ')"/></li>
          </xsl:for-each>
        </xsl:if>
      </xsl:for-each-group>
    </xsl:variable>
    <xsl:sequence select="$lost[$whole]"/>
    <xsl:if test="$lost and not($whole) and not(fm:all-refused(.)) and ($denied or not(map:contains($shown, 'whole')))"><li><b>Tekst</b><xsl:value-of select="if ($refused) then ': ' || $fm:TEXT-OF-DENIED else if ($denied) then ': ' || $fm:AS-WRITTEN else if (ns:code[1]/@code = $fm:LABORATORY and (ns:entry//ns:observation[fm:is-stopped(.)] or ns:entry//*[fm:stopped-unsaid(.)])) then ': ' || $fm:TEXT-OF-STOPPED
        else if (exists(ns:entry//*[fm:is-statement(.)][fm:unanswered(.)])) then ': ' || $fm:AS-WRITTEN else ''"/><ul><xsl:copy-of select="$lost"/></ul></li></xsl:if>
  </xsl:template>

  <!--
    Whether the date or the age of an entry stands above its value on the page. A value of the entry must be on the page, and between
    the last date before it and the value stand these words; so the date of another entry never counts.
  -->
  <xsl:function name="fm:is-above" as="xs:boolean">
    <xsl:param name="fact" as="map(*)"/>
    <xsl:param name="facts" as="map(*)*"/>
    <xsl:param name="headings" as="map(*)"/>
    <xsl:variable name="values" select="$facts[not(?group)]?keys"/>
    <!-- A date that cannot be read has no words by which to find it: a dash of a period stands above every other value. -->
    <xsl:sequence select="boolean($fact?group) and not($fact?text ! (. instance of element()) = true()) and exists($values)
        and (every $key in $values satisfies contains($headings($key) ! fm:words(.()), fm:words(string-join($fact?text ! string(.)))))"/>
  </xsl:function>

  <!-- Whether the last kind that the page writes before a value of this entry is its own. The same words elsewhere are another entry's. -->
  <xsl:function name="fm:is-of-kind" as="xs:boolean">
    <xsl:param name="kind" as="item()*"/>
    <xsl:param name="facts" as="map(*)*"/>
    <xsl:param name="headings" as="map(*)"/>
    <xsl:sequence select="($facts[not(?group)]?keys ! $headings(. || '#') ! .()) = fm:words(string-join($kind ! string(.)))"/>
  </xsl:function>

  <!-- A will or an authorization of which every decision in this section is refused. Its text would still read as given. -->
  <xsl:function name="fm:all-refused" as="xs:boolean">
    <xsl:param name="section" as="element()"/>
    <xsl:variable name="decisions" select="$section/ns:entry//*[fm:is-statement(.)][not(.//*[fm:is-statement(.)])]"/>
    <xsl:sequence select="if (fm:is-consent(root($section)/ns:ClinicalDocument)) then fm:decided($section/ancestor::ns:structuredBody) = 'true'
        else root($section)/ns:ClinicalDocument/ns:code/@code = ('9', '18', '93') and exists($decisions) and (every $d in $decisions satisfies exists($d/ancestor-or-self::*[fm:is-statement(.)][fm:withheld(.)]))"/>
  </xsl:function>

  <!-- The answer to a question, which its name alone does not give. -->
  <xsl:function name="fm:answer" as="xs:string?">
    <xsl:param name="s" as="element()"/>
    <xsl:sequence select="if (not(fm:is-question($s)) or normalize-space($s/@nullFlavor) != '') then () else if (fm:negation($s) = 'true') then 'Ei' else 'Jah'"/>
  </xsl:function>

  <!-- One item for each statement within the context that says something the page does not, with those within it below. -->
  <xsl:template name="fm:items">
    <xsl:param name="shown" as="map(*)" tunnel="yes"/>
    <xsl:param name="headings" as="map(*)" tunnel="yes"/>
    <xsl:variable name="here" select="."/>
    <xsl:for-each select=".//*[fm:is-statement(.)][ancestor::*[fm:is-statement(.) or self::ns:entry][1] is $here]">
      <xsl:variable name="s" select="."/>
      <xsl:variable name="name" select="fm:statement-name(.)"/>
      <xsl:choose>
        <!-- Its decision stands under the title. -->
        <xsl:when test="fm:is-undecided(.)"/>
        <xsl:when test="fm:withheld(.) and not(fm:is-no(.))">
          <li>
            <b><xsl:value-of select="fm:any-name(.)"/></b>
            <xsl:if test="fm:is-vaccination(.) and ns:effectiveTime[fm:has(@value)]"><xsl:text> </xsl:text><xsl:sequence select="fm:time(ns:effectiveTime[fm:has(@value)][1]/@value)"/></xsl:if>
            <xsl:text>: </xsl:text>
            <xsl:sequence select="if (fm:unanswered(.) and not(fm:cancelled(.) or fm:unrelated(.))) then $fm:NONE else $fm:UNREADABLE"/>
            <!-- Why a vaccination was not given. -->
            <xsl:if test="fm:is-vaccination(.)">
              <xsl:for-each select="ns:entryRelationship[@typeCode = 'RSON']/*[fm:is-statement(.)][not(fm:withheld(.))]/fm:facts(.)[?value]"><xsl:text>; </xsl:text><xsl:sequence select="?text"/></xsl:for-each>
            </xsl:if>
          </li>
        </xsl:when>
        <xsl:otherwise>
          <!-- A value that only repeats the name adds nothing to it. -->
          <xsl:variable name="facts" select="fm:facts(.)[not(?value and ?text instance of xs:string and (?text = $name or current()/fm:is-no(.) and ?text = $fm:NONE))]"/>
          <xsl:variable name="missing" select="for $fact in $facts return if ($fact?kind) then not(fm:is-of-kind($fact?text, $facts, $headings))
              else fm:is-lost($fact, $shown) and not(fm:is-above($fact, $facts, $headings))"/>
          <xsl:variable name="lost" select="$facts[subsequence($missing, position(), 1)]"/>
          <xsl:variable name="answer" select="(fm:answer(.), current()[fm:stopped-unsaid(.)] ! fm:stopped-word(.))"/>
          <xsl:variable name="below" as="element()*"><xsl:call-template name="fm:items"/></xsl:variable>
          <!-- A name that nothing follows is itself what is lost. -->
          <xsl:variable name="names" select="ns:code[1]/(@displayName[fm:has(.)] ! (generate-id(..) || 'n'), ns:originalText[normalize-space(.)] ! fm:text-key(.))"/>
          <xsl:variable name="kind" select="fm:kind(.)"/>
          <xsl:variable name="unnamed" select="if ($kind) then not(fm:is-of-kind($name, $facts, $headings)) else $name != '' and empty(($facts[not(?label = 'Aeg')], .//*[fm:is-statement(.)])) and not($names ! $shown(.) = true())
              or ns:code[1]/ns:originalText[normalize-space(.)] and not($shown(fm:text-key(ns:code[1]/ns:originalText[1])))"/>
          <xsl:variable name="state" select="fm:state(.)"/>
          <xsl:if test="exists(($lost, $below)) or $unnamed or fm:is-no(.) or fm:stopped-unsaid(.) or contains($state, $fm:STOPPED) or contains($state, $fm:PAUSED) or fm:marked(.) and not($names ! $shown(.) = true())">
            <li>
              <xsl:if test="$name or $state"><b><xsl:value-of select="$name || $state"/></b></xsl:if>
              <!-- Over what is listed below it a name has its value, also one that the page shows. -->
              <xsl:for-each select="$answer ! map{'text': .}, if (empty($lost) and ($below or $kind)) then $facts else $facts[?value or subsequence($missing, position(), 1)]">
                <xsl:value-of select="(if (position() = 1) then (if ($name) then ': ' else '') else '; ') || ?label ! (. || ': ')"/>
                <xsl:sequence select="?text"/>
              </xsl:for-each>
              <xsl:if test="$below"><ul><xsl:copy-of select="$below"/></ul></xsl:if>
            </li>
          </xsl:if>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>

  <!--
    The sign that the renderer writes between two cells, or two rows, whose words a page could run together (HTML policy
    rule 33). This page sets its values apart itself, so it does not get the sign.
  -->
  <xsl:function name="fm:between" as="xs:boolean">
    <xsl:param name="text" as="text()"/>
    <xsl:sequence select="matches($text, '^\s*\p{Co}\s*$') and local-name($text/..) = ('table', 'thead', 'tbody', 'tfoot', 'tr')"/>
  </xsl:function>
  <xsl:template match="ns:structuredBody//text()[fm:between(.)]" mode="fm:copy" priority="5"/>
</xsl:stylesheet>
