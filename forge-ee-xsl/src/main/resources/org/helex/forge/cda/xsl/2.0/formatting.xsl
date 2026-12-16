<?xml version="1.0" encoding="UTF-8"?>
<!--

Stylesheet for text formatting templates
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3" xmlns:ext="urn:hl7-EE-DL-Ext:v1">
	<!--

	Template for formatting date
	-->
	<xsl:template name="dateFormat">
		<xsl:param name="date"/>
		<xsl:param name="format"/>
		<xsl:if test="$date">
			<xsl:value-of select="substring($date,7,2)"/>.<xsl:value-of select="substring($date,5,2)"/>.<xsl:value-of select="substring($date,1,4)"/>
			<xsl:if test="($format='time' or $format='millis') and string-length($date) >= 14">
				<xsl:text> </xsl:text>
				<xsl:value-of select="substring($date,9,2)"/>:<xsl:value-of select="substring($date,11,2)"/>:<xsl:value-of select="substring($date,13,2)"/>
			</xsl:if>
			<xsl:if test="$format='millis' and string-length($date) >14">
				<xsl:value-of select="substring($date,15)"/>
			</xsl:if>
			<xsl:if test="$format='break'">
				<br/>
				<xsl:value-of select="substring($date,9,2)"/>:<xsl:value-of select="substring($date,11,2)"/>:<xsl:value-of select="substring($date,13,2)"/>
			</xsl:if>
		</xsl:if>
	</xsl:template>
	<!--

	Template for mapping date units to locale
	-->
	<xsl:template name="dateUnit">
		<xsl:param name="unit"/>
		<xsl:param name="mode"/>
		<xsl:choose>
			<xsl:when test="$mode='per'">
				<xsl:choose>
					<xsl:when test="$unit='a'">aastas</xsl:when>
					<xsl:when test="$unit='k'">kuus</xsl:when>
					<xsl:when test="$unit='p'">päevas</xsl:when>
					<xsl:when test="$unit!='a' and $unit!='k' and $unit!='p'"><xsl:value-of select="$unit"/></xsl:when>
				</xsl:choose>
			</xsl:when>
			<xsl:otherwise>
				<xsl:choose>
					<xsl:when test="$unit='a'">aastat</xsl:when>
					<xsl:when test="$unit='k'">kuud</xsl:when>
					<xsl:when test="$unit='p'">päeva</xsl:when>
					<xsl:when test="$unit='n'">nädalat</xsl:when>
					<xsl:when test="$unit!='a' and $unit!='k' and $unit!='p' and $unit!='n'"><xsl:value-of select="$unit"/></xsl:when>
				</xsl:choose>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
	<!--

	Template for person name
	-->
	<xsl:template name="name" match="urn:name">
		<xsl:value-of select="urn:given"/>
		<xsl:if test="urn:given/text()">
			<xsl:text> </xsl:text>
		</xsl:if>
		<xsl:value-of select="urn:family"/>
	</xsl:template>
	<!--

	Template for displaying urn:code - @displayName for urn:value
	-->
	<xsl:template name="value.formatting" match="urn:value" mode="formatting">
		<xsl:value-of select="@code"/>
		<xsl:text> - </xsl:text>
		<xsl:value-of select="@displayName"/>
	</xsl:template>
	<!--

	Template for displaying urn:extension - @assigningAuthorityName for urn:templateId
	-->
	<xsl:template name="templateId.formatting" match="urn:templateId" mode="formatting">
		<xsl:value-of select="@extension"/>
		<xsl:text> - </xsl:text>
		<xsl:value-of select="@assigningAuthorityName"/>
	</xsl:template>
	<!--

	Template for displaying urn:code - @displayName pairs for urn:code
	optionally codeSystemName will be shown if param $showCodeSystemName is true
	-->
	<xsl:template name="code.formatting" match="urn:code" mode="formatting">
		<xsl:param name="showCodeSystemName"/>
		<xsl:if test="$showCodeSystemName">
			<xsl:value-of select="@codeSystemName"/>
			<xsl:text> </xsl:text>
		</xsl:if>
		<xsl:value-of select="@code"/>
		<xsl:if test="@code">
			<xsl:text> - </xsl:text>
		</xsl:if>
		<xsl:value-of select="@displayName"/>
	</xsl:template>
	<!--

	Template for address info
	-->
	<xsl:template name="addr" match="urn:addr">
		<xsl:if test="urn:streetAddressLine/text()">
			<xsl:value-of select="urn:streetAddressLine"/>
			<xsl:text>, </xsl:text>
		</xsl:if>
		<xsl:if test="urn:streetName/text()">
			<xsl:value-of select="urn:streetName"/>
			<xsl:text> </xsl:text>
			<xsl:value-of select="urn:houseNumber"/>
			<xsl:text>, </xsl:text>
		</xsl:if>
		<xsl:if test="urn:additionalLocator/text()">
			<xsl:value-of select="urn:additionalLocator"/>
			<xsl:text>, </xsl:text>
		</xsl:if>
		<xsl:if test="urn:city/text()">
			<xsl:value-of select="urn:city"/>
			<xsl:text>, </xsl:text>
		</xsl:if>
		<xsl:if test="urn:county">
			<xsl:value-of select="urn:county"/>
			<xsl:text>, </xsl:text>
		</xsl:if>
			<xsl:if test="urn:postalCode/text()">
		<xsl:value-of select="urn:postalCode"/>
		<xsl:text>, </xsl:text>
		</xsl:if>
		<xsl:if test="urn:direction/text()">
			<xsl:text>  </xsl:text>
			<span class="rowTitle">GPS koordinaadid:</span>
			<xsl:text>  </xsl:text>
			<xsl:value-of select="urn:direction/text()"/>
		</xsl:if>
			<xsl:if test="urn:country">
			<xsl:value-of select="urn:country"/>
			<xsl:text> </xsl:text>
		</xsl:if>
	</xsl:template>
	
	<!--
		Template for extension address info
	-->
	<xsl:template name="extaddr" match="ext:addr">
		<xsl:if test="ext:streetAddressLine/text()">
			<xsl:value-of select="ext:streetAddressLine"/>
			<xsl:text>, </xsl:text>
		</xsl:if>
		<xsl:if test="ext:streetName/text()">
			<xsl:value-of select="ext:streetName"/>
			<xsl:text> </xsl:text>
			<xsl:value-of select="ext:houseNumber"/>
			<xsl:text>, </xsl:text>
		</xsl:if>
		<xsl:if test="ext:additionalLocator/text()">
			<xsl:value-of select="ext:additionalLocator"/>
			<xsl:text>, </xsl:text>
		</xsl:if>
		<xsl:if test="ext:city/text()">
			<xsl:value-of select="ext:city"/>
			<xsl:text>, </xsl:text>
		</xsl:if>
		<xsl:if test="ext:county">
			<xsl:value-of select="ext:county"/>
			<xsl:text>, </xsl:text>
		</xsl:if>
			<xsl:if test="ext:postalCode/text()">
		<xsl:value-of select="ext:postalCode"/>
		<xsl:text>, </xsl:text>
		</xsl:if>
		<xsl:if test="ext:direction/text()">
			<xsl:text>  </xsl:text>
			<span class="rowTitle">GPS koordinaadid:</span>
			<xsl:text>  </xsl:text>
			<xsl:value-of select="ext:direction/text()"/>
		</xsl:if>
			<xsl:if test="ext:country">
			<xsl:value-of select="ext:country"/>
			<xsl:text> </xsl:text>
		</xsl:if>
	</xsl:template>
</xsl:stylesheet>
