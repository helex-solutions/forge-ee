<?xml version="1.0" encoding="UTF-8"?>
<!--

Stylesheet for epicrisis templates
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3" xmlns:ext="urn:hl7-EE-DL-Ext:v1">
	<!--

	Main epicrisis template which includes content rows
	-->
	<xsl:template name="structuredBody.ambEpicrisis" match="urn:structuredBody" mode="ambEpicrisis">
		<xsl:if test="../../urn:recordTarget">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:recordTarget" mode="epicrises"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="../../urn:recordTarget/urn:patientRole/urn:patient/ext:asPatientOfOtherProvider">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:recordTarget/urn:patientRole/urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization" mode="practitioner"/>
				</td>
			</tr>
		</xsl:if>
		<!-- suunaja-->
		<xsl:if test="../../urn:componentOf/urn:encompassingEncounter/urn:encounterParticipant[@typeCode='REF']/urn:assignedEntity">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:componentOf/urn:encompassingEncounter/urn:encounterParticipant[@typeCode='REF']/urn:assignedEntity" mode="refattender"/>
				</td>
			</tr>
		</xsl:if>
		<!-- saatekiri/tellimus-->
		<xsl:if test="../../urn:inFulfillmentOf/urn:order">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:inFulfillmentOf/urn:order" mode="reference"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="../../urn:componentOf/urn:encompassingEncounter">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:componentOf/urn:encompassingEncounter" mode="encompassingEncounter">
						<xsl:with-param name="encounterType" select="'amb'"/>
					</xsl:apply-templates>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='DEATH']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='DEATH']" mode="death"/>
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
		<xsl:if test="urn:component/urn:section[urn:code/@code='ANAM']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='ANAM']" mode="anamnesis"/>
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
		<!-- Taavi 20140715: [Ticket#2014071568000048] Epikriisi objektiivse leiu stiililehe viga 
		uues ja vanas mallis asendatud tingimus
		urn:component/urn:section[urn:code/@code='OBJFIND']/urn:entry/urn:observation/urn:entryRelationship/urn:observation
		tingimusega
		(urn:component/urn:section[urn:code/@code='OBJFIND']/urn:entry/urn:observation/urn:entryRelationship/urn:observation or urn:component/urn:section[urn:code/@code='OBJFIND']/urn:entry/urn:observation/urn:code) 
		-->
		<!--Objektiivse leiu uus mall-->
		<xsl:if test="urn:component/urn:section[urn:code/@code='OBJFIND'] and (urn:component/urn:section[urn:code/@code='OBJFIND']/urn:entry/urn:observation/urn:entryRelationship/urn:observation or urn:component/urn:section[urn:code/@code='OBJFIND']/urn:entry/urn:observation/urn:code)">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='OBJFIND']" mode="objectiveFind"/>
				</td>
			</tr>
		</xsl:if>
		<!--Objektiivse leiu vana mall-->
		<xsl:if test="urn:component/urn:section[urn:code/@code='OBJFIND'] and not(urn:component/urn:section[urn:code/@code='OBJFIND']/urn:entry/urn:observation/urn:entryRelationship/urn:observation or urn:component/urn:section[urn:code/@code='OBJFIND']/urn:entry/urn:observation/urn:code)">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='OBJFIND']" mode="info"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='ANA' or urn:code/@code='SUR' or urn:code/@code='PROC' or urn:code/@code='PAT_PROC' or urn:code/@code='RG_PROC']">
			<tr>
				<td class="tableBlock">
					<!-- call template for procedures, surgery and tests -->
					<xsl:call-template name="procedures"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='IMM']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='IMM']" mode="immunization">
						<xsl:with-param name="ageGroup" select="'All'"/>
					</xsl:apply-templates>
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
		<xsl:if test="urn:component/urn:section[urn:code/@code='REGIME']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='REGIME']" mode="info"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='WORK']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='WORK']" mode="work"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='DRUG']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='DRUG']" mode="drugs"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='DOC']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='DOC']" mode="documents"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='DIR']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='DIR']" mode="ambRef"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='TELCONSULT']">
			<tr>
				<td class="tableBlock">
					<xsl:for-each select="urn:component/urn:section[urn:code/@code='TELCONSULT']/urn:entry">
						<xsl:apply-templates select="urn:act/urn:performer/urn:assignedEntity" mode="refattender"/>
					</xsl:for-each>
				</td>
			</tr>
		</xsl:if>
	</xsl:template>
</xsl:stylesheet>
