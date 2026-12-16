<?xml version="1.0" encoding="UTF-8"?>
<!--
Stylesheet for referral templates
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3">
			
	<!--
	Main referral template which includes content rows
	-->
	<xsl:template name="structuredBody.referralAnswer" match="urn:structuredBody" mode="referralAnswer">
		<!-- Patsient -->
		<xsl:if test="../../urn:recordTarget">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:recordTarget" mode="epicrises"/>
				</td>
			</tr>
		</xsl:if>
		<tr>
			<td class="tableBlock">
				<span class="blockLabel">Saatekirja tellimuse nr. </span>
				<span class="rowValue">
					<xsl:value-of select="../../urn:inFulfillmentOf/urn:order/urn:id/@extension"/>
				</span>
			</td>
		</tr>
		<tr>
			<td class="tableBlock">
				<!-- call template for procedures, surgery and tests -->
				<xsl:call-template name="procedures"/>
			</td>
		</tr>
		<xsl:if test="urn:component/urn:section[urn:code/@code='INFO']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='INFO']" mode="text"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='REGIME']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='REGIME']" mode="regime"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='DEC']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='DEC']" mode="state"/>
				</td>
			</tr>
		</xsl:if>
	</xsl:template>
</xsl:stylesheet>
