<?xml version="1.0" encoding="UTF-8"?>
<!--Stylesheet for analysis templates-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"  xmlns:urn="urn:hl7-org:v3"
                xmlns:msxsl="urn:schemas-microsoft-com:xslt" xmlns:exsl="http://exslt.org/common" extension-element-prefixes="exsl">

	<xsl:output method="html" version="4.0" encoding="UTF-8" omit-xml-declaration="yes" indent="yes" media-type="text/html"/>

	<xsl:strip-space elements="*" />
	
	<xsl:template match="@*|node()">
		<xsl:copy>
			<xsl:apply-templates select="@*|node()"/>
		</xsl:copy>
	</xsl:template>
	
	<xsl:template name="A">
		<div id="xml" style="display:none">
			<xsl:text disable-output-escaping="yes">&lt;!--</xsl:text>
			<xsl:apply-templates/>
			<xsl:text disable-output-escaping="yes">--&gt;</xsl:text>
		</div>
	</xsl:template>
	
	<xsl:template match="*[name()='text']">
		<text><xsl:value-of select="translate(., '&#xA0;', '')"/></text>
	</xsl:template>
	
	<xsl:template match="comment()"/>
	
	<xsl:template name="Analüüsid">
		<xsl:call-template name="A"/>
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
			<div id="analysis-block" class="data-block print-toggle">
				<a id="part-analyysid" class="bookmarklink"/>
				<hr/>
				<h2>Laboratoorsed uuringud</h2>
				<br/>
				<div class="analyseList">
					<table class="white-table analyse-table">
						<thead>
							<tr>
								<th class="analyse-date">Proovi kuupäev</th>
								<th class="analyse-name">Analüüs</th>
								<th class="analyse-result-1">Tulemus</th>
								<th class="analyse-unit">Ühik</th>
								<th class="analyse-reference">Ref.väärtus</th>
								<th class="analyse-result-date">Kinnitamise aeg</th>
							</tr>
						</thead>
						<tbody render-each="analyseGroup in Analyses.analyseGroupList">
							<tr>
								<td class="analyse-date" style="vertical-align:top;"><div style="margin-top:10px;">{analyseGroup.time.text}</div></td>
								<td colspan="5" style="padding:0px;">
									<table class="white-table inline-table analyse-table">
										<tbody render-each="analyse1 in analyseGroup.analyseList">
											<tr render-if="Analyses.show1(analyse1)" class="analyse-row-1">
												<td class="analyse-name">{analyse1.name}</td>
												<td class="analyse-result-1" render-each="result in analyse1.resultList">
													<div render-attr="class: valuesIf(!result.normal, 'analyse-not-normal')">{result.value}</div>
												</td>
												<td class="analyse-unit">{analyse1.unit}</td>
												<td class="analyse-reference">{analyse1.reference}</td>
												<td class="analyse-result-date">{analyse1.time.text}</td>
											</tr>
											<tr render-if="Analyses.show2(analyse1)" class="analyse-row-1">
												<td class="analyse-name">{analyse1.name}</td>
												<td colspan="2" class="analyse-result-2" render-each="result in analyse1.resultList">
													<div render-attr="class: valuesIf(!result.normal, 'analyse-not-normal')">{result.value}</div>
												</td>
												<td class="analyse-reference">{analyse1.reference}</td>
												<td class="analyse-result-date">{analyse1.time.text}</td>
											</tr>
											<tr render-if="Analyses.show3(analyse1)" class="analyse-row-1">
												<td class="analyse-name">{analyse1.name}</td>
												<td colspan="3" class="analyse-result-3" render-each="result in analyse1.resultList">
													<div render-attr="class: valuesIf(!result.normal, 'analyse-not-normal')">{result.value}</div>
												</td>
												<td class="analyse-result-date">{analyse1.time.text}</td>
											</tr>
											<tr render-if="analyse1.procedureText!= ''">
												<td class="analyse-name"/>
												<td colspan="4" class="analyse-remark">Analüüsi märkus: {analyse1.procedureText}</td>
											</tr>
											<tr render-if="analyse1.text != ''">
												<td class="analyse-name"></td>
												<td colspan="4" class="analyse-remark">Tulemuse tõlgendus:{analyse1.text}</td>
											</tr>
											<tr render-if="analyse1.remark != ''">
												<td class="analyse-name"></td>
												<td colspan="4" class="analyse-remark">Tulemuse märkus: {analyse1.remark}</td>
											</tr>
											<tr render-if="analyse1.analyseList.length > 0">
												<td colspan="5" style="padding:0px;">
													<table class="white-table inline-table analyse-table">
														<tbody render-each="analyse2 in analyse1.analyseList">
															<tr render-if="Analyses.show1(analyse2)" class="analyse-row-2">
																<td class="analyse-name"><div style="margin-left:25px;word-break:break-all;">{analyse2.name}</div></td>
																<td class="analyse-result-1" render-each="result in analyse2.resultList">
																	<div render-attr="class: valuesIf(!result.normal, 'analyse-not-normal', result.bold, 'analyse-bold')">{result.value}</div>
																</td>
																<td class="analyse-unit">{analyse2.unit}</td>
																<td class="analyse-reference">{analyse2.reference}</td>
																<td class="analyse-result-date">{analyse2.time.text}</td>
															</tr>
															<tr render-if="Analyses.show2(analyse2)" class="analyse-row-2">
																<td class="analyse-name"><div style="margin-left:25px;word-break:break-all;">{analyse2.name}</div></td>
																<td colspan="2" class="analyse-result-2" render-each="result in analyse2.resultList">
																	<div render-attr="class: valuesIf(!result.normal, 'analyse-not-normal', result.bold, 'analyse-bold')">{result.value}</div>
																</td>
																<td class="analyse-reference">{analyse2.reference}</td>
																<td class="analyse-result-date">{analyse2.time.text}</td>
															</tr>
															<tr render-if="Analyses.show3(analyse2)" class="analyse-row-2">
																<td class="analyse-name"><div style="margin-left:25px;word-break:break-all;">{analyse2.name}</div></td>
																<td colspan="3" class="analyse-result-3" render-each="result in analyse2.resultList">
																	<div render-attr="class: valuesIf(!result.normal, 'analyse-not-normal', result.bold, 'analyse-bold')">{result.value}</div>
																</td>
																<td class="analyse-result-date">{analyse2.time.text}</td>
															</tr>
															<tr render-if="analyse2.procedureText!= ''">
																<td class="analyse-name"/>
																<td colspan="3" class="analyse-remark">Analüüsi märkus: {analyse2.procedureText}</td>
															</tr>
															<tr render-if="analyse2.text != ''">
																<td class="analyse-name"></td>
																<td colspan="4" class="analyse-remark">Tulemuse tõlgendus: {analyse2.text}</td>
															</tr>
															<tr render-if="analyse2.remark != ''">
																<td class="analyse-name"></td>
																<td colspan="4" class="analyse-remark">Tulemuse märkus: {analyse2.remark}</td>
															</tr>
															<tr render-if="analyse2.analyseList.length > 0">
																<td colspan="5" style="padding:0px;">
																	<table class="white-table inline-table analyse-table">
																		<tbody render-each="analyse3 in analyse2.analyseList">
																			<tr render-if="Analyses.show1(analyse3)" class="analyse-row-3">
																				<td class="analyse-name"><div style="margin-left:50px;word-break:break-all;">{analyse3.name}</div></td>
																				<td render-attr="class: valuesIf(true, 'analyse-result-1', !analyse3.result.normal, 'analyse-not-normal')">{analyse3.result.value}</td>
																				<td class="analyse-unit">{analyse3.unit}</td>
																				<td class="analyse-reference">{analyse3.reference}</td>
																				<td class="analyse-result-date">{analyse3.time.text}</td>
																			</tr>
																			<tr render-if="Analyses.show2(analyse3)" class="analyse-row-3">
																				<td class="analyse-name"><div style="margin-left:50px;word-break:break-all;">{analyse3.name}</div></td>
																				<td colspan="2" render-attr="class: valuesIf(true, 'analyse-result-2', !analyse3.result.normal, 'analyse-not-normal')">{analyse3.result.value}</td>
																				<td class="analyse-reference">{analyse3.reference}</td>
																				<td class="analyse-result-date">{analyse3.time.text}</td>
																			</tr>
																			<tr render-if="Analyses.show3(analyse3)" class="analyse-row-3">
																				<td class="analyse-name"><div style="margin-left:50px;word-break:break-all;">{analyse3.name}</div></td>
																				<td colspan="3" render-attr="class: valuesIf(true, 'analyse-result-3', !analyse3.result.normal, 'analyse-not-normal')">{analyse3.result.value}</td>
																				<td class="analyse-result-date">{analyse3.time.text}</td>
																			</tr>
																			<tr render-if="analyse3.procedureText!= ''">
																				<td class="analyse-name"/>
																				<td colspan="4" class="analyse-remark">Analüüsi märkus: {analyse3.procedureText}</td>
																			</tr>
																			<tr render-if="analyse3.text != ''">
																				<td class="analyse-name"></td>
																				<td colspan="4" class="analyse-remark">Tulemuse tõlgendus: {analyse3.text}</td>
																			</tr>
																			<tr render-if="analyse3.remark != ''">
																				<td class="analyse-name"></td>
																				<td colspan="4" class="analyse-remark">Tulemuse märkus: {analyse3.remark}</td>
																			</tr>
																		</tbody>
																	</table>
																</td>
															</tr>
														</tbody>
													</table>
												</td>
											</tr>
										</tbody>
									</table>
								</td>
							</tr>
						</tbody>
					</table>
				</div>
			</div>
		</xsl:for-each>
	</xsl:template>

	<xsl:template name="AnalüüsidVana">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
			<div id="analysis-block" class="data-block">
				<a id="part-analyysid" class="bookmarklink"/>
				<hr/>
				<a id="analysis_show_ref_link" class="right hide-in-print top-margin">
					<b status_text="Näita Referentsväärtusi ja ühikuid;Peida referentsväärtused ja ühikud">Näita Referentsväärtusi ja ühikuid</b>
				</a>
				<h2>Analüüsid</h2>
				<!-- vajalik referentsvaartuse hoveriks -->
				<div class="sub-container">
					<div id="analysis-table-container" class="table-container">
						<table id="analysis-table" class="white-table">
							<xsl:variable name="procedures">
								<xsl:for-each select="urn:entry/urn:procedure">
									<xsl:sort select="urn:code/@code"/>
									<xsl:sort select="urn:entryRelationship/urn:observation/urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code/@code"/>
									<xsl:copy-of select="."/>
								</xsl:for-each>
							</xsl:variable>
							<xsl:variable name="allTimeList">
								<xsl:for-each select="urn:entry/urn:procedure/urn:entryRelationship/urn:observation/urn:entryRelationship/urn:observation/urn:effectiveTime">
									<xsl:sort select="@value"/>
									<xsl:copy-of select="."/>
								</xsl:for-each>
								<!--parandus 13.04.2017-->
								<xsl:for-each select="urn:entry/urn:procedure/urn:entryRelationship/urn:observation/urn:effectiveTime">
									<xsl:sort select="@value"/>
									<xsl:copy-of select="."/>
								</xsl:for-each>
							</xsl:variable>
							<xsl:choose>
								<xsl:when test="system-property('xsl:vendor') = 'Microsoft'">
									<xsl:call-template name="AnalüüsidSisuVana">
										<xsl:with-param name="procedureNodeList" select="msxsl:node-set($procedures)/node()"/>
										<xsl:with-param name="allTimeNodeList" select="msxsl:node-set($allTimeList)/node()"/>
									</xsl:call-template>
								</xsl:when>
								<xsl:otherwise>
									<xsl:call-template name="AnalüüsidSisuVana">
										<xsl:with-param name="procedureNodeList" select="exsl:node-set($procedures)/node()"/>
										<xsl:with-param name="allTimeNodeList" select="exsl:node-set($allTimeList)/node()"/>
									</xsl:call-template>
								</xsl:otherwise>
							</xsl:choose>
						</table>
						<!-- table_analysis_values lõpp -->
					</div>
				</div>
				<!-- div_analysis_values -->
			</div>
		</xsl:for-each>
	</xsl:template>

	<xsl:template name="AnalüüsidSisuVana">
		<xsl:param name="procedureNodeList"/>
		<xsl:param name="allTimeNodeList"/>
		<!-- checkboxid -->
		<thead>
			<tr>
				<td title="Vali kõik kuupäevad printimiseks">
					<input id="check-analysis-all-col" type="checkbox" class="analysis-checkbox"/>
					<label for="check-analysis-all-col" class="nonselectable"/>
				</td>
				<td/>
				<td/>
				<td/>
				<!-- $allTimeNodeList distinct -->
				<xsl:for-each select="$allTimeNodeList">
					<xsl:variable name="time" select="."/>
					<xsl:variable name="position" select="position() - 1"/>
					<xsl:if test="position() = 1 or (position() > 1 and $time/@value != $allTimeNodeList[$position]/@value)">
						<td title="Printimiseks märgista kast">
							<input id="check-analysis-col-{position()}" type="checkbox" class="analysis-col-checkbox analysis-checkbox"/>
							<label for="check-analysis-col-{position()}" class="nonselectable"/>
						</td>
					</xsl:if>
				</xsl:for-each>
			</tr>
			<!-- header -->
			<tr>
				<th title="Vali kõik analüüsid printimiseks">
					<input id="check-analysis-all-row" type="checkbox" class="analysis-row-checkbox analysis-checkbox"/>
					<label for="check-analysis-all-row" class="nonselectable"/>
				</th>
				<th>Analüüs</th>
				<th>Parameeter</th>
				<th>Referentsväärtus ja ühik</th>
				<xsl:for-each select="$allTimeNodeList">
					<xsl:variable name="time" select="."/>
					<xsl:variable name="position" select="position() - 1"/>
					<xsl:if test="position() = 1 or (position() > 1 and $time/@value != $allTimeNodeList[$position]/@value)">
						<th>
							Vastus (<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$time/@value"/>
						</xsl:call-template>)
						</th>
					</xsl:if>
				</xsl:for-each>
			</tr>
		</thead>
		<!-- väärtused -->
		<xsl:for-each select="$procedureNodeList">
			<xsl:variable name="procedure" select="."/>
			<xsl:for-each select="urn:entryRelationship/urn:observation">
				<xsl:variable name="param" select="."/>
				<xsl:variable name="spec">
					<xsl:value-of select="urn:referenceRange/urn:observationRange/urn:text"/>
					<xsl:for-each select="urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:desc">
						<xsl:text> </xsl:text>
						<xsl:value-of select="."/>
					</xsl:for-each>
				</xsl:variable>
				<tr>
					<td title="Printimiseks märgista kast" style="word-wrap:break-word">
						<input id="check-analysis-row-{position()}" type="checkbox" class="analysis-row-checkbox analysis-checkbox"/>
						<label for="check-analysis-row-{position()}" class="nonselectable"/>
					</td>
					<td style="text-align:left;word-wrap:break-word;" title="{urn:code/@displayName}">
						<section>
							<xsl:value-of select="$procedure/urn:code/@displayName"/>
						</section>
					</td>
					<td style="text-align:left;word-wrap:break-word;">
						<section>
							<xsl:choose>
								<xsl:when test="urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code/@displayName">
									<xsl:value-of select="urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code/@displayName"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:value-of select="urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code/@code"/>
								</xsl:otherwise>
							</xsl:choose>
						</section>
					</td>
					<td style="text-align:left;word-wrap:break-word;">
						<section>
							<xsl:value-of select="$spec"/>
						</section>
					</td>
					<xsl:for-each select="$allTimeNodeList">
						<xsl:variable name="time" select="."/>
						<xsl:variable name="position" select="position() - 1"/>
						<xsl:if test="position() = 1 or (position() > 1 and $time/@value != $allTimeNodeList[$position]/@value)">
							<td title="{$spec}">
								<xsl:value-of select="$param/urn:entryRelationship/urn:observation[urn:effectiveTime/@value = $time/@value]/urn:value"/>
								<!--parandus 13.04.2017-->
								<xsl:value-of select="$param[urn:effectiveTime/@value = $time/@value]/urn:value"/>
							</td>
						</xsl:if>
					</xsl:for-each>
				</tr>
			</xsl:for-each>
		</xsl:for-each>
	</xsl:template>

	<!-- tpl:START -->
	<xsl:template name="AnalüüsidVana2">
		<xsl:variable name="data" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']"/>
		<div id="analysis-block" class="data-block">
			<a id="part-analyysid" class="bookmarklink"/>
			<hr/>
			<h2>Analüüsid</h2>
			<fieldset id="set1" style="border: 0px;">
				<!-- vajalik referentsvaartuse hoveriks -->
				<div id="analysis-container">
					<table class="white-table">
						<thead>
							<tr>
								<xsl:for-each select="$data/urn:text/urn:table/urn:thead/urn:tr/urn:th">
									<th>
										<xsl:if test="position() > 3">
											<xsl:if test="position() != last()">
												<xsl:text>Vastus (</xsl:text>
											</xsl:if>
										</xsl:if>
										<xsl:value-of select="."/>
										<xsl:if test="position() > 3">
											<xsl:if test="position() != last()">
												<xsl:text>)</xsl:text>
											</xsl:if>
										</xsl:if>
									</th>
								</xsl:for-each>
							</tr>
						</thead>
						<xsl:for-each select="$data/urn:text/urn:table/urn:tbody/urn:tr">
							<tr>
								<xsl:for-each select="urn:td">
									<xsl:choose>
										<xsl:when test="@rowspan">
											<td rowspan="{@rowspan}">
												<xsl:value-of select="."/>
											</td>
										</xsl:when>
										<xsl:otherwise>
											<td>
												<xsl:choose>
													<xsl:when test="urn:list">
														<xsl:for-each select="urn:list/urn:item">
															<xsl:value-of select="."/>
															<br/>
														</xsl:for-each>
													</xsl:when>
													<xsl:otherwise>
														<xsl:value-of select="."/>
													</xsl:otherwise>
												</xsl:choose>
											</td>
										</xsl:otherwise>
									</xsl:choose>
								</xsl:for-each>
							</tr>
						</xsl:for-each>
					</table>
				</div>
			</fieldset>
		</div>
	</xsl:template>

	<xsl:template name="AllTimes">
		<xsl:variable name="data" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']"/>
		<!--
	<xsl:for-each select="$data/urn:entry[urn:procedure/urn:effectiveTime/@value[generate-id() = generate-id(key('TimeKey',.)[1])]]">
	-->
		<xsl:for-each select="$data/urn:entry[urn:procedure/urn:effectiveTime[generate-id(@value) = generate-id(key('TimeKey',@value)[1]/@value)]]">
			<xsl:sort select="urn:procedure/urn:effectiveTime/@value"/>
			<th title="{urn:procedure/urn:effectiveTime/@value}">Vastus (<xsl:call-template name="Kuupäev">
				<xsl:with-param name="kuupäev" select="urn:procedure/urn:effectiveTime/@value"/>
			</xsl:call-template>)
			</th>
		</xsl:for-each>
	</xsl:template>

	<xsl:template name="LaboriVäärtus">
		<xsl:param name="andmed"/>
		<xsl:param name="kuva"/>
		<xsl:choose>
			<xsl:when test="$andmed/@value">
				<xsl:value-of select="$andmed/@value"/>
			</xsl:when>
			<xsl:when test="$andmed/@displayName and $kuva='true'">
				<xsl:value-of select="$andmed/@displayName"/>
			</xsl:when>
			<xsl:when test="$andmed/@code">
				<xsl:value-of select="$andmed/@code"/>
			</xsl:when>
			<!-- lisa algus-->
			<xsl:when test="$andmed/urn:high/@value or $andmed/urn:low/@value">
				<xsl:if test="$andmed/urn:high/@value">
					<xsl:text> &lt;</xsl:text>
					<xsl:if test="$andmed/urn:numerator/urn:high/@inclusive='true'">
						<xsl:text>=</xsl:text>
					</xsl:if>
					<xsl:value-of select="$andmed/urn:high/@value"/>
				</xsl:if>
				<xsl:if test="$andmed/urn:low/@value">
					<xsl:text> &gt;</xsl:text>
					<xsl:if test="$andmed/urn:numerator/urn:low/@inclusive='true'">
						<xsl:text>=</xsl:text>
					</xsl:if>
					<xsl:value-of select="$andmed/urn:low/@value"/>
				</xsl:if>
			</xsl:when>
			<xsl:when test="$andmed/urn:numerator/@value and $andmed/urn:denominator/@value">
				<xsl:value-of select="$andmed/urn:numerator/@value"/>
				<xsl:text>:</xsl:text>
				<xsl:value-of select="$andmed/urn:denominator/@value"/>
			</xsl:when>
			<xsl:when test="$andmed/urn:numerator/urn:high/@value and $andmed/urn:denominator/urn:high/@value">
				<xsl:text>&lt;</xsl:text>
				<xsl:if test="$andmed/urn:numerator/urn:high/@inclusive='true'">
					<xsl:text>=</xsl:text>
				</xsl:if>
				<xsl:value-of select="$andmed/urn:numerator/urn:high/@value"/>
				<xsl:text>:</xsl:text>
				<xsl:value-of select="$andmed/urn:denominator/urn:high/@value"/>
			</xsl:when>
			<xsl:when test="$andmed/urn:numerator/urn:low/@value and $andmed/urn:denominator/urn:low/@value">
				<xsl:text>&gt;</xsl:text>
				<xsl:if test="$andmed/urn:numerator/urn:low/@inclusive='true'">
					<xsl:text>=</xsl:text>
				</xsl:if>
				<xsl:value-of select="$andmed/urn:numerator/urn:low/@value"/>
				<xsl:text>:</xsl:text>
				<xsl:value-of select="$andmed/urn:denominator/urn:low/@value"/>
			</xsl:when>
			<!-- lisa lõpp-->
			<xsl:otherwise>
				<xsl:value-of select="$andmed"/>
			</xsl:otherwise>
		</xsl:choose>
		<!--gerli-->
		<!--
		<xsl:for-each select="$andmed">
			<xsl:if test="../urn:interpretationCode/urn:originalText">
				<br/>
				<xsl:text>Tõlgendus: </xsl:text>
				<xsl:value-of select="../urn:interpretationCode/urn:originalText"/>
			</xsl:if>
		</xsl:for-each>
		-->
	</xsl:template>

	<xsl:template name="Referents">
		<xsl:param name="ref"/>
		<xsl:value-of select="$ref"/>
		<xsl:choose>
			<xsl:when test="$ref/urn:low/@value and $ref/urn:high/@value">
				<xsl:value-of select="$ref/urn:low/@value"/>
				<xsl:text> - </xsl:text>
				<xsl:value-of select="$ref/urn:high/@value"/>
			</xsl:when>
			<xsl:when test="$ref/urn:low/@value and not($ref/urn:high/@value) or $ref/urn:numerator/urn:low/@value and not($ref/urn:numerator/urn:high/@value)">
				<xsl:text> &gt;</xsl:text>
				<xsl:if test="$ref/urn:low/@inclusive='true' or $ref/urn:numerator/urn:high/@inclusive='true' or $ref/urn:numerator/urn:low/@inclusive='true' ">
					<xsl:text>=</xsl:text>
				</xsl:if>
				<xsl:if test="$ref/urn:low/@value">
					<xsl:value-of select="$ref/urn:low/@value"/>
				</xsl:if>
				<xsl:if test="$ref/urn:numerator/urn:low/@value and $ref/urn:denominator/urn:low/@value">
					<xsl:value-of select="$ref/urn:numerator/urn:low/@value"/>
					<xsl:text>:</xsl:text>
					<xsl:value-of select="$ref/urn:denominator/urn:low/@value"/>
				</xsl:if>
			</xsl:when>
			<xsl:when test="not($ref/urn:low/@value) and $ref/urn:high/@value or not($ref/urn:numerator/urn:low/@value) and $ref/urn:numerator/urn:high/@value">
				<xsl:text> &lt;</xsl:text>
				<xsl:if test="$ref/urn:high/@inclusive='true' or $ref/urn:numerator/urn:high/@inclusive='true' or $ref/urn:numerator/urn:low/@inclusive='true' ">
					<xsl:text>=</xsl:text>
				</xsl:if>
				<xsl:if test="$ref/urn:high/@value">
					<xsl:value-of select="$ref/urn:high/@value"/>
				</xsl:if>
				<xsl:if test="$ref/urn:numerator/urn:high/@value and $ref/urn:denominator/urn:high/@value">
					<xsl:value-of select="$ref/urn:numerator/urn:high/@value"/>
					<xsl:text>:</xsl:text>
					<xsl:value-of select="$ref/urn:denominator/urn:high/@value"/>
				</xsl:if>
			</xsl:when>
			<!-- Lisa algus -->
			<xsl:when test="$ref/urn:numerator/@value and $ref/urn:denominator/@value">
				<xsl:value-of select="$ref/urn:numerator/@value"/>
				<xsl:text>:</xsl:text>
				<xsl:value-of select="$ref/urn:denominator/@value"/>
			</xsl:when>
			<!-- Lisa lõpp -->
			<xsl:when test="$ref/@displayName">
				<xsl:value-of select="$ref/@displayName"/>
			</xsl:when>
		</xsl:choose>
		<xsl:text> </xsl:text>
		<xsl:value-of select="$ref/@unit"/>
	</xsl:template>

</xsl:stylesheet>