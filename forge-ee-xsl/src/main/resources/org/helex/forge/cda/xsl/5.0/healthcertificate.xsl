<?xml version="1.0" encoding="UTF-8"?>
<!--

Sylesheet for patient documents
consists root template and header templates
-->
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3" xmlns:ext="urn:hl7-EE-DL-Ext:v1">
	<xsl:include href="commonBlocks.xsl"/>
	<xsl:template name="structuredBody.healthcertificate" match="urn:structuredBody" mode="healthcertificate">
		<!--Sisu-->
		<!--Otsus-->
		<xsl:if test="urn:component/urn:section[urn:code/@code='TTDEC']">
			<tr>
				<td class="title">Otsus : <xsl:value-of select="urn:component/urn:section[urn:code/@code='TTDEC']/urn:entry/urn:act/urn:code/@displayName"/>
				</td>
			</tr>
			<xsl:if test="urn:component/urn:section[urn:code/@code='TTDEC']/urn:entry/urn:act/urn:text">
				<tr>
					<td class="rowValue">Eitava otsuse põhjendus: <xsl:value-of select="urn:component/urn:section[urn:code/@code='TTDEC']/urn:entry/urn:act/urn:text"/>
					</td>
				</tr>
			</xsl:if>
			<tr>
				<td>&#160;</td>
			</tr>
			<!--Tingimused-->
			<xsl:if test="urn:component/urn:section[urn:code/@code='TTDEC']/urn:entry/urn:act/urn:precondition/urn:criterion">
				<tr>
					<td>
						<table>
							<!--Mootorsõidukijuhi tingimused-->
							<xsl:if test="urn:component/urn:section[urn:code/@code='TTDEC']/urn:entry/urn:act/urn:precondition/urn:criterion[substring(urn:code/@codeSystem,1,27)='1.3.6.1.4.1.28284.6.2.1.260']">
								<tr>
									<td class="rowTitle" valign="top">Mootorsõidukijuhi meditsiinilised tingimused</td>
									<td>
										<table>
											<xsl:for-each select="urn:component/urn:section[urn:code/@code='TTDEC']/urn:entry/urn:act/urn:precondition/urn:criterion[substring(urn:code/@codeSystem,1,27)='1.3.6.1.4.1.28284.6.2.1.260']">
												<tr>
													<td class="rowValue">
														<xsl:choose>
															<xsl:when test="urn:code/@code!='05.02' and urn:code/@code!='05.04'">
																<xsl:value-of select="urn:code/@code"/>
																<xsl:text> </xsl:text>
																<xsl:value-of select="urn:code/@displayName"/>
															</xsl:when>
															<xsl:when test="urn:code/@code='05.02'">
																<xsl:value-of select="urn:code/@code"/>
																<xsl:text> Sõit üksnes </xsl:text>
																<xsl:value-of select="urn:code/urn:qualifier[urn:name/@code='131190003']/urn:value/@value"/>
																<xsl:text> km raadiuses loaomaniku elukohast: </xsl:text>
																<xsl:value-of select="urn:code/urn:qualifier/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.3.2']/@displayName"/>
															</xsl:when>
															<xsl:when test="urn:code/@code='05.04'">
																<xsl:value-of select="urn:code/@code"/>
																<xsl:text> Sõit üksnes kiirusel kuni </xsl:text>
																<xsl:value-of select="urn:code/urn:qualifier[urn:name/@code='118592000']/urn:value/@value"/>
																<xsl:text> km/h</xsl:text>
															</xsl:when>
														</xsl:choose>
													</td>
												</tr>
											</xsl:for-each>
										</table>
									</td>
								</tr>
							</xsl:if>
							<!--Relvaloa piirangud-->
							<xsl:if test="urn:component/urn:section[urn:code/@code='TTDEC']/urn:entry/urn:act/urn:precondition/urn:criterion[substring(urn:code/@codeSystem,1,27)='1.3.6.1.4.1.28284.6.2.1.261']">
								<tr>
									<td class="rowTitle" valign="top">Relvaloa piirangud</td>
									<td>
										<table>
											<xsl:for-each select="urn:component/urn:section[urn:code/@code='TTDEC']/urn:entry/urn:act/urn:precondition/urn:criterion[substring(urn:code/@codeSystem,1,27)='1.3.6.1.4.1.28284.6.2.1.261']">
												<tr>
													<td class="rowValue">
														<xsl:value-of select="urn:code/@displayName"/>
													</td>
												</tr>
											</xsl:for-each>
										</table>
									</td>
								</tr>
							</xsl:if>
						</table>
					</td>
				</tr>
			</xsl:if>
			<tr>
				<td>&#160;</td>
			</tr>
		</xsl:if>
		<!--Terviseandmed-->
		<xsl:if test="urn:component/urn:section[urn:code/@code='TTHEALTH']">
			<tr>
				<td>
					<fieldset>
						<legend class="blockTitle">Isiku terviseandmed</legend>
						<table>
								<tr>
									<td>&#160;</td>
								</tr>
							<!--Põhjendus-->
							<xsl:if test="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='REASON']">
							<tr>
								<td class="blockTitle">Eitava otsuse põhjendus</td>
							</tr>
							<xsl:for-each select="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='REASON']/urn:entry">
								<tr>
									<td><span class="rowTitle">
										<xsl:value-of select="urn:act/urn:code/@displayName"/><xsl:text>: </xsl:text>	</span>
									<span class="rowValue">
										<xsl:value-of select="urn:act/urn:text"/>	</span>
									</td>
								</tr>
								</xsl:for-each>
								<tr>
									<td>&#160;</td>
								</tr>
							</xsl:if>
							<!--Diagnoosid-->
							<xsl:if test="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='DGN']">
								<tr>
									<td>
										<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='DGN']" mode="pastDiagnoses"/>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
							</xsl:if>
							<!--Ravimid-->
							<xsl:if test="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='DRUGLST6']">
								<tr>
									<td>
										<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='DRUGLST6']" mode="pastdrugs"/>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
							</xsl:if>
							<!--Uuringud-->
							<xsl:if test="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='SUR']">
								<tr>
									<td>
										<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='SUR']" mode="pastProcedures"/>
									</td>
								</tr>
							</xsl:if>
							<!--Puuduvad-->
							<xsl:if test="not(urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='SUR']) and not(urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='DGN']) and not(urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='DRUGLST6'])">
								<tr>
									<td class="rowTitle">
										<xsl:text>Puuduvad</xsl:text>
									</td>
								</tr>
							</xsl:if>
							<tr>
								<td>&#160;</td>
							</tr>
							<xsl:if test="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='TTPROC']">
								<tr>
									<td>
										<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='TTPROC']" mode="addprocedures">
											<xsl:with-param name="showReference" select="not(count(urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='TTPROC']/urn:entry/urn:observation/urn:reference/urn:externalDocument)=0)"/>
											<xsl:with-param name="showPerformer" select="not(count(urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='TTPROC']/urn:entry/urn:observation/urn:performer)=0)"/>
										</xsl:apply-templates>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
							</xsl:if>
						</table>
					</fieldset>
				</td>
			</tr>
		</xsl:if>
		<tr>
			<td>&#160;</td>
		</tr>
		<!--Tervisedeklaratsioon-->
		<xsl:if test="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='TD']">
			<tr>
				<td>
					<fieldset>
						<legend class="blockTitle">Tervisedeklaratsioon</legend>
						<table>
							<tr>
								<td>&#160;</td>
							</tr>
							<xsl:if test="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='TD']/urn:entry/urn:act/urn:code/@code">
								<tr>
									<td class="rowValue" colspan="2">
										<xsl:value-of select="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='TD']/urn:entry/urn:act/urn:code/@displayName"/>
									</td>
								</tr>
							</xsl:if>
							<xsl:if test="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='TD']/urn:entry/urn:act/urn:id/@extension">
								<tr>
									<td class="rowTitle">Number</td>
									<td class="rowValue">
										<xsl:value-of select="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='TD']/urn:entry/urn:act/urn:id/@extension"/>
									</td>
								</tr>
							</xsl:if>
							<xsl:if test="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='TD']/urn:entry/urn:act/urn:statusCode/@code">
								<tr>
									<td class="rowTitle">Staatus</td>
									<td class="rowValue">
										<xsl:if test="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='TD']/urn:entry/urn:act/urn:statusCode/@code='completed'">
										<xsl:text>Kinnitatud</xsl:text>
										</xsl:if>
										<xsl:if test="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='TD']/urn:entry/urn:act/urn:statusCode/@code='new'">
										<xsl:text>Täitmisel</xsl:text>
										</xsl:if>
									</td>
								</tr>
							</xsl:if>
							<xsl:if test="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='TD']/urn:entry/urn:act/urn:code/@nullFlavor">
								<tr>
									<td class="rowValue" colspan="2">Puudub</td>
								</tr>
							</xsl:if>
						</table>
					</fieldset>
				</td>
			</tr>
		</xsl:if>
		<!--Suletud dokumendid-->
		<xsl:if test="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='CLOSED']">
			<tr>
				<td>
					<fieldset>
						<legend class="blockTitle">Arstidele suletud, kuid tevisetõendi jaoks olulisi diagnoose sisaldavad dokumendid</legend>
						<table>
							<tr>
								<td>&#160;</td>
							</tr>
							<xsl:for-each select="urn:component/urn:section[urn:code/@code='TTHEALTH']/urn:component/urn:section[urn:code/@code='CLOSED']/urn:entry/urn:act/urn:reference/urn:externalDocument">
								<tr>
									<td class="rowValue">
										<xsl:value-of select="urn:code/@displayName"/>
										<xsl:text> nr </xsl:text>
										<xsl:value-of select="urn:id/@extension"/>
									</td>
								</tr>
							</xsl:for-each>
						</table>
					</fieldset>
				</td>
			</tr>
		</xsl:if>
	</xsl:template>
</xsl:stylesheet>
