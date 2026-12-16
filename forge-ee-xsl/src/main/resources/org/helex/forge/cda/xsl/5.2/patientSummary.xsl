<?xml version="1.0" encoding="UTF-8"?>
<!--

Stylesheet for timecritical data templates
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3">
	<xsl:import href="PS/cdaCommon.xsl"/>
	<xsl:import href="PS/cdaMedicalDevices.xsl"/>
	<xsl:import href="PS/cdaSurgicalProcedures.xsl"/>
	<xsl:import href="PS/cdaAlerts.xsl"/>
	<xsl:import href="PS/cdaCurrentProblems.xsl"/>
	<xsl:import href="PS/cdaMedicationSummary.xsl"/>
	<!--

	Main PS data template which includes content rows
	-->
	<xsl:template name="structuredBody.patientSummary" match="urn:structuredBody" mode="patientSummary">
		<!-- Autor -->
		<xsl:if test="../../urn:author">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:author/urn:assignedAuthor/urn:representedOrganization"/>
				</td>
			</tr>
		</xsl:if>
		<!--Patsient-->
		<xsl:if test="../../urn:recordTarget">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:recordTarget" mode="epicrises"/>
				</td>
			</tr>
		</xsl:if>
		<!--Kontaktisikud-->
		<xsl:if test="../../urn:participant[urn:associatedEntity/@classCode='ECON'][1]">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:participant[urn:associatedEntity/@classCode='ECON'][1]" mode="contacts_PS"/>
				</td>
			</tr>
		</xsl:if>
		<!--Perearst-->
		<xsl:if test="../../urn:participant[urn:functionCode/@code='PCP']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:participant[urn:functionCode/@code='PCP']/urn:associatedEntity" mode="caregiver_PS"/>
				</td>
			</tr>
		</xsl:if>
		<tr>
			<td class="tableBlock">
				<table>
					<tr>
						<td class="dataTableCell">
							<!--CurrenT Problems -->	
							<xsl:call-template name="currentProblems"/>
						</td>
					</tr>
					<tr>
						<td class="dataTableCell">
							<!--Medication Summary -->	
							<xsl:call-template name="medicationSummary"/>
						</td>
					</tr>
					<tr>
						<td class="dataTableCell">
							<!--Medical Devices Summary -->	
							<xsl:call-template name="medicalDevices"/>
						</td>
					</tr>
					<tr>
						<td class="dataTableCell">
							<!--surgical Procedures -->	
							<xsl:call-template name="surgicalProcedures"/>
						</td>
					</tr>
					<tr>
						<td class="dataTableCell">
							<!-- ALERTS -->
							<xsl:call-template name="alerts"/>
						</td>
					</tr>
					
				</table>
			</td>
		</tr>
	</xsl:template>
</xsl:stylesheet>
