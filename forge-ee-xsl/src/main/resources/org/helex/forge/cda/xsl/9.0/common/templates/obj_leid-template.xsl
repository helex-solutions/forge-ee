<?xml version="1.0" encoding="UTF-8"?>
<!--Stylesheet for obj leid templates-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3"
                xmlns:exsl="http://exslt.org/common" extension-element-prefixes="exsl">

	<xsl:output method="html" version="4.0" encoding="UTF-8" omit-xml-declaration="yes" indent="yes" media-type="text/html"/>

	<!-- tpl:START -->
	<xsl:template name="vanaObjektiivneLeid">
		<div id="finding-block" class="data-block">
			<a id="part-leid" class="bookmarklink"/>
			<hr/>
			<!-- section Objektiivne leid -->
			<h2>Objektiivne leid</h2>
			<xsl:variable name="leiud" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='OBJFIND']"/>
			<xsl:choose>
				<xsl:when test="count($leiud/urn:text/urn:list) > 0">
					<table class="white-table no-bottom-margin">
						<xsl:for-each select="$leiud/urn:text/urn:list">
							<thead>
								<tr class="sub-header">
									<td colspan="2">
										<xsl:value-of select="urn:caption"/>
									</td>
								</tr>
								<tr>
									<th>Näitaja</th>
									<th>Tulem(id)</th>
								</tr>
							</thead>
							<xsl:for-each select="urn:item">
								<tr>
									<td>
										<xsl:value-of select="urn:caption"/>
									</td>
									<td>
										<xsl:for-each select="urn:content">
											<xsl:value-of select="current()"/>
											<br/>
										</xsl:for-each>
									</td>
								</tr>
							</xsl:for-each>
						</xsl:for-each>
					</table>
				</xsl:when>
				<xsl:otherwise>
					<xsl:for-each select="$leiud/urn:text/urn:paragraph/urn:content">
						<p>
							<xsl:copy-of select="node()"/>
						</p>
					</xsl:for-each>
				</xsl:otherwise>
			</xsl:choose>
		</div>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="ObjektiivneLeid">
		<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='OBJFIND']">
			<xsl:variable name="leiud" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='OBJFIND']"/>
			<xsl:choose>
				<xsl:when test="urn:templateId/@extension='1.3.6.1.4.1.28284.6.1.1.5.1' or urn:templateId/@extension='1.3.6.1.4.1.28284.6.1.1.5.2' or urn:templateId/@extension='1.3.6.1.4.1.28284.6.1.1.5.3'">
					<xsl:call-template name="vanaObjektiivneLeid"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:call-template name="uusObjektiivneLeid"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="uusObjektiivneLeid">
		<div id="finding-block" class="data-block">
			<a id="part-leid" class="bookmarklink"/>
			<hr/>
			<!-- section Objektiivne leid -->
			<h2>Objektiivne leid</h2>
			<xsl:variable name="leiud" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='OBJFIND']"/>
			<table class="white-table no-bottom-margin">
				<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code='64049009']">
					<xsl:if test="position() = 1">
						<thead>
							<tr>
								<th>Kuupäev</th>
								<th>Üldseisund</th>
								<th>Üldseisundi kirjeldus</th>
								<th class="hide-in-print table-text-center">
									<xsl:if test="position() = 1">
										<a class="leid-list-link toggle-link" block_name="leid" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
									</xsl:if>
								</th>
							</tr>
						</thead>
					</xsl:if>
					<xsl:variable name="leiudYld" select="urn:entryRelationship/urn:observation[urn:code/@code='363789004']"/>
					<xsl:variable name="leiudNahk" select="urn:entryRelationship/urn:observation[urn:code/@code='364528001']"/>
					<xsl:variable name="leiudLimaskestad" select="urn:entryRelationship/urn:observation[urn:code/@code='364550000']"/>
					<xsl:variable name="leiudLymf" select="urn:entryRelationship/urn:observation[urn:code/@code='364108009']"/>
					<xsl:variable name="leiudKorvNinaNeel" select="urn:entryRelationship/urn:observation[urn:code/@code='363989006']"/>
					<xsl:variable name="leiudKilpnaare" select="urn:entryRelationship/urn:observation[urn:code/@code='364388004']"/>
					<xsl:variable name="leiudSilm" select="urn:entryRelationship/urn:observation[urn:code/@code='363926002']"/>
					<xsl:variable name="leiudSydaJaVeresoon" select="urn:entryRelationship/urn:observation[urn:code/@code='364066008']"/>
					<xsl:variable name="leiudHinga" select="urn:entryRelationship/urn:observation[urn:code/@code='364048003']"/>
					<xsl:variable name="leiudSeede" select="urn:entryRelationship/urn:observation[urn:code/@code='364142000']"/>
					<xsl:variable name="leiudNarvi" select="urn:entryRelationship/urn:observation[urn:code/@code='363820009']"/>
					<xsl:variable name="leiudLuuLiigesLihas" select="urn:entryRelationship/urn:observation[urn:code/@code='364561008']"/>
					<xsl:variable name="leiudRind" select="urn:entryRelationship/urn:observation[urn:code/@code='364370007']"/>
					<xsl:variable name="leiudKuseJaSugu" select="urn:entryRelationship/urn:observation[urn:code/@code='364178005']"/>
					<xsl:variable name="leiudPsyh" select="urn:entryRelationship/urn:observation[urn:code/@code='363870007']"/>
					<xsl:variable name="readKokku" select="count($leiudYld) + count($leiudNahk) + count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) +
					count($leiudSilm) + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede) + count($leiudNarvi) + count($leiudLuuLiigesLihas) +
					count($leiudRind) + count($leiudKuseJaSugu) + count($leiudPsyh)"/>
					<xsl:for-each select="$leiudYld">
						<tr>
							<xsl:if test="position() = 1">
								<td>
									<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
								<xsl:variable name="nonexistent" select="1"/>
							</xsl:if>
							<td>
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
									<xsl:attribute name="class">red-left-border</xsl:attribute>
								</xsl:if>
								<xsl:value-of select="urn:code/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td class="hide-in-print table-text-center"/>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="$leiudNahk">
						<tr>
							<xsl:if test="position() = 1 and count($leiudYld) = 0">
								<td>
									<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
									<xsl:attribute name="class">red-left-border</xsl:attribute>
								</xsl:if>
								<xsl:value-of select="urn:code/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td class="hide-in-print table-text-center"/>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="$leiudLimaskestad">
						<tr>
							<xsl:if test="position() = 1 and (count($leiudYld) + count($leiudNahk)) = 0">
								<td>
									<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
									<xsl:attribute name="class">red-left-border</xsl:attribute>
								</xsl:if>
								<xsl:value-of select="urn:code/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td class="hide-in-print table-text-center"/>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="$leiudLymf">
						<tr>
							<xsl:if test="position() = 1 and (count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad)) = 0">
								<td>
									<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
									<xsl:attribute name="class">red-left-border</xsl:attribute>
								</xsl:if>
								<xsl:value-of select="urn:code/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td class="hide-in-print table-text-center"/>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="$leiudKorvNinaNeel">
						<tr>
							<xsl:if test="position() = 1 and ( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf)) = 0">
								<td>
									<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
									<xsl:attribute name="class">red-left-border</xsl:attribute>
								</xsl:if>
								<xsl:value-of select="urn:code/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td class="hide-in-print table-text-center"/>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="$leiudKilpnaare">
						<tr>
							<xsl:if test="position() = 1 and ( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel)) = 0">
								<td>
									<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
									<xsl:attribute name="class">red-left-border</xsl:attribute>
								</xsl:if>
								<xsl:value-of select="urn:code/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td class="hide-in-print table-text-center"/>
						</tr>
					</xsl:for-each>
					<xsl:call-template name="ObjektiivneLeidSilm">
						<xsl:with-param name="parentpos" select="position()"/>
						<xsl:with-param name="values" select="$leiudSilm"/>
						<xsl:with-param name="parentcounts" select="( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare))"/>
						<xsl:with-param name="kuup" select="urn:effectiveTime/@value"/>
						<xsl:with-param name="readKokku" select="$readKokku"/>
					</xsl:call-template>
					<xsl:call-template name="ObjektiivneLeidSyda">
						<xsl:with-param name="parentpos" select="position()"/>
						<xsl:with-param name="values" select="$leiudSydaJaVeresoon"/>
						<xsl:with-param name="parentcounts" select="( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm))"/>
						<xsl:with-param name="kuup" select="urn:effectiveTime/@value"/>
						<xsl:with-param name="readKokku" select="$readKokku"/>
					</xsl:call-template>
					<!--
				<xsl:for-each select="$leiudHinga">
					<tr>
						<xsl:if test="position() = 1 and ( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) +
							count($leiudSilm) + count($leiudSydaJaVeresoon)) = 0">
								<td>
									<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
						</xsl:if>
							<td>
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
									<xsl:attribute name="class">red-left-border</xsl:attribute>
								</xsl:if>
								<xsl:value-of select="urn:code/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td class="hide-in-print table-text-center"/>
					</tr>
				</xsl:for-each>
 -->
					<xsl:call-template name="ObjektiivneLeidHinga">
						<xsl:with-param name="parentpos" select="position()"/>
						<xsl:with-param name="values" select="$leiudHinga"/>
						<xsl:with-param name="parentcounts" select="( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm)  + count($leiudSydaJaVeresoon))"/>
						<xsl:with-param name="kuup" select="urn:effectiveTime/@value"/>
						<xsl:with-param name="readKokku" select="$readKokku"/>
					</xsl:call-template>
					<xsl:call-template name="ObjektiivneLeidSeede">
						<xsl:with-param name="parentpos" select="position()"/>
						<xsl:with-param name="values" select="$leiudSeede"/>
						<xsl:with-param name="parentcounts" select="( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm)  + count($leiudSydaJaVeresoon) + count($leiudHinga))"/>
						<xsl:with-param name="kuup" select="urn:effectiveTime/@value"/>
						<xsl:with-param name="readKokku" select="$readKokku"/>
					</xsl:call-template>
					<xsl:call-template name="ObjektiivneLeidNarvi">
						<xsl:with-param name="parentpos" select="position()"/>
						<xsl:with-param name="values" select="$leiudNarvi"/>
						<xsl:with-param name="parentcounts" select="( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm)  + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede))"/>
						<xsl:with-param name="kuup" select="urn:effectiveTime/@value"/>
						<xsl:with-param name="readKokku" select="$readKokku"/>
					</xsl:call-template>
					<xsl:call-template name="ObjektiivneLeidLuu">
						<xsl:with-param name="parentpos" select="position()"/>
						<xsl:with-param name="values" select="$leiudLuuLiigesLihas"/>
						<xsl:with-param name="parentcounts" select="( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm)  + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede) + count($leiudNarvi))"/>
						<xsl:with-param name="kuup" select="urn:effectiveTime/@value"/>
						<xsl:with-param name="readKokku" select="$readKokku"/>
					</xsl:call-template>
					<xsl:for-each select="$leiudRind">
						<tr>
							<xsl:if test="position() = 1 and ( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) +
							count($leiudSilm) + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede) + count($leiudNarvi) + count($leiudLuuLiigesLihas)) = 0">
								<td>
									<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
									<xsl:attribute name="class">red-left-border</xsl:attribute>
								</xsl:if>
								<xsl:value-of select="urn:code/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td class="hide-in-print table-text-center"/>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="$leiudKuseJaSugu">
						<tr>
							<xsl:if test="position() = 1 and ( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) +
							count($leiudSilm) + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede) + count($leiudNarvi) + count($leiudLuuLiigesLihas) + count($leiudRind)) = 0">
								<td>
									<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
									<xsl:attribute name="class">red-left-border</xsl:attribute>
								</xsl:if>
								<xsl:value-of select="urn:code/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td class="hide-in-print table-text-center"/>
						</tr>
					</xsl:for-each>
					<xsl:call-template name="ObjektiivneLeidPsyh">
						<xsl:with-param name="parentpos" select="position()"/>
						<xsl:with-param name="values" select="$leiudPsyh"/>
						<xsl:with-param name="parentcounts" select="( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm)  + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede) + count($leiudNarvi) + count($leiudLuuLiigesLihas) + count($leiudRind) + count($leiudKuseJaSugu))"/>
						<xsl:with-param name="kuup" select="urn:effectiveTime/@value"/>
						<xsl:with-param name="readKokku" select="$readKokku"/>
					</xsl:call-template>
				</xsl:for-each>
			</table>
			<!-- section Antropomeetrilised näitajad -->
			<xsl:if test="count($leiud/urn:entry/urn:observation[urn:code/@code='363809009'])+count($leiud/urn:entry/urn:observation[urn:code/@code='50373000'])
			+count($leiud/urn:entry/urn:observation[urn:code/@code='60621009'])+count($leiud/urn:entry/urn:observation[urn:code/@code='276361009'])+count($leiud/urn:entry/urn:observation[urn:code/@code='263495000'])+count($leiud/urn:entry/urn:observation[urn:code/@code='424144002'])+count($leiud/urn:entry/urn:observation[urn:code/@code='420236003'])>0">
				<table class="white-table no-bottom-margin">
					<thead>
						<tr class="sub-header">
							<td colspan="4">
								Antropomeetrilised näitajad
							</td>
						</tr>
						<tr>
							<th>Kuupäev</th>
							<th>Antropomeetrilised näitajad</th>
							<th>Tulem</th>
							<th>Kirjeldus</th>
						</tr>
					</thead>
					<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code='363809009']">
						<tr>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>Kehakaal</td>
							<td>
								<xsl:value-of select="urn:value/@value"/> &#160; <xsl:value-of select="urn:value/@unit"/>
							</td>
							<td>
								<xsl:if test="urn:code/urn:qualifier">Vanusegrupp <xsl:value-of select="urn:code/urn:qualifier/urn:value/@displayName"/>
									<br/>
								</xsl:if>
								<xsl:value-of select="urn:text"/>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code='50373000']">
						<tr>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>Pikkus</td>
							<td>
								<xsl:value-of select="urn:value/@value"/> &#160; <xsl:value-of select="urn:value/@unit"/>
							</td>
							<td>
								<xsl:if test="urn:code/urn:qualifier">Vanusegrupp <xsl:value-of select="urn:code/urn:qualifier/urn:value/@displayName"/>
									<br/>
								</xsl:if>
								<xsl:value-of select="urn:text"/>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code='60621009']">
						<tr>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>Kehamassi indeks</td>
							<td>
								<!-- calling KMI calculation template -->
								<xsl:call-template name="arvutaKMI">
									<xsl:with-param name="mass" select="urn:value/urn:numerator/@value"/>
									<xsl:with-param name="jagaja" select="urn:value/urn:denominator/@value"/>
								</xsl:call-template> &#160; <xsl:value-of select="urn:value/urn:numerator/@unit"/>/m<sup>2</sup>
							</td>
							<td>
								<xsl:if test="urn:code/urn:qualifier">Vanusegrupp <xsl:value-of select="urn:code/urn:qualifier/urn:value/@displayName"/>
									<br/>
								</xsl:if>
								<xsl:value-of select="urn:text"/>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code='276361009']">
						<tr>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>Vööümbermõõt</td>
							<td>
								<xsl:value-of select="urn:value/@value"/> &#160; <xsl:value-of select="urn:value/@unit"/>
							</td>
							<td>
								<xsl:if test="urn:code/urn:qualifier">Vanusegrupp <xsl:value-of select="urn:code/urn:qualifier/urn:value/@displayName"/>
									<br/>
								</xsl:if>
								<xsl:value-of select="urn:text"/>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code='263495000']">
						<tr>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>Sugu</td>
							<td>
								<xsl:value-of select="urn:value/@displayName"/>
							</td>
							<td>
								<xsl:if test="urn:code/urn:qualifier">Vanusegrupp <xsl:value-of select="urn:code/urn:qualifier/urn:value/@displayName"/>
									<br/>
								</xsl:if>
								<xsl:value-of select="urn:text"/>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code='424144002']">
						<tr>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>Vanus</td>
							<td>
								<xsl:value-of select="urn:value/@value"/> &#160; <xsl:value-of select="urn:value/@unit"/>
							</td>
							<td>
								<xsl:if test="urn:code/urn:qualifier">Vanusegrupp <xsl:value-of select="urn:code/urn:qualifier/urn:value/@displayName"/>
									<br/>
								</xsl:if>
								<xsl:value-of select="urn:text"/>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code='420236003']">
						<tr>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>Kaelaümbermõõt</td>
							<td>
								<xsl:value-of select="urn:value/@value"/> &#160; <xsl:value-of select="urn:value/@unit"/>
							</td>
							<td>
								<xsl:if test="urn:code/urn:qualifier">Vanusegrupp <xsl:value-of select="urn:code/urn:qualifier/urn:value/@displayName"/>
									<br/>
								</xsl:if>
								<xsl:value-of select="urn:text"/>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</xsl:if>
			<!-- section Funktsioonide hindamine -->
			<xsl:variable name="funktshind" select="$leiud/urn:entry/urn:observation[urn:code/@code='364644000']"/>
			<table class="white-table">
				<xsl:for-each select="$funktshind">
					<xsl:if test="position()=1">
						<thead>
							<tr class="sub-header">
								<td colspan="4">
									Funktsioonide hindamine
								</td>
							</tr>
							<tr>
								<th>Kuupäev</th>
								<th>Funktsioonide hindamine</th>
								<th>Hinnangu kirjeldus</th>
								<th>Abivahend(-id)</th>
							</tr>
						</thead>
					</xsl:if>
					<xsl:variable name="countFUNCVIS" select="count(urn:entryRelationship/urn:observation[urn:code/@code='FUNCVIS'])"/>
					<xsl:variable name="countFUNCHEAR" select="count(urn:entryRelationship/urn:observation[urn:code/@code='FUNCHEAR'])"/>
					<xsl:variable name="countFUNCSPEE" select="count(urn:entryRelationship/urn:observation[urn:code/@code='FUNCSPEE'])"/>
					<xsl:variable name="countFUNCMOTO" select="count(urn:entryRelationship/urn:observation[urn:code/@code='FUNCMOTO'])"/>
					<xsl:variable name="countFUNCMOV" select="count(urn:entryRelationship/urn:observation[urn:code/@code='FUNCMOV'])"/>
					<xsl:variable name="countFUNCRESP" select="count(urn:entryRelationship/urn:observation[urn:code/@code='FUNCRESP'])"/>
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='FUNCVIS']">
						<tr>
							<td rowspan="{$countFUNCVIS+$countFUNCHEAR+$countFUNCSPEE+$countFUNCMOTO+$countFUNCMOV+$countFUNCRESP}">
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>Nägemine</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td>
								<xsl:for-each select="urn:entryRelationship/urn:supply">
									<xsl:if test="urn:code">
										<xsl:value-of select="urn:code/@code"/> - <xsl:value-of select="urn:code/@displayName"/>: </xsl:if>
									<xsl:value-of select="urn:text"/>
								</xsl:for-each>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='FUNCHEAR']">
						<tr>
							<xsl:if test="$countFUNCVIS=0">
								<td rowspan="{$countFUNCHEAR+$countFUNCSPEE+$countFUNCMOTO+$countFUNCMOV+$countFUNCRESP}">
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>Kuulmine</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td>
								<xsl:for-each select="urn:entryRelationship/urn:supply">
									<xsl:if test="urn:code">
										<xsl:value-of select="urn:code/@code"/> - <xsl:value-of select="urn:code/@displayName"/>: </xsl:if>
									<xsl:value-of select="urn:text"/>
								</xsl:for-each>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='FUNCSPEE']">
						<tr>
							<xsl:if test="$countFUNCVIS+$countFUNCHEAR=0">
								<td rowspan="{$countFUNCSPEE+$countFUNCMOTO+$countFUNCMOV+$countFUNCRESP}">
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>Kõne</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td>
								<xsl:for-each select="urn:entryRelationship/urn:supply">
									<xsl:if test="urn:code">
										<xsl:value-of select="urn:code/@code"/> - <xsl:value-of select="urn:code/@displayName"/>: </xsl:if>
									<xsl:value-of select="urn:text"/>
								</xsl:for-each>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='FUNCMOTO']">
						<tr>
							<xsl:if test="$countFUNCVIS+$countFUNCHEAR+$countFUNCSPEE=0">
								<td rowspan="{$countFUNCMOTO+$countFUNCMOV+$countFUNCRESP}">
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>Motoorika</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td>
								<xsl:for-each select="urn:entryRelationship/urn:supply">
									<xsl:if test="urn:code">
										<xsl:value-of select="urn:code/@code"/> - <xsl:value-of select="urn:code/@displayName"/>: </xsl:if>
									<xsl:value-of select="urn:text"/>
								</xsl:for-each>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='FUNCMOV']">
						<tr>
							<xsl:if test="$countFUNCVIS+$countFUNCHEAR+$countFUNCSPEE+$countFUNCMOTO=0">
								<td rowspan="{$countFUNCMOV+$countFUNCRESP}">
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>Liikumine</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td>
								<xsl:for-each select="urn:entryRelationship/urn:supply">
									<xsl:if test="urn:code">
										<xsl:value-of select="urn:code/@code"/> - <xsl:value-of select="urn:code/@displayName"/>: </xsl:if>
									<xsl:value-of select="urn:text"/>
								</xsl:for-each>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='FUNCRESP']">
						<tr>
							<xsl:if test="$countFUNCVIS+$countFUNCHEAR+$countFUNCSPEE+$countFUNCMOTO+$countFUNCRESP=0">
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>Hingamine</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td>
								<xsl:for-each select="urn:entryRelationship/urn:supply">
									<xsl:if test="urn:code">
										<xsl:value-of select="urn:code/@code"/> - <xsl:value-of select="urn:code/@displayName"/>: 
										<xsl:value-of select="urn:text"/>
										<br/>
									</xsl:if>
								</xsl:for-each>
							</td>
						</tr>
					</xsl:for-each>
				</xsl:for-each>
			</table>
		</div>
	</xsl:template>
	<!-- sub:template ObjektiivneLeidSilm:START -->
	<xsl:template name="ObjektiivneLeidSilm">
		<xsl:param name="parentpos"/>
		<xsl:param name="values"/>
		<xsl:param name="parentcounts"/>
		<xsl:param name="kuup"/>
		<xsl:param name="readKokku"/>
		<xsl:for-each select="$values">
			<tr>
				<xsl:if test="position() = 1 and $parentcounts = 0">
					<td>
						<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$kuup"/>
						</xsl:call-template>
					</td>
				</xsl:if>
				<td>
					<xsl:if test="urn:interpretationCode/@code='FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}silm{position()}" class="finding-openable obj-finding">
						<xsl:for-each select="urn:entryRelationship">
							<xsl:value-of select="urn:observation/urn:code/@displayName"/>: <xsl:value-of select="urn:observation/urn:value/@value"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}silm{position()}" class="table-cell-cover"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}silm{position()}" type="checkbox" class="leid-checkbox opening-checkbox"/>
					<label for="check-leid-{$parentpos}silm{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>
	<!-- sub:template ObjektiivneLeidSyda:START -->
	<xsl:template name="ObjektiivneLeidSyda">
		<xsl:param name="parentpos"/>
		<xsl:param name="values"/>
		<xsl:param name="parentcounts"/>
		<xsl:param name="kuup"/>
		<xsl:param name="readKokku"/>
		<xsl:for-each select="$values">
			<tr>
				<xsl:if test="position() = 1 and $parentcounts = 0">
					<td>
						<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$kuup"/>
						</xsl:call-template>
					</td>
				</xsl:if>
				<td>
					<xsl:if test="urn:interpretationCode/@code='FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}syda{position()}" class="finding-openable obj-finding">
						<!-- vererõhk -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='392570002']">
							<xsl:value-of select="urn:code/@displayName"/>
							<br/>
							<xsl:for-each select="urn:entryRelationship/urn:observation">
								<xsl:value-of select="urn:code/@displayName"/>, <xsl:value-of select="urn:targetSiteCode/@displayName"/>: <xsl:value-of select="urn:value/@value"/>
								<xsl:text> </xsl:text>
								<xsl:value-of select="urn:value/@unit"/>
								<br/>
							</xsl:for-each>
						</xsl:for-each>
						<!-- pulss -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='364075005']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:value/@value"/>
							<xsl:text> </xsl:text>
							<xsl:value-of select="urn:value/@unit"/>
							<br/>
						</xsl:for-each>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}syda{position()}" class="table-cell-cover"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}syda{position()}" type="checkbox" class="leid-checkbox opening-checkbox"/>
					<label for="check-leid-{$parentpos}syda{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>
	<!-- sub:template ObjektiivneLeidHinga:START -->
	<!-- TAA 25.05.2016 -->
	<xsl:template name="ObjektiivneLeidHinga">
		<xsl:param name="parentpos"/>
		<xsl:param name="values"/>
		<xsl:param name="parentcounts"/>
		<xsl:param name="kuup"/>
		<xsl:param name="readKokku"/>
		<xsl:for-each select="$values">
			<tr>
				<xsl:if test="position() = 1 and $parentcounts = 0">
					<td>
						<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$kuup"/>
						</xsl:call-template>
					</td>
				</xsl:if>
				<td>
					<xsl:if test="urn:interpretationCode/@code='FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}hinga{position()}" class="finding-openable obj-finding">
						<!-- norskamine -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='SNOR']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:call-template name="negationIndMap"/>
							<br/>
						</xsl:for-each>
						<!-- sage väsimus -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='TIRED']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:call-template name="negationIndMap"/>
							<br/>
						</xsl:for-each>
						<!--hingamisseisakud-->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='BRHALTS']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:call-template name="negationIndMap"/>
							<br/>
						</xsl:for-each>
						<!--visuaalne mandibulaarne retrognaatia-->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='VMR']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:call-template name="negationIndMap"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}hinga{position()}" class="table-cell-cover"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}hinga{position()}" type="checkbox" class="leid-checkbox opening-checkbox"/>
					<label for="check-leid-{$parentpos}hinga{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>
	<!-- negationIndMap : TAA 25.05.2016 -->
	<xsl:template name="negationIndMap">
		<xsl:choose>
			<xsl:when test="@negationInd='true'">
				<xsl:text>Ei</xsl:text>
			</xsl:when>
			<xsl:when test="@negationInd='false'">
				<xsl:text>Jah</xsl:text>
			</xsl:when>
			<xsl:otherwise>
				<xsl:text>Määramata</xsl:text>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
	<!-- sub:template ObjektiivneLeidSeede:START -->
	<xsl:template name="ObjektiivneLeidSeede">
		<xsl:param name="parentpos"/>
		<xsl:param name="values"/>
		<xsl:param name="parentcounts"/>
		<xsl:param name="kuup"/>
		<xsl:param name="readKokku"/>
		<xsl:for-each select="$values">
			<tr>
				<xsl:if test="position() = 1 and $parentcounts = 0">
					<td>
						<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$kuup"/>
						</xsl:call-template>
					</td>
				</xsl:if>
				<td>
					<xsl:if test="urn:interpretationCode/@code='FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}seede{position()}" class="finding-openable obj-finding">
						<!-- suu limaskest/suuõõs -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='ORCAV_MUC']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<!-- hambad -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='TEETH']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<!--kõhu palpatsiooni leid-->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='ABDPALP']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}seede{position()}" class="table-cell-cover"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}seede{position()}" type="checkbox" class="leid-checkbox opening-checkbox"/>
					<label for="check-leid-{$parentpos}seede{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>
	<!-- sub:template ObjektiivneLeidNarvi:START -->
	<xsl:template name="ObjektiivneLeidNarvi">
		<xsl:param name="parentpos"/>
		<xsl:param name="values"/>
		<xsl:param name="parentcounts"/>
		<xsl:param name="kuup"/>
		<xsl:param name="readKokku"/>
		<xsl:for-each select="$values">
			<tr>
				<xsl:if test="position() = 1 and $parentcounts = 0">
					<td>
						<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$kuup"/>
						</xsl:call-template>
					</td>
				</xsl:if>
				<td>
					<xsl:if test="urn:interpretationCode/@code='FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}narv{position()}" class="finding-openable obj-finding">
						<xsl:for-each select="urn:entryRelationship/urn:observation">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}narv{position()}" class="table-cell-cover"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}narv{position()}" type="checkbox" class="leid-checkbox opening-checkbox"/>
					<label for="check-leid-{$parentpos}narv{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>
	<!-- sub:template ObjektiivneLeidLuu:START -->
	<xsl:template name="ObjektiivneLeidLuu">
		<xsl:param name="parentpos"/>
		<xsl:param name="values"/>
		<xsl:param name="parentcounts"/>
		<xsl:param name="kuup"/>
		<xsl:param name="readKokku"/>
		<xsl:for-each select="$values">
			<tr>
				<xsl:if test="position() = 1 and $parentcounts = 0">
					<td>
						<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$kuup"/>
						</xsl:call-template>
					</td>
				</xsl:if>
				<td>
					<xsl:if test="urn:interpretationCode/@code='FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}luu{position()}" class="finding-openable obj-finding">
						<xsl:for-each select="urn:entryRelationship/urn:observation">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}luu{position()}" class="table-cell-cover"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}luu{position()}" type="checkbox" class="leid-checkbox opening-checkbox"/>
					<label for="check-leid-{$parentpos}luu{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>
	<!-- sub:template ObjektiivneLeidPsyh:START -->
	<xsl:template name="ObjektiivneLeidPsyh">
		<xsl:param name="parentpos"/>
		<xsl:param name="values"/>
		<xsl:param name="parentcounts"/>
		<xsl:param name="kuup"/>
		<xsl:param name="readKokku"/>
		<xsl:for-each select="$values">
			<tr>
				<xsl:if test="position() = 1 and $parentcounts = 0">
					<td>
						<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$kuup"/>
						</xsl:call-template>
					</td>
				</xsl:if>
				<td>
					<xsl:if test="urn:interpretationCode/@code='FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}psyh{position()}" class="finding-openable obj-finding ">
						<xsl:for-each select="urn:entryRelationship/urn:observation">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}psyh{position()}" class="table-cell-cover"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}psyh{position()}" type="checkbox" class="leid-checkbox opening-checkbox"/>
					<label for="check-leid-{$parentpos}psyh{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>

</xsl:stylesheet>