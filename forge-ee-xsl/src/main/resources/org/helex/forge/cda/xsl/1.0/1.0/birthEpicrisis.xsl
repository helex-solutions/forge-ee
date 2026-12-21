<?xml version="1.0" encoding="UTF-8"?>
<!--

Stylesheet for birthEpicrisis templates
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3">
	<!--

	Main epicrisis template which includes content rows
	-->
	<xsl:template name="structuredBody.birthEpicrisis" match="urn:structuredBody" mode="birthEpicrisis">
		
		<xsl:if test="../../urn:recordTarget/urn:realmCode[@code='PAT']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:recordTarget[urn:realmCode/@code='PAT']/urn:patientRole/urn:patient" mode="child"/>
				</td>
			</tr>
		</xsl:if>

		<xsl:if test="../../urn:recordTarget/urn:realmCode[@code='GUARD']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:recordTarget[urn:realmCode/@code='GUARD']/urn:patientRole/urn:patient" mode="mother"/>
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
		<xsl:if test="urn:component/urn:section[urn:code/@code='BHOSP']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='BHOSP']/urn:entry/urn:encounter" mode="encounter">
						<xsl:with-param name="encounterType" select="'birth'"/>
					</xsl:apply-templates>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='PRGN']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='PRGN']" mode="prgnEncounter"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='BIRTH']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='BIRTH']" mode="birthData"/>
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

		<xsl:if test="urn:component/urn:section[urn:code/@code='BSTATE']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='BSTATE']" mode="info"/>
				</td>
			</tr>
		</xsl:if>
		
		<xsl:if test="urn:component/urn:section[urn:code/@code='MANA']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='MANA']" mode="tests"/>
				</td>
			</tr>
		</xsl:if>

		<xsl:if test="urn:component/urn:section[urn:code/@code='BANA']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='BANA']" mode="birthTests"/>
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

		<xsl:if test="urn:component/urn:section[urn:code/@code='SUM']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='SUM']" mode="text"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='BLEAVESTATE']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='BLEAVESTATE']" mode="bLeaveState"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='SPEC']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='SPEC']" mode="info"/>
				</td>
			</tr>
		</xsl:if>
		



		
	</xsl:template>
</xsl:stylesheet>