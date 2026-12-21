<?xml version="1.0" encoding="UTF-8"?>
<!--

Stylesheet for statistics summary
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3">
	<!--

	Main statistics summary template which includes content rows
	-->
	<xsl:template name="structuredBody.stat" match="urn:structuredBody" mode="stat">
		

		<xsl:if test="../../urn:recordTarget">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:recordTarget/urn:patientRole" mode="stat"/>
				</td>
			</tr>
		</xsl:if>

		<xsl:if test="urn:component/urn:section[urn:code/@code='FAM']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='FAM']/urn:entry/urn:act/urn:performer/urn:assignedEntity" mode="attender"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='REF']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='REF']/urn:entry/urn:act/urn:performer/urn:assignedEntity" mode="refattender"/>
				</td>
			</tr>
		</xsl:if>

		<xsl:if test="../../urn:componentOf[urn:encompassingEncounter/urn:code/@code='STAT']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='HOSP']/urn:entry/urn:encounter" mode="encounter">
						<xsl:with-param name="encounterType" select="'statStat'"/>
					</xsl:apply-templates>
				</td>
			</tr>
		</xsl:if>

		<xsl:if test="../../urn:componentOf[urn:encompassingEncounter/urn:code/@code='AMB']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='AMBS']/urn:entry/urn:encounter" mode="encounter">
						<xsl:with-param name="encounterType" select="'statAmb'"/>
					</xsl:apply-templates>
				</td>
			</tr>
		</xsl:if>


		<xsl:if test="../../urn:componentOf[urn:encompassingEncounter/urn:code/@code='DAY']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='DAY']/urn:entry/urn:encounter" mode="encounter">
						<xsl:with-param name="encounterType" select="'statDay'"/>
					</xsl:apply-templates>
				</td>
			</tr>
		</xsl:if>











		<xsl:if test="urn:component/urn:section[urn:code/@code='STATE']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='STATE']" mode="state"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='DGN']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='DGN']" mode="epicrisisDiagnoses"/>
				</td>
			</tr>
		</xsl:if>
	

		
		
<tr>
			<td class="tableBlock">
				<xsl:call-template name="procedures">
					<xsl:with-param name="dontShowText" select="'true'"/>
				</xsl:call-template>
			</td>
		</tr>

	</xsl:template>
</xsl:stylesheet>
