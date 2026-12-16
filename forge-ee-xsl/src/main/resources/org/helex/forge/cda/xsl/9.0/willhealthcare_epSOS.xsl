<?xml version="1.0" encoding="UTF-8"?>
<!--

Sylesheet for patient documents
consists root template and header templates
-->
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
	xmlns:urn="urn:hl7-org:v3" xmlns:ext="urn:hl7-EE-DL-Ext:v1"
	xmlns:epsos="urn:epsos-org:ep:medication">
	<xsl:template name="structuredBody.willhealthcare_epSOS" match="urn:structuredBody"
		mode="willhealthcare_epSOS">
		<!-- patsient
		<xsl:if test="../../urn:recordTarget">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:recordTarget" mode="epicrises"/>
				</td>
			</tr>
		</xsl:if>
		-->
		<!--SISU-->
		<tr>
			<td>
				<table width="100%">
					<tr>
						<td>
							<span class="title"> 
							<xsl:value-of
								select="urn:component/urn:section/urn:title"/>
							</span>
						</td>
					</tr>
					
					<xsl:for-each select="urn:component/urn:section/urn:text/urn:paragraph/urn:content">
						<tr>
							<td>&#160;</td>
						</tr>
						<tr>
							<td class="rowValue">
								<xsl:value-of
									select="./text()"/>
							</td>

						</tr>
					</xsl:for-each>
					<tr>
						<td>&#160;</td>
					</tr>
					<tr>
						<td class="rowValue">
							<table>
								<tr>
									<td >

											<xsl:for-each select="urn:component/urn:section/urn:entry">
											<xsl:call-template name="willdecision_epSOS"/>
											</xsl:for-each>
										
									</td>
								</tr>
							</table>
						</td>
					</tr>
				</table>
					</td>
		</tr>

	</xsl:template>
	<!--template for radiobutton
		
-->
	<xsl:template name="willdecision_epSOS">
		<xsl:if test="urn:act[urn:code/@code='64292-6']/@negationInd='false' or urn:act[urn:code/@code='64292-6']/@negationInd='' or not(urn:act[urn:code/@code='64292-6']/@negationInd)">
			<table width="100%">
	<tr>
		<td>	
			<fieldset>

															<table>
																<tr>
																	<td class="rowTitle">Riik:</td>
																	<td>
																		
																		<xsl:value-of
																			select="urn:act/urn:participant/urn:participantRole/urn:code/@displayName"/>
																		
																	</td>
																</tr>
																<tr>
																	<td class="rowTitle">Kehtivuse algus:</td>
																	<td>
																		<xsl:call-template name="dateFormat">
																			<xsl:with-param name="date"
																				select="urn:act/urn:effectiveTime/urn:low/@value"/>
																			<xsl:with-param name="format" select="'time'"/>
																		</xsl:call-template>
																	</td>
																</tr>
																<xsl:choose>
																	<xsl:when test="urn:act/urn:effectiveTime/urn:high/@value">
																		<tr>
																			<td class="rowTitle">Kehtiv kuni:</td>
																			<td>
																				<xsl:call-template name="dateFormat">
																					<xsl:with-param name="date"
																						select="urn:act/urn:effectiveTime/urn:high/@value"/>
																					<xsl:with-param name="format" select="'time'"/>
																				</xsl:call-template>
																			</td>
																		</tr>
																	</xsl:when>
																	<xsl:otherwise>
																		<xsl:variable
																			name="willCountry"
																			select="urn:act/urn:participant/urn:participantRole/urn:code/@displayName"/>
																		<tr>
																			<td class="rowTitle">Kehtiv kuni:</td>
																			<td><xsl:value-of
																				select="../urn:text/urn:list/urn:item[urn:table/urn:tbody/urn:tr[1]/urn:td[2]=$willCountry]/urn:table/urn:tbody/urn:tr[3]/urn:td[2]"
																			/></td>
																		</tr>
																	</xsl:otherwise>
																</xsl:choose>	
															</table>
			
			</fieldset>
		</td>
	</tr>
</table>
		</xsl:if>
		<xsl:if test="urn:act[urn:code/@code='64292-6']/@negationInd='true'">
			<table width="100%">
				<tr>
				
								<td class="rowTitle">Kehtivuse algus:</td>
								<td>
									<xsl:call-template name="dateFormat">
										<xsl:with-param name="date"
											select="urn:act/urn:effectiveTime/urn:low/@value"/>
										<xsl:with-param name="format" select="'time'"/>
									</xsl:call-template>
								</td>
							</tr>
							<xsl:choose>
								<xsl:when test="urn:act/urn:effectiveTime/urn:high/@value">
									<tr>
										<td class="rowTitle">Kehtiv kuni:</td>
										<td>
											<xsl:call-template name="dateFormat">
												<xsl:with-param name="date"
													select="urn:act/urn:effectiveTime/urn:high/@value"/>
												<xsl:with-param name="format" select="'time'"/>
											</xsl:call-template>
										</td>
									</tr>
								</xsl:when>
								<xsl:otherwise>
									<tr>
										<td class="rowTitle">Kehtiv kuni:</td>
										<td><xsl:value-of
											select="../urn:text/urn:table/urn:tbody/urn:tr[2]/urn:td[2]"
										/></td>
									</tr>
								</xsl:otherwise>
							</xsl:choose>	
						</table>
						
					
				
		
		</xsl:if>
	</xsl:template>
</xsl:stylesheet>
