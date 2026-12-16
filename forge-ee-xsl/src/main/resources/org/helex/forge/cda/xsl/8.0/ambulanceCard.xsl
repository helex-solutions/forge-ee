<?xml version="1.0" encoding="UTF-8"?>
<!--

Stylesheet for ambulance card
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3" xmlns:ext="urn:hl7-EE-DL-Ext:v1">
	<!--

	Main ambulatory card template which includes content rows
	-->
	<xsl:template name="structuredBody.ambulanceCard" match="urn:structuredBody" mode="ambulanceCard">
		<!-- patient info -->
		<tr>
			<td class="tableBlock">
				<table>
					<tr>
						<td>
							<xsl:apply-templates select="../../urn:recordTarget/urn:patientRole" mode="ambulanceCard"/>
						</td>
					</tr>
					<xsl:if test="../../urn:participant[@typeCode='NOT']/urn:associatedEntity">
						<tr>
							<td>
								<xsl:call-template name="contacts"/>
							</td>
						</tr>
					</xsl:if>
					<tr>
						<td>
							<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='PATOBS']" mode="ambulanceCard.patobs"/>
						</td>
					</tr>
				</table>
			</td>
		</tr>
		<!-- Brigade -->
		<xsl:if test="../../urn:participant[@typeCode='PPRF']/urn:functionCode">
			<tr>
				<td class="tableBlock">
					<xsl:call-template name="ambulanceCard.brigade"/>
				</td>
			</tr>
		</xsl:if>
		<!--emergency centre information-->
		<xsl:if test="//urn:componentOf/urn:encompassingEncounter or urn:component/urn:section[urn:code/@code='EMCALL']">
			<tr>
				<td class="tableBlock">
					<table>
						<tr>
							<td colspan="2" class="blockLabel">Häirekeskuse juhtumi andmed</td>
						</tr>
						<tr>
							<td class="rowTitle">Häirekeskuse juhtumi number</td>
							<td class="rowValue">
								<xsl:value-of select="//urn:componentOf/urn:encompassingEncounter/urn:id/@extension"/>
							</td>
						</tr>
						<xsl:for-each select="urn:component/urn:section[urn:code/@code='EMCALL']/urn:entry/urn:act">
							<xsl:call-template name="ambulanceCard.emcall"/>
						</xsl:for-each>
					</table>
				</td>
			</tr>
		</xsl:if>
		<!-- emergency brigade duty info-->
		<xsl:if test="urn:component/urn:section/urn:code/@code='EMDUTY'">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='EMDUTY']" mode="ambulanceCard.commonSection"/>
					<table>
						<xsl:for-each select="urn:component/urn:section[urn:code/@code='AMBVISITSUMMARY']/urn:entry/urn:observation/urn:entryRelationship/urn:act[urn:code/@code='HANDOVERHOSP']">
							<tr>
								<xsl:call-template name="padding.td">
									<xsl:with-param name="count" select="1"/>
								</xsl:call-template>
								<td>
									<span class="rowTitle">
										<xsl:value-of select="urn:code/@displayName"/>
									</span>
									<xsl:if test="urn:effectiveTime/@value">
										<span class="rowTitle">
											<xsl:text>, aeg </xsl:text>
										</span>
										<span class="rowValue">
											<xsl:call-template name="dateFormat">
												<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
												<xsl:with-param name="format" select="'time'"/>
											</xsl:call-template>
											<xsl:for-each select="urn:performer/urn:assignedEntity">
												<xsl:apply-templates select="." mode="info"/>
											</xsl:for-each>
										</span>
									</xsl:if>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</td>
			</tr>
		</xsl:if>
		<!--entered emergency centre information-->
		<xsl:if test="urn:component/urn:section/urn:code/@code='EMCALL_ENTER'">
			<tr>
				<td class="tableBlock">
					<table>
						<tr>
							<td colspan="2" class="blockLabel">Sisestatud häirekeskuse juhtumi andmed</td>
						</tr>
						<xsl:for-each select="urn:component/urn:section[urn:code/@code='EMCALL_ENTER']/urn:entry/urn:act">
							<xsl:call-template name="ambulanceCard.emcall"/>
						</xsl:for-each>
					</table>
				</td>
			</tr>
		</xsl:if>
		<!--entered brigade duty information-->
		<xsl:if test="urn:component/urn:section/urn:code/@code='EMDUTY_ENTER'">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='EMDUTY_ENTER']" mode="ambulanceCard.commonSection"/>
					<table>
						<xsl:for-each select="urn:component/urn:section[urn:code/@code='AMBVISITSUMMARY']/urn:entry/urn:observation/urn:entryRelationship/urn:act[urn:code/@code='HANDOVERHOSP_ENTER']">
							<tr>
								<xsl:call-template name="padding.td">
									<xsl:with-param name="count" select="1"/>
								</xsl:call-template>
								<td>
									<span class="rowTitle">
										<xsl:value-of select="urn:code/@displayName"/>
									</span>
									<xsl:if test="urn:effectiveTime/@value">
										<span class="rowTitle">
											<xsl:text>, aeg </xsl:text>
										</span>
										<span class="rowValue">
											<xsl:call-template name="dateFormat">
												<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
												<xsl:with-param name="format" select="'time'"/>
											</xsl:call-template>
											<xsl:for-each select="urn:performer/urn:assignedEntity">
												<xsl:apply-templates select="." mode="info"/>
											</xsl:for-each>
										</span>
									</xsl:if>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</td>
			</tr>
		</xsl:if>
		<!-- first aid-->
		<xsl:if test="urn:component/urn:section[urn:code/@code='FIRSTAID']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='FIRSTAID']" mode="ambulanceCard.commonSection"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='TIMECRITICAL']">
			<!-- timecritical data-->
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='TIMECRITICAL']" mode="ambulanceCard.timecritical"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='ANAMEC']">
			<!-- anamnesis data-->
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='ANAMEC']" mode="text"/>
				</td>
			</tr>
		</xsl:if>
		<!-- hazard data-->
		<xsl:if test="urn:component/urn:section[urn:code/@code='HAZARD']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='HAZARD']" mode="ambulanceCard.commonSection"/>
				</td>
			</tr>
		</xsl:if>
		<!-- reanimation data-->
		<xsl:if test="urn:component/urn:section[urn:code/@code='CPR']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='CPR']" mode="ambulanceCard.commonSection"/>
				</td>
			</tr>
		</xsl:if>
		<!-- Patient objective state-->
		<xsl:if test="urn:component/urn:section[urn:code/@code='PATOBJ']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='PATOBJ']" mode="ambulanceCard.commonSection"/>
				</td>
			</tr>
		</xsl:if>
		<!-- injury-->
		<xsl:if test="urn:component/urn:section[urn:code/@code='INJURY']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='INJURY']" mode="ambulanceCard.commonSection"/>
				</td>
			</tr>
		</xsl:if>
		<!-- poison-->
		<xsl:if test="urn:component/urn:section[urn:code/@code='POISON']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='POISON']" mode="ambulanceCard.commonSection"/>
				</td>
			</tr>
		</xsl:if>
		<!-- procedures -->
		<xsl:if test="urn:component/urn:section[urn:code/@code='AMBULANCEPROC']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='AMBULANCEPROC']" mode="ambulanceCard.commonSection"/>
				</td>
			</tr>
		</xsl:if>
		<!-- drugs -->
		<xsl:if test="urn:component/urn:section[urn:code/@code='AMBULANCEDRUG']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='AMBULANCEDRUG']" mode="ambulanceCard.ambulancedrug"/>
				</td>
			</tr>
		</xsl:if>
		<!-- additional help -->
		<xsl:if test="urn:component/urn:section[urn:code/@code='OUTSOURCE']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='OUTSOURCE']" mode="ambulanceCard.commonSection"/>
				</td>
			</tr>
		</xsl:if>
		<!-- transportation -->
		<xsl:if test="urn:component/urn:section[urn:code/@code='TRANSP']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='TRANSP']" mode="ambulanceCard.commonSection"/>
				</td>
			</tr>
		</xsl:if>
		<!-- diagnoses -->
		<xsl:if test="urn:component/urn:section[urn:code/@code='DGN']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='DGN']" mode="ambulanceCard.dgn"/>
				</td>
			</tr>
		</xsl:if>
		<!-- Visit summary -->
		<xsl:if test="urn:component/urn:section[urn:code/@code='AMBVISITSUMMARY']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='AMBVISITSUMMARY']" mode="ambulanceCard.commonSection"/>
				</td>
			</tr>
		</xsl:if>
		<!-- Patient rejects further help -->
		<xsl:if test="urn:component/urn:section[urn:code/@code='REJECT']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='REJECT']" mode="ambulanceCard.commonSection"/>
				</td>
			</tr>
		</xsl:if>
		<!-- Patient rejects further help -->
		<xsl:if test="urn:component/urn:section[urn:code/@code='AMBUBU']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='AMBUBU']" mode="ambulanceCard.commonSection"/>
				</td>
			</tr>
		</xsl:if>
		<!-- Patient rejects further help -->
		<xsl:if test="urn:component/urn:section[urn:code/@code='RELATEDDOC']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='RELATEDDOC']" mode="ambulanceCard.commonSection"/>
				</td>
			</tr>
		</xsl:if>
		<!-- Patient rejects further help -->
		<xsl:if test="urn:component/urn:section[urn:code/@code='AMBNEED']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='AMBNEED']" mode="ambulanceCard.commonSection"/>
				</td>
			</tr>
		</xsl:if>
	</xsl:template>
	<!--

  Patient info
  -->
	<!--
Template for patient general info
	-->
	<xsl:template name="ambulanceCard.patientRole" match="urn:patientRole" mode="ambulanceCard">
		<table>
			<tr>
				<td colspan="2" class="blockLabel">Patsient</td>
			</tr>
			<xsl:apply-templates select="urn:patient"/>
			<!-- all identificators not defined as legal code 
			<xsl:if test="urn:id[not(@root='1.3.6.1.4.1.28284.6.2.2.1')]">
				<tr>
					<td colspan="2">
						<span class="rowTitle">Patsiendi identifikaator</span>
						<xsl:text> </xsl:text>
						<span class="rowValue">
							<xsl:for-each select="urn:id[not(@root='1.3.6.1.4.1.28284.6.2.2.1')]/@extension">
								<xsl:if test="position() > 1">
									<xsl:text>; </xsl:text>
								</xsl:if>
								<xsl:value-of select="."/>
							</xsl:for-each>
						</span>
					</td>
				</tr>
			</xsl:if>-->
			<xsl:if test="urn:addr">
				<tr>
					<td colspan="2">
						<span class="rowTitle">Elukoht</span>
						<xsl:text> </xsl:text>
						<span class="rowValue">
							<xsl:apply-templates select="urn:addr[@use='PHYS']"/>
						</span>
					</td>
				</tr>
			</xsl:if>
			<xsl:if test="urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization">
				<tr>
					<td colspan="2">
						<span class="rowTitle">Perearst</span>
						<xsl:text> </xsl:text>
						<span class="rowValue">
							<xsl:choose>
								<xsl:when test="urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization/ext:contactParty/ext:contactPerson/ext:name">
									<xsl:value-of select="urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization/ext:contactParty/ext:contactPerson/ext:name"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:value-of select="urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization/ext:contactParty/ext:contactPerson/ext:name/ext:given"/>
									<xsl:text> </xsl:text>
									<xsl:value-of select="urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization/ext:contactParty/ext:contactPerson/ext:name/ext:family"/>
								</xsl:otherwise>
							</xsl:choose>
							<xsl:if test="urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization/ext:contactParty/ext:id[@root='1.3.6.1.4.1.28284.6.2.4.9']">
								<xsl:text>; </xsl:text>
								<xsl:value-of select="urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization/ext:contactParty/ext:id[@root='1.3.6.1.4.1.28284.6.2.4.9']/@extension"/>
							</xsl:if>
							<xsl:if test="urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization/ext:name/text()">
								<xsl:text>; </xsl:text>
								<xsl:value-of select="urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization/ext:name"/>
							</xsl:if>
						</span>
					</td>
				</tr>
				<xsl:if test="urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization/ext:contactParty/ext:telecom/@value">
					<tr>
						<td colspan="2">
							<span class="rowTitle">Perearsti kontaktid</span>
						</td>
					</tr>
					<xsl:for-each select="urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization/ext:contactParty/ext:telecom/@value">
						<tr>
							<td colspan="2">
								<span class="rowValue">
									<xsl:value-of select="."/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
				</xsl:if>
			</xsl:if>
		</table>
	</xsl:template>
	<!--

  Ambulance brigade
  -->
	<xsl:template name="ambulanceCard.brigade">
		<table>
			<tr>
				<td>
					<table>
						<tr>
							<td colspan="2" class="blockLabel">Brigaad</td>
						</tr>
						<tr>
							<td class="rowTitle">Tüüp</td>
							<td class="rowValue">
								<xsl:value-of select="../../urn:participant[@typeCode='PPRF']/urn:functionCode/@displayName"/>
							</td>
						</tr>
						<tr>
							<td class="rowTitle">Kutsung</td>
							<td class="rowValue">
								<xsl:value-of select="../../urn:participant[@typeCode='PPRF']/urn:associatedEntity/urn:id/@extension"/>
							</td>
						</tr>
					</table>
				</td>
			</tr>
			<tr>
				<td>
					<table>
						<tr>
							<td colspan="5" class="blockLabel">Liikmed</td>
						</tr>
						<tr class="rowTitle">
							<th>Tüüp</th>
							<th>Nimi</th>
							<!--<th>Isikukood</th>-->
							<th>THT Kood</th>
							<th>tase</th>
						</tr>
						<xsl:for-each select="../../urn:participant[@typeCode='PRF']">
							<tr class="rowValue">
								<td class="dataTableCell">
									<xsl:value-of select="urn:functionCode/@displayName"/>
								</td>
								<td class="dataTableCell">
									<xsl:apply-templates select="urn:associatedEntity/urn:associatedPerson/urn:name"/>
								</td>
								<!--<td class="dataTableCell">
                  <xsl:value-of select="urn:associatedEntity/urn:id[@root='1.3.6.1.4.1.28284.6.2.2.1']/@extension"/>
                </td>-->
								<td class="dataTableCell">
									<xsl:value-of select="urn:associatedEntity/urn:id[@root='1.3.6.1.4.1.28284.6.2.4.9']/@extension"/>
								</td>
								<td class="dataTableCell">
									<xsl:choose>
										<xsl:when test="urn:associatedEntity/urn:code">
											<xsl:value-of select="urn:associatedEntity/urn:code/@displayName"/>
										</xsl:when>
										<xsl:otherwise>
											<xsl:text> </xsl:text>
										</xsl:otherwise>
									</xsl:choose>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</td>
			</tr>
		</table>
	</xsl:template>
	<!--

  Emergency calls info
  -->
	<xsl:template name="ambulanceCard.emcall">
		<xsl:if test="urn:text/text()">
			<tr>
				<td class="rowTitle">Põhjus</td>
				<td class="rowValue">
					<xsl:value-of select="urn:text"/>
				</td>
			</tr>
		</xsl:if>
		<tr>
			<td class="rowTitle">Hädaabiteate vastuvõtmise aeg</td>
			<td class="rowValue">
				<xsl:call-template name="dateFormat">
					<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
					<xsl:with-param name="format" select="'time'"/>
				</xsl:call-template>
			</td>
		</tr>
		<xsl:if test="urn:priorityCode/@code">
			<tr>
				<td class="rowTitle">Prioriteet</td>
				<td class="rowValue">
					<xsl:value-of select="urn:priorityCode/@displayName"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:entryRelationship/urn:observation/urn:code/@code='PRIORITY'">
			<tr>
				<td class="rowTitle">Muudetud prioriteet</td>
				<td class="rowValue">
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='PRIORITY']">
						<xsl:value-of select="urn:value/@code"/>
						<xsl:if test="urn:effectiveTime/@value">
							<xsl:text> ( </xsl:text>
							<xsl:call-template name="dateFormat">
								<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
								<xsl:with-param name="format" select="'time'"/>
							</xsl:call-template>
							<xsl:text> )</xsl:text>
						</xsl:if>
						<br/>
					</xsl:for-each>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:entryRelationship/urn:observation[urn:code/@code='EVAL']">
			<tr>
				<td class="rowTitle">Tüüpjuhtum</td>
				<td class="rowValue">
					<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='EVAL']/urn:value/@displayName"/>
					<xsl:if test="urn:entryRelationship/urn:observation[urn:code/@code='EVAL']/urn:value/urn:originalText/text()">
						<xsl:text>; </xsl:text>
						<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='EVAL']/urn:value/urn:originalText"/>
					</xsl:if>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:subject/urn:relatedSubject/urn:code/@value">
			<tr>
				<td class="rowTitle">Oletatav abivajajate arv</td>
				<td class="rowValue">
					<xsl:value-of select="urn:subject/urn:relatedSubject/urn:code/@value"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:entryRelationship/@typeCode='SUBJ'">
			<tr>
				<td class="rowTitle">Abivajaja</td>
				<td class="rowValue">
					<xsl:for-each select="urn:entryRelationship[@typeCode='SUBJ']/urn:encounter">
						<xsl:apply-templates select="urn:subject/urn:relatedSubject/urn:subject/urn:name"/>
						<xsl:if test="urn:subject/urn:relatedSubject/urn:subject/urn:administrativeGenderCode/@displayName">
							<xsl:text>; </xsl:text>
							<xsl:value-of select="urn:subject/urn:relatedSubject/urn:subject/urn:administrativeGenderCode/@displayName"/>
						</xsl:if>
						<xsl:if test="urn:entryRelationship/urn:observation[urn:code/@code='AGE']/urn:value/@value">
							<xsl:text>; </xsl:text>
							<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='AGE']/urn:value/@value"/>
							<xsl:text> </xsl:text>
							<xsl:call-template name="dateUnit">
								<xsl:with-param name="unit" select="urn:entryRelationship/urn:observation[urn:code/@code='AGE']/urn:value/@unit"/>
							</xsl:call-template>
						</xsl:if>
						<br/>
					</xsl:for-each>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:informant/urn:relatedEntity">
			<tr>
				<td class="rowTitle">Häirekeskusesse teataja</td>
				<td class="rowValue">
					<xsl:apply-templates select="urn:informant/urn:relatedEntity/urn:relatedPerson/urn:name"/>
					<xsl:if test="urn:informant/urn:relatedEntity/urn:telecom/@value">
						<xsl:text>; </xsl:text>
						<xsl:value-of select="urn:informant/urn:relatedEntity/urn:telecom/@value"/>
					</xsl:if>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:participant/urn:participantRole/urn:addr">
			<tr>
				<td class="rowTitle">Sündmuskoht</td>
				<td class="rowValue">
					<xsl:apply-templates select="urn:participant/urn:participantRole/urn:addr"/>
				</td>
			</tr>
		</xsl:if>
	</xsl:template>
	<!--

  Patient observation
  -->
	<xsl:template match="urn:section" mode="ambulanceCard.patobs">
		<table>
			<tr>
				<td colspan="2">
					<xsl:apply-templates select="." mode="section.title"/>
				</td>
			</tr>
			<tr>
				<td class="rowTitle">Identifitseeritud</td>
				<td class="rowValue">
					<xsl:apply-templates select="urn:entry/urn:observation[urn:code/@code='DEC']" mode="ambulanceCard.patobs.identification"/>
				</td>
			</tr>
			<xsl:if test="urn:entry/urn:observation[urn:code/@code='AGE']">
				<tr>
					<td class="rowTitle">
						<xsl:text>Vanus (</xsl:text>
						<xsl:value-of select="urn:entry/urn:observation[urn:code/@code='AGE']/urn:interpretationCode/@displayName"/>
						<xsl:text>)</xsl:text>
					</td>
					<td class="rowValue">
						<xsl:value-of select="urn:entry/urn:observation[urn:code/@code='AGE']/urn:value/@value"/>
						<xsl:text> </xsl:text>
						<xsl:call-template name="dateUnit">
							<xsl:with-param name="unit" select="urn:entry/urn:observation[urn:code/@code='AGE']/urn:value/@unit"/>
						</xsl:call-template>
					</td>
				</tr>
			</xsl:if>
			<xsl:if test="urn:entry/urn:observation[urn:code/@code='EVAL']">
				<tr>
					<td class="rowTitle">Patsiendil kaasas olevad väärtesemed</td>
					<td class="rowValue">
						<xsl:value-of select="urn:entry/urn:observation[urn:code/@code='EVAL']/urn:value"/>
					</td>
				</tr>
			</xsl:if>
		</table>
	</xsl:template>
	<!-- 

  Identification info
  -->
	<xsl:template match="urn:entry/urn:observation" name="ambulanceCard.patobs.identification" mode="ambulanceCard.patobs.identification">
		<xsl:value-of select="urn:methodCode/@displayName"/>
		<xsl:if test="urn:methodCode/urn:originalText">
			<xsl:text>; allikas: </xsl:text>
			<xsl:value-of select="urn:methodCode/urn:originalText/text()"/>
		</xsl:if>
		<xsl:if test="urn:reference/urn:externalDocument">
			<xsl:text>; dokument: </xsl:text>
			<xsl:value-of select="urn:reference/urn:externalDocument/urn:code/@displayName"/>
			<xsl:text> nr </xsl:text>
			<xsl:value-of select="urn:reference/urn:externalDocument/urn:id/@extension"/>
		</xsl:if>
	</xsl:template>
	<!--

  Single observation
  -->
	<xsl:template match="urn:observation" mode="info">
		<xsl:param name="depth" select="0"/>
		<xsl:choose>
			<xsl:when test="urn:value">
				<xsl:for-each select="urn:value">
					<tr>
						<xsl:call-template name="padding.td">
							<xsl:with-param name="count" select="$depth"/>
						</xsl:call-template>
						<td colspan="{5 - $depth}">
							<span class="rowTitle">
								<xsl:apply-templates select="../." mode="observation.header"/>
							</span>
							<!--
							<xsl:if test="../urn:effectiveTime/@value">
								<xsl:text> </xsl:text>
								<xsl:call-template name="dateFormat">
									<xsl:with-param name="date" select="../urn:effectiveTime/@value"/>
									<xsl:with-param name="format" select="'time'"/>
								</xsl:call-template>
							</xsl:if>
							<xsl:if test="../urn:effectiveTime/urn:low/@value">
								<xsl:text> </xsl:text>
								<xsl:call-template name="dateFormat">
									<xsl:with-param name="date" select="../urn:effectiveTime/urn:low/@value"/>
									<xsl:with-param name="format" select="'time'"/>
								</xsl:call-template>
							</xsl:if>
							<xsl:if test="../urn:effectiveTime/urn:high/@value">
								<xsl:text> - </xsl:text>
								<xsl:call-template name="dateFormat">
									<xsl:with-param name="date" select="../urn:effectiveTime/urn:high/@value"/>
									<xsl:with-param name="format" select="'time'"/>
								</xsl:call-template>
							</xsl:if>
-->
							<xsl:text> </xsl:text>
							<span class="rowValue">
								<xsl:choose>
									<xsl:when test="@displayName">
										<xsl:value-of select="@displayName"/>
									</xsl:when>
									<xsl:when test="@value">
										<xsl:choose>
											<xsl:when test="@value='true'">jah</xsl:when>
											<xsl:when test="@value='false'">ei</xsl:when>
											<xsl:otherwise>
												<xsl:value-of select="@value"/>
											</xsl:otherwise>
										</xsl:choose>
									</xsl:when>
									<xsl:otherwise>
										<xsl:value-of select="."/>
									</xsl:otherwise>
								</xsl:choose>
								<xsl:if test="@unit">
									<xsl:text> </xsl:text>
									<!-- try transforming into a date unit -->
									<xsl:variable name="dateUnitValue">
										<xsl:call-template name="dateUnit">
											<xsl:with-param name="unit" select="@unit"/>
										</xsl:call-template>
									</xsl:variable>
									<xsl:choose>
										<xsl:when test="string-length($dateUnitValue) > 0">
											<xsl:value-of select="$dateUnitValue"/>
										</xsl:when>
										<xsl:otherwise>
											<xsl:value-of select="@unit"/>
											<xsl:text> </xsl:text>
											<xsl:value-of select="$dateUnitValue"/>
										</xsl:otherwise>
									</xsl:choose>
								</xsl:if>
								<xsl:if test="urn:originalText/text()">
									<xsl:text>; </xsl:text>
									<xsl:value-of select="urn:originalText"/>
								</xsl:if>
								<xsl:if test="../urn:reference/urn:externalDocument">
									<xsl:for-each select="../urn:reference/urn:externalDocument">
										<xsl:text>; </xsl:text>
										<xsl:choose>
											<xsl:when test="urn:text/urn:reference/@value">
												<a target="_blank">
													<xsl:attribute name="href"><xsl:value-of select="urn:text/urn:reference/@value"/></xsl:attribute>
													<xsl:value-of select="urn:code/@displayName"/>
												</a>
											</xsl:when>
											<xsl:otherwise>
												<xsl:value-of select="urn:code/@displayName"/>
												<xsl:if test="urn:id/@extension">
													<xsl:text> </xsl:text>
													<xsl:value-of select="urn:id/@extension"/>
												</xsl:if>
											</xsl:otherwise>
										</xsl:choose>
									</xsl:for-each>
								</xsl:if>
							</span>
						</td>
					</tr>
				</xsl:for-each>
				<!--Muudatus2-->
				<xsl:if test="urn:text">
					<tr>
						<xsl:call-template name="padding.td">
							<xsl:with-param name="count" select="$depth"/>
						</xsl:call-template>
						<td colspan="{5 - $depth}">
							<span class="rowTitle">
								<xsl:apply-templates select="../." mode="observation.header"/>
							</span>
							<xsl:text> </xsl:text>
							<span class="rowValue">
								<xsl:value-of select="urn:text"/>
							</span>
						</td>
					</tr>
				</xsl:if>
			</xsl:when>
			<xsl:otherwise>
				<tr>
					<xsl:call-template name="padding.td">
						<xsl:with-param name="count" select="$depth"/>
					</xsl:call-template>
					<td colspan="{5 - $depth}">
						<span class="rowTitle">
							<xsl:apply-templates select="." mode="observation.header"/>
						</span>
						<xsl:if test="urn:code/@code='REFR'">
							<span class="rowTitle">Lokalisatsioon</span>
							<span class="rowValue">
								<xsl:text> </xsl:text>
								<xsl:variable name="root" select="urn:id/@root"/>
								<xsl:variable name="extension" select="urn:id/@extension"/>
								<xsl:value-of select="/urn:ClinicalDocument/urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='INJURY']/urn:entry/urn:act/urn:entryRelationship/urn:organizer/urn:component/urn:observation[urn:id/@root=$root and urn:id/@extension=$extension]/urn:targetSiteCode/@displayName"/>
							</span>
						</xsl:if>
					</td>
				</tr>
			</xsl:otherwise>
		</xsl:choose>
		<xsl:for-each select="urn:entryRelationship/node()">
			<xsl:choose>
				<xsl:when test="name()='observation'">
					<xsl:apply-templates select="." mode="info">
						<xsl:with-param name="depth" select="number($depth) + 1"/>
					</xsl:apply-templates>
				</xsl:when>
				<xsl:when test="name()='organizer'">
					<xsl:apply-templates select="." mode="info">
						<xsl:with-param name="depth" select="number($depth) + 1"/>
					</xsl:apply-templates>
				</xsl:when>
				<!--e-Surm: lisatud piirang kui act/code ei ole DEATH-->
				<xsl:when test="name()='act' and urn:code/@code!='DEATH'">
					<xsl:apply-templates select="." mode="info">
						<xsl:with-param name="depth" select="number($depth) + 1"/>
					</xsl:apply-templates>
				</xsl:when>
				<!--e-Surm: lisatud piirang kui act/code on DEATH-->
				<xsl:when test="name()='act' and urn:code/@code='DEATH'">
					<xsl:apply-templates select="." mode="death">
						<xsl:with-param name="depth" select="number($depth) + 1"/>
					</xsl:apply-templates>
				</xsl:when>
			</xsl:choose>
		</xsl:for-each>
	</xsl:template>
	<!--

  Observation title
  -->
	<xsl:template name="observation.header" match="urn:observation" mode="observation.header">
		<xsl:value-of select="urn:interpretationCode/@displayName"/>
		<xsl:if test="urn:methodCode">
			<xsl:text> (</xsl:text>
			<xsl:for-each select="urn:methodCode">
				<xsl:value-of select="@displayName"/>
				<xsl:if test="urn:originalText">
					<xsl:text>; </xsl:text>
					<xsl:value-of select="urn:originalText"/>
				</xsl:if>
				<xsl:if test="not(position()=last())">
					<xsl:text>, </xsl:text>
				</xsl:if>
			</xsl:for-each>
			<xsl:text>)</xsl:text>
		</xsl:if>
		<xsl:if test="urn:targetSiteCode">
			<xsl:text> (</xsl:text>
			<xsl:for-each select="urn:targetSiteCode">
				<xsl:value-of select="@displayName"/>
				<xsl:if test="urn:originalText">
					<xsl:text>; </xsl:text>
					<xsl:value-of select="urn:originalText"/>
				</xsl:if>
				<xsl:if test="not(position()=last())">
					<xsl:text>, </xsl:text>
				</xsl:if>
			</xsl:for-each>
			<xsl:text>)</xsl:text>
		</xsl:if>
		<xsl:if test="urn:effectiveTime/@value">
			<xsl:text> </xsl:text>
			<xsl:call-template name="dateFormat">
				<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
				<xsl:with-param name="format" select="'time'"/>
			</xsl:call-template>
		</xsl:if>
		<!--Muudatus2-->
		<xsl:if test="urn:effectiveTime/urn:low/@value">
			<xsl:text> </xsl:text>
			<xsl:call-template name="dateFormat">
				<xsl:with-param name="date" select="urn:effectiveTime/urn:low/@value"/>
				<xsl:with-param name="format" select="'time'"/>
			</xsl:call-template>
		</xsl:if>
		<xsl:if test="urn:effectiveTime/urn:high/@value">
			<xsl:text> - </xsl:text>
			<xsl:call-template name="dateFormat">
				<xsl:with-param name="date" select="urn:effectiveTime/urn:high/@value"/>
				<xsl:with-param name="format" select="'time'"/>
			</xsl:call-template>
		</xsl:if>
	</xsl:template>
	<!--

  Timecritical data
  -->
	<xsl:template match="urn:section" mode="ambulanceCard.timecritical">
		<table>
			<tr>
				<td>
					<xsl:apply-templates select="." mode="section.title"/>
				</td>
			</tr>
			<!--veregrupp-->
			<xsl:if test="urn:component/urn:section[urn:code/@code='BLRH']">
				<tr>
					<td>
						<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='BLRH']" mode="bloodRh"/>
					</td>
				</tr>
			</xsl:if>
			<!--rasedus-->
			<xsl:if test="urn:component/urn:section[urn:code/@code='PRGN']">
				<tr>
					<td>
						<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='PRGN']" mode="pregnancy"/>
					</td>
				</tr>
			</xsl:if>
			<!--puude ja töövõimetuse andmed-->
			<xsl:if test="urn:component/urn:section[urn:code/@code='DISABL']">
				<tr>
					<td>
						<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='DISABL']" mode="disability"/>
					</td>
				</tr>
			</xsl:if>
			<!--Allergiad-->
			<xsl:if test="urn:component/urn:section[urn:code/@code='ALL']">
				<tr>
					<td>
						<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='ALL']" mode="diagnoses"/>
					</td>
				</tr>
			</xsl:if>
			<!--Immuniseerimine-->
			<xsl:if test="urn:component/urn:section[urn:code/@code='IMM']">
				<tr>
					<td>
						<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='IMM']" mode="immunization">
							<xsl:with-param name="ageGroup" select="'All'"/>
						</xsl:apply-templates>
					</td>
				</tr>
			</xsl:if>
			<!--Olulised kirurgilised protseduurid-->
			<xsl:if test="urn:component/urn:section[urn:code/@code='STPROC']">
				<tr>
					<td>
						<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='STPROC']" mode="statProcedures"/>
					</td>
				</tr>
			</xsl:if>
			<!--kroonilised haigused-->
			<xsl:if test="urn:component/urn:section[urn:code/@code='DGNCHR']">
				<tr>
					<td>
						<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='DGNCHR']" mode="diagnoses"/>
					</td>
				</tr>
			</xsl:if>
			<!--väljastatud ravimid (apteegist aegkriitiliste andmete teatisega)-->
			<xsl:if test="urn:component/urn:section[urn:code/@code='DRUG']">
				<tr>
					<td>
						<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='DRUG']" mode="drugs"/>
					</td>
				</tr>
			</xsl:if>
			<!--väljastatud ravimid viimase 3 kuu jooksul (Digilugu väljastab)-->
			<xsl:if test="urn:component/urn:section[urn:code/@code='DRUGLST']">
				<tr>
					<td>
						<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='DRUGLST']" mode="drugs"/>
					</td>
				</tr>
			</xsl:if>
			<!--muu oluline lisainfo-->
			<xsl:if test="urn:component/urn:section[urn:code/@code='TCOTHER']">
				<tr>
					<td>
						<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='TCOTHER']" mode="otherInfo"/>
					</td>
				</tr>
			</xsl:if>
			<!--kirurgilised protseduurid (operatsioonid) viimase 3 kuu jooksul-->
			<xsl:if test="urn:component/urn:section[urn:code/@code='PROCES']">
				<tr>
					<td>
						<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='PROCES']" mode="statProcedures"/>
					</td>
				</tr>
			</xsl:if>
			<!--viimane visiit või hospitaliseeriminel-->
			<xsl:if test="urn:component/urn:section[urn:code/@code='CASES']">
				<tr>
					<td>
						<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='CASES']" mode="lastCases"/>
					</td>
				</tr>
			</xsl:if>
		</table>
	</xsl:template>
	<!--

  Template for general entry act info
  -->
	<xsl:template match="urn:act" mode="info">
		<xsl:param name="depth" select="0"/>
		<xsl:if test="urn:code/@code!='HANDOVERHOSP'">
			<tr>
				<xsl:call-template name="padding.td">
					<xsl:with-param name="count" select="$depth"/>
				</xsl:call-template>
				<td colspan="{5 - $depth}">
					<span class="rowTitle">
						<xsl:value-of select="urn:code/@displayName"/>
					</span>
					<xsl:if test="urn:code/urn:originalText">
						<xsl:text> </xsl:text>
						<span class="rowValue">
							<xsl:value-of select="urn:code/urn:originalText"/>
						</span>
					</xsl:if>
					<xsl:if test="urn:effectiveTime/@value">
						<span class="rowTitle">
							<xsl:text>, aeg </xsl:text>
						</span>
						<span class="rowValue">
							<xsl:call-template name="dateFormat">
								<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
								<xsl:with-param name="format" select="'time'"/>
							</xsl:call-template>
						</span>
					</xsl:if>
					<xsl:if test="urn:reasonCode">
						<xsl:text> </xsl:text>
						<span class="rowTitle">
							<xsl:value-of select="urn:reasonCode/@displayName"/>
						</span>
						<xsl:text> </xsl:text>
						<span class="rowValue">
							<xsl:value-of select="urn:reasonCode/urn:originalText"/>
						</span>
					</xsl:if>
					<xsl:if test="urn:text/text()">
						<xsl:text> </xsl:text>
						<span class="rowValue">
							<xsl:value-of select="urn:text"/>
						</span>
					</xsl:if>
				</td>
			</tr>
			<xsl:if test="urn:participant/urn:participantRole">
				<xsl:for-each select="urn:participant/urn:participantRole">
					<tr>
						<xsl:call-template name="padding.td">
							<xsl:with-param name="count" select="number($depth) + 1"/>
						</xsl:call-template>
						<td colspan="{4 - $depth}">
							<span class="rowTitle">
								<xsl:choose>
									<xsl:when test="../@typeCode='LOC'">
										<xsl:text>Asukoht</xsl:text>
									</xsl:when>
									<xsl:when test="../@typeCode='PRF'">
										<xsl:text>Teostaja</xsl:text>
									</xsl:when>
									<xsl:when test="../@typeCode='SBJ'">
										<xsl:text>Osaleja</xsl:text>
									</xsl:when>
									<xsl:when test="../@typeCode='SPRF'">
										<xsl:text>Täiendav abi</xsl:text>
									</xsl:when>
									<xsl:otherwise>
										<xsl:value-of select="../@typeCode"/>
									</xsl:otherwise>
								</xsl:choose>
							</span>
							<xsl:text> </xsl:text>
							<span class="rowValue">
								<xsl:value-of select="urn:code/@displayName"/>
								<xsl:if test="urn:id/@extension">
									<xsl:text> (</xsl:text>
									<xsl:value-of select="urn:id/@extension"/>
									<xsl:text>)</xsl:text>
								</xsl:if>
								<xsl:if test="urn:code/urn:originalText/text()">
									<xsl:text>; </xsl:text>
									<xsl:value-of select="urn:code/urn:originalText"/>
								</xsl:if>
							</span>
						</td>
					</tr>
				</xsl:for-each>
			</xsl:if>
			<xsl:if test="urn:performer/urn:assignedEntity">
				<xsl:for-each select="urn:performer/urn:assignedEntity">
					<tr>
						<xsl:call-template name="padding.td">
							<!--e-Surm: maha võetud  "+ 1"-->
							<xsl:with-param name="count" select="$depth"/>
						</xsl:call-template>
						<td class="rowValue">
							<xsl:apply-templates select="." mode="info"/>
						</td>
					</tr>
				</xsl:for-each>
			</xsl:if>
			<xsl:for-each select="urn:entryRelationship/node()">
				<xsl:choose>
					<xsl:when test="name()='observation'">
						<xsl:apply-templates select="." mode="info">
							<xsl:with-param name="depth" select="number($depth) + 1"/>
						</xsl:apply-templates>
					</xsl:when>
					<xsl:when test="name()='organizer'">
						<xsl:apply-templates select="." mode="info">
							<xsl:with-param name="depth" select="number($depth) + 1"/>
						</xsl:apply-templates>
					</xsl:when>
					<xsl:when test="name()='act'">
						<xsl:apply-templates select="." mode="info">
							<xsl:with-param name="depth" select="number($depth) + 1"/>
						</xsl:apply-templates>
					</xsl:when>
				</xsl:choose>
			</xsl:for-each>
		</xsl:if>
	</xsl:template>
	<!--

  Template for general entry organizer info
  -->
	<xsl:template match="urn:organizer" mode="info">
		<xsl:param name="depth" select="0"/>
		<tr>
			<xsl:call-template name="padding.td">
				<xsl:with-param name="count" select="$depth"/>
			</xsl:call-template>
			<td colspan="{5 - $depth}">
				<span class="rowTitle">
					<xsl:value-of select="urn:code/@displayName"/>
					<!--Muudatus2-->
					<xsl:if test="urn:effectiveTime/@value">
						<xsl:text> </xsl:text>
						<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
							<xsl:with-param name="format" select="'time'"/>
						</xsl:call-template>
					</xsl:if>
				</span>
			</td>
		</tr>
		<xsl:if test="urn:participant/urn:participantRole/urn:code">
			<tr>
				<xsl:call-template name="padding.td">
					<xsl:with-param name="count" select="$depth + 1"/>
				</xsl:call-template>
				<td colspan="{4 - $depth}">
					<table>
						<tr class="rowTitle">
							<th>Osalejad</th>
						</tr>
						<xsl:for-each select="urn:participant/urn:participantRole/urn:code">
							<tr class="rowValue">
								<td class="dataTableCell">
									<xsl:value-of select="@displayName"/>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:procedure/urn:code">
			<tr>
				<xsl:call-template name="padding.td">
					<xsl:with-param name="count" select="$depth + 1"/>
				</xsl:call-template>
				<td colspan="{4 - $depth}">
					<table>
						<tr class="rowTitle">
							<th colspan="5">Protseduurid</th>
						</tr>
						<xsl:for-each select="urn:component/urn:procedure/urn:code">
							<tr class="rowValue">
								<td class="dataTableCell" colspan="5">
									<xsl:value-of select="@displayName"/>
									<xsl:if test="../urn:methodCode">
										<xsl:text>; </xsl:text>
										<xsl:value-of select="../urn:methodCode/@displayName"/>
									</xsl:if>
									<xsl:if test="../urn:methodCode/urn:originalText/text()">
										<xsl:text>; </xsl:text>
										<xsl:value-of select="../urn:methodCode/urn:originalText"/>
									</xsl:if>
									<xsl:if test="urn:originalText/text()">
										<xsl:text>; </xsl:text>
										<xsl:value-of select="urn:originalText"/>
									</xsl:if>
								</td>
							</tr>
							<xsl:if test="../urn:entryRelationship/urn:procedure">
								<tr class="rowValue">
									<td/>
									<td class="dataTableCell">
										<xsl:value-of select="../urn:entryRelationship/urn:procedure/urn:code/@displayName"/>
									</td>
								</tr>
								<tr class="rowValue">
									<td/>
									<td class="dataTableCell">
										<table>
											<xsl:apply-templates select="../urn:entryRelationship/urn:procedure/urn:entryRelationship/urn:observation" mode="info">
												<xsl:with-param name="depth" select="number($depth) + 1"/>
											</xsl:apply-templates>
										</table>
									</td>
								</tr>
							</xsl:if>
							<xsl:if test="../urn:entryRelationship/urn:observation">
								<tr class="rowValue">
									<td/>
									<td class="dataTableCell">
										<table>
											<xsl:apply-templates select="../urn:entryRelationship/urn:observation" mode="info"/>
										</table>
									</td>
								</tr>
							</xsl:if>
							<!--Muudatus2-->
							<xsl:if test="../urn:entryRelationship/urn:organizer">
								<tr class="rowValue">
									<td/>
									<td class="dataTableCell">
										<table>
											<xsl:apply-templates select="../urn:entryRelationship/urn:organizer" mode="info">
												<xsl:with-param name="depth" select="number($depth) + 1"/>
											</xsl:apply-templates>
										</table>
									</td>
								</tr>
							</xsl:if>
						</xsl:for-each>
					</table>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:substanceAdministration[not(@negationInd = 'true')]">
			<tr>
				<td colspan="{5 - $depth}">
					<table>
						<xsl:call-template name="drugs.header"/>
						<xsl:apply-templates select="urn:component/urn:substanceAdministration[not(@negationInd = 'true')]" mode="info"/>
					</table>
				</td>
			</tr>
		</xsl:if>
		<xsl:for-each select="urn:component/node()">
			<xsl:choose>
				<xsl:when test="name()='observation'">
					<xsl:apply-templates select="." mode="info">
						<xsl:with-param name="depth" select="number($depth) + 1"/>
					</xsl:apply-templates>
				</xsl:when>
				<xsl:when test="name()='act'">
					<xsl:apply-templates select="." mode="info">
						<xsl:with-param name="depth" select="number($depth) + 1"/>
					</xsl:apply-templates>
				</xsl:when>
				<xsl:when test="name()='encounter'">
					<xsl:apply-templates select="." mode="info">
						<xsl:with-param name="depth" select="number($depth) + 1"/>
					</xsl:apply-templates>
				</xsl:when>
			</xsl:choose>
		</xsl:for-each>
	</xsl:template>
	<!--

  Template for general entry encounter
  -->
	<xsl:template match="urn:encounter" mode="info">
		<xsl:param name="depth" select="0"/>
		<tr>
			<xsl:call-template name="padding.td">
				<xsl:with-param name="count" select="$depth"/>
			</xsl:call-template>
			<td colspan="{5 - $depth}">
				<span class="rowTitle">
					<xsl:value-of select="urn:code/@displayName"/>
				</span>
				<span class="rowValue">
					<xsl:text> </xsl:text>
					<xsl:apply-templates select="urn:participant/urn:participantRole" mode="info"/>
				</span>
			</td>
		</tr>
	</xsl:template>
	<!--
  
  Template for general participant
  -->
	<xsl:template match="urn:participantRole" mode="info">
		<xsl:value-of select="urn:code/@displayName"/>
		<xsl:if test="urn:code/urn:originalText">
			<xsl:text>, </xsl:text>
			<xsl:value-of select="urn:code/urn:originalText"/>
		</xsl:if>
		<xsl:if test="urn:playingEntity/urn:desc/text()">
			<xsl:text>; </xsl:text>
			<xsl:value-of select="urn:playingEntity/urn:desc"/>
		</xsl:if>
	</xsl:template>
	<!--

  Template for general entry procedure
  -->
	<xsl:template match="urn:procedure" mode="info">
		<xsl:param name="depth" select="0"/>
		<tr>
			<xsl:call-template name="padding.td">
				<xsl:with-param name="count" select="$depth"/>
			</xsl:call-template>
			<td colspan="{5 - $depth}">
				<span class="rowTitle">
					<xsl:value-of select="urn:code/@displayName"/>
					<xsl:if test="urn:targetSiteCode">
						<xsl:text> (</xsl:text>
						<xsl:if test="urn:targetSiteCode/@displayName">
							<xsl:for-each select="urn:targetSiteCode/@displayName">
								<xsl:if test="position() > 1">
									<xsl:text>; </xsl:text>
								</xsl:if>
								<xsl:value-of select="."/>
							</xsl:for-each>
						</xsl:if>
						<xsl:if test="urn:targetSiteCode/urn:originalText/text()">
							<xsl:if test="urn:targetSiteCode/@displayName">
								<xsl:text>; </xsl:text>
							</xsl:if>
							<xsl:value-of select="urn:targetSiteCode/urn:originalText"/>
						</xsl:if>
						<xsl:text>)</xsl:text>
					</xsl:if>
					<xsl:if test="urn:approachSiteCode">
						<xsl:text> (</xsl:text>
						<xsl:if test="urn:approachSiteCode/@displayName">
							<xsl:for-each select="urn:approachSiteCode/@displayName">
								<xsl:if test="position() > 1">
									<xsl:text>; </xsl:text>
								</xsl:if>
								<xsl:value-of select="."/>
							</xsl:for-each>
						</xsl:if>
						<xsl:if test="urn:approachSiteCode/urn:originalText/text()">
							<xsl:if test="urn:approachSiteCode/@displayName">
								<xsl:text>; </xsl:text>
							</xsl:if>
							<xsl:value-of select="urn:approachSiteCode/urn:originalText"/>
						</xsl:if>
						<xsl:text>)</xsl:text>
					</xsl:if>
					<xsl:if test="urn:methodCode">
						<xsl:text> (</xsl:text>
						<xsl:for-each select="urn:methodCode">
							<xsl:if test="position() > 1">
								<xsl:text>; </xsl:text>
							</xsl:if>
							<xsl:value-of select="@displayName"/>
							<xsl:if test="urn:originalText/text()">
								<xsl:if test="@displayName">
									<xsl:text> - </xsl:text>
								</xsl:if>
								<xsl:value-of select="urn:originalText"/>
							</xsl:if>
						</xsl:for-each>
						<xsl:text>)</xsl:text>
					</xsl:if>
					<xsl:if test="urn:effectiveTime/@value">
						<xsl:text> </xsl:text>
						<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
							<xsl:with-param name="format" select="'time'"/>
						</xsl:call-template>
					</xsl:if>
					<xsl:if test="urn:effectiveTime/urn:low/@value">
						<xsl:text> </xsl:text>
						<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:effectiveTime/urn:low/@value"/>
							<xsl:with-param name="format" select="'time'"/>
						</xsl:call-template>
					</xsl:if>
					<xsl:if test="urn:effectiveTime/urn:high/@value">
						<xsl:text> - </xsl:text>
						<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:effectiveTime/urn:high/@value"/>
							<xsl:with-param name="format" select="'time'"/>
						</xsl:call-template>
					</xsl:if>
				</span>
				<xsl:if test="urn:code/urn:originalText">
					<span class="rowValue">
						<xsl:text> </xsl:text>
						<xsl:value-of select="urn:code/urn:originalText"/>
					</span>
				</xsl:if>
			</td>
		</tr>
		<xsl:apply-templates select="urn:entryRelationship/urn:observation" mode="info">
			<xsl:with-param name="depth" select="'1'"/>
		</xsl:apply-templates>
		<!--Muudatus2 kordade arv-->
		<xsl:for-each select="urn:entryRelationship/urn:organizer">
			<tr>
				<xsl:call-template name="padding.td">
					<xsl:with-param name="count" select="1"/>
				</xsl:call-template>
				<td colspan="{5 - $depth}">
					<span class="rowTitle">
						<xsl:value-of select="urn:component/urn:observation/urn:interpretationCode[@code!='16.45']/@displayName"/>
					</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:value-of select="urn:component/urn:observation[urn:interpretationCode/@code!='16.45']/urn:value/@value"/>
					</span>
					<xsl:if test="urn:component/urn:observation/urn:interpretationCode/@code='16.45'">
						<xsl:text> (</xsl:text>
						<span class="rowTitle">
							<xsl:value-of select="urn:component/urn:observation/urn:interpretationCode[@code='16.45']/@displayName"/>
						</span>
						<xsl:text> </xsl:text>
						<span class="rowValue">
							<xsl:value-of select="urn:component/urn:observation[urn:interpretationCode/@code='16.45']/urn:value/@value"/>
						</span>
						<xsl:text>)</xsl:text>
					</xsl:if>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>
	<!--
  
  Template for drug info header row
  -->
	<xsl:template name="drugs.header">
		<tr class="rowTitle">
			<th>Manustamise aeg</th>
			<th>Manustamine</th>
			<th>Annus</th>
			<th>Ravimivorm</th>
			<th>Ravim (ATC)</th>
			<th>Lisainfo</th>
		</tr>
	</xsl:template>
	<!--

  Template for drug info
  -->
	<xsl:template match="urn:substanceAdministration" mode="info">
		<tr class="rowValue">
			<td class="dataTableCell">
				<xsl:call-template name="dateFormat">
					<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
					<xsl:with-param name="format" select="'time'"/>
				</xsl:call-template>
				<xsl:if test="urn:effectiveTime/urn:low">
					<xsl:call-template name="dateFormat">
						<xsl:with-param name="date" select="urn:effectiveTime/urn:low/@value"/>
						<xsl:with-param name="format" select="'time'"/>
					</xsl:call-template>
					<xsl:text> - </xsl:text>
					<xsl:call-template name="dateFormat">
						<xsl:with-param name="date" select="urn:effectiveTime/urn:high/@value"/>
						<xsl:with-param name="format" select="'time'"/>
					</xsl:call-template>
				</xsl:if>
			</td>
			<td class="dataTableCell">
				<xsl:value-of select="urn:routeCode/@displayName"/>
				<xsl:if test="urn:routeCode/urn:originalText/text()">
					<xsl:text>; </xsl:text>
					<xsl:value-of select="urn:routeCode/urn:originalText"/>
				</xsl:if>
			</td>
			<td class="dataTableCell">
				<xsl:value-of select="urn:doseQuantity/@value"/>
				<xsl:text> </xsl:text>
				<xsl:value-of select="urn:doseQuantity/@unit"/>
			</td>
			<td class="dataTableCell">
				<xsl:value-of select="urn:administrationUnitCode/@displayName"/>
				<xsl:if test="urn:administrationUnitCode/urn:originalText/text()">
					<xsl:text> (</xsl:text>
					<xsl:value-of select="urn:administrationUnitCode/urn:originalText"/>
					<xsl:text>)</xsl:text>
				</xsl:if>
			</td>
			<td class="dataTableCell">
				<xsl:apply-templates select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial" mode="info"/>
			</td>
			<td class="dataTableCell">
				<xsl:if test="urn:text">
					<xsl:value-of select="urn:text"/>
				</xsl:if>
				<xsl:if test="urn:entryRelationship">
					<table>
						<xsl:apply-templates select="urn:entryRelationship/node()" mode="info"/>
					</table>
				</xsl:if>
				&#160;
			</td>
		</tr>
	</xsl:template>
	<!--

  Manufactured material general info
  -->
	<xsl:template match="urn:manufacturedMaterial" mode="info">
		<xsl:if test="urn:code">
			<xsl:if test="urn:code/@code">
				<xsl:value-of select="urn:code/@code"/>
				<xsl:text> - </xsl:text>
				<xsl:value-of select="urn:code/@displayName"/>
				<xsl:if test="urn:code/urn:originalText/text()">
					<xsl:text> (</xsl:text>
					<xsl:value-of select="urn:code/urn:originalText/text()"/>
					<xsl:text>)</xsl:text>
				</xsl:if>
				<br/>
			</xsl:if>
			<xsl:if test="urn:code/urn:originalText/text() and not(urn:code/@code)">
				<xsl:value-of select="urn:code/urn:originalText"/>
				<br/>
			</xsl:if>
			<xsl:if test="../../../urn:entryRelationship/urn:supply/urn:product/urn:manufacturedProduct/urn:manufacturedLabeledDrug/urn:code/@displayName">
				<xsl:text>Ravim:</xsl:text>
				<xsl:value-of select="../../../urn:entryRelationship/urn:supply/urn:product/urn:manufacturedProduct/urn:manufacturedLabeledDrug/urn:code/@code"/>
				<xsl:text> </xsl:text>
				<xsl:value-of select="../../../urn:entryRelationship/urn:supply/urn:product/urn:manufacturedProduct/urn:manufacturedLabeledDrug/urn:code/@displayName"/>
				<xsl:text/>
			</xsl:if>
		</xsl:if>
	</xsl:template>
	<!--

  Section title and text block
  Chooses whether to show title & text or only title
  -->
	<xsl:template name="section.title" match="urn:section" mode="section.title">
		<xsl:apply-templates select="." mode="info">
			<xsl:with-param name="showText">
				<xsl:choose>
					<xsl:when test="urn:entry or urn:component">false</xsl:when>
					<xsl:otherwise>true</xsl:otherwise>
				</xsl:choose>
			</xsl:with-param>
		</xsl:apply-templates>
	</xsl:template>
	<!--

 drugs
  -->
	<xsl:template match="urn:section" mode="ambulanceCard.ambulancedrug">
		<table>
			<tr>
				<td>
					<xsl:apply-templates select="." mode="section.title"/>
				</td>
			</tr>
			<tr>
				<td>
					<table>
						<xsl:call-template name="drugs.header"/>
						<xsl:apply-templates select="urn:entry/urn:substanceAdministration[not(@negationInd = 'true')]" mode="info"/>
					</table>
				</td>
			</tr>
		</table>
	</xsl:template>
	<!--

 additional help
  -->
	<xsl:template match="urn:section" mode="ambulanceCard.commonSection">
		<table>
			<tr>
				<td>
					<xsl:apply-templates select="." mode="section.title"/>
				</td>
			</tr>
			<tr>
				<td>
					<table>
						<xsl:for-each select="urn:entry/node()">
							<xsl:choose>
								<xsl:when test="name() = 'observation'">
									<xsl:apply-templates select="." mode="info"/>
								</xsl:when>
								<xsl:when test="name() = 'act'">
									<xsl:apply-templates select="." mode="info"/>
								</xsl:when>
								<xsl:when test="name() = 'organizer'">
									<xsl:apply-templates select="." mode="info"/>
								</xsl:when>
								<xsl:when test="name() = 'procedure'">
									<xsl:apply-templates select="." mode="info"/>
								</xsl:when>
							</xsl:choose>
						</xsl:for-each>
					</table>
				</td>
			</tr>
		</table>
	</xsl:template>
	<!--

 diagnoses
  -->
	<xsl:template match="urn:section" mode="ambulanceCard.dgn">
		<table>
			<tr>
				<td>
					<xsl:apply-templates select="." mode="section.title"/>
				</td>
			</tr>
			<tr>
				<td>
					<table>
						<tr class="rowTitle">
							<th>Liik</th>
							<th>Diagnoos</th>
							<th>Sõnaline diagnoos</th>
							<th>Statistiline liik</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation">
							<tr>
								<td class="dataTableCell">
									<xsl:value-of select="urn:interpretationCode/@displayName"/>
								</td>
								<td class="dataTableCell">
									<xsl:value-of select="urn:value/@code"/>
									<xsl:text> - </xsl:text>
									<xsl:value-of select="urn:value/@displayName"/>
								</td>
								<td class="dataTableCell">
									<xsl:value-of select="urn:value/urn:originalText"/>
								</td>
								<td class="dataTableCell">
									<xsl:value-of select="urn:value/urn:qualifier/urn:value/@displayName"/>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</td>
			</tr>
		</table>
	</xsl:template>
	<!--

  Template for attender staff
  -->
	<xsl:template match="urn:assignedEntity" mode="info">
		<xsl:apply-templates select="urn:assignedPerson/urn:name"/>
		<xsl:if test="urn:id/@extension">
			<xsl:for-each select="urn:id/@extension">
				<xsl:if test="position() > 1 or ../../urn:assignedPerson/urn:name">
					<xsl:text>; </xsl:text>
				</xsl:if>
				<xsl:value-of select="."/>
			</xsl:for-each>
		</xsl:if>
		<xsl:if test="urn:code/@displayName">
			<xsl:text>; </xsl:text>
			<xsl:value-of select="urn:code/@displayName"/>
			<xsl:if test="urn:code/urn:originalText/text()">
				<xsl:text>; </xsl:text>
				<xsl:value-of select="urn:code/urn:originalText"/>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:representedOrganization/urn:asOrganizationPartOf">
			<xsl:text>; </xsl:text>
			<xsl:apply-templates select="urn:representedOrganization/urn:asOrganizationPartOf" mode="info"/>
		</xsl:if>
	</xsl:template>
	<!--

  organization template
  -->
	<xsl:template match="urn:asOrganizationPartOf" mode="info">
		<xsl:value-of select="urn:wholeOrganization/urn:name"/>
		<xsl:if test="urn:wholeOrganization/urn:id/@extension">
			<xsl:text>; </xsl:text>
			<xsl:value-of select="urn:wholeOrganization/urn:id/@extension"/>
		</xsl:if>
		<xsl:if test="urn:code/@displayName">
			<xsl:text>; </xsl:text>
			<xsl:value-of select="urn:code/@displayName"/>
			<xsl:if test="urn:code/urn:originalText/text()">
				<xsl:text>; </xsl:text>
				<xsl:value-of select="urn:code/urn:originalText"/>
			</xsl:if>
		</xsl:if>
	</xsl:template>
	<!--

death template
 e-Surm : uus template
-->
	<xsl:template match="urn:act" mode="death">
		<xsl:param name="depth" select="0"/>
		<xsl:if test="urn:effectiveTime/@value">
			<tr>
				<xsl:call-template name="padding.td">
					<xsl:with-param name="count" select="$depth"/>
				</xsl:call-template>
				<td>
					<span class="rowTitle">
						<xsl:value-of select="urn:code/@displayName"/>
					</span>
					<span class="rowTitle">
						<xsl:text>, aeg </xsl:text>
					</span>
					<span class="rowValue">
						<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
							<xsl:with-param name="format" select="'time'"/>
						</xsl:call-template>
					</span>
				</td>
			</tr>
		</xsl:if>
		<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='399753006' or urn:code/@code='15355001']">
			<tr>
				<xsl:call-template name="padding.td">
					<xsl:with-param name="count" select="$depth"/>
				</xsl:call-template>
				<td>
					<span class="rowTitle">
						<xsl:choose>
							<xsl:when test="urn:code/urn:qualifier/urn:value/@code='398299004'">
								<xsl:text>Surma aeg</xsl:text>
							</xsl:when>
							<xsl:otherwise>
								<xsl:value-of select="urn:code/@displayName"/>
							</xsl:otherwise>
						</xsl:choose>
					</span>
					<xsl:if test="urn:effectiveTime/@value">
						<span class="rowValue">
							<xsl:text> </xsl:text>
							<xsl:call-template name="dateFormat">
								<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
								<xsl:with-param name="format" select="'time'"/>
							</xsl:call-template>
						</span>
					</xsl:if>
				</td>
			</tr>
		</xsl:for-each>
		<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='313384009']/urn:value">
			<tr>
				<xsl:call-template name="padding.td">
					<xsl:with-param name="count" select="$depth"/>
				</xsl:call-template>
				<td>
					<xsl:choose>
						<xsl:when test="@codeSystem">
							<span class="rowTitle">
								<xsl:value-of select="@codeSystemName"/>
							</span>
							<span class="rowValue">
								<xsl:text> </xsl:text>
								<xsl:value-of select="@displayName"/>
								<xsl:if test="../urn:text">
									<xsl:text>, </xsl:text>
									<xsl:value-of select="../urn:text"/>
								</xsl:if>
							</span>
						</xsl:when>
						<xsl:otherwise>
							<span class="rowTitle">
								<xsl:value-of select="../urn:code/@displayName"/>
							</span>
							<xsl:text> </xsl:text>
							<span class="rowValue">
								<xsl:text> </xsl:text>
								<xsl:call-template name="deathaddr"/>
							</span>
						</xsl:otherwise>
					</xsl:choose>
				</td>
			</tr>
		</xsl:for-each>
		<xsl:if test="urn:entryRelationship/urn:observation/urn:participant/urn:participantRole">
			<tr>
				<xsl:call-template name="padding.td">
					<xsl:with-param name="count" select="$depth"/>
				</xsl:call-template>
				<td>
					<xsl:for-each select="urn:entryRelationship/urn:observation/urn:participant/urn:participantRole">
						<span class="rowTitle">
							<xsl:text>Asutus</xsl:text>
						</span>
						<xsl:text> </xsl:text>
						<span class="rowValue">
							<xsl:value-of select="urn:playingEntity/urn:name"/>
							<xsl:if test="urn:id/@extension">
								<xsl:text> (</xsl:text>
								<xsl:value-of select="urn:id/@extension"/>
								<xsl:text>)</xsl:text>
							</xsl:if>
							<xsl:if test="urn:addr/urn:additionalLocator">
								<xsl:text>, </xsl:text>
								<xsl:value-of select="urn:addr/urn:additionalLocator"/>
							</xsl:if>
						</span>
					</xsl:for-each>
				</td>
			</tr>
		</xsl:if>
	</xsl:template>
	<!--e-Surm-->
	<xsl:template name="deathaddr" match="urn:addr">
		<xsl:if test="urn:streetNameBase/text()">
			<xsl:value-of select="urn:streetNameBase"/>
			<xsl:if test="urn:censusTract/text() or urn:streetName/text()">
				<xsl:text>, </xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:censusTract/text()">
			<xsl:value-of select="urn:censusTract"/>
			<xsl:if test="urn:streetName/text()">
				<xsl:text>, </xsl:text>
			</xsl:if>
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
					<xsl:text>, </xsl:text>
				</xsl:otherwise>
			</xsl:choose>
		<xsl:if test="urn:additionalLocator/text()">
			<xsl:value-of select="urn:additionalLocator"/>
			<xsl:if test="urn:streetAddressLine or urn:postalCode or urn:direction or urn:country or urn:precinct">
				<xsl:text>, </xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:precinct/text()">
			<xsl:value-of select="urn:precinct"/>
			<xsl:if test="urn:streetAddressLine or urn:postalCode or urn:direction or urn:country">
				<xsl:text>, </xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:streetAddressLine/text()">
			<xsl:value-of select="urn:streetAddressLine"/>
			<xsl:if test="urn:postalCode or urn:direction or urn:country">
				<xsl:text>, </xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:postalCode/text()">
			<xsl:value-of select="urn:postalCode"/>
			<xsl:if test="urn:direction or urn:country">
					<xsl:text>, </xsl:text>
				</xsl:if>
		</xsl:if>
		<xsl:if test="urn:direction/text()">
			<xsl:text>  </xsl:text>
			<span class="rowTitle">GPS koordinaadid:</span>
			<xsl:text>  </xsl:text>
			<xsl:value-of select="urn:direction/text()"/>
			<xsl:if test="urn:country">
				<xsl:text>, </xsl:text>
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
</xsl:stylesheet>
