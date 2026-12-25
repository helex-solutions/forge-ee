<?xml version="1.0" encoding="UTF-8"?>
<!--
  The ambulance card of elustamine.xsl, 6.1 to 9.0, with what its page leaves out or shows wrongly.

  The published templates draw the page, from a copy of the document. Product owner, 2026-12-22:
  - Every measurement of the objective state has a column of its own, in the order of time; one without a time stands after
    them. The page shows the earliest and the latest.
  - Blood in vomit stands in its own row, also under the code of blood in stool, which the published document gives it.
    Where the name and the code of such a finding differ, the rows of both say so.
  - Paralysis stands under the limb that the document names, and the witness of the cardiac arrest in its place. The page looks
    for other codes than the documents have, and then shows a heading with nothing after it.
  - A handover to another crew or person has its own date, each of several, or [ei ole märgitud]. The page shows the first date of the document.
  - What the page leaves out stands after it, under the headings of the document. A question without an answer has [ei ole
    märgitud] beside its name, which alone would read as a yes.
  - A name that the page sets apart from its value by colour alone is bold, with a space after it.
  - A procedure that failed or was broken off says so beside its name, a medicine too; a shock or a pacing during a
    resuscitation, where the page has a heading of its own, beside its time.
  - Of two shocks, pacings or states of the patient during a resuscitation the page has the earliest and says that there are
    others, which stand whole after the page; of two blood pressures of one measurement it has the first. The page writes the
    values of both side by side.
  - How many times a shock was given is the sum of all counts, or the words when one of them is unknown or no number.
  - A time on another day than the one over the times of the call has its date.
  - The page says that the patient refuses further help only when the document has a refusal that is not denied, stopped or unknown.
    A statement or a text that may be a refusal, but is not written as one, has [ei saa töödelda] there.
  - A procedure, a medicine or another act of which the document says that it knows nothing has [ei ole märgitud] beside its name.
  - What the document denies (negationInd) or has cancelled is not on the page, which would show it as a fact; after the page
    [ei saa töödelda] stands for it, with the name of what an observation asks.
  - The text of every section stands after what its entries say, whole. Where one of them is denied or cancelled, a line over the
    text says so.

  How a left-out value is found: in the copy every name, text and number has a tag of characters that the document does not
  have. The tags on the drawn page tell which values are on it; then they are taken away. A tag that gets lost shows its value a
  second time and never hides one.

  The page compares names of elements with their prefix, and types of values as text. The copy has neither prefix, so that a
  document with prefixes shows its values too, and a value of a type that the page does not know is shown all the same.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xmlns:map="http://www.w3.org/2005/xpath-functions/map"
    xmlns:ns="urn:hl7-org:v3"
    xmlns:fr="urn:forge-strict:resuscitation"
    xmlns:forge="urn:forge-strict" xmlns:fs="urn:forge-strict:status"
    exclude-result-prefixes="#all">
  <xsl:import href="status.xsl"/>
  <xsl:mode name="fr:tag" on-no-match="shallow-copy"/>
  <xsl:mode name="fr:page" on-no-match="shallow-copy"/>
  <xsl:mode name="fr:join" on-no-match="shallow-copy"/>
  <xsl:mode name="fr:clean" on-no-match="shallow-copy"/>

  <!-- Set by the renderer for each render: the place of the unprocessable words needs it. -->
  <xsl:param name="forge-strict-nonce"/>

  <!-- Our own words, in the language of the document, which is told as the renderer does. -->
  <xsl:variable name="fr:NONE" as="xs:string" select="
      (map{'RUS': '[не указано]', 'ENG': '[not recorded]'}(upper-case(normalize-space((/ns:ClinicalDocument/ns:languageCode/@code)[1]))),
       '[ei ole märgitud]')[1]"/>
  <!--
    What cannot be processed: one character for private use that neither the document nor the tags below have. It goes through
    the texts of this module like a word, and at the end the place of the unprocessable words stands for it. So the renderer
    writes the words and the line at the top, and counts them (HTML policy rule 20).
  -->
  <xsl:variable name="fr:UNREADABLE" as="xs:string" select="
      let $said := string-join((//text(), //@*))
      return (reverse(57344 to 63743) ! codepoints-to-string(.))[not(contains($said, .) or contains($fr:signs, .))][1]"/>
  <xsl:mode name="fr:place" on-no-match="shallow-copy"/>
  <xsl:template match="text()[contains(., $fr:UNREADABLE)]" mode="fr:place">
    <xsl:for-each select="tokenize(., $fr:UNREADABLE)">
      <xsl:if test="position() gt 1"><span data-forge-strict="{$forge-strict-nonce}:part"/></xsl:if>
      <xsl:value-of select="."/>
    </xsl:for-each>
  </xsl:template>

  <!--
    The renderer takes an element that holds the place of the words and nothing else for one that it has replaced itself, and
    such a one has no style. A width left there would cost the whole cell, its labels too.
  -->
  <xsl:template match="*[@style][string(.) = $fr:UNREADABLE][count(node()) = 1][text()]" mode="fr:place">
    <xsl:copy>
      <xsl:copy-of select="@* except @style"/>
      <xsl:apply-templates mode="#current"/>
    </xsl:copy>
  </xsl:template>

  <!-- ===== Tags ===== -->

  <!-- 64 characters of the private use area that the document does not have: 62 for letters and digits, a start and an end. -->
  <xsl:variable name="fr:signs" as="xs:string" select="
      let $said := string-join((//text(), //@*))
      return string((for $block in 0 to 98
                     return codepoints-to-string((57344 + 64 * $block) to (57407 + 64 * $block))[translate($said, ., '') = $said])[1])"/>
  <xsl:variable name="fr:start" as="xs:string" select="substring($fr:signs, 63, 1)"/>
  <xsl:variable name="fr:end" as="xs:string" select="substring($fr:signs, 64, 1)"/>
  <xsl:variable name="fr:letters" as="xs:string" select="'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'"/>

  <!-- The key of a part of an element: n its name (displayName), t its text, x its number (extension), v its value. -->
  <xsl:function name="fr:tag" as="xs:string">
    <xsl:param name="key" as="xs:string"/>
    <xsl:sequence select="$fr:start || translate($key, $fr:letters, $fr:signs) || $fr:end"/>
  </xsl:function>

  <!-- Empty brackets that the document has itself have an empty tag, which keeps them on the page. -->
  <xsl:function name="fr:own" as="xs:string">
    <xsl:param name="text" as="xs:string"/>
    <xsl:sequence select="replace($text, '\((\s*\))', '(' || fr:tag('') || '$1')"/>
  </xsl:function>

  <xsl:function name="fr:untagged" as="xs:string">
    <xsl:param name="text" as="xs:string?"/>
    <xsl:sequence select="replace($text, $fr:start || '[^' || $fr:end || ']*' || $fr:end, '')"/>
  </xsl:function>

  <xsl:function name="fr:keys" as="map(xs:string, xs:boolean)">
    <xsl:param name="text" as="xs:string"/>
    <xsl:sequence select="map:merge(tokenize($text, $fr:start)[position() gt 1] ! map{translate(substring-before(., $fr:end), $fr:signs, $fr:letters): true()})"/>
  </xsl:function>

  <xsl:variable name="fr:statements" as="xs:string*"
      select="'observation', 'procedure', 'act', 'substanceAdministration', 'supply', 'encounter', 'organizer', 'observationMedia', 'regionOfInterest'"/>

  <xsl:function name="fr:is-statement" as="xs:boolean">
    <xsl:param name="e" as="node()"/>
    <xsl:sequence select="local-name($e) = $fr:statements"/>
  </xsl:function>

  <!-- An element that says something in its own text; it is taken as one. -->
  <xsl:function name="fr:is-text" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists($e/text()[normalize-space(.)] | $e[local-name() = ('text', 'originalText', 'desc')])
        and not($e/descendant-or-self::*[fr:is-statement(.)] or $e/self::ns:section or $e/self::ns:entry)"/>
  </xsl:function>

  <xsl:template match="ns:*" mode="fr:tag">
    <xsl:element name="{local-name()}" namespace="urn:hl7-org:v3">
      <xsl:copy-of select="namespace-node()[not(. = 'urn:hl7-org:v3')]"/>
      <xsl:apply-templates select="@*" mode="#current"/>
      <xsl:if test="ancestor::ns:structuredBody">
        <xsl:attribute name="fr-id" select="generate-id()"/>
      </xsl:if>
      <xsl:apply-templates mode="#current"/>
    </xsl:element>
  </xsl:template>

  <xsl:template match="@xsi:type" mode="fr:tag">
    <xsl:attribute name="xsi:type" select="replace(normalize-space(.), '^.*:', '')"/>
  </xsl:template>

  <xsl:template match="ns:structuredBody//@displayName[normalize-space(.)] | ns:structuredBody//ns:id/@extension[normalize-space(.)]" mode="fr:tag">
    <xsl:attribute name="{name()}" select="fr:own(.) || fr:tag(generate-id(..) || (if (name() = 'displayName') then 'n' else 'x'))"/>
  </xsl:template>

  <!-- The page compares the words of an address, so those have no tag; the address has one as a whole. -->
  <xsl:template match="ns:structuredBody//text()[normalize-space(.)][not(ancestor::ns:addr)]" mode="fr:tag">
    <xsl:variable name="unit" select="ancestor::*[fr:is-text(.)][last()]"/>
    <xsl:value-of select="fr:own(.)"/>
    <xsl:if test="ancestor::ns:text/parent::ns:section">
      <!-- The text of a section: the page takes parts of it. -->
      <xsl:value-of select="fr:tag(generate-id())"/>
    </xsl:if>
    <xsl:if test="$unit and not($unit/parent::ns:section) and . is $unit/descendant::text()[normalize-space(.)][last()]">
      <xsl:value-of select="fr:tag(generate-id($unit) || 't')"/>
    </xsl:if>
  </xsl:template>

  <!-- ===== The copy for the page ===== -->

  <xsl:function name="fr:status" as="xs:string*">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="$e/fs:status(.)"/>
  </xsl:function>

  <!--
    Denied or cancelled. The renderer decides that for every page and writes it on the statement as the attribute verdict (HTML
    policy rule 32). A relation has none, so its own negation is read. So is a finding of which the document says that it knows
    nothing, whatever value stands beside that (product owner, 2026-12-23). A procedure, a medicine and an act that are unknown
    stay, with the words that nothing is recorded, and so does work that was begun and broken off.
  -->
  <xsl:function name="fr:denied" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="fr:refused($e) or $e/@forge:verdict = 'unknown' and not(fr:unknown($e))"/>
  </xsl:function>
  <xsl:function name="fr:refused" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="$e/@forge:verdict = ('denied', 'cancelled', 'not-given') or exists($e/@negationInd[not(normalize-space(.) = ('false', '0'))])"/>
  </xsl:function>

  <xsl:template match="ns:structuredBody//*[fr:denied(.)]" mode="fr:page" priority="3"/>

  <!--
    The page says that the patient refuses further help for the section of a refusal, whatever is in it. So the copy has only a
    section with a refusal that is valid; what another one has stands after the page.
  -->
  <xsl:function name="fr:refuses" as="xs:boolean">
    <xsl:param name="act" as="element()"/>
    <xsl:sequence select="$act/ns:code/@code ! upper-case(normalize-space(.)) = 'REJECT' and fr:stands($act)"/>
  </xsl:function>
  <!-- Whether nothing says that a statement does not hold: that it was denied, taken back, broken off or replaced, or is unknown. -->
  <xsl:function name="fr:stands" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="empty($e/ancestor-or-self::*[fr:denied(.) or fr:is-statement(.) and (@nullFlavor or fr:status(.) = ('aborted', 'held', 'suspended', 'obsolete'))])"/>
  </xsl:function>
  <!-- The section of a refusal. The page knows it by its exact code alone, which the copy therefore has. -->
  <xsl:function name="fr:rejects" as="xs:boolean">
    <xsl:param name="section" as="element()"/>
    <xsl:sequence select="$section/ns:code/@code ! upper-case(normalize-space(.)) = 'REJECT'"/>
  </xsl:function>
  <xsl:template match="ns:section[fr:rejects(.)]/ns:code/@code" mode="fr:page"><xsl:attribute name="code" select="'REJECT'"/></xsl:template>
  <!-- The refusals in a section of another code or none. -->
  <xsl:function name="fr:strays" as="element()*">
    <xsl:param name="section" as="element()"/>
    <xsl:sequence select="$section[not(fr:rejects(.))]/ns:entry//*[fr:is-statement(.)][ns:code/@code ! upper-case(normalize-space(.)) = 'REJECT']"/>
  </xsl:function>
  <!--
    A section that has no refusal in the usual form, but a statement that may be one, or a text alone, which may tell of one; or a
    refusal in a section of another kind. One of another code or none counts too when its title says that the patient refuses.
    The page would say nothing of it.
  -->
  <xsl:function name="fr:may-refuse" as="xs:boolean">
    <xsl:param name="section" as="element()"/>
    <xsl:sequence select="exists(fr:strays($section)[fr:stands(.)]) or (fr:no-refusal($section) or fr:titled($section)) and (
        exists($section/ns:entry//*[fr:is-statement(.)][not(self::ns:organizer and .//*[fr:is-statement(.)])][fr:stands(.)])
        or exists($section/ns:text[normalize-space(.) or .//ns:renderMultiMedia]) and empty($section/ns:entry//*[fr:is-statement(.)]))"/>
  </xsl:function>
  <xsl:function name="fr:titled" as="xs:boolean">
    <xsl:param name="section" as="element()"/>
    <xsl:sequence select="not(fr:rejects($section)) and $section/ns:title/contains(lower-case(replace(fr:untagged(.), '[\s\p{Z}]+', ' ')), 'keeldub edasisest abist') = true()"/>
  </xsl:function>
  <xsl:function name="fr:no-refusal" as="xs:boolean">
    <xsl:param name="section" as="element()"/>
    <xsl:sequence select="fr:rejects($section) and not($section/ns:entry/ns:act/fr:refuses(.) = true())"/>
  </xsl:function>
  <xsl:template match="ns:section[fr:no-refusal(.)] | ns:section[fr:rejects(.)]/ns:entry[ns:act[not(fr:refuses(.))]]" mode="fr:page" priority="5"/>

  <xsl:template match="div[contains-token(@class, 'print-visiidi-tulemus')]//td" mode="fr:clean">
    <xsl:param name="may-refuse" as="xs:boolean" tunnel="yes"/>
    <xsl:copy>
      <xsl:apply-templates select="@*, node()" mode="#current"/>
      <xsl:if test="$may-refuse">
        <xsl:value-of select="if (node()[not(self::span)][normalize-space(.)]) then '; ' else ' '"/>
        <b><xsl:value-of select="$fr:REFUSAL || ': ' || $fr:UNREADABLE"/></b>
      </xsl:if>
    </xsl:copy>
  </xsl:template>
  <xsl:variable name="fr:REFUSAL" as="xs:string" select="'Edasisest abist keeldumine'"/>

  <xsl:variable name="fr:PLANNED" as="xs:string" select="fs:word('planeeritud', /)"/>
  <xsl:variable name="fr:STOPPED" as="xs:string" select="fs:word('katkestatud', /)"/>
  <!-- What the name of a procedure or a medicine would not say: that it did not succeed, is only planned or was broken off. -->
  <xsl:function name="fr:failure" as="xs:string?">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="answers" as="xs:string*" select="
        $e/*/ns:observation[not(fr:denied(.))][ns:interpretationCode/@code = '16.1.4' or ns:interpretationCode/fr:plain(@displayName) = 'protseduuri õnnestumine']
        /(if (ns:value) then ns:value ! normalize-space(fr:untagged(fr:value(.))) else $fr:NONE)"/>
    <xsl:variable name="not-yes" select="distinct-values($answers[lower-case(.) != 'jah'])"/>
    <xsl:sequence select="string-join((if (exists($not-yes)) then 'Protseduuri õnnestumine: ' || string-join($not-yes, ', ') else (),
                                       fr:planned($e), if (fr:status($e) = 'aborted') then $fr:STOPPED else ()), ', ')[. != '']"/>
  </xsl:function>

  <!-- A procedure or an observation that the page would show as done (HTML policy rule 34). A vaccination that is planned was not given.
       The advice to a patient who stays at home (21.1) is a request in every document. -->
  <xsl:function name="fr:planned" as="xs:string?">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="$fr:PLANNED[$e/(self::ns:procedure[not(ancestor::ns:section[1]/ns:code/@code = 'IMM')] | self::ns:observation[not(ns:interpretationCode/@code = '21.1')])[not(ancestor::ns:section[1]/ns:code/@code = ('DIR', 'REF'))]
        and (not(lower-case(replace($e/@moodCode, '[\s\p{Z}\p{Cf}]', '')) = ('', 'evn')) or fr:status($e) = 'new')]"/>
  </xsl:function>

  <!-- One of which the document says that it knows nothing (nullFlavor on the whole statement). The page shows it as done. -->
  <xsl:function name="fr:unknown" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists($e[self::ns:procedure or self::ns:substanceAdministration or self::ns:act
        or (self::ns:observation or self::ns:encounter)
          and (ancestor::ns:section[1][fr:rejects(.)] or ns:code/@code ! upper-case(normalize-space(.)) = 'REJECT')]/@nullFlavor)"/>
  </xsl:function>

  <!-- What stands beside the name of a procedure or a medicine. -->
  <xsl:function name="fr:beside" as="xs:string?">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="string-join(((' ' || $fr:NONE)[fr:unknown($e)], fr:failure($e) ! (' (' || . || ')')))[. != '']"/>
  </xsl:function>

  <!-- How many times a procedure was done, where the page adds that up. A count that is no number would make its sum fail or wrong. -->
  <xsl:function name="fr:count" as="xs:string?">
    <xsl:param name="procedure" as="element()?"/>
    <xsl:variable name="counts" as="xs:string*" select="
        $procedure[parent::ns:entry/parent::ns:section/ns:code/@code = 'AMBULANCEPROC'][ns:code/@code = $fr:counted]//ns:observation[ns:interpretationCode/@code = '16.45']
        /(if (ancestor-or-self::*[fr:denied(.)]) then $fr:UNREADABLE
          else if (empty(ns:value)) then $fr:NONE
          else ns:value ! (if (matches(@value, '^\s*\d+(\.\d+)?\s*$')) then normalize-space(@value) else if (fr:value(.) = $fr:NONE) then $fr:NONE else $fr:UNREADABLE))"/>
    <xsl:variable name="count" as="xs:string?" select="
        if (empty($counts)) then ()
        else (($fr:UNREADABLE, $fr:NONE)[. = $counts], string(sum($counts[matches(., '^\d')] ! xs:decimal(.))))[1]"/>
    <!-- Of two of them the page says nothing when it was once. -->
    <xsl:sequence select="$count[not(. = '1' and $procedure/ns:code/@code = ('16.15', '16.16'))]"/>
  </xsl:function>
  <xsl:variable name="fr:counted" as="xs:string*" select="'12.14', '16.8', '16.15', '16.16'"/>

  <!-- With this code the page writes the name alone, in the same order. -->
  <xsl:template match="ns:section[ns:code/@code = 'AMBULANCEPROC']/ns:entry/ns:procedure/ns:code/@code[. = $fr:counted]" mode="fr:page">
    <xsl:attribute name="code" select=". || '-'"/>
  </xsl:template>
  <xsl:template match="ns:structuredBody//ns:procedure/ns:code[1]/@displayName" mode="fr:page">
    <xsl:attribute name="displayName" select="string-join((., fr:count(../..) ! (' (Kordade arv: ' || . || ')'), fr:beside(../..)))"/>
  </xsl:template>
  <xsl:template match="ns:procedure[fr:beside(.)]/ns:code[1]/ns:originalText[normalize-space(.)]" mode="fr:page">
    <xsl:copy><xsl:copy-of select="@*, node()"/><xsl:value-of select="fr:beside(../..)"/></xsl:copy>
  </xsl:template>

  <!-- The way of transport stands with its name and its value. -->
  <xsl:template match="ns:section[ns:code/@code = 'TRANSP']//ns:observation[fr:planned(.) or fr:status(.) = 'aborted']/ns:interpretationCode/@displayName" mode="fr:page">
    <xsl:attribute name="displayName" select=". || ' (' || (fr:planned(../..), $fr:STOPPED)[1] || ')'"/>
  </xsl:template>

  <!-- The name that the page writes of a medicine. -->
  <xsl:function name="fr:medicine" as="node()?">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="$e/ns:consumable/ns:manufacturedProduct/ns:manufacturedMaterial/ns:code/((ns:originalText, @displayName)[normalize-space(.)][1])[1]"/>
  </xsl:function>
  <xsl:template match="ns:substanceAdministration[fr:beside(.)]/ns:consumable/ns:manufacturedProduct/ns:manufacturedMaterial/ns:code/@displayName" mode="fr:page">
    <xsl:attribute name="displayName" select=". || fr:beside(ancestor::ns:substanceAdministration[1])"/>
  </xsl:template>
  <xsl:template match="ns:substanceAdministration[fr:beside(.)]/ns:consumable/ns:manufacturedProduct/ns:manufacturedMaterial/ns:code/ns:originalText[normalize-space(.)]" mode="fr:page">
    <xsl:copy><xsl:copy-of select="@*, node()"/><xsl:value-of select="fr:beside(ancestor::ns:substanceAdministration[1])"/></xsl:copy>
  </xsl:template>

  <!--
    The page has one place each for a shock, a pacing and a state of the patient during a resuscitation, and would write the
    values of two of them side by side. It has the earliest, and says beside its time that there are others; those stand whole
    after the page.
  -->
  <xsl:function name="fr:kind" as="xs:string?">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="$e[ancestor::ns:section/ns:code/@code = 'CPR']/(self::ns:procedure/ns:code/@code[. = ('12.14', '12.16')],
        self::ns:observation/ns:interpretationCode/@code[. = ('12.12', '12.24', '12.25')])[1]/string()"/>
  </xsl:function>

  <!-- The time that the page writes first. -->
  <xsl:function name="fr:place" as="attribute()?">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="if (fr:kind($e) = '12.16') then (($e/ns:effectiveTime/ns:low/@value)[1], ($e/ns:effectiveTime/ns:high/@value)[1])[normalize-space(.)][1]
        else ($e/ns:effectiveTime/@value)[1][normalize-space(.)]"/>
  </xsl:function>

  <xsl:function name="fr:kin" as="element()*">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="kind" select="fr:kind($e)"/>
    <xsl:perform-sort select="root($e)//ns:section[ns:code/@code = 'CPR']//(ns:procedure | ns:observation)[fr:kind(.) = $kind][not(ancestor-or-self::*[fr:denied(.)])]">
      <!-- One of which the document knows nothing gives way to another. -->
      <xsl:sort select="exists(@nullFlavor)"/>
      <xsl:sort select="empty(fr:place(.))"/>
      <xsl:sort select="empty(fr:moment(string(fr:place(.))))"/>
      <xsl:sort select="string(fr:moment(string(fr:place(.)))[3])"/>
    </xsl:perform-sort>
  </xsl:function>

  <xsl:function name="fr:note" as="xs:string?">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="all" select="fr:kin($e)"/>
    <!-- One without a time that can be read may have been earlier. -->
    <xsl:variable name="dated" select="count($all[exists(fr:moment(string(fr:place(.))))])"/>
    <xsl:variable name="moment" select="string(fr:moment(string(fr:place($all[1])))[3])"/>
    <xsl:variable name="earlier" select="$all[position() gt 1]/string(fr:moment(string(fr:place(.)))[3])[. != ''] ! (. lt $moment) = true()"/>
    <xsl:variable name="which" select="if ($earlier or $moment = '') then 'üks' else if ($dated = count($all)) then 'esimene' else if ($dated gt 0) then 'varaseim teadaoleva ajaga' else 'üks'"/>
    <xsl:sequence select="string-join((if (count($all) gt 1) then $which || ' ' || count($all) || '-st, ülejäänud lehe lõpus' else (),
        fr:failure($e), $fr:NONE[fr:unknown($e)]), '; ')[. != '']"/>
  </xsl:function>

  <!-- What the page has no place for, or no place to say what is wrong with it. -->
  <xsl:template match="ns:procedure[fr:kind(.)][not(. is fr:kin(.)[1]) or fr:note(.) and empty(fr:place(.))]
      | ns:observation[fr:kind(.)][not(. is fr:kin(.)[1]) or fr:note(.) and empty(fr:place(.))]
      | ns:substanceAdministration[fr:beside(.)][empty(fr:medicine(.))]" mode="fr:page" priority="2"/>
  <xsl:template match="*[fr:kind(.)]/ns:effectiveTime" mode="fr:page">
    <xsl:copy>
      <xsl:apply-templates select="@*" mode="#current"/>
      <xsl:if test="fr:note(..)"><xsl:attribute name="fr-note" select="fr:note(..)"/></xsl:if>
      <xsl:apply-templates mode="#current"/>
    </xsl:copy>
  </xsl:template>

  <!-- One that is denied, with no other beside it, has the words at its time, where the page has its labels. -->
  <xsl:template match="ns:structuredBody//*[fr:denied(.)][fr:kind(.)][empty(fr:kin(.))]" mode="fr:page" priority="4">
    <xsl:copy>
      <xsl:copy-of select="ns:code, ns:interpretationCode"/>
      <xsl:apply-templates select="ns:effectiveTime" mode="fr:unreadable"/>
    </xsl:copy>
  </xsl:template>
  <xsl:mode name="fr:unreadable" on-no-match="shallow-copy"/>
  <xsl:template match="@value" mode="fr:unreadable"><xsl:attribute name="value" select="$fr:UNREADABLE"/></xsl:template>

  <!-- A count of shocks is in the place of the shock on the page, so one of another procedure is not. -->
  <xsl:template match="ns:section[ns:code/@code = 'CPR']//ns:observation[not(ancestor::ns:procedure/ns:code/@code = '12.14')]/ns:interpretationCode/@code[. = '16.45']" mode="fr:page">
    <xsl:attribute name="code" select="'other'"/>
  </xsl:template>

  <!-- Of the amount of oxygen the page writes a number with its unit alone, and an empty place for a range or an unknown one. -->
  <xsl:template match="ns:section[ns:code/@code = 'AMBULANCEPROC']/ns:entry/ns:procedure[ns:code/@code = '16.17']//ns:observation[ns:interpretationCode/@code = '12.18.2.1']/ns:value[not(normalize-space(@value))]" mode="fr:page">
    <xsl:copy>
      <xsl:copy-of select="@* except @unit"/>
      <xsl:attribute name="value" select="fr:untagged(fr:value(.))"/>
      <xsl:apply-templates mode="#current"/>
    </xsl:copy>
  </xsl:template>

  <!-- ===== Blood pressure ===== -->

  <!-- The systolic pressure that the page shows for a measurement or a state, with the diastolic and the mean one of the same measuring. -->
  <xsl:function name="fr:pressure" as="element()*">
    <xsl:param name="scope" as="element()?"/>
    <xsl:variable name="all" select="$scope//ns:observation[ns:interpretationCode/@code = $fr:pressures][not(ancestor-or-self::*[fr:denied(.)])]"/>
    <xsl:variable name="systolic" select="$all[ns:interpretationCode/@code = '12.24.8.1']"/>
    <xsl:variable name="group" select="fr:battery($systolic[1])"/>
    <!-- After a second systolic one in the same group nobody can tell which it belongs to. -->
    <xsl:variable name="with" select="$all[fr:battery(.) = $group][for $o in . return count($systolic[fr:battery(.) = $group][. &lt;&lt; $o]) le 1]"/>
    <xsl:variable name="diastolic" select="$with[ns:interpretationCode/@code = '12.24.8.2'][1]"/>
    <xsl:if test="$systolic and ($diastolic or not($all[ns:interpretationCode/@code = '12.24.8.2']))">
      <xsl:sequence select="$systolic[1], $diastolic, $with[ns:interpretationCode/@code = '13.3.2.3'][1]"/>
    </xsl:if>
  </xsl:function>
  <xsl:variable name="fr:pressures" as="xs:string*" select="'12.24.8.1', '12.24.8.2', '13.3.2.3'"/>
  <xsl:function name="fr:battery" as="xs:string">
    <xsl:param name="o" as="element()?"/>
    <xsl:sequence select="generate-id($o/ancestor::*[self::ns:organizer or self::ns:observation][1])"/>
  </xsl:function>

  <xsl:template match="ns:observation/ns:interpretationCode/@code[. = $fr:pressures]" mode="fr:page">
    <xsl:variable name="scope" select="ancestor::ns:observation[ns:interpretationCode/@code = ('12.24', '12.25', '13.3')][1]"/>
    <xsl:attribute name="code" select="if ($scope and not(fr:pressure($scope) intersect ../..)) then 'other' else ."/>
  </xsl:template>
  <!--
    "130/" looks cut off. So beside the systolic one a denied diastolic one of the same measuring has the words in its place,
    and one that a state does not have the sign; the page has the stroke there in any case.
  -->
  <xsl:template match="ns:structuredBody//ns:observation[ns:interpretationCode/@code = '12.24.8.1']" mode="fr:page" priority="1">
    <xsl:variable name="scope" select="ancestor::ns:observation[ns:interpretationCode/@code = ('12.24', '12.25', '13.3')][1]"/>
    <xsl:variable name="pressure" select="fr:pressure($scope)"/>
    <xsl:choose>
      <!-- "/80" looks cut off as well: a systolic one without a value has the sign in a state. -->
      <xsl:when test=". is $pressure[1] and not(ns:value) and $pressure/ns:value and $scope/ns:interpretationCode/@code = ('12.24', '12.25')">
        <xsl:copy>
          <xsl:apply-templates select="@*, node()" mode="#current"/>
          <xsl:for-each select="$pressure[ns:value][1]/ns:value[1]"><xsl:copy><xsl:attribute name="value" select="$fr:NONE"/></xsl:copy></xsl:for-each>
        </xsl:copy>
      </xsl:when>
      <xsl:otherwise><xsl:next-match/></xsl:otherwise>
    </xsl:choose>
    <xsl:if test=". is $pressure[1] and not($pressure[ns:value]/ns:interpretationCode/@code = '12.24.8.2')">
      <xsl:variable name="denied" select="$scope//ns:observation[ns:interpretationCode/@code = '12.24.8.2'][ancestor-or-self::*[fr:denied(.)]][fr:battery(.) = fr:battery($pressure[1])]"/>
      <xsl:if test="$denied or $scope/ns:interpretationCode/@code = ('12.24', '12.25')">
        <!-- A copy of the systolic one with another code and value; one without a value has no stroke after it either. -->
        <xsl:for-each select="current()[ns:value]">
          <xsl:copy>
            <xsl:for-each select="ns:interpretationCode[1]"><xsl:copy><xsl:attribute name="code" select="'12.24.8.2'"/></xsl:copy></xsl:for-each>
            <xsl:for-each select="ns:value[1]"><xsl:copy><xsl:attribute name="value" select="if ($denied) then $fr:UNREADABLE else $fr:NONE"/></xsl:copy></xsl:for-each>
          </xsl:copy>
        </xsl:for-each>
      </xsl:if>
    </xsl:if>
  </xsl:template>
  <!-- The page writes the number alone, and nothing for one that is unknown. -->
  <xsl:template match="ns:observation[ns:interpretationCode/@code = $fr:pressures]/ns:value[not(normalize-space(@value))]" mode="fr:page">
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <xsl:attribute name="value" select="fr:untagged(fr:value(.))"/>
      <xsl:apply-templates mode="#current"/>
    </xsl:copy>
  </xsl:template>

  <xsl:function name="fr:plain" as="xs:string">
    <xsl:param name="text" as="xs:string?"/>
    <xsl:sequence select="lower-case(normalize-space(fr:untagged($text)))"/>
  </xsl:function>

  <!-- The code under which the page looks for a limb. The name decides: the documents have one code for both legs. -->
  <xsl:variable name="fr:limbs" as="map(xs:string, xs:string)"
      select="map{'parem käsi': '362728000', 'parem jalg': '362784000', 'vasak käsi': '362729008', 'vasak jalg': '362785004'}"/>

  <xsl:function name="fr:limb" as="xs:string?">
    <xsl:param name="site" as="element()?"/>
    <xsl:variable name="name" select="fr:plain($site/@displayName)"/>
    <xsl:sequence select="
        if ($name != '') then $fr:limbs($name)
        else if ($site/@code = '368455003') then $fr:limbs('parem käsi')
        else if ($site/@code = '368456002') then $fr:limbs('vasak käsi')
        else $site/@code[. = $fr:limbs?*]/string()"/>
  </xsl:function>

  <xsl:template match="ns:observation[ns:interpretationCode/@code = '13.1.9']/ns:targetSiteCode/@code" mode="fr:page">
    <!-- A limb that the page does not know has no row there and stands after the page. -->
    <xsl:attribute name="code" select="(fr:limb(..), 'other')[1]"/>
  </xsl:template>

  <!-- The page says "none" for four answers, whichever limbs they are about. -->
  <xsl:template match="ns:observation[ns:interpretationCode/@code = '13.1.9'][ns:value/@code = 'A']/ns:interpretationCode/@code" mode="fr:page">
    <xsl:variable name="all" select="ancestor::ns:entry[1]//ns:observation[ns:interpretationCode/@code = '13.1.9'][not(ancestor-or-self::*[fr:denied(.)])]"/>
    <xsl:attribute name="code" select="if (count($all) = 4 and count(distinct-values($all/ns:targetSiteCode[1]/fr:limb(.))) = 4 or $all/ns:value[not(@code = 'A')]) then '13.1.9' else 'other'"/>
  </xsl:template>

  <!--
    Blood in stool is 13.6.4 and blood in vomit 13.6.7, and the page has a row for each. The published document gives 13.6.4 to
    both, so the name decides. Under another name a finding has no row and stands after the page. Either of the two may be the
    wrong one, so both rows say that they differ: that of the name beside the value, and that of the code in any case.
  -->
  <xsl:variable name="fr:blood" as="map(xs:string, xs:string)" select="map{'13.6.4': 'Veriroe', '13.6.7': 'Veriokse'}"/>
  <xsl:variable name="fr:DIFFER" as="xs:string" select="'nimi ja kood erinevad, vt '"/>

  <!-- The name of the row that the code belongs to, when the document gives the finding another name. -->
  <xsl:function name="fr:other-row" as="xs:string?">
    <xsl:param name="o" as="element()"/>
    <xsl:variable name="code" select="$o/self::ns:observation/ns:interpretationCode[fr:plain(@displayName) != ''][1]"/>
    <xsl:sequence select="$fr:blood(string($code/@code))[lower-case(.) != fr:plain($code/@displayName)]"/>
  </xsl:function>

  <xsl:template match="ns:observation[exists(fr:other-row(.))]" mode="fr:page">
    <xsl:next-match/>
    <xsl:copy>
      <xsl:for-each select="ns:interpretationCode[1]"><xsl:copy><xsl:copy-of select="@code"/></xsl:copy></xsl:for-each>
      <xsl:for-each select="ns:value[1]"><xsl:copy><xsl:value-of select="'teise leiu ' || $fr:DIFFER || fr:untagged(../ns:interpretationCode[1]/@displayName)"/></xsl:copy></xsl:for-each>
    </xsl:copy>
  </xsl:template>
  <xsl:template match="ns:observation[exists(fr:other-row(.))]/ns:value" mode="fr:page">
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <xsl:attribute name="fr-sign" select="$fr:DIFFER || fr:other-row(..)"/>
      <xsl:apply-templates mode="#current"/>
    </xsl:copy>
  </xsl:template>
  <xsl:template match="ns:observation/ns:interpretationCode[@code = ('13.6.4', '13.6.7')][fr:plain(@displayName) != '']/@code" mode="fr:page">
    <xsl:attribute name="code" select="(map{'veriroe': '13.6.4', 'veriokse': '13.6.7'}(fr:plain(../@displayName)), 'other')[1]"/>
  </xsl:template>

  <!-- The witness of the arrest. The value B keeps the procedures in their usual place on the page. -->
  <xsl:function name="fr:is-witness" as="xs:boolean">
    <xsl:param name="o" as="element()"/>
    <xsl:sequence select="$o/ancestor::ns:section[1]/ns:code/@code = 'CPR' and $o/ns:interpretationCode/@code = 'C'
        and ($o/ns:value/@code[starts-with(., '12.1.')] or $o/ns:interpretationCode/fr:plain(@displayName) = 'kliinilise surma tekke tunnistamine')"/>
  </xsl:function>
  <xsl:template match="ns:observation[fr:is-witness(.)]/ns:interpretationCode/@code" mode="fr:page">
    <xsl:attribute name="code" select="'12.1'"/>
  </xsl:template>
  <xsl:template match="ns:observation[fr:is-witness(.)]/ns:value[@code]" mode="fr:page">
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <!-- One without a name keeps its own code to be shown. -->
      <xsl:if test="not(normalize-space(@displayName))"><xsl:attribute name="displayName" select="@code"/></xsl:if>
      <xsl:attribute name="code" select="'B'"/>
      <xsl:apply-templates mode="#current"/>
    </xsl:copy>
  </xsl:template>

  <!-- ===== The page ===== -->

  <xsl:template match="/ns:ClinicalDocument" priority="1">
    <xsl:variable name="tagged"><xsl:apply-templates select="/" mode="fr:tag"/></xsl:variable>
    <xsl:variable name="document"><xsl:apply-templates select="$tagged" mode="fr:page"/></xsl:variable>
    <xsl:variable name="page">
      <xsl:for-each select="$document/ns:ClinicalDocument">
        <xsl:call-template name="Kiirabikaart"><xsl:with-param name="day" select="fr:day(.)" tunnel="yes"/></xsl:call-template>
      </xsl:for-each>
    </xsl:variable>
    <xsl:variable name="rest" as="element()*">
      <xsl:call-template name="fr:rest">
        <xsl:with-param name="sections" select="$tagged//ns:structuredBody//ns:section"/>
        <xsl:with-param name="shown" select="fr:keys(string($page))" tunnel="yes"/>
      </xsl:call-template>
    </xsl:variable>
    <xsl:variable name="clean">
      <xsl:apply-templates select="$page" mode="fr:clean">
        <xsl:with-param name="rest" select="$rest" tunnel="yes"/>
        <xsl:with-param name="may-refuse" select="
            $tagged//ns:structuredBody//ns:section/fr:may-refuse(.) = true()
            and not($tagged//ns:structuredBody//ns:section[fr:rejects(.)]/ns:entry/ns:act/fr:refuses(.) = true())" tunnel="yes"/>
      </xsl:apply-templates>
    </xsl:variable>
    <xsl:apply-templates select="$clean" mode="fr:place"/>
  </xsl:template>

  <xsl:template match="body" mode="fr:clean">
    <xsl:param name="rest" as="element()*" tunnel="yes"/>
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <xsl:apply-templates mode="#current"/>
      <xsl:if test="$rest">
        <div>
          <h3>Dokumendi ülejäänud andmed</h3>
          <xsl:apply-templates select="$rest" mode="#current"/>
        </div>
      </xsl:if>
    </xsl:copy>
  </xsl:template>

  <!-- Two values that the page writes with nothing between them have a semicolon there, and brackets round nothing are left out. -->
  <xsl:template match="text()" mode="fr:clean">
    <xsl:if test="matches(., '^[\p{L}\p{N}\[' || $fr:UNREADABLE || ']') and preceding-sibling::node()[1][self::span][matches(string(.), '[\p{L}\p{N}' || $fr:end || ']$')]"><xsl:text> </xsl:text></xsl:if>
    <!-- After the page there are only the words of the document. -->
    <xsl:variable name="full" select="if (ancestor::body) then replace(., '(^|\d|' || $fr:end || ') \(\s*\)', '$1') else string(.)"/>
    <xsl:value-of select="fr:untagged(replace($full, $fr:end || '([\p{L}\p{N}\[' || $fr:UNREADABLE || '])', $fr:end || '; $1'))"/>
  </xsl:template>
  <xsl:template match="b[ends-with(string(preceding-sibling::node()[1]), $fr:end)][matches(., '^[\p{L}\p{N}]')]" mode="fr:clean">
    <xsl:text>; </xsl:text>
    <xsl:copy><xsl:apply-templates select="@*, node()" mode="#current"/></xsl:copy>
  </xsl:template>

  <!-- The page sets a name apart from its value by colour and width alone. -->
  <xsl:template match="span[tokenize(@class) = ('print_field', 'print_title', 'print_medTitle', 'print_pealkiri')]" mode="fr:clean">
    <xsl:text> </xsl:text>
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <b><xsl:apply-templates mode="#current"/></b>
    </xsl:copy>
    <xsl:text> </xsl:text>
  </xsl:template>

  <!-- ===== Values ===== -->

  <xsl:function name="fr:number" as="xs:string">
    <xsl:param name="q" as="element()"/>
    <xsl:sequence select="normalize-space($q/@value) || $q/@unit[not(normalize-space(.) = ('', '1'))] ! (' ' || normalize-space(.))"/>
  </xsl:function>

  <xsl:function name="fr:coded" as="xs:string">
    <xsl:param name="c" as="element()"/>
    <!-- Both keep their tags. -->
    <xsl:sequence select="(string-join(($c/@displayName, $c/ns:originalText/string())[normalize-space(.)], ': ')[. != ''], $c/@code/string(), '')[1]"/>
  </xsl:function>

  <!-- What a value says, whatever its type. -->
  <xsl:function name="fr:value" as="xs:string">
    <xsl:param name="v" as="element()"/>
    <xsl:variable name="type" select="string($v/@xsi:type)"/>
    <xsl:sequence select="
        if (normalize-space(fr:coded($v))) then fr:coded($v)
        else if ($type = 'BL' or $v/@value = ('true', 'false')) then
            (if ($v/@value = ('true', '1')) then 'Jah' else if ($v/@value = ('false', '0')) then 'Ei'
             else if (normalize-space($v/@value)) then $fr:UNREADABLE else $fr:NONE)
        else if (normalize-space($v/@value)) then (if ($type = 'TS') then fr:time($v/@value) else fr:number($v))
        else if ($v/ns:numerator/@value and $v/ns:denominator/@value) then fr:number($v/ns:numerator) || ' / ' || fr:number($v/ns:denominator)
        else if ($v/(ns:low, ns:high)/@value) then
            (if (contains($type, 'TS')) then string-join(($v/ns:low, $v/ns:high)/@value ! fr:time(.), ' - ')
             else if ($v/ns:low/@value and $v/ns:high/@value) then fr:number($v/ns:low) || ' - ' || fr:number($v/ns:high)
             else if ($v/ns:low/@value) then (if ($v/ns:low/@inclusive = 'false') then '>' else '>=') || fr:number($v/ns:low)
             else (if ($v/ns:high/@inclusive = 'false') then '&lt;' else '&lt;=') || fr:number($v/ns:high))
        else if ($v/* and not($v/text()[normalize-space(.)]) and normalize-space($v)) then string-join($v//text()[normalize-space(.)] ! normalize-space(.), ', ')
        else if (normalize-space($v)) then string($v)
        else if ($v/@nullFlavor or empty($v/*)) then $fr:NONE
        else $fr:UNREADABLE"/>
  </xsl:function>

  <!-- A date and time as far as the document has it, or the words for one that cannot be read. -->
  <xsl:function name="fr:moment" as="xs:string*">
    <xsl:param name="value" as="xs:string"/>
    <xsl:variable name="digits" select="replace(normalize-space($value), '^(\d{4,14})(\.\d+)?(Z|[+\-]\d{2}:?\d{0,2})?$', '$1')"/>
    <xsl:variable name="full" select="$digits || substring('00000101000000', string-length($digits) + 1)"/>
    <xsl:if test="matches($digits, '^\d{4}(\d\d){0,5}$')
        and replace($full, '^(....)(..)(..)(..)(..)(..)$', '$1-$2-$3T$4:$5:$6') castable as xs:dateTime">
      <xsl:sequence select="string-join((substring($digits, 7, 2), substring($digits, 5, 2), substring($digits, 1, 4))[. != ''], '.'),
          string-join((substring($digits, 9, 2), substring($digits, 11, 2), substring($digits, 13, 2))[. != ''], ':'), $full"/>
    </xsl:if>
  </xsl:function>

  <xsl:function name="fr:time" as="xs:string">
    <xsl:param name="value" as="xs:string?"/>
    <xsl:variable name="moment" select="fr:moment(string($value))"/>
    <xsl:sequence select="if (exists($moment)) then normalize-space($moment[1] || ' ' || $moment[2]) else $fr:UNREADABLE"/>
  </xsl:function>

  <xsl:function name="fr:tag-of" as="xs:string?">
    <xsl:param name="e" as="element()?"/>
    <xsl:sequence select="$e/@fr-id ! fr:tag(. || 'v')"/>
  </xsl:function>

  <xsl:template name="Kuupäev">
    <xsl:param name="kuupäev"/>
    <xsl:param name="prefix"/>
    <xsl:param name="suffix"/>
    <xsl:for-each select="$kuupäev[1][normalize-space(.)]">
      <xsl:copy-of select="$prefix"/>
      <xsl:value-of select="fr:time(.) || fr:tag-of(..)"/>
      <xsl:copy-of select="$suffix"/>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="Päev">
    <xsl:param name="kuupäev"/>
    <xsl:for-each select="$kuupäev[1][normalize-space(.)]">
      <xsl:value-of select="(fr:moment(.)[1], $fr:UNREADABLE)[1]"/>
    </xsl:for-each>
  </xsl:template>

  <!-- The day that the page writes over its times, if it can be read: of the first of these three that the document has. -->
  <xsl:function name="fr:day" as="xs:string?">
    <xsl:param name="document" as="element()"/>
    <xsl:variable name="call" select="($document//ns:encompassingEncounter[ns:code/@code = '112']/ns:effectiveTime/@value)[1]"/>
    <xsl:variable name="task" select="($document//ns:section[ns:code/@code = 'EMCALL_ENTER']//ns:act[ns:code/@code = 'EMCALL']/ns:effectiveTime/@value)[1]"/>
    <xsl:variable name="duty" select="sort($document//ns:section[ns:code/@code = 'EMDUTY_ENTER']/ns:entry/ns:organizer//ns:act/ns:effectiveTime/string(@value))[1]"/>
    <xsl:sequence select="fr:moment(string(($call, $task, $duty)[1]))[1]"/>
  </xsl:function>

  <!-- A time of another day than that has its date. -->
  <xsl:template name="Aeg">
    <xsl:param name="kuupäev"/>
    <xsl:param name="prefix"/>
    <xsl:param name="suffix"/>
    <xsl:param name="day" as="xs:string?" tunnel="yes"/>
    <xsl:for-each select="$kuupäev[1][normalize-space(.)]">
      <xsl:variable name="moment" select="fr:moment(.)"/>
      <xsl:variable name="time" select="substring($moment[2], 1, 5)"/>
      <xsl:copy-of select="$prefix"/>
      <xsl:value-of select="(if (empty($moment)) then $fr:UNREADABLE else string-join(($moment[1][not(. = $day) or $time = ''], $time[. != '']), ' ')) || fr:tag-of(..)"/>
      <!-- What there is to say of a shock, a pacing or a state stands beside its first time. -->
      <xsl:if test="not(../self::ns:high and ../../ns:low/@value[normalize-space(.)])">
        <xsl:value-of select="ancestor::ns:effectiveTime[1]/@fr-note ! (' (' || . || ')')"/>
      </xsl:if>
      <xsl:copy-of select="$suffix"/>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="Väärtus2">
    <xsl:param name="väärtus"/>
    <xsl:param name="withName"/>
    <xsl:for-each select="$väärtus[1]">
      <xsl:choose>
        <xsl:when test="self::attribute(value)">
          <!-- A blood pressure: the page writes no unit, so another one than its own is said. -->
          <xsl:value-of select=". || ../@unit[not(normalize-space(.) = ('', '1', 'mmHg', 'mm[Hg]', 'mm/Hg'))] ! (' ' || .) || fr:tag-of(..)"/>
        </xsl:when>
        <xsl:when test="not(self::element())"><xsl:value-of select="."/></xsl:when>
        <xsl:when test="self::ns:value">
          <xsl:value-of select="fr:value(.) || @fr-sign ! (' (' || . || ')') || fr:tag-of(.)"/>
        </xsl:when>
        <xsl:when test="self::ns:doseQuantity">
          <xsl:value-of select="fr:value(.) || fr:tag-of(.)"/>
        </xsl:when>
        <xsl:when test="self::ns:code or self::ns:targetSiteCode or self::ns:functionCode or self::ns:methodCode">
          <xsl:value-of select="if (normalize-space(ns:originalText[1])) then ns:originalText[1] else @displayName"/>
        </xsl:when>
        <xsl:when test="self::ns:approachSiteCode or self::ns:administrativeGenderCode"><xsl:value-of select="@displayName"/></xsl:when>
        <xsl:when test="self::ns:birthTime">
          <xsl:call-template name="Kuupäev"><xsl:with-param name="kuupäev" select="@value"/></xsl:call-template>
        </xsl:when>
        <xsl:when test="self::ns:name"><xsl:value-of select="fr:person(.)"/></xsl:when>
        <xsl:when test="self::ns:telecom"><xsl:value-of select="@value || fr:tag-of(.)"/></xsl:when>
        <xsl:when test="self::ns:id"><xsl:value-of select="@extension"/></xsl:when>
        <xsl:when test="self::ns:effectiveTime">
          <xsl:for-each select="(ns:low, ns:high, self::*[not(ns:low or ns:high)])">
            <xsl:if test="position() gt 1">
              <xsl:value-of select="if ($withName) then '; ' else ' - '"/>
            </xsl:if>
            <xsl:if test="$withName">
              <xsl:value-of select="if (self::ns:low) then 'Alguse aeg: ' else if (self::ns:high) then 'Lõpu aeg: ' else 'Aeg: '"/>
            </xsl:if>
            <xsl:call-template name="Kuupäev"><xsl:with-param name="kuupäev" select="@value"/></xsl:call-template>
          </xsl:for-each>
        </xsl:when>
        <xsl:when test="self::ns:addr">
          <xsl:call-template name="Aadress"><xsl:with-param name="addr" select="."/></xsl:call-template>
          <xsl:value-of select="fr:tag-of(.)"/>
        </xsl:when>
        <xsl:otherwise><xsl:value-of select="."/></xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>

  <xsl:function name="fr:person" as="xs:string">
    <xsl:param name="name" as="element()"/>
    <xsl:sequence select="if ($name/*[normalize-space(.)]) then string-join($name ! (ns:prefix, ns:given, ns:family, ns:suffix)[normalize-space(.)], ' ') else string($name)"/>
  </xsl:function>

  <!-- Each author with their institution. The page writes all institutions and then all names, with nothing between two. -->
  <xsl:template name="Koostaja">
    <xsl:for-each select="ns:author/ns:assignedAuthor">
      <xsl:if test="position() gt 1"><xsl:text>; </xsl:text></xsl:if>
      <xsl:for-each select="ns:representedOrganization">
        <xsl:value-of select="ns:name" separator=", "/>
        <xsl:text>, tel </xsl:text>
        <xsl:value-of select="ns:telecom/@value[starts-with(., 'tel:')] ! substring-after(., 'tel:')" separator=", "/>
      </xsl:for-each>
      <xsl:text>, </xsl:text>
      <xsl:value-of select="ns:assignedPerson/ns:name ! fr:person(.)" separator=", "/>
      <xsl:text> (</xsl:text><xsl:value-of select="ns:id/@extension" separator=", "/><xsl:text>)</xsl:text>
    </xsl:for-each>
  </xsl:template>

  <!-- ===== The measurements ===== -->

  <xsl:template name="NeuroloogilineLeid"><xsl:call-template name="fr:group"><xsl:with-param name="code" select="'13.1'"/></xsl:call-template></xsl:template>
  <xsl:template name="Hingamine"><xsl:call-template name="fr:group"><xsl:with-param name="code" select="'13.2'"/></xsl:call-template></xsl:template>
  <xsl:template name="Hemodünaamika"><xsl:call-template name="fr:group"><xsl:with-param name="code" select="'13.3'"/></xsl:call-template></xsl:template>
  <xsl:template name="TeisedElutähtsadNäitajad"><xsl:call-template name="fr:group"><xsl:with-param name="code" select="'13.4'"/></xsl:call-template></xsl:template>
  <xsl:template name="Nahk"><xsl:call-template name="fr:group"><xsl:with-param name="code" select="'13.5'"/></xsl:call-template></xsl:template>
  <xsl:template name="KõhuPalpatsioon"><xsl:call-template name="fr:group"><xsl:with-param name="code" select="'13.6'"/></xsl:call-template></xsl:template>
  <xsl:template name="MuuObjektiivneLeid"><xsl:call-template name="fr:group"><xsl:with-param name="code" select="'13.7'"/></xsl:call-template></xsl:template>

  <!-- The published table of a group, for the measurements in its first column. -->
  <xsl:template name="fr:draw">
    <xsl:param name="code" as="xs:string"/>
    <xsl:param name="of" as="element()*"/>
    <xsl:choose>
      <xsl:when test="$code = '13.1'"><xsl:call-template name="NeuroloogilineLeid2"><xsl:with-param name="patobj1" select="$of"/><xsl:with-param name="patobj2" select="()"/></xsl:call-template></xsl:when>
      <xsl:when test="$code = '13.2'"><xsl:call-template name="Hingamine2"><xsl:with-param name="patobj1" select="$of"/><xsl:with-param name="patobj2" select="()"/></xsl:call-template></xsl:when>
      <xsl:when test="$code = '13.3'"><xsl:call-template name="Hemodünaamika2"><xsl:with-param name="patobj1" select="$of"/><xsl:with-param name="patobj2" select="()"/></xsl:call-template></xsl:when>
      <xsl:when test="$code = '13.4'"><xsl:call-template name="TeisedElutähtsadNäitajad2"><xsl:with-param name="patobj1" select="$of"/><xsl:with-param name="patobj2" select="()"/></xsl:call-template></xsl:when>
      <xsl:when test="$code = '13.5'"><xsl:call-template name="Nahk2"><xsl:with-param name="patobj1" select="$of"/><xsl:with-param name="patobj2" select="()"/></xsl:call-template></xsl:when>
      <xsl:when test="$code = '13.6'"><xsl:call-template name="KõhuPalpatsioon2"><xsl:with-param name="patobj1" select="$of"/><xsl:with-param name="patobj2" select="()"/></xsl:call-template></xsl:when>
      <xsl:otherwise><xsl:call-template name="MuuObjektiivneLeid2"><xsl:with-param name="patobj1" select="$of"/><xsl:with-param name="patobj2" select="()"/></xsl:call-template></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template name="fr:group">
    <xsl:param name="code" as="xs:string"/>
    <!-- By time; at the same time, and without one, in the order of the document. -->
    <xsl:variable name="measurements" as="element()*">
      <xsl:perform-sort select="//ns:section[ns:code/@code = 'PATOBJ']/ns:entry/ns:observation[ns:interpretationCode/@code = $code]">
        <xsl:sort select="empty(fr:moment(string((ns:effectiveTime/(@value, ns:low/@value))[1])))"/>
        <xsl:sort select="string(fr:moment(string((ns:effectiveTime/(@value, ns:low/@value))[1]))[3])"/>
      </xsl:perform-sort>
    </xsl:variable>
    <xsl:variable name="frame"><xsl:call-template name="fr:draw"><xsl:with-param name="code" select="$code"/><xsl:with-param name="of" select="$measurements"/></xsl:call-template></xsl:variable>
    <xsl:choose>
      <xsl:when test="count($measurements) le 1"><xsl:copy-of select="$frame"/></xsl:when>
      <xsl:otherwise>
        <xsl:variable name="columns" as="document-node()*">
          <xsl:for-each select="$measurements">
            <xsl:document><xsl:call-template name="fr:draw"><xsl:with-param name="code" select="$code"/><xsl:with-param name="of" select="."/></xsl:call-template></xsl:document>
          </xsl:for-each>
        </xsl:variable>
        <xsl:apply-templates select="$frame" mode="fr:join">
          <xsl:with-param name="columns" select="$columns" tunnel="yes"/>
          <xsl:with-param name="measurements" select="$measurements" tunnel="yes"/>
        </xsl:apply-templates>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:function name="fr:is-cell" as="xs:boolean">
    <xsl:param name="td" as="element()"/>
    <xsl:sequence select="contains-token($td/@class, 'print-column-1')"/>
  </xsl:function>

  <!-- A row by its name, and by that of the part of the table it stands in. -->
  <xsl:function name="fr:row" as="xs:string">
    <xsl:param name="tr" as="element()"/>
    <xsl:sequence select="string-join(($tr/ancestor::td[1]//p, $tr/td[1]) ! normalize-space(.), '|')"/>
  </xsl:function>

  <xsl:template match="tr[td[fr:is-cell(.)]]" mode="fr:join">
    <xsl:param name="columns" as="document-node()*" tunnel="yes"/>
    <xsl:param name="measurements" as="element()*" tunnel="yes"/>
    <xsl:variable name="row" select="fr:row(.)"/>
    <xsl:variable name="limb" select="$fr:limbs(normalize-space(td[1]))"/>
    <xsl:copy>
      <xsl:copy-of select="@*, td[1]"/>
      <xsl:for-each select="$columns">
        <xsl:variable name="place" select="position()"/>
        <xsl:variable name="cell" select=".//tr[td[fr:is-cell(.)]][fr:row(.) = $row]/td[fr:is-cell(.)]"/>
        <td class="{if ($place = 1) then 'print-column-1 print_width100px' else 'print-column-2'}">
          <xsl:copy-of select="$cell/node()"/>
          <!-- The page has no row for a limb without paralysis; beside another measurement of the same limb it has. -->
          <xsl:if test="empty($cell) and exists($limb)">
            <xsl:call-template name="Väärtus">
              <xsl:with-param name="väärtus" select="$measurements[$place]//ns:observation[ns:interpretationCode/@code = '13.1.9'][ns:targetSiteCode/@code = $limb]/ns:value"/>
            </xsl:call-template>
          </xsl:if>
        </td>
      </xsl:for-each>
    </xsl:copy>
  </xsl:template>

  <!-- The heading of the paralysis. Its row "none" depends on the number of answers, so it comes from the single measurements. -->
  <xsl:template match="tr[td[contains-token(@class, 'print_motoorne')]]" mode="fr:join">
    <xsl:param name="columns" as="document-node()*" tunnel="yes"/>
    <xsl:copy>
      <xsl:copy-of select="@*, td[1]"/>
      <xsl:for-each select="$columns"><td/></xsl:for-each>
    </xsl:copy>
    <xsl:variable name="none" select="$columns//tr[td[fr:is-cell(.)]][normalize-space(td[1]) = 'Motoorne defitsiit']"/>
    <xsl:if test="$none and not(../tr[td[fr:is-cell(.)]][normalize-space(td[1]) = 'Motoorne defitsiit'])">
      <xsl:apply-templates select="$none[1]" mode="#current"/>
    </xsl:if>
  </xsl:template>

  <xsl:template match="td/@colspan" mode="fr:join">
    <xsl:param name="columns" as="document-node()*" tunnel="yes"/>
    <xsl:attribute name="colspan" select="count($columns) + 1"/>
  </xsl:template>

  <!-- ===== The handover ===== -->

  <!-- The acts of this handover. One visit may record others too: those to a hospital or the police are not it. -->
  <xsl:function name="fr:handover" as="element()*">
    <xsl:param name="result" as="element()"/>
    <xsl:param name="kind" as="xs:string"/>
    <xsl:variable name="acts" select="$result/ns:entryRelationship/ns:act"/>
    <xsl:sequence select="if ($acts/ns:code/@code = $kind) then $acts[ns:code/@code = $kind]
        else $acts[not(ns:code/@code = ('HANDOVERHOSP', 'HANDOVERHOSP_ENTER', 'HANDOVERPOL', 'HANDOVERAMB', 'C3'))]"/>
  </xsl:function>

  <xsl:template name="fr:handover-date">
    <xsl:param name="act" as="element()?"/>
    <xsl:variable name="date" select="($act/ns:effectiveTime/(@value, ns:low/@value)[normalize-space(.)])[1]"/>
    <xsl:call-template name="Kuupäev"><xsl:with-param name="kuupäev" select="$date"/></xsl:call-template>
    <xsl:if test="empty($date) or $act/@nullFlavor"><xsl:value-of select="' '[exists($date)] || $fr:NONE"/></xsl:if>
  </xsl:template>

  <xsl:template name="fr:advice">
    <xsl:for-each select=".//ns:observation[ns:interpretationCode/@code = '21.1']/ns:value">
      <xsl:text>; Soovitused: </xsl:text><xsl:value-of select="fr:value(.)"/>
    </xsl:for-each>
  </xsl:template>

  <!-- Each act with its own date and those whom it was to. -->
  <xsl:template name="fr:handovers">
    <xsl:param name="kind" as="xs:string"/>
    <xsl:variable name="result" select="."/>
    <xsl:variable name="acts" select="fr:handover(., $kind)"/>
    <xsl:for-each select="if ($acts) then $acts else $result">
      <xsl:if test="position() gt 1"><xsl:text>; </xsl:text></xsl:if>
      <b>
        <xsl:call-template name="fr:handover-date"><xsl:with-param name="act" select="self::ns:act"/></xsl:call-template>
        <xsl:text> </xsl:text><xsl:value-of select="$result/ns:value[1]/@displayName"/><xsl:text>: </xsl:text>
      </b>
      <xsl:value-of select="self::ns:act/(if ($kind = 'C3') then ns:code/ns:originalText else .//ns:performer/ns:assignedEntity/ns:id/@extension)" separator=", "/>
    </xsl:for-each>
    <xsl:call-template name="fr:advice"/>
  </xsl:template>

  <xsl:template name="VisiidiTulemusAntiÜleBrigaadile"><xsl:call-template name="fr:handovers"><xsl:with-param name="kind" select="'HANDOVERAMB'"/></xsl:call-template></xsl:template>
  <xsl:template name="VisiidiTulemusAntiÜleIsikule"><xsl:call-template name="fr:handovers"><xsl:with-param name="kind" select="'C3'"/></xsl:call-template></xsl:template>

  <!-- ===== What the page leaves out ===== -->

  <!-- What an element is called in the list. One that is not here stands without a label. -->
  <xsl:variable name="fr:labels" as="map(xs:string, xs:string)" select="map{
      'effectiveTime': 'Aeg', 'methodCode': 'Meetod', 'targetSiteCode': 'Koht', 'approachSiteCode': 'Juurdepääs', 'routeCode': 'Manustamistee',
      'administrationUnitCode': 'Ravimvorm', 'doseQuantity': 'Annus', 'rateQuantity': 'Manustamise kiirus', 'repeatNumber': 'Kordade arv',
      'quantity': 'Kogus', 'reasonCode': 'Põhjus', 'priorityCode': 'Prioriteet', 'id': 'Nr', 'lotNumberText': 'Partii', 'telecom': 'Kontakt',
      'addr': 'Aadress', 'birthTime': 'Sünniaeg'}"/>

  <!-- What an element says itself and in its parts, without the statements within: text and the keys of its tags. -->
  <xsl:function name="fr:facts" as="map(*)*">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="id" select="string($e/@fr-id)"/>
    <xsl:variable name="name" select="local-name($e)"/>
    <xsl:variable name="says" as="map(*)*">
      <xsl:choose>
        <xsl:when test="fr:is-statement($e) or $name = ('statusCode', 'realmCode', 'templateId', 'typeId', 'languageCode')"/>
        <xsl:when test="fr:denied($e)"><xsl:sequence select="map{'text': $fr:UNREADABLE, 'keys': ()}"/></xsl:when>
        <xsl:when test="$name = 'name' and $e/*">
          <xsl:sequence select="map{'text': fr:person($e), 'keys': $e/*[normalize-space(.)] ! (@fr-id || 't')}"/>
        </xsl:when>
        <xsl:when test="$name = 'addr'">
          <!-- Of an address with a line of its own the page shows that line alone. -->
          <xsl:sequence select="map{'text': string-join(($e/*, $e[not(*)])[normalize-space(.)] ! normalize-space(.), ', '), 'keys': if ($e/ns:streetAddressLine and count($e/*[normalize-space(.)]) gt 1) then () else $id || 'v'}"/>
        </xsl:when>
        <!-- A code may have a number beside its name, as that of the people in need has. No tag says that the page shows it. -->
        <xsl:when test="normalize-space(fr:coded($e)) and normalize-space($e/@value)">
          <xsl:sequence select="map{'text': fr:coded($e) || ': ' || $e/@value, 'keys': ()}"/>
        </xsl:when>
        <xsl:when test="normalize-space($e/@displayName) or normalize-space($e/ns:originalText[1])">
          <xsl:sequence select="map{'text': fr:coded($e), 'keys': ($e/@displayName[normalize-space(.)] ! ($id || 'n'), $e/ns:originalText[normalize-space(.)] ! (@fr-id || 't'))}"/>
        </xsl:when>
        <xsl:when test="$name = 'id'">
          <xsl:if test="normalize-space($e/@extension)"><xsl:sequence select="map{'text': string($e/@extension), 'keys': $id || 'x'}"/></xsl:if>
        </xsl:when>
        <xsl:when test="fr:is-text($e)">
          <xsl:if test="normalize-space($e)"><xsl:sequence select="map{'text': normalize-space($e), 'keys': $id || 't'}"/></xsl:if>
        </xsl:when>
        <xsl:when test="$name = ('effectiveTime', 'time', 'birthTime')">
          <xsl:variable name="moments" select="$e/(self::*, ns:low, ns:high)[normalize-space(@value)]"/>
          <xsl:if test="$moments"><xsl:sequence select="map{'text': string-join($moments/@value ! fr:time(.), ' - '), 'keys': $moments ! (@fr-id || 'v')}"/></xsl:if>
        </xsl:when>
        <xsl:when test="$name = 'telecom'">
          <xsl:if test="normalize-space($e/@value)"><xsl:sequence select="map{'text': string($e/@value), 'keys': $id || 'v'}"/></xsl:if>
        </xsl:when>
        <xsl:when test="$name = 'value' or $name = 'doseQuantity' and $e/@nullFlavor or $e/@value or $e/(ns:low, ns:high, ns:numerator)/@value">
          <xsl:if test="fr:value($e) != ''"><xsl:sequence select="map{'text': fr:value($e), 'keys': $id || 'v'}"/></xsl:if>
        </xsl:when>
        <xsl:when test="$name = map:keys($fr:labels) and normalize-space($e/@code)">
          <xsl:sequence select="map{'text': string($e/@code), 'keys': ()}"/>
        </xsl:when>
      </xsl:choose>
    </xsl:variable>
    <xsl:sequence select="$says ! map:put(., 'label', $fr:labels($name))"/>
    <!-- The parts, unless they are said already. -->
    <xsl:if test="not(fr:is-text($e) or $name = ('name', 'addr', 'effectiveTime') or $e/(ns:low, ns:high, ns:numerator)/@value
        or $name = 'value' and not(normalize-space(fr:coded($e)))) and not(fr:denied($e) and not(fr:is-statement($e)))">
      <xsl:sequence select="$e/*[not(fr:is-statement(.) or self::ns:originalText)]
          [not(fr:is-statement($e) and (self::ns:code or self::ns:interpretationCode))] ! fr:facts(.)"/>
      <xsl:sequence select="$e[fr:is-statement(.)]/(ns:code, ns:interpretationCode)/ns:qualifier ! fr:facts(.)"/>
    </xsl:if>
  </xsl:function>

  <!-- Values that the page writes without a tag, because it counts them or writes them itself. -->
  <xsl:function name="fr:written" as="xs:boolean">
    <xsl:param name="s" as="element()"/>
    <xsl:param name="shown" as="map(*)"/>
    <xsl:variable name="procedure" select="$s/ancestor::ns:procedure[ancestor::ns:section[1]/ns:code/@code = 'AMBULANCEPROC'][last()][$shown(ns:code[1]/@fr-id || 'n')]"/>
    <xsl:variable name="kind" select="$s/ns:interpretationCode/@code"/>
    <!-- Of several counts the page has the sum, which does not say how many shocks there were of each energy. -->
    <xsl:sequence select="($kind = '16.45' and count($procedure//ns:observation[ns:interpretationCode/@code = '16.45']/ns:value) = 1 and matches(fr:count($procedure), '^\d'))
        or ($kind = '12.18.2.1' and $procedure/ns:code/@code = '16.17')
        or ($s/ns:code/@code = 'AGE' and $s/parent::ns:entry/parent::ns:section/ns:code/@code = 'PATOBS' and count($s/ns:value) = 1 and $s/ns:value/@unit = ('y', 'mo', 'd'))"/>
  </xsl:function>

  <!-- Whether the four answers "none" about the limbs stand on the page as one. -->
  <xsl:function name="fr:no-paralysis" as="xs:boolean">
    <xsl:param name="s" as="element()"/>
    <xsl:variable name="all" select="$s[ns:interpretationCode/@code = '13.1.9']/ancestor::ns:entry[1]//ns:observation[ns:interpretationCode/@code = '13.1.9']"/>
    <xsl:sequence select="count($all) = 4 and count(distinct-values($all/ns:targetSiteCode[1]/fr:limb(.))) = 4 and not($all[fr:denied(.) or not(ns:value/@code = 'A') or count(ns:value) != 1 or ns:value/ns:originalText])
        and $s/ancestor::ns:section[1]/ns:code/@code = 'PATOBJ'"/>
  </xsl:function>

  <!-- The site of a value on the page is the name of its row there. -->
  <xsl:function name="fr:site-is-a-row" as="xs:boolean">
    <xsl:param name="s" as="element()"/>
    <xsl:sequence select="$s/ns:interpretationCode/@code = '13.1.9' and exists(fr:limb($s/ns:targetSiteCode[1]))
        or $s/ns:interpretationCode/@code = '13.1.6.3' and $s/ns:targetSiteCode/@code = ('368575009', '368597006')
        or $s/ns:interpretationCode/@code = '13.1.7' and $s/ns:targetSiteCode/@code = ('362626009', '362627000')
        or $s/ns:interpretationCode/@code = '13.2.7' and $s/ns:targetSiteCode/@code = ('361967000', '361982005')"/>
  </xsl:function>

  <!-- What an observation asks, and of which limb. Its code is often only the kind of the observation; the name is beside it then. -->
  <xsl:function name="fr:asked" as="xs:string?">
    <xsl:param name="s" as="element()"/>
    <xsl:variable name="code" select="$s/self::ns:observation/ns:code[1]/@displayName/normalize-space(fr:untagged(.))[not(lower-case(.) = ('', 'hinnang', 'ajaline hinnang', 'ajaline hinnanguplokk', 'diagnoos', 'otsus'))]"/>
    <xsl:variable name="name" select="($code, $s/self::ns:observation/ns:interpretationCode/@displayName/normalize-space(fr:untagged(.))[. != ''])[1]"/>
    <xsl:sequence select="$name ! string-join((., $s/ns:targetSiteCode/@displayName/normalize-space(fr:untagged(.))[. != '']), ', ')"/>
  </xsl:function>

  <xsl:template name="fr:rest">
    <xsl:param name="sections" as="element()*"/>
    <xsl:for-each select="$sections">
      <xsl:variable name="items" as="element()*">
        <xsl:for-each select="ns:entry"><xsl:call-template name="fr:items"/></xsl:for-each>
      </xsl:variable>
      <xsl:variable name="text" select="ns:text[normalize-space(.) or .//ns:renderMultiMedia]"/>
      <xsl:if test="$items or $text or fr:no-refusal(.)">
        <!-- The title of a refusal says that the patient refuses, so without a valid one it is not the heading; nor is it that of
             a section of another code or none, whose entries may be other things too, denied or unknown. -->
        <h4><xsl:value-of select="($fr:REFUSAL[fr:no-refusal(current()) or current()[ns:entry][every $entry in ns:entry satisfies $entry//* intersect fr:strays(current())]
            or fr:titled(current())], ns:title/normalize-space(.), ns:code/@displayName/string(), ns:code/@code/string())[normalize-space(.)][1]"/></h4>
        <xsl:if test="$items"><ul><xsl:copy-of select="$items"/></ul></xsl:if>
        <xsl:if test="not($items) and fr:no-refusal(.)"><p><xsl:value-of select="$fr:NONE"/></p></xsl:if>
        <xsl:if test="$text">
          <p><b><xsl:value-of select="$fr:TEXT"/></b>:</p>
          <!-- The text of a section over others tells what theirs do. -->
          <xsl:if test=".//ns:entry//*[fr:denied(.) or @forge:verdict = 'unknown']"><p><xsl:value-of select="if (.//ns:entry//*[fr:refused(.)]) then $fr:DENIED-HERE else (), $fr:AS-WRITTEN"/></p></xsl:if>
          <xsl:for-each select="$text"><div><xsl:apply-templates mode="fr:text"/></div></xsl:for-each>
        </xsl:if>
      </xsl:if>
    </xsl:for-each>
  </xsl:template>

  <!--
    The text of a section stands after what its entries say, always and whole: no comparison tells whether it says more than they
    do. So the page can say the same twice.
  -->
  <xsl:variable name="fr:TEXT" as="xs:string" select="'Tekst'"/>
  <xsl:variable name="fr:DENIED-HERE" as="xs:string" select="fs:word('Selles jaotises on eitatud või tühistatud kanne.', /)"/>
  <xsl:variable name="fr:AS-WRITTEN" as="xs:string" select="fs:word('Tekst on esitatud nii, nagu see on dokumendis.', /)"/>

  <!-- The line breaks of the document part its lines, and are all that parts them in many documents. -->
  <xsl:template match="text()" mode="fr:text">
    <xsl:variable name="lines" select="tokenize(fr:untagged(.), '\n')[normalize-space(.)]"/>
    <xsl:if test="matches(., '^\s')"><xsl:text> </xsl:text></xsl:if>
    <xsl:for-each select="$lines">
      <xsl:if test="position() gt 1"><br/></xsl:if>
      <xsl:value-of select="normalize-space(.)"/>
    </xsl:for-each>
    <xsl:if test="exists($lines) and matches(fr:untagged(.), '\s$')"><xsl:text> </xsl:text></xsl:if>
  </xsl:template>
  <xsl:template match="ns:content" mode="fr:text">
    <xsl:if test="preceding-sibling::node()[1][self::ns:content]"><xsl:text> </xsl:text></xsl:if>
    <xsl:apply-templates mode="#current"/>
  </xsl:template>
  <!-- What the document marks as deleted, and a picture that is not drawn, may not go without a sign. -->
  <xsl:template match="ns:content[lower-case(normalize-space(@revised)) = 'delete'] | ns:renderMultiMedia" mode="fr:text" priority="2">
    <xsl:text> </xsl:text><xsl:value-of select="$fr:UNREADABLE"/><xsl:text> </xsl:text>
  </xsl:template>
  <xsl:template match="ns:br" mode="fr:text"><br/></xsl:template>
  <xsl:template match="ns:sub" mode="fr:text"><sub><xsl:apply-templates mode="#current"/></sub></xsl:template>
  <xsl:template match="ns:sup" mode="fr:text"><sup><xsl:apply-templates mode="#current"/></sup></xsl:template>
  <xsl:template match="ns:paragraph" mode="fr:text"><p><xsl:apply-templates mode="#current"/></p></xsl:template>
  <xsl:template match="ns:footnote" mode="fr:text"><xsl:text> (</xsl:text><xsl:apply-templates mode="#current"/><xsl:text>)</xsl:text></xsl:template>
  <xsl:template match="ns:caption" mode="fr:text"><b><xsl:apply-templates mode="#current"/></b><xsl:text> </xsl:text></xsl:template>
  <xsl:template match="ns:list" mode="fr:text">
    <xsl:for-each select="ns:caption"><p><xsl:apply-templates select="." mode="#current"/></p></xsl:for-each>
    <xsl:choose>
      <xsl:when test="@listType = 'ordered'"><ol><xsl:apply-templates select="ns:item" mode="#current"/></ol></xsl:when>
      <xsl:otherwise><ul><xsl:apply-templates select="ns:item" mode="#current"/></ul></xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="ns:item" mode="fr:text"><li><xsl:apply-templates mode="#current"/></li></xsl:template>
  <xsl:template match="ns:table" mode="fr:text">
    <xsl:for-each select="ns:caption"><p><xsl:apply-templates select="." mode="#current"/></p></xsl:for-each>
    <table>
      <xsl:apply-templates select="ns:thead//ns:tr" mode="#current"/>
      <xsl:apply-templates select=".//ns:tr[not(ancestor::ns:thead or ancestor::ns:tfoot)], ns:tfoot//ns:tr" mode="#current"/>
    </table>
  </xsl:template>
  <xsl:template match="ns:tr" mode="fr:text"><tr><xsl:apply-templates select="ns:th | ns:td" mode="#current"/></tr></xsl:template>
  <xsl:template match="ns:th" mode="fr:text"><th><xsl:copy-of select="@colspan, @rowspan"/><xsl:apply-templates mode="#current"/></th></xsl:template>
  <xsl:template match="ns:td" mode="fr:text"><td><xsl:copy-of select="@colspan, @rowspan"/><xsl:apply-templates mode="#current"/></td></xsl:template>

  <!-- One item for each statement within the context that says something the page does not, with those within it below. -->
  <xsl:template name="fr:items">
    <xsl:param name="shown" as="map(*)" tunnel="yes"/>
    <xsl:variable name="here" select="."/>
    <xsl:for-each select=".//*[fr:is-statement(.)][ancestor::*[fr:is-statement(.) or self::ns:entry][1] is $here]">
      <xsl:variable name="s" select="."/>
      <xsl:variable name="names" select="(ns:interpretationCode, ns:code)[1]"/>
      <xsl:variable name="name" select="$names/fr:coded(.)"/>
      <xsl:choose>
        <xsl:when test="ancestor-or-self::*[. >> $here or . is $here][fr:denied(.)]">
          <!-- What an observation asks is no claim; the name of a procedure or a medicine is. -->
          <li><xsl:if test="fr:asked(.)"><b><xsl:value-of select="fr:asked(.)"/></b>: </xsl:if><xsl:value-of select="$fr:UNREADABLE"/></li>
        </xsl:when>
        <xsl:otherwise>
          <xsl:variable name="said-facts" select="fr:facts(.)"/>
          <!-- A question without an answer, whose name alone would read as a yes. -->
          <xsl:variable name="facts" select="$said-facts, map{'text': $fr:NONE, 'keys': ()}[$s/self::ns:observation[not(ns:value)][not(.//*[fr:is-statement(.)])][not(fr:unknown(.))]]
              [every $fact in $said-facts satisfies $fact?label = 'Aeg']"/>
          <xsl:variable name="lost" select="$facts[empty(?keys) or (some $key in ?keys satisfies not($shown($key)))]
              [not(fr:site-is-a-row($s) and ?label = 'Koht' and exists($s/ns:value) and $shown($s/ns:value[1]/@fr-id || 'v'))]
              [not((fr:written($s, $shown) or fr:no-paralysis($s)) and (?label = 'Koht' or ?keys = $s/ns:value/(@fr-id || 'v', @fr-id || 'n')))]"/>
          <xsl:variable name="failure" select="fr:failure(.)"/>
          <xsl:variable name="below" as="element()*"><xsl:call-template name="fr:items"/></xsl:variable>
          <!-- One that the document knows nothing of says so on the page beside its name; an act has no such place there. -->
          <xsl:variable name="named-there" as="xs:boolean" select="
              if (self::ns:procedure) then $shown($names/@fr-id || 'n') = true() or $shown($names/ns:originalText/@fr-id || 't') = true()
              else self::ns:substanceAdministration and exists(fr:medicine(.)[$shown(if (self::attribute()) then ../@fr-id || 'n' else @fr-id || 't')])"/>
          <!-- A name that nothing follows is itself what is lost. So is that of a procedure or a medicine, and the words beside one. -->
          <xsl:variable name="unnamed" select="exists($names[normalize-space(fr:coded(.))]) and not($shown($names/@fr-id || 'n'))
              and not($names/@code = ('12.14', '12.16') and $s/ancestor::ns:section[1]/ns:code/@code = 'CPR')
              and (self::ns:procedure or empty(($facts, .//*[fr:is-statement(.)])))
              or exists(($names, ns:code)/ns:originalText[normalize-space(.)][not($shown(@fr-id || 't'))])"/>
          <!-- Beside the name of an observation the page has no place for it, but for the way of transport and those with a time. -->
          <xsl:variable name="other" select="ns:statusCode/@code[not(lower-case(replace(., '[\s\p{Z}\p{Cf}]', '')) = ('', 'active', 'completed', 'new', 'normal', 'aborted'))]/string()"/>
          <xsl:if test="exists(($lost, $below, $other)) or $unnamed or ($failure and (not($shown($names/@fr-id || 'n')) or self::ns:observation[not(fr:kind(.) or ancestor::ns:section[1]/ns:code/@code = 'TRANSP')])) or fr:unknown(.) and not($named-there)">
            <li>
              <xsl:if test="normalize-space($name)"><b><xsl:value-of select="$name || fr:planned($s) ! (' (' || . || ')')"/></b></xsl:if>
              <!-- Over what is listed below it a name has its value, also one that the page shows. -->
              <xsl:variable name="medicine" select="self::ns:substanceAdministration/fr:medicine(.)/normalize-space(fr:untagged(.))"/>
              <xsl:variable name="said" as="xs:string*" select="($medicine[not(some $text in $lost?text satisfies contains(fr:untagged($text), .))], (if ($below and empty($lost)) then $facts else $lost) ! (?label ! (. || ': ') || ?text), $failure[contains(., $fr:STOPPED)] ! $fr:STOPPED, $fr:NONE[fr:unknown($s)], $other ! ('Olek: ' || .), $lost[1] ! fr:other-row($s) ! ($fr:DIFFER || .))"/>
              <xsl:if test="exists($said)"><xsl:value-of select="(if (normalize-space($name)) then ': ' else '') || string-join($said, '; ')"/></xsl:if>
              <xsl:if test="$below"><ul><xsl:copy-of select="$below"/></ul></xsl:if>
            </li>
          </xsl:if>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>

</xsl:stylesheet>
