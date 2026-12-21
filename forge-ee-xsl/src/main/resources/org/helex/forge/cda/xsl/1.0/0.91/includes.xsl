<?xml version="1.0" encoding="UTF-8"?>
<!--

Stylesheet for epicrisis templates
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3">
	<xsl:include href="formatting.xsl"/>
	<xsl:include href="commonBlocks.xsl"/>
	<xsl:include href="narrativeBlocks.xsl"/>
	<xsl:include href="epicrisis.xsl"/>
	<xsl:include href="timecriticalData.xsl"/>
	<xsl:include href="stat.xsl"/>
	<xsl:include href="ambEpicrisis.xsl"/>
	<xsl:include href="daycareEpicrisis.xsl"/>
	<xsl:include href="caseStart.xsl"/>
	<xsl:include href="caseEnd.xsl"/>
	<xsl:include href="birthEpicrisis.xsl"/>
	<xsl:include href="trust.xsl"/>


	<!--

	Select document type and apply according to template
	-->
	<xsl:template name="chooseDocument">
		<xsl:choose>
			<xsl:when test="urn:code/@code='1'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="statEpicrisis"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='2'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="ambEpicrisis"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='3'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="daycareEpicrisis"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='4'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="birthEpicrisis"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='5'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="timeCritical"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='6'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="stat"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='7'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="caseStart"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='8'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="caseEnd"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='9'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="trust"/>
			</xsl:when>


		</xsl:choose>
	</xsl:template>
</xsl:stylesheet>
