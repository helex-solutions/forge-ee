<?xml version="1.0" encoding="UTF-8"?>
<!--

Stylesheet for caseStart templates
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3">
	<!--

	Main caseStart template which includes content rows
	-->
	<xsl:template name="structuredBody.caseStart" match="urn:structuredBody" mode="caseStart">
		
		
	<xsl:if test="../../urn:recordTarget/urn:patientRole/urn:patient">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:recordTarget/urn:patientRole/urn:patient" mode="timecritical"/>
				</td>
			</tr>
		</xsl:if>
	<xsl:if test="../../urn:componentOf[urn:encompassingEncounter/urn:code/@code='STAT']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='CASE_START']/urn:entry/urn:encounter" mode="caseStart">
						<xsl:with-param name="encounterType" select="'stat'"/>
					</xsl:apply-templates>
				</td>
			</tr>
	</xsl:if>

	<xsl:if test="../../urn:componentOf[urn:encompassingEncounter/urn:code/@code='AMB']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='CASE_START']/urn:entry/urn:encounter" mode="caseStart">
						<xsl:with-param name="encounterType" select="'amb'"/>
					</xsl:apply-templates>
				</td>
			</tr>
	</xsl:if>


	<xsl:if test="../../urn:componentOf[urn:encompassingEncounter/urn:code/@code='DAY']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='CASE_START']/urn:entry/urn:encounter" mode="caseStart">
						<xsl:with-param name="encounterType" select="'day'"/>
					</xsl:apply-templates>
				</td>
			</tr>
	</xsl:if>


	</xsl:template>
</xsl:stylesheet>