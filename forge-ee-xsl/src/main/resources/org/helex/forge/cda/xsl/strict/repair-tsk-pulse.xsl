<?xml version="1.0" encoding="UTF-8"?>
<!--
  The blood pressure and the pulse of the description of the state of health (tsk.xsl 6.1 to 9.0), with a space between
  the number and its unit.

  The published template ObjektiivneLeidSyda (7.0/tsk.xsl:3245 to 3296, the same in the others) writes them without one, so a
  pulse of 65 with the unit 1/min reads 651/min. The publisher put the space into the same two lines of ambulatoorne.xsl
  6.0. This is the template of tsk.xsl 7.0 word for word but for the two spaces.
-->
<xsl:stylesheet version="1.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:urn="urn:hl7-org:v3"
    exclude-result-prefixes="urn">

	<xsl:template name="ObjektiivneLeidSyda">
		<xsl:param name="parentpos"/>
		<xsl:param name="values"/>
		<xsl:param name="parentcounts"/>
		<xsl:param name="kuup"/>
		<xsl:param name="readKokku"/>
		<xsl:for-each select="$values">
			<tr>
				<xsl:if test="position() = 1 and $parentcounts = 0">
					<td>
						<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$kuup"/>
						</xsl:call-template>
					</td>
				</xsl:if>
				<td>
					<xsl:if test="urn:interpretationCode/@code = 'FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}syda{position()}" class="finding-openable finding-openable-leid{$parentpos} obj-finding">
						<!-- vererõhk -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = '392570002']">
							<xsl:value-of select="urn:code/@displayName"/>
							<br/>
							<xsl:for-each select="urn:entryRelationship/urn:observation">
								<xsl:value-of select="urn:code/@displayName"/>, <xsl:value-of select="urn:targetSiteCode/@displayName"/>: <xsl:value-of select="urn:value/@value"/>
								<xsl:text> </xsl:text>
							<xsl:value-of select="urn:value/@unit"/>
								<br/>
							</xsl:for-each>
						</xsl:for-each>
						<!-- pulss -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = '364075005']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:value/@value"/>
							<xsl:text> </xsl:text>
							<xsl:value-of select="urn:value/@unit"/>
							<br/>
						</xsl:for-each>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}syda{position()}" class="table-cell-cover table-cell-cover-leid{$parentpos}"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}syda{position()}" type="checkbox" class="leid-checkbox leid-checkbox-leid{$parentpos} opening-checkbox"/>
					<label for="check-leid-{$parentpos}syda{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>

</xsl:stylesheet>
