<?xml version="1.0" encoding="UTF-8"?>
<!--

Sylesheet for CDA clinical documents
consists root template and header templates
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3">
	<xsl:output method="html" version="1.0" encoding="UTF-8" omit-xml-declaration="yes" indent="yes" media-type="text/html"/>
	<!--

	Include common and content stylesheets
	-->
	<xsl:include href="includes.xsl"/>
	<!-- 

	main template for document root
	-->
	<xsl:template name="root" match="/">
		<xsl:apply-templates select="urn:ClinicalDocument"/>
	</xsl:template>
	<!--

	Template for ClinicalDocument (root element)
	-->
	<xsl:template name="ClinicalDocument" match="urn:ClinicalDocument">
		<html>
			<head>
				<meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
				<title>
					<xsl:value-of select="urn:title"/>
					<xsl:text> nr </xsl:text>
					<xsl:value-of select="urn:id/@extension"/>
				</title>
				<link href="http://pub.e-tervis.ee/standards/CSS/0.9/styles.css" rel="stylesheet" type="text/css"/>
			</head>
			<body>
				<table width="100%" id="mainTable">
					<xsl:if test="urn:setId">				
					<tr>
						<td class="header">
							Digiloo haiguslugu nr <xsl:value-of select="urn:setId/@extension"/>
						</td>

					</tr>
					</xsl:if>
					<tr>
						<td class="mainTitle">
							<xsl:value-of select="urn:title"/>
							<xsl:text> nr </xsl:text>
							<xsl:value-of select="urn:id/@extension"/>
						</td>
					</tr>
					
					<tr>
						<td>
							<xsl:call-template name="commonGeneral"/>
						</td>
					</tr>
					<xsl:if test="urn:code[@code='9']">		
					<tr>
						<td>
							<xsl:call-template name="applicationDate"/>
						</td>
					</tr>	
					</xsl:if>			
					<!-- Select document type and apply corresponding template -->
					<xsl:call-template name="chooseDocument"/>
					<xsl:if test="urn:code[@code!='9']">

					<tr>
						<td class="tableBlock">
							<table>
								<tr>
									<td>
										<span class="blockLabel">Dokument koostatud</span>
										<xsl:text> </xsl:text>
										<span class="rowValue">
											<xsl:call-template name="dateFormat">
												<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
												<xsl:with-param name="format" select="'time'"/>
											</xsl:call-template>
										</span>
									</td>
								</tr>
								<tr>
									<td>
										<xsl:apply-templates select="urn:author/urn:assignedAuthor" mode="header"/>
									</td>
								</tr>
							</table>
						</td>
					</tr>
					</xsl:if>
				</table>
			</body>
		</html>
	</xsl:template>

<!--

	Template for applicationDate info block
	-->
	<xsl:template name="applicationDate">
		<table class="tableBlock" width="100%">
			<tr>
				<td>
				<span class="rowTitle">Esitamise kuupäev: </span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:call-template name="dateFormat">
						<xsl:with-param name="date" select="urn:effectiveTime/urn:low/@value"/>
					</xsl:call-template>
				</span>
				</td>
			</tr>
			<tr>
				<td>
				<span class="rowTitle">Kehtiv kuni: </span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:call-template name="dateFormat">
						<xsl:with-param name="date" select="urn:effectiveTime/urn:high/@value"/>
					</xsl:call-template>
				</span>
				</td>
			</tr>
			
		</table>
	</xsl:template>
	
<!--
	Template for common general info block
	-->
	<xsl:template name="commonGeneral">
		<table class="tableBlock" width="100%">
			<tr>
				<td>
					<xsl:apply-templates select="urn:author/urn:assignedAuthor/urn:representedOrganization"/>
				</td>
			</tr>
			
		</table>
	</xsl:template>
	

	<!--

	Template for document composer company
	-->
	<xsl:template name="representedOrganization" match="urn:representedOrganization">
		<table>
			<tr>
				<td colspan="3">
					<span class="blockLabel">Tervishoiuasutus</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:value-of select="urn:name"/>
					</span>
				</td>
			</tr>
			<tr>
				<td colspan="3">
					<span class="rowTitle">Registreerimiskood</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:value-of select="urn:id[@root='1.3.6.1.4.1.28284.4']/@extension"/>
					</span>
				</td>
			</tr>
			<tr>
				<td colspan="3">
					<span class="rowTitle">Aadress</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:apply-templates select="urn:addr[@use='PHYS']"/>
					</span>
				</td>
			</tr>
			<tr>
				<td>
					<span class="rowTitle">Telefon</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:value-of select="substring(urn:telecom[substring(@value,1,4)='tel:']/@value, 5)"/>
					</span>
				</td>
				<td>
					<span class="rowTitle">E-post</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:value-of select="substring(urn:telecom[substring(@value,1,7)='mailto:']/@value, 8)"/>
					</span>
				</td>
				<td>
					<span class="rowTitle">Faks</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:value-of select="substring(urn:telecom[substring(@value,1,4)='fax:']/@value,5)"/>
					</span>
				</td>
			</tr>
		</table>
	</xsl:template>
	

	
	<!--

	Template for document composer info
	-->
	<xsl:template name="assignedAuthor.header" match="urn:assignedAuthor" mode="header">
		<table>
			<tr>
				<td colspan="2" class="blockLabel">Koostaja</td>
			</tr>
			<tr>
				<td>
					<span class="rowTitle">Nimi</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:apply-templates select="urn:assignedPerson/urn:name"/>
					</span>
				</td>
				<td>
					<span class="rowTitle">Registreerimiskood</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:value-of select="urn:id[@root='1.3.6.1.4.1.28284.6.2.4.9']/@extension"/>
					</span>
				</td>
	
			</tr>
			<tr>
				<td colspan="2">
					<table>
						<xsl:variable name="rows" select="count(urn:templateId)"/>
						<xsl:for-each select="urn:templateId">
							<xsl:choose>
								<xsl:when test="position()=1">
									<tr class="rowValue">
										<td rowspan="{$rows}" class="dataTableCell">
											<span class="rowTitle">Eriala</span>
										</td>
										<xsl:apply-templates select="." mode="author"/>
									</tr>
								</xsl:when>
								<xsl:otherwise>
									<tr class="rowValue">
										<xsl:apply-templates select="." mode="author"/>
									</tr>
								</xsl:otherwise>
							</xsl:choose>
						</xsl:for-each>
					</table>
				</td>
			</tr>
		</table>
	</xsl:template>
	<!--

	Template for proffession columns for document author
	-->
	<xsl:template name="realmCode.author" match="urn:templateId" mode="author">
		<td class="dataTableCell">
			<xsl:apply-templates select="." mode="formatting"/>
		</td>
	</xsl:template>
</xsl:stylesheet>
