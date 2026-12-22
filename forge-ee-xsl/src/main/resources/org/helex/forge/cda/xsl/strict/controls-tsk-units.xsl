<?xml version="1.0" encoding="UTF-8"?>
<!--
  The laboratory table of the description of the state of health (tsk.xsl) of 6.1 and 7.0, with the unit of each result
  beside it. The template LaboratoorsedUuringud is that of 7.0/tsk.xsl:2433 to 2594, which 6.1 has too, word for word but
  for the two cells of the unit, which call LaboriÜhik here.

  The published page writes the first unit it finds anywhere in the analysis into the first row, once among the results
  one level deeper and once among the others. So a first result 5 without a unit, before 72 mmol/L, reads 5 mmol/L, and
  5 g/L before a deeper 72 mmol/L reads "mmol/Lg/L". Product owner, 2026-12-22: a result without a unit has an empty cell,
  and none takes over the unit of another.

  Several results of one parameter are written without a space between them: 5 and 72 read 572. Such a document is
  refused.
-->
<xsl:stylesheet version="1.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:urn="urn:hl7-org:v3"
    xmlns:ext="urn:hl7-EE-DL-Ext:v1"
    exclude-result-prefixes="#all">

	<xsl:template name="LaboratoorsedUuringud">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'ANA']">
			<div id="LaboratoorsedUuringud-block" class="data-block print-toggle">
				<a id="part-LaboratoorsedUuringud" class="bookmarklink"/>
				<hr/>
				<h2>Laboratoorsed uuringud</h2>
				<br/>
				<table class="white-table">
					<tr>
						<th>Kuupäev</th>
						<th colspan="2">Nimetus ja parameeter</th>
						<th>Referentsväärtus või otsustuspiir</th>
						<th>Tulemus</th>
						<th>Ühik</th>
						<th>Viide (link tervikdokumendile)</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:procedure">
						<tr>
							<td rowspan="{count(urn:entryRelationship)}">
								<xsl:choose>
									<xsl:when test="ext:specimen/ext:productOf/ext:process/ext:effectiveTime/@value">
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="ext:specimen/ext:productOf/ext:process/ext:effectiveTime/@value"/>
										</xsl:call-template>
									</xsl:when>
									<xsl:when test="urn:effectiveTime/@value">
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
										</xsl:call-template>
									</xsl:when>
									<xsl:when test="urn:entryRelationship/urn:observation/urn:entryRelationship/urn:observation/urn:effectiveTime/@value">
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="urn:entryRelationship/urn:observation/urn:entryRelationship/urn:observation/urn:effectiveTime/@value"/>
										</xsl:call-template>
									</xsl:when>
									<xsl:when test="urn:entryRelationship/urn:observation/urn:effectiveTime/@value">
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="urn:entryRelationship/urn:observation/urn:effectiveTime/@value"/>
										</xsl:call-template>
									</xsl:when>
									<xsl:otherwise>
										<xsl:text> </xsl:text>
									</xsl:otherwise>
								</xsl:choose>
							</td>
							<!-- Nimetus -->
							<td rowspan="{count(urn:entryRelationship)}">
								<xsl:for-each select="urn:code">
									<span class="show-text-in-print">
										<xsl:value-of select="@code"/>
										- </span>
									<xsl:value-of select="@displayName"/>
								</xsl:for-each>
							</td>
							<!-- Parameeter -->
							<td>
								<xsl:for-each select="urn:entryRelationship[1]/urn:observation/urn:code[not(@code = 'ANA')]">
									<span class="show-text-in-print">
										<xsl:value-of select="@code"/>
										- </span>
									<xsl:value-of select="@displayName"/>
								</xsl:for-each>
							</td>
							<!-- Referentsväärtus või otsustuspiir -->
							<td>
								<xsl:for-each select="urn:entryRelationship[1]/urn:observation/urn:referenceRange/urn:observationRange/urn:text">
									<xsl:call-template name="Referents">
										<xsl:with-param name="ref" select="."/>
									</xsl:call-template>
								</xsl:for-each>
								<xsl:for-each select="urn:entryRelationship[1]/urn:observation/urn:referenceRange/urn:observationRange/urn:value">
									<xsl:call-template name="Referents">
										<xsl:with-param name="ref" select="."/>
									</xsl:call-template>
								</xsl:for-each>
							</td>
							<!-- Tulemus -->
							<td>
								<xsl:for-each select="urn:entryRelationship[1]/urn:observation/urn:entryRelationship/urn:observation/urn:value">
									<xsl:call-template name="LaboriVäärtus">
										<xsl:with-param name="andmed" select="."/>
										<xsl:with-param name="kuva" select="'true'"/>
									</xsl:call-template>
								</xsl:for-each>
								<xsl:for-each select="urn:entryRelationship[1]/urn:observation/urn:value">
									<xsl:call-template name="LaboriVäärtus">
										<xsl:with-param name="andmed" select="."/>
										<xsl:with-param name="kuva" select="'true'"/>
									</xsl:call-template>
								</xsl:for-each>
							</td>
							<!-- Ühik -->
							<td>
								<xsl:for-each select="urn:entryRelationship[1]/urn:observation">
									<xsl:call-template name="LaboriÜhik"/>
								</xsl:for-each>
							</td>
							<!-- Viide (link tervikdokumendile) -->
							<td rowspan="{count(urn:entryRelationship)}">
								<a>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:code/@displayName"/>
									<xsl:text> nr </xsl:text>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:id/@extension"/>
								</a>
							</td>
						</tr>
						<xsl:for-each select="urn:entryRelationship">
							<xsl:if test="position() > 1">
								<tr>
									<td>
										<xsl:for-each select="urn:observation/urn:code[not(@code = 'ANA')]">
											<span class="show-text-in-print">
												<xsl:value-of select="@code"/> - </span>
											<xsl:value-of select="@displayName"/>
										</xsl:for-each>
									</td>
									<td>
										<xsl:for-each select="urn:observation/urn:referenceRange/urn:observationRange/urn:text">
											<xsl:call-template name="Referents">
												<xsl:with-param name="ref" select="."/>
											</xsl:call-template>
										</xsl:for-each>
										<xsl:for-each select="urn:observation/urn:referenceRange/urn:observationRange/urn:value">
											<xsl:call-template name="Referents">
												<xsl:with-param name="ref" select="."/>
											</xsl:call-template>
										</xsl:for-each>
									</td>
									<td>
										<xsl:for-each select="urn:observation/urn:entryRelationship/urn:observation/urn:value">
											<xsl:call-template name="LaboriVäärtus">
												<xsl:with-param name="andmed" select="."/>
												<xsl:with-param name="kuva" select="'true'"/>
											</xsl:call-template>
										</xsl:for-each>
										<xsl:for-each select="urn:observation/urn:value">
											<xsl:call-template name="LaboriVäärtus">
												<xsl:with-param name="andmed" select="."/>
												<xsl:with-param name="kuva" select="'true'"/>
											</xsl:call-template>
										</xsl:for-each>
									</td>
									<!-- Ühik -->
									<td>
										<xsl:for-each select="urn:observation">
											<xsl:call-template name="LaboriÜhik"/>
										</xsl:for-each>
									</td>
								</tr>
							</xsl:if>
						</xsl:for-each>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>

  <!--
    The unit of the result of this parameter: its own, or the one these documents give in a second value that holds
    nothing else, beside a result written as text. A value says something when it has a number, a name, a code or a text.
  -->
  <xsl:template name="LaboriÜhik">
    <xsl:variable name="values" select="urn:entryRelationship/urn:observation/urn:value | urn:value"/>
    <xsl:variable name="results" select="$values[normalize-space(.) != '' or descendant-or-self::*[normalize-space(@value) != '' or normalize-space(@code) != '' or normalize-space(@displayName) != '']]"/>
    <xsl:choose>
      <xsl:when test="count($results) &gt; 1">
        <xsl:value-of select="error(QName('urn:forge-strict', 'forge:UNSAFE_FIDELITY'), 'several results of one parameter, which the page joins')"/>
      </xsl:when>
      <xsl:when test="$results">
        <xsl:value-of select="($results/@unit | $results/../urn:value[not($results/@unit[. != ''])]/@unit)[. != '']"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$values/@unit"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

</xsl:stylesheet>
