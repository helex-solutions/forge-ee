<?xml version="1.0" encoding="UTF-8"?>
<!--Stylesheet for helper templates-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3"
                xmlns:ext="urn:hl7-EE-DL-Ext:v1" xmlns:exsl="http://exslt.org/common" extension-element-prefixes="exsl">

	<!-- helper templates -->
	<!-- tpl:START -->
	<xsl:template name="Nimi">
		<xsl:param name="nimi"/>
		<xsl:for-each select="$nimi">
			<xsl:choose>
				<xsl:when test="urn:given">
					<xsl:value-of select="urn:given"/>
					<xsl:text> </xsl:text>
					<xsl:value-of select="urn:family"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="."/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="NimiExt">
		<xsl:param name="nimi"/>
		<xsl:for-each select="$nimi">
			<xsl:choose>
				<xsl:when test="ext:given">
					<xsl:value-of select="ext:given"/>
					<xsl:text> </xsl:text>
					<xsl:value-of select="ext:family"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="."/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Aadress">
		<xsl:param name="addr"/>
		<!-- Narva mnt 7, Tartu, Tartumaa, Eesti, 51009 -->
		<!--
		<xsl:choose>
			<xsl:when test="$addr/urn:streetAddressLine">
				<xsl:value-of select="$addr/urn:streetAddressLine"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:variable name="aadress">
					<xsl:for-each select="$addr/urn:streetName">
						<item>
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/urn:houseNumber">
						<item separator=" ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/urn:additionalLocator">
						<item separator="-">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/urn:censusTract">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/urn:precinct">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/urn:city">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/urn:county">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/urn:postalCode">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/urn:country">
						<xsl:choose>
							<xsl:when test="text() = 'EST'">
								<item separator=", ">Eesti</item>
							</xsl:when>
							<xsl:otherwise>
								<item separator=", ">
									<xsl:value-of select="."/>
								</item>
							</xsl:otherwise>
						</xsl:choose>
					</xsl:for-each>
				</xsl:variable>
				<xsl:choose>
					<xsl:when test="system-property('xsl:vendor') = 'Microsoft'">
						<xsl:for-each select="msxsl:node-set($aadress)/node()">
							<xsl:if test="position() > 1">
								<xsl:value-of select="@separator"/>
							</xsl:if>
							<xsl:value-of select="."/>
						</xsl:for-each>
					</xsl:when>
					<xsl:otherwise>
						<xsl:for-each select="exsl:node-set($aadress)/node()">
							<xsl:if test="position() > 1">
								<xsl:value-of select="@separator"/>
							</xsl:if>
							<xsl:value-of select="."/>
						</xsl:for-each>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:otherwise>
		</xsl:choose>-->
		<xsl:if test="urn:streetAddressLine/text()">
			<xsl:value-of select="urn:streetAddressLine"/>
			<xsl:if test="urn:city or urn:county or urn:postalCode or urn:direction or urn:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:streetName/text() or urn:streetNameBase/text() or urn:censusTract/text()">
			<xsl:value-of select="urn:censusTract"/>
			<xsl:value-of select="urn:streetNameBase"/>
			<xsl:if test="urn:streetName/text() and urn:censusTract/text()">
				<xsl:text>,</xsl:text>
			</xsl:if>
			<xsl:value-of select="urn:streetName"/>
			<xsl:if test="urn:houseNumber">
				<xsl:text> </xsl:text>
			</xsl:if>
			<xsl:value-of select="urn:houseNumber"/>
			<xsl:choose>
				<xsl:when test="urn:additionalLocator">
					<xsl:text>-</xsl:text>
				</xsl:when>
				<xsl:otherwise>
					<xsl:text>,</xsl:text>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
		<xsl:if test="urn:additionalLocator/text()">
			<xsl:value-of select="urn:additionalLocator"/>
			<xsl:if test="urn:city or urn:county or urn:postalCode or urn:direction or urn:country or urn:censusTract">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:precinct/text()">
			<xsl:value-of select="urn:precinct"/>
			<xsl:if test="urn:city or urn:county or urn:postalCode or urn:direction or urn:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:city/text()">
			<xsl:value-of select="urn:city"/>
			<xsl:if test="urn:county or urn:postalCode or urn:direction or urn:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:postalCode/text()">
			<xsl:value-of select="urn:postalCode"/>
			<xsl:choose>
				<xsl:when test="urn:county">
					<xsl:text> </xsl:text>
				</xsl:when>
				<xsl:otherwise>
					<xsl:text>,</xsl:text>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
		<xsl:if test="urn:county">
			<xsl:value-of select="urn:county"/>
			<xsl:if test="urn:direction or urn:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:direction/text()">
			<xsl:text/>
			<span class="rowTitle">GPS koordinaadid:</span>
			<xsl:text/>
			<xsl:value-of select="urn:direction/text()"/>
			<xsl:if test="urn:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:country">
			<xsl:choose>
				<xsl:when test="urn:country='EST'">
					<xsl:text>Eesti</xsl:text>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="urn:country"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="AadressExt">
		<xsl:param name="addr"/>
		<!-- Narva mnt 7, Tartu, Tartumaa, Eesti, 51009 -->
		<!--
		<xsl:choose>
			<xsl:when test="$addr/ext:streetAddressLine">
				<xsl:value-of select="$addr/ext:streetAddressLine"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:variable name="aadress">
					<xsl:for-each select="$addr/ext:streetName">
						<item>
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/ext:houseNumber">
						<item separator=" ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/ext:additionalLocator">
						<item separator="-">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/ext:censusTract">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/ext:precinct">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/ext:city">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/ext:county">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/ext:postalCode">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/ext:country">
						<xsl:choose>
							<xsl:when test="text() = 'EST'">
								<item separator=", ">Eesti</item>
							</xsl:when>
							<xsl:otherwise>
								<item separator=", ">
									<xsl:value-of select="."/>
								</item>
							</xsl:otherwise>
						</xsl:choose>
					</xsl:for-each>
				</xsl:variable>
				<xsl:choose>
					<xsl:when test="system-property('xsl:vendor') = 'Microsoft'">
						<xsl:for-each select="msxsl:node-set($aadress)/node()">
							<xsl:if test="position() > 1">
								<xsl:value-of select="@separator"/>
							</xsl:if>
							<xsl:value-of select="."/>
						</xsl:for-each>
					</xsl:when>
					<xsl:otherwise>
						<xsl:for-each select="exsl:node-set($aadress)/node()">
							<xsl:if test="position() > 1">
								<xsl:value-of select="@separator"/>
							</xsl:if>
							<xsl:value-of select="."/>
						</xsl:for-each>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:otherwise>
		</xsl:choose>-->
		<xsl:if test="ext:streetAddressLine/text()">
			<xsl:value-of select="ext:streetAddressLine"/>
			<xsl:if test="ext:city or ext:county or ext:postalCode or ext:direction or ext:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="ext:streetName/text() or ext:streetNameBase/text() or ext:censusTract/text()">
			<xsl:value-of select="ext:censusTract"/>
			<xsl:value-of select="ext:streetNameBase"/>
			<xsl:if test="ext:streetName/text() and ext:censusTract/text()">
				<xsl:text>,</xsl:text>
			</xsl:if>
			<xsl:value-of select="ext:streetName"/>
			<xsl:if test="ext:houseNumber">
				<xsl:text> </xsl:text>
			</xsl:if>
			<xsl:value-of select="ext:houseNumber"/>
			<xsl:choose>
				<xsl:when test="ext:additionalLocator">
					<xsl:text>-</xsl:text>
				</xsl:when>
				<xsl:otherwise>
					<xsl:text>,</xsl:text>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
		<xsl:if test="ext:additionalLocator/text()">
			<xsl:value-of select="ext:additionalLocator"/>
			<xsl:if test="ext:city or ext:county or ext:postalCode or ext:direction or ext:country or ext:censusTrac">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="ext:precinct/text()">
			<xsl:value-of select="ext:precinct"/>
			<xsl:if test="ext:city or ext:county or ext:postalCode or ext:direction or ext:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="ext:city/text()">
			<xsl:value-of select="ext:city"/>
			<xsl:if test="ext:county or ext:postalCode or ext:direction or ext:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="ext:postalCode/text()">
			<xsl:value-of select="ext:postalCode"/>
			<xsl:choose>
				<xsl:when test="ext:county">
					<xsl:text> </xsl:text>
				</xsl:when>
				<xsl:otherwise>
					<xsl:text>,</xsl:text>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
		<xsl:if test="ext:county">
			<xsl:value-of select="ext:county"/>
			<xsl:if test="ext:direction or ext:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="ext:direction/text()">
			<xsl:text/>
			<span class="rowTitle">GPS koordinaadid:</span>
			<xsl:text/>
			<xsl:value-of select="ext:direction/text()"/>
			<xsl:if test="ext:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="ext:country">
			<xsl:choose>
				<xsl:when test="ext:country='EST'">
					<xsl:text>Eesti</xsl:text>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="ext:country"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
	</xsl:template>
	<xsl:template name="Kuupäev">
		<xsl:param name="kuupäev"/>
		<xsl:if test="substring($kuupäev, 7, 2) != ''">
			<xsl:value-of select="substring($kuupäev, 7, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 5, 2) != ''">
			<xsl:text>.</xsl:text>
			<xsl:value-of select="substring($kuupäev, 5, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 1, 4) != ''">
			<xsl:text>.</xsl:text>
			<xsl:value-of select="substring($kuupäev, 1, 4)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 9, 2) != ''">
			<xsl:text> </xsl:text>
			<xsl:value-of select="substring($kuupäev, 9, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 11, 2) != ''">
			<xsl:text>:</xsl:text>
			<xsl:value-of select="substring($kuupäev, 11, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 13, 2) != ''">
			<xsl:text>:</xsl:text>
			<xsl:value-of select="substring($kuupäev, 13, 2)"/>
		</xsl:if>
	</xsl:template>
	<xsl:template name="arvutaKMI">
		<xsl:param name="mass"/>
		<xsl:param name="jagaja"/>
		<xsl:value-of select="format-number(($mass div $jagaja), '#.00')"/>
	</xsl:template>
</xsl:stylesheet>