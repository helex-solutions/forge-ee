<?xml version="1.0" encoding="UTF-8"?>
<!--

Sylesheet for patient documents
consists root template and header templates
-->
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3" xmlns:ext="urn:hl7-EE-DL-Ext:v1">
	<xsl:template name="structuredBody.willhealthcare" match="urn:structuredBody" mode="willhealthcare">
		<!--Sisu-->
		<!--Otsus-->
		<tr>
			<td class="rowValue">
				<table>
					<tr>
						<td>
							<span class="title"> Tervishoiuteenuse tahteavalduse otsus </span>
						</td>
					</tr>
					<tr>
						<td>&#160;</td>
					</tr>
					<tr>
						<td>
							<span class="rowValue">
								<xsl:for-each select="urn:component/urn:section/urn:entry/urn:act">
									<xsl:call-template name="willdecision"/>
								</xsl:for-each>
							</span>
						</td>
					</tr>
				</table>
			</td>
		</tr>
		<tr>
			<td>&#160;</td>
		</tr>
	</xsl:template>
	<!--template for radiobutton
		
-->
	<!--  Taavi: 20130426: Vastavalt 20130426 koosolekule tekst tuleb stiililehe asemel XML seest
		
	<xsl:template name="willdecision">
		<xsl:if test="@negationInd='false'">
			<table>
				 Nõustumine on valitud 
				<tr>
					<td>
						<fieldset>
							<xsl:choose>
								<xsl:when test="urn:code/@code='160658008'">
									<legend class="blockTitle">Nõusolek keha surmajärgseks annetamiseks</legend>
								</xsl:when>
								<xsl:when test="urn:code/@code='116859006'">
									<legend class="blockTitle">Nõusolek täisvere ja verekomponentide ülekandeks</legend>
								</xsl:when>
								<xsl:when test="urn:code/@code='182774007'">
									<legend class="blockTitle">Nõusolek rakkude, kudede ja elundite surmajärgseks annetamiseks</legend>
								</xsl:when>
							</xsl:choose>
							<table>
								<tr>
									<td>
										<table>
											<tr>
												<xsl:choose>
													<xsl:when test="urn:code/@code='160658008'">
														<td>Olen lugenud infolehte. Olen aru saanud keha
															surmajärgse annetamise eesmärgist, olemusest ja
															tähendusest. Tean, et mul on õigus nõusolek igal
															ajal tagasi võtta, tehes seda tervise infosüsteemi
															patsiendiportaalis või kirjalikult. Eelöeldule
															tuginedes annan nõusoleku oma keha annetamiseks
															minu surma järel eesmärgiga kasutada seda õppe- ja
															teadustööks.</td>
													</xsl:when>
													<xsl:when test="urn:code/@code='116859006'">
														<td>Olen lugenud infolehte. Olen aru saanud täisvere ja verekomponentide ülekande olemusest, eesmärgist,  tagajärgedest ja  alternatiividest. Tean, et mul on õigus nõusolek  igal ajal tagasi võtta, tehes seda tervise infosüsteemis patsiendiportaalis, kirjalikult või teatades sellest tervishoiuteenuse osutajale enne operatsiooni või protseduuri algust, mille käigus võib tekkida vajadus täisvere ja verekomponentide ülekandeks. Eelöeldule tuginedes annan oma nõusoleku mulle täisvere ja verekomponentide ülekandeks tervishoiuteenuse osutamise käigus.</td>
													</xsl:when>
													<xsl:when test="urn:code/@code='182774007'">
														<td>Olen lugenud infolehte. Olen aru saanud  rakkude, kudede ja elundite siirdamise eesmärgist, olemusest ja tähendusest. Tean, et mul on õigus nõusolek igal ajal tagasi võtta, tehes seda tervise infosüsteemi patsiendiportaalis või kirjalikult. Eelöeldule tuginedes annan oma nõusoleku rakkude, kudede ja elundite annetamiseks minu surma järel eesmärgiga kasutada neid teistele isikutele siirdamiseks.</td>
													</xsl:when>
												</xsl:choose>
											</tr>
										</table>
									</td>
								</tr>
							</table>
						</fieldset>
					</td>
				</tr>
				
			</table>
		</xsl:if>
		<xsl:if test="@negationInd='true'">
			<table>
				 Mitte nõustumine on valitud 
				<tr>
					<td>
						<fieldset>
							<xsl:choose>
								<xsl:when test="urn:code/@code='160658008'">
									<legend class="blockTitle">Keeldumine keha  surmajärgsest annetamisest</legend>
								</xsl:when>
								<xsl:when test="urn:code/@code='116859006'">
									<legend class="blockTitle">Keeldumine täisvere ja verekomponentide ülekandest</legend>
								</xsl:when>
								<xsl:when test="urn:code/@code='182774007'">
									<legend class="blockTitle">Keeldumine rakkude, kudede ja elundite surmajärgsest annetamisest</legend>
								</xsl:when>
							</xsl:choose>
							<table>
								<tr>
									<td>
										<table>
											<tr>
												<xsl:choose>
													<xsl:when test="urn:code/@code='160658008'">
														<td> Keeldun oma keha annetamisest õppe- ja
															teadustööks minu surma järel. Tean, et ma võin
															igal ajal oma otsust muuta, vormistades nõusoleku
															keha surmajärgseks annetamiseks tervise
															infosüsteemi patsiendiportaalis.</td>
													</xsl:when>
													<xsl:when test="urn:code/@code='116859006'">
														<td>Olen lugenud infolehte. Olen aru saanud täisvere ja verekomponentide ülekande olemusest, eesmärgist tagajärgedest  ja alternatiividest. Tean, et mul on õigus igal ajal oma otsust muuta, tehes seda terviseinfosüsteemi patsiendiportaalis, kirjalikult või teatades sellest tervishoiuteenuse osutajale enne operatsiooni või protseduuri algust, mille käigus võib tekkida vajadus täisvere ja verekomponentide ülekandeks. Eelöeldule tuginedes keeldun mulle tervishoiuteenuse osutamise käigus täisvere ja verekomponentide ülekandest.</td>
													</xsl:when>
													<xsl:when test="urn:code/@code='182774007'">
														<td>Keeldun rakkude, kudede ja elundite annetamisest minu surma järel. Tean, et ma võin igal ajal oma otsust muuta, vormistades nõusoleku  surmajärgseks rakkude, kudede ja elundite annetamiseks tervise infosüsteemi patsiendiportaalis või kirjalikult.</td>
													</xsl:when>
												</xsl:choose>
												
											</tr>
										</table>
									</td>
								</tr>
							</table>
						</fieldset>
					</td>
				</tr>
			</table>
		</xsl:if>
	</xsl:template>
				-->
	<xsl:template name="willdecision">
		<xsl:if test="@negationInd">
			<xsl:choose>
				<xsl:when test="../../urn:text/urn:list//urn:item/urn:paragraph/urn:content/text() or ../../urn:text/urn:list//urn:footnote">
					<xsl:apply-templates select="../../urn:text" mode="text"/>
				</xsl:when>
				<xsl:otherwise>
					<table>
						<tr>
							<td>
								<fieldset>
									<legend class="blockTitle">
										<xsl:value-of select="../../urn:text/urn:list/urn:item/urn:caption/text()"/>
									</legend>
									<table>
										<tr>
											<td>
												<table>
													<tr>
														<td>
															<xsl:value-of select="../../urn:text/urn:list/urn:item/urn:content/text()"/>
														</td>
													</tr>
												</table>
											</td>
										</tr>
									</table>
								</fieldset>
							</td>
						</tr>
					</table>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
	</xsl:template>
	<!--template for empty radiobutton -->
</xsl:stylesheet>
