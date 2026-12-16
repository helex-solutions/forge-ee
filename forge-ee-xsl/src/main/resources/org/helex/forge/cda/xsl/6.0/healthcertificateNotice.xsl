<?xml version="1.0" encoding="UTF-8"?>
<!--

Sylesheet for patient documents
consists root template and header templates
-->
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3" xmlns:ext="urn:hl7-EE-DL-Ext:v1">
	<xsl:template name="structuredBody.healthcertificateNotice" match="urn:structuredBody" mode="healthcertificateNotice">
		<!--Patsient-->
		<xsl:if test="../../urn:recordTarget">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:recordTarget" mode="epicrises"/>
				</td>
			</tr>
		</xsl:if>
		<!--Uuringud-->
			<tr>
				<td class="tableBlock">
										<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='TTPROC']" mode="addprocedures">
												<xsl:with-param name="showReference" select="not(count(urn:component/urn:section[urn:code/@code='TTPROC']/urn:entry/urn:observation/urn:reference/urn:externalDocument)=0)"/>		
												<xsl:with-param name="showPerformer" select="not(count(urn:component/urn:section[urn:code/@code='TTPROC']/urn:entry/urn:observation/urn:performer)=0)"/>								
										</xsl:apply-templates>
									</td>
								
			</tr>
		<tr>
			<td>&#160;</td>
		</tr>
		<!--Tervisedeklaratsioon-->
		<xsl:if test="urn:component/urn:section[urn:code/@code='404684003']/urn:component/urn:section[urn:code/@code='307294006']">
			<tr>
				<td>
					<fieldset>
						<legend class="blockTitle">Tervisedeklaratsioon</legend>
						<table>
							<tr>
								<td colspan="2">&#160;</td>
							</tr>
							<xsl:if test="urn:component/urn:section[urn:code/@code='404684003']/urn:component/urn:section[urn:code/@code='307294006']/urn:entry/urn:observation/urn:id/@extension">
								<tr>
									<td class="rowTitle">Number</td>
									<td class="rowValue">
										<xsl:value-of select="urn:component/urn:section[urn:code/@code='404684003']/urn:component/urn:section[urn:code/@code='307294006']/urn:entry/urn:observation/urn:id/@extension"/>
									</td>
								</tr>
							</xsl:if>
							<xsl:if test="urn:component/urn:section[urn:code/@code='404684003']/urn:component/urn:section[urn:code/@code='307294006']/urn:entry/urn:observation/urn:author/urn:time/@value">
								<tr>
									<td class="rowTitle">Koostamise kuupäev</td>
									<td class="rowValue">
										<xsl:call-template name="dateFormat">
											<xsl:with-param name="date" select="urn:component/urn:section[urn:code/@code='404684003']/urn:component/urn:section[urn:code/@code='307294006']/urn:entry/urn:observation/urn:author/urn:time/@value"/>
										</xsl:call-template>
									</td>
								</tr>
							</xsl:if>
							<xsl:if test="urn:component/urn:section[urn:code/@code='404684003']/urn:component/urn:section[urn:code/@code='307294006']/urn:entry/urn:observation/urn:statusCode/@code='new'">
								<tr>
									<td class="rowTitle" colspan="2">Koostamisel</td>
								</tr>
							</xsl:if>
						</table>
					</fieldset>
				</td>
			</tr>
		</xsl:if>
	</xsl:template>
</xsl:stylesheet>
