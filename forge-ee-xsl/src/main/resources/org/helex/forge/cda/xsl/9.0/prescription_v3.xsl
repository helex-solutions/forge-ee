<?xml version="1.0" encoding="UTF-8"?>
<!--
	
Sylesheet for patient documents
consists root template and header templates
-->
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
	xmlns:urn="urn:hl7-org:v3" xmlns:ext="urn:hl7-EE-DL-Ext:v1"
	xmlns:epsos="urn:epsos-org:ep:medication">
	<xsl:template name="structuredBody.prescription_v2" match="urn:structuredBody"
		mode="prescription_v2">
		<!-- väljastaja-->
		<xsl:if test="../../urn:participant[@typeCode='DIST']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:participant[@typeCode='DIST']"
						mode="distributor"/>
				</td>
			</tr>
		</xsl:if>

		<!-- ostja -->
		<xsl:if test="../../urn:participant[@typeCode='RCV']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:participant[@typeCode='RCV']"
						mode="receiver"/>
				</td>
			</tr>
		</xsl:if>

		<!-- patsient-->
		<xsl:if test="../../urn:recordTarget">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:recordTarget" mode="epicrises"/>
				</td>
			</tr>
		</xsl:if>
		<!-- retsepti üldandmed-->
		<xsl:if test="../../../.">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../../." mode="prescriptionGeneral"/>
				</td>
			</tr>
		</xsl:if>
		<!--SISU-->
		<!-- Määratud ravi ehk Retsept -->
		<tr>
			<td class="tableBlock">
				<table width="100%">
					<tr>
						<td colspan="4" class="blockLabel">
							<xsl:value-of
								select="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:code/@displayName"
							/>
						</td>
					</tr>
					<tr>
						<td>
							<table class="dataTableCell">
								<!-- Diagnoos -->
								<tr>
									<td>
										<table>

											<tr>
												<td class="rowTitle">Diagnoos</td>
												<td class="rowValue" colspan="3">
												<xsl:value-of
												select="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:entryRelationship[urn:observation/urn:code/@code='DGN']/urn:observation/urn:value/@code"/>
												<xsl:if test="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:entryRelationship[urn:observation/urn:code/@code='DGN']/urn:observation/urn:value/@displayName">
												<xsl:text> - </xsl:text>
												<xsl:value-of
												select="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:entryRelationship[urn:observation/urn:code/@code='DGN']/urn:observation/urn:value/@displayName"/>
												</xsl:if>
												</td>
											</tr>
										</table>
									</td>
								</tr>
								<!-- Toimeained -->
								<xsl:if
									test="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient/epsos:ingredient/epsos:subIngredient">
									<tr>
										<td>
											<tr>
												<td>
												<xsl:apply-templates
												select="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient/epsos:ingredient"
												mode="Ingredients"/>
												</td>
											</tr>
										</td>
									</tr>
								</xsl:if>
								<!-- ATC -->
								<xsl:if
									test="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient/epsos:ingredient/epsos:code/@code or 
									urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient/epsos:ingredient/epsos:code/@displayName">
									<tr>
										<td>
											<xsl:apply-templates
												select="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient/epsos:ingredient"
												mode="prescriptionATC"> </xsl:apply-templates>
										</td>
									</tr>
								</xsl:if>
								<!-- Ravivorm -->
								<xsl:if
									test="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:administrationUnitCode/@code">
									<tr>
										<td>
											<xsl:apply-templates
												select="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration"
												mode="prescriptionFormOfTreatment"
											> </xsl:apply-templates>
										</td>
									</tr>
								</xsl:if>
								<!-- Preparaat -->
								<xsl:if
									test="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:asContent/epsos:containerPackagedMedicine/epsos:code/@code">
									<tr>
										<td>
											<tr>
												<td>
												<xsl:apply-templates
												select="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:asContent"
												mode="PackagedMedicine">
												<xsl:with-param name="sectionCode" select="'PRE'"
												/>
												</xsl:apply-templates>
												</td>
											</tr>
										</td>
									</tr>
								</xsl:if>
								<!-- Ühikud ja kirjeldused -->
								<tr>
									<td>
										<table>
											<!-- Ühiku kogus -->
											<tr>
												<td class="rowTitle"> Ühiku kogus </td>
												<td>
												<table>
												<tr>
												<td class="rowValue" colspan="3">
												<xsl:value-of
												select="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:asContent/epsos:containerPackagedMedicine/epsos:capacityQuantity/@value"
												/>
												</td>
												<td class="rowValue" colspan="3">
												<xsl:value-of
												select="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:asContent/epsos:containerPackagedMedicine/epsos:capacityQuantity/@unit"
												/>
												</td>
												</tr>
												</table>
												</td>
											</tr>

											<!-- Ühiku maht -->
											<xsl:if
												test="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:asContent/epsos:containerPackagedMedicine/epsos:subContent/epsos:quantity/epsos:numerator/@value">
												<tr>
												<td class="rowTitle"> Ühiku maht </td>
												<td>
												<table>
												<tr>
												<td class="rowValue" colspan="3">
												<xsl:value-of
												select="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:asContent/epsos:containerPackagedMedicine/epsos:subContent/epsos:quantity/epsos:numerator/@value"
												/>
												</td>
												<td class="rowValue" colspan="3">
												<xsl:value-of
												select="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:asContent/epsos:containerPackagedMedicine/epsos:subContent/epsos:quantity/epsos:numerator/@unit"
												/>
												</td>
												</tr>
												</table>
												</td>
												</tr>
											</xsl:if>
											<!-- Ekstemporaalse ravimi kirjeldus -->
											<xsl:if
												test="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/epsos:subjectOf4/epsos:observationGoal/epsos:text/text()">
												<tr>
												<td class="rowTitle"> Ekstemporaalse ravimi
												kirjeldus </td>
												<td>
												<table>
												<tr>
												<td class="rowValue" colspan="3">
												<xsl:value-of
												select="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/epsos:subjectOf4/epsos:observationGoal/epsos:text"
												/>
												</td>
												</tr>
												</table>
												</td>
												</tr>
											</xsl:if>
											<!-- Selgitused -->
											<tr>
												<td class="rowTitle"> Täiendavad selgitused </td>
												<td>
												<table>
												<tr>
												<td class="rowValue" colspan="3">
												<xsl:value-of
												select="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:desc"
												/>
												</td>
												</tr>
												</table>
												</td>
											</tr>
										</table>
									</td>
								</tr>
								<!-- Meditsiiniseadme kaart -->
								<xsl:if
									test="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:entryRelationship/urn:supply/urn:code/@code='MEDSUPPL'">
									<tr>
										<td>
											<tr>
												<td>
												<xsl:apply-templates
												select="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:entryRelationship/urn:supply[urn:code/@code='MEDSUPPL']"
												mode="PresciptionMedicalCard"/>
												</td>
											</tr>
										</td>
									</tr>
								</xsl:if>
								<!-- Annustamine -->
								<tr>
									<td>
										<tr>
											<td>
												<xsl:apply-templates
												select="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration"
												mode="PresciptionDosage"/>
											</td>
										</tr>
									</td>
								</tr>
								<!-- Soodusmäär ja med tingimus -->
								<xsl:if
									test="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:entryRelationship[urn:act/urn:code/@code='soodusmaar']/urn:act/urn:code/@code">
									<tr>
										<td>
											<tr>
												<td>
												<table>
												<xsl:apply-templates
												select="urn:component[urn:section/urn:code/@code='PRE']/urn:section/urn:entry/urn:substanceAdministration/urn:entryRelationship[urn:act/urn:code/@code='soodusmaar']/urn:act"
												mode="PresciptionReducedRate"/>
												</table>
												</td>
											</tr>
										</td>
									</tr>
								</xsl:if>
							</table>
						</td>
					</tr>
					<tr>
						<td>&#160;</td>
					</tr>
				</table>
			</td>
		</tr>
		<!-- Väljastatud ravim -->
		<xsl:if test="urn:component[urn:section/urn:code/@code='DRUG']/urn:section/urn:entry">
		<tr>
			<td class="tableBlock">
				<table width="100%">
					<tr>
						<td colspan="4" class="blockLabel">
							<xsl:value-of
								select="urn:component[urn:section/urn:code/@code='DRUG']/urn:section/urn:code/@displayName"
							/>
						</td>
					</tr>
					<tr>
						<td>
							<table class="dataTableCell">
								<!-- ATC -->
								<xsl:if
									test="urn:component[urn:section/urn:code/@code='DRUG']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient/epsos:ingredient/epsos:code/@code">
									<tr>
										<td>
											<xsl:apply-templates
												select="urn:component[urn:section/urn:code/@code='DRUG']/urn:section/urn:entry/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient/epsos:ingredient"
												mode="prescriptionATC"> </xsl:apply-templates>
										</td>
									</tr>
								</xsl:if>
								<!-- Ravivorm -->
								<xsl:if
									test="urn:component[urn:section/urn:code/@code='DRUG']/urn:section/urn:entry/urn:substanceAdministration/urn:administrationUnitCode/@code">
									<tr>
										<td>
											<xsl:apply-templates
												select="urn:component[urn:section/urn:code/@code='DRUG']/urn:section/urn:entry/urn:substanceAdministration"
												mode="prescriptionFormOfTreatment"
											> </xsl:apply-templates>
										</td>
									</tr>
								</xsl:if>
								<!-- Preparaadid -->
								<xsl:for-each
									select="urn:component[urn:section/urn:code/@code='DRUG']/urn:section/urn:entry/urn:substanceAdministration">
									<tr>
										<td>
											<tr>
												<td>
												<xsl:apply-templates
												select="urn:entryRelationship[@typeCode='COMP']/urn:supply/urn:product/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:asContent"
												mode="PackagedMedicine">
												<xsl:with-param name="sectionCode" select="'DRUG'"/>
												<xsl:with-param name="showPosition" select="'Yes'"
												/>
												</xsl:apply-templates>
												</td>
											</tr>
										</td>
									</tr>
								</xsl:for-each>
								<!-- Annustamine -->
								<xsl:if test="urn:component/urn:section[urn:code/@code='DRUG']/urn:entry/urn:substanceAdministration/urn:effectiveTime or 
								urn:component/urn:section[urn:code/@code='DRUG']/urn:section/urn:entry/urn:substanceAdministration/urn:doseQuantity or 
								urn:component/urn:section[urn:code/@code='DRUG']/urn:section/urn:entry/urn:substanceAdministration/urn:rateQuantity">
								<tr>
									<td>
										<xsl:apply-templates
											select="urn:component[urn:section/urn:code/@code='DRUG']/urn:section/urn:entry/urn:substanceAdministration"
											mode="PresciptionDosage"> </xsl:apply-templates>
									</td>
								</tr>
								</xsl:if>
							</table>
						</td>
					</tr>
					<tr>
						<td>&#160;</td>
					</tr>
				</table>
			</td>
		</tr>
		<tr>
			<td>&#160;</td>
		</tr>
		</xsl:if>
	</xsl:template>
</xsl:stylesheet>
