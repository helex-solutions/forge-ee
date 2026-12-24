<?xml version="1.0" encoding="UTF-8"?>
<!--
  Draws the results of a health certificate (certificatemain.xsl 4.0 to 9.0) that the published page would lose, join or
  give to the wrong reading, and leaves every other result to the published commonBlocks.xsl. It uses the template
  forge-words of controls-declaration.xsl, which stands in the same entries.

  - Blood pressure: the page writes the first reading of an arm once for each reading of it, so 111/71 and 222/82 read
    111/71 twice. Here each systolic value stands with its own diastolic one: the readings of an arm are taken
    two by two in the order of the document, when each two are a systolic and a diastolic value and the same one comes first
    every time, and when no two carry times that differ. Else nobody can tell which belong together, and the unprocessable words stand for every diastolic value of the
    arm.
  - Pulse: the page writes "lööki/min" whatever the unit is. A pulse in another unit, or a second one, has the words in its own
    cell, and the blood pressures beside it stay.
  - Clinical blood count: the published table, with the words in a cell whose result, reference or name would be lost. It
    marks no abnormal result, which a note before the table says.
  - Any other result that is not on the page as it stands in the document has the words in its cell: a second value, one
    in a unit that is left out, a body mass index of other parts than kg and m2, which the page writes as kg/m²,
    or the result of an examination that the page does not know, of which it writes the name alone.
  - The form of 4.0 records which limit a result exceeds, and whether a disease is a relative or an absolute
    contraindication. The page has neither, and calls every contraindication absolute, by the name of the list. The words
    stand beside the result, and beside a contraindication whose recorded kind is not the one of the list.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:urn="urn:hl7-org:v3" xmlns:fc="urn:forge-strict:certificate"
    exclude-result-prefixes="#all">

  <!-- What a value says, in pieces that the page must have: numbers, units, a name, a text. -->
  <xsl:function name="fc:pieces" as="xs:string*">
    <xsl:param name="value" as="element()"/>
    <xsl:variable name="named" select="$value/@displayName[normalize-space(.)]"/>
    <xsl:sequence select="($value/descendant-or-self::*/(@value | @unit[not(. = '1')]), if ($named) then $named else $value/@code, $value[not(*)]/text())
        ! normalize-space(.)[. != '']"/>
  </xsl:function>

  <!-- The words of a drawn part, by the places it writes them to, so that two cells do not make one word. -->
  <xsl:function name="fc:words" as="xs:string">
    <xsl:param name="drawn" as="node()*"/>
    <xsl:sequence select="concat(' ', normalize-space(string-join($drawn/descendant-or-self::text(), ' ')), ' ')"/>
  </xsl:function>

  <!-- Whether the page has all of a value. A yes or no it writes in words, and the index and the pulse in units of its own. -->
  <xsl:function name="fc:drawn" as="xs:boolean">
    <xsl:param name="value" as="element()"/>
    <xsl:param name="words" as="xs:string"/>
    <xsl:variable name="code" select="string($value/../urn:code[1]/@code)"/>
    <xsl:sequence select="
        if ($code = '704422003') then contains($words, if ($value/@value = 'true') then ' JAH ' else if ($value/@value = 'false') then ' EI ' else ' ? ')
        else if ($code = '60621009') then exists($value[count(urn:numerator) = 1 and count(urn:denominator) = 1]
            [urn:numerator[normalize-space(@unit) = 'kg']/@value[. castable as xs:decimal][number(.) gt 0]]
            [urn:denominator[normalize-space(@unit) = ('m2', 'm^2', 'm²')]/@value[. castable as xs:decimal][number(.) gt 0]])
        else every $piece in fc:pieces($value)[not($code = '364075005' and lower-case(.) = ('1/min', '/min', '{beats}/min', '{beat}/min', '{lööki}/min', 'lööki/min', 'bpm'))] satisfies contains($words, concat(' ', $piece, ' '))"/>
  </xsl:function>

  <!-- A state of health has a cell for each of its findings, which comes here by itself. -->
  <xsl:template match="urn:observation[not(urn:code/@code = '64049009')]" mode="observationvalue" priority="2">
    <xsl:variable name="drawn">
      <xsl:next-match/>
    </xsl:variable>
    <xsl:variable name="words" select="fc:words($drawn)"/>
    <!-- A pulse is looked for in its own cell: a blood pressure beside it may have the same number or unit. -->
    <xsl:variable name="pulse" select="($drawn//td[fc:is-pulse(.)] ! fc:words(.), $words)[1]"/>
    <xsl:variable name="readings" select=".[urn:code/@code != '66202'], .//urn:observation[not(urn:code/@code = ('271649006', '271650006'))]"/>
    <xsl:variable name="lost" select="$readings[count(urn:value[exists(fc:pieces(.))]) gt 1
        or (some $value in urn:value[exists(fc:pieces(.))] satisfies not(fc:drawn($value, if (urn:code/@code = '364075005') then $pulse else $words)))]"/>
    <!-- The cells of the sight of each eye and of the pulse, which the page writes in this order, one for each code: a limit
         that one of them exceeds has the words in its cell. -->
    <xsl:variable name="own" select="urn:entryRelationship/urn:observation"/>
    <xsl:variable name="codes" select="('386709002', '386708005', '420050001', '397535006', '397534005', '397536007', '364075005')[. = $own/urn:code/@code]"/>
    <xsl:variable name="cells" select="$drawn//td[normalize-space(preceding-sibling::td[1]) = ('parem silm', 'vasak silm',
        'korrigeerimata binokulaarselt', 'korrigeeritult binokulaarselt', 'Pulss ehk löögisagedus')]"/>
    <xsl:variable name="celled" select="$own[count($cells) = count($codes)][urn:code/@code = $codes][fc:limits(.)]"/>
    <xsl:variable name="limited" select="for $n in 1 to count($codes) return $cells[$n][$celled/urn:code/@code = $codes[$n]]"/>
    <xsl:choose>
      <xsl:when test="$lost[not(urn:code/@code = '364075005')] or $lost and not($drawn//td[fc:is-pulse(.)])">
        <xsl:call-template name="forge-words"/>
      </xsl:when>
      <xsl:when test="$lost or $limited">
        <xsl:apply-templates select="$drawn" mode="fc:cells">
          <xsl:with-param name="lost" select="$drawn//td[fc:is-pulse(.)][$lost]" tunnel="yes"/>
          <xsl:with-param name="limited" select="$limited" tunnel="yes"/>
        </xsl:apply-templates>
        <xsl:if test="($readings except $celled)[fc:limits(.)]"><xsl:call-template name="fc:limit"/></xsl:if>
      </xsl:when>
      <xsl:otherwise>
        <xsl:next-match/>
        <xsl:if test="$readings[fc:limits(.)]"><xsl:call-template name="fc:limit"/></xsl:if>
      </xsl:otherwise>
    </xsl:choose>
    <!-- A diastolic value without any systolic one, for which the page has no row. -->
    <xsl:if test=".//urn:observation[urn:code/@code = '271650006'][urn:value[exists(fc:pieces(.))]][not(fc:readings(.)[urn:code/@code = '271649006'])]">
      <xsl:text> </xsl:text>
      <xsl:call-template name="forge-words"/>
    </xsl:if>
  </xsl:template>

  <!-- The cell of the pulse on the drawn page, which stands beside its title. -->
  <xsl:function name="fc:is-pulse" as="xs:boolean">
    <xsl:param name="cell" as="element()"/>
    <xsl:sequence select="$cell/preceding-sibling::td[1]/normalize-space(.) = 'Pulss ehk löögisagedus'"/>
  </xsl:function>
  <xsl:template match="node()" mode="fc:cells">
    <xsl:param name="lost" as="element()*" tunnel="yes"/>
    <xsl:param name="limited" as="element()*" tunnel="yes"/>
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <xsl:choose>
        <xsl:when test="exists(. intersect $lost)"><xsl:call-template name="forge-words"/></xsl:when>
        <xsl:otherwise><xsl:apply-templates mode="#current"/></xsl:otherwise>
      </xsl:choose>
      <xsl:if test="exists(. intersect $limited)"><xsl:call-template name="fc:limit"/></xsl:if>
    </xsl:copy>
  </xsl:template>

  <!-- Whether a result has a limit that it exceeds. -->
  <xsl:function name="fc:limits" as="xs:boolean">
    <xsl:param name="reading" as="element()"/>
    <xsl:sequence select="exists($reading/urn:reference/urn:externalObservation/urn:code[@code or @displayName])"/>
  </xsl:function>
  <xsl:template name="fc:limit">
    <xsl:text> </xsl:text>
    <xsl:call-template name="forge-words"/>
  </xsl:template>

  <!--
    The diseases with their contraindications. The titles of these on the drawn page are the codes of the document in the
    same order; the words stand beside the title of one whose recorded kind the page leaves out.
  -->
  <xsl:template match="urn:section[urn:entry/urn:observation/urn:reference/urn:externalObservation/urn:code/urn:qualifier]" mode="pastDiagnoses" priority="1">
    <xsl:variable name="drawn">
      <xsl:next-match/>
    </xsl:variable>
    <xsl:variable name="codes" select="urn:entry/urn:observation/urn:reference/urn:externalObservation/urn:code"/>
    <xsl:variable name="titles" select="$drawn/table/tr/td[3]/span"/>
    <xsl:apply-templates select="$drawn" mode="fc:kind">
      <xsl:with-param name="marked" select="for $n in 1 to count($titles) return $titles[$n][fc:kind-is-lost($codes[$n])]" tunnel="yes"/>
    </xsl:apply-templates>
  </xsl:template>
  <!-- An absolute contraindication (56136002) in a list of absolute ones is what the page says. -->
  <xsl:function name="fc:kind-is-lost" as="xs:boolean">
    <xsl:param name="code" as="element()"/>
    <xsl:sequence select="exists($code/urn:qualifier[not(urn:value/@code = '56136002' and contains(lower-case($code/@codeSystemName), 'absoluut'))])"/>
  </xsl:function>
  <xsl:template match="node()" mode="fc:kind">
    <xsl:param name="marked" as="element()*" tunnel="yes"/>
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <xsl:apply-templates mode="#current"/>
    </xsl:copy>
    <xsl:if test="exists(. intersect $marked)"><xsl:call-template name="fc:limit"/></xsl:if>
  </xsl:template>

  <!-- The blood pressures of the arm of a reading, itself included, in the order of the document. -->
  <xsl:function name="fc:readings" as="element()*">
    <xsl:param name="reading" as="element()"/>
    <xsl:sequence select="$reading/../../urn:entryRelationship/urn:observation[urn:code/@code = ('271649006', '271650006')]
        [fc:arm(.) = fc:arm($reading)]"/>
  </xsl:function>
  <!-- An arm without a code is known by its name. A reading that is denied has the sign of the renderer before both, and its
       arm is still the one of the valid value beside it. -->
  <xsl:function name="fc:arm" as="xs:string">
    <xsl:param name="reading" as="element()"/>
    <xsl:sequence select="replace(string($reading/urn:targetSiteCode/(@code, @displayName)[normalize-space(.)][1]), '^\p{Co}+', '')"/>
  </xsl:function>
  <!-- The minute at which a reading was taken, when it says so. -->
  <xsl:function name="fc:minute" as="xs:string?">
    <xsl:param name="reading" as="element()?"/>
    <xsl:sequence select="$reading/urn:effectiveTime[1]/@value[normalize-space(.)] ! substring(normalize-space(.), 1, 12)"/>
  </xsl:function>

  <!-- A number and its unit, as the page writes them; the words when there is more or something else. -->
  <xsl:template name="fc:number">
    <xsl:variable name="said" select="urn:value[exists(fc:pieces(.))]"/>
    <xsl:choose>
      <xsl:when test="count($said) gt 1 or $said[not(normalize-space(@value)) or exists((* | text())[normalize-space(.)]) or */@value]">
        <xsl:call-template name="forge-words"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$said/@value"/>
        <xsl:text>  </xsl:text>
        <xsl:value-of select="$said/@unit"/>
        <xsl:if test="fc:limits(.)"><xsl:call-template name="fc:limit"/></xsl:if>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Called for each systolic value. -->
  <xsl:template name="vererohk">
    <xsl:param name="kasi"/>
    <xsl:variable name="readings" select="fc:readings(.)"/>
    <xsl:variable name="systolic" select="$readings[urn:code/@code = '271649006']"/>
    <xsl:variable name="diastolic" select="$readings[urn:code/@code = '271650006']"/>
    <xsl:variable name="alternate" select="count($systolic) = count($diastolic)
        and (every $place in 2 to count($readings) satisfies ($readings[$place] intersect $systolic or $readings[$place - 1] intersect $systolic)
          and ($readings[$place] intersect $diastolic or $readings[$place - 1] intersect $diastolic))
        and (every $n in 1 to count($systolic) satisfies not(fc:minute($readings[2 * $n - 1]) != fc:minute($readings[2 * $n])))"/>
    <xsl:variable name="pair" select="count($readings[. &lt;&lt; current()]) idiv 2"/>
    <xsl:variable name="own" select="$readings[$alternate][(position() - 1) idiv 2 = $pair] intersect $diastolic"/>
    <xsl:variable name="told" select="$alternate or empty($diastolic)"/>
    <tr class="rowValue">
      <td class="rowTitle" valign="top">
        <xsl:text>vererõhk</xsl:text>
        <xsl:if test="$kasi">
          <xsl:text> - </xsl:text>
          <!-- The arm of a denied value is withheld, but not that of a valid one beside it. -->
          <xsl:value-of select="((., $own)/urn:targetSiteCode/@displayName[not(matches(., '^\p{Co}'))])[1]"/>
          <xsl:if test="every $name in (., $own)/urn:targetSiteCode/@displayName satisfies matches($name, '^\p{Co}')"><xsl:value-of select="urn:targetSiteCode/@displayName"/></xsl:if>
        </xsl:if>
      </td>
    </tr>
    <tr class="rowValue">
      <td class="rowTitle">süstoolne</td>
      <td class="rowValue"><xsl:call-template name="fc:number"/></td>
    </tr>
    <tr class="rowValue">
      <td class="rowTitle">diastoolne</td>
      <td class="rowValue">
        <xsl:choose>
          <xsl:when test="$told"><xsl:for-each select="$own"><xsl:call-template name="fc:number"/></xsl:for-each></xsl:when>
          <xsl:otherwise><xsl:call-template name="forge-words"/></xsl:otherwise>
        </xsl:choose>
      </td>
    </tr>
  </xsl:template>

  <!-- The clinical blood count, as published; the page takes the first of each thing it reads. -->
  <xsl:template match="urn:observation[urn:code/@code = '66202']" mode="observationvalue" priority="3">
    <table>
      <tr class="rowTitle">
        <th>Parameeter</th>
        <th>Tulemus</th>
        <th>Referentsväärtus</th>
      </tr>
      <xsl:for-each select="urn:entryRelationship/urn:observation">
        <xsl:variable name="names" select="urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code/@displayName[normalize-space(.)]"/>
        <xsl:variable name="said" select="urn:value[exists(fc:pieces(.))]"/>
        <xsl:variable name="text" select="normalize-space($said[1])"/>
        <xsl:variable name="ranges" select="urn:referenceRange/urn:observationRange[urn:text[normalize-space(.)] or urn:value[exists(fc:pieces(.))]]"/>
        <xsl:variable name="bounds" select="$ranges/urn:value/(urn:low | urn:high)[@value]"/>
        <xsl:variable name="units" select="distinct-values(($ranges/urn:value/@unit, $bounds/@unit)[normalize-space(.)])"/>
        <tr>
          <td class="rowValue">
            <xsl:choose>
              <xsl:when test="count($names) = 1"><xsl:value-of select="$names"/></xsl:when>
              <xsl:otherwise><xsl:call-template name="forge-words"/></xsl:otherwise>
            </xsl:choose>
          </td>
          <td class="rowValue">
            <xsl:choose>
              <xsl:when test="urn:value[@nullFlavor][not(@value or @displayName or @code or * or normalize-space(.))] and count(urn:value) = 1">
                <xsl:call-template name="forge-not-recorded"/>
              </xsl:when>
              <xsl:when test="count($said) gt 1 or $said[*/@value or @displayName or @code or @value and normalize-space(.) or not(@value) and @unit]">
                <xsl:call-template name="forge-words"/>
              </xsl:when>
              <xsl:when test="$said/@value">
                <xsl:value-of select="$said/@value"/>
                <xsl:text> </xsl:text>
                <xsl:value-of select="$said/@unit"/>
              </xsl:when>
              <xsl:otherwise>
                <xsl:value-of select="$text"/>
                <xsl:text> </xsl:text>
                <xsl:value-of select="(urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:desc)[1]"/>
              </xsl:otherwise>
            </xsl:choose>
            <xsl:if test="fc:limits(.)"><xsl:call-template name="fc:limit"/></xsl:if>
          </td>
          <td class="rowValue">
            <xsl:choose>
              <xsl:when test="empty($ranges)"/>
              <xsl:when test="count($ranges) gt 1 or count($units) gt 1">
                <xsl:call-template name="forge-words"/>
              </xsl:when>
              <xsl:when test="count($ranges/urn:text[normalize-space(.)]) = 1">
                <xsl:value-of select="$ranges/urn:text[normalize-space(.)]"/>
              </xsl:when>
              <!-- A lower and an upper bound. With one alone the page writes " - 5", which reads as a number below zero. -->
              <xsl:when test="count($ranges/urn:value) = 1 and count($bounds/self::urn:low) = 1 and count($bounds/self::urn:high) = 1">
                <xsl:value-of select="$bounds/self::urn:low/@value"/>
                <xsl:text> - </xsl:text>
                <xsl:value-of select="$bounds/self::urn:high/@value"/>
                <xsl:text> </xsl:text>
                <xsl:value-of select="if ($ranges/urn:value/@unit[normalize-space(.)]) then $ranges/urn:value/@unit else $units[not(. = $said/@unit)]"/>
              </xsl:when>
              <xsl:otherwise><xsl:call-template name="forge-words"/></xsl:otherwise>
            </xsl:choose>
          </td>
        </tr>
      </xsl:for-each>
    </table>
    <!-- The assessment of the count in words; anything else in its value has no place on the page. -->
    <xsl:for-each select="urn:value[exists(fc:pieces(.))]">
      <xsl:choose>
        <xsl:when test="@value or @displayName or @code or * or preceding-sibling::urn:value[exists(fc:pieces(.))]"><xsl:call-template name="forge-words"/></xsl:when>
        <xsl:otherwise><xsl:value-of select="."/></xsl:otherwise>
      </xsl:choose>
      <xsl:text> </xsl:text>
    </xsl:for-each>
  </xsl:template>

</xsl:stylesheet>
