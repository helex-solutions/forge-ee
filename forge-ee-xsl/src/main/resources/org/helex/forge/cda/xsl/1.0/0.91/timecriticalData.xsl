<?xml version="1.0" encoding="UTF-8"?>
<!--

Stylesheet for timecritical data templates
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3">
	<!--

	Main timecritical data template which includes content rows
	-->
	<xsl:template name="structuredBody.timeCritical" match="urn:structuredBody" mode="timeCritical">
		
		<xsl:if test="../../urn:recordTarget/urn:patientRole/urn:patient">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:recordTarget/urn:patientRole/urn:patient" mode="timecritical"/>
				</td>
			</tr>
		</xsl:if>

		<xsl:if test="urn:component/urn:section[urn:code/@code='ALL']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='ALL']" mode="diagnoses"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='IMM']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='IMM']" mode="immunization"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='PRGN']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='PRGN']" mode="pregnancy"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='BLRH']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='BLRH']" mode="bloodRh"/>
				</td>
			</tr>
		</xsl:if>
		
		
		<xsl:if test="urn:component/urn:section[urn:code/@code='STPROC']">		
		<tr>
			<td class="tableBlock">
				<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='STPROC']" mode="statProcedures"/>
			</td>
		</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='DGNCHR']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='DGNCHR']" mode="diagnoses"/>
				</td>
			</tr>
		</xsl:if>
		
		<xsl:if test="urn:component/urn:section[urn:code/@code='DGNVIR']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='DGNVIR']" mode="diagnoses"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='TCOTHER']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='TCOTHER']" mode="otherInfo"/>
				</td>
			</tr>
		</xsl:if>	
				
	</xsl:template>
</xsl:stylesheet>
