<?xml version="1.0" encoding="UTF-8"?>
<!--
  The strict renderer's page for the state of health description for a health professional (tsk_t.xsl, document code 95):
  8.1, 8.2 and 9.0, which are one file (sha256 5562f401…); the 8.0 entry adds controls-tsk-t-8.0.xsl beside it.

  The published stylesheet writes hidden templates with {placeholders}; its script reads a copy of the document and fills
  in everything, the name of the patient included. This module replaces the template TSK and draws the same page from
  the document itself: the same sections in the same order, under the same headings. The laboratory table is that of
  labs-tsk.xsl, with its corrections and refusals; the entry names that module before this one, whose rule for nested
  results replaces the one there.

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
  - A single value that cannot be read says [ei saa töödelda], and a line at the top says so.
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
    xpath-default-namespace="urn:hl7-org:v3"
    exclude-result-prefixes="#all">

  <!-- The published stylesheet strips white space everywhere, which would join the words of two marked runs. -->
  <xsl:preserve-space elements="urn:paragraph urn:content urn:caption urn:item urn:td urn:th"/>

  <xsl:variable name="ft:NONE" as="xs:string" select="'[ei ole märgitud]'"/>
  <xsl:variable name="ft:UNREADABLE" as="xs:string" select="'[ei saa töödelda]'"/>
  <xsl:variable name="ft:EE" as="xs:string" select="'1.3.6.1.4.1.28284.6.2.'"/>

  <!-- The heading of the first column of the medicines; 8.0 has another. -->
  <xsl:variable name="ft:drug-time" as="xs:string" select="'Ravimi väljakirjutamise/ manustamise kuupäev'"/>

  <!-- ===== The page ===== -->

  <xsl:template name="TSK">
    <xsl:variable name="page">
      <xsl:call-template name="ft:header"/>
      <xsl:variable name="sections" select="component/structuredBody/component/section"/>
      <xsl:call-template name="ft:diagnoses"><xsl:with-param name="s" select="$sections[code/@code = '64572001']"/></xsl:call-template>
      <xsl:call-template name="ft:studies"><xsl:with-param name="s" select="$sections[code/@code = 'PROC']"/></xsl:call-template>
      <xsl:call-template name="ft:operations"><xsl:with-param name="s" select="$sections[code/@code = 'SUR']"/></xsl:call-template>
      <xsl:call-template name="ft:medicines"><xsl:with-param name="s" select="$sections[code/@code = 'DRUG']"/></xsl:call-template>
      <xsl:call-template name="ft:devices"><xsl:with-param name="s" select="$sections[code/@code = 'DRUG']"/></xsl:call-template>
      <xsl:if test="$sections[code/@code = 'ANA']/entry/procedure">
        <xsl:call-template name="LaboratoorsedUuringud"/>
      </xsl:if>
      <xsl:call-template name="ft:vaccinations"><xsl:with-param name="s" select="$sections[code/@code = 'IMM']"/></xsl:call-template>
      <xsl:call-template name="ft:epicrises">
        <xsl:with-param name="s" select="$sections[code/@code = 'HOSP']"/>
        <xsl:with-param name="heading" select="'Statsionaarsed epikriisid'"/>
      </xsl:call-template>
      <xsl:call-template name="ft:epicrises">
        <xsl:with-param name="s" select="$sections[code/@code = 'AMBS']"/>
        <xsl:with-param name="heading" select="'Ambulatoorsed epikriisid'"/>
      </xsl:call-template>
      <xsl:call-template name="ft:ambulance"><xsl:with-param name="s" select="$sections[code/@code = 'EC']"/></xsl:call-template>
      <xsl:call-template name="ft:bookings">
        <xsl:with-param name="bookings" select="$sections[code/@code = 'BKG']/entry/observation"/>
        <xsl:with-param name="referrals" select="$sections[code/@code = 'REF']/entry/observation"/>
      </xsl:call-template>
      <xsl:call-template name="ft:measurements"><xsl:with-param name="s" select="$sections[code/@code = 'METRICS']"/></xsl:call-template>
      <xsl:call-template name="ft:risks"><xsl:with-param name="s" select="$sections[code/@code = '228272008']"/></xsl:call-template>
      <xsl:call-template name="ft:incapacity"><xsl:with-param name="s" select="$sections[code/@code = 'DOC']"/></xsl:call-template>
      <xsl:call-template name="ft:doctors"><xsl:with-param name="s" select="$sections[code/@code = 'PRF']"/></xsl:call-template>
      <xsl:for-each select="$sections[not(code/@code = ('64572001', 'PROC', 'SUR', 'DRUG', 'ANA', 'IMM', 'HOSP', 'AMBS', 'EC', 'BKG',
                                                        'REF', 'METRICS', '228272008', 'DOC', 'PRF'))]">
        <div><hr/><xsl:call-template name="ft:other-section"/></div>
      </xsl:for-each>
    </xsl:variable>
    <html>
      <head><title><xsl:value-of select="code/@displayName"/></title></head>
      <body>
        <xsl:if test="contains(string($page), $ft:UNREADABLE)">
          <p><b>Osa sellest dokumendist ei saanud töödelda. Need kohad on märgitud tekstiga <xsl:value-of select="$ft:UNREADABLE"/>.</b></p>
        </xsl:if>
        <xsl:sequence select="$page"/>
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
      <h1><xsl:value-of select="ft:or-none(ft:person($role/patient/name[1]))"/></h1>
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
            <!-- By code, as the page; two names under one code are two groups. -->
            <xsl:for-each-group select="$all" group-by="string(value[1]/@code), string(value[1]/@displayName)" composite="yes">
              <xsl:variable name="rows" select="count(current-group())"/>
              <xsl:for-each select="current-group()">
                <xsl:variable name="by" select="author/assignedAuthor"/>
                <tr>
                  <xsl:call-template name="ft:spanning">
                    <xsl:with-param name="rows" select="$rows"/>
                    <xsl:with-param name="content"><xsl:call-template name="ft:diagnosis"><xsl:with-param name="v" select="value"/></xsl:call-template></xsl:with-param>
                  </xsl:call-template>
                  <td><div><xsl:value-of select="ft:day(effectiveTime/@value)"/></div><div><xsl:value-of select="ft:source(.)"/></div></td>
                  <td><div><xsl:value-of select="ft:person($by/assignedPerson/name[1])"/></div><div><xsl:value-of select="ft:profession($by)"/></div></td>
                  <td><xsl:value-of select="if (interpretationCode) then ft:name(interpretationCode[1]) else $ft:NONE"/></td>
                  <td><xsl:value-of select="value/qualifier/value ! ft:name(.)" separator=", "/></td>
                </tr>
              </xsl:for-each>
            </xsl:for-each-group>
          </tbody>
        </table>
      </div>
    </xsl:if>
  </xsl:template>

  <xsl:template name="ft:studies">
    <xsl:param name="s" as="element()*"/>
    <xsl:if test="$s/entry/*">
      <div>
        <hr/>
        <h2>Uuringud</h2>
        <table>
          <thead>
            <tr><th>Kuupäev</th><th>Nimetus</th><th>Paige</th><th>Uuringu kirjeldus</th><th>Uuringu tulemus</th><th>Viide</th></tr>
          </thead>
          <tbody>
            <xsl:for-each select="$s/entry/*">
              <xsl:variable name="study" select="."/>
              <xsl:variable name="process" select="ext:specimen/ext:productOf/ext:process"/>
              <xsl:variable name="sites" select="if (targetSiteCode) then targetSiteCode else $process/ext:targetSiteCode"/>
              <xsl:variable name="plain" select="entryRelationship/observation[not(targetSiteCode)]"/>
              <xsl:variable name="sited" select="entryRelationship/observation[targetSiteCode]"/>
              <!-- One further description or result stands in the row of the study, as on the page; of several each has its
                   own row, so that a result stands beside its description. -->
              <xsl:variable name="one" select="$plain[count($plain) = 1]"/>
              <xsl:variable name="parts" as="map(*)*">
                <xsl:if test="$sites or text or value or $one or not($plain or $sited)">
                  <xsl:sequence select="map{'sites': $sites, 'texts': (text, $one/text), 'values': (value, $one/value[not(ft:value(.) = $study/value/ft:value(.))])}"/>
                </xsl:if>
                <xsl:for-each select="$plain[count($plain) gt 1], $sited">
                  <xsl:sequence select="map{'sites': targetSiteCode, 'texts': text, 'values': value}"/>
                </xsl:for-each>
              </xsl:variable>
              <xsl:for-each select="$parts">
                <xsl:variable name="part" select="."/>
                <xsl:variable name="first" select="position() = 1"/>
                <tr>
                  <xsl:call-template name="ft:spanning">
                    <xsl:with-param name="rows" select="count($parts)"/>
                    <xsl:with-param name="content" select="ft:day(($study/effectiveTime/(@value, low/@value), $process/ext:effectiveTime/@value)[1])"/>
                    <xsl:with-param name="first" select="$first"/>
                  </xsl:call-template>
                  <xsl:call-template name="ft:spanning">
                    <xsl:with-param name="rows" select="count($parts)"/>
                    <xsl:with-param name="content">
                      <xsl:call-template name="fl:long">
                        <xsl:with-param name="text" select="ft:name(($study/code/translation[starts-with(@codeSystem, $ft:EE || '1.82.')][@displayName], $study/code)[1])"/>
                      </xsl:call-template>
                    </xsl:with-param>
                    <xsl:with-param name="first" select="$first"/>
                  </xsl:call-template>
                  <td>
                    <xsl:for-each select="$part?sites">
                      <div>
                        <xsl:value-of select="ft:name(.)"/>
                        <xsl:if test="*:qualifier/*:value"> (<xsl:value-of select="*:qualifier/*:value ! ft:name(.)" separator=", "/>)</xsl:if>
                        <xsl:if test="@displayName and ft:s(*:originalText) != ''">: <xsl:value-of select="ft:s(*:originalText)"/></xsl:if>
                      </div>
                    </xsl:for-each>
                  </td>
                  <td><xsl:for-each select="$part?texts"><div><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each></td>
                  <td><xsl:for-each select="$part?values"><div><xsl:call-template name="fl:long"><xsl:with-param name="text" select="ft:value(.)"/></xsl:call-template></div></xsl:for-each></td>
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
    <xsl:if test="$s/entry/*">
      <div>
        <hr/>
        <h2>Operatsioonid</h2>
        <table>
          <thead><tr><th>Kuupäev</th><th>Nimetus</th><th>Kirjeldus</th><th>Viide</th></tr></thead>
          <tbody>
            <xsl:for-each select="$s/entry/*">
              <tr>
                <td><xsl:value-of select="ft:day(effectiveTime/(@value, low/@value)[1])"/></td>
                <td>
                  <div><xsl:value-of select="ft:name(code[1])"/></div>
                  <xsl:for-each select="code/qualifier/value"><div><xsl:value-of select="ft:name(.)"/></div></xsl:for-each>
                </td>
                <td><xsl:for-each select="text"><div><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each></td>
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
                <td><xsl:value-of select="ft:substance(.)"/></td>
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
                <td><xsl:value-of select="ft:substance(.)"/></td>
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
    <xsl:variable name="codes" select="$e/consumable/manufacturedProduct/manufacturedMaterial/(code, name[not(../code)]), $e/administrationUnitCode"/>
    <xsl:sequence select="ft:or-none(string-join(distinct-values($codes ! (if (self::name) then ft:s(.) else ft:name(.))), ', '))"/>
  </xsl:function>

  <xsl:template name="ft:prescription-end">
    <td><xsl:value-of select="entryRelationship/observation[code/@code = 'DGN']/value ! (@code/string(), ft:name(.))[1]" separator=", "/></td>
    <td>
      <xsl:for-each select="entryRelationship/act"><div><xsl:value-of select="ft:name(code[1])"/></div></xsl:for-each>
      <div><xsl:value-of select="ft:day(effectiveTime/(@value, low/@value)[1])"/></div>
    </td>
    <td><xsl:value-of select="ft:source(.)"/></td>
  </xsl:template>

  <xsl:template name="ft:dosage">
    <xsl:variable name="own" select="ft:join((ft:quantity(doseQuantity[1]), ft:quantity(rateQuantity[1])), ' ')"/>
    <xsl:if test="$own != ''"><div><xsl:value-of select="$own"/></div></xsl:if>
    <xsl:for-each select="entryRelationship/encounter">
      <xsl:if test="code"><div><b>Ravikuuri tüüp: </b><xsl:value-of select="ft:name(code[1])"/></div></xsl:if>
      <xsl:for-each select="effectiveTime/width"><div><b>Ravikuuri pikkus: </b><xsl:value-of select="ft:duration(.)"/></div></xsl:for-each>
      <xsl:for-each select="entryRelationship/substanceAdministration">
        <xsl:if test="position() gt 1"><br/></xsl:if>
        <xsl:for-each select="effectiveTime/period"><div><b>Periood: </b><xsl:value-of select="ft:duration(.)"/></div></xsl:for-each>
        <!-- 103335007: the period in words. -->
        <xsl:for-each select="entryRelationship/act[code/qualifier/value/@code = '103335007']/text">
          <div><b>Perioodi kirjeldus: </b><xsl:apply-templates select="." mode="ft:inline"/></div>
        </xsl:for-each>
        <xsl:for-each select="doseQuantity"><div><b>Ühekordne annus: </b><xsl:value-of select="ft:quantity(.)"/></div></xsl:for-each>
        <xsl:for-each select="rateQuantity"><div><b>Manustamiskordi: </b><xsl:value-of select="ft:quantity(.)"/></div></xsl:for-each>
        <xsl:for-each select="entryRelationship/act[not(code/qualifier/value/@code = '103335007')]">
          <xsl:sort select="(index-of(('73775008', '71997007', '3157002', '2546009'), code/qualifier[1]/value[1]/@code), 5)[1]"/>
          <div>
            <b><xsl:value-of select="(map{'73775008': 'Hommikul', '71997007': 'Lõunal', '3157002': 'Õhtul', '2546009': 'Öösel'}(string(code/qualifier[1]/value[1]/@code)),
                                      (code/qualifier/value, code)[1] ! ft:name(.), $ft:NONE)[1]"/>: </b>
            <xsl:value-of select="if (not(@negationInd) or @negationInd = ('false', '0')) then 'jah' else if (@negationInd = ('true', '1')) then 'ei' else $ft:UNREADABLE"/>
          </div>
        </xsl:for-each>
      </xsl:for-each>
      <xsl:for-each select="routeCode">
        <div><b>Manustamisviis: </b><xsl:value-of select="ft:join((ft:name(.), ft:s(originalText)[current()/@displayName]), ', ')"/></div>
      </xsl:for-each>
      <xsl:for-each select="text"><div><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each>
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
                <xsl:variable name="material" select="substanceAdministration/consumable/manufacturedProduct/manufacturedMaterial"/>
                <tr>
                  <td><xsl:value-of select="ft:day($vaccination/effectiveTime/@value)"/></td>
                  <td><xsl:value-of select="$vaccination/methodCode ! ft:name(.)" separator=", "/></td>
                  <td><xsl:value-of select="$material/(if (name) then name ! ft:s(.) else code ! ft:name(.))" separator=", "/></td>
                  <td><xsl:value-of select="$material/lotNumberText ! ft:s(.)" separator=", "/></td>
                  <td><xsl:value-of select="ft:quantity(substanceAdministration/doseQuantity[1])"/></td>
                  <td><xsl:value-of select="(self::entryRelationship, $vaccination/entryRelationship[not(substanceAdministration)])/sequenceNumber/@value" separator=", "/></td>
                  <td>
                    <xsl:for-each select="$vaccination/entryRelationship/procedure">
                      <div>
                        <xsl:value-of select="if (code/@code = '171279008') then ft:day(effectiveTime/@value)
                                              else ft:join((if (text) then ft:s(text) else ft:name(code[1]), ft:day(effectiveTime/@value)), ' ')"/>
                      </div>
                    </xsl:for-each>
                  </td>
                </tr>
              </xsl:for-each>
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
              <xsl:variable name="diagnoses" select="component/section[code/@code = 'DGN']/entry/observation[code/@code = 'DGN']"/>
              <tr>
                <td><xsl:value-of select="ft:period($stay/effectiveTime[1])"/></td>
                <td><xsl:value-of select="ft:diagnosis-text($diagnoses[1]/value[1])"/></td>
                <td><xsl:value-of select="ft:join((ft:person($by/assignedPerson/name[1]), ft:profession($by)), ' ')"/></td>
                <td>
                  <xsl:value-of select="$by/representedOrganization/name ! ft:s(.),
                      $stay[current()/code/@code = 'HOSP']/entryRelationship/encounter/performer/assignedEntity/representedOrganization ! (asOrganizationPartOf/wholeOrganization/name, name) ! ft:s(.)"
                      separator=", "/>
                </td>
                <td><xsl:value-of select="ft:source(entry/act)"/></td>
              </tr>
              <tr>
                <td colspan="5">
                  <!-- The page's order; a section it has no place for stands last. -->
                  <xsl:for-each select="component/section[not(code/@code = current()/code/@code)]">
                    <xsl:sort select="(index-of(('DGN', 'ANAM', 'SUM', 'STATE', 'OBJFIND', 'REGIME'), code/@code), 7)[1]"/>
                    <div>
                      <xsl:choose>
                        <xsl:when test="code/@code = 'DGN'"><xsl:call-template name="ft:final-diagnosis"/></xsl:when>
                        <xsl:when test="code/@code = ('ANAM', 'SUM', 'REGIME')"><xsl:call-template name="ft:title"/><xsl:call-template name="ft:narrative"/></xsl:when>
                        <xsl:when test="code/@code = 'STATE'"><xsl:call-template name="ft:state"/></xsl:when>
                        <xsl:when test="code/@code = 'OBJFIND'"><xsl:call-template name="ft:findings"/></xsl:when>
                        <xsl:otherwise><xsl:call-template name="ft:other-section"/></xsl:otherwise>
                      </xsl:choose>
                    </div>
                  </xsl:for-each>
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

  <xsl:template name="ft:other-section">
    <xsl:call-template name="ft:title"/>
    <xsl:call-template name="ft:narrative"/>
    <xsl:if test="entry and ft:s(text) = ''"><p><xsl:value-of select="$ft:UNREADABLE"/></p></xsl:if>
    <xsl:for-each select="component/section"><xsl:call-template name="ft:other-section"/></xsl:for-each>
  </xsl:template>

  <xsl:template name="ft:state">
    <xsl:call-template name="ft:title"/>
    <xsl:call-template name="ft:narrative"/>
    <xsl:variable name="values" select="entry/observation/value"/>
    <xsl:for-each select="$values">
      <p>
        <xsl:if test="count($values) gt 1"><xsl:value-of select="ft:name((../code, .)[1])"/>: </xsl:if>
        <xsl:value-of select="ft:value(.)"/>
      </p>
    </xsl:for-each>
  </xsl:template>

  <!-- The text of the section, which the page does not show, stands first unless it only repeats the entries (a list or a table). -->
  <xsl:template name="ft:own-words">
    <xsl:variable name="words" as="element()?">
      <xsl:for-each select="text[paragraph or normalize-space(string-join(text())) != '']">
        <xsl:copy><xsl:copy-of select="node() except (list, table)"/></xsl:copy>
      </xsl:for-each>
    </xsl:variable>
    <xsl:apply-templates select="$words" mode="ft:block"/>
  </xsl:template>

  <!-- ===== The final diagnosis ===== -->

  <xsl:template name="ft:final-diagnosis">
    <xsl:call-template name="ft:title"/>
    <xsl:call-template name="ft:own-words"/>
    <xsl:variable name="all" select="entry/observation[not(interpretationCode/@code = 'TNM')]"/>
    <xsl:variable name="headings" select="map{'MAIN': 'Põhihaigus', 'MAIN_COMPL': 'Põhihaiguse tüsistused', 'BY_ILLNESS': 'Kaasuvad haigused', 'OUTER': 'Välispõhjus'}"/>
    <xsl:for-each-group select="$all" group-by="string(interpretationCode[1]/@code)">
      <xsl:sort select="(index-of(('MAIN', 'MAIN_COMPL', 'BY_ILLNESS', 'OUTER'), current-grouping-key()), 5)[1]"/>
      <table>
        <thead>
          <tr><th colspan="3"><xsl:value-of select="($headings(current-grouping-key()), interpretationCode[1] ! ft:name(.), 'Diagnoosi liik ' || $ft:NONE)[1]"/></th></tr>
          <tr><th>Kliiniline diagnoos</th><th>RHK-10 kood ja nimetus</th><th>Statistiline liik</th></tr>
        </thead>
        <tbody>
          <xsl:for-each select="current-group()/value">
            <tr>
              <td><xsl:for-each select="originalText"><xsl:apply-templates select="." mode="ft:inline"/></xsl:for-each></td>
              <td><xsl:call-template name="ft:diagnosis"><xsl:with-param name="v" select="."/></xsl:call-template></td>
              <td><b><xsl:value-of select="qualifier/value ! ft:name(.)" separator=", "/></b></td>
            </tr>
          </xsl:for-each>
        </tbody>
      </table>
      <xsl:variable name="several" select="count(current-group()) gt 1"/>
      <xsl:for-each select="current-group()">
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
    <xsl:variable name="details" select="($tnm, $pathology)//entryRelationship/observation, $other"/>
    <xsl:variable name="grade" select="$tnm/value[starts-with(@codeSystem, $ft:EE || '1.42.')]"/>
    <xsl:variable name="stage" select="$tnm/value[starts-with(@codeSystem, $ft:EE || '1.296.')]"/>
    <xsl:variable name="residual" select="$details[code/@code = '17964000']"/>
    <xsl:variable name="invasion" select="$details[code/@code = '395553001']"/>
    <xsl:variable name="columns" as="element(ft:column)*">
      <xsl:sequence select="ft:column('Diferentseerumise aste', $grade ! ft:value(.))"/>
      <xsl:sequence select="ft:column('Pahaloomulise kasvaja levik', ($tnm/value except ($grade, $stage)) ! (string-join(qualifier/value ! ft:name(.)) || ft:value(.)))"/>
      <xsl:sequence select="ft:column('Residuaaltuumor', $residual ! ft:results(.))"/>
      <xsl:sequence select="ft:column('Lümfovaskulaarne invasioon', $invasion ! ft:invasion(.))"/>
      <xsl:sequence select="ft:column('Staadium', $stage ! ft:value(.))"/>
      <xsl:for-each select="$details except ($residual, $invasion)">
        <xsl:sequence select="ft:column(ft:name((code, interpretationCode)[1]), ft:results(.))"/>
      </xsl:for-each>
    </xsl:variable>
    <xsl:variable name="of" select="if ($named) then ': ' || ft:diagnosis-text(value[1]) else ''"/>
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
      <xsl:sequence select="ft:column('Paikmed', $site ! ft:value(.))"/>
      <xsl:sequence select="ft:column('Kliinilne TNM', $clinical ! (@code/string(), ft:value(.))[1])"/>
      <xsl:sequence select="ft:column('Kliinilne staadium', $clinical/qualifier/value ! ft:name(.))"/>
      <xsl:sequence select="ft:column('Patoloogiline TNM', $pathological ! (@code/string(), ft:value(.))[1])"/>
      <xsl:sequence select="ft:column('Patoloogiline staadium', $pathological/qualifier/value ! ft:name(.))"/>
      <xsl:sequence select="ft:column('Diferentseerumisaste', $grade ! (@code/string(), ft:value(.))[1])"/>
      <xsl:for-each select="$values except ($site, $clinical, $pathological, $grade)">
        <xsl:sequence select="ft:column((@codeSystemName/string(), $ft:NONE)[1], ft:value(.))"/>
      </xsl:for-each>
      <xsl:for-each select="$tnm/entryRelationship/observation">
        <xsl:sequence select="if (code/@code = '395553001') then ft:column('Lümfovaskulaarne invasioon', ft:invasion(.)) else ft:column(ft:name(code[1]), ft:results(.))"/>
      </xsl:for-each>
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

  <!-- 395553001, presence of lymphovascular invasion. The words for its presence are the page's. -->
  <xsl:function name="ft:invasion" as="xs:string">
    <xsl:param name="o" as="element()"/>
    <xsl:variable name="value" select="$o/value[1]"/>
    <xsl:sequence select="
        if ($o/@nullFlavor or $value/@nullFlavor) then $ft:NONE
        else if ($o/@negationInd and not($o/@negationInd = ('true', '1', 'false', '0'))) then $ft:UNREADABLE
        else if ($value and not($value/@value = ('true', '1', 'false', '0'))) then (if ($o/@negationInd = ('true', '1')) then $ft:UNREADABLE else ft:value($value))
        else if (($o/@negationInd = ('true', '1')) = ($value/@value = ('false', '0'))) then 'esineb lümfovaskulaarne invasioon'
        else 'ei esine'"/>
  </xsl:function>

  <!-- ===== Objective findings ===== -->

  <xsl:template name="ft:findings">
    <xsl:variable name="status" select="entry/observation[code/@code = '64049009']"/>
    <xsl:variable name="functions" select="entry/observation[code/@code = '364644000']"/>
    <xsl:variable name="indicators" select="entry/observation except ($status, $functions)"/>
    <xsl:call-template name="ft:own-words"/>
    <xsl:if test="$status">
      <table>
        <thead>
          <tr><th colspan="3">Objektiivne leid</th></tr>
        </thead>
        <tbody>
          <xsl:for-each select="$status">
            <xsl:variable name="day" select="ft:day(effectiveTime/@value)"/>
            <xsl:variable name="rows" select="count(entryRelationship/observation)"/>
            <tr><th>Kuupäev</th><th>Üldseisund</th><th>Üldseisundi kirjeldus</th></tr>
            <xsl:for-each select="entryRelationship/observation">
              <!-- The page's order of the systems, which is that of their codes as numbers. -->
              <xsl:sort select="(index-of(('363789004', '363820009', '363870007', '363926002', '363989006', '364048003', '364066008', '364108009',
                                           '364142000', '364178005', '364370007', '364388004', '364528001', '364550000', '364561008'), code[1]/@code), 16)[1]"/>
              <tr>
                <xsl:call-template name="ft:spanning">
                  <xsl:with-param name="rows" select="$rows"/>
                  <xsl:with-param name="content" select="$day"/>
                </xsl:call-template>
                <td><xsl:value-of select="ft:name(code[1]) || ft:mark(.)"/></td>
                <td>
                  <xsl:for-each select="entryRelationship/observation"><xsl:call-template name="ft:detail"/></xsl:for-each>
                  <xsl:for-each select="value"><div><xsl:value-of select="ft:value(.)"/></div></xsl:for-each>
                  <xsl:for-each select="text"><div><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each>
                </td>
              </tr>
            </xsl:for-each>
            <xsl:if test="$rows = 0">
              <tr><td><xsl:value-of select="$day"/></td><td/><td><xsl:for-each select="text"><xsl:apply-templates select="." mode="ft:inline"/></xsl:for-each></td></tr>
            </xsl:if>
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
            <xsl:sort select="(index-of(('50373000', '60621009', '276361009', '363809009', '420236003'), code[1]/@code), 6)[1]"/>
            <tr>
              <td><xsl:value-of select="ft:day(effectiveTime/@value)"/></td>
              <td><xsl:value-of select="ft:name(code[1])"/></td>
              <td><xsl:for-each select="value"><div><xsl:call-template name="ft:measure"/></div></xsl:for-each></td>
              <td>
                <xsl:if test="code/qualifier/value"><div>Vanusegrupp <xsl:value-of select="code/qualifier/value ! ft:name(.)" separator=", "/></div></xsl:if>
                <xsl:for-each select="text"><div><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each>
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
            <xsl:variable name="rows" select="count(entryRelationship/observation)"/>
            <xsl:for-each select="entryRelationship/observation">
              <tr>
                <xsl:call-template name="ft:spanning">
                  <xsl:with-param name="rows" select="$rows"/>
                  <xsl:with-param name="content" select="$day"/>
                </xsl:call-template>
                <td><xsl:value-of select="ft:name(code[1]) || ft:mark(.)"/></td>
                <td>
                  <xsl:for-each select="value"><div><xsl:value-of select="ft:value(.)"/></div></xsl:for-each>
                  <xsl:for-each select="text"><div><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each>
                </td>
                <td>
                  <xsl:for-each select="entryRelationship/supply">
                    <div>
                      <xsl:for-each select="code[@code or @displayName]"><xsl:value-of select="ft:diagnosis-text(.)"/>: </xsl:for-each>
                      <xsl:for-each select="text"><xsl:apply-templates select="." mode="ft:inline"/></xsl:for-each>
                    </div>
                  </xsl:for-each>
                </td>
              </tr>
            </xsl:for-each>
          </xsl:for-each>
        </tbody>
      </table>
    </xsl:if>
  </xsl:template>

  <xsl:function name="ft:mark" as="xs:string">
    <xsl:param name="o" as="element()"/>
    <xsl:sequence select="if ($o/interpretationCode/@code = 'FINDING') then $fl:abnormal-marker else ''"/>
  </xsl:function>

  <!-- One line of a system's finding: "name, site: value" (no site that the name already has), or a name with its own lines below it (blood pressure). -->
  <xsl:template name="ft:detail">
    <xsl:variable name="named" select="ft:join((ft:name(code[1]) || ft:mark(.),
                                                 targetSiteCode[not(contains(lower-case(ft:name(../code[1])), lower-case(ft:name(.))))] ! ft:name(.)), ', ')"/>
    <xsl:variable name="said" as="xs:string*">
      <!-- Snoring, tiredness, breathing stops, retrognathia: the answer is the negation, and one without it is undetermined. -->
      <xsl:if test="code/@code = ('SNOR', 'TIRED', 'BRHALTS', 'VMR')">
        <xsl:sequence select="if (@negationInd = ('true', '1')) then 'Ei' else if (@negationInd = ('false', '0')) then 'Jah' else 'Määramata'"/>
      </xsl:if>
      <xsl:if test="not(code/@code = ('SNOR', 'TIRED', 'BRHALTS', 'VMR')) and @negationInd = ('true', '1')"><xsl:sequence select="'Ei'"/></xsl:if>
      <xsl:sequence select="value ! ft:value(.)"/>
    </xsl:variable>
    <xsl:variable name="below" select="entryRelationship/observation"/>
    <div>
      <xsl:value-of select="$named || (if (exists($said) or text or empty($below)) then ': ' else '') || string-join($said, ', ')"/>
      <xsl:if test="exists($said) and text">, </xsl:if>
      <xsl:for-each select="text"><xsl:apply-templates select="." mode="ft:inline"/></xsl:for-each>
    </div>
    <xsl:for-each select="$below"><xsl:call-template name="ft:detail"/></xsl:for-each>
  </xsl:template>

  <!-- ===== Ambulance, bookings and referrals ===== -->

  <xsl:template name="ft:ambulance">
    <xsl:param name="s" as="element()*"/>
    <xsl:if test="$s/entry">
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
                  <xsl:for-each select="value">
                    <div><xsl:call-template name="ft:diagnosis"><xsl:with-param name="v" select="."/></xsl:call-template></div>
                    <xsl:if test="@displayName and ft:s(originalText) != '' and ft:s(originalText) != @displayName"><div><xsl:value-of select="ft:s(originalText)"/></div></xsl:if>
                  </xsl:for-each>
                </td>
                <td><xsl:value-of select="if ($priority) then $priority ! (@code/string(), ft:value(.))[1] else '-'" separator=", "/></td>
                <td>
                  <xsl:for-each select="$result"><div><xsl:value-of select="ft:value(.)"/></div></xsl:for-each>
                  <xsl:for-each select="distinct-values($handed ! performer/assignedEntity/representedOrganization ! (asOrganizationPartOf/wholeOrganization/name, name)[1] ! ft:s(.))[. != '']">
                    <div><xsl:value-of select="."/></div>
                  </xsl:for-each>
                  <xsl:for-each select="$assessed/value except ($priority, $result)"><div><xsl:value-of select="ft:name((../interpretationCode, ../code)[1]) || ': ' || ft:value(.)"/></div></xsl:for-each>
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
                    <td><xsl:value-of select="ft:minute(effectiveTime/(@value, low/@value)[1])"/></td>
                    <td><xsl:for-each select="value, text"><div><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each></td>
                    <td><xsl:if test="reference/externalDocument/id/@extension">Saatekiri</xsl:if></td>
                  </tr>
                </xsl:for-each>
              </tbody>
            </table>
          </xsl:when>
          <xsl:otherwise><p><b>Broneeringud puuduvad</b></p></xsl:otherwise>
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
                    <td><xsl:value-of select="ft:period(effectiveTime[1])"/></td>
                    <td><xsl:for-each select="text, value[ft:value(.) != '']"><div><xsl:apply-templates select="." mode="ft:inline"/></div></xsl:for-each></td>
                    <td><xsl:value-of select="ft:source(.)"/></td>
                  </tr>
                </xsl:for-each>
              </tbody>
            </table>
          </xsl:when>
          <xsl:otherwise><p><b>Saatekirjad puuduvad</b></p></xsl:otherwise>
        </xsl:choose>
      </div>
    </xsl:if>
  </xsl:template>

  <xsl:template name="ft:service">
    <xsl:variable name="by" select="author/assignedAuthor"/>
    <td><xsl:value-of select="ft:name(code[1])"/></td>
    <td><xsl:value-of select="$by/representedOrganization/name ! ft:s(.)" separator=", "/></td>
    <td><xsl:value-of select="$by/assignedPerson/name[1] ! ft:person(.)" separator=", "/></td>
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
                        <xsl:for-each select="value[1]"><xsl:call-template name="ft:measure"/></xsl:for-each>
                        <xsl:if test="ft:s(text) != ''"> (<xsl:apply-templates select="text" mode="ft:inline"/>)</xsl:if>
                      </xsl:for-each>
                    </td>
                  </xsl:for-each>
                </tr>
              </xsl:if>
              <xsl:for-each select="current-group() except $known">
                <tr>
                  <td><xsl:value-of select="$day"/></td>
                  <td colspan="5">
                    <xsl:value-of select="ft:name(code[1])"/>: <xsl:for-each select="value[1]"><xsl:call-template name="ft:measure"/></xsl:for-each>
                    <xsl:if test="ft:s(text) != ''"> (<xsl:apply-templates select="text" mode="ft:inline"/>)</xsl:if>
                  </td>
                </tr>
              </xsl:for-each>
            </xsl:for-each-group>
          </tbody>
        </table>
      </div>
    </xsl:if>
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
    <xsl:variable name="declarations" select="$s/entry/observation[entryRelationship/observation]"/>
    <xsl:if test="$declarations">
      <div>
        <hr/>
        <h2>Terviseriskid</h2>
        <xsl:for-each select="$declarations">
          <p><b>Tervisedeklaratsiooni kuupäev: </b><xsl:value-of select="ft:day(effectiveTime/@value)"/></p>
          <table>
            <thead><tr><th>Terviserisk</th><th>Vastus</th><th>Täpsustus</th><th>Vastus</th></tr></thead>
            <tbody>
              <xsl:for-each select="entryRelationship/observation">
                <xsl:variable name="risk" select="."/>
                <xsl:variable name="details" select=".//entryRelationship/observation"/>
                <xsl:for-each select="if ($details) then $details else .">
                  <tr>
                    <xsl:call-template name="ft:spanning">
                      <xsl:with-param name="rows" select="count($details)"/>
                      <xsl:with-param name="content" select="ft:name($risk/code[1])"/>
                    </xsl:call-template>
                    <xsl:call-template name="ft:spanning">
                      <xsl:with-param name="rows" select="count($details)"/>
                      <xsl:with-param name="content" select="ft:yes-no($risk/value[1])"/>
                    </xsl:call-template>
                    <xsl:choose>
                      <xsl:when test="$details">
                        <td><xsl:value-of select="ft:name(code[1])"/></td>
                        <!-- A number without its unit, as on the page: the question names what is counted. -->
                        <td><xsl:value-of select="if (value/@value = ('true', 'false')) then ft:yes-no(value[1]) else if (value/@value) then value/@value else if (value) then value ! ft:value(.) else $ft:NONE" separator=", "/></td>
                      </xsl:when>
                      <xsl:otherwise><td/><td/></xsl:otherwise>
                    </xsl:choose>
                  </tr>
                </xsl:for-each>
              </xsl:for-each>
            </tbody>
          </table>
        </xsl:for-each>
      </div>
    </xsl:if>
  </xsl:template>

  <xsl:function name="ft:yes-no" as="xs:string">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="if ($v/@value = ('true', '1')) then 'Jah' else if ($v/@value = ('false', '0')) then 'Ei'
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
                <tr>
                  <td><xsl:value-of select="ft:day(self::effectiveTime/low/@value)"/></td>
                  <td><xsl:value-of select="ft:day(self::effectiveTime/high/@value)"/></td>
                  <td><xsl:value-of select="$act/entryRelationship/observation[code/@code = 'DGN']/value ! ft:diagnosis-text(.)" separator=", "/></td>
                  <td><xsl:value-of select="ft:join($act/author/assignedAuthor/(ft:person(assignedPerson/name[1]), representedOrganization/name ! ft:s(.)), ', ')"/></td>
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
                <td><xsl:value-of select="ft:person(assignedPerson/name[1])"/></td>
                <td><xsl:value-of select="ft:profession(.)"/></td>
                <td><xsl:value-of select="representedOrganization/name ! ft:s(.)" separator=", "/></td>
                <td><xsl:value-of select="(telecom, representedOrganization/telecom)/@value[starts-with(., 'tel:')]" separator=", "/></td>
              </tr>
            </xsl:for-each>
          </tbody>
        </table>
      </div>
    </xsl:if>
  </xsl:template>

  <!-- ===== The laboratory table: each result against the reference of its own observation ===== -->

  <!--
    A result may stand one level deeper than the observation of its analysis, with a reference of its own. labs.xsl shows
    that reference but compares the result only with one a level up, so an abnormal result has no mark; below the first
    level it does not find the result. The rows are therefore drawn from a copy of the analysis in which each such result
    stands in an observation of the analysis itself, with its own reference, and in which a sub-analysis with several
    results that need rows of their own (ft:apart) is one sub-analysis for each. Results that share everything stay in
    one row, as on the page. Product owner, 2026-12-22.
  -->
  <xsl:template name="fl:level1">
    <xsl:param name="p" as="element()"/>
    <xsl:variable name="copy" as="element()"><xsl:apply-templates select="$p" mode="ft:own-reference"/></xsl:variable>
    <xsl:variable name="analyses" select="fl:ana($copy)"/>
    <xsl:for-each select="if ($analyses) then 1 to count($analyses) else 1">
      <xsl:call-template name="fl:level1-row">
        <xsl:with-param name="p" select="$copy"/>
        <xsl:with-param name="ana" select="$analyses[current()]"/>
        <xsl:with-param name="children" select="position() = last()"/>
      </xsl:call-template>
    </xsl:for-each>
  </xsl:template>

  <xsl:mode name="ft:own-reference" on-no-match="shallow-copy"/>

  <xsl:template match="observation[not(value)][count(entryRelationship/observation[value]) = 1 or ft:apart(entryRelationship/observation[value])]"
                mode="ft:own-reference">
    <xsl:variable name="outer" select="."/>
    <xsl:for-each select="entryRelationship/observation[value]">
      <observation xmlns="urn:hl7-org:v3">
        <xsl:copy-of select="$outer/(@*, code), (text, $outer/text)[1], value, (interpretationCode, $outer/interpretationCode)[1],
                             if (referenceRange) then referenceRange else $outer/referenceRange"/>
      </observation>
    </xsl:for-each>
  </xsl:template>

  <!-- A result with further results below it: a row for each. -->
  <xsl:template match="observation[value][entryRelationship/observation/value]" mode="ft:own-reference">
    <xsl:variable name="outer" select="."/>
    <xsl:copy><xsl:copy-of select="@*, * except entryRelationship[observation/value]"/></xsl:copy>
    <xsl:for-each select="entryRelationship/observation[value]">
      <observation xmlns="urn:hl7-org:v3">
        <xsl:copy-of select="$outer/(@*, code), text, value, interpretationCode,
                             if (referenceRange) then referenceRange else $outer/referenceRange"/>
      </observation>
    </xsl:for-each>
  </xsl:template>

  <!-- A result whose reference stands below it, in an observation without a result: the page shows it and compares nothing. -->
  <xsl:template match="observation[value][not(referenceRange)][entryRelationship/observation[not(value)]/referenceRange][not(entryRelationship/observation/value)]"
                mode="ft:own-reference">
    <xsl:copy>
      <xsl:copy-of select="@*, *, (entryRelationship/observation[referenceRange])[1]/referenceRange"/>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="entryRelationship/procedure" mode="ft:own-reference">
    <xsl:variable name="copy" as="element()"><xsl:next-match/></xsl:variable>
    <xsl:variable name="results" select="$copy/entryRelationship/observation[value]"/>
    <xsl:choose>
      <xsl:when test="ft:apart($results) or (count($results) gt 1 and count(ancestor::procedure) gt 1)">
        <xsl:for-each select="$results">
          <xsl:variable name="result" select="."/>
          <xsl:variable name="last" select="position() = last()"/>
          <xsl:for-each select="$copy">
            <xsl:copy>
              <xsl:copy-of select="@*, * except entryRelationship"/>
              <entryRelationship xmlns="urn:hl7-org:v3"><xsl:copy-of select="$result"/></entryRelationship>
              <xsl:if test="$last"><xsl:copy-of select="entryRelationship[not(observation/value)]"/></xsl:if>
            </xsl:copy>
          </xsl:for-each>
        </xsl:for-each>
      </xsl:when>
      <xsl:otherwise><xsl:sequence select="$copy"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Whether results of one analysis need a row each: one row has one reference, one unit and one note. -->
  <xsl:function name="ft:apart" as="xs:boolean">
    <xsl:param name="results" as="element()*"/>
    <xsl:sequence select="count($results) gt 1 and (exists($results/(referenceRange, text, interpretationCode))
                          or count(distinct-values($results/value/string(@unit))) gt 1)"/>
  </xsl:function>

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

  <xsl:function name="ft:person" as="xs:string">
    <xsl:param name="name" as="element()?"/>
    <xsl:sequence select="if ($name/(given, family)) then ft:join(($name/given, $name/family) ! ft:s(.), ' ') else ft:s($name)"/>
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

  <xsl:function name="ft:diagnosis-text" as="xs:string">
    <xsl:param name="v" as="element()?"/>
    <xsl:sequence select="if (empty($v)) then '' else if ($v/@code and ft:name($v) != $v/@code) then $v/@code || ' - ' || ft:name($v) else ft:name($v)"/>
  </xsl:function>

  <xsl:template name="ft:diagnosis">
    <xsl:param name="v" as="element()*"/>
    <xsl:for-each select="$v[1]">
      <xsl:choose>
        <xsl:when test="@code and ft:name(.) != @code"><b><xsl:value-of select="@code"/> - </b><xsl:value-of select="ft:name(.)"/></xsl:when>
        <xsl:otherwise><xsl:value-of select="ft:name(.)"/></xsl:otherwise>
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
        else if (empty($v/*)) then $ft:NONE
        else $ft:UNREADABLE"/>
  </xsl:function>

  <!-- The results of an observation: its values, its text, or whether it is denied. -->
  <xsl:function name="ft:results" as="xs:string*">
    <xsl:param name="o" as="element()"/>
    <xsl:variable name="said" select="$o/value ! ft:value(.), $o/text ! ft:s(.)"/>
    <xsl:variable name="denied" as="xs:boolean" select="$o/@negationInd = ('true', '1')"/>
    <xsl:sequence select="if ($denied) then ('ei', $said) else if (exists($said)) then $said else if ($o/@negationInd) then 'jah' else $ft:NONE"/>
  </xsl:function>

  <!-- A date as far as the document gives it: a day, a month or a year. One that no calendar has cannot be read. -->
  <xsl:function name="ft:day" as="xs:string">
    <xsl:param name="value" as="xs:string?"/>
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

  <xsl:function name="ft:period" as="xs:string">
    <xsl:param name="t" as="element()?"/>
    <xsl:sequence select="if (empty($t)) then '' else if ($t/@value) then ft:day($t/@value) else ft:day($t/low/@value) || ' - ' || ft:day($t/high/@value)"/>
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
  <xsl:template match="br" mode="ft:lines"><br/></xsl:template>
  <xsl:template match="sub | sup" mode="ft:lines"><xsl:apply-templates select="." mode="ft:inline"/></xsl:template>
  <xsl:template match="renderMultiMedia" mode="ft:lines"><xsl:apply-templates select="." mode="ft:inline"/></xsl:template>

</xsl:stylesheet>
