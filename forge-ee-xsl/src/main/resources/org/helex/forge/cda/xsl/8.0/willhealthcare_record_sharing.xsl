<?xml version="1.0" encoding="UTF-8"?>
<!--

Sylesheet for patient documents
consists root template and header templates
-->
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3" xmlns:ext="urn:hl7-EE-DL-Ext:v1">
	<xsl:template name="structuredBody.willhealthcare_record_sharing" match="urn:structuredBody" mode="willhealthcare_record_sharing">
		<!--Sisu-->
		<!--Otsus-->
		<tr>
			<td class="rowValue">
				<table>
					<tr>
						<td>
							<span class="title">
								<xsl:value-of select="urn:component/urn:section/urn:title"/>
							</span>
						</td>
					</tr>
					<tr>
						<td>&#160;</td>
					</tr>
					<xsl:if test="urn:component/urn:section/urn:text/urn:list/urn:item">
						<tr>
							<td>
								<span class="rowValue">
									<xsl:for-each select="urn:component/urn:section/urn:text/urn:list/urn:item">
										<xsl:call-template name="willdecision2"/>
									</xsl:for-each>
								</span>
							</td>
						</tr>
					</xsl:if>
					<!--27.01.2026 lisatud, et kuvaks paragraph/content struktuuri puhul nõusoleku sisu (kasutusel "Nõusolek terviseandmete piiriüleseks kasutamiseks") -->
					<xsl:if test="urn:component/urn:section/urn:text/urn:paragraph">
						<tr>
							<td>
								<span class="rowValue">
									<xsl:for-each select="urn:component/urn:section/urn:text/urn:paragraph">
										<xsl:call-template name="willdecision2"/>
									</xsl:for-each>
								</span>
							</td>
						</tr>
					</xsl:if>
				</table>
			</td>
		</tr>
		<tr>
			<td>&#160;</td>
		</tr>
	</xsl:template>
	<xsl:template name="willdecision2">
		<table>
			<tr>
				<td>
					<fieldset>
						<legend class="blockTitle">
							<xsl:value-of select="urn:caption/text()"/>
						</legend>
						<table>
							<tr>
								<td>
									<table>
										<tr>
											<td>
												<xsl:value-of select="urn:content/text()"/>
											</td>
										</tr>
									</table>
								</td>
							</tr>
						</table>
					</fieldset>
				</td>
			</tr>
		</table>
	</xsl:template>
	<!--template for empty radiobutton -->
</xsl:stylesheet>
