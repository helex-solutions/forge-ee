<?xml version="1.0" encoding="UTF-8"?>
<!-- A synthetic module for the strict renderer's tests: it names the parts of a page that cannot be shown. -->
<xsl:stylesheet version="3.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3"
                exclude-result-prefixes="urn">
	<xsl:param name="forge-strict-nonce"/>
	<xsl:template match="/">
		<html>
			<head><title>Fixture</title></head>
			<body>
				<table>
					<xsl:for-each select="//urn:lab">
						<tr>
							<td><xsl:value-of select="@name"/></td>
							<xsl:choose>
								<xsl:when test="@value = 'row'"><span data-forge-strict="{$forge-strict-nonce}:part"/></xsl:when>
								<xsl:when test="@value = 'bad'"><td rowspan="1"><span data-forge-strict="{$forge-strict-nonce}:part"/></td></xsl:when>
								<xsl:otherwise><td><xsl:value-of select="@value"/></td></xsl:otherwise>
							</xsl:choose>
							<td>g/L</td>
						</tr>
					</xsl:for-each>
				</table>
				<p>Vastus: <xsl:if test="//urn:lab/@value = 'bad'"><span data-forge-strict="{$forge-strict-nonce}:part"/></xsl:if></p>
				<div><xsl:copy-of select="//urn:text/node()"/></div>
			</body>
		</html>
	</xsl:template>
</xsl:stylesheet>
