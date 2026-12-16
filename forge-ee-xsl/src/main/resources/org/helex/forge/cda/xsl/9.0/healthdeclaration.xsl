<?xml version="1.0" encoding="UTF-8"?>
<!--

Sylesheet for patient documents
consists root template and header templates
-->
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3" xmlns:ext="urn:hl7-EE-DL-Ext:v1">
	<xsl:template name="structuredBody.healthdeclaration" match="urn:structuredBody" mode="healthdeclaration">
		<!--Sisu-->
		<tr>
			<td>&#160;</td>
		</tr>
		<tr>
			<td>
				<table>
					<tr>
						<td>
							<table>
								<!--1. Elustiil-->
								<tr>
									<td class="title">
										<xsl:value-of select="urn:component/urn:section[urn:code/@code='1']/urn:title"/>
									</td>
								</tr>
								<tr>
									<td class="rowValue">
										<table width="100%">
											<xsl:for-each select="urn:component/urn:section[urn:code/@code='1']/urn:entry">
												<xsl:choose>
													<xsl:when test="urn:observation/urn:code/@code!='1.5'">
														<xsl:call-template name="radio"/>
														<xsl:for-each select="urn:observation/urn:entryRelationship/urn:observation">
															<xsl:call-template name="subdata"/>
														</xsl:for-each>
													</xsl:when>
													<xsl:otherwise>
														<xsl:call-template name="descript"/>
													</xsl:otherwise>
												</xsl:choose>
											</xsl:for-each>
										</table>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
								<!--2. Töökeskkond-->
								<tr>
									<td class="title" valign="top">
										<xsl:value-of select="urn:component/urn:section[urn:code/@code='2']/urn:title"/>
									</td>
								</tr>
								<tr>
									<td valign="top" class="rowValue">
										<table width="100%">
											<xsl:for-each select="urn:component/urn:section[urn:code/@code='2']/urn:entry">
												<xsl:call-template name="radio"/>
											</xsl:for-each>
										</table>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
								<!--3. Allergiad-->
								<tr>
									<td class="rowValue">
										<xsl:call-template name="questionOption">
											<xsl:with-param name="questionCode" select="urn:component/urn:section[urn:code/@code='3']/urn:code/@code"/>
										</xsl:call-template>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
								<!--4. Psüühika-->
								<tr>
									<td class="rowValue">
										<xsl:call-template name="questionOption">
											<xsl:with-param name="questionCode" select="urn:component/urn:section[urn:code/@code='4']/urn:code/@code"/>
										</xsl:call-template>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
								<!--5. Närvisüsteem-->
								<tr>
									<td class="rowValue">
										<xsl:call-template name="questionOption">
											<xsl:with-param name="questionCode" select="urn:component/urn:section[urn:code/@code='5']/urn:code/@code"/>
										</xsl:call-template>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
								<!--6. Silmad ja nägemine-->
								<tr>
									<td class="rowValue">
										<xsl:call-template name="questionOption">
											<xsl:with-param name="questionCode" select="urn:component/urn:section[urn:code/@code='6']/urn:code/@code"/>
										</xsl:call-template>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
								<!--7. Kõrv, nina, neel-->
								<tr>
									<td class="rowValue">
										<xsl:call-template name="questionOption">
											<xsl:with-param name="questionCode" select="urn:component/urn:section[urn:code/@code='7']/urn:code/@code"/>
										</xsl:call-template>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
								<!--8. Hingamissüsteem-->
								<tr>
									<td class="rowValue">
										<xsl:call-template name="questionOption">
											<xsl:with-param name="questionCode" select="urn:component/urn:section[urn:code/@code='8']/urn:code/@code"/>
										</xsl:call-template>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
								<!--9. Ainevahetus-->
								<tr>
									<td class="rowValue">
										<xsl:call-template name="questionOption">
											<xsl:with-param name="questionCode" select="urn:component/urn:section[urn:code/@code='9']/urn:code/@code"/>
										</xsl:call-template>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
								<!--10. Süda - ja veresoonkond-->
								<tr>
									<td class="rowValue">
										<xsl:call-template name="questionOption">
											<xsl:with-param name="questionCode" select="urn:component/urn:section[urn:code/@code='10']/urn:code/@code"/>
										</xsl:call-template>
									</td>
								</tr>
								<!--11. Luud, liigesed ja lihased-->
								<tr>
									<td class="rowValue">
										<xsl:call-template name="questionOption">
											<xsl:with-param name="questionCode" select="urn:component/urn:section[urn:code/@code='11']/urn:code/@code"/>
										</xsl:call-template>
									</td>
								</tr>
								<!--12. Nakkushaigused-->
								<tr>
									<td class="rowValue">
										<xsl:call-template name="questionOption">
											<xsl:with-param name="questionCode" select="urn:component/urn:section[urn:code/@code='12']/urn:code/@code"/>
										</xsl:call-template>
									</td>
								</tr>
								<!--13. Muud kroonilised haigused, seisundid või sümptomid, mida ülalpool ei kirjeldatud-->
								<tr>
									<td class="rowValue">
										<xsl:call-template name="questionOption">
											<xsl:with-param name="questionCode" select="urn:component/urn:section[urn:code/@code='13']/urn:code/@code"/>
										</xsl:call-template>
									</td>
								</tr>
								<!--14. Senine ravi-->
								<tr>
									<td class="title">
										<xsl:value-of select="urn:component/urn:section[urn:code/@code='14']/urn:title"/>
									</td>
								</tr>
								<tr>
									<td class="rowValue">
										<table>
											<xsl:for-each select="urn:component/urn:section[urn:code/@code='14']/urn:entry">
												<xsl:call-template name="radio"/>
											</xsl:for-each>
										</table>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
								<!--15. Traumad-->
								<tr>
									<td class="rowValue">
										<xsl:call-template name="questionOption">
											<xsl:with-param name="questionCode" select="urn:component/urn:section[urn:code/@code='15']/urn:code/@code"/>
										</xsl:call-template>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
								<!--16. Kas olete praegu rase? -->
								<xsl:if test="urn:component/urn:section[urn:code/@code='16']">
									<tr>
										<td class="rowValue">
											<span class="title">
												<xsl:value-of select="urn:component/urn:section[urn:code/@code='16']/urn:title"/>
											</span>
											<span class="rowValue">
												<xsl:for-each select="urn:component/urn:section[urn:code/@code='16']/urn:entry/urn:observation/urn:value">
													<xsl:call-template name="radiobutton"/>
												</xsl:for-each>
												<xsl:if test="not(urn:component/urn:section[urn:code/@code='16']/urn:entry/urn:observation/urn:value)">
													<xsl:call-template name="emptyRadiobutton"/>
												</xsl:if>
											</span>
										</td>
									</tr>
									<tr>
										<td>&#160;</td>
									</tr>
								</xsl:if>
								<!--17. Nahahaigused-->
								<tr>
									<td class="rowValue">
										<table width="100%">
											<tr>
												<td class="title" width="40%" valign="top">
													<xsl:value-of select="urn:component/urn:section[urn:code/@code='17']/urn:title"/>
													<xsl:for-each select="urn:component/urn:section[urn:code/@code='17']/urn:component/urn:section[urn:code/@code='11348-0']/urn:entry/urn:observation">
														<xsl:call-template name="diagnosis"/>
													</xsl:for-each>
												</td>
												<td class="rowValue" width="10%" valign="top">
													<xsl:for-each select="urn:component/urn:section[urn:code/@code='17']/urn:entry/urn:observation/urn:value">
														<xsl:call-template name="radiobutton"/>
													</xsl:for-each>
													<xsl:if test="not(urn:component/urn:section[urn:code/@code='17']/urn:entry/urn:observation/urn:value)">
														<xsl:call-template name="emptyRadiobutton"/>
													</xsl:if>
												</td>
												<td class="rowValue" valign="top" width="50%">
													<xsl:value-of select="urn:component/urn:section[urn:code/@code='17']/urn:entry/urn:observation/urn:value[2]"/>
												</td>
											</tr>
										</table>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
								<!--18. Seedeelundid-->
								<tr>
									<td class="rowValue">
										<xsl:call-template name="questionOption">
											<xsl:with-param name="questionCode" select="urn:component/urn:section[urn:code/@code='18']/urn:code/@code"/>
										</xsl:call-template>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
								<!--19. Kuse- ja suguelundid-->
								<tr>
									<td class="rowValue">
										<xsl:call-template name="questionOption">
											<xsl:with-param name="questionCode" select="urn:component/urn:section[urn:code/@code='19']/urn:code/@code"/>
										</xsl:call-template>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
								<!--20. Verehaigused-->
								<tr>
									<td class="rowValue">
										<xsl:call-template name="questionOption">
											<xsl:with-param name="questionCode" select="urn:component/urn:section[urn:code/@code='20']/urn:code/@code"/>
										</xsl:call-template>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
								<!--21. Kasutan järgmisi meditsiiniseadmeid/abivahendeid-->
								<tr>
									<td class="rowValue">
										<xsl:call-template name="questionOption">
											<xsl:with-param name="questionCode" select="urn:component/urn:section[urn:code/@code='21']/urn:code/@code"/>
										</xsl:call-template>
									</td>
								</tr>
								<tr>
									<td>&#160;</td>
								</tr>
								<!--22. Uni-->
								<tr>
									<td class="title" valign="top">
										<xsl:value-of select="urn:component/urn:section[urn:code/@code='22']/urn:title"/>
										<xsl:for-each select="urn:component/urn:section[urn:code/@code='22']/urn:component/urn:section[urn:code/@code='11348-0']/urn:entry/urn:observation">
											<xsl:call-template name="diagnosis"/>
										</xsl:for-each>
									</td>
								</tr>
								<tr>
									<td valign="top" class="rowValue">
										<table width="100%">
											<xsl:for-each select="urn:component/urn:section[urn:code/@code='22']/urn:entry">
												<xsl:call-template name="radio"/>
											</xsl:for-each>
										</table>
									</td>
								</tr>
							</table>
						</td>
					</tr>
				</table>
			</td>
		</tr>
	</xsl:template>
	<!---template for option-->
	<xsl:template name="option">
		<xsl:param name="subdata"/>
		<tr>
			<td valign="baseline" width="400">
				<xsl:for-each select="urn:observation">
					<xsl:if test="$subdata='true'">
				 &#160;&#160;&#160;&#160;&#160;&#160;
					</xsl:if>
					<xsl:if test="urn:value/@value='true'">
						<!-- checked -->
						<input type="checkbox" align="center" checked="Y" disabled="disabled" class="checkBox"/>
					</xsl:if>
					<xsl:if test="urn:value/@value='false'">
						<!-- not checked -->
						<input type="checkbox" align="center" disabled="disabled" class="checkBox"/>
					</xsl:if>
					<xsl:if test="not(urn:value)">
						<xsl:choose>
							<xsl:when test="urn:code/@code='19.2' or urn:code/@code='20.2'">
							&#160;&#160;&#160;
						</xsl:when>
							<xsl:otherwise>
								<input type="checkbox" align="center" disabled="disabled" class="checkBox"/>
							</xsl:otherwise>
						</xsl:choose>
					</xsl:if>
				</xsl:for-each>
				<xsl:value-of select="urn:observation/urn:code/@displayName"/>
			</td>
			<td class="rowValue" valign="baseline">
				<xsl:for-each select="urn:observation/urn:value">
					<xsl:value-of select="."/>
				</xsl:for-each>
			</td>
		</tr>
	</xsl:template>
	<!---template for Template for radio-->
	<xsl:template name="radio">
		<tr>
			<td colspan="3">&#160;</td>
		</tr>
		<tr>
			<td valign="top" width="40%">
				<xsl:value-of select="urn:observation/urn:code/@displayName"/>
				<xsl:for-each select="urn:observation/urn:entryRelationship/urn:encounter">
					<xsl:call-template name="TDencounters"/>
				</xsl:for-each>
				<xsl:for-each select="urn:observation/urn:entryRelationship/urn:procedure">
					<xsl:call-template name="TDprocedures"/>
				</xsl:for-each>
				<xsl:for-each select="urn:observation/urn:entryRelationship/urn:substanceAdministration">
					<xsl:call-template name="TDprescriptions"/>
				</xsl:for-each>
			</td>
			<td valign="top" width="10%">
				<xsl:for-each select="urn:observation/urn:value">
					<xsl:call-template name="radiobutton"/>
				</xsl:for-each>
				<xsl:if test="not(urn:observation/urn:value)">
					<xsl:call-template name="emptyRadiobutton"/>
				</xsl:if>
			</td>
			<td class="rowValue" valign="top" width="50%">
				<xsl:for-each select="urn:observation/urn:value">
					<xsl:value-of select="."/>
				</xsl:for-each>
			</td>
		</tr>
	</xsl:template>
	<!---template for Tervisedeklaratsiooni diagnoosid-->
	<xsl:template name="diagnosis">
		<table>
			<tr>
				<td class="infoValue">
					<xsl:value-of select="urn:value/@code"/>
					<xsl:text> - </xsl:text>
					<xsl:value-of select="urn:value/@displayName"/>
					<xsl:text> ( </xsl:text>
					<xsl:value-of select="urn:reference/urn:externalDocument/urn:code/@displayName"/>
					<xsl:text> </xsl:text>
					<xsl:value-of select="urn:reference/urn:externalDocument/urn:id/@extension"/>
					<xsl:text> )</xsl:text>
					<br/>
					<xsl:value-of select="urn:value/urn:originalText"/>
				</td>
			</tr>
		</table>
	</xsl:template>
	<!---template for Tervisedeklaratsiooni haigusjuhtumid-->
	<xsl:template name="TDencounters">
		<table>
			<tr>
				<td class="infoValue">
					<xsl:call-template name="dateFormat">
						<xsl:with-param name="date" select="urn:effectiveTime/urn:low/@value"/>
						<xsl:with-param name="format" select="'time'"/>
					</xsl:call-template>
					<xsl:text> - </xsl:text>
					<xsl:call-template name="dateFormat">
						<xsl:with-param name="date" select="urn:effectiveTime/urn:high/@value"/>
						<xsl:with-param name="format" select="'time'"/>
					</xsl:call-template>
					<xsl:text>  </xsl:text>
					<xsl:value-of select="urn:author/urn:assignedAuthor/urn:representedOrganization/urn:name"/>
					<xsl:text> ( </xsl:text>
					<xsl:value-of select="urn:reference/urn:externalDocument/urn:code/@displayName"/>
					<xsl:text> </xsl:text>
					<xsl:value-of select="urn:reference/urn:externalDocument/urn:id/@extension"/>
					<xsl:text> )</xsl:text>
					<br/>
					<xsl:value-of select="urn:value/urn:originalText"/>
				</td>
			</tr>
		</table>
	</xsl:template>
	<!---template for Tervisedeklaratsiooni uuringud-->
	<xsl:template name="TDprocedures">
		<table>
			<tr>
				<td class="infoValue">
					<xsl:call-template name="dateFormat">
						<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
						<xsl:with-param name="format" select="'time'"/>
					</xsl:call-template>
					<xsl:text>  </xsl:text>
					<xsl:value-of select="urn:code/@code"/>
					<xsl:text> - </xsl:text>
					<xsl:value-of select="urn:code/@displayName"/>
					<xsl:for-each select="urn:code/urn:qualifier/urn:value">
						<xsl:text>,  </xsl:text>
						<xsl:value-of select="@code"/>
						<xsl:text> - </xsl:text>
						<xsl:value-of select="@displayName"/>
					</xsl:for-each>
					<xsl:text> ( </xsl:text>
					<xsl:value-of select="urn:reference/urn:externalDocument/urn:code/@displayName"/>
					<xsl:text> </xsl:text>
					<xsl:value-of select="urn:reference/urn:externalDocument/urn:id/@extension"/>
					<xsl:text> )</xsl:text>
					<br/>
					<xsl:value-of select="urn:value"/>
				</td>
			</tr>
		</table>
	</xsl:template>
	<!---template for Tervisedeklaratsiooni ravimid-->
	<xsl:template name="TDprescriptions">
		<table>
			<tr>
				<td class="infoValue">
					<xsl:call-template name="dateFormat">
						<xsl:with-param name="date" select="urn:author/urn:time/@value"/>
						<xsl:with-param name="format" select="'time'"/>
					</xsl:call-template>
					<xsl:text>  </xsl:text>
					<xsl:for-each select="urn:consumable/urn:manufacturedProduct//@displayName">
						<xsl:value-of select="."/>
						<br/>
					</xsl:for-each>
					<xsl:text> ( </xsl:text>
					<xsl:value-of select="urn:reference/urn:externalDocument/urn:code/@displayName"/>
					<xsl:text> </xsl:text>
					<xsl:value-of select="urn:reference/urn:externalDocument/urn:id/@extension"/>
					<xsl:text> )</xsl:text>
					<br/>
				</td>
			</tr>
		</table>
	</xsl:template>
	<!--template for radiobutton -->
	<xsl:template name="radiobutton">
		<xsl:if test="@value='true'">
			<!-- jah checked -->
			<input type="radio" align="center" checked="Y" disabled="disabled" class="checkBox"/>
			<xsl:call-template name="jah"/>
			<!-- ei not checked -->
			<input type="radio" align="center" disabled="disabled" class="checkBox"/>
			<xsl:call-template name="ei"/>
		</xsl:if>
		<xsl:if test="@value='false'">
			<!-- jah not checked -->
			<input type="radio" align="center" disabled="disabled" class="checkBox"/>
			<xsl:call-template name="jah"/>
			<!-- ei cheked -->
			<input type="radio" align="center" checked="Y" disabled="disabled" class="checkBox"/>
			<xsl:call-template name="ei"/>
		</xsl:if>
	</xsl:template>
	<!--template for empty radiobutton -->
	<xsl:template name="emptyRadiobutton">
		<!-- jah not checked -->
		<input type="radio" align="center" disabled="disabled" class="checkBox"/>
		<xsl:call-template name="jah"/>
		<!-- ei not cheked -->
		<input type="radio" align="center" disabled="disabled" class="checkBox"/>
		<xsl:call-template name="ei"/>
	</xsl:template>
	<!--template for questionOption -->
	<xsl:template name="questionOption">
		<xsl:param name="questionCode"/>
		<table>
			<tr>
				<td class="title">
					<xsl:value-of select="urn:component/urn:section[urn:code/@code=$questionCode]/urn:title"/>
				</td>
			</tr>
			<tr>
				<td class="infoValue">
					<xsl:for-each select="urn:component/urn:section[urn:code/@code=$questionCode]/urn:component/urn:section[urn:code/@code='11348-0']/urn:entry/urn:observation">
						<xsl:call-template name="diagnosis"/>
					</xsl:for-each>
				</td>
			</tr>
			<tr>
				<td valign="top">
					<table width="100%">
						<xsl:for-each select="urn:component/urn:section[urn:code/@code=$questionCode]/urn:entry">
							<xsl:call-template name="option"/>
							<xsl:for-each select="urn:observation/urn:entryRelationship">
								<xsl:call-template name="option">
									<xsl:with-param name="subdata" select="'true'"/>
								</xsl:call-template>
							</xsl:for-each>
						</xsl:for-each>
					</table>
				</td>
			</tr>
			<tr>
				<td>&#160;</td>
			</tr>
		</table>
	</xsl:template>
	<!--template for subdata-->
	<xsl:template name="subdata">
		<tr>
			<td valign="top" width="40%">
				&#160;&#160;&#160;
				<xsl:value-of select="urn:code/@displayName"/>
			</td>
			<td colspan="2" valign="top" width="60%">
				<xsl:value-of select="urn:value"/>
				<xsl:value-of select="urn:value/@value"/>
				<xsl:value-of select="urn:value/@displayName"/>
				<xsl:if test="urn:code/@code='1.1.1'">
					<span class="infovalue">
						<xsl:choose>
							<xsl:when test="//urn:languageCode/@code='RUS'">
								<xsl:text> (1 единица =  40 мл  40% алкоголя или 120 мл 12% вина или 250 мл 5,2% пива)</xsl:text>
							</xsl:when>
							<xsl:when test="//urn:languageCode/@code='ENG'">
								<xsl:text>(1 unit = 40 ml of spirits (40% alcohol by volume) or 120 ml of wine (12% alcohol) or 250 ml of beer (5,2% alcohol))</xsl:text>
							</xsl:when>
							<xsl:otherwise>
								<xsl:text> (1 ühik = 40 ml 40% kanget alkoholi või 120 ml 12% veini või 250 ml 5,2% õlut)</xsl:text>
							</xsl:otherwise>
						</xsl:choose>
					</span>
				</xsl:if>
			</td>
		</tr>
	</xsl:template>
	<!--template for descript-->
	<xsl:template name="descript">
		<tr>
			<td colspan="3">&#160;</td>
		</tr>
		<tr>
			<td valign="top" width="40%">
				<xsl:value-of select="urn:observation/urn:code/@displayName"/>
			</td>
			<td colspan="2" valign="top" width="60%">
				<xsl:value-of select="urn:observation/urn:value"/>
			</td>
		</tr>
	</xsl:template>
	<xsl:template name="jah">
		<xsl:choose>
			<xsl:when test="//urn:languageCode/@code='RUS'">
				<xsl:text>да</xsl:text>
			</xsl:when>
			<xsl:when test="//urn:languageCode/@code='ENG'">
				<xsl:text>yes</xsl:text>
			</xsl:when>
			<xsl:otherwise>
				<xsl:text>jah</xsl:text>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
	<xsl:template name="ei">
		<xsl:choose>
			<xsl:when test="//urn:languageCode/@code='RUS'">
				<xsl:text>нет</xsl:text>
			</xsl:when>
			<xsl:when test="//urn:languageCode/@code='ENG'">
				<xsl:text>no</xsl:text>
			</xsl:when>
			<xsl:otherwise>
				<xsl:text>ei</xsl:text>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
</xsl:stylesheet>
