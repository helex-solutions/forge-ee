<?xml version="1.0" encoding="UTF-8"?>
<!--
  The strict renderer's page for the state of health description for a health professional (tsk_t.xsl, document code 95):
  8.1, 8.2 and 9.0, which are one file (sha256 5562f401…); the 8.0 entry adds controls-tsk-t-8.0.xsl beside it.

  The published stylesheet writes hidden templates with {placeholders}; its script reads a copy of the document and fills
  in everything, the name of the patient included. This module replaces the template TSK and draws the same page from
  the document itself: the same sections in the same order, under the same headings. The laboratory table is that of
  labs-tsk.xsl, with its corrections and refusals.

  As the page: a diagnosis without a priority of the call shows "-", a doctor's contacts are the telephones alone.

  Otherwise than the page:
  - Everything is shown at once: the page opens four sections and hides the rest until a click.
  - A name that stands for several rows stands in one cell that spans them, in place of a table within a cell.
  - The links lead to placeholder addresses and carry the personal code of the patient. Their text stays.
  - An abnormal finding, which the page marks with a red border, has the text " (!)" after its name.
  - Lymphovascular invasion stands only where the document records it, and its absence is said in words. The page says
    that it is present under every main or accompanying diagnosis whose tumour data do not deny it, also under one that
    has no tumour data. Tumour data stand under the diagnosis they belong to.
  - Each TNM value has its own prefix; the page writes the first one before all.
  - A health risk without an answer reads [ei ole märgitud]; the page says "Ei" (no).
  - The length of a treatment and of a dosing period have the unit of the document; the page always says days.
  - All hospitals that took over a patient from an ambulance stand there, the latest first. Of several the page leaves
    out the latest.
  - What the page leaves out without a word is shown: the whole text of an epicrisis and of a study, a second finding,
    measurement, result, dose or state, one of an unknown kind, a diagnosis without a kind, the clinical stage, the site
    of a finding in words, a completed vaccination, a warning without a text, a section without a place on the page.
  - A date without a day or a month is shown as far as it goes. The page says "NaN.NaN.NaN".
  - The main diagnosis of an epicrisis is the one the document calls so, or [ei ole märgitud]; the page takes the first.
  - What the document denies (negationInd) or has cancelled has [ei saa töödelda] in place of its name and its results; the
    page shows it like all else. Findings and moments of a dose, which the page answers with yes or no, keep the answer.
    A booking or a referral that was broken off, held or suspended has the mark too; a medicine that was stopped stays.
  - A vaccination that was denied, cancelled, only planned, broken off, held or not begun has the mark for the whole of it,
    beside its date, with the reason that the document gives. The page shows it as given, with batch and dose. One with the
    status "active" stays: most published samples call a given one so. Proposed 2026-12-23, like the word "suspended" above;
    the product owner still confirms both.
  - What stands below an entry and has no place on the page follows it, or has the mark.
  - Of several authors, stays, times or values all stand there; the page takes the first.
  - A section with a text and no entries, with entries of another kind or with sections within shows its text after the
    table, or [ei saa töödelda] when it has none; the page leaves it out.
  - The doctor's own words for a diagnosis stand under its name.
  - Our own words are in the language of the document, Estonian, English or Russian; the headings are the page's.
  - A single value that cannot be read has the place of the unprocessable words, which the renderer writes and counts.
  Product owner, 2026-12-22.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:map="http://www.w3.org/2005/xpath-functions/map"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:ext="urn:hl7-EE-DL-Ext:v1"
    xmlns:fl="urn:forge-strict:labs"
    xmlns:ft="urn:forge-strict:tsk-t"
    xmlns:forge="urn:forge-strict" xmlns:fs="urn:forge-strict:status"
    xpath-default-namespace="urn:hl7-org:v3"
    exclude-result-prefixes="#all">
  <xsl:import href="status.xsl"/>
  <!-- The published stylesheet strips white space everywhere, which would join the words of two marked runs. -->
  <xsl:preserve-space elements="urn:paragraph urn:content urn:caption urn:item urn:td urn:th"/>

  <!-- What the document does not record, in its language: Russian, English, else Estonian, as the renderer reads it. -->
  <xsl:variable name="ft:NONE" as="xs:string" select="
      (map{'RUS': '[не указано]', 'ENG': '[not recorded]'}(upper-case(normalize-space((/ClinicalDocument/languageCode/@code)[1]))),
       '[ei ole märgitud]')[1]"/>
  <!--
    What cannot be processed: one character for private use that the document does not have. It goes through the texts of
    this module like a word, and at the end the place of the unprocessable words stands for it. So the renderer writes the
    words and the line at the top, and counts them with those of the lab table (HTML policy rule 20).
  -->
  <xsl:variable name="ft:UNREADABLE" as="xs:string" select="
      let $all := string-join((string(/), //@*))
      return (reverse(57344 to 63743) ! codepoints-to-string(.))[not(contains($all, .))][1]"/>
  <xsl:mode name="ft:place" on-no-match="shallow-copy"/>
  <xsl:template match="text()[contains(., $ft:UNREADABLE)]" mode="ft:place">
    <xsl:for-each select="tokenize(., $ft:UNREADABLE)">
      <xsl:if test="position() gt 1"><xsl:call-template name="fl:words"/></xsl:if>
      <xsl:value-of select="."/>
    </xsl:for-each>
  </xsl:template>

  <xsl:variable name="ft:EE" as="xs:string" select="'1.3.6.1.4.1.28284.6.2.'"/>

  <!-- The heading of the first column of the medicines; 8.0 has another. -->
  <xsl:variable name="ft:drug-time" as="xs:string" select="'Ravimi väljakirjutamise/ manustamise kuupäev'"/>

  <!-- ===== The page ===== -->

  <xsl:template name="TSK">
    <xsl:variable name="page">
      <xsl:call-template name="ft:header"/>
      <xsl:variable name="sections" select="component/structuredBody/component/section"/>
      <xsl:call-template name="ft:diagnoses"><xsl:with-param name="s" select="$sections[code/@code = '64572001']"/></xsl:call-template>
      <xsl:call-template name="ft:rest"><xsl:with-param name="s" select="$sections[code/@code = '64572001']"/><xsl:with-param name="drawn" select="$sections/entry/observation"/></xsl:call-template>
      <xsl:call-template name="ft:studies"><xsl:with-param name="s" select="$sections[code/@code = 'PROC']"/></xsl:call-template>
      <xsl:call-template name="ft:rest"><xsl:with-param name="s" select="$sections[code/@code = 'PROC']"/><xsl:with-param name="drawn" select="$sections/entry/(act, observation, procedure)"/></xsl:call-template>
      <xsl:call-template name="ft:operations"><xsl:with-param name="s" select="$sections[code/@code = 'SUR']"/></xsl:call-template>
      <xsl:call-template name="ft:rest"><xsl:with-param name="s" select="$sections[code/@code = 'SUR']"/><xsl:with-param name="drawn" select="$sections/entry/(act, observation, procedure)"/></xsl:call-template>
      <xsl:call-template name="ft:medicines"><xsl:with-param name="s" select="$sections[code/@code = 'DRUG']"/></xsl:call-template>
      <xsl:call-template name="ft:devices"><xsl:with-param name="s" select="$sections[code/@code = 'DRUG']"/></xsl:call-template>
      <xsl:call-template name="ft:rest"><xsl:with-param name="s" select="$sections[code/@code = 'DRUG']"/><xsl:with-param name="drawn" select="$sections/entry/substanceAdministration"/></xsl:call-template>
      <!-- Below the laboratory table each result that no analysis holds is named with the words, so the rest does not name it again;
           a text of the section, which may have the result, stands there all the same. -->
      <xsl:variable name="labs" select="$sections[code/@code = 'ANA']/descendant-or-self::section[code/@code = 'ANA']"/>
      <xsl:variable name="results" select="$labs/entry/(* except procedure)[descendant-or-self::*[fl:holds(.)]]"/>
      <xsl:if test="$labs/entry/procedure or $results">
        <xsl:call-template name="LaboratoorsedUuringud"/>
      </xsl:if>
      <xsl:call-template name="ft:rest">
        <xsl:with-param name="s" select="$sections[code/@code = 'ANA']"/>
        <xsl:with-param name="drawn" select="$labs/entry/procedure | $results[not(ft:said(../../text))]"/>
        <xsl:with-param name="named" select="$results"/>
      </xsl:call-template>
      <xsl:call-template name="ft:vaccinations"><xsl:with-param name="s" select="$sections[code/@code = 'IMM']"/></xsl:call-template>
      <xsl:call-template name="ft:rest"><xsl:with-param name="s" select="$sections[code/@code = 'IMM']"/><xsl:with-param name="drawn" select="$sections/entry/procedure"/></xsl:call-template>
      <xsl:call-template name="ft:epicrises">
        <xsl:with-param name="s" select="$sections[code/@code = 'HOSP']"/>
        <xsl:with-param name="heading" select="'Statsionaarsed epikriisid'"/>
      </xsl:call-template>
      <xsl:call-template name="ft:epicrises">
        <xsl:with-param name="s" select="$sections[code/@code = 'AMBS']"/>
        <xsl:with-param name="heading" select="'Ambulatoorsed epikriisid'"/>
      </xsl:call-template>
      <xsl:call-template name="ft:ambulance"><xsl:with-param name="s" select="$sections[code/@code = 'EC']"/></xsl:call-template>
      <xsl:call-template name="ft:rest"><xsl:with-param name="s" select="$sections[code/@code = 'EC']"/><xsl:with-param name="drawn" select="$sections/entry/observation"/></xsl:call-template>
      <xsl:call-template name="ft:bookings">
        <xsl:with-param name="bookings" select="$sections[code/@code = 'BKG']/entry/observation"/>
        <xsl:with-param name="referrals" select="$sections[code/@code = 'REF']/entry/observation"/>
        <xsl:with-param name="left" select="ft:left($sections[code/@code = ('BKG', 'REF')], $sections/entry/observation)/code/@code"/>
      </xsl:call-template>
      <xsl:call-template name="ft:rest"><xsl:with-param name="s" select="$sections[code/@code = ('BKG', 'REF')]"/><xsl:with-param name="drawn" select="$sections/entry/observation"/></xsl:call-template>
      <xsl:call-template name="ft:measurements"><xsl:with-param name="s" select="$sections[code/@code = 'METRICS']"/></xsl:call-template>
      <xsl:call-template name="ft:rest"><xsl:with-param name="s" select="$sections[code/@code = 'METRICS']"/><xsl:with-param name="drawn" select="$sections/entry/observation"/></xsl:call-template>
      <xsl:call-template name="ft:risks"><xsl:with-param name="s" select="$sections[code/@code = '228272008']"/></xsl:call-template>
      <xsl:call-template name="ft:rest"><xsl:with-param name="s" select="$sections[code/@code = '228272008']"/><xsl:with-param name="drawn" select="$sections/entry/observation"/></xsl:call-template>
      <xsl:call-template name="ft:incapacity"><xsl:with-param name="s" select="$sections[code/@code = 'DOC']"/></xsl:call-template>
      <xsl:call-template name="ft:rest"><xsl:with-param name="s" select="$sections[code/@code = 'DOC']"/><xsl:with-param name="drawn" select="$sections/entry/act"/></xsl:call-template>
      <xsl:call-template name="ft:doctors"><xsl:with-param name="s" select="$sections[code/@code = 'PRF']"/></xsl:call-template>
      <xsl:call-template name="ft:rest"><xsl:with-param name="s" select="$sections[code/@code = 'PRF']"/><xsl:with-param name="drawn" select="$sections/entry/encounter[author/assignedAuthor]"/></xsl:call-template>
      <xsl:for-each select="$sections[not(code/@code = ('64572001', 'PROC', 'SUR', 'DRUG', 'ANA', 'IMM', 'HOSP', 'AMBS', 'EC', 'BKG',
                                                        'REF', 'METRICS', '228272008', 'DOC', 'PRF'))]">
        <div><hr/><xsl:call-template name="ft:other-section"/></div>
      </xsl:for-each>
    </xsl:variable>
    <html>
      <head><title><xsl:value-of select="code/@displayName"/></title></head>
      <body>
        <xsl:apply-templates select="$page" mode="ft:place"/>
      </body>
    </html>
  </xsl:template>

  <xsl:template name="ft:header">
    <xsl:variable name="role" select="recordTarget/patientRole"/>
    <div>
      <p>
        <xsl:for-each select="setId/@extension"><b>Haigusjuhtumi nr <xsl:value-of select="."/>. </b></xsl:for-each>
        <xsl:value-of select="code/@displayName"/> nr <xsl:value-of select="id/@extension"/>
      </p>
      <hr/>
      <h1><xsl:value-of select="ft:or-none(ft:person($role/patient/name))"/></h1>
      <xsl:variable name="ids" select="$role/id/@extension"/>
      <h2><xsl:value-of select="ft:or-none(($ids[starts-with(../@root, $ft:EE || '2.')], $ids)[1])"/></h2>
      <xsl:for-each select="ext:completionCode">
        <xsl:variable name="text" select="ft:s(ext:originalText)"/>
        <p><b>
          <xsl:choose>
            <!-- The page has these words for the first code alone; the published documents give them with the second. -->
            <xsl:when test="@ext:code = 'TLIN-004' or @ext:code = 'TTSK-003' and $text = ''">Patsient on osa andmeid tervishoiutöötajale sulgenud!</xsl:when>
            <xsl:when test="$text != ''"><xsl:value-of select="$text"/></xsl:when>
            <xsl:otherwise><xsl:value-of select="(@ext:displayName/string(), $ft:UNREADABLE)[1]"/></xsl:otherwise>
          </xsl:choose>
        </b></p>
      </xsl:for-each>
      <xsl:for-each select="$role/patient/ext:patientPerson/ext:asEmployment/ext:jobCode">
        <p><b>Amet: </b><xsl:value-of select="ft:name(.)"/></p>
      </xsl:for-each>
    </div>
  </xsl:template>

  <!-- ===== Diagnoses, studies, operations ===== -->

  <xsl:template name="ft:diagnoses">
    <xsl:param name="s" as="element()*"/>
    <xsl:variable name="all" select="$s/entry/observation"/>
    <xsl:if test="$all">
      <div>
        <hr/>
        <h2>Diagnoosid</h2>
        <table>
          <thead>
            <tr><th>Diagnoos</th><th>Viide</th><th>Arsti nimi ja eriala</th><th>Diagnoosi liik</th><th>Stat. liik</th></tr>
          </thead>
          <tbody>
            <!-- By code, as the page; two names under one code are two groups, and so are two texts of a doctor. -->
            <xsl:for-each-group select="$all" group-by="string-join(value ! (@code, @displayName), '|'), string(ft:denied(.))" composite="yes">
              <xsl:for-each-group select="current-group()" group-by="ft:s(value/originalText)">
                <xsl:variable name="rows" select="count(current-group())"/>
                <xsl:for-each select="current-group()">
                  <tr>
                    <xsl:call-template name="ft:spanning">
                      <xsl:with-param name="rows" select="$rows"/>
                      <xsl:with-param name="content"><xsl:call-template name="ft:diagnoses-of"/></xsl:with-param>
                    </xsl:call-template>
                    <td><div><xsl:value-of select="ft:day(effectiveTime/@value)"/></div><div><xsl:value-of select="ft:source(.)"/></div></td>
                    <td>
                      <xsl:for-each select="author/assignedAuthor">
                        <div><xsl:value-of select="ft:person(assignedPerson/name)"/></div><div><xsl:value-of select="ft:profession(.)"/></div>
                      </xsl:for-each>
                    </td>
                    <td>
                      <xsl:value-of select="if (ft:denied(.)) then $ft:UNREADABLE else if (interpretationCode) then interpretationCode ! ft:name(.) else $ft:NONE" separator=", "/>
                      <xsl:call-template name="ft:more"/>
                    </td>
                    <td><xsl:value-of select="ft:names(value/qualifier/value)"/></td>
                  </tr>
                </xsl:for-each>
              </xsl:for-each-group>
            </xsl:for-each-group>
          </tbody>
        </table>
      </div>
    </xsl:if>
  </xsl:template>

  <!-- The name of a result below a study, before what it says: none when it is that of the study, or the word for any study. -->
  <xsl:function name="ft:result-of" as="xs:string">
    <xsl:param name="result" as="element()?"/>
    <xsl:param name="study" as="element()"/>
    <xsl:variable name="name" select="ft:name($result/code[1])"/>
    <xsl:sequence select="if (empty($result) or $result is $study or $name = ($ft:NONE, 'Uuring', $study/code/(., translation) ! ft:name(.))) then '' else $name || ': '"/>
  </xsl:function>

  <xsl:template name="ft:studies">
    <xsl:param name="s" as="element()*"/>
    <xsl:if test="$s/entry/(act, observation, procedure)">
      <div>
        <hr/>
        <h2>Uuringud</h2>
        <table>
          <thead>
            <tr><th>Kuupäev</th><th>Nimetus</th><th>Paige</th><th>Uuringu kirjeldus</th><th>Uuringu tulemus</th><th>Viide</th></tr>
          </thead>
          <tbody>
            <xsl:for-each select="$s/entry/(act, observation, procedure)">
              <xsl:variable name="study" select="."/>
              <xsl:variable name="process" select="ext:specimen/ext:productOf/ext:process"/>
              <xsl:variable name="sites" select="if (targetSiteCode) then targetSiteCode else $process/ext:targetSiteCode"/>
              <xsl:variable name="plain" select="entryRelationship/observation[not(targetSiteCode)]"/>
              <xsl:variable name="sited" select="entryRelationship/observation[targetSiteCode]"/>
              <!-- One further description or result stands in the row of the study, as on the page; of several each has its
                   own row, so that a result stands beside its description. -->
              <xsl:variable name="one" select="$plain[count($plain) = 1][not(ft:denied(.))]"/>
              <xsl:variable name="parts" as="map(*)*">
                <xsl:if test="ft:denied($study)">
                  <xsl:sequence select="map{'sites': $sites, 'texts': (), 'values': (), 'denied': true(), 'described': exists((text, value, $plain, $sited))}"/>
                </xsl:if>
                <xsl:if test="not(ft:denied($study)) and ($sites or text or value or $one or not($plain or $sited) or entryRelationship/(* except observation))">
                  <xsl:sequence select="map{'sites': $sites, 'of': ($study, $one), 'texts': (text, $one/text), 'values': (value, $one/value[not(ft:value(.) = $study/value/ft:value(.))])}"/>
                </xsl:if>
                <xsl:for-each select="($plain except $one, $sited)[not(ft:denied($study))]">
                  <!-- What the document denies says so in place of its words. -->
                  <xsl:sequence select="if (ft:denied(.)) then map{'sites': targetSiteCode, 'texts': (), 'values': (), 'denied': true(), 'described': true()}
                                        else map{'sites': targetSiteCode, 'of': ., 'texts': text, 'values': value}"/>
                </xsl:for-each>
              </xsl:variable>
              <xsl:for-each select="$parts">
                <xsl:variable name="part" select="."/>
                <xsl:variable name="first" select="position() = 1"/>
                <tr>
                  <xsl:call-template name="ft:spanning">
                    <xsl:with-param name="rows" select="count($parts)"/>
                    <xsl:with-param name="content" select="if ($study/effectiveTime/(., low, high)/@value) then ft:time($study/effectiveTime) else ft:day($process/ext:effectiveTime/@value)"/>
                    <xsl:with-param name="first" select="$first"/>
                  </xsl:call-template>
                  <xsl:call-template name="ft:spanning">
                    <xsl:with-param name="rows" select="count($parts)"/>
                    <xsl:with-param name="content">
                      <xsl:call-template name="fl:long">
                        <xsl:with-param name="text" select="if (ft:denied($study)) then $ft:UNREADABLE else ft:name(($study/code/translation[starts-with(@codeSystem, $ft:EE || '1.82.')][@displayName], $study/code)[1])"/>
                      </xsl:call-template>
                    </xsl:with-param>
                    <xsl:with-param name="first" select="$first"/>
                  </xsl:call-template>
                  <td>
                    <xsl:if test="$part?denied and exists($part?sites)"><xsl:value-of select="$ft:UNREADABLE"/></xsl:if>
                    <xsl:for-each select="$part?sites[not($part?denied)]">
                      <div>
                        <xsl:value-of select="ft:name(.)"/>
                        <xsl:if test="*:qualifier/*:value"> (<xsl:value-of select="*:qualifier/*:value ! ft:name(.)" separator=", "/>)</xsl:if>
                        <xsl:if test="@displayName and ft:s(*:originalText) != ''">: <xsl:value-of select="ft:s(*:originalText)"/></xsl:if>
                      </div>
                    </xsl:for-each>
                  </td>
                  <td><xsl:if test="$part?described"><xsl:value-of select="$ft:UNREADABLE"/></xsl:if><xsl:for-each select="$part?texts"><div><xsl:value-of select="ft:result-of(..[not(value intersect $part?values)], $study)"/><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each>
                    <xsl:for-each select="$part?of"><xsl:call-template name="ft:below"><xsl:with-param name="drawn" select="($plain, $sited)"/></xsl:call-template></xsl:for-each></td>
                  <td><xsl:for-each select="$part?values"><div><xsl:call-template name="fl:long"><xsl:with-param name="text" select="ft:result-of(.., $study) || ft:value(.)"/></xsl:call-template></div></xsl:for-each></td>
                  <xsl:call-template name="ft:spanning">
                    <xsl:with-param name="rows" select="count($parts)"/>
                    <xsl:with-param name="content" select="ft:source($study)"/>
                    <xsl:with-param name="first" select="$first"/>
                  </xsl:call-template>
                </tr>
              </xsl:for-each>
            </xsl:for-each>
          </tbody>
        </table>
      </div>
    </xsl:if>
  </xsl:template>

  <xsl:template name="ft:operations">
    <xsl:param name="s" as="element()*"/>
    <xsl:if test="$s/entry/(act, observation, procedure)">
      <div>
        <hr/>
        <h2>Operatsioonid</h2>
        <table>
          <thead><tr><th>Kuupäev</th><th>Nimetus</th><th>Kirjeldus</th><th>Viide</th></tr></thead>
          <tbody>
            <xsl:for-each select="$s/entry/(act, observation, procedure)">
              <tr>
                <td><xsl:value-of select="ft:time(effectiveTime)"/></td>
                <td>
                  <div><xsl:value-of select="ft:title-of(.)"/></div>
                  <!-- The side, and the site of the body when it is recorded apart, as in controls-tsk-operations.xsl. -->
                  <xsl:for-each select="(code[1]/qualifier/value/(., qualifier/value), (approachSiteCode, targetSiteCode)[@nullFlavor or ft:name(.) != $ft:NONE]/(., qualifier/value))[not(ft:denied(current()))]"><div><xsl:value-of select="ft:name(.)"/></div></xsl:for-each>
                </td>
                <td><xsl:if test="text and ft:denied(.)"><xsl:value-of select="$ft:UNREADABLE"/></xsl:if><xsl:for-each select="text[not(ft:denied(..))]"><div><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each><xsl:call-template name="ft:below"/></td>
                <td><xsl:value-of select="ft:source(.)"/></td>
              </tr>
            </xsl:for-each>
          </tbody>
        </table>
      </div>
    </xsl:if>
  </xsl:template>

  <!-- ===== Medicines and devices ===== -->

  <xsl:function name="ft:is-device" as="xs:boolean">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="exists($e/reference/externalDocument/code[@codeSystem = $ft:EE || '2.41.1' and @code = '3'])"/>
  </xsl:function>

  <xsl:template name="ft:medicines">
    <xsl:param name="s" as="element()*"/>
    <xsl:variable name="all" select="$s/entry/substanceAdministration[not(ft:is-device(.))]"/>
    <xsl:if test="$all">
      <div>
        <hr/>
        <h2>Ravimid</h2>
        <table>
          <thead>
            <tr><th><xsl:value-of select="$ft:drug-time"/></th><th>Toimeaine</th><th>Annustamine</th><th>Diagnoosi kood</th><th>Ravimi staatus</th><th>Viide</th></tr>
          </thead>
          <tbody>
            <xsl:for-each select="$all">
              <tr>
                <td><xsl:value-of select="ft:day(author/time/@value)"/></td>
                <td><div><xsl:value-of select="ft:substance(.)"/></div><xsl:call-template name="ft:more"><xsl:with-param name="drawn" select="entryRelationship/(observation, act, encounter)"/></xsl:call-template></td>
                <td><xsl:call-template name="ft:dosage"/></td>
                <xsl:call-template name="ft:prescription-end"/>
              </tr>
            </xsl:for-each>
          </tbody>
        </table>
      </div>
    </xsl:if>
  </xsl:template>

  <xsl:template name="ft:devices">
    <xsl:param name="s" as="element()*"/>
    <xsl:variable name="all" select="$s/entry/substanceAdministration[ft:is-device(.)]"/>
    <xsl:if test="$all">
      <div>
        <hr/>
        <h2>Meditsiiniseadmed</h2>
        <table>
          <thead>
            <tr><th>Meditsiiniseadme väljakirjutamise kuupäev</th><th>Meditsiiniseadme rühm</th><th>Diagnoosi kood</th><th>Staatus</th><th>Viide</th></tr>
          </thead>
          <tbody>
            <xsl:for-each select="$all">
              <tr>
                <td><xsl:value-of select="ft:day(author/time/@value)"/></td>
                <td><div><xsl:value-of select="ft:substance(.)"/></div><xsl:call-template name="ft:more"><xsl:with-param name="drawn" select="entryRelationship/(observation, act, encounter)"/></xsl:call-template></td>
                <xsl:call-template name="ft:prescription-end"/>
              </tr>
            </xsl:for-each>
          </tbody>
        </table>
      </div>
    </xsl:if>
  </xsl:template>

  <!-- What a prescription is for: a medicine by its substance, a device by its group. -->
  <xsl:function name="ft:substance" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="codes" select="$e/consumable/manufacturedProduct/manufacturedMaterial/(code[@code or @displayName or originalText], name[not(../code/@displayName)]), $e/administrationUnitCode"/>
    <xsl:sequence select="if (ft:denied($e)) then $ft:UNREADABLE else ft:or-none(string-join(distinct-values($codes ! (if (self::name) then ft:s(.) else ft:name(.))), ', '))"/>
  </xsl:function>

  <xsl:template name="ft:prescription-end">
    <td><xsl:value-of select="entryRelationship/observation[code/@code = 'DGN']/value ! (if (ft:denied(..)) then $ft:UNREADABLE else (@code[normalize-space(.)]/string(), ft:diagnosis-name(.))[1]),
        entryRelationship/observation[not(code/@code = 'DGN' and value)] ! ft:other-said(.)" separator=", "/>
      <xsl:for-each select="entryRelationship/observation"><xsl:call-template name="ft:rest-of-one"/></xsl:for-each></td>
    <td>
      <xsl:for-each select="entryRelationship/act"><div><xsl:value-of select="ft:title-of(.)"/></div><xsl:call-template name="ft:more"/></xsl:for-each>
      <div><xsl:value-of select="ft:day(effectiveTime/(@value, low/@value)[1])"/></div>
    </td>
    <td><xsl:value-of select="ft:source(.)"/></td>
  </xsl:template>

  <xsl:template name="ft:dosage">
    <xsl:variable name="own" select="ft:join((ft:quantity(doseQuantity[1]), ft:quantity(rateQuantity[1])), ' ')"/>
    <xsl:if test="$own != ''"><div><xsl:value-of select="$own"/></div></xsl:if>
    <xsl:for-each select="effectiveTime/period"><div><b>Periood: </b><xsl:value-of select="ft:duration(.)"/></div></xsl:for-each>
    <xsl:for-each select="entryRelationship/encounter[ft:denied(.)]"><div><xsl:value-of select="$ft:UNREADABLE"/></div></xsl:for-each>
    <xsl:for-each select="entryRelationship/encounter[not(ft:denied(.))]">
      <xsl:if test="code"><div><b>Ravikuuri tüüp: </b><xsl:value-of select="ft:name(code[1])"/></div></xsl:if>
      <xsl:for-each select="effectiveTime/width"><div><b>Ravikuuri pikkus: </b><xsl:value-of select="ft:duration(.)"/></div></xsl:for-each>
      <xsl:for-each select="entryRelationship/substanceAdministration[ft:denied(.)]"><div><xsl:value-of select="$ft:UNREADABLE"/></div></xsl:for-each>
      <xsl:for-each select="entryRelationship/substanceAdministration[not(ft:denied(.))]">
        <xsl:if test="position() gt 1"><br/></xsl:if>
        <xsl:for-each select="effectiveTime/period"><div><b>Periood: </b><xsl:value-of select="ft:duration(.)"/></div></xsl:for-each>
        <!-- 103335007: the period in words. -->
        <xsl:for-each select="entryRelationship/act[code/qualifier/value/@code = '103335007']/text">
          <div><b>Perioodi kirjeldus: </b><xsl:value-of select="$ft:UNREADABLE[ft:denied(current())]"/><xsl:apply-templates select=".[not(ft:denied(.))]" mode="ft:inline"/></div>
        </xsl:for-each>
        <xsl:for-each select="entryRelationship/act[code/qualifier/value/@code = '103335007']"><xsl:call-template name="ft:below"/></xsl:for-each>
        <xsl:for-each select="doseQuantity"><div><b>Ühekordne annus: </b><xsl:value-of select="ft:quantity(.)"/></div></xsl:for-each>
        <xsl:for-each select="rateQuantity"><div><b>Manustamiskordi: </b><xsl:value-of select="ft:quantity(.)"/></div></xsl:for-each>
        <xsl:for-each select="entryRelationship/act[not(code/qualifier/value/@code = '103335007')]">
          <xsl:sort select="(index-of(('73775008', '71997007', '3157002', '2546009'), string((code/qualifier/value)[1]/@code)), 5)[1]"/>
          <div>
            <b><xsl:value-of select="(map{'73775008': 'Hommikul', '71997007': 'Lõunal', '3157002': 'Õhtul', '2546009': 'Öösel'}(string((code/qualifier/value)[1]/@code)),
                                      (code/qualifier/value, code)[1] ! ft:name(.), $ft:NONE)[1]"/>: </b>
            <xsl:value-of select="(ft:no-answer(.), if (ft:is-no(.)) then 'ei' else 'jah')[1]"/>
            <xsl:if test="ft:s(text) != '' and empty(ft:no-answer(.))">, <xsl:apply-templates select="text" mode="ft:inline"/></xsl:if>
          </div>
          <xsl:call-template name="ft:below"/>
        </xsl:for-each>
        <xsl:call-template name="ft:more"><xsl:with-param name="drawn" select="entryRelationship/act"/></xsl:call-template>
      </xsl:for-each>
      <xsl:for-each select="routeCode">
        <div><b>Manustamisviis: </b><xsl:value-of select="ft:join((ft:name(.), ft:s(originalText)[current()/@displayName]), ', ')"/></div>
      </xsl:for-each>
      <xsl:call-template name="ft:more"><xsl:with-param name="drawn" select="entryRelationship/substanceAdministration"/></xsl:call-template>
    </xsl:for-each>
  </xsl:template>

  <!-- Days in Estonian, as on the page; another unit as the document writes it. -->
  <xsl:function name="ft:duration" as="xs:string">
    <xsl:param name="q" as="element()"/>
    <xsl:sequence select="if (not($q/@value)) then $ft:NONE
                          else $q/@value || ' ' || (if ($q/@unit = 'd') then (if ($q/@value = '1') then 'päev' else 'päeva') else ($q/@unit/string(), $ft:NONE)[1])"/>
  </xsl:function>

  <!-- ===== Vaccinations ===== -->

  <xsl:template name="ft:vaccinations">
    <xsl:param name="s" as="element()*"/>
    <xsl:variable name="all" select="$s/entry/procedure"/>
    <xsl:if test="$all">
      <div>
        <hr/>
        <h2>Immuniseerimine</h2>
        <table>
          <thead>
            <tr><th>Immuniseerimise kuupäev</th><th>Mille vastu immuniseeriti</th><th>Immuun-preparaat</th><th>Partii number</th><th>Manustatud annus</th><th>Manustamise kordsus</th><th>Järgmine immuniseerimine alates</th></tr>
          </thead>
          <tbody>
            <!-- The page's order: newest first by text, ties in reverse. -->
            <xsl:for-each select="reverse($all)">
              <xsl:sort select="string(effectiveTime[1]/@value)" order="descending" collation="http://www.w3.org/2005/xpath-functions/collation/codepoint"/>
              <xsl:variable name="vaccination" select="."/>
              <xsl:variable name="given" select="entryRelationship[substanceAdministration]"/>
              <xsl:for-each select="if ($given) then $given else .">
                <xsl:variable name="hidden" select="ft:denied(($vaccination, substanceAdministration))"/>
                <xsl:variable name="material" select="substanceAdministration/consumable/manufacturedProduct/manufacturedMaterial"/>
                <!-- What the vaccination says beside the fields of the page; of one that was not given, why. -->
                <xsl:variable name="more">
                  <xsl:for-each select="$vaccination[count($given) le 1], substanceAdministration">
                    <xsl:call-template name="ft:more">
                      <xsl:with-param name="drawn" select="entryRelationship/(substanceAdministration, procedure)[parent::*/parent::procedure]"/>
                      <xsl:with-param name="always" select="true()"/>
                    </xsl:call-template>
                  </xsl:for-each>
                </xsl:variable>
                <tr>
                  <td><xsl:value-of select="ft:day($vaccination/effectiveTime/@value)"/></td>
                  <xsl:choose>
                    <xsl:when test="$hidden"><td colspan="5"><div><xsl:value-of select="$ft:UNREADABLE"/></div><xsl:sequence select="$more"/></td></xsl:when>
                    <xsl:otherwise>
                      <td><xsl:value-of select="$vaccination/methodCode ! ft:name(.)" separator=", "/><xsl:sequence select="$more"/></td>
                      <td><xsl:value-of select="$material/(if (name) then name ! ft:s(.) else code ! ft:name(.))" separator=", "/></td>
                      <td><xsl:value-of select="$material/lotNumberText ! ft:s(.)" separator=", "/></td>
                      <td><xsl:value-of select="substanceAdministration/doseQuantity ! ft:quantity(.)" separator=", "/></td>
                      <td><xsl:value-of select="(self::entryRelationship, $vaccination/entryRelationship[not(substanceAdministration)])/sequenceNumber/@value" separator=", "/></td>
                    </xsl:otherwise>
                  </xsl:choose>
                  <td>
                    <xsl:for-each select="$vaccination/entryRelationship/procedure">
                      <xsl:variable name="next" select="code/@code = '171279008'"/>
                      <!-- With the code for a completed course the text says it alone, as on the page. -->
                      <div>
                        <xsl:value-of select="if (ft:denied(.) or ft:stopped(.)) then $ft:UNREADABLE else if ($next) then ft:day(effectiveTime/@value)
                                              else ft:join((ft:join((ft:name(code[1])[not(ft:s(current()/text)) or . != $ft:NONE and not(current()/code/@code = '171258008')], ft:s(text)[. != ft:name(current()/code[1])]), ': '), ft:day(effectiveTime/@value)), ' ')"/>
                      </div>
                      <xsl:choose>
                        <xsl:when test="$next"><xsl:call-template name="ft:more"/></xsl:when>
                        <xsl:otherwise><xsl:call-template name="ft:below"/></xsl:otherwise>
                      </xsl:choose>
                    </xsl:for-each>
                  </td>
                </tr>
              </xsl:for-each>
              <!-- With several substances a row of its own: beside one of them it would say something of that one. -->
              <xsl:if test="count($given) gt 1">
                <xsl:variable name="of-all">
                  <xsl:call-template name="ft:more">
                    <xsl:with-param name="drawn" select="entryRelationship/(substanceAdministration, procedure)"/>
                    <xsl:with-param name="always" select="true()"/>
                  </xsl:call-template>
                </xsl:variable>
                <xsl:if test="$of-all/node()">
                  <tr>
                    <td><xsl:value-of select="ft:day(effectiveTime/@value)"/></td>
                    <td colspan="6"><div>Immuniseerimine:</div><xsl:sequence select="$of-all"/></td>
                  </tr>
                </xsl:if>
              </xsl:if>
            </xsl:for-each>
          </tbody>
        </table>
      </div>
    </xsl:if>
  </xsl:template>

  <!-- ===== Epicrises ===== -->

  <xsl:template name="ft:epicrises">
    <xsl:param name="s" as="element()*"/>
    <xsl:param name="heading" as="xs:string"/>
    <xsl:if test="$s">
      <div>
        <hr/>
        <h2><xsl:value-of select="$heading"/></h2>
        <table>
          <thead><tr><th>Aeg</th><th>Põhidiagnoos</th><th>Arsti nimi ja eriala</th><th>Asutus</th><th>Viide</th></tr></thead>
          <tbody>
            <xsl:for-each select="$s">
              <xsl:variable name="stay" select="component/section[code/@code = current()/code/@code]/entry/encounter"/>
              <xsl:variable name="by" select="author/assignedAuthor"/>
              <!-- The main diagnosis is the one the document calls so; the page takes the first. -->
              <xsl:variable name="main" select="component/section[code/@code = 'DGN']/entry/observation[code/@code = 'DGN'][interpretationCode/@code = 'MAIN']"/>
              <tr>
                <td><xsl:value-of select="$stay ! (if (ft:denied(.)) then $ft:UNREADABLE else ft:period(effectiveTime))" separator=", "/></td>
                <td><xsl:value-of select="if ($main/value) then $main/value ! ft:diagnosis-of(.) else $ft:NONE" separator=", "/></td>
                <td><xsl:value-of select="$by ! ft:join((ft:person(assignedPerson/name), ft:profession(.)), ' ')" separator=", "/></td>
                <td>
                  <xsl:value-of select="$by/representedOrganization/name ! ft:s(.),
                      $stay[current()/code/@code = 'HOSP']/entryRelationship/encounter ! (if (ft:denied((., ../..))) then $ft:UNREADABLE
                          else performer/assignedEntity/representedOrganization ! (asOrganizationPartOf/wholeOrganization/name, name) ! ft:s(.))"
                      separator=", "/>
                </td>
                <td><xsl:value-of select="ft:source(entry/act)"/></td>
              </tr>
              <tr>
                <td colspan="5">
                  <xsl:for-each select="$stay, $stay[not(ft:denied(.))]/entryRelationship/encounter, entry/act">
                    <xsl:call-template name="ft:more"><xsl:with-param name="drawn" select="self::encounter[parent::entry]/entryRelationship/encounter"/></xsl:call-template>
                  </xsl:for-each>
                  <!-- The page's order; a section it has no place for stands last. -->
                  <xsl:for-each select="component/section[not(code/@code = current()/code/@code)]">
                    <xsl:sort select="(index-of(('DGN', 'ANAM', 'SUM', 'STATE', 'OBJFIND', 'REGIME'), string(code[1]/@code)), 7)[1]"/>
                    <div>
                      <xsl:choose>
                        <xsl:when test="code/@code = 'DGN'"><xsl:call-template name="ft:final-diagnosis"/></xsl:when>
                        <xsl:when test="code/@code = 'STATE'"><xsl:call-template name="ft:state"/></xsl:when>
                        <xsl:when test="code/@code = 'OBJFIND'"><xsl:call-template name="ft:findings"/></xsl:when>
                        <xsl:otherwise><xsl:call-template name="ft:other-section"/></xsl:otherwise>
                      </xsl:choose>
                    </div>
                  </xsl:for-each>
                  <xsl:call-template name="ft:rest"><xsl:with-param name="s" select="component/section[code/@code = current()/code/@code]"/><xsl:with-param name="drawn" select="$stay"/></xsl:call-template>
                  <xsl:if test="entry/(* except act) or ft:said(text)"><xsl:call-template name="ft:own"/></xsl:if>
                </td>
              </tr>
            </xsl:for-each>
          </tbody>
        </table>
      </div>
    </xsl:if>
  </xsl:template>

  <xsl:template name="ft:title">
    <xsl:variable name="title" select="(ft:s(title), code/@displayName/string())[. != ''][1]"/>
    <xsl:if test="exists($title)"><h3><xsl:value-of select="$title"/></h3></xsl:if>
  </xsl:template>

  <xsl:template name="ft:narrative">
    <xsl:apply-templates select="text" mode="ft:block"/>
  </xsl:template>

  <!-- Sections of which something would not stand on the page: a text without an entry that is drawn, an entry of a kind the
       page has no place for, a section within. -->
  <xsl:function name="ft:left" as="element()*">
    <xsl:param name="s" as="element()*"/>
    <xsl:param name="drawn" as="element()*"/>
    <xsl:sequence select="$s[(ft:said(text) and not(entry/* intersect $drawn)) or entry/(* except $drawn) or component/section[not(ft:told(., $drawn))]]"/>
  </xsl:function>
  <!-- Whether a section within has nothing but entries that are drawn already. -->
  <xsl:function name="ft:told" as="xs:boolean">
    <xsl:param name="section" as="element()"/>
    <xsl:param name="drawn" as="element()*"/>
    <xsl:sequence select="exists($section/entry/*) and not(ft:said($section/text)) and empty($section/entry/(* except $drawn))
        and empty($section/component/section[not(ft:told(., $drawn))])"/>
  </xsl:function>

  <xsl:function name="ft:said" as="xs:boolean">
    <xsl:param name="text" as="element()*"/>
    <xsl:sequence select="ft:s($text) != '' or exists($text//renderMultiMedia)"/>
  </xsl:function>

  <xsl:template name="ft:rest">
    <xsl:param name="s" as="element()*"/>
    <xsl:param name="drawn" as="element()*"/>
    <xsl:param name="named" as="element()*"/>
    <xsl:for-each select="ft:left($s, $drawn)">
      <div>
        <xsl:choose>
          <xsl:when test="entry/(* except $drawn) or not(entry/*)">
            <xsl:call-template name="ft:other-section"><xsl:with-param name="unplaced" select="entry/(* except ($drawn, $named))[normalize-space(code[1]/@displayName)]"/><xsl:with-param name="drawn" select="$drawn"/></xsl:call-template>
          </xsl:when>
          <xsl:otherwise><xsl:for-each select="component/section[not(ft:told(., $drawn))]"><xsl:call-template name="ft:other-section"><xsl:with-param name="drawn" select="$drawn"/></xsl:call-template></xsl:for-each></xsl:otherwise>
        </xsl:choose>
      </div>
    </xsl:for-each>
  </xsl:template>

  <!-- A section whose sections stand elsewhere: its heading and its own text; without a text its entries cannot be shown. -->
  <xsl:template name="ft:own">
    <!-- Entries of a kind that a section of the page has no place for: each is named, unless the text does so. -->
    <xsl:param name="unplaced" as="element()*"/>
    <xsl:variable name="words" select="ft:s(text)"/>
    <xsl:variable name="named" select="$unplaced[not(contains($words, normalize-space(code[1]/@displayName)))]"/>
    <xsl:call-template name="ft:title"/>
    <xsl:call-template name="ft:narrative"/>
    <xsl:for-each select="$named"><p><xsl:value-of select="ft:unplaced(.)"/></p></xsl:for-each>
    <xsl:if test="entry/* and not(ft:said(text)) and empty($named)"><p><xsl:value-of select="$ft:UNREADABLE"/></p></xsl:if>
  </xsl:template>

  <xsl:template name="ft:other-section">
    <xsl:param name="unplaced" as="element()*"/>
    <xsl:param name="drawn" as="element()*"/>
    <xsl:call-template name="ft:own"><xsl:with-param name="unplaced" select="$unplaced"/></xsl:call-template>
    <xsl:for-each select="component/section[not(ft:told(., $drawn))]"><xsl:call-template name="ft:other-section"><xsl:with-param name="drawn" select="$drawn"/></xsl:call-template></xsl:for-each>
  </xsl:template>

  <xsl:template name="ft:state">
    <xsl:call-template name="ft:title"/>
    <xsl:call-template name="ft:narrative"/>
    <xsl:variable name="states" select="entry/observation/(value, text)"/>
    <xsl:for-each select="$states">
      <p>
        <xsl:if test="count($states) gt 1"><xsl:value-of select="ft:name((../code, .)[1])[not(ft:denied(current()/..))] ! (. || ': ')"/></xsl:if>
        <xsl:value-of select="ft:held(.)"/>
      </p>
    </xsl:for-each>
    <xsl:for-each select="entry/observation[value or text]"><xsl:call-template name="ft:below"/></xsl:for-each>
    <xsl:if test="entry/(* except observation[value or text]) and not(ft:said(text))"><p><xsl:value-of select="$ft:UNREADABLE"/></p></xsl:if>
    <xsl:for-each select="component/section"><xsl:call-template name="ft:other-section"/></xsl:for-each>
  </xsl:template>

  <!-- The text of the section, which the page does not show, stands first unless it only repeats the entries (a list or a table). -->
  <xsl:template name="ft:own-words">
    <xsl:param name="drawn" as="element()*"/>
    <!-- Nothing repeats a text that has no entries beside it. -->
    <xsl:variable name="words" as="element()*">
      <xsl:if test="entry/(* except $drawn) or not(entry/*)"><xsl:sequence select="text"/></xsl:if>
      <xsl:for-each select="text[not(../entry/(* except $drawn)) and ../entry/*][paragraph or normalize-space(string-join(text())) != '']">
        <xsl:copy><xsl:copy-of select="node() except (list, table)"/></xsl:copy>
      </xsl:for-each>
    </xsl:variable>
    <xsl:apply-templates select="$words" mode="ft:block"/>
    <xsl:if test="entry/(* except $drawn) and not(ft:said(text))"><p><xsl:value-of select="$ft:UNREADABLE"/></p></xsl:if>
    <xsl:for-each select="component/section"><xsl:call-template name="ft:other-section"/></xsl:for-each>
  </xsl:template>

  <!-- ===== The final diagnosis ===== -->

  <xsl:template name="ft:final-diagnosis">
    <xsl:call-template name="ft:title"/>
    <xsl:call-template name="ft:own-words"><xsl:with-param name="drawn" select="entry/observation"/></xsl:call-template>
    <xsl:variable name="all" select="entry/observation[not(interpretationCode/@code = 'TNM')]"/>
    <xsl:variable name="headings" select="map{'MAIN': 'Põhihaigus', 'MAIN_COMPL': 'Põhihaiguse tüsistused', 'BY_ILLNESS': 'Kaasuvad haigused', 'OUTER': 'Välispõhjus'}"/>
    <xsl:for-each-group select="$all" group-by="string-join(interpretationCode/@code, ', ')">
      <xsl:sort select="(index-of(('MAIN', 'MAIN_COMPL', 'BY_ILLNESS', 'OUTER'), current-grouping-key()), 5)[1]"/>
      <table>
        <thead>
          <tr><th colspan="3"><xsl:value-of select="($headings(current-grouping-key()), $ft:UNREADABLE[every $o in current-group() satisfies ft:denied($o)], string-join(interpretationCode ! ft:name(.), ', ')[. != ''], 'Diagnoosi liik ' || $ft:NONE)[1]"/></th></tr>
          <tr><th>Kliiniline diagnoos</th><th>RHK-10 kood ja nimetus</th><th>Statistiline liik</th></tr>
        </thead>
        <tbody>
          <xsl:for-each select="current-group()/(if (value) then value else .)">
            <tr>
              <td>
                <xsl:for-each select="originalText[not(ft:denied(../..))]"><xsl:apply-templates select="." mode="ft:inline"/></xsl:for-each>
                <xsl:for-each select="(self::observation, self::value[not(preceding-sibling::value)]/..)/text[not(ft:denied(..))]"><div><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each>
                <xsl:for-each select="self::observation, self::value[not(preceding-sibling::value)]/..">
                  <xsl:call-template name="ft:below"><xsl:with-param name="drawn" select="entryRelationship/observation"/></xsl:call-template>
                </xsl:for-each>
              </td>
              <td>
                <xsl:choose>
                  <xsl:when test="ft:denied((., ..))"><xsl:value-of select="$ft:UNREADABLE"/></xsl:when>
                  <xsl:otherwise><xsl:call-template name="ft:diagnosis"><xsl:with-param name="v" select="self::value"/></xsl:call-template></xsl:otherwise>
                </xsl:choose>
              </td>
              <td><b><xsl:value-of select="ft:names(qualifier/value)"/></b></td>
            </tr>
          </xsl:for-each>
        </tbody>
      </table>
      <xsl:variable name="several" select="count(current-group()) gt 1"/>
      <!-- The mark in place of a denied diagnosis stands for its tumour data too. -->
      <xsl:for-each select="current-group()[not(ft:denied(.))]">
        <xsl:call-template name="ft:tumour"><xsl:with-param name="named" select="$several"/></xsl:call-template>
      </xsl:for-each>
    </xsl:for-each-group>
    <xsl:call-template name="ft:tumour-of-old"><xsl:with-param name="tnm" select="entry/observation[interpretationCode/@code = 'TNM']"/></xsl:call-template>
  </xsl:template>

  <!-- Tumour data of one diagnosis; named: with that diagnosis, when the table above has several. -->
  <xsl:template name="ft:tumour">
    <xsl:param name="named" as="xs:boolean"/>
    <xsl:variable name="below" select="entryRelationship/observation"/>
    <xsl:variable name="tnm" select="$below[interpretationCode/@code = 'TNM']"/>
    <xsl:variable name="pathology" select="$below[interpretationCode/@code = 'PAT']"/>
    <xsl:variable name="other" select="$below except ($tnm, $pathology)"/>
    <!-- The mark in place of a denied stage or finding stands for what is below it too. -->
    <xsl:variable name="details" select="$other, $below//entryRelationship/observation[not(ancestor::observation/ft:denied(.) = true())]"/>
    <xsl:variable name="grade" select="$tnm/value[starts-with(@codeSystem, $ft:EE || '1.42.')]"/>
    <xsl:variable name="stage" select="$tnm/value[starts-with(@codeSystem, $ft:EE || '1.296.')]"/>
    <xsl:variable name="residual" select="$details[code/@code = '17964000']"/>
    <xsl:variable name="invasion" select="$details[code/@code = '395553001']"/>
    <xsl:variable name="columns" as="element(ft:column)*">
      <xsl:sequence select="ft:column('Diferentseerumise aste', $grade ! ft:held(.))"/>
      <xsl:sequence select="ft:column('Pahaloomulise kasvaja levik', ($tnm/value except ($grade, $stage)) ! (string-join(qualifier/value[not(ft:held(../..) = ($ft:NONE, $ft:UNREADABLE))] ! ft:name(.)) || ft:held(.)))"/>
      <xsl:sequence select="ft:column('Pahaloomulise kasvaja levik', $tnm[ft:denied(.)][not(value)] ! $ft:UNREADABLE)"/>
      <xsl:sequence select="ft:column('Residuaaltuumor', $residual ! ft:results(.))"/>
      <xsl:sequence select="ft:column('Lümfovaskulaarne invasioon', $invasion ! ft:invasion(.))"/>
      <xsl:sequence select="ft:column('Staadium', $stage ! ft:held(.))"/>
      <xsl:for-each select="$details except ($residual, $invasion)">
        <xsl:sequence select="ft:column(if (ft:denied(.)) then $ft:UNREADABLE else ft:name((code, interpretationCode)[1]), ft:results(.))"/>
      </xsl:for-each>
      <xsl:sequence select="ft:unplaced-columns($below)"/>
    </xsl:variable>
    <xsl:variable name="of" select="if ($named) then ': ' || string-join(value ! ft:diagnosis-text(.), ', ') else ''"/>
    <xsl:call-template name="ft:columns">
      <xsl:with-param name="heading" select="'Kasvaja andmed' || $of"/>
      <xsl:with-param name="columns" select="$columns"/>
    </xsl:call-template>
    <xsl:if test="$pathology">
      <table>
        <thead><tr><th><xsl:value-of select="'Patomorfoloogiline diagnoos' || $of"/></th></tr></thead>
        <tbody>
          <xsl:for-each select="$pathology"><tr><td><xsl:value-of select="ft:results(.)" separator=", "/></td></tr></xsl:for-each>
        </tbody>
      </table>
    </xsl:if>
  </xsl:template>

  <!-- Tumour data as documents of old wrote them, one observation beside the diagnoses. The headings are the page's. -->
  <xsl:template name="ft:tumour-of-old">
    <xsl:param name="tnm" as="element()*"/>
    <xsl:variable name="values" select="$tnm/value"/>
    <xsl:variable name="site" select="$values[starts-with(@codeSystem, $ft:EE || '1.44.')]"/>
    <xsl:variable name="clinical" select="$values[starts-with(@codeSystem, $ft:EE || '1.70.')]"/>
    <xsl:variable name="pathological" select="$values[starts-with(@codeSystem, $ft:EE || '1.71.')]"/>
    <xsl:variable name="grade" select="$values[@codeSystem = $ft:EE || '1.42.1']"/>
    <xsl:variable name="columns" as="element(ft:column)*">
      <xsl:sequence select="ft:column('Paikmed', $site ! ft:held(.))"/>
      <xsl:sequence select="ft:column('Kliinilne TNM', $clinical ! ft:coded(.))"/>
      <xsl:sequence select="ft:column('Kliinilne staadium', $clinical[not(ft:denied(..))]/qualifier/value ! ft:name(.))"/>
      <xsl:sequence select="ft:column('Patoloogiline TNM', $pathological ! ft:coded(.))"/>
      <xsl:sequence select="ft:column('Patoloogiline staadium', $pathological[not(ft:denied(..))]/qualifier/value ! ft:name(.))"/>
      <xsl:sequence select="ft:column('Diferentseerumisaste', $grade ! ft:coded(.))"/>
      <xsl:for-each select="$values except ($site, $clinical, $pathological, $grade)">
        <xsl:sequence select="ft:column((@codeSystemName/string(), $ft:NONE)[1], ft:held(.))"/>
      </xsl:for-each>
      <xsl:sequence select="ft:column('Pahaloomulise kasvaja levik', $tnm[ft:denied(.)][not(value)] ! $ft:UNREADABLE)"/>
      <xsl:for-each select="$tnm//entryRelationship/observation[not(ancestor::observation/ft:denied(.) = true())]">
        <xsl:sequence select="if (code/@code = '395553001') then ft:column('Lümfovaskulaarne invasioon', ft:invasion(.)) else ft:column(ft:title-of(.), ft:results(.))"/>
      </xsl:for-each>
      <xsl:sequence select="ft:unplaced-columns($tnm)"/>
    </xsl:variable>
    <xsl:call-template name="ft:columns">
      <xsl:with-param name="heading" select="'Pahaloomulise kasvaja levik'"/>
      <xsl:with-param name="columns" select="$columns"/>
    </xsl:call-template>
  </xsl:template>

  <xsl:function name="ft:column" as="element(ft:column)?">
    <xsl:param name="title" as="xs:string"/>
    <xsl:param name="items" as="xs:string*"/>
    <xsl:if test="exists($items)">
      <ft:column title="{$title}"><xsl:for-each select="$items"><ft:item><xsl:value-of select="."/></ft:item></xsl:for-each></ft:column>
    </xsl:if>
  </xsl:function>

  <!-- What stands below these observations, or below others within them, and is no observation: the mark under its name. -->
  <xsl:function name="ft:unplaced-columns" as="element(ft:column)*">
    <xsl:param name="of" as="element()*"/>
    <xsl:for-each select="($of, $of//entryRelationship/observation)[not(ancestor-or-self::observation/ft:denied(.) = true())]
        /entryRelationship/(act, procedure, supply, encounter, substanceAdministration, organizer, observationMedia, regionOfInterest)">
      <xsl:sequence select="ft:column(if (ft:denied(.)) then $ft:NONE else ft:name(code[1]), $ft:UNREADABLE)"/>
    </xsl:for-each>
  </xsl:function>

  <xsl:template name="ft:columns">
    <xsl:param name="heading" as="xs:string"/>
    <xsl:param name="columns" as="element(ft:column)*"/>
    <xsl:if test="$columns">
      <table>
        <thead>
          <tr><th colspan="{count($columns)}"><xsl:value-of select="$heading"/></th></tr>
          <tr><xsl:for-each select="$columns"><th><xsl:value-of select="@title"/></th></xsl:for-each></tr>
        </thead>
        <tbody>
          <tr><xsl:for-each select="$columns"><td><xsl:for-each select="ft:item"><div><xsl:value-of select="."/></div></xsl:for-each></td></xsl:for-each></tr>
        </tbody>
      </table>
    </xsl:if>
  </xsl:template>

  <!-- 395553001, presence of lymphovascular invasion. The words for its presence are the page's. An observation that only
       has a text says what the text says, and no more. -->
  <xsl:function name="ft:invasion" as="xs:string">
    <xsl:param name="o" as="element()"/>
    <xsl:variable name="text" select="ft:s($o/text)"/>
    <xsl:variable name="no" select="ft:is-no($o)"/>
    <xsl:variable name="said" as="xs:string*" select="distinct-values(
        if (exists(ft:no-answer($o))) then ft:no-answer($o)
        else if ($o/code/@nullFlavor) then $ft:NONE
        else if ($o/value) then $o/value ! (
            if (@value = ('true', '1', 'false', '0')) then (if ($no = (@value = ('false', '0'))) then 'esineb lümfovaskulaarne invasioon' else 'ei esine')
            else if (@nullFlavor and ft:value(.) = $ft:NONE) then $ft:NONE
            else if ($no) then $ft:UNREADABLE else ft:value(.))
        else if ($no) then 'ei esine'
        else if ($o/@negationInd or $text = '') then 'esineb lümfovaskulaarne invasioon' else ())"/>
    <xsl:sequence select="ft:join((if ($said = 'ei esine' and $said = 'esineb lümfovaskulaarne invasioon') then $ft:UNREADABLE else $said, $text[empty(ft:no-answer($o))]), ', ')"/>
  </xsl:function>

  <!-- ===== Objective findings ===== -->

  <xsl:template name="ft:findings">
    <xsl:variable name="status" select="entry/observation[code/@code = '64049009']"/>
    <xsl:variable name="functions" select="entry/observation[code/@code = '364644000']"/>
    <xsl:variable name="indicators" select="entry/observation except ($status, $functions)"/>
    <xsl:if test="entry/(* except observation)"><xsl:call-template name="ft:title"/></xsl:if>
    <xsl:call-template name="ft:own-words"><xsl:with-param name="drawn" select="entry/observation"/></xsl:call-template>
    <xsl:if test="$status">
      <table>
        <thead>
          <tr><th colspan="3">Objektiivne leid</th></tr>
        </thead>
        <tbody>
          <xsl:for-each select="$status">
            <xsl:variable name="day" select="ft:day(effectiveTime/@value)"/>
            <xsl:variable name="denied" select="ft:denied(.)"/>
            <xsl:variable name="rows" select="count(entryRelationship/observation)"/>
            <tr><th>Kuupäev</th><th>Üldseisund</th><th>Üldseisundi kirjeldus</th></tr>
            <xsl:for-each select="entryRelationship/observation">
              <!-- The page's order of the systems, which is that of their codes as numbers. -->
              <xsl:sort select="(index-of(('363789004', '363820009', '363870007', '363926002', '363989006', '364048003', '364066008', '364108009',
                                           '364142000', '364178005', '364370007', '364388004', '364528001', '364550000', '364561008'), string(code[1]/@code)), 16)[1]"/>
              <tr>
                <xsl:call-template name="ft:spanning">
                  <xsl:with-param name="rows" select="$rows"/>
                  <xsl:with-param name="content" select="$day"/>
                </xsl:call-template>
                <td><xsl:value-of select="ft:title-of(.) || ft:mark(.)"/></td>
                <td>
                  <xsl:variable name="hidden" select="$denied or ft:denied(.)"/>
                  <xsl:if test="$hidden"><xsl:value-of select="$ft:UNREADABLE"/></xsl:if>
                  <xsl:for-each select="entryRelationship/observation[not($hidden)]"><xsl:call-template name="ft:detail"/></xsl:for-each>
                  <xsl:for-each select="value[not($hidden)]"><div><xsl:value-of select="ft:value(.)"/></div></xsl:for-each>
                  <xsl:for-each select="text[not($hidden)]"><div><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each>
                  <xsl:if test="not($hidden)"><xsl:call-template name="ft:below"><xsl:with-param name="drawn" select="entryRelationship/observation"/></xsl:call-template></xsl:if>
                </td>
              </tr>
            </xsl:for-each>
            <xsl:if test="$rows = 0">
              <tr><td><xsl:value-of select="$day"/></td><td/><td><xsl:if test="$denied"><xsl:value-of select="$ft:UNREADABLE"/></xsl:if><xsl:for-each select="value[not($denied)]"><div><xsl:value-of select="ft:value(.)"/></div></xsl:for-each><xsl:for-each select="text[not($denied)]"><xsl:apply-templates select="." mode="ft:inline"/></xsl:for-each></td></tr>
            </xsl:if>
            <!-- What the assessment itself says, beside its systems. -->
            <xsl:variable name="more">
              <xsl:for-each select="(value, text)[$rows gt 0 and not($denied)]"><div><xsl:value-of select="ft:held(.)"/></div></xsl:for-each>
              <xsl:call-template name="ft:below"><xsl:with-param name="drawn" select="entryRelationship/observation"/></xsl:call-template>
            </xsl:variable>
            <xsl:if test="$more/node()"><tr><td colspan="3"><xsl:sequence select="$more"/></td></tr></xsl:if>
          </xsl:for-each>
        </tbody>
      </table>
    </xsl:if>
    <xsl:if test="$indicators">
      <table>
        <thead>
          <tr><th colspan="4">Antropomeetrilised näitajad</th></tr>
          <tr><th>Kuupäev</th><th>Antropomeetrilised näitajad</th><th>Tulem</th><th>Kirjeldus</th></tr>
        </thead>
        <tbody>
          <xsl:for-each select="$indicators">
            <!-- Likewise. -->
            <xsl:sort select="(index-of(('50373000', '60621009', '276361009', '363809009', '420236003'), string(code[1]/@code)), 6)[1]"/>
            <tr>
              <td><xsl:value-of select="ft:day(effectiveTime/@value)"/></td>
              <td><xsl:value-of select="ft:title-of(.)"/></td>
              <td>
                <xsl:if test="ft:denied(.)"><xsl:value-of select="$ft:UNREADABLE"/></xsl:if>
                <xsl:for-each select="value[not(ft:denied(..))]"><div><xsl:call-template name="ft:measure"/></div></xsl:for-each>
              </td>
              <td>
                <xsl:if test="code/qualifier/value"><div>Vanusegrupp <xsl:value-of select="ft:names(code/qualifier/value)"/></div></xsl:if>
                <xsl:for-each select="text[not(ft:denied(..))]"><div><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each>
                <xsl:call-template name="ft:below"/>
              </td>
            </tr>
          </xsl:for-each>
        </tbody>
      </table>
    </xsl:if>
    <xsl:if test="$functions">
      <table>
        <thead>
          <tr><th colspan="4">Funktsioonide hindamine</th></tr>
          <tr><th>Kuupäev</th><th>Funktsioonide hindamine</th><th>Hinnangu kirjeldus</th><th>Abivahend(-id)</th></tr>
        </thead>
        <tbody>
          <xsl:for-each select="$functions">
            <xsl:variable name="day" select="ft:day(effectiveTime/@value)"/>
            <xsl:variable name="denied" select="ft:denied(.)"/>
            <xsl:variable name="rows" select="count(entryRelationship/observation)"/>
            <xsl:if test="$rows = 0">
              <tr>
                <td><xsl:value-of select="$day"/></td><td><xsl:value-of select="ft:title-of(.)"/></td>
                <td><xsl:value-of select="if ($denied) then $ft:UNREADABLE else ft:results(.)" separator=", "/></td><td/>
              </tr>
            </xsl:if>
            <xsl:for-each select="entryRelationship/observation">
              <tr>
                <xsl:call-template name="ft:spanning">
                  <xsl:with-param name="rows" select="$rows"/>
                  <xsl:with-param name="content" select="$day"/>
                </xsl:call-template>
                <td><xsl:value-of select="ft:title-of(.) || ft:mark(.)"/></td>
                <td>
                  <xsl:variable name="hidden" select="$denied or ft:denied(.)"/>
                  <xsl:if test="$hidden"><xsl:value-of select="$ft:UNREADABLE"/></xsl:if>
                  <xsl:for-each select="value[not($hidden)]"><div><xsl:value-of select="ft:value(.)"/></div></xsl:for-each>
                  <xsl:for-each select="text[not($hidden)]"><div><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each>
                  <xsl:if test="not($hidden)"><xsl:call-template name="ft:below"><xsl:with-param name="drawn" select="entryRelationship/supply"/></xsl:call-template></xsl:if>
                </td>
                <td>
                  <xsl:for-each select="entryRelationship/supply[$denied or ft:denied((.., ../..)/self::observation) or ft:denied(.)]"><div><xsl:value-of select="$ft:UNREADABLE"/></div></xsl:for-each>
                  <xsl:for-each select="entryRelationship/supply[not($denied or ft:denied((.., ../..)/self::observation) or ft:denied(.))]">
                    <div>
                      <xsl:for-each select="code[@code or @displayName]"><xsl:value-of select="ft:diagnosis-text(.)"/>: </xsl:for-each>
                      <xsl:for-each select="text"><xsl:apply-templates select="." mode="ft:inline"/></xsl:for-each>
                    </div>
                    <xsl:call-template name="ft:below"/>
                  </xsl:for-each>
                </td>
              </tr>
            </xsl:for-each>
            <!-- What the assessment itself says, beside its systems. -->
            <xsl:variable name="more">
              <xsl:for-each select="(value, text)[$rows gt 0 and not($denied)]"><div><xsl:value-of select="ft:held(.)"/></div></xsl:for-each>
              <xsl:call-template name="ft:below"><xsl:with-param name="drawn" select="entryRelationship/observation"/></xsl:call-template>
            </xsl:variable>
            <xsl:if test="$more/node()"><tr><td colspan="4"><xsl:sequence select="$more"/></td></tr></xsl:if>
          </xsl:for-each>
        </tbody>
      </table>
    </xsl:if>
  </xsl:template>

  <xsl:function name="ft:mark" as="xs:string">
    <xsl:param name="o" as="element()"/>
    <xsl:sequence select="if ($o/interpretationCode/@code = 'FINDING' and not(ft:denied($o))) then $fl:abnormal-marker else ''"/>
  </xsl:function>

  <!-- What stands below an entry and has no place of its own on the page: a line for each observation, a mark for the rest. -->
  <xsl:template name="ft:below">
    <xsl:param name="drawn" as="element()*"/>
    <!-- Also below an entry that the document denies: there it says why. -->
    <xsl:param name="always" as="xs:boolean" select="false()"/>
    <xsl:if test="$always or not(ft:denied(.))">
      <xsl:for-each select="entryRelationship/(observation, act, procedure, supply, encounter, substanceAdministration, organizer, observationMedia, regionOfInterest) except $drawn">
        <xsl:choose>
          <xsl:when test="self::observation"><xsl:call-template name="ft:detail"/></xsl:when>
          <xsl:otherwise><div><xsl:value-of select="ft:unplaced(.)"/></div></xsl:otherwise>
        </xsl:choose>
      </xsl:for-each>
    </xsl:if>
  </xsl:template>

  <!-- The same after the text of the entry, for one whose text has no place of its own either. -->
  <xsl:template name="ft:more">
    <xsl:param name="drawn" as="element()*"/>
    <xsl:param name="always" as="xs:boolean" select="false()"/>
    <xsl:for-each select="text[$always or not(ft:denied(..))][ft:said(.)]"><div><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each>
    <xsl:call-template name="ft:below"><xsl:with-param name="drawn" select="$drawn"/><xsl:with-param name="always" select="$always"/></xsl:call-template>
  </xsl:template>

  <!-- The same for an observation of which only the value stands on the page; ft:other-said has the text of one without. -->
  <xsl:template name="ft:rest-of">
    <xsl:param name="drawn" as="element()*"/>
    <xsl:choose>
      <xsl:when test="value"><xsl:call-template name="ft:more"><xsl:with-param name="drawn" select="$drawn"/></xsl:call-template></xsl:when>
      <xsl:otherwise><xsl:call-template name="ft:below"><xsl:with-param name="drawn" select="$drawn"/></xsl:call-template></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- The same below a prescription or a certificate: a diagnosis has its value there, and ft:other-said both value and text of the others. -->
  <xsl:template name="ft:rest-of-one">
    <xsl:choose>
      <xsl:when test="code/@code = 'DGN'"><xsl:call-template name="ft:rest-of"/></xsl:when>
      <xsl:otherwise><xsl:call-template name="ft:below"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- The mark for an entry that has no place on the page, after its name; what is denied has no name. -->
  <xsl:function name="ft:unplaced" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:variable name="name" select="ft:name($e/code[1])"/>
    <xsl:sequence select="(if (ft:denied($e) or $name = $ft:NONE) then '' else $name || ': ') || $ft:UNREADABLE"/>
  </xsl:function>

  <!-- One line of a system's finding: "name, site: value" (no site that the name already has), or a name with its own lines below it (blood pressure). -->
  <xsl:template name="ft:detail">
    <xsl:variable name="named" select="ft:join((ft:name(code[1]) || ft:mark(.),
                                                 targetSiteCode[not(contains(lower-case(ft:name(../code[1])), lower-case(ft:name(.))))] ! ft:name(.)), ', ')"/>
    <xsl:variable name="question" select="code/@code = $ft:FINDINGS"/>
    <!-- What stands in place of what it says. -->
    <xsl:variable name="instead" as="xs:string?" select="if ($question) then ft:no-answer(.) else $ft:UNREADABLE[ft:denied(current())]"/>
    <xsl:variable name="said" as="xs:string*">
      <!-- Snoring, tiredness, breathing stops, retrognathia: the answer is the negation, and one without it is undetermined. -->
      <xsl:if test="$question and empty($instead)">
        <xsl:sequence select="if (ft:is-no(.)) then 'Ei' else if (@negationInd) then 'Jah' else 'Määramata'"/>
      </xsl:if>
      <xsl:sequence select="$instead, value[empty($instead)] ! ft:value(.)"/>
    </xsl:variable>
    <xsl:variable name="below" select="entryRelationship/observation"/>
    <div>
      <xsl:value-of select="(if (exists($instead) and not($question)) then '' else $named || (if (exists($said) or text or empty($below)) then ': ' else '')) || string-join($said, ', ')"/>
      <xsl:if test="exists($said) and text and empty($instead)">, </xsl:if>
      <xsl:for-each select="text[empty($instead)]"><xsl:apply-templates select="." mode="ft:inline"/></xsl:for-each>
    </div>
    <xsl:for-each select="$below[empty($instead)]"><xsl:call-template name="ft:detail"/></xsl:for-each>
    <!-- Also below an answer that is no. -->
    <xsl:if test="empty($instead)"><xsl:call-template name="ft:below"><xsl:with-param name="drawn" select="$below"/><xsl:with-param name="always" select="true()"/></xsl:call-template></xsl:if>
  </xsl:template>

  <!-- ===== Ambulance, bookings and referrals ===== -->

  <xsl:template name="ft:ambulance">
    <xsl:param name="s" as="element()*"/>
    <xsl:if test="$s/entry/observation">
      <div>
        <hr/>
        <h2>Kiirabikaardid</h2>
        <table>
          <thead><tr><th>Kuupäev</th><th>Põhidiagnoos</th><th>Prioriteet</th><th>Visiidi tulemus</th><th>Viide</th></tr></thead>
          <tbody>
            <xsl:for-each select="$s/entry/observation">
              <xsl:variable name="assessed" select="entryRelationship/observation"/>
              <xsl:variable name="priority" select="$assessed/value[@codeSystem = $ft:EE || '1.216.1']"/>
              <xsl:variable name="result" select="$assessed/value[@codeSystem = $ft:EE || '1.215.1']"/>
              <xsl:variable name="handed" as="element()*">
                <xsl:perform-sort select="$assessed/entryRelationship/act">
                  <xsl:sort select="string(effectiveTime[1]/@value)" order="descending" collation="http://www.w3.org/2005/xpath-functions/collation/codepoint"/>
                </xsl:perform-sort>
              </xsl:variable>
              <tr>
                <td><xsl:value-of select="ft:day(effectiveTime/@value)"/></td>
                <td>
                  <xsl:call-template name="ft:diagnoses-of"/>
                  <xsl:call-template name="ft:more"><xsl:with-param name="drawn" select="$assessed"/></xsl:call-template>
                </td>
                <td><xsl:value-of select="if ($priority) then $priority ! ft:coded(.) else '-'" separator=", "/></td>
                <td>
                  <xsl:for-each select="$result"><div><xsl:value-of select="ft:held(.)"/></div></xsl:for-each>
                  <xsl:for-each select="distinct-values($handed ! (if (ft:denied(.)) then $ft:UNREADABLE else performer/assignedEntity/representedOrganization ! (asOrganizationPartOf/wholeOrganization/name, name)[1] ! ft:s(.)))[. != '']">
                    <div><xsl:value-of select="."/></div>
                  </xsl:for-each>
                  <xsl:for-each select="$assessed/value except ($priority, $result)"><div><xsl:value-of select="ft:name((../interpretationCode, ../code)[1])[not(ft:denied(current()/..))] ! (. || ': ') || ft:held(.)"/></div></xsl:for-each>
                  <xsl:for-each select="$assessed[not(value)][text or ft:denied(.)]"><div><xsl:value-of select="ft:other-said(.)"/></div></xsl:for-each>
                  <xsl:for-each select="$assessed"><xsl:call-template name="ft:rest-of"><xsl:with-param name="drawn" select="$handed"/></xsl:call-template></xsl:for-each>
                  <!-- Its name, when it says more than to whom the patient was handed over, and the words when it says nothing. -->
                  <xsl:for-each select="$handed">
                    <xsl:variable name="silent" select="not(ft:said(text) or performer/assignedEntity/representedOrganization)"/>
                    <xsl:if test="not(ft:denied(.)) and ($silent or ft:said(text))"><div><xsl:value-of select="if ($silent) then ft:unplaced(.) else ft:name(code[1])[. != $ft:NONE]"/></div></xsl:if>
                    <xsl:call-template name="ft:more"/>
                  </xsl:for-each>
                </td>
                <td><xsl:value-of select="ft:source(.)"/></td>
              </tr>
            </xsl:for-each>
          </tbody>
        </table>
      </div>
    </xsl:if>
  </xsl:template>

  <xsl:template name="ft:bookings">
    <xsl:param name="bookings" as="element()*"/>
    <xsl:param name="referrals" as="element()*"/>
    <!-- Sections with something that stands below the tables: none is said to be missing. -->
    <xsl:param name="left" as="xs:string*"/>
    <xsl:if test="$bookings or $referrals">
      <div>
        <hr/>
        <h2>Broneeringud ja saatekirjad</h2>
        <xsl:choose>
          <xsl:when test="$bookings">
            <table>
              <caption><b>Broneeringud</b></caption>
              <thead><tr><th>Teenus</th><th>Tervishoiuasutus</th><th>Arst</th><th>Vastuvõtuaeg</th><th>Juhis ettevalmistuseks</th><th>Viide</th></tr></thead>
              <tbody>
                <xsl:for-each select="$bookings">
                  <tr>
                    <xsl:call-template name="ft:service"/>
                    <td><xsl:value-of select="effectiveTime/(@value, low/@value)[1] ! ft:minute(.)" separator=", "/></td>
                    <td><xsl:if test="(value, text) and (ft:denied(.) or ft:stopped(.))"><xsl:value-of select="$ft:UNREADABLE"/></xsl:if><xsl:for-each select="(value, text)[not(ft:denied(..) or ft:stopped(..))]"><div><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each></td>
                    <td><xsl:if test="reference/externalDocument/id/@extension">Saatekiri</xsl:if></td>
                  </tr>
                </xsl:for-each>
              </tbody>
            </table>
          </xsl:when>
          <xsl:when test="not($left = 'BKG')"><p><b>Broneeringud puuduvad</b></p></xsl:when>
        </xsl:choose>
        <xsl:choose>
          <xsl:when test="$referrals">
            <table>
              <caption><b>Saatekirjad</b></caption>
              <thead><tr><th>Teenus</th><th>Tervishoiuasutus</th><th>Arst</th><th>Kehtivuse periood</th><th>Suunamise põhjus</th><th>Viide</th></tr></thead>
              <tbody>
                <xsl:for-each select="$referrals">
                  <tr>
                    <xsl:call-template name="ft:service"/>
                    <td><xsl:value-of select="ft:period(effectiveTime)"/></td>
                    <td><xsl:if test="(value, text) and (ft:denied(.) or ft:stopped(.))"><xsl:value-of select="$ft:UNREADABLE"/></xsl:if><xsl:for-each select="(text, value[ft:value(.) != ''])[not(ft:denied(..) or ft:stopped(..))]"><div><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each></td>
                    <td><xsl:value-of select="ft:source(.)"/></td>
                  </tr>
                </xsl:for-each>
              </tbody>
            </table>
          </xsl:when>
          <xsl:when test="not($left = 'REF')"><p><b>Saatekirjad puuduvad</b></p></xsl:when>
        </xsl:choose>
      </div>
    </xsl:if>
  </xsl:template>

  <xsl:template name="ft:service">
    <xsl:variable name="by" select="author/assignedAuthor"/>
    <!-- One that was broken off, held or suspended does not take place as it stands. A medicine that was stopped was taken, and
         stays. -->
    <td><xsl:value-of select="if (ft:stopped(.)) then $ft:UNREADABLE else ft:title-of(.)"/><xsl:call-template name="ft:below"/></td>
    <td><xsl:value-of select="$by/representedOrganization/name ! ft:s(.)" separator=", "/></td>
    <td><xsl:value-of select="$by/assignedPerson/name ! ft:person(.)" separator=", "/></td>
  </xsl:template>

  <!-- ===== Measurements, risks, incapacity, doctors ===== -->

  <!-- Weight, height, body mass index, waist, neck: the page's columns. -->
  <xsl:variable name="ft:MEASURES" as="xs:string*" select="'363809009', '50373000', '60621009', '276361009', '420236003'"/>

  <xsl:template name="ft:measurements">
    <xsl:param name="s" as="element()*"/>
    <xsl:variable name="all" select="$s/entry/observation"/>
    <xsl:if test="$all">
      <div>
        <hr/>
        <h2>Antropomeetrilised näitajad</h2>
        <table>
          <thead><tr><th>Kuupäev</th><th>Kehakaal</th><th>Pikkus</th><th>Kehamassiindeks</th><th>Vööümbermõõt</th><th>Kaelaümbermõõt</th></tr></thead>
          <tbody>
            <!-- A script keeps names that are whole numbers in numeric order, before all others: days ascend, then times
                 as the document has them. -->
            <xsl:for-each-group select="$all" group-by="string(effectiveTime[1]/@value)">
              <xsl:sort select="if (matches(current-grouping-key(), '^[1-9]\d{0,8}$')) then xs:integer(current-grouping-key()) else 9999999999" data-type="number"/>
              <xsl:variable name="day" select="ft:day(current-grouping-key())"/>
              <xsl:variable name="known" select="current-group()[code/@code = $ft:MEASURES]"/>
              <xsl:if test="$known">
                <tr>
                  <td><xsl:value-of select="$day"/></td>
                  <xsl:for-each select="$ft:MEASURES">
                    <td>
                      <xsl:for-each select="$known[code/@code = current()]">
                        <xsl:if test="position() gt 1">, </xsl:if>
                        <xsl:call-template name="ft:measures"/>
                        <xsl:if test="ft:s(text) != '' and not(ft:denied(.))"> (<xsl:apply-templates select="text" mode="ft:inline"/>)</xsl:if>
<xsl:call-template name="ft:below"/>
                      </xsl:for-each>
                    </td>
                  </xsl:for-each>
                </tr>
              </xsl:if>
              <xsl:for-each select="current-group() except $known">
                <tr>
                  <td><xsl:value-of select="$day"/></td>
                  <td colspan="5">
                    <xsl:value-of select="ft:name(code[1])[not(ft:denied(current()))] ! (. || ': ')"/><xsl:call-template name="ft:measures"/>
                    <xsl:if test="ft:s(text) != '' and not(ft:denied(.))"> (<xsl:apply-templates select="text" mode="ft:inline"/>)</xsl:if>
<xsl:call-template name="ft:below"/>
                  </td>
                </tr>
              </xsl:for-each>
            </xsl:for-each-group>
          </tbody>
        </table>
      </div>
    </xsl:if>
  </xsl:template>

  <xsl:template name="ft:measures">
    <xsl:if test="ft:denied(.)"><xsl:value-of select="$ft:UNREADABLE"/></xsl:if>
    <xsl:for-each select="value[not(ft:denied(..))]"><xsl:if test="position() gt 1">, </xsl:if><xsl:call-template name="ft:measure"/></xsl:for-each>
  </xsl:template>

  <!-- A measured value. The body mass index is given as a weight and an area, and the page divides them. -->
  <xsl:template name="ft:measure">
    <xsl:variable name="top" select="numerator/@value"/>
    <xsl:variable name="bottom" select="denominator/@value"/>
    <xsl:choose>
      <xsl:when test="not(numerator)"><xsl:value-of select="ft:value(.)"/></xsl:when>
      <xsl:when test="not(../code/@code = '60621009')"><xsl:value-of select="ft:value(.)"/></xsl:when>
      <xsl:when test="$top castable as xs:decimal and $bottom castable as xs:decimal and number($bottom) gt 0">
        <xsl:value-of select="format-number(round(xs:decimal($top) div xs:decimal($bottom), 2), '0.00') || ' ' || numerator/@unit"/>/m<sup>2</sup>
      </xsl:when>
      <xsl:otherwise><xsl:value-of select="$ft:UNREADABLE"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template name="ft:risks">
    <xsl:param name="s" as="element()*"/>
    <xsl:variable name="declarations" select="$s/entry/observation"/>
    <xsl:if test="$declarations">
      <div>
        <hr/>
        <h2>Terviseriskid</h2>
        <xsl:for-each select="$declarations">
          <xsl:variable name="denied" select="ft:denied(.)"/>
          <p><b>Tervisedeklaratsiooni kuupäev: </b><xsl:value-of select="ft:day(effectiveTime/@value)"/></p>
          <!-- One without questions says what it has itself. -->
          <xsl:if test="value or text or not(entryRelationship/observation)">
            <p><xsl:value-of select="if ($denied) then $ft:UNREADABLE else ft:results(.)" separator=", "/></p>
          </xsl:if>
          <xsl:if test="entryRelationship/observation"><table>
            <thead><tr><th>Terviserisk</th><th>Vastus</th><th>Täpsustus</th><th>Vastus</th></tr></thead>
            <tbody>
              <xsl:for-each select="entryRelationship/observation">
                <xsl:variable name="risk" select="."/>
                <xsl:variable name="details" select=".//entryRelationship/observation"/>
                <xsl:for-each select="if ($details) then $details else .">
                  <tr>
                    <xsl:call-template name="ft:spanning">
                      <xsl:with-param name="rows" select="count($details)"/>
                      <xsl:with-param name="content" select="ft:title-of($risk)"/>
                    </xsl:call-template>
                    <xsl:call-template name="ft:spanning">
                      <xsl:with-param name="rows" select="count($details)"/>
                      <xsl:with-param name="content">
                        <xsl:value-of select="if ($denied or ft:denied($risk)) then $ft:UNREADABLE else ft:yes-no($risk/value)"/>
                        <xsl:for-each select="$risk[not($denied)]"><xsl:call-template name="ft:more"><xsl:with-param name="drawn" select="entryRelationship/observation"/></xsl:call-template></xsl:for-each>
                      </xsl:with-param>
                    </xsl:call-template>
                    <xsl:choose>
                      <xsl:when test="$details">
                        <td><xsl:value-of select="ft:title-of(.)"/></td>
                        <!-- A number without its unit, as on the page: the question names what is counted. -->
                        <td><xsl:value-of select="if ($denied or ft:denied($risk) or ft:denied(.)) then $ft:UNREADABLE else if (value/@value = ('true', 'false')) then ft:yes-no(value) else if (value/@value) then value/@value else if (value) then value ! ft:value(.) else $ft:NONE" separator=", "/>
                          <xsl:if test="not($denied or ft:denied($risk))"><xsl:call-template name="ft:more"><xsl:with-param name="drawn" select="entryRelationship/observation"/></xsl:call-template></xsl:if></td>
                      </xsl:when>
                      <xsl:otherwise><td/><td/></xsl:otherwise>
                    </xsl:choose>
                  </tr>
                </xsl:for-each>
              </xsl:for-each>
            </tbody>
          </table></xsl:if>
          <xsl:call-template name="ft:below"><xsl:with-param name="drawn" select="entryRelationship/observation"/></xsl:call-template>
        </xsl:for-each>
      </div>
    </xsl:if>
  </xsl:template>

  <xsl:function name="ft:yes-no" as="xs:string">
    <xsl:param name="v" as="element()*"/>
    <xsl:sequence select="if (count($v) gt 1) then string-join(distinct-values($v ! ft:yes-no(.)), ', ')
                          else if ($v/@value = ('true', '1')) then 'Jah' else if ($v/@value = ('false', '0')) then 'Ei'
                          else if (empty($v) or $v/@nullFlavor or empty($v/(@value, @code, @displayName, node()))) then $ft:NONE else $ft:UNREADABLE"/>
  </xsl:function>

  <xsl:template name="ft:incapacity">
    <xsl:param name="s" as="element()*"/>
    <xsl:if test="$s/entry/act">
      <div>
        <hr/>
        <h2>Töövõimetuslehed</h2>
        <table>
          <thead><tr><th>TVL alguskuupäev</th><th>TVL lõpukuupäev</th><th>Põhihaiguse diagnoos</th><th>Arst ja asutus</th></tr></thead>
          <tbody>
            <xsl:for-each select="$s/entry/act">
              <xsl:variable name="act" select="."/>
              <xsl:variable name="periods" select="entryRelationship/act/effectiveTime"/>
              <xsl:for-each select="if ($periods) then $periods else .">
                <xsl:variable name="first" select="position() = 1"/>
                <tr>
                  <td><xsl:value-of select="if (ft:denied(($act, self::effectiveTime/..))) then $ft:UNREADABLE else ft:day(self::effectiveTime/low/@value)"/></td>
                  <td><xsl:value-of select="if (ft:denied(($act, self::effectiveTime/..))) then $ft:UNREADABLE else ft:day(self::effectiveTime/high/@value)"/>
                    <xsl:for-each select="self::effectiveTime[not(ft:denied($act))]/.."><xsl:call-template name="ft:more"/></xsl:for-each></td>
                  <td><xsl:value-of select="$act/entryRelationship/observation[code/@code = 'DGN']/value ! (ft:diagnosis-of(.) || (if (not(../interpretationCode) or ../interpretationCode/@code = 'MAIN') then '' else ' (' || string-join(../interpretationCode ! ft:name(.), ', ') || ')')),
                      $act/entryRelationship/observation[not(code/@code = 'DGN' and value)] ! ft:other-said(.)" separator=", "/>
                    <xsl:for-each select="$act[$first]">
                      <xsl:for-each select="entryRelationship/observation[not(ft:denied($act))]"><xsl:call-template name="ft:rest-of-one"/></xsl:for-each>
                      <!-- An act with a time is a period of the certificate and has a row. -->
                      <xsl:call-template name="ft:more"><xsl:with-param name="drawn" select="entryRelationship/(act[effectiveTime], observation)"/></xsl:call-template>
                    </xsl:for-each></td>
                  <td><xsl:value-of select="ft:join($act/author/assignedAuthor/(ft:person(assignedPerson/name), representedOrganization/name ! ft:s(.)), ', ')"/></td>
                </tr>
              </xsl:for-each>
            </xsl:for-each>
          </tbody>
        </table>
      </div>
    </xsl:if>
  </xsl:template>

  <xsl:template name="ft:doctors">
    <xsl:param name="s" as="element()*"/>
    <xsl:variable name="all" select="$s/entry/encounter/author/assignedAuthor"/>
    <xsl:if test="$all">
      <div>
        <hr/>
        <h2>Arstid</h2>
        <table>
          <thead><tr><th>Nimi</th><th>Eriala</th><th>Tervishoiuasutuse nimi</th><th>Kontaktandmed</th></tr></thead>
          <tbody>
            <xsl:for-each select="$all">
              <tr>
                <td><xsl:value-of select="if (ft:denied(../..)) then $ft:UNREADABLE else ft:person(assignedPerson/name)"/></td>
                <td><xsl:value-of select="ft:profession(.)"/></td>
                <td><xsl:value-of select="representedOrganization/name ! ft:s(.)" separator=", "/></td>
                <td><xsl:value-of select="(telecom, representedOrganization/telecom)/@value[starts-with(., 'tel:')]" separator=", "/>
                  <xsl:for-each select="..[not(preceding-sibling::author)]/.."><xsl:call-template name="ft:more"/></xsl:for-each></td>
              </tr>
            </xsl:for-each>
          </tbody>
        </table>
      </div>
    </xsl:if>
  </xsl:template>

  <!-- ===== Values ===== -->

  <!-- A text as one line, or nothing. A no-break space stays: the page deletes it, and "10 20" would read 1020. -->
  <xsl:function name="ft:s" as="xs:string">
    <xsl:param name="set" as="element()*"/>
    <xsl:sequence select="normalize-space(string-join($set, ' '))"/>
  </xsl:function>

  <xsl:function name="ft:or-none" as="xs:string">
    <xsl:param name="text" as="xs:string?"/>
    <xsl:sequence select="if (normalize-space($text) = '') then $ft:NONE else $text"/>
  </xsl:function>

  <xsl:function name="ft:join" as="xs:string">
    <xsl:param name="parts" as="xs:string*"/>
    <xsl:param name="separator" as="xs:string"/>
    <xsl:sequence select="string-join($parts[normalize-space(.) != ''], $separator)"/>
  </xsl:function>

  <!-- What a code is called; without a name its own text, else the code itself. -->
  <xsl:function name="ft:name" as="xs:string">
    <xsl:param name="code" as="element()?"/>
    <xsl:sequence select="($code/@displayName/string(), $code/*:originalText/ft:s(.), $code/@code/string(), $ft:NONE)[normalize-space(.) != ''][1]"/>
  </xsl:function>

  <!-- Further codes of an entry, or the mark in place of those that the document denies or has cancelled. -->
  <xsl:function name="ft:names" as="xs:string">
    <xsl:param name="codes" as="element()*"/>
    <xsl:sequence select="if (exists($codes) and ft:denied($codes[1])) then $ft:UNREADABLE else string-join($codes ! ft:name(.), ', ')"/>
  </xsl:function>

  <!-- The name of an entry, or the mark in place of one that the document denies or has cancelled. -->
  <xsl:function name="ft:title-of" as="xs:string">
    <xsl:param name="e" as="element()"/>
    <xsl:sequence select="if (ft:denied($e)) then $ft:UNREADABLE else ft:name($e/code[1])"/>
  </xsl:function>

  <!--
    Whether any of these entries is no fact: denied, cancelled, not known or, a vaccination, not given. The renderer decides
    that for every page and writes it on the entry as the attribute verdict (HTML policy rule 32). What stands within such an
    entry goes with it, but for two: the page answers some questions with "no" and shows what is said below them, and a
    vaccination that was not given says there why.
  -->
  <xsl:function name="ft:denied" as="xs:boolean">
    <xsl:param name="e" as="element()*"/>
    <xsl:sequence select="exists($e/@forge:verdict) or exists($e/ancestor::*[@forge:verdict][not(ft:is-no(.) or ancestor::section[1]/code/@code = 'IMM')])"/>
  </xsl:function>

  <!-- The questions that the page answers from the negation: a dose by the time of the day, four findings, and the invasion of a tumour. -->
  <xsl:variable name="ft:FINDINGS" as="xs:string*" select="'SNOR', 'TIRED', 'BRHALTS', 'VMR'"/>
  <xsl:function name="ft:is-question" as="xs:boolean">
    <xsl:param name="o" as="element()"/>
    <xsl:sequence select="exists($o[self::observation][code/@code = ($ft:FINDINGS, '395553001')]
        | $o[self::act][parent::entryRelationship/parent::substanceAdministration/parent::entryRelationship/parent::encounter][not(code/qualifier/value/@code = '103335007')])"/>
  </xsl:function>
  <xsl:function name="ft:is-no" as="xs:boolean">
    <xsl:param name="o" as="element()"/>
    <xsl:sequence select="ft:is-question($o) and $o/@negationInd = 'true' and empty(ft:no-answer($o))"/>
  </xsl:function>

  <!-- What stands in place of the answer to such a question: the mark when it is cancelled, denied as a part of the entry above it
       or answered neither with yes nor with no; that nothing is recorded when the document says so; else nothing. -->
  <xsl:function name="ft:no-answer" as="xs:string?">
    <xsl:param name="o" as="element()"/>
    <xsl:sequence select="
        if (ft:status($o) = ('cancelled', 'nullified')
            or $o/parent::*[self::entry or self::entryRelationship or self::component]/@negationInd[not(normalize-space(.) = ('false', '0'))]
            or $o/@negationInd[not(. = 'true' or normalize-space(.) = ('false', '0'))]
            or $o/ancestor::*[self::act or self::observation or self::substanceAdministration or self::encounter][1][ft:denied(.) and not(ft:is-no(.))]) then $ft:UNREADABLE
        else if (normalize-space($o/@nullFlavor)) then $ft:NONE else ()"/>
  </xsl:function>

  <xsl:function name="ft:status" as="xs:string*">
    <xsl:param name="e" as="element()*"/>
    <xsl:sequence select="$e/fs:status(.)"/>
  </xsl:function>

  <!-- A booking, a referral or the next vaccination that does not take place as it stands. -->
  <xsl:function name="ft:stopped" as="xs:boolean">
    <xsl:param name="e" as="element()*"/>
    <xsl:sequence select="ft:status($e) = ('aborted', 'held', 'suspended')"/>
  </xsl:function>

  <xsl:function name="ft:person" as="xs:string">
    <xsl:param name="name" as="element()*"/>
    <xsl:sequence select="if (count($name) gt 1) then ft:join(distinct-values($name ! ft:person(.)), ', ') else if ($name/(given, family)) then ft:join(($name/given, $name/family) ! ft:s(.), ' ') else ft:s($name)"/>
  </xsl:function>

  <xsl:function name="ft:profession" as="xs:string">
    <xsl:param name="by" as="element()*"/>
    <xsl:sequence select="ft:join($by/ext:asLicencedEntity/ext:id/@assigningAuthorityName/string(), ', ')"/>
  </xsl:function>

  <!-- The kind of document an entry was taken from. -->
  <xsl:function name="ft:source" as="xs:string">
    <xsl:param name="e" as="element()*"/>
    <xsl:sequence select="string-join($e/reference/externalDocument/code ! ft:name(.), ', ')"/>
  </xsl:function>

  <!-- The name of a diagnosis; one without a code or a name says what it says, such as a text. -->
  <xsl:function name="ft:diagnosis-name" as="xs:string">
    <xsl:param name="v" as="element()"/>
    <xsl:sequence select="if ($v/(@code, @displayName, *:originalText)[normalize-space(.)]) then ft:name($v) else ft:value($v)"/>
  </xsl:function>

  <xsl:function name="ft:diagnosis-text" as="xs:string">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="if (empty($v)) then '' else if ($v/@code[normalize-space(.)] and ft:diagnosis-name($v) != $v/@code) then $v/@code || ' - ' || ft:diagnosis-name($v) else ft:diagnosis-name($v)"/>
  </xsl:function>

  <!-- A diagnosis in a line, or the mark in place of one that the document denies. -->
  <xsl:function name="ft:diagnosis-of" as="xs:string">
    <xsl:param name="v" as="element()"/>
    <xsl:sequence select="if (ft:denied($v/..)) then $ft:UNREADABLE else ft:diagnosis-text($v)"/>
  </xsl:function>

  <!-- The diagnoses of an entry, each with the doctor's own words for it. -->
  <xsl:template name="ft:diagnoses-of">
    <xsl:choose>
      <xsl:when test="ft:denied(.)"><xsl:value-of select="$ft:UNREADABLE"/></xsl:when>
      <xsl:when test="not(value)"><xsl:value-of select="$ft:NONE"/></xsl:when>
      <xsl:otherwise>
        <xsl:for-each select="value">
          <div><xsl:call-template name="ft:diagnosis"><xsl:with-param name="v" select="."/></xsl:call-template></div>
          <xsl:if test="@displayName and ft:s(originalText) != '' and ft:s(originalText) != @displayName"><div><xsl:value-of select="ft:s(originalText)"/></div></xsl:if>
        </xsl:for-each>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template name="ft:diagnosis">
    <xsl:param name="v" as="element()?"/>
    <xsl:for-each select="$v">
      <xsl:choose>
        <xsl:when test="@code[normalize-space(.)] and ft:diagnosis-name(.) != @code"><b><xsl:value-of select="@code"/> - </b><xsl:value-of select="ft:diagnosis-name(.)"/></xsl:when>
        <xsl:otherwise><xsl:value-of select="ft:diagnosis-name(.)"/></xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
    <xsl:if test="empty($v)"><xsl:value-of select="$ft:NONE"/></xsl:if>
  </xsl:template>

  <xsl:function name="ft:quantity" as="xs:string">
    <xsl:param name="q" as="element()?"/>
    <xsl:sequence select="if (empty($q)) then '' else if ($q/@value) then ft:join(($q/@value/string(), $q/@unit[. != '1']/string()), ' ') else ft:value($q)"/>
  </xsl:function>

  <!-- Any value as text: its name, its number with the unit, a range, a ratio or its words. -->
  <xsl:function name="ft:value" as="xs:string">
    <xsl:param name="v" as="element()"/>
    <xsl:sequence select="
        if ($v/@displayName[normalize-space(.) != '']) then string($v/@displayName)
        else if ($v/@value) then ft:quantity($v)
        else if ($v/numerator/@value and $v/denominator/@value) then ft:quantity($v/numerator) || ' / ' || ft:quantity($v/denominator)
        else if ($v/low/@value or $v/high/@value) then
            (if ($v/low/@value and $v/high/@value) then ft:quantity($v/low) || ' - ' || ft:quantity($v/high)
             else if ($v/low/@value) then '>=' || ft:quantity($v/low) else '&lt;=' || ft:quantity($v/high))
        else if (ft:s($v) != '') then ft:s($v)
        else if ($v/@code) then string($v/@code)
        else if ($v/@nullFlavor or empty($v/*)) then $ft:NONE
        else $ft:UNREADABLE"/>
  </xsl:function>

  <!-- A value, or the mark in place of one that the document denies or has cancelled. -->
  <xsl:function name="ft:held" as="xs:string">
    <xsl:param name="v" as="element()"/>
    <xsl:sequence select="if (ft:denied($v/..)) then $ft:UNREADABLE else ft:value($v)"/>
  </xsl:function>

  <xsl:function name="ft:coded" as="xs:string">
    <xsl:param name="v" as="element()"/>
    <xsl:sequence select="if (ft:denied($v/..)) then $ft:UNREADABLE else ($v/@code/string(), ft:value($v))[1]"/>
  </xsl:function>

  <!-- The results of an observation: its values and its text. -->
  <xsl:function name="ft:results" as="xs:string*">
    <xsl:param name="o" as="element()"/>
    <xsl:sequence select="if (ft:denied($o)) then $ft:UNREADABLE else ($o/value ! ft:value(.), $o/text ! ft:s(.), $ft:NONE[not($o/(value, text))])"/>
  </xsl:function>

  <!-- An observation of another kind than the one its place is for: its name and what it says. -->
  <xsl:function name="ft:other-said" as="xs:string">
    <xsl:param name="o" as="element()"/>
    <xsl:sequence select="if (ft:denied($o)) then $ft:UNREADABLE
        else ft:join((ft:name($o/code[1])[. != $ft:NONE], ft:join(($o/value ! (if (@code) then ft:diagnosis-text(.) else ft:value(.)), $o/text ! ft:s(.)), ', ')), ': ')"/>
  </xsl:function>

  <!-- A date as far as the document gives it: a day, a month or a year. One that no calendar has cannot be read. -->
  <xsl:function name="ft:day" as="xs:string">
    <xsl:param name="values" as="xs:string*"/>
    <xsl:sequence select="string-join(distinct-values($values ! ft:one-day(.)), ', ')"/>
  </xsl:function>
  <xsl:function name="ft:one-day" as="xs:string">
    <xsl:param name="value" as="xs:string"/>
    <xsl:variable name="v" select="normalize-space($value)"/>
    <xsl:variable name="y" select="substring($v, 1, 4)"/>
    <xsl:variable name="m" select="substring($v, 5, 2)"/>
    <xsl:variable name="d" select="substring($v, 7, 2)"/>
    <xsl:sequence select="
        if ($v = '') then ''
        else if (matches($v, '^\d{4}$')) then $v
        else if (matches($v, '^\d{6}$') and ($y || '-' || $m || '-01') castable as xs:date) then $m || '.' || $y
        else if (matches($v, '^\d{8}(\d{0,6}(\.\d+)?([+\-]\d{4})?)$') and ($y || '-' || $m || '-' || $d) castable as xs:date) then $d || '.' || $m || '.' || $y
        else $ft:UNREADABLE"/>
  </xsl:function>

  <xsl:function name="ft:minute" as="xs:string">
    <xsl:param name="value" as="xs:string?"/>
    <xsl:variable name="day" select="ft:day($value)"/>
    <xsl:variable name="time" select="substring(normalize-space($value), 9, 2) || ':' || substring(normalize-space($value), 11, 2)"/>
    <xsl:sequence select="if ($day = $ft:UNREADABLE or not(matches(normalize-space($value), '^\d{12}'))) then $day
                          else if (($time || ':00') castable as xs:time) then $day || ' ' || $time else $ft:UNREADABLE"/>
  </xsl:function>

  <!-- When something was done: a day, or from one day to another. -->
  <xsl:function name="ft:time" as="xs:string">
    <xsl:param name="t" as="element()*"/>
    <xsl:sequence select="string-join($t ! (if (@value) then ft:day(@value) else ft:join((ft:day(low/@value), ft:day(high/@value)), ' - ')), ', ')"/>
  </xsl:function>

  <xsl:function name="ft:period" as="xs:string">
    <xsl:param name="t" as="element()*"/>
    <xsl:sequence select="if (count($t) gt 1) then string-join($t ! ft:period(.), ', ') else if (empty($t)) then '' else if ($t/@value) then ft:day($t/@value) else ft:day($t/low/@value) || ' - ' || ft:day($t/high/@value)"/>
  </xsl:function>

  <!-- A cell for several rows, written in the first of them. The renderer takes no cell of more than 100 rows, so then
       each row has its own. -->
  <xsl:template name="ft:spanning">
    <xsl:param name="rows" as="xs:integer"/>
    <xsl:param name="content" as="item()*"/>
    <xsl:param name="first" as="xs:boolean" select="position() = 1"/>
    <xsl:if test="$first or $rows gt 100">
      <td>
        <xsl:if test="$rows gt 1 and $rows le 100"><xsl:attribute name="rowspan" select="$rows"/></xsl:if>
        <xsl:copy-of select="$content"/>
      </td>
    </xsl:if>
  </xsl:template>

  <!-- ===== Texts ===== -->

  <!-- In a cell or a line: the words, their line breaks and what stands above or below the line. -->
  <xsl:mode name="ft:inline" on-no-match="shallow-skip"/>
  <xsl:template match="text()" mode="ft:inline">
    <xsl:call-template name="fl:long"><xsl:with-param name="text" select="string(.)"/></xsl:call-template>
  </xsl:template>
  <xsl:template match="br" mode="ft:inline ft:block"><br/></xsl:template>
  <xsl:template match="sub" mode="ft:inline"><sub><xsl:apply-templates mode="ft:inline"/></sub></xsl:template>
  <xsl:template match="sup" mode="ft:inline"><sup><xsl:apply-templates mode="ft:inline"/></sup></xsl:template>
  <xsl:template match="paragraph | list | item | table | tr" mode="ft:inline"><div><xsl:apply-templates mode="ft:inline"/></div></xsl:template>
  <xsl:template match="caption" mode="ft:inline"><xsl:apply-templates mode="ft:inline"/><br/></xsl:template>
  <xsl:template match="td | th" mode="ft:inline"><xsl:apply-templates mode="ft:inline"/><xsl:text> </xsl:text></xsl:template>
  <!-- A picture has no words to show; what it says is not on the page. -->
  <xsl:template match="renderMultiMedia" mode="ft:inline"><xsl:value-of select="$ft:UNREADABLE"/><xsl:apply-templates mode="ft:inline"/></xsl:template>

  <!-- The text of a section: a paragraph for each paragraph, for each item of a list and for words that stand in none. -->
  <xsl:template match="text" mode="ft:block"><xsl:call-template name="ft:blocks"/></xsl:template>
  <xsl:template name="ft:blocks">
    <xsl:for-each-group select="node()[not(self::comment() or self::processing-instruction())]" group-adjacent="if (self::paragraph or self::list or self::table) then generate-id() else 'words'">
      <xsl:choose>
        <xsl:when test="current-grouping-key() != 'words'"><xsl:apply-templates select="." mode="ft:block"/></xsl:when>
        <xsl:when test="normalize-space(string-join(current-group())) != '' or current-group()/descendant-or-self::renderMultiMedia">
          <p><xsl:apply-templates select="current-group()" mode="ft:lines"/></p>
        </xsl:when>
      </xsl:choose>
    </xsl:for-each-group>
  </xsl:template>
  <xsl:template match="paragraph" mode="ft:block">
    <xsl:if test="normalize-space(.) != '' or .//renderMultiMedia"><p><xsl:apply-templates mode="ft:lines"/></p></xsl:if>
  </xsl:template>
  <xsl:template match="list" mode="ft:block">
    <xsl:for-each select="caption"><p><xsl:apply-templates mode="ft:lines"/></p></xsl:for-each>
    <xsl:for-each select="item">
      <xsl:choose>
        <xsl:when test="paragraph or list or table">
          <xsl:for-each select="caption"><p><xsl:apply-templates mode="ft:lines"/></p></xsl:for-each>
          <xsl:variable name="rest" as="element()"><text xmlns="urn:hl7-org:v3"><xsl:copy-of select="node() except caption"/></text></xsl:variable>
          <xsl:apply-templates select="$rest" mode="ft:block"/>
        </xsl:when>
        <xsl:when test="normalize-space(.) != '' or .//renderMultiMedia">
          <p>
            <xsl:for-each select="caption"><xsl:apply-templates mode="ft:lines"/><br/></xsl:for-each>
            <xsl:apply-templates select="node() except caption" mode="ft:lines"/>
          </p>
        </xsl:when>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>
  <xsl:template match="table" mode="ft:block">
    <xsl:for-each select="caption"><p><xsl:apply-templates mode="ft:lines"/></p></xsl:for-each>
    <table>
      <tbody>
        <xsl:for-each select=".//tr">
          <tr>
            <xsl:for-each select="td | th">
              <xsl:variable name="cell" as="node()*">
                <xsl:sequence select="(@colspan, @rowspan)[matches(., '^[1-9]\d?$')]"/>
                <xsl:apply-templates mode="ft:inline"/>
              </xsl:variable>
              <xsl:choose>
                <xsl:when test="self::th"><th><xsl:sequence select="$cell"/></th></xsl:when>
                <xsl:otherwise><td><xsl:sequence select="$cell"/></td></xsl:otherwise>
              </xsl:choose>
            </xsl:for-each>
          </tr>
        </xsl:for-each>
      </tbody>
    </table>
  </xsl:template>

  <!-- As ft:inline, but a line break of the text is one on the page, whose CSS keeps them in these texts. -->
  <xsl:mode name="ft:lines" on-no-match="shallow-skip"/>
  <xsl:template match="text()" mode="ft:lines">
    <xsl:variable name="open" select="empty(preceding-sibling::node()[normalize-space(.) != '' or self::br])"/>
    <xsl:variable name="close" select="empty(following-sibling::node()[normalize-space(.) != '' or self::br])"/>
    <xsl:variable name="text" select="if ($open) then replace(., '^\s+', '') else string(.)"/>
    <xsl:for-each select="tokenize(if ($close) then replace($text, '\s+$', '') else $text, '\r?\n')">
      <xsl:if test="position() gt 1"><br/></xsl:if>
      <xsl:call-template name="fl:long"><xsl:with-param name="text" select="replace(., '[ \t]+', ' ')"/></xsl:call-template>
    </xsl:for-each>
  </xsl:template>
  <xsl:template match="content" mode="ft:lines"><xsl:apply-templates mode="ft:lines"/><xsl:if test="following-sibling::*[1][self::content]"><xsl:text> </xsl:text></xsl:if></xsl:template>
  <!-- Deleted text would read as valid. -->
  <xsl:template match="content[lower-case(normalize-space(@revised)) = 'delete']" mode="ft:lines ft:inline" priority="2"><xsl:value-of select="' ' || $ft:UNREADABLE || ' '"/></xsl:template>
  <xsl:template match="br" mode="ft:lines"><br/></xsl:template>
  <xsl:template match="sub | sup" mode="ft:lines"><xsl:apply-templates select="." mode="ft:inline"/></xsl:template>
  <xsl:template match="renderMultiMedia" mode="ft:lines"><xsl:apply-templates select="." mode="ft:inline"/></xsl:template>

</xsl:stylesheet>
