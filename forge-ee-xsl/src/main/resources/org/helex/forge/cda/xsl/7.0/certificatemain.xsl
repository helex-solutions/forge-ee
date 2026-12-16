<?xml version="1.0" encoding="UTF-8"?>
<!--

Sylesheet for patient documents
consists root template and header templates
-->
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3" xmlns:ext="urn:hl7-EE-DL-Ext:v1">
	<xsl:output method="html" version="4.0" encoding="UTF-8" omit-xml-declaration="yes" indent="yes" media-type="text/html"/>
	<xsl:include href="formatting.xsl"/>
	<xsl:include href="narrativeBlocks.xsl"/>
	<xsl:include href="healthdeclaration.xsl"/>
	<xsl:include href="healthcertificate.xsl"/>
	<xsl:include href="willhealthcare.xsl"/>
	<xsl:include href="willhealthcare_epSOS.xsl"/>
	<xsl:include href="willhealthcare_record_sharing.xsl"/>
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
				<style TYPE="text/css"> 


@page A4 {
size: A4;
}

@page { 
	@bottom-center { 
		content: counter(page) " / " counter(pages); 
	} 
}

.page-break-before {
	page-break-before: always;
}

.table { page: A4 }


.tableBlock {
	border-top-width: thick;
	border-right-width: thick;
	border-bottom-width: medium;
	border-left-width: thick;
	border-top-style: none;
	border-right-style: none;
	border-bottom-style: solid;
	border-left-style: none;
	border-top-color: #000000;
	border-right-color: #000000;
	border-bottom-color: #000000;
	border-left-color: #000000;
}
.mainTitle {
	font-size: 16px;
	font-weight: bold;
	background-color: #E1E1E1;
	text-align: center;
	vertical-align: middle;
}
td {
	padding-right: 5px;
}

.header {
	font-size: 20px;
	text-align: center;
}

.blockLabel {
	font-weight: bold;
}
.rowValue {
	font-family: Verdana, Arial, Helvetica, sans-serif;
	font-size: 12px;
}
.spacerCell {
	height: 10px;
	width: 10px;
}

.rowTitle {
	font-family: "Times New Roman", Times, serif;
	background-color: #F5F5F5;
}
.dataTableCell {
	border: thin solid #CCCCCC;
	text-align: left;
	vertical-align: top;
}
.borderTable {	
padding: 2px 4px 2px 4px;
border: 1px solid #CCCCCC;
}
.blockTitle {
  font-style: italic;
  color: #330099;
}
.checkBox {
	width: 21px;
	height: 25px;
}
.title{
	font-family: Verdana, Arial, Helvetica, sans-serif;
	font-size: 12px;
	color: #330099;
  	font-weight: bold;
}
.infoValue {
	font-family: Verdana, Arial, Helvetica, sans-serif;
	font-size: 12px;
}
#mainTable{
	font-size: 12px;
}
.fieldset {
  	border: 1px solid #CCCCCC;
    padding: 6px 3px 3px 3px;
    position: relative;
    margin: 5px 0px;
  }
.legend {
	left: 0.5em;
	top: -0.7em;
	position: absolute;
	background: #ffffff;
	padding: 0 0.25em 0 0.25em;
	font-style: italic;
	color: #330099;
}
	
      </style>
      		<xsl:if test="urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.250']">
			<style TYPE="text/css">@page { size: A4 landscape; }</style>
		</xsl:if>
			</head>
			<body>
				<table width="100%" id="mainTable">
					<tr>
						<td class="mainTitle">
							<xsl:value-of select="urn:title"/>
							<xsl:choose>
								<xsl:when test="urn:languageCode/@code='RUS'">
									<xsl:text> № </xsl:text>
								</xsl:when>
								<xsl:otherwise>
									<xsl:text> nr </xsl:text>
								</xsl:otherwise>
							</xsl:choose>
							<xsl:value-of select="urn:id/@extension"/>
						</td>
					</tr>
					<tr>
						<td>&#160;</td>
					</tr>
					<xsl:if test="substring(urn:code/@code,1,2)!='82'">
						<tr>
							<td>
								<table width="100%">
									<tr>
										<td>
											<table>
												<tr>
													<xsl:if test="urn:code/@code='81' or substring(urn:code/@code,1,2)='18' or urn:code/@code='57016-8' or urn:code/@code='88'">
														<xsl:choose>
															<xsl:when test="//urn:languageCode/@code='RUS'">
																<td class="rowTitle">Дата составления</td>
															</xsl:when>
															<xsl:when test="//urn:languageCode/@code='ENG'">
																<td class="rowTitle">Date created</td>
															</xsl:when>
															<xsl:otherwise>
																<td class="rowTitle">Koostamise kuupäev</td>
															</xsl:otherwise>
														</xsl:choose>
													</xsl:if>
													<xsl:if test="substring(urn:code/@code,1,2)='80' or substring(urn:code/@code,1,2)='82'">
														<td class="rowTitle">Väljastatud</td>
													</xsl:if>
													<xsl:choose>
														<xsl:when test="urn:code/@code='18' or substring(urn:code/@code,1,2)='18' or urn:code/@code='57016-8' or urn:code/@code='88'">
															<xsl:if test="urn:effectiveTime/urn:low/@value">
																<td class="rowValue">
																	<xsl:call-template name="dateFormat">
																		<xsl:with-param name="date" select="urn:effectiveTime/urn:low/@value"/>
																		<xsl:with-param name="format" select="'time'"/>
																	</xsl:call-template>
																</td>
															</xsl:if>
															<xsl:if test="urn:effectiveTime/@value">
																<td class="rowValue">
																	<xsl:call-template name="dateFormat">
																		<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
																		<xsl:with-param name="format" select="'time'"/>
																	</xsl:call-template>
																</td>
															</xsl:if>
														</xsl:when>
														<xsl:otherwise>
															<td class="rowValue">
																<xsl:call-template name="dateFormat">
																	<xsl:with-param name="date" select="urn:effectiveTime/urn:low/@value"/>
																	<xsl:with-param name="format" select="'time'"/>
																</xsl:call-template>
															</td>
														</xsl:otherwise>
													</xsl:choose>
												</tr>
												<xsl:if test="substring(urn:code/@code,1,2)!='18' and urn:code/@code!='57016-8' and urn:code/@code!='88'">
													<tr>
														<xsl:choose>
															<xsl:when test="//urn:languageCode/@code='RUS'">
																<td class="rowTitle">Действует до</td>
															</xsl:when>
															<xsl:when test="//urn:languageCode/@code='ENG'">
																<td class="rowTitle">Valid until</td>
															</xsl:when>
															<xsl:otherwise>
																<td class="rowTitle">Kehtiv kuni</td>
															</xsl:otherwise>
														</xsl:choose>
														<td class="rowValue">
															<xsl:call-template name="dateFormat">
																<xsl:with-param name="date" select="urn:effectiveTime/urn:high/@value"/>
																<xsl:with-param name="format" select="'time'"/>
															</xsl:call-template>
														</td>
													</tr>
												</xsl:if>
												<xsl:if test="substring(urn:code/@code,1,2)='18' and urn:effectiveTime/urn:high/@value">
													<tr>
														<td class="rowTitle">Kehtiv kuni</td>
														<td class="rowValue">
															<xsl:call-template name="dateFormat">
																<xsl:with-param name="date" select="urn:effectiveTime/urn:high/@value"/>
																<xsl:with-param name="format" select="'time'"/>
															</xsl:call-template>
														</td>
													</tr>
												</xsl:if>
											</table>
										</td>
									</tr>
								</table>
							</td>
						</tr>
						<tr>
							<td>&#160;</td>
						</tr>
					</xsl:if>
					<!--Patsient (isik)-->
					<tr>
						<td>
							<fieldset>
								<!-- 
								<xsl:choose>
									<xsl:when test="urn:code/@code='57016-8'">
										<legend class="blockTitle">Patsient: </legend>
									</xsl:when>
									<xsl:otherwise>
										<legend class="blockTitle">Isik: </legend>
									</xsl:otherwise>
								</xsl:choose>
								 -->
								<xsl:choose>
									<xsl:when test="//urn:languageCode/@code='RUS'">
										<legend class="blockTitle">Личные данные: </legend>
									</xsl:when>
									<xsl:when test="//urn:languageCode/@code='ENG'">
										<legend class="blockTitle">Person: </legend>
									</xsl:when>
									<xsl:otherwise>
										<legend class="blockTitle">Isik: </legend>
									</xsl:otherwise>
								</xsl:choose>
								<table>
									<tr>
										<td>
											<table>
												<tr>
													<xsl:call-template name="Isikukood"/>
													<td class="rowValue">
														<xsl:value-of select="urn:recordTarget/urn:patientRole/urn:id/@extension"/>
													</td>
													<xsl:call-template name="Nimi"/>
													<td class="rowValue">
														<xsl:apply-templates select="urn:recordTarget/urn:patientRole/urn:patient/urn:name"/>
													</td>
												</tr>
												<xsl:if test="urn:code/@code='18.2' or urn:code/@code='57016-8'">
													<tr>
														<td class="rowTitle">Sünniaeg</td>
														<td class="rowValue">
															<xsl:call-template name="dateFormat">
																<xsl:with-param name="date" select="urn:recordTarget/urn:patientRole/urn:patient/urn:birthTime/@value"/>
																<xsl:with-param name="format" select="'time'"/>
															</xsl:call-template>
														</td>
													</tr>
												</xsl:if>
												<xsl:if test="urn:code/@code='57016-8'">
													<tr>
														<td class="rowTitle">Sugu</td>
														<td class="rowValue">
															<xsl:value-of select="urn:recordTarget/urn:patientRole/urn:patient/urn:administrativeGenderCode/@displayName"/>
														</td>
													</tr>
												</xsl:if>
												<xsl:for-each select="urn:recordTarget/urn:patientRole">
													<xsl:if test="urn:telecom">
														<tr>
															<td class="rowTitle">Kontaktid</td>
															<td class="rowValue" colspan="3">
																<xsl:call-template name="telecomFormat"/>
															</td>
														</tr>
													</xsl:if>
													<xsl:if test="urn:addr">
														<tr>
															<td class="rowTitle">Elukoht</td>
															<td class="rowValue" colspan="3">
																<xsl:apply-templates select="urn:addr"/>
															</td>
														</tr>
													</xsl:if>
												</xsl:for-each>
											</table>
										</td>
									</tr>
								</table>
							</fieldset>
						</td>
					</tr>
					<!--Koostaja (patsient või patsiendi esindaja)-->
					<xsl:if test="urn:author and urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.251'] or urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.265'] or urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.266'] or urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.267'] or urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.270'] or urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.298']">
						<tr>
							<td>
								<fieldset>
								<xsl:choose>
									<xsl:when test="//urn:languageCode/@code='RUS'">
										<legend class="blockTitle">Автор: </legend>
									</xsl:when>
									<xsl:when test="//urn:languageCode/@code='ENG'">
										<legend class="blockTitle">Author: </legend>
									</xsl:when>
									<xsl:otherwise>
										<legend class="blockTitle">Koostaja: </legend>
									</xsl:otherwise>
								</xsl:choose>
									<table>
										<tr>
											<td>
												<table>
													<tr>
														<xsl:call-template name="Isikukood"/>
														<td class="rowValue">
															<xsl:value-of select="urn:author/urn:assignedAuthor/urn:id/@extension"/>
														</td>
														<xsl:call-template name="Nimi"/>
														<td class="rowValue">
															<xsl:apply-templates select="urn:author/urn:assignedAuthor/urn:assignedPerson/urn:name"/>
														</td>
													</tr>
													<tr>
														<xsl:call-template name="Asutus"/>
														<td class="rowValue" colspan="3">
															<xsl:value-of select="urn:author/urn:assignedAuthor/urn:representedOrganization/urn:name"/>
														</td>
													</tr>
												</table>
											</td>
										</tr>
									</table>
								</fieldset>
							</td>
						</tr>
					</xsl:if>
					<!--Tervishoiutöötaja ja tervishoiuasutus-->
					<xsl:if test="urn:author/urn:assignedAuthor/urn:assignedPerson and (urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.248'] or urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.249'])">
						<tr>
							<td>
								<fieldset>
									<legend class="blockTitle">Tervishoiutöötaja: </legend>
									<table>
										<tr>
											<td class="rowTitle">Nimi</td>
											<td class="rowValue">
												<xsl:apply-templates select="urn:author/urn:assignedAuthor/urn:assignedPerson/urn:name"/>
											</td>
											<td class="rowTitle">Kood</td>
											<td class="rowValue">
												<xsl:value-of select="urn:author/urn:assignedAuthor/urn:id/@extension"/>
											</td>
										</tr>
										<xsl:if test="urn:author/urn:assignedAuthor/ext:asLicencedEntity/ext:id/@assigningAuthorityName">
											<tr>
												<td class="rowTitle">Eriala</td>
												<td class="rowValue" colspan="3">
													<xsl:value-of select="urn:author/urn:assignedAuthor/ext:asLicencedEntity/ext:id/@assigningAuthorityName"/>
												</td>
											</tr>
										</xsl:if>
									</table>
								</fieldset>
							</td>
						</tr>
						<tr>
							<td>
								<fieldset>
									<legend class="blockTitle">Tervishoiuasutus: </legend>
									<table>
										<tr>
											<td class="rowTitle">Nimi</td>
											<td class="rowValue">
												<xsl:value-of select="urn:author/urn:assignedAuthor/urn:representedOrganization/urn:name"/>
											</td>
											<td class="rowTitle">Registrikood</td>
											<td class="rowValue">
												<xsl:value-of select="urn:author/urn:assignedAuthor/urn:representedOrganization/urn:id[@root='1.3.6.1.4.1.28284.4']/@extension"/>
											</td>
											<td class="rowTitle">Litsentsi kood</td>
											<td class="rowValue">
												<xsl:value-of select="urn:author/urn:assignedAuthor/urn:representedOrganization/urn:id[@root='1.3.6.1.4.1.28284.1']/@extension"/>
											</td>
										</tr>
										<xsl:for-each select="urn:author/urn:assignedAuthor/urn:representedOrganization">
											<xsl:if test="urn:telecom">
												<tr>
													<td class="rowTitle">Kontaktid</td>
													<td class="rowValue" colspan="5">
														<xsl:call-template name="telecomFormat"/>
													</td>
												</tr>
											</xsl:if>
										</xsl:for-each>
										<tr>
											<td class="rowValue" colspan="6">
												<xsl:apply-templates select="urn:author/urn:assignedAuthor/urn:representedOrganization/urn:addr"/>
											</td>
										</tr>
									</table>
								</fieldset>
							</td>
						</tr>
					</xsl:if>
					<!--Sisestaja-->
					<xsl:if test="urn:dataEnterer">
						<tr>
							<td>
								<fieldset>
									<xsl:choose>
									<xsl:when test="//urn:languageCode/@code='RUS'">
										<legend class="blockTitle">Составитель: </legend>
									</xsl:when>
									<xsl:when test="//urn:languageCode/@code='ENG'">
										<legend class="blockTitle">Data enterer: </legend>
									</xsl:when>
									<xsl:otherwise>
										<legend class="blockTitle">Sisestaja: </legend>
									</xsl:otherwise>
								</xsl:choose>
									
									
									<table width="100%">
										<xsl:if test="urn:dataEnterer/urn:assignedEntity/urn:id/@root='1.3.6.1.4.1.28284.6.2.2.1'">
											<tr>
												<td>
													<table>
														<tr>
															<xsl:call-template name="Isikukood"/>
															<td class="rowValue">
																<xsl:value-of select="urn:dataEnterer/urn:assignedEntity/urn:id/@extension"/>
															</td>
															<xsl:call-template name="Nimi"/>
															<td class="rowValue">
																<xsl:apply-templates select="urn:dataEnterer/urn:assignedEntity/urn:assignedPerson/urn:name"/>
															</td>
														</tr>
														<tr>
															<xsl:call-template name="Asutus"/>
															<td class="rowValue" colspan="3">
																<xsl:value-of select="urn:dataEnterer/urn:assignedEntity/urn:representedOrganization/urn:name"/>
															</td>
														</tr>
													</table>
												</td>
											</tr>
										</xsl:if>
										<xsl:if test="urn:dataEnterer/urn:assignedEntity/urn:id/@root='1.3.6.1.4.1.28284.6.2.4.9'">
											<tr>
												<td>
													<span class="rowTitle">Tervishoiutöötaja kood  </span>
													<span class="rowValue">
														<xsl:value-of select="urn:dataEnterer/urn:assignedEntity/urn:id/@extension"/>
													</span>
													<xsl:text>  </xsl:text>
													<span class="rowTitle">Nimi  </span>
													<span class="rowValue">
														<xsl:apply-templates select="urn:dataEnterer/urn:assignedEntity/urn:assignedPerson/urn:name"/>
													</span>
												</td>
											</tr>
											<tr>
												<td>
													<span class="rowTitle">Asutus  </span>
													<span class="rowValue">
														<xsl:value-of select="urn:dataEnterer/urn:assignedEntity/urn:representedOrganization/urn:name"/>
													</span>
												</td>
											</tr>
											<tr>
												<td>
													<span class="rowValue">
														<xsl:apply-templates select="urn:dataEnterer/urn:assignedEntity/urn:representedOrganization/urn:addr"/>
													</span>
												</td>
											</tr>
										</xsl:if>
									</table>
								</fieldset>
							</td>
						</tr>
					</xsl:if>
					<!--Perearst-->
					<!--kasutatakse tahteavaldustes -->
					<xsl:if test="urn:recordTarget/urn:patientRole/urn:patient/ext:asPatientOfOtherProvider">
						<tr>
							<td>
								<fieldset>
									<legend class="blockTitle">Perearst: </legend>
									<table width="100%">
										<tr>
											<td>
												<table>
													<tr>
														<td class="rowTitle">Kood</td>
														<td class="rowValue">
															<xsl:value-of select="urn:recordTarget/urn:patientRole/urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization/ext:contactParty/ext:id[@root='1.3.6.1.4.1.28284.6.2.4.9']/@extension"/>
														</td>
														<td class="rowTitle">Nimi</td>
														<td class="rowValue">
															<xsl:apply-templates select="urn:recordTarget/urn:patientRole/urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization/ext:contactParty/ext:contactPerson/ext:name"/>
														</td>
													</tr>
													<xsl:if test="urn:recordTarget/urn:patientRole/urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization/ext:name">
														<tr>
															<td class="rowTitle">Asutus</td>
															<td class="rowValue" colspan="3">
																<xsl:value-of select="urn:recordTarget/urn:patientRole/urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization/ext:name"/>
															</td>
														</tr>
													</xsl:if>
													<xsl:for-each select="urn:recordTarget/urn:patientRole/urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization/ext:contactParty">
														<xsl:if test="ext:addr">
															<tr>
																<td colspan="6">
																	<table>
																		<tr>
																			<td class="blockLabel">Tegevuskoha aadressid</td>
																		</tr>
																		<xsl:for-each select="ext:addr">
																			<tr class="rowValue">
																				<td class="dataTableCell">
																					<xsl:apply-templates select="."/>
																				</td>
																			</tr>
																		</xsl:for-each>
																	</table>
																</td>
															</tr>
															<tr>
																<td>
																	<span class="rowTitle">Telefon</span>
																	<xsl:text> </xsl:text>
																	<span class="rowValue">
																		<xsl:value-of select="substring(ext:telecom[substring(@value,1,4)='tel:']/@value, 5)"/>
																	</span>
																</td>
																<td>
																	<span class="rowTitle">E-post</span>
																	<xsl:text> </xsl:text>
																	<span class="rowValue">
																		<xsl:value-of select="substring(ext:telecom[substring(@value,1,7)='mailto:']/@value, 8)"/>
																	</span>
																</td>
																<td>
																	<span class="rowTitle">Faks</span>
																	<xsl:text> </xsl:text>
																	<span class="rowValue">
																		<xsl:value-of select="substring(ext:telecom[substring(@value,1,4)='fax:']/@value,5)"/>
																	</span>
																</td>
															</tr>
														</xsl:if>
													</xsl:for-each>
												</table>
											</td>
										</tr>
									</table>
								</fieldset>
							</td>
						</tr>
					</xsl:if>
					<tr>
						<td>&#160;</td>
					</tr>
					<xsl:if test="substring(urn:code/@code,1,2)='82'">
						<tr>
							<td class="title">Kasutusala : 
								<xsl:value-of select="urn:documentationOf/urn:serviceEvent/urn:code/@displayName"/>
							</td>
						</tr>
					</xsl:if>
					<xsl:if test="substring(urn:code/@code,1,2)='82'">
						<tr>
							<td>
								<table width="100%">
									<tr>
										<td>
											<table>
												<tr>
													<xsl:if test="urn:code/@code='81' or substring(urn:code/@code,1,2)='18' or urn:code/@code='57016-8'">
														<td class="rowTitle">Koostamise kuupäev</td>
													</xsl:if>
													<xsl:if test="substring(urn:code/@code,1,2)='80' or substring(urn:code/@code,1,2)='82'">
														<td class="rowTitle">Väljastatud</td>
													</xsl:if>
													<xsl:choose>
														<xsl:when test="urn:code/@code='18' or substring(urn:code/@code,1,2)='18' or urn:code/@code='57016-8'">
															<xsl:if test="urn:effectiveTime/urn:low/@value">
																<td class="rowValue">
																	<xsl:call-template name="dateFormat">
																		<xsl:with-param name="date" select="urn:effectiveTime/urn:low/@value"/>
																		<xsl:with-param name="format" select="'time'"/>
																	</xsl:call-template>
																</td>
															</xsl:if>
															<xsl:if test="urn:effectiveTime/@value">
																<td class="rowValue">
																	<xsl:call-template name="dateFormat">
																		<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
																		<xsl:with-param name="format" select="'time'"/>
																	</xsl:call-template>
																</td>
															</xsl:if>
														</xsl:when>
														<xsl:otherwise>
															<td class="rowValue">
																<xsl:call-template name="dateFormat">
																	<xsl:with-param name="date" select="urn:effectiveTime/urn:low/@value"/>
																	<xsl:with-param name="format" select="'time'"/>
																</xsl:call-template>
															</td>
														</xsl:otherwise>
													</xsl:choose>
												</tr>
												<xsl:if test="substring(urn:code/@code,1,2)!='18' and urn:code/@code!='57016-8'">
													<tr>
														<td class="rowTitle">Kehtiv kuni</td>
														<td class="rowValue">
															<xsl:call-template name="dateFormat">
																<xsl:with-param name="date" select="urn:effectiveTime/urn:high/@value"/>
																<xsl:with-param name="format" select="'time'"/>
															</xsl:call-template>
														</td>
													</tr>
												</xsl:if>
												<xsl:if test="substring(urn:code/@code,1,2)='18' and urn:effectiveTime/urn:high/@value">
													<tr>
														<td class="rowTitle">Kehtiv kuni</td>
														<td class="rowValue">
															<xsl:call-template name="dateFormat">
																<xsl:with-param name="date" select="urn:effectiveTime/urn:high/@value"/>
																<xsl:with-param name="format" select="'time'"/>
															</xsl:call-template>
														</td>
													</tr>
												</xsl:if>
											</table>
										</td>
									</tr>
								</table>
							</td>
						</tr>
					</xsl:if>
					<tr>
						<td>
							<xsl:call-template name="chooseCertificateDocument"/>
						</td>
					</tr>
				</table>
			</body>
		</html>
	</xsl:template>
	<xsl:template name="Isikukood">
		<xsl:choose>
			<xsl:when test="//urn:languageCode/@code='RUS'">
				<td class="rowTitle">Личный код: </td>
			</xsl:when>
			<xsl:when test="//urn:languageCode/@code='ENG'">
				<td class="rowTitle">Personal ID code: </td>
			</xsl:when>
			<xsl:otherwise>
				<td class="rowTitle">Isikukood: </td>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
	<xsl:template name="Nimi">
		<xsl:choose>
			<xsl:when test="//urn:languageCode/@code='RUS'">
				<td class="rowTitle">Имя: </td>
			</xsl:when>
			<xsl:when test="//urn:languageCode/@code='ENG'">
				<td class="rowTitle">Name: </td>
			</xsl:when>
			<xsl:otherwise>
				<td class="rowTitle">Nimi: </td>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
		<xsl:template name="Asutus">
		<xsl:choose>
			<xsl:when test="//urn:languageCode/@code='RUS'">
				<td class="rowTitle">Учреждение: </td>
			</xsl:when>
			<xsl:when test="//urn:languageCode/@code='ENG'">
				<td class="rowTitle">Organization: </td>
			</xsl:when>
			<xsl:otherwise>
				<td class="rowTitle">Asutus: </td>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
	<xsl:template name="chooseCertificateDocument">
		<xsl:choose>
			<!--tervisedeklaratsioon-->
			<xsl:when test="urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.251']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="healthdeclaration"/>
			</xsl:when>
			<!--tervisetõend koos terviseandmetega-->
			<xsl:when test="urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.250']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="healthcertificate"/>
			</xsl:when>
			<!--tervisetõendi otsus-->
			<xsl:when test="urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.249']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="healthcertificate"/>
			</xsl:when>
			<!--Tahteavaldus : Nõusolek loovutada surmajärgselt kudesid või elundeid siirdamiseks-->
			<xsl:when test="urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.265']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="willhealthcare"/>
			</xsl:when>
			<!--Tahteavaldus : Nõusolek surnukeha üleandmiseks õppe- ja teadustööks -->
			<xsl:when test="urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.266']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="willhealthcare"/>
			</xsl:when>
			<!--Tahteavaldus : Nõusolek vere ja verekomponentide ülekandmiseks-->
			<xsl:when test="urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.267']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="willhealthcare"/>
			</xsl:when>
			<!--Tahteavaldus : Tahteavaldus isikuandmete töötlemiseks välisriigis-->
			<xsl:when test="urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.270']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="willhealthcare_record_sharing"/>
			</xsl:when>
			<!--Tahteavaldus : Nõusolek terviseandmete avamiseks-->
			<xsl:when test="urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.298']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="willhealthcare_record_sharing"/>
			</xsl:when>
		</xsl:choose>
	</xsl:template>
</xsl:stylesheet>
