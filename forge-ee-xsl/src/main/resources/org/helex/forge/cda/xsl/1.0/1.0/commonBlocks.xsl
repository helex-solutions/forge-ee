<?xml version="1.0" encoding="UTF-8"?>
<!--

Stylesheet for common blocks templates
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3">
	
<!--
Template for patient general info
	-->
	<xsl:template name="patientRole" match="urn:patientRole" mode="epicrises">
	
		
		<table>
			<tr>
				<td colspan="4" class="blockLabel">Patsient</td>
			</tr>
			<xsl:apply-templates select="urn:patient"/>
			<p/>
			<tr>
				<td colspan="2">
					<span class="rowTitle">Elukoht</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:apply-templates select="urn:addr[@use='PHYS']"/>
					</span>
				</td>
			</tr>
			<tr>
				<td>
					<span class="rowTitle">Töökoht</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:value-of select="urn:providerOrganization/urn:name"/>
					</span>
				</td>
				<td>
					<span class="rowTitle">Amet</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:value-of select="urn:providerOrganization/urn:templateId[@root='1.3.6.1.4.1.28284.6.2.3.1.1']/@assigningAuthorityName"/>
					</span>
				</td>
			</tr>		
			<!-- contacts -->
			<tr>
				<td>
					<xsl:call-template name="contacts"/>
				</td>
			</tr>
		</table>
	</xsl:template>
	<!--

	Template for persons personal info
	-->
	<xsl:template name="patient" match="urn:patient">
		<tr>
			<td colspan="2">
				<span class="rowTitle">Eesnimi</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:name/urn:given"/>
				</span>
			</td>
		</tr>
		<tr>
			<td colspan="2">
				<span class="rowTitle">Perekonnanimi</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:name/urn:family"/>
				</span>
			</td>
		</tr>
		<tr>
			<td>
				<span class="rowTitle">Sugu</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:administrativeGenderCode/@displayName"/>
				</span>
			</td>
			<td>
				<span class="rowTitle">Isikukood</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="../urn:id[@root='1.3.6.1.4.1.28284.6.2.2.1']/@extension"/>
				</span>
			</td>
		</tr>		
		<tr>
			<td>
				<span class="rowTitle">Sünniaeg</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:call-template name="dateFormat">
						<xsl:with-param name="date" select="urn:birthTime/@value"/>
					</xsl:call-template>
				</span>
			</td>
			<td>
				<span class="rowTitle">Vanus</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:apply-templates select="urn:birthTime/urn:width"/>
				</span>
			</td>
		</tr>
		<tr>
			<td colspan="2">
				<span class="rowTitle">Sünnikoht</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:apply-templates select="urn:birthplace/urn:place/urn:addr"/>
				</span>
			</td>
		</tr>		

				
	</xsl:template>
	<!--

	Template for patient age
	-->
	<xsl:template name="width" match="urn:width">
		<xsl:value-of select="@value"/>
		<xsl:text> </xsl:text>
		<xsl:call-template name="dateUnit">
			<xsl:with-param name="unit" select="@unit"/>
		</xsl:call-template>
	</xsl:template>
	<!--

	Template for persons contacts
	-->
	<xsl:template name="contacts">
		<table>
			<tr>
				<td colspan="4" class="blockLabel">Kontaktisikud</td>
			</tr>
			<tr class="rowTitle">
				<th>Nimi</th>
				<th>Isikukood</th>
				<th>Seos patsiendiga </th>
				<th>Telefoninumber</th>
			</tr>
			<xsl:for-each select="urn:patient/urn:guardian">
				<tr class="rowValue">
					<td class="dataTableCell">
						<xsl:apply-templates select="urn:guardianPerson/urn:name"/>
					</td>
					<td class="dataTableCell">
						<xsl:value-of select="urn:id[@root='1.3.6.1.4.1.28284.6.2.2.1']/@extension"/>
					</td>
					<td class="dataTableCell">
						<xsl:value-of select="urn:code/@displayName"/>
					</td>
					<td class="dataTableCell">
						<xsl:value-of select="substring(urn:telecom/@value,5)"/>
					</td>
				</tr>
			</xsl:for-each>
		</table>
	</xsl:template>



<!--
Template for patient general info - timecritical
	-->
	<xsl:template name="patient.timecritical" match="urn:patient" mode="timecritical">
	
		
		<table>
			<tr>
				<td colspan="4" class="blockLabel">Patsient</td>
			</tr>
			<tr>
			<td colspan="2">
				<span class="rowTitle">Eesnimi</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:name/urn:given"/>
				</span>
			</td>
		</tr>
		<tr>
			<td colspan="2">
				<span class="rowTitle">Perekonnanimi</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:name/urn:family"/>
				</span>
			</td>
		</tr>
		<tr>
			
<td>
				<span class="rowTitle">Isikukood</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="../urn:id[@root='1.3.6.1.4.1.28284.6.2.2.1']/@extension"/>
				</span>
			</td>
		</tr>		
		<tr>
			<td>
				<span class="rowTitle">Sünniaeg</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:call-template name="dateFormat">
						<xsl:with-param name="date" select="urn:birthTime/@value"/>
					</xsl:call-template>
				</span>
			</td>
			<td>
				<span class="rowTitle">Vanus</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:apply-templates select="urn:birthTime/urn:width"/>
				</span>
			</td>
		</tr>
		<xsl:if test="../urn:addr">
		<tr>
				<td colspan="2">
					<span class="rowTitle">Elukoht</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:apply-templates select="../urn:addr"/>
					</span>
				</td>
		</tr>
		</xsl:if>
		<!-- contacts -->
			<xsl:if test="../../urn:patientRole/urn:patient/urn:guardian">
			<xsl:for-each select="../../urn:patientRole">
			<tr>
				<td>
					<xsl:call-template name="contacts"/>
				</td>
			</tr>
			</xsl:for-each>
			</xsl:if>
		</table>
		
	</xsl:template>


<!--
Template for patient general info - stat
	-->
	<xsl:template name="patientRole.stat" match="urn:patientRole" mode="stat">
	
		
		<table>
			<tr>
				<td colspan="2" class="blockLabel">Patsient</td>
			</tr>
			
		<tr>
			<td>
				<span class="rowTitle">Sugu</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:patient/urn:administrativeGenderCode/@displayName"/>
				</span>
			</td>
			<td>
				<span class="rowTitle">Isikukood</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:id[@root='1.3.6.1.4.1.28284.6.2.2.1']/@extension"/>
				</span>
			</td>
		</tr>		
		<tr>
			<td>
				<span class="rowTitle">Sünniaeg</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:call-template name="dateFormat">
						<xsl:with-param name="date" select="urn:patient/urn:birthTime/@value"/>
					</xsl:call-template>
				</span>
			</td>
			<td>
				<span class="rowTitle">Vanus</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:apply-templates select="urn:patient/urn:birthTime/urn:width"/>
				</span>
			</td>
		</tr>
		<tr>
				<td colspan="2">
					<span class="rowTitle">Elukoht</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:apply-templates select="urn:addr[@use='PHYS']"/>
					</span>
				</td>
		</tr>
		</table>
	</xsl:template>


<!--
Template for patient general info - application
	-->
	<xsl:template name="patientRole.application" match="urn:patientRole" mode="application">
	
		
		<table>
			<tr>
				<td colspan="4" class="blockLabel">Patsient</td>
			</tr>
		
			<tr>
			<td colspan="2">
				<span class="rowTitle">Eesnimi</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:patient/urn:name/urn:given"/>
				</span>
			</td>
			</tr>
			<tr>
			<td colspan="2">
				<span class="rowTitle">Perekonnanimi</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:patient/urn:name/urn:family"/>
				</span>
			</td>
			</tr>
			<tr>
			<td>
				<span class="rowTitle">Isikukood</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:id[@root='1.3.6.1.4.1.28284.6.2.2.1']/@extension"/>
				</span>
			</td>
			</tr>		
			<tr>
				<td colspan="2">
					<span class="rowTitle">Elukoht</span>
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
			</tr>
			
		</table>
	</xsl:template>

<!--
Template for trustPerson general info - trustPerson
	-->
	<xsl:template name="guardian.trustPerson" match="urn:guardian" mode="trustPerson">
	
		
		<table>
			<tr>
				<td colspan="4" class="blockLabel">Usaldusisik</td>
			</tr>
		
			<tr>
			<td colspan="2">
				<span class="rowTitle">Eesnimi</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:guardianPerson/urn:name/urn:given"/>
				</span>
			</td>
			</tr>
			<tr>
			<td colspan="2">
				<span class="rowTitle">Perekonnanimi</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:guardianPerson/urn:name/urn:family"/>
				</span>
			</td>
			</tr>
			<tr>
			<td>
				<span class="rowTitle">Isikukood</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:id[@root='1.3.6.1.4.1.28284.6.2.2.1']/@extension"/>
				</span>
			</td>
			</tr>		
			<tr>
				<td colspan="2">
					<span class="rowTitle">Elukoht</span>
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
			</tr>
			
		</table>
	</xsl:template>


<!--
Template for patient general info - child
	-->
	<xsl:template name="patient.child" match="urn:patient" mode="child">
	
	<xsl:if test="../../urn:realmCode[@code='PAT']">
		
	<table>
		<tr>
				<td colspan="4" class="blockLabel">Vastsündinu</td>
		</tr>
		<tr>
			<td colspan="2">
				<span class="rowTitle">Eesnimi</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:name/urn:given"/>
				</span>
			</td>
		</tr>
		<tr>
			<td colspan="2">
				<span class="rowTitle">Perekonnanimi</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:name/urn:family"/>
				</span>
			</td>
		</tr>
		<tr>
			<td>
				<span class="rowTitle">Sugu</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:administrativeGenderCode/@displayName"/>
				</span>
			</td>			
			<td>
				<span class="rowTitle">Isikukood</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="../urn:id[@root='1.3.6.1.4.1.28284.6.2.2.1']/@extension"/>
				</span>
			</td>
		</tr>		
		<tr>
			<td>
				<span class="rowTitle">Sünniaeg</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:call-template name="dateFormat">
						<xsl:with-param name="date" select="urn:birthTime/@value"/>
					</xsl:call-template>
				</span>
			</td>
			<td>
				<span class="rowTitle">Vanus</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:apply-templates select="urn:birthTime/urn:width"/>
				</span>
			</td>
		</tr>

		<tr>
				<td colspan="2">
					<span class="rowTitle">Elukoht</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:apply-templates select="../urn:addr"/>
					</span>
				</td>
		</tr>
		</table>
	</xsl:if>
	</xsl:template>



<!--
Template for patient general info - mother
	-->
	<xsl:template name="patient.mother" match="urn:patient" mode="mother">
	
	<xsl:if test="../../urn:realmCode[@code='GUARD']">	
	
	<table>
		<tr>
				<td colspan="4" class="blockLabel">Ema</td>
		</tr>
		<tr>
			<td colspan="2">
				<span class="rowTitle">Eesnimi</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:name/urn:given"/>
				</span>
			</td>
		</tr>
		<tr>
			<td colspan="2">
				<span class="rowTitle">Perekonnanimi</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:name/urn:family"/>
				</span>
			</td>
		</tr>
		<tr>		
			<td>
				<span class="rowTitle">Isikukood</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="../urn:id[@root='1.3.6.1.4.1.28284.6.2.2.1']/@extension"/>
				</span>
			</td>
		</tr>		
		<tr>
			<td>
				<span class="rowTitle">Sünniaeg</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:call-template name="dateFormat">
						<xsl:with-param name="date" select="urn:birthTime/@value"/>
					</xsl:call-template>
				</span>
			</td>
			<td>
				<span class="rowTitle">Vanus</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:apply-templates select="urn:birthTime/urn:width"/>
				</span>
			</td>
		</tr>
		<tr>	
				<td colspan="2">
					<span class="rowTitle">Elukoht</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:apply-templates select="../urn:addr"/>
					</span>
				</td>
		</tr>
		</table>
	</xsl:if>
	</xsl:template>



<!--

	template for free text blocks
	-->
	<xsl:template name="section.text" match="urn:section" mode="text">
		<table>
			<tr>
				<td class="blockLabel" colspan="2">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<tr>
				<td>
					<xsl:apply-templates select="urn:text" mode="text"/>
				</td>
			</tr>
		</table>
	</xsl:template>
	<!--

	Template for drug prescriptionss
	-->
	<xsl:template name="section.drugs" match="urn:section" mode="drugs">
		<table>
			<tr>
				<td colspan="5" class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<xsl:choose>
				<xsl:when test="urn:text/@styleCode='formatted'">
					<xsl:apply-templates select="urn:text" mode="row"/>
				</xsl:when>
				<xsl:otherwise>
					<tr class="rowTitle">
						<th>Retsepti nr.</th>
						<th>ATC kood</th>
						<th>Toimeaine nimetus</th>
						<th>Ravimvorm</th>
						<th>Ühekordne annus</th>
						<th>Manustamiskordi</th>

					</tr>
					<xsl:for-each select="urn:entry/urn:substanceAdministration">
						<tr class="rowValue">
							<td class="dataTableCell">
								<xsl:value-of select="urn:id[@root='1.3.6.1.4.1.28284.6.2.4.4']/@extension"/>
							</td>
							<td class="dataTableCell">
								<xsl:value-of select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code/@code"/>
							</td>
							<td class="dataTableCell">
								<xsl:value-of select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code/@displayName"/>
							</td>
							<td class="dataTableCell">
								<xsl:value-of select="urn:precondition/urn:criterion/urn:value/@displayName"/>
							</td>
							<td class="dataTableCell">
								<xsl:value-of select="urn:doseQuantity/@value"/>
								<xsl:text> </xsl:text>
								<xsl:value-of select="urn:doseQuantity/@unit"/>
							</td>
							<td class="dataTableCell">
								<xsl:value-of select="urn:rateQuantity/@value"/>
								<xsl:text> x </xsl:text>
								<xsl:call-template name="dateUnit">
									<xsl:with-param name="mode" select="'per'"/>
									<xsl:with-param name="unit" select="urn:rateQuantity/@unit"/>
								</xsl:call-template>
							</td>
							
						</tr>
					</xsl:for-each>
				</xsl:otherwise>
			</xsl:choose>
		</table>
	</xsl:template>
	
<!--

Template for birthTest detail info
	-->
	<xsl:template name="section.birthTest" match="urn:section" mode="birthTests">
	
		<table>
			<tr>
				<td colspan="8" class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<tr>
				<td colspan="8">Otoakustiline emissioon	
				</td>
			</tr>
			<tr>
				<td class="rowTitle" colspan="2">Kuupäev</td>
				<td class="rowValue" colspan="6">
				<xsl:call-template name="dateFormat">
				<xsl:with-param name="date" select="urn:entry/urn:procedure[urn:code/@code='OAE']/urn:effectiveTime/@value"/>
				</xsl:call-template>
				</td>
			</tr>
			<tr>
				<td class="rowTitle" colspan="2">Parem</td>
				<td class="rowValue" colspan="6">
				<xsl:value-of select="urn:entry/urn:procedure/urn:entryRelationship/urn:observation[urn:code/@code='OAEP']/urn:value"/>
				</td>
			</tr>				
			<tr>
				<td class="rowTitle" colspan="2">Vasak</td>
				<td class="rowValue" colspan="6">
				<xsl:value-of select="urn:entry/urn:procedure/urn:entryRelationship/urn:observation[urn:code/@code='OAEV']/urn:value"/>
				</td>
			</tr>	
			<tr>
				<td colspan="8">Ainevahetuse skriining
				</td>
			</tr>
			<xsl:for-each select="urn:entry/urn:procedure[urn:code/@code='SCR']">

			<tr class="rowTitle">
				<th colspan="2">Kuupäev</th>

				<th colspan="6">Nimetus</th>

			</tr>
			<tr class="dataTableCell">
				<td class="dataTableCell" colspan="2">
				<xsl:call-template name="dateFormat">
				<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
				</xsl:call-template>
				</td>
				<td class="dataTableCell" colspan="6">
				<xsl:value-of select="urn:reference/urn:externalProcedure/urn:code[@codeSystem='2.16.840.1.113883.6.1']/@code"/>
				<xsl:text> - </xsl:text>
				<xsl:value-of select="urn:reference/urn:externalProcedure/urn:code[@codeSystem='2.16.840.1.113883.6.1']/@displayName"/>

				</td>
			</tr>				
			</xsl:for-each>
			
			<tr>
				<td colspan="8">
					
				<xsl:apply-templates select="../urn:section[urn:code/@code='BANA']" mode="tests"/>
					
				</td>
			</tr>
			
		</table>
	</xsl:template>
	<!--


	Template for procedures, surgery and tests
	-->
	<xsl:template name="procedures">
		<xsl:param name="dontShowText"/>
		<table>
			<tr>
				<td>
					<xsl:choose>
						<xsl:when test="$dontShowText">
							<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='STATPROC']" mode="statProcedures"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='PROC']" mode="procedures"/>
						</xsl:otherwise>
					</xsl:choose>
				</td>
			</tr>
			<tr>
				<td>
					<xsl:choose>
						<xsl:when test="$dontShowText">
							<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='STSUR']" mode="statProcedures"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='SUR']" mode="surgery"/>
						</xsl:otherwise>
					</xsl:choose>
				</td>
			</tr>
			<tr>
				<td>
					<xsl:choose>
						<xsl:when test="$dontShowText">
							<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='STANA']" mode="statProcedures"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='ANA']" mode="tests"/>
						</xsl:otherwise>
					</xsl:choose>
				</td>
			</tr>
		</table>
	</xsl:template>
	<!--

	Template for procedures detail info
	-->
	<xsl:template name="section.procedures" match="urn:section" mode="procedures">
		<table>
			<tr>
				<td colspan="4" class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<xsl:choose>
				<xsl:when test="urn:text/@styleCode='formatted'">
					<xsl:apply-templates select="urn:text" mode="row"/>
				</xsl:when>
				<xsl:otherwise>
					<tr class="rowTitle">
						<th>Kuupäev</th>
						<th>HK Hinnakirja kood</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:procedure">
						<tr class="rowValue">
							<td class="dataTableCell">
								<xsl:call-template name="dateFormat">
									<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
		
							<td class="dataTableCell">
								<xsl:apply-templates select="urn:reference/urn:externalProcedure/urn:code[@codeSystem='1.3.6.1.4.1.28284.6.2.1.6.1']" mode="formatting"/>
							</td>
						</tr>
						<tr class="rowValue">
							<td class="dataTableCell" colspan="4">
								<xsl:value-of select="urn:text"/>
							</td>
						</tr>
					</xsl:for-each>
				</xsl:otherwise>
			</xsl:choose>
		</table>
	</xsl:template>
	<!--

	Template for operations
	-->
	<xsl:template name="section.surgery" match="urn:section" mode="surgery">
		<table>
			<tr>
				<td colspan="6" class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<xsl:choose>
				<xsl:when test="urn:text/@styleCode='formatted'">
					<xsl:apply-templates select="urn:text" mode="row"/>
				</xsl:when>
				<xsl:otherwise>
					<tr class="rowTitle">
						<th>Kuupäev</th>
						<th>Operatsiooni koodid NCSP</th>
						<th>Anesteesia liik </th>
						<th>lisavahendid</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:procedure">
						<tr class="rowValue">
							<td class="dataTableCell">
								<xsl:call-template name="dateFormat">
									<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
					
							<td class="dataTableCell">
								<xsl:for-each select="urn:reference/urn:externalProcedure/urn:code[@codeSystem='1.3.6.1.4.1.28284.6.2.1.9.1']">
									<xsl:apply-templates select="." mode="formatting"/>
									<br/>
								</xsl:for-each>
							</td>
							<td class="dataTableCell">
								<xsl:value-of select="urn:methodCode/@displayName"/>
							</td>
							<td class="dataTableCell">
								<xsl:for-each select="urn:entryRelationship/urn:supply">
									<xsl:apply-templates select="urn:code" mode="formatting"/>
									<br/>
								</xsl:for-each>
							</td>
						</tr>
						<tr class="rowValue">
							<td class="dataTableCell" colspan="4">
								<xsl:value-of select="urn:text"/>
							</td>
						</tr>
					</xsl:for-each>
				</xsl:otherwise>
			</xsl:choose>
		</table>
	</xsl:template>
	<!--

	Template for blood/Rh
	-->
	<xsl:template name="section.bloodRh" match="urn:section" mode="bloodRh">
		
				<table>
					<tr>
						<td class="blockLabel" colspan="3">
							<xsl:value-of select="urn:title"/>
						</td>
					</tr>
					<tr>
						<td class="rowTitle">Veregrupp</td>
						<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:procedure/urn:entryRelationship/urn:observation/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.29.1']/@displayName"/>
						</td>

						<td class="rowTitle">määramise kuupäev: </td>
					<td class="rowValue">
							<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:entry/urn:procedure/urn:entryRelationship/urn:observation[urn:value/@codeSystem='1.3.6.1.4.1.28284.6.2.1.29.1']/urn:effectiveTime/@value"/>
							<xsl:with-param name="format" select="'time'"/>
							</xsl:call-template>
						</td>
					


					</tr>
					<tr>
						<td class="rowTitle">Rh</td>
						<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:procedure/urn:entryRelationship/urn:observation/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.22.1']/@displayName"/>
						</td>

						<td class="rowTitle">määramise kuupäev: </td>
					<td class="rowValue">
							<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:entry/urn:procedure/urn:entryRelationship/urn:observation[urn:value/@codeSystem='1.3.6.1.4.1.28284.6.2.1.22.1']/urn:effectiveTime/@value"/>
							<xsl:with-param name="format" select="'time'"/>
							</xsl:call-template>
						</td>
					


					</tr>	

				</table>
				
		
	</xsl:template>
	<!--	




	Template for pregnancy
	-->
	<xsl:template name="section.pregnancy" match="urn:section" mode="pregnancy">
		
				<table>
					<tr>
						<td class="blockLabel" colspan="2">
							<xsl:value-of select="urn:title"/>
						</td>
					</tr>
					<tr>
						<td class="rowTitle">Arvele võtmise kuupäev</td>
					<td class="rowValue">
							<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:entry/urn:observation/urn:effectiveTime/@value"/>
							<xsl:with-param name="format" select="'time'"/>
							</xsl:call-template>
						</td>


					</tr>
					<tr>
						<td class="rowTitle">Kestvus nädalates</td>
						<td class="rowValue"><span>
							<xsl:apply-templates select="urn:entry/urn:observation/urn:effectiveTime/urn:width"/>
						</span>
							
						</td>
					</tr>					

				</table>
				
		
	</xsl:template>
	<!--	


	Template for prgnEncounter
	-->
	<xsl:template name="section.prgnEncounter" match="urn:section" mode="prgnEncounter">
		
				<table>
					<tr>
						<td class="blockLabel" colspan="2">
							<xsl:value-of select="urn:title"/>
						</td>
					</tr>
					<tr>
						<td class="rowTitle">Loote-ja sünnikahjustuse riskitegurid</td>
						<td class="rowValue">
						<xsl:value-of select="urn:text/urn:paragraph/urn:content"/>
						</td>
					</tr>
					<tr>
						<td class="rowTitle">Mitmes rasedus</td>
					<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='PRGNNR']/urn:value/urn:width/@value"/>
						
						</td>


					</tr>
					<tr>
						<td class="rowTitle">Mitmes sünnitus</td>
					<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='BIRTHNR']/urn:value/urn:width/@value"/>
						
						</td>


					</tr>	

					<tr>
						<td class="rowTitle">Gestatsiooniaeg nädalates</td>
						<td class="rowValue">
							<xsl:apply-templates select="urn:entry/urn:observation[urn:interpretationCode/@code='PRGNWK']/urn:value/urn:width"/>
						
						</td>


					</tr>	





				</table>
				
		
	</xsl:template>
	<!--	



Template for birthData
	-->
	<xsl:template name="section.birthData" match="urn:section" mode="birthData">
		
				<table>
					<tr>
						<td class="blockLabel" colspan="2">
							<xsl:value-of select="urn:title"/>
						</td>
					</tr>
					<tr>
						<td class="rowTitle">Vastsündinu ajalisus</td>
					<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='BIRTH']/urn:value/@code"/>
							<xsl:text> - </xsl:text>
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='BIRTH']/urn:value/@displayName"/>
						
						</td>


					</tr>
					<tr>
						<td class="rowTitle">Sünnikaal</td>
					<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='BWEIGTH']/urn:value/urn:width/@value"/>
							<xsl:text> </xsl:text>
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='BWEIGTH']/urn:value/urn:width/@unit"/>
						</td>


					</tr>	

					<tr>
						<td class="rowTitle">Pikkus</td>
					<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='BLENGTH']/urn:value/urn:width/@value"/>
							<xsl:text> </xsl:text>
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='BLENGTH']/urn:value/urn:width/@unit"/>
						</td>


					</tr>	

					<tr>
						<td class="rowTitle">Peaümbermõõt</td>
					<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='HPM']/urn:value/urn:width/@value"/>
							<xsl:text> </xsl:text>
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='HPM']/urn:value/urn:width/@unit"/>
						</td>


					</tr>			
					<tr>
						<td class="rowTitle">Rinnaümbermõõt</td>
					<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='BPM']/urn:value/urn:width/@value"/>
							<xsl:text> </xsl:text>
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='BPM']/urn:value/urn:width/@unit"/>
						</td>


					</tr>	
					<tr>
						<td class="rowTitle">Apgar 1 minutil</td>
					<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='APGAR1']/urn:value/@code"/>
							<xsl:text> - </xsl:text>
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='APGAR1']/urn:value/@displayName"/>
						
						</td>


					</tr>
					<tr>
						<td class="rowTitle">Apgar 5 minutil</td>
					<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='APGAR5']/urn:value/@code"/>
							<xsl:text> - </xsl:text>
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='APGAR5']/urn:value/@displayName"/>
						
						</td>


					</tr>

				</table>
				
		
	</xsl:template>
	<!--	


Template for bLeaveState
	-->
	<xsl:template name="section.bLeaveState" match="urn:section" mode="bLeaveState">
		
				<table>
					<tr>
						<td class="blockLabel" colspan="2">
							<xsl:value-of select="urn:title"/>
						</td>
					</tr>
					<tr>
						<td class="rowTitle">Seisund haiglast väljakirjutamisel</td>
					<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='BSTATE']/urn:value/@code"/>
							<xsl:text> - </xsl:text>
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='BSTATE']/urn:value/@displayName"/>
						
						</td>


					</tr>
					<tr>
						<td class="rowTitle">Kaal</td>
					<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='WEIGTH']/urn:value/urn:width/@value"/>
							<xsl:text> </xsl:text>
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='WEIGTH']/urn:value/urn:width/@unit"/>
						</td>


					</tr>	


					<tr>
						<td class="rowTitle">Peaümbermõõt</td>
					<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='HPM']/urn:value/urn:width/@value"/>
							<xsl:text> </xsl:text>
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='HPM']/urn:value/urn:width/@unit"/>
						</td>


					</tr>			
					<tr>
						<td class="rowTitle">Nabaväädi köndi seisund</td>
					</tr>
					<xsl:for-each select="urn:entry/urn:observation/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.21.1']">
					<tr>
						<td class="rowValue">
						
							<span>
							<xsl:value-of select="@code"/>
							<xsl:text> </xsl:text>
							<xsl:value-of select="@displayName"/>
							</span>
						
						</td>
						
					</tr>	
					</xsl:for-each>				
					<tr>
						<td class="rowTitle">Testiste laskumine</td>
					<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='TESTICL']/urn:value"/>
					
						</td>


					</tr>
					
					<tr>
						<td class="rowTitle" colspan="2">Vastsündinu/imiku toit</td>
					</tr>
					<tr>
						<td class="rowTitle">Kood ja nimetus</td>
						<td class="rowTitle">Selgitus</td>
					</tr>

					<xsl:for-each select="urn:entry/urn:observation/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.27.1']">
					<tr>
						<td class="rowValue">
						
							<span>
							<xsl:value-of select="@code"/>
							<xsl:text> </xsl:text>
							<xsl:value-of select="@displayName"/>
							</span>
						
						</td>
						<td class="rowValue">
						
							<span>
							<xsl:value-of select="urn:originalText"/>
							</span>
						
						</td>
						
					</tr>	
					</xsl:for-each>	
					<tr>
						<td class="rowTitle">Rinnapiima söömise viis</td>
					<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:observation/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.23.1']/@code"/>
							<xsl:text> - </xsl:text>
							<xsl:value-of select="urn:entry/urn:observation/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.23.1']/@displayName"/>
						
						</td>


					</tr>
					<tr>
						<td class="rowTitle" colspan="2">Vastsündinu naha seisund</td>
					</tr>
					<tr>
						<td class="rowTitle">Kood ja nimetus</td>
						<td class="rowTitle">Selgitus</td>
					</tr>

					<xsl:for-each select="urn:entry/urn:observation/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.26.1']">
					<tr>
						<td class="rowValue">
						
							<span>
							<xsl:value-of select="@code"/>
							<xsl:text> </xsl:text>
							<xsl:value-of select="@displayName"/>
							</span>
						
						</td>
						<td class="rowValue">
						
							<span>
							<xsl:value-of select="urn:originalText"/>
							</span>
						
						</td>
						
					</tr>	
					</xsl:for-each>	
					<tr>
						<td class="rowTitle">Vastsündinu naha-ja limaskestade värvus</td>
					<td class="rowValue">
							<xsl:value-of select="urn:entry/urn:observation/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.25.1']/@code"/>
							<xsl:text> - </xsl:text>
							<xsl:value-of select="urn:entry/urn:observation/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.25.1']/@displayName"/>
						
						</td>


					</tr>

				</table>
				
		
	</xsl:template>
	<!--	


	Template for analyses and tests
	-->
	<xsl:template name="section.tests" match="urn:section" mode="tests">
		<xsl:choose>
			<xsl:when test="urn:text/@styleCode='formatted'">
				<table>
					<tr>
						<td class="blockLabel">
							<xsl:value-of select="urn:title"/>
						</td>
					</tr>
				</table>
				<xsl:apply-templates select="urn:text" mode="row"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:call-template name="testsAsXML"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
	<!--

	Template for reading tests table as formatted text
	-->
	<xsl:template name="testsAsXML">
		<xsl:variable name="showParameter" select="urn:entry/urn:procedure/urn:entryRelationship/urn:observation/urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code[@codeSystemName='Analüüside parameetrid']/@displayName"/>
		<xsl:variable name="showReferenceValue" select="urn:entry/urn:procedure/urn:entryRelationship/urn:observation/urn:referenceRange/urn:observationRange/urn:text/text()"/>
		<xsl:variable name="showUnit" select="urn:entry/urn:procedure/urn:entryRelationship/urn:observation/urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:desc/text()"/>
		<table>
			<tr>
				<td colspan="8" class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<tr class="rowTitle">
				<th>Nimetus</th>
				<xsl:if test="$showParameter">
					<th>Parameeter</th>
				</xsl:if>
				<xsl:if test="$showReferenceValue">
					<th>Referentsväärtus</th>
				</xsl:if>
				<th>Tulemused</th>
				<xsl:if test="$showUnit">
					<th>Ühik</th>
				</xsl:if>
			</tr>
			<xsl:for-each select="urn:entry/urn:procedure[urn:code/@code='ANA']">
				<xsl:variable name="rows" select="count(urn:entryRelationship)"/>
				<xsl:for-each select="urn:entryRelationship">
					<tr class="rowValue">
						<xsl:if test="position()=1">
							<td rowspan="{$rows}" class="dataTableCell">
								<xsl:value-of select="../urn:reference/urn:externalProcedure/urn:code[@codeSystem='2.16.840.1.113883.6.1']/@code"/>
								<xsl:text> - </xsl:text>
								<xsl:value-of select="../urn:reference/urn:externalProcedure/urn:code[@codeSystem='2.16.840.1.113883.6.1']/@displayName"/>
							</td>
						</xsl:if>
						<xsl:apply-templates select="urn:observation" mode="tests">
							<xsl:with-param name="showParameter" select="$showParameter"/>
							<xsl:with-param name="showReferenceValue" select="$showReferenceValue"/>
							<xsl:with-param name="showUnit" select="$showUnit"/>
						</xsl:apply-templates>
					</tr>
				</xsl:for-each>
			</xsl:for-each>
		</table>
	</xsl:template>
	<!--

	Template for analyses details
	-->
	<xsl:template name="observation.tests" match="urn:observation" mode="tests">
		<xsl:param name="showParameter"/>
		<xsl:param name="showReferenceValue"/>
		<xsl:param name="showUnit"/>
	
		<xsl:if test="$showParameter">
			<td class="dataTableCell">
				<xsl:value-of select="urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code[@codeSystemName='Analüüside parameetrid']/@displayName"/>
			</td>
		</xsl:if>
		<xsl:if test="$showReferenceValue">
			<td class="dataTableCell">
				<xsl:value-of select="urn:referenceRange/urn:observationRange/urn:text"/>
			</td>
		</xsl:if>
		<td class="dataTableCell">
		<xsl:if test="urn:entryRelationship/urn:observation">
		<table>
		<tr>
			<td>Kuupäev</td>
			<td>Tulemus</td>
		
		</tr>
		<xsl:for-each select="urn:entryRelationship/urn:observation">
		<tr>
		<td>
			<xsl:call-template name="dateFormat">
				<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
				<xsl:with-param name="format" select="'time'"/>
			</xsl:call-template>
		</td>
		<td>
			<xsl:value-of select="urn:value"/>
		</td>
		</tr>
		</xsl:for-each>
		</table>
		</xsl:if>
		</td>	
		<xsl:if test="$showUnit">
			<td class="dataTableCell">
				<xsl:value-of select="urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:desc"/>
			</td>
		</xsl:if>
	</xsl:template>
	
	<!--

	Template for immunization
	-->
	<xsl:template name="section.immunization" match="urn:section" mode="immunization">


		<table>
		<xsl:for-each select="urn:entry/urn:procedure">
			<tr>
				<td colspan="4" class="blockLabel">
					<xsl:value-of select="../../urn:title"/> 
					<xsl:text> </xsl:text>
					<xsl:call-template name="dateFormat">
					<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
					</xsl:call-template>
					<xsl:text> - </xsl:text>
					<xsl:value-of select="urn:methodCode/@code"/>
					<xsl:text>  </xsl:text>
					<xsl:value-of select="urn:methodCode/@displayName"/>
				</td>
			</tr>
			
				
					<xsl:for-each select="urn:entryRelationship/urn:substanceAdministration">
					<xsl:for-each select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial">
						<tr>
							<td class="rowTitle">Vaktsiin</td>
							<td colspan="3" class="rowValue">
								
							<xsl:value-of select="urn:code/@code"/>
							<xsl:text> - </xsl:text>
							<xsl:value-of select="urn:code/@displayName"/>	
							</td>
			
						</tr>

						<tr>
							<td class="rowTitle">Partii</td>
							<td colspan="3" class="rowValue">
								
							<xsl:value-of select="urn:lotNumberText"/>	
							</td>
						</tr>
					</xsl:for-each>
						<tr>
							<td class="rowTitle">Annus</td>
							<td colspan="3" class="rowValue">
								<xsl:value-of select="urn:doseQuantity/@value"/>
								<xsl:text> </xsl:text>
								<xsl:value-of select="urn:doseQuantity/@unit"/>
							</td>
			
						</tr>
					</xsl:for-each>
						<tr>
							<td colspan="4" class="rowTitle">Immuniseerija</td>
						</tr>
						<tr>
							<td colspan="4">

							<xsl:apply-templates select="urn:performer/urn:assignedEntity" mode="immunizer"/>
							</td>
						</tr>
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:interpretationCode/@code='IMMEFF']">
						<tr>
							<td colspan="4" class="rowTitle">
							<xsl:text>Kõrvalnähud </xsl:text>
							<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
							</xsl:call-template>
							</td>
						</tr>
						<xsl:for-each select="urn:value">
						<tr>
							<td colspan="4">
							<xsl:value-of select="@code"/>
							<xsl:text> - </xsl:text>
							<xsl:value-of select="@displayName"/>
							</td>
						</tr>
						</xsl:for-each>
						<tr>
							<td colspan="4" class="rowTitle">Kõrvalnähtude diagnoosija</td>
						</tr>
						<tr>
							<td colspan="4">
							<xsl:apply-templates select="urn:performer/urn:assignedEntity" mode="immunizer"/>
							</td>
						</tr>
						</xsl:for-each>
						
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:interpretationCode/@code='IMMCTR']">
						
						<tr>
							<td colspan="4" class="rowTitle">Vastunäidustused</td>
						</tr>
						<xsl:for-each select="urn:value">
						<tr>
							<td colspan="4">
							<xsl:value-of select="@code"/>
							<xsl:text> - </xsl:text>
							<xsl:value-of select="@displayName"/>
							</td>
						</tr>
						</xsl:for-each>

						<tr><td colspan="4" class="rowTitle">Vastunäidustuste märkija</td>
						</tr>
						<tr>
							<td colspan="4">
							<xsl:apply-templates select="urn:performer/urn:assignedEntity" mode="immunizer"/>
							</td>
							
						</tr>
						</xsl:for-each>				


					</xsl:for-each>
				


			
		</table>
	</xsl:template>
	<!--

Template for immunizer info
	-->
	<xsl:template name="assignedEntity.immunizer" match="urn:assignedEntity" mode="immunizer">
		<table>
			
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
				<td>
					<span class="rowTitle">Eriala</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:value-of select="urn:templateId[@root='1.3.6.1.4.1.28284.6.2.1.4.1']/@extension"/>
					</span>
					<xsl:text> - </xsl:text>
					<span class="rowValue">
						<xsl:value-of select="urn:templateId[@root='1.3.6.1.4.1.28284.6.2.1.4.1']/@assigningAuthorityName"/>
					</span>
				</td>
			</tr>
	

		</table>
	</xsl:template>
	<!--



	Template for statistical data for different procedures
	-->
	<xsl:template name="section.statProcedures" match="urn:section" mode="statProcedures">
		<table>
			<tr>
				<td colspan="8" class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<xsl:choose>
				<xsl:when test="urn:text/@styleCode='formatted'">
					<xsl:apply-templates select="urn:text" mode="row"/>
				</xsl:when>
				<xsl:otherwise>
					<tr class="rowTitle">
						<th>Kuupäev</th>
						<th>Toimingu liik</th>
						<th>Toimingu kood ja nimetus</th>
						<xsl:if test="urn:entry/urn:procedure/urn:precondition/urn:criterion[urn:code/@code='PROCCOUNT']">
						<th>Hulk</th>
						</xsl:if>
						<th>Operatsiooni läbiviija</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:procedure">
						<tr class="rowValue">
							<td class="dataTableCell">
								<xsl:call-template name="dateFormat">
									<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>

							<td class="dataTableCell">
							<xsl:value-of select="urn:code/@displayName"/>

							</td>

							<td class="dataTableCell">
							<xsl:for-each select="urn:reference/urn:externalProcedure/urn:code">
							
								<xsl:value-of select="@code"/>
								<xsl:text> - </xsl:text>
								<xsl:value-of select="@displayName"/>
								<br/>
							</xsl:for-each>
							</td>
							
							<xsl:if test="urn:precondition/urn:criterion[urn:code/@code='PROCCOUNT']">

							<td class="dataTableCell">
							<xsl:value-of select="urn:precondition/urn:criterion[urn:code/@code='PROCCOUNT']/urn:value/@value"/>

							</td>
							</xsl:if>	
							<td class="dataTableCell">
							<xsl:value-of select="urn:performer/urn:assignedEntity/urn:id/@extension"/>
							<xsl:value-of select="urn:performer/urn:assignedEntity/urn:representedOrganization/urn:name"/>
							</td>
						</tr>
					</xsl:for-each>
				</xsl:otherwise>
			</xsl:choose>
		</table>
	</xsl:template>
	<!--

	Template for showing diagnoses list
	Takes a list of urn:observations as arguments
	-->
	<xsl:template name="diagnoses">
		<xsl:param name="list"/>
		<xsl:param name="showDate"/>
		<xsl:param name="showRecurrency"/>
		<xsl:param name="showMaterial"/>
		<xsl:param name="showCStadium"/>
		<xsl:param name="showPStadium"/>
		<xsl:param name="codeSystem"/>
		<xsl:param name="showDiagnoos"/>
		<xsl:param name="showPaikmed"/>
		<xsl:param name="showOriginalText"/>
		<xsl:param name="showCTNM"/>
		<xsl:param name="showPTNM"/>
		<xsl:param name="showG"/>

		<!--<code>tekst  <xsl:value-of select="$showOriginalText"/></code>-->
		<table>
			<tr class="rowTitle">
				<xsl:if test="$showDate">
					<th>Kuupäev</th>
				</xsl:if>
				<xsl:if test="$showMaterial">
					<th>Materjal / Ravim</th>
				</xsl:if>
				<xsl:if test="$showDiagnoos">
				<th>Diagnoos</th>
				</xsl:if>
				<xsl:if test="$showPaikmed">
				<th>Paikmed</th>
				</xsl:if>
				<xsl:if test="$showOriginalText='true'">
				<th>Arsti sõnaline diagnoos</th>
				</xsl:if>
				<xsl:if test="$showRecurrency">
					<th>Täpsustus</th>
				</xsl:if>
				<xsl:if test="$showCTNM">
					<th>Kliinilne TNM</th>
				</xsl:if>
				<xsl:if test="$showCStadium">
					<th>Kliinilne staadium</th>
				</xsl:if>
				<xsl:if test="$showPTNM">
					<th>Patoloogiline TNM</th>
				</xsl:if>
				<xsl:if test="$showPStadium">
					<th>Patoloogiline staadium</th>
				</xsl:if>
				<xsl:if test="$showG">
					<th>Diferentseerimisaste</th>
				</xsl:if>
			</tr>
			<xsl:for-each select="$list">
				<tr class="rowValue">
					<xsl:if test="$showDate">
						<td class="dataTableCell">
							<xsl:call-template name="dateFormat">
								<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
							</xsl:call-template>
						</td>
					</xsl:if>
					<xsl:if test="$showMaterial">
						<td class="dataTableCell">
							<xsl:if test="urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedLabeledDrug/urn:name">
								<xsl:value-of select="urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedLabeledDrug/urn:name"/>
								<br/>
							</xsl:if>
							<xsl:value-of select="urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:name"/>
						</td>
					</xsl:if>
					<xsl:if test="$showDiagnoos">
					<td class="dataTableCell">
						<span class="rowValue">
							<xsl:apply-templates select="urn:value[@codeSystem=$codeSystem]" mode="formatting"/>
						</span>
					</td>
					</xsl:if>
					<xsl:if test="$showPaikmed">
					<td class="dataTableCell">
						<span class="rowValue">
							<xsl:value-of select="urn:value[@codeSystem='paikmeOID']/@displayName"/>
						</span>
					</td>
					</xsl:if>
					<xsl:if test="$showOriginalText='true'">
					<td class="dataTableCell">
						<span class="rowValue">
							<xsl:value-of select="urn:value/urn:originalText"/>
						</span>
					</td>
					</xsl:if>
					<xsl:if test="$showRecurrency">
						<td class="dataTableCell">
							<xsl:value-of select="urn:value[@codeSystem=$codeSystem]/urn:qualifier/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.1.1']/@displayName"/>
						</td>
					</xsl:if>
					<xsl:if test="$showCTNM">
						<td class="dataTableCell">
							<xsl:value-of select="urn:value[@codeSystem='kliinilineTNM']/@code"/>
						</td>
					</xsl:if>
					<xsl:if test="$showCStadium">
						<td class="dataTableCell">
							<xsl:value-of select="urn:value/urn:qualifier/urn:value[@codeSystem='kliinilineStOID']/@displayName"/>
						</td>
					</xsl:if>
					<xsl:if test="$showPTNM">
						<td class="dataTableCell">
							<xsl:value-of select="urn:value[@codeSystem='patTNMOID']/@code"/>
						</td>
					</xsl:if>
					<xsl:if test="$showPStadium">
						<td class="dataTableCell">
							<xsl:value-of select="urn:value/urn:qualifier/urn:value[@codeSystem='patStOID']/@displayName"/>
						</td>
					</xsl:if>
					
					<xsl:if test="$showG">
						<td class="dataTableCell">
							<xsl:value-of select="urn:value[@codeSystem='difOID']/@code"/>
						</td>
					</xsl:if>
					</tr>
			</xsl:for-each>
		</table>
	</xsl:template>
	<!--
	
	Template for showing all diagnoses from section
	-->
	<xsl:template name="section.diagnosis" match="urn:section" mode="diagnoses">
		<table>
			<tr>
				<td class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<xsl:choose>
				<xsl:when test="urn:text/@styleCode='formatted'">
					<xsl:apply-templates select="urn:text" mode="row"/>
				</xsl:when>
				<xsl:otherwise>
					<tr>
						<td>
							<xsl:variable name="codeSystem" select="'1.3.6.1.4.1.28284.6.2.1.13.1'"/>
							<xsl:call-template name="diagnoses">
								<xsl:with-param name="list" select="urn:entry/urn:observation"/>
								<xsl:with-param name="showDate" select="not(count(urn:entry/urn:observation/urn:effectiveTime)=0)"/>
								<xsl:with-param name="showRecurrency" select="not(count(urn:entry/urn:observation/urn:value[@codeSystem=$codeSystem]/urn:qualifier/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.1.1'])=0)"/>
								<xsl:with-param name="showMaterial" select="not(count(urn:entry/urn:observation/urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct)=0)"/>
								<xsl:with-param name="showCStadium" select="not(count(urn:entry/urn:observation/urn:value[@codeSystem=$codeSystem]/urn:qualifier/urn:value[@codeSystem='kliinilineStOID'])=0)"/>
								<xsl:with-param name="showPStadium" select="not(count(urn:entry/urn:observation/urn:value[@codeSystem=$codeSystem]/urn:qualifier/urn:value[@codeSystem='patStOID'])=0)"/>
								<xsl:with-param name="showOriginalText" select="not(count(urn:entry/urn:observation/urn:value/urn:originalText)=0)"/>
								<xsl:with-param name="showDiagnoos" select="not(count(urn:entry/urn:observation/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.13.1'])=0)"/>
								<xsl:with-param name="showPaikmed" select="not(count(urn:entry/urn:observation/urn:value[@codeSystem='paikmeOID'])=0)"/>
								<xsl:with-param name="showCTNM" select="not(count(urn:entry/urn:observation/urn:value[@codeSystem='kliinilineTNM'])=0)"/>
								<xsl:with-param name="showPTNM" select="not(count(urn:entry/urn:observation/urn:value[@codeSystem='patTNMOID'])=0)"/>
								<xsl:with-param name="showG" select="not(count(urn:entry/urn:observation/urn:value[@codeSystem='difOID'])=0)"/>
								<xsl:with-param name="codeSystem" select="$codeSystem"/>
							</xsl:call-template>
						</td>
					</tr>
				</xsl:otherwise>
			</xsl:choose>
		</table>
	</xsl:template>

<!--
	
Template for diagnoses info
	-->
	<xsl:template name="section.epicrisisDiagnosis" match="urn:section" mode="epicrisisDiagnoses">
		<table>
			<tr>
				<td class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<xsl:choose>
				<xsl:when test="urn:text/@styleCode='formatted'">
					<xsl:apply-templates select="urn:text" mode="row"/>
				</xsl:when>
				<xsl:otherwise>
					<tr>
						<td>
							<table>
								<tr>
									<td>
										<span class="blockLabel">Põhihaigus </span>
										<xsl:text> </xsl:text>
										<span class="rowValue">
											<xsl:apply-templates select="urn:value" mode="formatting"/>
										</span>
									</td>
								</tr>
								<tr>
									<td>
										<xsl:call-template name="diagnoses">
											<xsl:with-param name="list" select="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']"/>
											<xsl:with-param name="showDate" select="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']/urn:effectiveTime)=0)"/>
											<xsl:with-param name="showRecurrency" select="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']/urn:value/urn:qualifier/urn:value)=0)"/>
											<xsl:with-param name="codeSystem" select="'1.3.6.1.4.1.28284.6.2.1.13.1'"/>
											<xsl:with-param name="showOriginalText" select="'true'"/>
											<xsl:with-param name="showDiagnoos" select="'true'"/>
										</xsl:call-template>
									</td>
								</tr>
							</table>
						</td>
					</tr>
					<tr>
						<td>
							<table>
								<tr>
									<td>
										<span class="blockLabel">Põhihaiguse tüsistused</span>
										<xsl:text> </xsl:text>
										<span class="rowValue">
											<xsl:apply-templates select="urn:value" mode="formatting"/>
										</span>
									</td>
								</tr>
								<tr>
									<td>
										<xsl:call-template name="diagnoses">
											<xsl:with-param name="list" select="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN_COMPL']"/>
											<xsl:with-param name="showDate" select="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='MAIN_COMPL']/urn:effectiveTime)=0)"/>
											<xsl:with-param name="showRecurrency" select="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='MAIN_COMPL']/urn:value/urn:qualifier/urn:value)=0)"/>
											<xsl:with-param name="codeSystem" select="'1.3.6.1.4.1.28284.6.2.1.13.1'"/>
											<xsl:with-param name="showOriginalText" select="'true'"/>
											<xsl:with-param name="showDiagnoos" select="'true'"/>
										</xsl:call-template>
									</td>
								</tr>
							</table>
						</td>
					</tr>
					<tr>
						<td>
							<table>
								<tr>
									<td>
										<span class="blockLabel">Kaasuvad haigused</span>
										<xsl:text> </xsl:text>
										<span class="rowValue">
											<xsl:apply-templates select="urn:value" mode="formatting"/>
										</span>
									</td>
								</tr>
								<tr>
									<td>
										<xsl:call-template name="diagnoses">
											<xsl:with-param name="list" select="urn:entry/urn:observation[urn:interpretationCode/@code='BY_ILLNESS']"/>
											<xsl:with-param name="showDate" select="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='BY_ILLNESS']/urn:effectiveTime)=0)"/>
											<xsl:with-param name="showRecurrency" select="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='BY_ILLNESS']/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.13.1']/urn:qualifier/urn:value)=0)"/>
											<xsl:with-param name="codeSystem" select="'1.3.6.1.4.1.28284.6.2.1.13.1'"/>
											<xsl:with-param name="showOriginalText" select="'true'"/>
											<xsl:with-param name="showDiagnoos" select="'true'"/>
										</xsl:call-template>
									</td>
								</tr>
							</table>
						</td>
					</tr>
					<tr>
						<td>
							<table>
								<tr>
									<td>
										<span class="blockLabel">Välispõhjused</span>
										<xsl:text> </xsl:text>
										<span class="rowValue">
											<xsl:apply-templates select="urn:value" mode="formatting"/>
										</span>
									</td>
								</tr>
								<tr>
									<td>
										<xsl:call-template name="diagnoses">
											<xsl:with-param name="list" select="urn:entry/urn:observation[urn:interpretationCode/@code='OUTER']"/>
											<xsl:with-param name="showDate" select="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='OUTER']/urn:effectiveTime)=0)"/>
											<xsl:with-param name="showRecurrency" select="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='OUTER']/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.13.1']/urn:qualifier/urn:value)=0)"/>
											<xsl:with-param name="codeSystem" select="'1.3.6.1.4.1.28284.6.2.1.13.1'"/>
											<xsl:with-param name="showOriginalText" select="'false'"/>
											<xsl:with-param name="showDiagnoos" select="'true'"/>
										</xsl:call-template>
									</td>
								</tr>
							</table>
						</td>
					</tr>
					<tr>
						<td>
							<table>
								<tr>
									<td>
										<span class="blockLabel">Pahaloomulise kasvaja levik</span>
										<xsl:text> </xsl:text>
										<span class="rowValue">
											<xsl:apply-templates select="urn:value" mode="formatting"/>
										</span>
									</td>
								</tr>
								<tr>
									<td>
										<xsl:call-template name="diagnoses">
											<xsl:with-param name="list" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']"/>
											<xsl:with-param name="showDate" select="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:effectiveTime)=0)"/>
											<xsl:with-param name="showRecurrency" select="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.13.1']/urn:qualifier/urn:value)=0)"/>
											<xsl:with-param name="showCStadium" select="'true'"/>
											<xsl:with-param name="showPStadium" select="'true'"/>
											<xsl:with-param name="showOriginalText" select="'false'"/>
											<xsl:with-param name="codeSystem" select="'1.3.6.1.4.1.28284.6.2.1.16.1'"/>
											<xsl:with-param name="showPaikmed" select="'true'"/>
											<xsl:with-param name="showCTNM" select="'true'"/>
											<xsl:with-param name="showPTNM" select="'true'"/>
											<xsl:with-param name="showG" select="'true'"/>
										</xsl:call-template>
									</td>
								</tr>
							</table>
						</td>
					</tr>
				</xsl:otherwise>
			</xsl:choose>
		</table>
	</xsl:template>
	




<!--






	Template for attender info
	-->
	<xsl:template name="assignedEntity.attender" match="urn:assignedEntity" mode="attender">
		<table>
			<tr>
				<td class="blockLabel" colspan="2">
					<xsl:value-of select="../../../../urn:title"/>
				</td>
			</tr>
			<tr>
			<xsl:choose>
			<xsl:when test="urn:assignedPerson/urn:name">
				<td>
					<span class="rowTitle">Nimi</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:apply-templates select="urn:assignedPerson/urn:name"/>
					</span>
				</td>
				</xsl:when>
				</xsl:choose>
				<td>
					<span class="rowTitle">Registreerimiskood</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:value-of select="urn:id[@root='1.3.6.1.4.1.28284.6.2.4.9']/@extension"/>
					</span>
				</td>
			</tr>
			<tr>
			 <td>
			

			<xsl:apply-templates select="urn:representedOrganization" mode="attender"/>
			</td>
			</tr>
		</table>
	</xsl:template>
	<!--

	Template for attender company info
	-->
	<xsl:template name="representedOrganization.attender" match="urn:representedOrganization" mode="attender">
		<table>
		<tr>
			<td colspan="2">
				<span class="blockLabel">
					<xsl:value-of select="urn:standardIndustryClassCode/@displayName"/>
				</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:name"/>
				</span>
			</td>
		</tr>
			<xsl:choose>
			<xsl:when test="urn:id[@root='1.3.6.1.4.1.28284.4']">
		<tr>
			<td class="rowTitle">Praksise registrikood</td>
			<td class="rowValue"><xsl:value-of select="urn:id/@extension"/></td>
		</tr>
			</xsl:when>
			</xsl:choose>
			
			<xsl:choose>
			<xsl:when test="urn:addr">

		<tr> 
			<td>
				<table>
					
					<tr>
						<td class="blockLabel">Tegevuskoha aadressid</td>
					</tr>
					
					<xsl:for-each select="urn:addr">
					
						<tr>
							<td class="dataTableCell">
							<xsl:apply-templates select="../urn:addr[@use='PHYS']"/>
							</td>
						
						</tr>
					 </xsl:for-each>
				</table>
				
			</td>	
		</tr>
			</xsl:when>
			</xsl:choose>
				
		</table>
	</xsl:template>
	<!--


Template for refattender info
	-->
	<xsl:template name="assignedEntity.refattender" match="urn:assignedEntity" mode="refattender">
		<table>
			<tr>
				<td class="blockLabel" colspan="2">
					<xsl:value-of select="../../../../urn:title"/>
				</td>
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
						<tr>
							<td colspan="2" class="blockLabel">Eriala</td>
						</tr>
						<tr class="rowTitle">
							<th>Kood</th>
							<th>Eriala</th>
						</tr>
						<xsl:for-each select="urn:templateId">
							<tr class="rowValue">
								<td class="dataTableCell">
									<xsl:value-of select="@extension"/>
								</td>
								<td class="dataTableCell">
									<xsl:value-of select="@assigningAuthorityName"/>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</td>
			</tr>
			<tr><td>
			<xsl:apply-templates select="urn:representedOrganization" mode="refattender"/>
			</td></tr>
			<tr><td>
			<xsl:apply-templates select="../../urn:reference/urn:externalDocument" mode="refferalDocNumber"/>
			</td></tr>

		</table>
	</xsl:template>
	<!--

	Template for refattender company info
	-->
	<xsl:template name="representedOrganization.refattender" match="urn:representedOrganization" mode="refattender">
	<table>		
	<tr>
			<td colspan="2">
				<span class="blockLabel">
					<xsl:value-of select="urn:standardIndustryClassCode/@displayName"/>
				</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:name"/>
				</span>
			</td>
		</tr>
		<tr>
			<td colspan="2">
				<span class="rowTitle">Registreerimiskood</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:id[@root='1.3.6.1.4.1.28284.4']/@extension"/>
				</span>
			</td>
		</tr>
	</table>
	</xsl:template>
	

<!--

	Template for refferalDocNumber info
	-->
	<xsl:template name="externalDocument.refferalDocNumber" match="urn:externalDocument" mode="refferalDocNumber">
	<table>
		<tr>
			<td colspan="2">
				<span class="rowTitle">Saatekirja number</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:id[@root='1.3.6.1.4.1.28284.6.2.4.2']/@extension"/>
				</span>
			</td>
		</tr>
	</table>
	</xsl:template>
	

<!--

	Template for telecommunication
	-->
	<xsl:template name="section.telecommunication" match="urn:section" mode="telecommunication">
		
		<table>
			
			<xsl:for-each select="urn:entry">		
						
			<xsl:apply-templates select="urn:act/urn:performer/urn:assignedEntity" mode="refattender"/>
							
			</xsl:for-each>	

		</table>
		</xsl:template>



<!--


	Template for encounter info
	accepts parameter with name 'encounterType' with valid values 'stat', 'amb', 'nurse', 'day', 'birth', 'statStat', 'statAmb', statDay'
	-->
	<xsl:template name="encounter.encounter" match="urn:encounter" mode="encounter">
		<xsl:param name="encounterType"/>
		<table>
			<tr>
				<td colspan="3" class="blockLabel">
					<xsl:value-of select="../../urn:title"/>
				</td>
			</tr>
			
			<tr>
				<td colspan="3">
					<!-- encounter type -->
					<xsl:choose>
						<xsl:when test="$encounterType='statStat' or $encounterType='statAmb' or $encounterType='statDay'">
							<span class="rowTitle">Haigusjuhtumi liik</span>
							<xsl:text>  </xsl:text>
							<span class="rowValue">
							<xsl:value-of select="urn:precondition/urn:criterion[urn:code/@code='SCASE']/urn:value/@displayName"/>
							</span>
						</xsl:when>
					</xsl:choose>
				</td>
			</tr>
			<tr>
				<td colspan="3">
					<span class="rowTitle">Saabumise viis</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:value-of select="urn:precondition/urn:criterion/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.10.1']/@code"/>
					</span>
					<xsl:text> - </xsl:text>
					<span class="rowValue">
						<xsl:value-of select="urn:precondition/urn:criterion/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.10.1']/@displayName"/>
					</span>
				</td>
			</tr>
		<xsl:for-each select="urn:priorityCode">
			<tr>
				<td colspan="3">
					<span class="rowTitle">Pöördumise erakorralisus</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:value-of select="@displayName"/>
					</span>
				</td>
			</tr>
		</xsl:for-each>
			<tr>
				<td>
					<span class="rowTitle">Algus</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:effectiveTime/urn:low/@value"/>
							<xsl:with-param name="format" select="'time'"/>
						</xsl:call-template>
					</span>
				</td>
				<td>
					<span class="rowTitle">Lõpp</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:effectiveTime/urn:high/@value"/>
							<xsl:with-param name="format" select="'time'"/>
						</xsl:call-template>
					</span>
				</td>
			</tr>
			<tr>
				<td colspan="3">
					<!-- template for visits to subdepartments whithin this visit -->
					<xsl:choose>
						<xsl:when test="$encounterType='amb' or $encounterType='day' or $encounterType='statAmb'">
							<xsl:call-template name="relatedEncountersNarrow">
								<xsl:with-param name="encounterType" select="$encounterType"/>
							</xsl:call-template>
						</xsl:when>
						<xsl:when test="$encounterType='stat'">
							<xsl:call-template name="relatedEncountersWide"/>
						</xsl:when>
					</xsl:choose>
				</td>
			</tr>
			<xsl:if test="urn:precondition/urn:criterion[urn:code/@code='DAYS']/urn:value/@value">
				<tr>
					<td colspan="3">
						<span class="rowTitle">Voodipäevi kokku</span>
						<xsl:text> </xsl:text>
						<span class="rowValue">
							<xsl:value-of select="urn:precondition/urn:criterion[urn:code/@code='DAYS']/urn:value/@value"/>
						</span>
					</td>
				</tr>
			</xsl:if>
			<xsl:if test="urn:precondition/urn:criterion[urn:code/@code='DDAYS']/urn:value/@value">
				<tr>
					<td colspan="3">
						<span class="rowTitle">Päevaravi päevade arv</span>
						<xsl:text> </xsl:text>
						<span class="rowValue">
							<xsl:value-of select="urn:precondition/urn:criterion[urn:code/@code='DDAYS']/urn:value/@value"/>
						</span>
					</td>
				</tr>
			</xsl:if>



				<tr>
				<td colspan="3">
					<!-- template for child address -->
					<xsl:choose>
						<xsl:when test="$encounterType='birth'">
							<span class="rowTitle">Aadress, kuhu vastsündinu viiakse (kui läheb koju)</span>
							<xsl:text>  </xsl:text>
							<span class="rowValue">
							<xsl:apply-templates select="urn:entryRelationship/urn:encounter[urn:code/@code='HOME']/urn:performer/urn:assignedEntity/urn:addr"/>
							</span>
						</xsl:when>
					</xsl:choose>
				</td>
			</tr>
			<!-- Directed to info -->
			<xsl:apply-templates select="urn:entryRelationship/urn:encounter[urn:statusCode/@code='completed']/urn:performer/urn:assignedEntity/urn:representedOrganization" mode="directedTo"/>
			<!-- Death info -->
			<xsl:apply-templates select="urn:entryRelationship/urn:act[urn:code/@code='DEATH']" mode="death"/>
			<!-- Leave info-->
			<xsl:apply-templates select="urn:entryRelationship/urn:act[urn:code/@code='LEAVE']" mode="leave"/>
		</table>
	</xsl:template>
	<!--

	Template for related encounters in subdivisions
	Wide table format
	-->
	<xsl:template name="relatedEncountersWide">
		<table>
			<tr>
				<td colspan="5" class="blockLabel">Osakondades viibimine </td>
			</tr>
			<tr class="rowTitle">
				<th>Kliinik</th>
				<th>Osakond</th>
				<th>Voodiprofiil</th>
				<th>Saabus</th>
				<th>Lahkus</th>
				<xsl:if test="urn:entryRelationship/urn:encounter/urn:precondition/urn:criterion/urn:value/@value">
					<th>Voodipäevi</th>
				</xsl:if>
			</tr>
			<xsl:for-each select="urn:entryRelationship/urn:encounter">
				<tr class="rowValue">
					<xsl:apply-templates select="urn:performer/urn:assignedEntity/urn:representedOrganization/urn:asOrganizationPartOf" mode="relatedEncounter"/>
					<td class="dataTableCell">
					<xsl:value-of select=".//urn:templateId[@root='1.3.6.1.4.1.28284.6.2.1.15.1']/@assigningAuthorityName"/>
					</td>

					<td class="dataTableCell">
						<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:effectiveTime/urn:low/@value"/>
						</xsl:call-template>
					</td>
					<td class="dataTableCell">
						<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:effectiveTime/urn:high/@value"/>
						</xsl:call-template>
					</td>
					<xsl:if test="urn:precondition/urn:criterion/urn:value/@value">
						<td class="dataTableCell">
							<xsl:value-of select="urn:precondition/urn:criterion/urn:value/@value"/>
						</td>
					</xsl:if>
				</tr>
			</xsl:for-each>
		</table>
	</xsl:template>
	<!--

	Template for related encounters in subdivisions
	Narrow table format
	-->
	<xsl:template name="relatedEncountersNarrow">
		<xsl:param name="encounterType"/>
		<table>
			<tr>
				<td colspan="2" class="blockLabel">Külastused</td>
			</tr>
			<tr class="rowTitle">
				<xsl:if test="$encounterType='amb' or $encounterType='day'">
				<th>Visiidi kuupäev</th>
				</xsl:if>
				<xsl:if test="$encounterType='amb' or $encounterType='statAmb'">
					<th>Pöördumise erakorralisus</th>
					<th>Tüüp</th>
					<th>Liik</th>
				</xsl:if>
				<xsl:if test="$encounterType='statAmb'">
				<th>Visiitide arv</th>
				</xsl:if>
			</tr>
			<xsl:for-each select="urn:entryRelationship/urn:encounter">
				<tr class="rowValue">
					<xsl:if test="$encounterType='amb' or $encounterType='day'">
					<td class="dataTableCell">
						<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
						</xsl:call-template>
					</td>
					</xsl:if>
					<xsl:if test="$encounterType='amb' or $encounterType='statAmb'">
						<td class="dataTableCell">
						<!-- pöördumise erakorralisus-->
							<xsl:value-of select="urn:priorityCode[@codeSystem='2.16.840.1.113883.5.7']/@code"/>
							<xsl:text> - </xsl:text>
							<xsl:value-of select="urn:priorityCode[@codeSystem='2.16.840.1.113883.5.7']/@displayName"/>
						</td>
						<td class="dataTableCell">
						<!-- visiidi tüüp-->
							<xsl:value-of select="urn:precondition/urn:criterion/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.32.1']/@code"/>
							<xsl:text> - </xsl:text>
							<xsl:value-of select="urn:precondition/urn:criterion/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.32.1']/@displayName"/>
						</td>
						<td class="dataTableCell">
						<!-- visiidi liik-->
							<xsl:value-of select="urn:precondition/urn:criterion/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.30.1']/@code"/>
							<xsl:text> - </xsl:text>
							<xsl:value-of select="urn:precondition/urn:criterion/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.30.1']/@displayName"/>
						</td>
					</xsl:if>
					<xsl:if test="$encounterType='statAmb'">
						<td class="dataTableCell">
						<!-- visiitide arv-->
							<xsl:value-of select="urn:precondition/urn:criterion[urn:code/@code='VISITS']/urn:value/@value"/>
						</td>
					</xsl:if>
				</tr>
			</xsl:for-each>
		</table>
	</xsl:template>
	<!--

	Template for department and subdepartment info
	-->
	<xsl:template name="asOrganizationPartOf.relatedEncounter" match="urn:asOrganizationPartOf" mode="relatedEncounter">
		<td class="dataTableCell">
			<xsl:value-of select="urn:wholeOrganization/urn:name"/>
		</td>
		<td class="dataTableCell">
			<xsl:value-of select="urn:wholeOrganization/urn:asOrganizationPartOf/urn:wholeOrganization/urn:name"/>
		</td>
	</xsl:template>
	<!--

	Template for directedTo company info
	-->
	<xsl:template name="representedOrganization.directedTo" match="urn:representedOrganization" mode="directedTo">
		
		<tr>
			<td colspan="3">
				<span class="blockLabel">Suunati</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:name"/>
				</span>
			</td>
		</tr>
		<xsl:if test="urn:id">
		<tr>
			<td colspan="3">
				<span class="rowTitle">Registreerimiskood</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:id[@root='1.3.6.1.4.1.28284.4']/@extension"/>
				</span>
			</td>
		</tr>
		</xsl:if>
		<xsl:if test="../../../urn:effectiveTime">
		<tr>
			<td>
				<span class="rowTitle">Suunamise kuupäev</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:call-template name="dateFormat">
						<xsl:with-param name="date" select="../../../urn:effectiveTime/@value"/>
						<xsl:with-param name="format" select="'time'"/>
					</xsl:call-template>
				</span>
			</td>
		</tr>
		</xsl:if>
	</xsl:template>
	<!--

	Template for death info
	-->
	<xsl:template name="act.death" match="urn:act" mode="death">
		<tr>
			<td class="blockLabel" colspan="2">Surm</td>
		</tr>
		<xsl:if test="urn:reference/urn:externalDocument/urn:id">
		<tr>
	
			<td colspan="2">
				<span class="rowTitle">Teatise number</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:value-of select="urn:reference/urn:externalDocument/urn:id[@root='1.3.6.1.4.1.28284.6.2.4.5']/@extension"/>
				</span>
			</td>
		
		</tr>
		</xsl:if>
		<tr>
			<td>
				<span class="rowTitle">Surma aeg</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:call-template name="dateFormat">
						<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
						<xsl:with-param name="format" select="'time'"/>
					</xsl:call-template>
				</span>
			</td>
		<xsl:if test="urn:precondition/urn:criterion">			
			<td colspan="2">
				<span class="rowTitle">Vormistamise kuupäev</span>
				<xsl:text> </xsl:text>
				<span class="rowValue">
					<xsl:call-template name="dateFormat">
						<xsl:with-param name="date" select="urn:precondition/urn:criterion/urn:value/@value"/>
					</xsl:call-template>
				</span>
			</td>
			</xsl:if>
		</tr>
	</xsl:template>
	<!--



	Template for leave info
	-->
	<xsl:template name="act.leave" match="urn:act" mode="leave">
		<tr>
			<td class="blockLabel">Haiglast lahkumise viis</td>
			<td colspan="3">
				<span class="rowValue">	
				<xsl:value-of select="urn:precondition/urn:criterion/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.33.1']/@code"/>
				<xsl:text> - </xsl:text>
				<xsl:value-of select="urn:precondition/urn:criterion/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.33.1']/@displayName"/>
				</span>
			</td>
		</tr>
		
	</xsl:template>
	<!--










	

	Template for patient condition
	-->
	<xsl:template name="section.state" match="urn:section" mode="state">
		<table>
			<tr>
				<td>
					<span class="blockLabel">
						<xsl:value-of select="urn:title"/>
					</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:value-of select="urn:entry/urn:observation/urn:value/@code"/>
					</span>
					<xsl:text> - </xsl:text>				
					<span class="rowValue">
						<xsl:value-of select="urn:entry/urn:observation/urn:value/@displayName"/>
					</span>

				</td>
			</tr>
			<xsl:choose>
				<xsl:when test="urn:text/@styleCode='formatted'">
					<xsl:apply-templates select="urn:text" mode="row"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:if test="urn:text">
						<tr>
							<td class="blockLabel">
								<xsl:value-of select="urn:text/urn:paragraph/urn:caption"/>
							</td>
						</tr>
						<tr>
							<td class="rowValue">
								<xsl:value-of select="urn:text/urn:paragraph/urn:content"/>
							</td>
						</tr>
					</xsl:if>
				</xsl:otherwise>
			</xsl:choose>
		</table>
	</xsl:template>
	<!--

	Template for common info
	-->
	<xsl:template name="section.info" match="urn:section" mode="info">
		<table>
			<tr>
				<td  class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<tr>
				<td class="rowValue">
				<xsl:value-of select="urn:text/urn:paragraph/urn:content"/>
				</td>
			</tr>
		</table>
	</xsl:template>
	<!--

	

	Template for work reccomendations
	-->
	<xsl:template name="section.work" match="urn:section" mode="work">
		<table>
			<tr>
				<td colspan="5" class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<xsl:choose>
				<xsl:when test="urn:text/@styleCode='formatted'">
					<xsl:apply-templates select="urn:text" mode="row"/>
				</xsl:when>
				<xsl:otherwise>
					<tr class="rowTitle">
						<th>Liik</th>
						<th>Põhjus</th>
						<th>Vajadus</th>
						<th>Alates</th>
						<th>Kuni</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:observation">
						<tr class="rowValue">
							<td class="dataTableCell">
								<xsl:value-of select="urn:interpretationCode/@displayName"/>
							</td>
							<td class="dataTableCell">
								<xsl:value-of select="urn:value[@codeSystemName='Töökorralduse muutmise põhjus' or @codeSystem='1.3.6.1.4.1.28284.6.2.2.28.1']/@displayName"/>
							</td>
							<td class="dataTableCell">
								<xsl:value-of select="urn:value[@codeSystemName='Töökorralduse muutmise vajadus' or @codeSystem='1.3.6.1.4.1.28284.6.2.2.29.1']/@displayName"/>
							</td>
							<td class="dataTableCell">
								<xsl:call-template name="dateFormat">
									<xsl:with-param name="date" select="urn:effectiveTime/urn:low/@value"/>
								</xsl:call-template>
							</td>
							<td class="dataTableCell">
								<xsl:call-template name="dateFormat">
									<xsl:with-param name="date" select="urn:effectiveTime/urn:high/@value"/>
								</xsl:call-template>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:if test="urn:text">
						<xsl:apply-templates select="urn:text" mode="text"/>
					</xsl:if>
				</xsl:otherwise>
			</xsl:choose>
		</table>
	</xsl:template>
	<!--

	Template for documents
	-->
	<xsl:template name="section.documents" match="urn:section" mode="documents">
		<table>
			<tr>
				<td class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<xsl:choose>
				<xsl:when test="urn:text/@styleCode='formatted'">
					<xsl:apply-templates select="urn:text" mode="row"/>
				</xsl:when>
				<xsl:otherwise>
					<tr>
						<td>
							<xsl:call-template name="ciw"/>
						</td>
					</tr>
					<tr>
						<td>
							<xsl:call-template name="info"/>
						</td>
					</tr>
					<tr>
						<td>
							<xsl:call-template name="condition"/>
						</td>
					</tr>
				</xsl:otherwise>
			</xsl:choose>
		</table>
	</xsl:template>
	<!--

	template for CIW-s
	-->
	<xsl:template name="ciw">
		<table>
			<tr>
				<td colspan="4" class="blockLabel">Töövõimetuslehed</td>
			</tr>
			<tr class="rowTitle">
				<th>TVL Liik</th>
				<th>Number</th>
				<th>Algus</th>
				<th>lõpp</th>
			</tr>
			<xsl:for-each select="urn:entry/urn:act[urn:code/@code='CIW']">
				<xsl:variable name="rowNum" select="count(urn:precondition/urn:criterion/urn:code[@code='CIWPER'])"/>
				<xsl:for-each select="urn:precondition/urn:criterion[urn:code/@code='CIWPER']">
					<xsl:choose>
						<xsl:when test="position()=1">
							<tr class="rowValue">
								<td class="dataTableCell" rowspan="{$rowNum}">
									<xsl:value-of select="../../urn:precondition/urn:criterion[urn:code/@code='CIWTYPE']/urn:value/@displayName"/>
								</td>
								<td class="dataTableCell">
									<xsl:attribute name="rowspan"><xsl:value-of select="$rowNum"/></xsl:attribute>
									<xsl:value-of select="../../urn:reference/urn:externalDocument/urn:id[@root='1.3.6.1.4.1.28284.6.2.4.8']/@extension"/>
								</td>
								<xsl:apply-templates select="urn:value" mode="ciw"/>
							</tr>
						</xsl:when>
						<xsl:otherwise>
							<tr class="rowValue">
								<xsl:apply-templates select="urn:value" mode="ciw"/>
							</tr>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:for-each>
			</xsl:for-each>
		</table>
	</xsl:template>
	<!--

	Template for displaying ciw start and end dates
	-->
	<xsl:template name="value.ciw" match="urn:value" mode="ciw">
		<td class="dataTableCell">
			<xsl:call-template name="dateFormat">
				<xsl:with-param name="date" select="urn:low/@value"/>
			</xsl:call-template>
		</td>
		<td class="dataTableCell">
			<xsl:call-template name="dateFormat">
				<xsl:with-param name="date" select="urn:high/@value"/>
			</xsl:call-template>
		</td>
	</xsl:template>
	<!--

	Template for information documents
	-->
	<xsl:template name="info">
		<table>
			<tr>
				<td colspan="3" class="blockLabel">Teatised</td>
			</tr>
			<tr class="rowTitle">
				<th>Kuupäev</th>
				<th>Nimetus</th>
				<th>Väljastatud</th>
			</tr>
			<xsl:for-each select="urn:entry/urn:act[urn:code/@code='INFO']">
				<tr class="rowValue">
					<td class="dataTableCell">
						<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:effectiveTime/@value"/>
						</xsl:call-template>
					</td>
					<td class="dataTableCell">
						<xsl:value-of select="urn:precondition/urn:criterion/urn:text"/>
					</td>
					<td class="dataTableCell">
						<xsl:value-of select="urn:participant/urn:participantRole/urn:playingEntity/urn:name"/>
					</td>
				</tr>
			</xsl:for-each>
		</table>
	</xsl:template>





	<!-- 

	Template for patient condition documents
	-->



	<xsl:template name="condition">
		<table>
			<tr>
				<td class="blockLabel">Terviseseisundi kirjeldus</td>
			</tr>
			<tr>
				<td class="rowValue">
				<xsl:value-of select="urn:entry/urn:act[urn:code/@code='HEALTH']/urn:text"/>
			</td>
			</tr>
			
		</table>
	</xsl:template>






	<!--

	Template for ambulatory directed from info
	-->
	<xsl:template name="section.ambRef" match="urn:section" mode="ambRef">
		<table>
			<tr>
				<td class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<xsl:choose>
				<xsl:when test="urn:text/@styleCode='formatted'">
					<xsl:apply-templates select="urn:text" mode="row"/>
				</xsl:when>
				<xsl:otherwise>
					<tr>
						<td>
							<span class="rowTitle">Aeg</span>
							<xsl:text> </xsl:text>
							<span class="rowValue">
								<xsl:call-template name="dateFormat">
									<xsl:with-param name="date" select="urn:entry/urn:encounter/urn:effectiveTime/@value"/>
									<xsl:with-param name="format" select="'time'"/>
								</xsl:call-template>
							</span>
						</td>
					</tr>
					<tr>
						<td class="blockLabel">
							<xsl:value-of select="urn:text/urn:paragraph/urn:caption"/>
						</td>
					</tr>
					<tr>
						<td class="rowValue">
							<xsl:value-of select="urn:text/urn:paragraph/urn:content"/>
						</td>
					</tr>
				</xsl:otherwise>
			</xsl:choose>
		</table>
	</xsl:template>
	<!--

	Template for XML formatted text rows
	-->
	<xsl:template match="urn:text" mode="row">
		<tr>
			<td>
				<xsl:apply-templates select="." mode="text"/>
			</td>
		</tr>
	</xsl:template>
	<!--

	Template for death common info
	-->
	<xsl:template name="section.deathGeneral" match="urn:section" mode="deathGeneral">
		<table>
			<tr>
				<td colspan="2" class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<xsl:choose>
				<xsl:when test="urn:text/@styleCode='formatted'">
					<xsl:apply-templates select="urn:text" mode="row"/>
				</xsl:when>
				<xsl:otherwise>
					<tr>
						<td>
							<span class="rowTitle">Surmaaeg</span>
							<xsl:text> </xsl:text>
							<span class="rowValue">
								<xsl:call-template name="dateFormat">
									<xsl:with-param name="date" select="urn:entry/urn:act/urn:effectiveTime/@value"/>
									<xsl:with-param name="format" select="'time'"/>
								</xsl:call-template>
							</span>
						</td>
						<td>
							<span class="rowTitle">
								<xsl:value-of select="urn:entry/urn:act/urn:entryRelationship/urn:observation/urn:interpretationCode/@displayName"/>
							</span>
							<xsl:text> </xsl:text>
							<span class="rowValue">
								<xsl:value-of select="urn:entry/urn:act/urn:entryRelationship/urn:observation/urn:value/@displayName"/>
							</span>
						</td>
					</tr>
					<tr>
						<td>
							<span class="rowTitle">
								<xsl:value-of select="urn:entry/urn:act/urn:participant[@typeCode='ORG']/urn:participantRole/urn:code/@displayName"/>
								<xsl:text> (</xsl:text>
								<xsl:value-of select="urn:entry/urn:act/urn:participant[@typeCode='ORG']/urn:participantRole/urn:playingEntity/urn:code/@displayName"/>
								<xsl:text>) </xsl:text>
							</span>
							<span class="rowValue">
								<xsl:value-of select="urn:entry/urn:act/urn:participant[@typeCode='ORG']/urn:participantRole/urn:playingEntity/urn:name/text()"/>
							</span>
						</td>
						<td>
							<span class="rowTitle">Registrinumber / isikukood</span>
							<xsl:text> </xsl:text>
							<span class="rowValue">
								<xsl:value-of select="urn:entry/urn:act/urn:participant[@typeCode='ORG']/urn:participantRole/urn:id/@extension"/>
							</span>
						</td>
					</tr>
					<tr>
						<td colspan="2">
							<span class="rowTitle">Surma geograafiline koht</span>
							<xsl:text> </xsl:text>
							<span class="rowValue">
								<xsl:apply-templates select="urn:entry/urn:act/urn:participant[@typeCode='LOC']/urn:participantRole/urn:addr"/>
							</span>
						</td>
					</tr>
				</xsl:otherwise>
			</xsl:choose>
		</table>
	</xsl:template>
	<!--

	Template for death causes common info
	-->
	<xsl:template name="section.deathCausesGeneral" match="urn:section" mode="deathCausesGeneral">
		<table>
			<tr>
				<td class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<xsl:choose>
				<xsl:when test="urn:text/@styleCode='formatted'">
					<xsl:apply-templates select="urn:text" mode="row"/>
				</xsl:when>
				<xsl:otherwise>
					<tr>
						<td>
							<span class="rowTitle">
								<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='DCASSG']/urn:interpretationCode/@displayName"/>
							</span>
							<span class="rowValue">
								<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='DCASSG']/urn:value/@displayName"/>
							</span>
						</td>
					</tr>
					<xsl:if test="urn:entry/urn:observation/urn:reference">
						<tr>
							<td>
								<span class="rowTitle">
									<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='DCASSG']/urn:reference/urn:externalDocument/urn:code/@displayName"/>
								</span>
								<span class="rowValue">
									<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='DCASSG']/urn:reference/urn:externalDocument/urn:id/@extension"/>
								</span>
							</td>
						</tr>
					</xsl:if>
					<tr>
						<td>
							<span class="rowTitle">
								<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='DCAUSED']/urn:interpretationCode/@displayName"/>
							</span>
							<span class="rowValue">
								<xsl:value-of select="urn:entry/urn:observation[urn:interpretationCode/@code='DCAUSED']/urn:value/@displayName"/>
							</span>
						</td>
					</tr>
				</xsl:otherwise>
			</xsl:choose>
		</table>
	</xsl:template>
	<!--

	Teplate for death causes
	-->
	<xsl:template name="section.deathCauses" match="urn:section" mode="deathCauses">
		<table>
			<tr>
				<td class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<xsl:choose>
				<xsl:when test="urn:text/@styleCode='formatted'">
					<xsl:apply-templates select="urn:text" mode="row"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:for-each select="urn:entry/urn:observation">
						<tr>
							<td>
								<table>
									<tr>
										<td>
											<span class="blockLabel">
												<xsl:value-of select="urn:interpretationCode/@displayName"/>
											</span>
										</td>
									</tr>
									<tr>
										<td>
											<xsl:call-template name="diagnoses">
												<xsl:with-param name="list" select="."/>
												<xsl:with-param name="showRecurrency" select="'yes'"/>
												<xsl:with-param name="codeSystemName" select="'ICD-10'"/>
											</xsl:call-template>
										</td>
									</tr>
								</table>
							</td>
						</tr>
					</xsl:for-each>
				</xsl:otherwise>
			</xsl:choose>
		</table>
	</xsl:template>
	<!--

	Template for organ donoring
	-->
	<xsl:template name="section.donor" match="urn:section" mode="donor">
		<table>
			<tr>
				<td class="blockLabel" colspan="5">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<xsl:choose>
				<xsl:when test="urn:text/@styleCode='formatted'">
					<xsl:apply-templates select="urn:text" mode="row"/>
				</xsl:when>
				<xsl:otherwise>
					<tr class="rowTitle">
						<th>Jah/ei</th>
						<th>Elund</th>
						<th>Elundi eemaldamise aeg </th>
						<th>Protokolli nr </th>
						<th>Protokolli kuupäev </th>
					</tr>
					<xsl:for-each select="urn:entry/urn:observation">
						<tr class="rowValue">
							<td class="dataTableCell">
								<xsl:value-of select="urn:value/@displayName"/>
							</td>
							<td class="dataTableCell">
								<xsl:value-of select="urn:entryRelationship/urn:procedure/urn:targetSiteCode/@displayName"/>
								<xsl:text> - </xsl:text>
								<xsl:value-of select="urn:entryRelationship/urn:procedure/urn:targetSiteCode/@code"/>
							</td>
							<td class="dataTableCell">
								<xsl:call-template name="dateFormat">
									<xsl:with-param name="date" select="urn:entryRelationship/urn:procedure/urn:effectiveTime/@value"/>
									<xsl:with-param name="format" select="'time'"/>
								</xsl:call-template>
							</td>
							<td class="dataTableCell">
								<xsl:value-of select="urn:entryRelationship/urn:procedure/urn:reference/urn:externalDocument/urn:id[@root='ElundiProtokoll']/@extension"/>
							</td>
							<td class="dataTableCell">
								<xsl:call-template name="dateFormat">
									<xsl:with-param name="date" select="urn:entryRelationship/urn:procedure/urn:precondition/urn:criterion/urn:value/@value"/>
								</xsl:call-template>
							</td>
						</tr>
					</xsl:for-each>
				</xsl:otherwise>
			</xsl:choose>
		</table>
	</xsl:template>
	<!--

	Template for other important info
	-->
	<xsl:template name="section.otherInfo" match="urn:section" mode="otherInfo">
		<table>
			<tr>
				<td class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<xsl:choose>
				<xsl:when test="urn:text/@styleCode='formatted'">
					<xsl:apply-templates select="urn:text" mode="row"/>
				</xsl:when>
				<xsl:otherwise>
					<tr>
						<td>
							<xsl:apply-templates select="urn:text" mode="text"/>
						</td>
					</tr>
					<tr>
						<td>
							<table>
								<tr class="rowTitle">
									<th>
										<strong>Aparaat</strong>
									</th>
									<th>Paigaldamise aeg </th>
								</tr>
								<xsl:for-each select="urn:entry/urn:observation">
									<tr class="rowValue">
										<td class="dataTableCell">
											<xsl:value-of select="urn:value/@displayName"/>
										</td>
										<td class="dataTableCell">
											<xsl:call-template name="dateFormat">
												<xsl:with-param name="date" select="urn:entryRelationship/urn:procedure/urn:effectiveTime/@value"/>
											</xsl:call-template>
										</td>
									</tr>
								</xsl:for-each>
							</table>
						</td>
					</tr>
				</xsl:otherwise>
			</xsl:choose>
		</table>
	</xsl:template>
	<!--

	Template for outer reasons
	-->
	<xsl:template name="section.outerReasons" match="urn:section" mode="outerReasons">
		<table>
			<tr>
				<td class="blockLabel">
					<xsl:value-of select="urn:title"/>
				</td>
			</tr>
			<xsl:choose>
				<xsl:when test="urn:text/@styleCode='formatted'">
					<xsl:apply-templates select="urn:text" mode="row"/>
				</xsl:when>
				<xsl:otherwise>
					<tr>
						<td>
							<span class="rowTitle">Välispõhjuse tekke aeg</span>
							<xsl:text> </xsl:text>
							<span class="rowValue">
								<xsl:call-template name="dateFormat">
									<xsl:with-param name="date" select="urn:entry/urn:act[urn:code/@code='OUT']/urn:effectiveTime/@value"/>
								</xsl:call-template>
							</span>
						</td>
					</tr>
					<tr>
						<td>
							<span class="rowTitle">
								<xsl:value-of select="urn:entry/urn:act[urn:code/@code='OUT']/urn:participant/urn:participantRole/urn:code/@displayName"/>
							</span>
							<xsl:text> </xsl:text>
							<span class="rowValue">
								<xsl:apply-templates select="urn:entry/urn:act[urn:code/@code='OUT']/urn:participant/urn:participantRole/urn:addr"/>
							</span>
						</td>
					</tr>
					<tr>
						<td>
							<span class="rowTitle">
								<xsl:value-of select="urn:entry/urn:act[urn:code/@code='OUT']/urn:entryRelationship/urn:observation/urn:interpretationCode[@code='ALC']/@displayName"/>
							</span>
							<xsl:text> </xsl:text>
							<span class="rowValue">
								<xsl:value-of select="urn:entry/urn:act[urn:code/@code='OUT']/urn:entryRelationship/urn:observation[urn:interpretationCode/@code='ALC']/urn:value/@displayName"/>
							</span>
						</td>
					</tr>
					<tr>
						<td>
							<span class="rowTitle">
								<xsl:value-of select="urn:entry/urn:act[urn:code/@code='OUT']/urn:entryRelationship/urn:observation/urn:interpretationCode[@code='DRUG']/@displayName"/>
							</span>
							<xsl:text> </xsl:text>
							<span class="rowValue">
								<xsl:value-of select="urn:entry/urn:act[urn:code/@code='OUT']/urn:entryRelationship/urn:observation[urn:interpretationCode/@code='DRUG']/urn:value/@displayName"/>
							</span>
						</td>
					</tr>
					<tr>
						<td>
							<span class="rowTitle">
								<xsl:value-of select="urn:entry/urn:observation/urn:interpretationCode[@code='OUTERPL']/@displayName"/>
							</span>
							<xsl:text> </xsl:text>
							<span class="rowValue">
								<xsl:text> ICD-10: </xsl:text>
								<xsl:apply-templates select="urn:entry/urn:observation[urn:interpretationCode/@code='OUTERPL']/urn:value[@codeSystemName='ICD-10']" mode="formatting"/>
								<xsl:text>; IDB: </xsl:text>
								<xsl:apply-templates select="urn:entry/urn:observation[urn:interpretationCode/@code='OUTERPL']/urn:value[@codeSystemName='IDB']" mode="formatting"/>
							</span>
						</td>
					</tr>
					<tr>
						<td>
							<span class="rowTitle">
								<xsl:value-of select="urn:entry/urn:observation/urn:interpretationCode[@code='OUTERACT']/@displayName"/>
							</span>
							<xsl:text> </xsl:text>
							<span class="rowValue">
								<xsl:text> ICD-10: </xsl:text>
								<xsl:apply-templates select="urn:entry/urn:observation[urn:interpretationCode/@code='OUTERACT']/urn:value[@codeSystemName='ICD-10']" mode="formatting"/>
								<xsl:text>; IDB: </xsl:text>
								<xsl:apply-templates select="urn:entry/urn:observation[urn:interpretationCode/@code='OUTERACT']/urn:value[@codeSystemName='IDB']" mode="formatting"/>
							</span>
						</td>
					</tr>
					<tr>
						<td>
							<span class="rowTitle">Asjaolud</span>
							<br/>
							<xsl:apply-templates select="urn:text" mode="text"/>
						</td>
					</tr>
				</xsl:otherwise>
			</xsl:choose>
		</table>
	</xsl:template>


<!--


	Template for caseStart info
	accepts parameter with name 'encounterType' with valid values 'stat', 'amb', 'day'
	-->
	<xsl:template name="encounter.caseStart" match="urn:encounter" mode="caseStart">
		<xsl:param name="encounterType"/>
		<table>
			<tr>
				<td colspan="3" class="blockLabel">
					<xsl:value-of select="../../urn:title"/>
				</td>
			</tr>
			<tr>
				<td colspan="3">
					<!-- encounter type -->
					
							<span class="rowTitle">Haigusjuhtumi liik</span>
							<xsl:text>  </xsl:text>
							<span class="rowValue">
							<xsl:value-of select="//urn:componentOf/urn:encompassingEncounter/urn:code/@displayName"/>
							</span>
						
				</td>
			</tr>
		<xsl:for-each select="urn:priorityCode">
			<tr>
				<td colspan="3">
					<xsl:choose>
					<xsl:when test="$encounterType='stat'">
						<span class="rowTitle">Pöördumise erakorralisus</span>
						<xsl:text> </xsl:text>
						<span class="rowValue">
						<xsl:value-of select="@displayName"/>
						</span>
					</xsl:when>
					</xsl:choose>
				</td>
			</tr>
		</xsl:for-each>
			<tr>
				<td>
					<span class="rowTitle">Algus</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:effectiveTime/urn:low/@value"/>
							<xsl:with-param name="format" select="'time'"/>
						</xsl:call-template>
					</span>
				</td>
	
			</tr>
			<xsl:for-each select="urn:performer/urn:assignedEntity">
			<tr>
				<td colspan="3">
					<xsl:choose>
					<xsl:when test="$encounterType='amb' or $encounterType='day'">
						<span class="rowTitle">Eriala</span>
						<xsl:text> </xsl:text>
						<span class="rowValue">
						<xsl:value-of select="urn:templateId/@extension"/>
						<xsl:text> </xsl:text>
						<xsl:value-of select="urn:templateId/@assigningAuthorityName"/>
						</span>
					</xsl:when>
					</xsl:choose>
				</td>
			</tr>
			</xsl:for-each>
			<tr>
				<td colspan="3">
					<!-- template for visits to subdepartments whithin this visit -->
					<xsl:choose>
						<xsl:when test="$encounterType='stat' or $encounterType='day'">
						<span class="rowTitle">Kliinik</span>
						<xsl:text> </xsl:text>
						<span class="rowValue">
						<xsl:value-of select="urn:entryRelationship/urn:encounter/urn:performer/urn:assignedEntity/urn:representedOrganization/urn:asOrganizationPartOf/urn:wholeOrganization/urn:name"/>
						</span>
					</xsl:when>
					</xsl:choose>
				</td>
			</tr>
				<tr>
				<td colspan="3">
					<!-- template for visits to subdepartments whithin this visit -->
					<xsl:choose>
						<xsl:when test="$encounterType='stat' or $encounterType='day'">
						<span class="rowTitle">Osakond</span>
						<xsl:text> </xsl:text>
						<span class="rowValue">
						<xsl:value-of select="urn:entryRelationship/urn:encounter/urn:performer/urn:assignedEntity/urn:representedOrganization/urn:asOrganizationPartOf/urn:wholeOrganization/urn:asOrganizationPartOf/urn:wholeOrganization/urn:name"/>
						</span>
					</xsl:when>
					</xsl:choose>
				</td>
			</tr>	
		</table>
	</xsl:template>
	

	<!--


	Template for caseEnd info
	accepts parameter with name 'encounterType' with valid values 'stat', 'amb', 'day'
	-->
	<xsl:template name="encounter.caseEnd" match="urn:encounter" mode="caseEnd">
		<xsl:param name="encounterType"/>
		<table>
			<tr>
				<td colspan="3" class="blockLabel">
					<xsl:value-of select="../../urn:title"/>
				</td>
			</tr>
			<tr>
				<td colspan="3">
					<!-- encounter type -->
					
							<span class="rowTitle">Haigusjuhtumi liik</span>
							<xsl:text>  </xsl:text>
							<span class="rowValue">
							<xsl:value-of select="//urn:componentOf/urn:encompassingEncounter/urn:code/@displayName"/>
							</span>
						
				</td>
			</tr>


			<tr>
				<td>
					<span class="rowTitle">Lõpp</span>
					<xsl:text> </xsl:text>
					<span class="rowValue">
						<xsl:call-template name="dateFormat">
							<xsl:with-param name="date" select="urn:effectiveTime/urn:high/@value"/>
							<xsl:with-param name="format" select="'time'"/>
						</xsl:call-template>
					</span>
				</td>
	
			</tr>
			<xsl:for-each select="urn:performer/urn:assignedEntity">
			<tr>
				<td colspan="3">
					<xsl:choose>
					<xsl:when test="$encounterType='amb' or $encounterType='day'">
						<span class="rowTitle">Eriala</span>
						<xsl:text> </xsl:text>
						<span class="rowValue">
						<xsl:value-of select="urn:templateId/@extension"/>
						<xsl:text> </xsl:text>
						<xsl:value-of select="urn:templateId/@assigningAuthorityName"/>
						</span>
					</xsl:when>
					</xsl:choose>
				</td>
			</tr>
			</xsl:for-each>
			
			<!-- Directed to info -->
			<xsl:apply-templates select="urn:entryRelationship/urn:encounter/urn:performer/urn:assignedEntity/urn:representedOrganization" mode="directedTo"/>
			<!-- Death info -->
			<xsl:apply-templates select="urn:entryRelationship/urn:act[urn:code/@code='DEATH']" mode="death"/>
		</table>
	</xsl:template>

<!--
Template for birthTest detail info
	-->
	<xsl:template name="act.trustPerson" match="urn:act" mode="trustPerson">
	
		<table>
			<tr>
				<td class="blockLabel" colspan="2">
				<xsl:text>Mina, patsient </xsl:text>
				<xsl:value-of select="//urn:recordTarget/urn:patientRole/urn:patient/urn:name/urn:given"/>
				<xsl:text> </xsl:text>
				<xsl:value-of select="//urn:recordTarget/urn:patientRole/urn:patient/urn:name/urn:family"/>
				<xsl:text> </xsl:text>
				<xsl:text> volitan </xsl:text>
				</td>
			</tr>
			<tr>
				<td class="blockLabel" colspan="2">
				<xsl:text>usaldusisikut </xsl:text>
				<xsl:value-of select="//urn:recordTarget/urn:patientRole/urn:patient/urn:guardian/urn:guardianPerson/urn:name/urn:given"/>
				<xsl:text> </xsl:text>
				<xsl:value-of select="//urn:recordTarget/urn:patientRole/urn:patient/urn:guardian/urn:guardianPerson/urn:name/urn:family"/>
				<xsl:text> </xsl:text>
				<xsl:text> teostama </xsl:text>
				</td>
			</tr>
			<tr>
				<td class="blockLabel" colspan="2">
				<xsl:text>oma järgmisi õigusi:</xsl:text>
				</td>

			</tr>
			<xsl:for-each select="urn:precondition">
			<tr>
				<td class="rowValue">
				<xsl:value-of select="urn:criterion/urn:templateId/@assigningAuthorityName"/>
				</td>
				<td class="rowValue">
				<xsl:value-of select="urn:criterion/urn:value"/>
				</td>
			</tr>
			</xsl:for-each>
		</table>
	</xsl:template>


</xsl:stylesheet>
