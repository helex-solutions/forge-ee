<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3" xmlns:ext="urn:hl7-EE-DL-Ext:v1" xmlns:epsos="urn:epsos-org:ep:medication" xmlns:exsl="http://exslt.org/common" extension-element-prefixes="exsl">
	<xsl:output method="html" version="4.0" encoding="UTF-8" omit-xml-declaration="yes" indent="yes" media-type="text/html"/>
	<xsl:include href="common/templates/tools-template.xsl"/>
	<xsl:include href="common/templates/analysis-template.xsl"/>
	<xsl:include href="common/templates/obj_leid-template.xsl"/>
	<xsl:include href="common/js/common.js.xsl"/>
	<xsl:include href="common/js/analysis.js.xsl"/>
	<xsl:include href="common/js/obj_leid.js.xsl"/>
	<xsl:include href="common/css/style.css.xsl"/>
	<xsl:include href="common/css/style_analysis.css.xsl"/>
	<xsl:include href="common/css/style_obj_leid.css.xsl"/>
	<xsl:include href="common/css/print_style.css.xsl"/>
	<xsl:include href="common/css/print_style_analysis.css.xsl"/>
	<xsl:include href="common/css/print_style_obj_leid.css.xsl"/>
	<xsl:key name="AnalysisKey" match="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']/urn:entry/urn:procedure/urn:code" use="@code"/>
	<xsl:key name="ParamKey" match="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']/urn:entry/urn:procedure/urn:entryRelationship/urn:observation[not(urn:code/@code = 'ANA')]/urn:code" use="@code"/>
	<xsl:key name="TimeKey" match="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']/urn:entry/urn:procedure/urn:effectiveTime" use="@value"/>
	<xsl:variable name="documentVersion" select="substring(/urn:ClinicalDocument/urn:templateId/@extension,string-length(/urn:ClinicalDocument/urn:templateId/@extension),1)"/>
	<xsl:decimal-format name="kmi" decimal-separator="." grouping-separator=" "/>
	<xsl:template name="root" match="/urn:ClinicalDocument">
		<xsl:call-template name="Saatekiri"/>
	</xsl:template>
	<xsl:template name="Saatekiri">
		<xsl:if test="system-property('xsl:vendor') = 'Microsoft'">
			<xsl:text disable-output-escaping="yes"><![CDATA[
          <!DOCTYPE html>
        ]]></xsl:text>
		</xsl:if>
		<html>
			<head>
				<xsl:choose>
					<xsl:when test="urn:code/@code ='63.3'">
						<title>Saatekiri ambulatoorsele vastuvõtule</title>
					</xsl:when>
					<xsl:when test="urn:code/@code ='63.9'">
						<title>Saatekiri e-konsultatsioonile</title>
					</xsl:when>
					<xsl:when test="urn:code/@code ='63.4'">
						<title>Saatekiri õendusabiteenusele</title>
					</xsl:when>
					<xsl:when test="urn:code/@code ='63.1'">
						<title>Saatekiri haiglaravile</title>
					</xsl:when>
					<xsl:when test="urn:code/@code ='63.10'">
						<title>Kutse vaktsineerimisele</title>
					</xsl:when>
					<xsl:otherwise>
						<title>Saatekiri</title>
					</xsl:otherwise>
				</xsl:choose>
				<meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
				<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
				<style type="text/css">
					<xsl:call-template name="style.css"/>
					<xsl:call-template name="style_analysis.css"/>
					<xsl:call-template name="style_obj_leid.css"/>
				</style>
				<style type="text/css" media="print">
					<xsl:call-template name="print_style.css"/>
					<xsl:call-template name="print_style_analysis.css"/>
					<xsl:call-template name="print_style_obj_leid.css"/>
				</style>
				<script type="text/javascript">
					<xsl:call-template name="common.js"/>
					<xsl:call-template name="analysis.js"/>
					<xsl:call-template name="obj_leid.js"/>
					<xsl:text disable-output-escaping="yes"><![CDATA[

					/*amb epikriisi näita kõik lingi script:ALGUS*/
					$(document).ready(function() {
						$('#show-all-hidden-link').on( "click", function(){
								$text = $('#show-all-hidden-link b').attr('status_text').split(';');
								if($('#show-all-hidden-link b').text() == $text[0]){
									$('#show-all-hidden-link b').text($text[1]);
									$( "#print-version-all" ).removeClass( "hide-in-browser");
									$( ".show-in-print" ).css( "display", "block" );

									$( ".show-cell-in-print" ).css( "display", "table-cell" );
									$('.regular-checkbox').prop('checked' , true);
									$( ".toggle-link" ).each(function( index ) {
									  $text = $(this).attr('status_text').split(';');
									  $(this).text($text[1]);
									});
									$('#analysis-table td:nth-child(4),#analysis-table th:nth-child(4)').css('display', 'table-cell');
									//$('#analysis-table-container').css('width', '525px');
									//$('#analysis-table-container').css('margin-left', '500px');
									//ajust_table_cells();
									show_find();

								}else{
								$('#show-all-hidden-link b').text($text[0]);
									$( "#print-version-all" ).addClass( "hide-in-browser");
									$( ".show-in-print" ).css( "display", "none" );
									$( ".show-cell-in-print" ).css( "display", "none" );
									$('.regular-checkbox').prop('checked', false);

									$( ".toggle-link" ).each(function( index ) {
									  $text = $(this).attr('status_text').split(';');
									  $(this).text($text[0]);
									});
									$('#analysis-table td:nth-child(4),#analysis-table th:nth-child(4)').css('display', 'none');
									//$('#analysis-table-container').css('width', '698px');
									//$('#analysis-table-container').css('margin-left', '327px');
									//ajust_table_cells();
									hide_find();
								}
						});
					});
					/*amb epikriisi näita kõik lingi script:LÕPP*/

					]]></xsl:text>
				</script>
			</head>
			<body>
				<div id="whole-Page-Wrapper">
					<!-- sidebar and print menu -->
					<xsl:call-template name="Print"/>
					<!-- content -->
					<div id="main-container">
						<!-- päis-->
						<xsl:call-template name="PrintPäis"/>
						<xsl:call-template name="Päis"/>
						<xsl:call-template name="Suunamine"/>
						<xsl:call-template name="KliinilineDiagnoos"/>
						<xsl:call-template name="Anamnees"/>
						<xsl:call-template name="ObjektiivneLeid"/>
						<xsl:if test="/urn:ClinicalDocument/urn:code/@code!='63.4'">
							<xsl:call-template name="Ohutegurid"/>
						</xsl:if>
						<xsl:call-template name="Terviseseisund"/>
						<xsl:call-template name="Oendusabiteenus"/>
						<xsl:call-template name="UuringudJaProtseduurid"/>
						<xsl:call-template name="Operatsioonid"/>
						<xsl:call-template name="Koloskoopia"/>
						<xsl:call-template name="RadioloogiaUuringud"/>
						<xsl:call-template name="PatoloogiaUuringud"/>
						<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
							<xsl:choose>
								<xsl:when test="$documentVersion &lt; 3">
									<xsl:call-template name="AnalüüsidVana2"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:call-template name="Analüüsid"/>
								</xsl:otherwise>
							</xsl:choose>
						</xsl:if>
						<xsl:call-template name="Märkused"/>
						<xsl:call-template name="Raviarst"/>
						<xsl:if test="number($documentVersion) &lt; 3">
							<xsl:call-template name="Suunaja"/>
						</xsl:if>
						<xsl:call-template name="Patsient"/>
						<xsl:call-template name="DokumendiAndmed"/>
						<!-- /main-container -->
					</div>
					<!-- /whole-Page-Wrapper -->
				</div>
			</body>
		</html>
	</xsl:template>
	<!-- TEMPLATES -->
	<!-- tpl:Print -->
	<xsl:template name="Print">
		<div id="side-bar" class="hide-in-print">
			<div id="menu-list-container">
				<ul id="menu-list">
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR'] or urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR_SERVICE'] or urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR_PURPOSE']">
						<li>
							<a href="#part-suunamine">
								<div class="icon-container"/>
								<span class="menu-text">Suunamine</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DGN']">
						<li>
							<a href="#part-diagnoos">
								<div class="icon-container"/>
								<span class="menu-text">Diagnoos</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANAM']">
						<li>
							<a href="#part-anamnees">
								<div class="icon-container"/>
								<span class="menu-text">Anamnees</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='OBJFIND']">
						<li>
							<a href="#part-leid">
								<div class="icon-container"/>
								<span class="menu-text">Objektiivne leid</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RISK_FACTOR'] and /urn:ClinicalDocument/urn:code/@code!='63.4'">
						<li>
							<a href="#part-riskfactors">
								<div class="icon-container"/>
								<span class="menu-text">Ohutegurid</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='HEALTHSTATE']">
						<li>
							<a href="#part-healthstate">
								<div class="icon-container"/>
								<span class="menu-text">Terviseseisund</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='440612004']">
						<li>
							<a href="#part-nursing">
								<div class="icon-container"/>
								<span class="menu-text">Õendusabiteenuse vajadus</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PROC']">
						<li>
							<a href="#part-uuringud">
								<div class="icon-container"/>
								<span class="menu-text">Uuringud</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='SUR']">
						<li>
							<a href="#part-operatsioonid">
								<div class="icon-container"/>
								<span class="menu-text">Operatsioonid</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section/urn:component/urn:section[urn:code/@code='KOLO']">
						<li>
							<a href="#part-koloskoopiauuringud">
								<div class="icon-container"/>
								<span class="menu-text">Koloskoopia uuringud</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RG_PROC']">
						<li>
							<a href="#part-radioloogiauuringud">
								<div class="icon-container"/>
								<span class="menu-text">Radioloogilised uuringud</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PAT_PROC']">
						<li>
							<a href="#part-patoloogiauuringud">
								<div class="icon-container"/>
								<span class="menu-text">Patoloogia uuringud</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
						<li>
							<a href="#part-analyysid">
								<div class="icon-container"/>
								<span class="menu-text">Analüüsid</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='INFO']">
						<li>
							<a href="#part-markused">
								<div class="icon-container"/>
								<span class="menu-text">Märkused</span>
							</a>
						</li>
					</xsl:if>
				</ul>
			</div>
			<div id="side-bar-footer" class="hide_in_print">
				<img class="menu-image pointer-image" onclick="showPrintOptions()" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo4RjZBMkNEMURDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo4RjZBMkNEMERDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6NDYzQkM0QjUzRTIwNjgxMTgwODNBNjg4RTQ3RDA1ODAiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3JpcHRpb24+IDwvcmRmOlJERj4gPC94OnhtcG1ldGE+IDw/eHBhY2tldCBlbmQ9InIiPz7tajjzAAAJ40lEQVR42sSZf2wT1x3Av8/3w3dnx3ZwDCRhjRNIYEAJKwiYylTaP1qQoC1QUCkbY6DRdmvL6ChsbegqlWrqxCCDVa1QoRrSqioqG9Ooyti0jm0aRWKjTE1bGiBdO0ICIcSOY5/tu3v7vndnJxDbcZzQPeWbO9+9e9/Pfe/7vu973yOweRf8Pxtt/uGIrxFHp5LgH6nDzd24swD3p+FB/E08uPWjRIDSftxexO05RDwJFN7D/Yu4X7JWsUTQAMp3UNaBS5gNLhdwIUyI04eZkYFTP0JWAbUWgmVtRAGwzA/w2CGUN7BX78gJinYPDutFuB8TQXiSEqEMRLxngYlgb0kG3gFn1qQoDJSimAaKaW8NAwg1+6hp7sPzP6V7tsTGGJowmJVEFPdRQawEUcJnJIO9lWzoIcBZr70JHKGNtCMpviWmcZkaxpN09w8OjwE0t66CUK+AIG0AGUElBfiWw6J1XYINmnWNzKXEhs2yUxua30DG2gieQvC0bm/N9H68qc1odb0QtKuwdUmASNIfQVY2gIpzSy0D0HCraAiO8JLbcQ9xwMoZyYBnhJ3P9GXXsevZOJozLhtfVjahvj+Rp/eUlwDNlQRdknyCyspCPqDmxYEdWOYaWQuTEc6izE0I9jhsPDYuH98DqO9Oppc83RwcATQHVkTZfcySlVm2hT2jhy0K3taFem9n+hFcLSLkcZcAQZZ+YUjyXFAcV5AGwWJ7cLwbHprgBpk9ccgfcVlv9F5ImBR+eyUFR64k88MTaSBs4pUYW+ZKBF7FH+sLW5pdLEgrTdG9icPmAGZtAtVhmkcAxTKgP5GApK7nFHZOxT4zvCJsC6uwAm+0oOWZHqaP61YhLUjfJs/88qEClmbAgk9WlP0pGZ+KW80JzJqJYUs3THjl7H/gxOUoSHlmhoGR4r5J5bD+q9Xwj47rsLW+kits6UoOD84iDYZJtPZ+snXvcbrrqehN0PbsVhW1KSHI4ziwmBs405+5RELzgV4VBJ3md5CkYnAXaW67Dt2JJGxtrOXqWjqHA3dz6LRplqsKbcIz2250D+4WYsAUxSfsUCY7KxwpEBAJSNlFRcgjLuyDgltaUQkHO5Kw5/R5eKzaDY9UKsW5CvIwLnSTwCBL21b2e7XHIwT9Qh4e2MhYlg6f9FDsU6FIsL3OA301YTATcTDQvTbfpkDEsOCdq6n84IwDeVJGWvV76aN49GXb0s5dCRJOvsxKl9ctgEeMCQjhKjLideoG/Ls7Cg2yBXM0CnPKVeiKp/B6AosDLvAKpLC1GQ9yCZL82ICl7ZO1PWkrDB4HuEBbheFu6SQFLyNFJZenoyb86+8XcF6Z/DdOL5jiU+HgPdNhQVCFTWjofZ/rkM43mAPe06+HyfZX6+jLj1/k0LWh8hXtbF4MziVyBXU8vMhPQEU/TZlWcUk+rnQmWzQGjWkKBsJTHsfne13wK7T2NYPmtzbjQnDkXI5Hf+5iB92yfG/WLQo006KY16QzuRukrRGsfoPHGbSvp9OQxjS1YHOszTm5e+Ak1Ck02Oll7uVZRQdeGpKhsUyE+jL7vITH1tb44G7DxZ9AsQ0XR/C7KCiCbaBJXgWa6iVo7bfg9zgpe262RIYJ+ycssyELHUlbFUCcJD5H2zTJDd+qujENYBNpbrky6ndEvyzCPUEmADM9LnimLZ7jSdnLe9QwQk70QEub1D2QwA9t870EvozW6BUKRBKHMxM9EhaVCsVltmxn/JhSekuA2ZNLGWbBeYGcYnZx0WTRiHP/yJ+/Wgh7qPULONnRA7LgGjNYFoUaQ37YOKsGxILBn3OajqUBw7NkxC0nZue8SYLQAB/qBP4pBYtaCYtumBFByoZ3EVIw+qiimLahUX9Ik2NXY6bCYQq4iezGiWdgBNEECKtCNmcu9RYu6SZ81G9iFmoUfqdwjIScccc9KFR5lCsfxWIVRSwV/P/yoACrqz2jNvKxrjg0tZvAH2MRuhmnY2kKdX7tE+jsm16sMiOpox4N3m3vgnM9sWF88aZrEXCiR4HVU6vBSiUHmWLYzAvqy70fO9AWLKoZf3z/x5dX5HMP4riVYQ0oZnKsMw4no9YIfZxAZW8cHqy3+ORmv3XH0nnv3ambfOMrFcdtaLxgzYyaoy+83xb7tN/w5nrXjaQMEJB6fa0fFiYJNDrrjFrmG3bpz9U02eLmnRcqg5+o+NglDTRRhM54nnIHGrYhoMXWzgwftaMZZl/k+TcuLa4JtdoFlaFW+017NyRxdk/3ueF+XM5rvHJ2sJJexPE6ljCNVyVYhuPNCbhxebfg8Pmu3FZGWRIOfYi//utY2q72bGoMv3bgk445/TmKksejBCJ/aYWF1eV8jJkVPpg6zjuK+q795tMeifO4z57imSsR+HMcn1rAN6Q7vkMb350Vfm0gn2YUCD0j5H97Tf3E514/1zVlSHpaFoBTOOCptl7ug+sw+W0oLx3acqbOme4+2H0+Yt8FK1cEAjl82YQ1Uyd+hnyHBxY7Do0usuNg7Nn5DXsDkiv3+49WhoGyGqUKZNV26nRp3gGZRFRk74A4Hh+3LJCzL+P50fz6vbgbu9HSzEWMFNQGPAd2LpjyzSf+9um8Qi8DbKq6RRc8OjkAy9JkRKkps7JPoLi6CUCGCXGMa+edDWcnB7wHb6p7OGVYVi/ecSBOX9y47a8dvW+2XOyuygfdlzZ5OaDSLcAkhZTgHhSu6ym4njTy1/Wxz/La0OXvf62OlQ76c5R6naomqzXgq1H39oe33/X2+8+2RpK+nOC9VwF6rpYcPbL5hG8cQEVlTuAZASV6YuX8nwVV+aU8FSbH2iarF+uAHZuP3j936r2/O72qLZr0DgEPhGy5JV+OcOXzuWNHl805jBy7hqma2hMS0ikgTa8nw35ty3sr5h2ZHfRE4Bbl0LmAmT6ml+nHI8nhS708kjBrJ1k0iVR7le+dWDnv1w+Eg523HBzHXzU51MH0Mb38y1hx9WlqT2/2WSGZYBOzzyeLW44svaN5/6JprUFZSI05PI7HxmXjtyyZvZvpY3O9hG8uzsRkX69Ybc+tAt2x9q5rempL08m22YfOdVXHDVMcVWEdYTVRMNZNnXBp59frPwgq8h48emKUH4rsAjsIUrYQSF9Yp+GJR7riydX7zn5e23LhysS23rh3RPBsomHys3ry+M6nGmvax2tyCx59EyU+Rp/kBmoOHN75ukWfX4vLIyxGua/1WmzmO59dDZzqivouRBPapZiuxA1LiJuWqAkuQxNdJvqoXudT4gsm+KNLaip6b68oY8nPH1DeHbzS3YrviE55SrzhGyJ97mEWaO9AYS8Rt6Gw32yd1xzrJVAuo3yB0opyhrz0VkfmWyJ9cUMJWeKXFc7GsP1PgAEAR7e1JkBGtusAAAAASUVORK5CYII=" alt="prindi"/>
				<span class="menu-text">Print</span>
			</div>
		</div>
		<div id="print-select">
			<a href="javascript:showPrintOptions()" class="print-close-btn">X</a>
			<table id="print-table">
				<tr>
					<th>Milliseid andmeid soovid printida:</th>
				</tr>
				<tr>
					<td>
						<input type="checkbox" class="print-checkbox" id="print-all" onChange="checkOptions('all')" value="All" checked="checked"/>
						<label for="print-all" class="nonselectable"/>
						Kõik
					</td>
				</tr>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DGN']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-diagnosis" onChange="checkOptions('diagnosis')" checked="checked" value="diagnosis"/>
							<label for="print-diagnosis" class="nonselectable"/>
							Diagnoos
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANAM']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-anamnees" onChange="checkOptions('anamnees')" checked="checked" value="anamnees"/>
							<label for="print-anamnees" class="nonselectable"/>
							Anamnees
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='OBJFIND']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-finding" onChange="checkOptions('finding')" checked="checked" value="finding"/>
							<label for="print-finding" class="nonselectable"/>
							Objektiivne leid
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RISK_FACTOR'] and /urn:ClinicalDocument/urn:code/@code!='63.4'">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-riskfactors" onChange="checkOptions('riskfactors')" checked="checked" value="riskfactors"/>
							<label for="print-riskfactors" class="nonselectable"/>
							Ohutegurid
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='HEALTHSTATE']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-healthstate" onChange="checkOptions('healthstate')" checked="checked" value="healthstate"/>
							<label for="print-healthstate" class="nonselectable"/>
							Patsiendi terviseseisundi ülevaade
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='440612004']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-nursing" onChange="checkOptions('nursing')" checked="checked" value="nursing"/>
							<label for="print-nursing" class="nonselectable"/>
							Hinnang õendusabiteenuse vajadusele
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PROC']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-procedures" onChange="checkOptions('procedures')" checked="checked" value="procedures"/>
							<label for="print-procedures" class="nonselectable"/>
							Uuringud ja protseduurid
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='SUR']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-operations" onChange="checkOptions('operations')" checked="checked" value="operations"/>
							<label for="print-operations" class="nonselectable"/>
							Operatsioonid
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section/urn:component/urn:section[urn:code/@code='KOLO']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-colposcopia" onChange="checkOptions('colposcopia')" checked="checked" value="colposcopia"/>
							<label for="print-colposcopia" class="nonselectable"/>
							Koloskoopia uuringud
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RG_PROC']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-radiology" onChange="checkOptions('radiology')" checked="checked" value="radiology"/>
							<label for="print-radiology" class="nonselectable"/>
							Radioloogilised uuringud
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PAT_PROC']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-patology" onChange="checkOptions('patology')" checked="checked" value="patology"/>
							<label for="print-patology" class="nonselectable"/>
							Patoloogia uuringud
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-analysis" onChange="checkOptions('analysis')" checked="checked" value="analysis"/>
							<label for="print-analysis" class="nonselectable"/>
							Analüüsid
						</td>
					</tr>
				</xsl:if>
				<tr>
					<td class="table-text-center">
						<img class="pointer-image" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo4RjZBMkNEMURDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo4RjZBMkNEMERDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6NDYzQkM0QjUzRTIwNjgxMTgwODNBNjg4RTQ3RDA1ODAiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3JpcHRpb24+IDwvcmRmOlJERj4gPC94OnhtcG1ldGE+IDw/eHBhY2tldCBlbmQ9InIiPz7tajjzAAAJ40lEQVR42sSZf2wT1x3Av8/3w3dnx3ZwDCRhjRNIYEAJKwiYylTaP1qQoC1QUCkbY6DRdmvL6ChsbegqlWrqxCCDVa1QoRrSqioqG9Ooyti0jm0aRWKjTE1bGiBdO0ICIcSOY5/tu3v7vndnJxDbcZzQPeWbO9+9e9/Pfe/7vu973yOweRf8Pxtt/uGIrxFHp5LgH6nDzd24swD3p+FB/E08uPWjRIDSftxexO05RDwJFN7D/Yu4X7JWsUTQAMp3UNaBS5gNLhdwIUyI04eZkYFTP0JWAbUWgmVtRAGwzA/w2CGUN7BX78gJinYPDutFuB8TQXiSEqEMRLxngYlgb0kG3gFn1qQoDJSimAaKaW8NAwg1+6hp7sPzP6V7tsTGGJowmJVEFPdRQawEUcJnJIO9lWzoIcBZr70JHKGNtCMpviWmcZkaxpN09w8OjwE0t66CUK+AIG0AGUElBfiWw6J1XYINmnWNzKXEhs2yUxua30DG2gieQvC0bm/N9H68qc1odb0QtKuwdUmASNIfQVY2gIpzSy0D0HCraAiO8JLbcQ9xwMoZyYBnhJ3P9GXXsevZOJozLhtfVjahvj+Rp/eUlwDNlQRdknyCyspCPqDmxYEdWOYaWQuTEc6izE0I9jhsPDYuH98DqO9Oppc83RwcATQHVkTZfcySlVm2hT2jhy0K3taFem9n+hFcLSLkcZcAQZZ+YUjyXFAcV5AGwWJ7cLwbHprgBpk9ccgfcVlv9F5ImBR+eyUFR64k88MTaSBs4pUYW+ZKBF7FH+sLW5pdLEgrTdG9icPmAGZtAtVhmkcAxTKgP5GApK7nFHZOxT4zvCJsC6uwAm+0oOWZHqaP61YhLUjfJs/88qEClmbAgk9WlP0pGZ+KW80JzJqJYUs3THjl7H/gxOUoSHlmhoGR4r5J5bD+q9Xwj47rsLW+kits6UoOD84iDYZJtPZ+snXvcbrrqehN0PbsVhW1KSHI4ziwmBs405+5RELzgV4VBJ3md5CkYnAXaW67Dt2JJGxtrOXqWjqHA3dz6LRplqsKbcIz2250D+4WYsAUxSfsUCY7KxwpEBAJSNlFRcgjLuyDgltaUQkHO5Kw5/R5eKzaDY9UKsW5CvIwLnSTwCBL21b2e7XHIwT9Qh4e2MhYlg6f9FDsU6FIsL3OA301YTATcTDQvTbfpkDEsOCdq6n84IwDeVJGWvV76aN49GXb0s5dCRJOvsxKl9ctgEeMCQjhKjLideoG/Ls7Cg2yBXM0CnPKVeiKp/B6AosDLvAKpLC1GQ9yCZL82ICl7ZO1PWkrDB4HuEBbheFu6SQFLyNFJZenoyb86+8XcF6Z/DdOL5jiU+HgPdNhQVCFTWjofZ/rkM43mAPe06+HyfZX6+jLj1/k0LWh8hXtbF4MziVyBXU8vMhPQEU/TZlWcUk+rnQmWzQGjWkKBsJTHsfne13wK7T2NYPmtzbjQnDkXI5Hf+5iB92yfG/WLQo006KY16QzuRukrRGsfoPHGbSvp9OQxjS1YHOszTm5e+Ak1Ck02Oll7uVZRQdeGpKhsUyE+jL7vITH1tb44G7DxZ9AsQ0XR/C7KCiCbaBJXgWa6iVo7bfg9zgpe262RIYJ+ycssyELHUlbFUCcJD5H2zTJDd+qujENYBNpbrky6ndEvyzCPUEmADM9LnimLZ7jSdnLe9QwQk70QEub1D2QwA9t870EvozW6BUKRBKHMxM9EhaVCsVltmxn/JhSekuA2ZNLGWbBeYGcYnZx0WTRiHP/yJ+/Wgh7qPULONnRA7LgGjNYFoUaQ37YOKsGxILBn3OajqUBw7NkxC0nZue8SYLQAB/qBP4pBYtaCYtumBFByoZ3EVIw+qiimLahUX9Ik2NXY6bCYQq4iezGiWdgBNEECKtCNmcu9RYu6SZ81G9iFmoUfqdwjIScccc9KFR5lCsfxWIVRSwV/P/yoACrqz2jNvKxrjg0tZvAH2MRuhmnY2kKdX7tE+jsm16sMiOpox4N3m3vgnM9sWF88aZrEXCiR4HVU6vBSiUHmWLYzAvqy70fO9AWLKoZf3z/x5dX5HMP4riVYQ0oZnKsMw4no9YIfZxAZW8cHqy3+ORmv3XH0nnv3ambfOMrFcdtaLxgzYyaoy+83xb7tN/w5nrXjaQMEJB6fa0fFiYJNDrrjFrmG3bpz9U02eLmnRcqg5+o+NglDTRRhM54nnIHGrYhoMXWzgwftaMZZl/k+TcuLa4JtdoFlaFW+017NyRxdk/3ueF+XM5rvHJ2sJJexPE6ljCNVyVYhuPNCbhxebfg8Pmu3FZGWRIOfYi//utY2q72bGoMv3bgk445/TmKksejBCJ/aYWF1eV8jJkVPpg6zjuK+q795tMeifO4z57imSsR+HMcn1rAN6Q7vkMb350Vfm0gn2YUCD0j5H97Tf3E514/1zVlSHpaFoBTOOCptl7ug+sw+W0oLx3acqbOme4+2H0+Yt8FK1cEAjl82YQ1Uyd+hnyHBxY7Do0usuNg7Nn5DXsDkiv3+49WhoGyGqUKZNV26nRp3gGZRFRk74A4Hh+3LJCzL+P50fz6vbgbu9HSzEWMFNQGPAd2LpjyzSf+9um8Qi8DbKq6RRc8OjkAy9JkRKkps7JPoLi6CUCGCXGMa+edDWcnB7wHb6p7OGVYVi/ecSBOX9y47a8dvW+2XOyuygfdlzZ5OaDSLcAkhZTgHhSu6ym4njTy1/Wxz/La0OXvf62OlQ76c5R6naomqzXgq1H39oe33/X2+8+2RpK+nOC9VwF6rpYcPbL5hG8cQEVlTuAZASV6YuX8nwVV+aU8FSbH2iarF+uAHZuP3j936r2/O72qLZr0DgEPhGy5JV+OcOXzuWNHl805jBy7hqma2hMS0ikgTa8nw35ty3sr5h2ZHfRE4Bbl0LmAmT6ml+nHI8nhS708kjBrJ1k0iVR7le+dWDnv1w+Eg523HBzHXzU51MH0Mb38y1hx9WlqT2/2WSGZYBOzzyeLW44svaN5/6JprUFZSI05PI7HxmXjtyyZvZvpY3O9hG8uzsRkX69Ybc+tAt2x9q5rempL08m22YfOdVXHDVMcVWEdYTVRMNZNnXBp59frPwgq8h48emKUH4rsAjsIUrYQSF9Yp+GJR7riydX7zn5e23LhysS23rh3RPBsomHys3ry+M6nGmvax2tyCx59EyU+Rp/kBmoOHN75ukWfX4vLIyxGua/1WmzmO59dDZzqivouRBPapZiuxA1LiJuWqAkuQxNdJvqoXudT4gsm+KNLaip6b68oY8nPH1DeHbzS3YrviE55SrzhGyJ97mEWaO9AYS8Rt6Gw32yd1xzrJVAuo3yB0opyhrz0VkfmWyJ9cUMJWeKXFc7GsP1PgAEAR7e1JkBGtusAAAAASUVORK5CYII=" alt="prindi" onclick="printpage()"/>
					</td>
				</tr>
			</table>
		</div>
	</xsl:template>
	<!-- /tpl:Print -->
	<!--gerli muutis-->
	<!-- tpl:PrintPäis -->
	<xsl:template name="PrintPäis">
		<div id="print-version-all" class="data-block show-version hide-in-browser">
			<p>
				<xsl:for-each select="urn:setId">
					<b>Haigusjuhtumi nr <xsl:value-of select="@extension"/>. </b>
				</xsl:for-each>
				<xsl:value-of select="urn:code/@displayName"/> nr <xsl:value-of select="urn:id/@extension"/> versioon <xsl:value-of select="urn:versionNumber/@value"/>
			</p>
			<hr/>
		</div>
		<div id="print-version-part" class="data-block show-only-in-print">
			<p>
				<xsl:for-each select="urn:setId">
					<b>Haigusjuhtumi nr <xsl:value-of select="@extension"/>. </b>
				</xsl:for-each>
				Väljavõte: <xsl:value-of select="urn:code/@displayName"/> nr <xsl:value-of select="urn:id/@extension"/> versioon <xsl:value-of select="urn:versionNumber/@value"/>.
			</p>
			<hr/>
		</div>
	</xsl:template>
	<!-- /tpl:PrintPäis -->
	<!-- tpl:Päis -->
	<!--gerli muutis-->
	<xsl:template name="Päis">
		<xsl:variable name="encompassing" select="urn:componentOf/urn:encompassingEncounter"/>
		<xsl:variable name="encounter" select="$encompassing/ext:encounter"/>
		<xsl:variable name="patientRole" select="urn:recordTarget/urn:patientRole"/>
		<!-- Patsient -->
		<div class="data-block">
			<table id="top-small-table" class="right small-table">
				<xsl:for-each select="urn:componentOf/urn:encompassingEncounter/urn:code">
					<tr>
						<td>
							<b>Haigusjuhtumi liik: </b>
							<xsl:value-of select="@displayName"/>
						</td>
					</tr>
				</xsl:for-each>
				<xsl:for-each select="urn:code">
					<tr>
						<td>
							<b>Dokumendi tüüp: </b>
							<xsl:value-of select="@displayName"/>
						</td>
					</tr>
				</xsl:for-each>
			</table>
			<h1>
				<xsl:call-template name="Nimi">
					<xsl:with-param name="nimi" select="$patientRole/urn:patient/urn:name"/>
				</xsl:call-template>
			</h1>
			<h2 class="code">
				<xsl:value-of select="$patientRole/urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.2.')]/@extension"/>
			</h2>
			<!-- Siim Sünni aeg ja sugu on sisse kuvatus dokumendi lõpus.
			<xsl:for-each select="urn:recordTarget/urn:patientRole/urn:patient">
				<table style="font-size: 12px;line-height: 17px;">
					<xsl:for-each select="urn:administrativeGenderCode">
						<tr>
							<td>
								<b>Sugu: </b>
								<span>
									<xsl:value-of select="@displayName"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:birthTime">
						<tr>
							<td>
								<b>Sünniaeg: </b>
								<span>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="@value"/>
									</xsl:call-template>
								</span>
							</td>
						</tr>
						<br/>
						<br/>
					</xsl:for-each>
				</table>
			</xsl:for-each>
			-->
			<xsl:choose>
				<xsl:when test="$documentVersion &lt; 3 and not(urn:code[starts-with(@code, '63.8')])and not(urn:code[starts-with(@code, '63.10')])">
					<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:entry/urn:encounter/urn:effectiveTime">
						<h2>Vastuvõtu aeg
							<span class="blue-text">
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="@value"/>
								</xsl:call-template>
							</span>
						</h2>
					</xsl:for-each>
				</xsl:when>
				<xsl:otherwise>
					<xsl:for-each select="urn:documentationOf/urn:serviceEvent/urn:effectiveTime">
						<h2>Kehtiv alates
							<span class="blue-text">
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:low/@value"/>
								</xsl:call-template>
							</span>
							kuni
							<span class="blue-text">
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:high/@value"/>
								</xsl:call-template>
							</span>
						</h2>
					</xsl:for-each>
				</xsl:otherwise>
			</xsl:choose>
			<a id="show-all-hidden-link" class="right hide-in-print">
				<b class="toggle-link" status_text="Näita kõiki andmeid;Tagasi lühivaatesse">Näita kõiki andmeid</b>
			</a>
			<!-- /Patient data -->
		</div>
	</xsl:template>
	<!-- /xsl:template:Päis -->
	<xsl:template name="Suunamine">
		<div class="data-block print-toggle">
			<a id="part-suunamine" class="bookmarklink"/>
			<hr/>
			<h2 class="mainheader">Suunamine
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:entry/urn:encounter/urn:priorityCode[@code='S']">
					<span class="red-color">
						<b>CITO!</b>
					</span>
					<br/>
					<br/>
				</xsl:if>
			</h2>
			<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:entry/urn:encounter/urn:priorityCode/urn:originalText">
				<span>
					<b>Prioriteedi põhjendus: </b>
					<xsl:value-of select="."/>
				</span>
				<br/>
				<br/>
			</xsl:for-each>
			<xsl:if test="urn:code[starts-with(@code, '63.10')]">
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section/urn:entry/urn:procedure[urn:code/@code='IMM']/urn:methodCode">
					<b>Haigus, mille vastu kutsutakse vaktsineerima: </b>
					<xsl:value-of select="@displayName"/>
					<br/>
					<br/>
				</xsl:for-each>
			</xsl:if>
			<xsl:if test="urn:code[starts-with(@code, '63.8')]">
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR_SERVICE']/urn:entry/urn:procedure/urn:code">
					<br/>
					<b>Teenus: </b>
					<xsl:value-of select="@displayName"/>
					<br/>
					<br/>
				</xsl:for-each>
			</xsl:if>
			<xsl:choose>
				<xsl:when test="number($documentVersion) &lt; 3 and not(urn:code[starts-with(@code, '63.10')])">
					<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:entry/urn:procedure/urn:code">
						<span>
							<b>Teenus: </b>
						</span>
						<span class="blue-text">
							<b>
								<xsl:value-of select="@displayName"/>
							</b>
						</span>
						<br/>
						<br/>
					</xsl:for-each>
				</xsl:when>
				<xsl:otherwise>
					<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR_SERVICE']/urn:entry/urn:procedure/urn:code">
						<span>
							<b>Teenus: </b>
						</span>
						<span class="blue-text">
								<b>
								<xsl:value-of select="@displayName"/>
								<xsl:if test="@code = '3039' or '3029'">
									<xsl:text>, </xsl:text>
									<xsl:value-of select="urn:qualifier/urn:value/@displayName"/>
								</xsl:if>
							</b>
						</span>
						<br/>
						<br/>
					</xsl:for-each>
				</xsl:otherwise>
			</xsl:choose>
			<xsl:if test="number($documentVersion) &lt; 3 and urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:entry/urn:procedure/urn:code/urn:translation">
				<span>
					<b>Teised koodisüsteemid: </b>
				</span>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:entry/urn:procedure/urn:code/urn:translation">
					<span>
						<xsl:value-of select="@code"/> - <xsl:value-of select="@displayName"/> (<xsl:value-of select="@codeSystemName"/>)
						<xsl:if test="position() != last()">
							<xsl:text>, </xsl:text>
						</xsl:if>
					</span>
				</xsl:for-each>
				<br/>
				<br/>
			</xsl:if>
			<!--õendusabi ja haiglaravi saatekirjadel alates versioonist 3 ei kuvata eriala-->
			<xsl:if test="number($documentVersion) &lt; 3 or (number($documentVersion) &gt; 2 and /urn:ClinicalDocument/urn:code/@code!='63.1' and /urn:ClinicalDocument/urn:code/@code!='63.4') ">
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:entry/urn:encounter/urn:performer/urn:assignedEntity/ext:asLicencedEntity/ext:id">
					<span>
						<b>Eriala: </b>
					</span>
					<span class="blue-text">
						<b>
							<xsl:value-of select="@assigningAuthorityName"/>
						</b>
					</span>
					<br/>
					<br/>
				</xsl:for-each>
			</xsl:if>
			<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='INT_SUR']/urn:entry/urn:procedure">
				<span>
					<b>Planeeritav operatsioon: </b>
				</span>
				<span class="blue-text">
					<b>
						<xsl:value-of select="urn:code/@displayName"/>
						<xsl:text>  </xsl:text>
					</b>
				</span>
				<br/>
				<span>
					<b>Lateraalsus: </b>
				</span>
				<span class="blue-text">
					<b>
						<xsl:for-each select="urn:targetSiteCode">
							<xsl:value-of select="@displayName"/>
							<xsl:if test="position() != last()">
								<xsl:text>, </xsl:text>
							</xsl:if>
						</xsl:for-each>
					</b>
				</span>
				<br/>
				<br/>
				<br/>
			</xsl:for-each>
			<xsl:choose>
				<xsl:when test="number($documentVersion) &lt; 3">
					<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:text/urn:paragraph/urn:content[@ID='REFCAUSE']">
						<xsl:choose>
							<xsl:when test="count(urn:footnote) > 0">
								<div>
									<b>Eesmärk: </b>
									<xsl:for-each select="urn:footnote/urn:*">
										<xsl:if test="name() = 'list'">
											<xsl:variable name="listStyle" select="./@styleCode"/>
											<ol>
												<xsl:for-each select="urn:item">
													<li style="{$listStyle}">
														<xsl:for-each select="node()">
															<xsl:if test="name() = 'linkHtml'">
																<xsl:variable name="linkHtml" select='./@href'/>
																<xsl:variable name="linkHtmlText" select='./text()'/>
																<a href="{$linkHtml}" target="_blank">
																	<xsl:choose>
																		<xsl:when test="$linkHtmlText">
																			<xsl:value-of select="$linkHtmlText"/>
																		</xsl:when>
																		<xsl:otherwise>
																			<xsl:value-of select="$linkHtml"/>
																		</xsl:otherwise>
																	</xsl:choose>
																</a>
															</xsl:if>
															<xsl:if test="name() != 'linkHtml'">
																<xsl:choose>
																	<xsl:when test="name() = 'content' and ./@styleCode = 'bold'">
																		<b><xsl:copy-of select="text()"/></b>
																	</xsl:when>
																	<xsl:when test="name() = 'content' and ./@styleCode = 'italic'">
																		<i><xsl:copy-of select="text()"/></i>
																	</xsl:when>
																	<xsl:when test="name() = 'content' and ./@styleCode = 'italicBold'">
																		<b><i><xsl:copy-of select="text()"/></i></b>
																	</xsl:when>
																	<xsl:otherwise>
																		<xsl:copy-of select="."/>
																	</xsl:otherwise>
																</xsl:choose>
															</xsl:if>
														</xsl:for-each>
													</li>
													<br/>
												</xsl:for-each>
											</ol>
										</xsl:if>
										<xsl:if test="name() = 'paragraph'">
											<xsl:if test="urn:caption">
												<p>
													<xsl:copy-of select="urn:caption/text()"/>
												</p>
											</xsl:if>
											<xsl:choose>
												<xsl:when test="urn:linkHtml">
													<xsl:choose>
														<xsl:when test="urn:caption">
															<p>
																<xsl:variable name="linkHtml" select='urn:linkHtml/@href'/>
																<xsl:variable name="linkHtmlText" select='urn:linkHtml/text()'/>
																<xsl:copy-of select="text()[2]"/>
																<a href="{$linkHtml}" target="_blank">
																	<xsl:choose>
																		<xsl:when test="$linkHtmlText">
																			<xsl:value-of select="$linkHtmlText"/>
																		</xsl:when>
																		<xsl:otherwise>
																			<xsl:value-of select="$linkHtml"/>
																		</xsl:otherwise>
																	</xsl:choose>
																</a>
																<xsl:copy-of select="text()[3]"/>
															</p>
														</xsl:when>
														<xsl:otherwise>
															<p>
																<xsl:for-each select="node()">
																	<xsl:if test="name() = 'linkHtml'">
																		<xsl:variable name="linkHtml" select='./@href'/>
																		<xsl:variable name="linkHtmlText" select='./text()'/>
																		<a href="{$linkHtml}" target="_blank">
																			<xsl:choose>
																				<xsl:when test="$linkHtmlText">
																					<xsl:value-of select="$linkHtmlText"/>
																				</xsl:when>
																				<xsl:otherwise>
																					<xsl:value-of select="$linkHtml"/>
																				</xsl:otherwise>
																			</xsl:choose>
																		</a>
																	</xsl:if>
																	<xsl:if test="name() != 'linkHtml'">
																		<xsl:choose>
																			<xsl:when test="name() = 'content' and ./@styleCode = 'bold'">
																				<b><xsl:copy-of select="text()"/></b>
																			</xsl:when>
																			<xsl:when test="name() = 'content' and ./@styleCode = 'italic'">
																				<i><xsl:copy-of select="text()"/></i>
																			</xsl:when>
																			<xsl:when test="name() = 'content' and ./@styleCode = 'italicBold'">
																				<b><i><xsl:copy-of select="text()"/></i></b>
																			</xsl:when>
																			<xsl:otherwise>
																				<xsl:copy-of select="."/>
																			</xsl:otherwise>
																		</xsl:choose>
																	</xsl:if>
																</xsl:for-each>
															</p>
														</xsl:otherwise>
													</xsl:choose>
												</xsl:when>
												<xsl:otherwise>
													<p>
														<xsl:for-each select="node()">
															<xsl:choose>
																<xsl:when test="name() = 'content' and ./@styleCode = 'bold'">
																	<b><xsl:copy-of select="text()"/></b>
																</xsl:when>
																<xsl:when test="name() = 'content' and ./@styleCode = 'italic'">
																	<i><xsl:copy-of select="text()"/></i>
																</xsl:when>
																<xsl:when test="name() = 'content' and ./@styleCode = 'italicBold'">
																	<b><i><xsl:copy-of select="text()"/></i></b>
																</xsl:when>
																<xsl:otherwise>
																	<xsl:copy-of select="."/>
																</xsl:otherwise>
															</xsl:choose>
														</xsl:for-each>
													</p>
												</xsl:otherwise>
											</xsl:choose>
										</xsl:if>
										<xsl:if test="name() = 'table'">
											<div class="table-list-padding">
												<xsl:copy-of select="."/>
											</div>
										</xsl:if>
									</xsl:for-each>
								</div>
							</xsl:when>
							<xsl:otherwise>
								<span>
									<b>Eesmärk: </b>
									<xsl:copy-of select="./node()"/>
								</span>
								<br/>
								<br/>
							</xsl:otherwise>
						</xsl:choose>
					</xsl:for-each>
				</xsl:when>
				<xsl:otherwise>
					<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR_PURPOSE']/urn:text/urn:paragraph/urn:content[@ID='REFCAUSE']">
						<span>
							<b>Eesmärk: </b>
							<xsl:copy-of select="./node()"/>
						</span>
						<br/>
						<br/>
					</xsl:for-each>
				</xsl:otherwise>
			</xsl:choose>
			<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:entry/urn:encounter/urn:entryRelationship/urn:act[urn:code/@code='184047000']/urn:text">
				<span>
					<b>Soovitused broneerimiseks: </b>
					<xsl:value-of select="."/>
				</span>
				<br/>
				<br/>
			</xsl:for-each>
			<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:entry/urn:encounter/urn:entryRelationship/urn:act/urn:code/@code='399423000'">
				<span>
					<xsl:choose>
						<xsl:when test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:entry/urn:encounter/urn:entryRelationship/urn:act/urn:code/urn:qualifier/urn:value/@code='308540004'">
							<b>Haiglasse saabumise aeg: </b>
						</xsl:when>
						<xsl:when test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:entry/urn:encounter/urn:entryRelationship/urn:act/urn:code/urn:qualifier/urn:value/@code='708170008'">
							<b>Soovituslik õendusabiteenuse alustamise aeg: </b>
						</xsl:when>
					</xsl:choose>
				</span>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:entry/urn:encounter/urn:entryRelationship/urn:act[urn:code/@code='399423000']/urn:effectiveTime">
					<span>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="@value"/>
						</xsl:call-template>
					</span>
				</xsl:for-each>
				<br/>
				<br/>
			</xsl:if>
			<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:entry/urn:encounter/urn:performer">
				<span>
					<xsl:choose>
						<xsl:when test="urn:code/@code ='63.3' and number($documentVersion) >= 3">
							<b>Kuhu suunatud (soovituslik): </b>
						</xsl:when>
						<xsl:when test="urn:code/@code ='63.9'">
							<b>Kuhu suunatud: </b>
						</xsl:when>
						<xsl:otherwise>
							<b>Kuhu suunatud: </b>
						</xsl:otherwise>
					</xsl:choose>
				</span>
				<br/>
				<br/>
			</xsl:if>
			<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:entry/urn:encounter/urn:performer">
				<table class="small-table w-40 right">
					<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:entry/urn:encounter/urn:performer/urn:assignedEntity[urn:assignedPerson]">
						<xsl:for-each select="urn:assignedPerson/urn:name">
							<tr>
								<td>
									<b>Tervishoiutöötaja: </b>
									<span>
										<xsl:call-template name="Nimi">
											<xsl:with-param name="nimi" select="."/>
										</xsl:call-template>
										<xsl:for-each select="../../urn:id[not(@nullFlavor)]">
											<xsl:text> (</xsl:text>
											<xsl:value-of select="@extension"/>
											<xsl:text>)</xsl:text>
										</xsl:for-each>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="ext:asLicencedEntity/ext:id">
							<tr>
								<td>
									<b>Eriala: </b>
									<span>
										<xsl:value-of select="@extension"/>
										<xsl:text> - </xsl:text>
										<xsl:value-of select="@assigningAuthorityName"/>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:telecom[starts-with(@value, 'tel:')]">
							<tr>
								<td>
									<b>Telefon: </b>
									<span>
										<xsl:value-of select="substring-after(@value, 'tel:')"/>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:telecom[starts-with(@value, 'mailto:')]">
							<tr>
								<td>
									<b>Email: </b>
									<a>
										<xsl:attribute name="href"><xsl:value-of select="@value"/></xsl:attribute>
										<xsl:value-of select="substring-after(@value, 'mailto:')"/>
									</a>
								</td>
							</tr>
						</xsl:for-each>
					</xsl:for-each>
				</table>
				<table class="small-table w-60 left">
					<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']/urn:entry/urn:encounter/urn:performer/urn:assignedEntity/urn:representedOrganization">
						<xsl:for-each select="urn:name">
							<tr>
								<td>
									<b>Asutus: </b>
									<span>
										<xsl:value-of select="."/>
										<xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
											<xsl:text> (</xsl:text>
											<xsl:value-of select="@extension"/>
											<xsl:text>)</xsl:text>
										</xsl:for-each>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:telecom[starts-with(@value, 'tel:')]">
							<tr>
								<td>
									<b>Telefon: </b>
									<span>
										<xsl:value-of select="substring-after(@value, 'tel:')"/>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:telecom[starts-with(@value, 'mailto:')]">
							<tr>
								<td>
									<b>Email: </b>
									<a>
										<xsl:attribute name="href"><xsl:value-of select="@value"/></xsl:attribute>
										<xsl:value-of select="substring-after(@value, 'mailto:')"/>
									</a>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:addr">
							<tr>
								<td>
									<b>Aadress: </b>
									<span>
										<xsl:call-template name="Aadress">
											<xsl:with-param name="addr" select="."/>
										</xsl:call-template>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:if test="number($documentVersion) &lt; 3">
							<xsl:for-each select="urn:asOrganizationPartOf/urn:wholeOrganization/urn:addr">
								<tr>
									<td>
										<b>Tegevuskoha aadress: </b>
										<span>
											<xsl:call-template name="Aadress">
												<xsl:with-param name="addr" select="."/>
											</xsl:call-template>
										</span>
									</td>
								</tr>
							</xsl:for-each>
							<xsl:for-each select="urn:asOrganizationPartOf/urn:wholeOrganization/urn:asOrganizationPartOf">
								<tr>
									<td class="show-cell-in-print">
										<b>Voodiprofiil: </b>
										<span>
											<xsl:value-of select="urn:code/@displayName"/>
										</span>
									</td>
								</tr>
							</xsl:for-each>
						</xsl:if>
					</xsl:for-each>
				</table>
				<br/>
				<br/>
				<br/>
				<br/>
			</xsl:if>
		</div>
	</xsl:template>
	<!--sub-template Ravimiskeem-->
	<xsl:template name="Ravimiskeem">
		<xsl:for-each select="//urn:component/urn:section[urn:code/@code='DRUGSCH']">
			<xsl:variable name="atc_adm" select="urn:entry/urn:substanceAdministration[urn:code/@code='ADM']/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code"/>
			<xsl:variable name="atc_pre" select="urn:entry/urn:substanceAdministration[urn:code/@code='PRE']/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code"/>
			<xsl:variable name="atc_cure" select="urn:entry/urn:substanceAdministration[urn:code/@code='CURE']/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code"/>
			<xsl:variable name="atc_ask" select="urn:entry/urn:substanceAdministration[urn:code/@code='ASK']/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code"/>
			<xsl:variable name="toimeaine_adm" select="urn:entry/urn:substanceAdministration[urn:code/@code='ADM']/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient"/>
			<xsl:variable name="toimeaine_pre" select="urn:entry/urn:substanceAdministration[urn:code/@code='PRE']/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient"/>
			<xsl:variable name="toimeaine_cure" select="urn:entry/urn:substanceAdministration[urn:code/@code='CURE']/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient"/>
			<xsl:variable name="toimeaine_ask" select="urn:entry/urn:substanceAdministration[urn:code/@code='ASK']/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient"/>
			<xsl:variable name="ravimpreparaat_adm" select="urn:entry/urn:substanceAdministration[urn:code/@code='ADM']/urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedLabeledDrug/urn:name"/>
			<xsl:variable name="ravimpreparaat_pre" select="urn:entry/urn:substanceAdministration[urn:code/@code='PRE']/urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedLabeledDrug/urn:name"/>
			<xsl:variable name="ravimpreparaat_cure" select="urn:entry/urn:substanceAdministration[urn:code/@code='CURE']/urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedLabeledDrug/urn:name"/>
			<xsl:variable name="ravimpreparaat_ask" select="urn:entry/urn:substanceAdministration[urn:code/@code='ASK']/urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedLabeledDrug/urn:name"/>
			<xsl:variable name="manustamiseAeg_adm" select="urn:entry/urn:substanceAdministration[urn:code/@code='ADM']/urn:effectiveTime[@value or urn:low or urn:high]"/>
			<xsl:variable name="manustamiseAeg_pre" select="urn:entry/urn:substanceAdministration[urn:code/@code='PRE']/urn:effectiveTime[@value or urn:low or urn:high]"/>
			<xsl:variable name="manustamiseAeg_cure" select="urn:entry/urn:substanceAdministration[urn:code/@code='CURE']/urn:effectiveTime[@value or urn:low or urn:high]"/>
			<xsl:variable name="manustamiseAeg_ask" select="urn:entry/urn:substanceAdministration[urn:code/@code='ASK']/urn:effectiveTime[@value or urn:low or urn:high]"/>
			<xsl:variable name="ravimvorm_adm" select="urn:entry/urn:substanceAdministration[urn:code/@code='ADM']/urn:administrationUnitCode"/>
			<xsl:variable name="ravimvorm_pre" select="urn:entry/urn:substanceAdministration[urn:code/@code='PRE']/urn:administrationUnitCode"/>
			<xsl:variable name="ravimvorm_cure" select="urn:entry/urn:substanceAdministration[urn:code/@code='CURE']/urn:administrationUnitCode"/>
			<xsl:variable name="ravimvorm_ask" select="urn:entry/urn:substanceAdministration[urn:code/@code='ASK']/urn:administrationUnitCode"/>
			<xsl:variable name="valjastamiseAeg_adm" select="urn:entry/urn:substanceAdministration[urn:code/@code='ADM']/urn:participant/urn:time/@value"/>
			<xsl:variable name="valjastamiseAeg_pre" select="urn:entry/urn:substanceAdministration[urn:code/@code='PRE']/urn:participant/urn:time/@value"/>
			<xsl:variable name="valjastamiseAeg_cure" select="urn:entry/urn:substanceAdministration[urn:code/@code='CURE']/urn:participant/urn:time/@value"/>
			<xsl:variable name="valjastamiseAeg_ask" select="urn:entry/urn:substanceAdministration[urn:code/@code='ASK']/urn:participant/urn:time/@value"/>
			<xsl:variable name="annustamine_adm" select="urn:entry/urn:substanceAdministration[urn:code/@code='ADM' and (urn:entryRelationship/urn:encounter or urn:doseQuantity or urn:rateQuantity or urn:routeCode or urn:entryRelationship/urn:act[urn:code/@code='PINSTRUCT'])]"/>
			<xsl:variable name="annustamine_pre" select="urn:entry/urn:substanceAdministration[urn:code/@code='PRE' and (urn:entryRelationship/urn:encounter or urn:doseQuantity or urn:rateQuantity or urn:routeCode or urn:entryRelationship/urn:act[urn:code/@code='PINSTRUCT'])]"/>
			<xsl:variable name="annustamine_cure" select="urn:entry/urn:substanceAdministration[urn:code/@code='CURE' and (urn:entryRelationship/urn:encounter or urn:doseQuantity or urn:rateQuantity or urn:routeCode or urn:entryRelationship/urn:act[urn:code/@code='PINSTRUCT'])]"/>
			<xsl:variable name="annustamine_ask" select="urn:entry/urn:substanceAdministration[urn:code/@code='ASK' and (urn:entryRelationship/urn:encounter or urn:doseQuantity or urn:rateQuantity or urn:routeCode or urn:entryRelationship/urn:act[urn:code/@code='PINSTRUCT'])]"/>
			<a id="part-drug" class="bookmarklink"/>
			<h3>Ravimiskeem</h3>
			<xsl:if test="urn:entry/urn:substanceAdministration/urn:code/@code='ADM'">
				<table class="white-table  no-bottom-margin">
					<tr class="sub-header">
						<td colspan="6">Manustatud ravimid</td>
					</tr>
					<tr>
						<xsl:if test="$atc_adm">
							<th>ATC</th>
						</xsl:if>
						<xsl:if test="$toimeaine_adm">
							<th>Toimeaine</th>
						</xsl:if>
						<xsl:if test="$ravimpreparaat_adm">
							<th>Ravimpreparaat</th>
						</xsl:if>
						<xsl:if test="$manustamiseAeg_adm">
							<th>Manustamise aeg</th>
						</xsl:if>
						<xsl:if test="$ravimvorm_adm">
							<th>Ravimvorm</th>
						</xsl:if>
						<xsl:if test="$valjastamiseAeg_adm">
							<th>Väljastamise kuupäev</th>
						</xsl:if>
						<xsl:if test="$annustamine_adm">
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="ravim5" status_text="Vaata annustamist;Peida annustamine">Vaata annustamist</a>
							</th>
						</xsl:if>
					</tr>
					<xsl:for-each select="urn:entry/urn:substanceAdministration[urn:code/@code='ADM']">
						<tr class="info-row">
							<xsl:if test="$atc_adm">
								<td>
									<xsl:for-each select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$toimeaine_adm">
								<td>
									<xsl:for-each select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient ">
										<xsl:value-of select="epsos:ingredient/epsos:code/@displayName"/>
										<xsl:text> </xsl:text>
										<xsl:value-of select="epsos:quantity/epsos:numerator/@value"/>
										<xsl:value-of select="epsos:quantity/epsos:numerator/@unit"/>
										<xsl:if test="epsos:quantity/epsos:denominator/@unit!='1'">
											<xsl:text> </xsl:text>
											<xsl:value-of select="epsos:quantity/epsos:denominator/@value"/>
											<xsl:value-of select="epsos:quantity/epsos:denominator/@unit"/>
										</xsl:if>
										<xsl:if test="position() != last()">
											<xsl:text> + </xsl:text>
										</xsl:if>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$ravimpreparaat_adm">
								<td>
									<xsl:for-each select="urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedLabeledDrug/urn:name">
										<xsl:value-of select="."/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$manustamiseAeg_adm">
								<td>
									<xsl:for-each select="urn:effectiveTime[@value or urn:low or urn:high]">
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="@value"/>
										</xsl:call-template>
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="urn:low/@value"/>
										</xsl:call-template>
										<xsl:if test="urn:high">
											<xsl:text> - </xsl:text>
											<xsl:call-template name="Kuupäev">
												<xsl:with-param name="kuupäev" select="urn:high/@value"/>
											</xsl:call-template>
										</xsl:if>
										<br/>
									</xsl:for-each>
									<xsl:for-each select="urn:entryRelationship/urn:act[urn:code/@code='18629005']/urn:text">
										<xsl:value-of select="."/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$ravimvorm_adm">
								<td>
									<xsl:for-each select="urn:administrationUnitCode">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$valjastamiseAeg_adm">
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:participant/urn:time/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<xsl:if test="$annustamine_adm">
								<td class="hide-in-print table-text-center">
									<input id="check-ravim5-{position()}" type="checkbox" class="ravim5-checkbox regular-checkbox opening-checkbox"/>
									<label for="check-ravim5-{position()}" class="nonselectable"/>
								</td>
							</xsl:if>
						</tr>
						<xsl:if test="$annustamine_adm">
							<tr class="tr-open">
								<td colspan="6">
									<div id="div-ravim5-{position()}" class="show-in-print ravim5-openable openable">
										<xsl:call-template name="Annustamine"/>
									</div>
								</td>
							</tr>
						</xsl:if>
					</xsl:for-each>
				</table>
			</xsl:if>
			<xsl:if test="urn:entry/urn:substanceAdministration/urn:code/@code='NEED' and //urn:ClinicalDocument/urn:code/@code!='63.4'">
				<xsl:call-template name="ManustamistVajavadRavimid"/>
			</xsl:if>
			<xsl:if test="urn:entry/urn:substanceAdministration/urn:code/@code='PRE'">
				<table class="white-table  no-bottom-margin">
					<tr class="sub-header">
						<td colspan="6">Retseptiravimid</td>
					</tr>
					<tr>
						<xsl:if test="$atc_pre">
							<th>ATC</th>
						</xsl:if>
						<xsl:if test="$toimeaine_pre">
							<th>Toimeaine</th>
						</xsl:if>
						<xsl:if test="$ravimpreparaat_pre">
							<th>Ravimpreparaat</th>
						</xsl:if>
						<xsl:if test="$manustamiseAeg_pre">
							<th>Manustamise aeg</th>
						</xsl:if>
						<xsl:if test="$ravimvorm_pre">
							<th>Ravimvorm</th>
						</xsl:if>
						<xsl:if test="$valjastamiseAeg_pre">
							<th>Väljastamise kuupäev</th>
						</xsl:if>
						<xsl:if test="$annustamine_pre">
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="ravim" status_text="Vaata annustamist;Peida annustamine">Vaata annustamist</a>
							</th>
						</xsl:if>
					</tr>
					<xsl:for-each select="urn:entry/urn:substanceAdministration[urn:code/@code='PRE']">
						<tr class="info-row">
							<xsl:if test="$atc_pre">
								<td>
									<xsl:for-each select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$toimeaine_pre">
								<td>
									<xsl:for-each select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient ">
										<xsl:value-of select="epsos:ingredient/epsos:code/@displayName"/>
										<xsl:text> </xsl:text>
										<xsl:value-of select="epsos:quantity/epsos:numerator/@value"/>
										<xsl:value-of select="epsos:quantity/epsos:numerator/@unit"/>
										<xsl:if test="epsos:quantity/epsos:denominator/@unit!='1'">
											<xsl:text> </xsl:text>
											<xsl:value-of select="epsos:quantity/epsos:denominator/@value"/>
											<xsl:value-of select="epsos:quantity/epsos:denominator/@unit"/>
										</xsl:if>
										<xsl:if test="position() != last()">
											<xsl:text> + </xsl:text>
										</xsl:if>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$ravimpreparaat_pre">
								<td>
									<xsl:for-each select="urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedLabeledDrug/urn:name">
										<xsl:value-of select="."/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$manustamiseAeg_pre">
								<td>
									<xsl:for-each select="urn:effectiveTime[@value or urn:low or urn:high]">
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="@value"/>
										</xsl:call-template>
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="urn:low/@value"/>
										</xsl:call-template>
										<xsl:if test="urn:high">
											<xsl:text> - </xsl:text>
											<xsl:call-template name="Kuupäev">
												<xsl:with-param name="kuupäev" select="urn:high/@value"/>
											</xsl:call-template>
										</xsl:if>
										<br/>
									</xsl:for-each>
									<xsl:for-each select="urn:entryRelationship/urn:act[urn:code/@code='18629005']/urn:text">
										<xsl:value-of select="."/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$ravimvorm_pre">
								<td>
									<xsl:for-each select="urn:administrationUnitCode">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$valjastamiseAeg_pre">
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:participant/urn:time/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<xsl:if test="$annustamine_pre">
								<td class="hide-in-print table-text-center">
									<input id="check-ravim-{position()}" type="checkbox" class="ravim-checkbox regular-checkbox opening-checkbox"/>
									<label for="check-ravim-{position()}" class="nonselectable"/>
								</td>
							</xsl:if>
						</tr>
						<xsl:if test="$annustamine_pre">
							<tr class="tr-open">
								<td colspan="6">
									<div id="div-ravim-{position()}" class="show-in-print ravim-openable openable">
										<xsl:call-template name="Annustamine"/>
									</div>
								</td>
							</tr>
						</xsl:if>
					</xsl:for-each>
				</table>
			</xsl:if>
			<xsl:if test="urn:entry/urn:substanceAdministration/urn:code/@code='CURE'">
				<table class="white-table  no-bottom-margin">
					<tr class="sub-header">
						<td colspan="6">Tervishoiuasutuses manustatud või patsiendile kaasa antud ravimid</td>
					</tr>
					<tr>
						<xsl:if test="$atc_cure">
							<th>ATC</th>
						</xsl:if>
						<xsl:if test="$toimeaine_cure">
							<th>Toimeaine</th>
						</xsl:if>
						<xsl:if test="$ravimpreparaat_cure">
							<th>Ravimpreparaat</th>
						</xsl:if>
						<xsl:if test="$manustamiseAeg_cure">
							<th>Manustamise aeg</th>
						</xsl:if>
						<xsl:if test="$ravimvorm_cure">
							<th>Ravimvorm</th>
						</xsl:if>
						<xsl:if test="$valjastamiseAeg_cure">
							<th>Väljastamise kuupäev</th>
						</xsl:if>
						<xsl:if test="$annustamine_cure">
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="ravim2" status_text="Vaata annustamist;Peida annustamine">Vaata annustamist</a>
							</th>
						</xsl:if>
					</tr>
					<xsl:for-each select="urn:entry/urn:substanceAdministration[urn:code/@code='CURE']">
						<tr class="info-row">
							<xsl:if test="$atc_cure">
								<td>
									<xsl:for-each select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$toimeaine_cure">
								<td>
									<xsl:for-each select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient">
										<xsl:value-of select="epsos:ingredient/epsos:code/@displayName"/>
										<xsl:text> </xsl:text>
										<xsl:value-of select="epsos:quantity/epsos:numerator/@value"/>
										<xsl:value-of select="epsos:quantity/epsos:numerator/@unit"/>
										<xsl:if test="epsos:quantity/epsos:denominator/@unit!='1'">
											<xsl:text> </xsl:text>
											<xsl:value-of select="epsos:quantity/epsos:denominator/@value"/>
											<xsl:value-of select="epsos:quantity/epsos:denominator/@unit"/>
										</xsl:if>
										<xsl:if test="position() != last()">
											<xsl:text> + </xsl:text>
										</xsl:if>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$ravimpreparaat_cure">
								<td>
									<xsl:for-each select="urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedLabeledDrug/urn:name">
										<xsl:value-of select="."/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$manustamiseAeg_cure">
								<td>
									<xsl:for-each select="urn:effectiveTime[@value or urn:low or urn:high]">
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="@value"/>
										</xsl:call-template>
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="urn:low/@value"/>
										</xsl:call-template>
										<xsl:if test="urn:high">
											<xsl:text> - </xsl:text>
											<xsl:call-template name="Kuupäev">
												<xsl:with-param name="kuupäev" select="urn:high/@value"/>
											</xsl:call-template>
										</xsl:if>
										<br/>
									</xsl:for-each>
									<xsl:for-each select="urn:entryRelationship/urn:act[urn:code/@code='18629005']/urn:text">
										<xsl:value-of select="."/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$ravimvorm_cure">
								<td>
									<xsl:for-each select="urn:administrationUnitCode">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$valjastamiseAeg_cure">
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:participant/urn:time/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<xsl:if test="$annustamine_cure">
								<td class="hide-in-print table-text-center">
									<input id="check-ravim2-{position()}" type="checkbox" class="ravim2-checkbox regular-checkbox opening-checkbox"/>
									<label for="check-ravim2-{position()}" class="nonselectable"/>
								</td>
							</xsl:if>
						</tr>
						<xsl:if test="$annustamine_cure">
							<tr class="tr-open">
								<td colspan="6">
									<div id="div-ravim2-{position()}" class="show-in-print ravim2-openable openable">
										<xsl:call-template name="Annustamine"/>
									</div>
								</td>
							</tr>
						</xsl:if>
					</xsl:for-each>
				</table>
			</xsl:if>
			<xsl:if test="urn:entry/urn:substanceAdministration/urn:code/@code='ASK'">
				<table class="white-table  no-bottom-margin">
					<tr class="sub-header">
						<td colspan="6">Ütluspõhised ravimid</td>
					</tr>
					<tr>
						<xsl:if test="$atc_ask">
							<th>ATC</th>
						</xsl:if>
						<xsl:if test="$toimeaine_ask">
							<th>Toimeaine</th>
						</xsl:if>
						<xsl:if test="$ravimpreparaat_ask">
							<th>Ravimpreparaat</th>
						</xsl:if>
						<xsl:if test="$manustamiseAeg_ask">
							<th>Manustamise aeg</th>
						</xsl:if>
						<xsl:if test="$ravimvorm_ask">
							<th>Ravimvorm</th>
						</xsl:if>
						<xsl:if test="$valjastamiseAeg_ask">
							<th>Väljastamise kuupäev</th>
						</xsl:if>
						<xsl:if test="$annustamine_ask">
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="ravim3" status_text="Vaata annustamist;Peida annustamine">Vaata annustamist</a>
							</th>
						</xsl:if>
					</tr>
					<xsl:for-each select="urn:entry/urn:substanceAdministration[urn:code/@code='ASK']">
						<tr class="info-row">
							<xsl:if test="$atc_ask">
								<td>
									<xsl:for-each select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$toimeaine_ask">
								<td>
									<xsl:for-each select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient">
										<xsl:value-of select="epsos:ingredient/epsos:code/@displayName"/>
										<xsl:text> </xsl:text>
										<xsl:value-of select="epsos:quantity/epsos:numerator/@value"/>
										<xsl:value-of select="epsos:quantity/epsos:numerator/@unit"/>
										<xsl:if test="epsos:quantity/epsos:denominator/@unit!='1'">
											<xsl:text> </xsl:text>
											<xsl:value-of select="epsos:quantity/epsos:denominator/@value"/>
											<xsl:value-of select="epsos:quantity/epsos:denominator/@unit"/>
										</xsl:if>
										<xsl:if test="position() != last()">
											<xsl:text> + </xsl:text>
										</xsl:if>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$ravimpreparaat_ask">
								<td>
									<xsl:for-each select="urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedLabeledDrug/urn:name">
										<xsl:value-of select="."/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$manustamiseAeg_ask">
								<td>
									<xsl:for-each select="urn:effectiveTime[@value or urn:low or urn:high]">
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="@value"/>
										</xsl:call-template>
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="urn:low/@value"/>
										</xsl:call-template>
										<xsl:if test="urn:high">
											<xsl:text> - </xsl:text>
											<xsl:call-template name="Kuupäev">
												<xsl:with-param name="kuupäev" select="urn:high/@value"/>
											</xsl:call-template>
										</xsl:if>
										<br/>
									</xsl:for-each>
									<xsl:for-each select="urn:entryRelationship/urn:act[urn:code/@code='18629005']/urn:text">
										<xsl:value-of select="."/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$ravimvorm_ask">
								<td>
									<xsl:for-each select="urn:administrationUnitCode">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<xsl:if test="$valjastamiseAeg_ask">
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:participant/urn:time/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<xsl:if test="$annustamine_ask">
								<td class="hide-in-print table-text-center">
									<input id="check-ravim3-{position()}" type="checkbox" class="ravim3-checkbox regular-checkbox opening-checkbox"/>
									<label for="check-ravim3-{position()}" class="nonselectable"/>
								</td>
							</xsl:if>
						</tr>
						<xsl:if test="$annustamine_ask">
							<tr class="tr-open">
								<td colspan="6">
									<div id="div-ravim3-{position()}" class="show-in-print ravim3-openable openable">
										<xsl:call-template name="Annustamine"/>
									</div>
								</td>
							</tr>
						</xsl:if>
					</xsl:for-each>
				</table>
			</xsl:if>
		</xsl:for-each>
		<xsl:for-each select="//urn:component/urn:section[urn:code/@code='INTOL']">
			<a id="part-drug" class="bookmarklink"/>
			<h3>Teadaolevad ravimite kõrvaltoimed</h3>
			<table class="white-table" id="korvaltoimed">
				<thead>
					<tr class="rowTitle">
						<th>ATC või ravimpreparaadi nimi</th>
						<th>Avaldumise aeg</th>
						<th>Avaldumisvorm</th>
					</tr>
				</thead>
				<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='401207004']">
					<tr class="info-row">
						<td>
							<xsl:for-each select="urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code">
								<xsl:value-of select="@code"/>
								<xsl:text> </xsl:text>
								<xsl:value-of select="@displayName"/>
							</xsl:for-each>
							<xsl:for-each select="urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedLabeledDrug/urn:name">
								<xsl:value-of select="."/>
							</xsl:for-each>
						</td>
						<td>
							<xsl:call-template name="Kuupäev">
								<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
							</xsl:call-template>
						</td>
						<td>
							<xsl:value-of select="urn:text"/>
						</td>
					</tr>
				</xsl:for-each>
			</table>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Terviseseisund">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='HEALTHSTATE']">
			<div id="healthstate-block" class="data-block">
				<a id="part-healthstate" class="bookmarklink"/>
				<hr/>
				<h2 class="no-bottom-margin">Patsiendi terviseseisundi ülevaade</h2>
				<br/>
				<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='432415000']">
					<span>
						<b>MRSA kandlus: </b>
						<xsl:call-template name="Kandlus"/>
					</span>
					<br/>
					<br/>
				</xsl:for-each>
				<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='762988003']">
					<span>
						<b>ESBL kandlus: </b>
						<xsl:call-template name="Kandlus"/>
					</span>
					<br/>
					<br/>
				</xsl:for-each>
				<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='300255008']">
					<span>
						<b>Kas esineb suuõõne probleeme: </b>
						<xsl:choose>
							<xsl:when test="@negationInd = 'true'">
								<xsl:text>ei</xsl:text>
							</xsl:when>
							<xsl:otherwise>
								<xsl:text>jah</xsl:text>
							</xsl:otherwise>
						</xsl:choose>
					</span>
					<xsl:for-each select="urn:text">
						<span>
							<br/>
							<xsl:value-of select="."/>
						</span>
					</xsl:for-each>
					<br/>
					<br/>
				</xsl:for-each>
				<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='272181003']">
					<span>
						<b>Kasutatavad meditsiiniseadmed, abivahendid</b>
					</span>
					<xsl:for-each select="urn:value">
						<span>
							<br/>
							<xsl:value-of select="@displayName"/>
						</span>
					</xsl:for-each>
					<br/>
					<br/>
				</xsl:for-each>
				<!--tervisekäitumine-->
				<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='228272008']">
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='229819007']">
						<span style="line-height: 1.6">
							<b>Suitsetamisharjumused: </b>
							<xsl:value-of select="urn:value/@displayName"/>
						</span>
						<br/>
					</xsl:for-each>
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='763256006']">
						<span style="line-height: 1.6">
							<b>Alkoholi tarvitamise testi (AUDIT) skoor: </b>
							<xsl:value-of select="urn:value/@value"/>
							<xsl:if test="urn:text"> - <xsl:value-of select="urn:text"/>
							</xsl:if>
						</span>
						<br/>
					</xsl:for-each>
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='228366006']">
						<span style="line-height: 1.6">
							<b>Narkootiliste ja/või psühhotroopsete ainete tarvitamine: </b>
							<xsl:choose>
								<xsl:when test="@negationInd = 'true'">
									<xsl:text>ei</xsl:text>
								</xsl:when>
								<xsl:otherwise>
									<xsl:text>jah</xsl:text>
								</xsl:otherwise>
							</xsl:choose>
						</span>
						<br/>
					</xsl:for-each>
					<xsl:for-each select="urn:text">
						<br/>
						<span>
							<xsl:value-of select="."/>
						</span>
					</xsl:for-each>
				</xsl:for-each>
				<br/>
				<!--eritamine-->
				<xsl:if test="urn:entry/urn:observation[urn:code/@code='63911002']">
					<table class="white-table no-bottom-margin">
						<tr class="sub-header blue-text">
							<td colspan="4">Eritamine</td>
						</tr>
						<tr>
							<th>Urotrakti leid</th>
							<th>Sooletrakti leid</th>
							<xsl:if test="urn:entry/urn:observation[urn:code/@code='63911002']/urn:entryRelationship/urn:observation[urn:code/@code='249521002']/urn:value/@value">
								<th>Iste sagedus</th>
							</xsl:if>
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="eritamine" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
							</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='63911002']">
							<tr>
								<td>
									<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='249273002']/urn:value">
										<xsl:value-of select="@displayName"/>
										<xsl:if test="position() != last()">, </xsl:if>
									</xsl:for-each>
								</td>
								<td>
									<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='386617003']/urn:value">
										<xsl:value-of select="@displayName"/>
										<xsl:if test="position() != last()">, </xsl:if>
									</xsl:for-each>
								</td>
								<xsl:if test="urn:entryRelationship/urn:observation[urn:code/@code='249521002']/urn:value/@value">
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='249521002']">
											<xsl:value-of select="urn:value/@value"/>
											<xsl:choose>
												<xsl:when test="urn:value/@unit='d' and urn:value/@value='1'">
													<xsl:text> kord päevas</xsl:text>
												</xsl:when>
												<xsl:when test="urn:value/@unit='d' and urn:value/@value!='1'">
													<xsl:text> korda päevas</xsl:text>
												</xsl:when>
												<xsl:when test="urn:value/@unit='wk' and urn:value/@value='1'">
													<xsl:text> kord nädalas</xsl:text>
												</xsl:when>
												<xsl:when test="urn:value/@unit='wk' and urn:value/@value!='1'">
													<xsl:text> korda nädalas</xsl:text>
												</xsl:when>
												<xsl:otherwise>
													<xsl:text> </xsl:text>
													<xsl:value-of select="urn:value/@unit"/>
												</xsl:otherwise>
											</xsl:choose>
										</xsl:for-each>
									</td>
								</xsl:if>
								<td class="hide-in-print table-text-center"/>
							</tr>
							<tr class="tr-open">
								<td colspan="4">
									<div id="div-eritamine-{position()}" class="show-in-print eritamine-openable openable">
										<p class="description-text">
											<xsl:value-of select="urn:text"/>
										</p>
									</div>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:if>
				<!--invasiivsed vahendid-->
				<xsl:if test="//urn:component/urn:section[urn:code/@code='63653004']">
					<xsl:call-template name="InvasiivsedVahendid"/>
				</xsl:if>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Ohutegurid">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RISK_FACTOR']">
			<div id="riskfactors-block" class="data-block">
				<a id="part-riskfactors" class="bookmarklink"/>
				<hr/>
				<h2 class="no-bottom-margin">Teadaolevad ohutegurid</h2>
				<br/>
				<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='432415000']">
					<span>
						<b>MRSA kandlus: </b>
						<xsl:call-template name="Kandlus"/>
					</span>
					<br/>
					<br/>
				</xsl:for-each>
				<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='762988003']">
					<span>
						<b>ESBL kandlus: </b>
						<xsl:call-template name="Kandlus"/>
					</span>
					<br/>
				</xsl:for-each>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Oendusabiteenus">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='440612004']">
			<div id="nursing-block" class="data-block">
				<a id="part-nursing" class="bookmarklink"/>
				<hr/>
				<h2 class="no-bottom-margin">Õendusabiteenuse vajadus</h2>
				<br/>
				<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='440612004']">
					<span>
						<b>Hindamise kuupäev: </b>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
						</xsl:call-template>
					</span>
					<br/>
					<br/>
					<xsl:if test="urn:reference/urn:externalDocument/urn:id/@extension">
						<span>
							<b>InterRAI kontakthindamise küsimustiku nr: </b>
							<xsl:value-of select="urn:reference/urn:externalDocument/urn:id/@extension"/>
						</span>
						<br/>
						<br/>
					</xsl:if>
					<!--vajadus ja sagedus-->
					<table class="white-table no-bottom-margin">
						<tr class="sub-header blue-text">
							<td colspan="3">Õendusabi vajadus ja sagedus</td>
						</tr>
						<tr>
							<th>Toiming</th>
							<th>Sagedus</th>
							<th>Kirjeldus</th>
						</tr>
						<xsl:for-each select="urn:entryRelationship/urn:observation">
							<tr>
								<td>
									<xsl:value-of select="urn:code/@displayName"/>
								</td>
								<td>
									<xsl:value-of select="urn:value/urn:period/@value"/>
									<xsl:choose>
										<xsl:when test="urn:value/urn:period/@unit='y'">
											<xsl:text> x aastas</xsl:text>
										</xsl:when>
										<xsl:when test="urn:value/urn:period/@unit='mo'">
											<xsl:text> x kuus</xsl:text>
										</xsl:when>
										<xsl:when test="urn:value/urn:period/@unit='d'">
											<xsl:text> x ööpäevas</xsl:text>
										</xsl:when>
										<xsl:when test="urn:value/urn:period/@unit='wk'">
											<xsl:text> x nädalas</xsl:text>
										</xsl:when>
										<xsl:when test="urn:value/urn:period/@unit='h'">
											<xsl:text> x tunnis</xsl:text>
										</xsl:when>
										<xsl:when test="urn:value/urn:period/@unit='min'">
											<xsl:text> x minutis</xsl:text>
										</xsl:when>
										<xsl:otherwise>
											<xsl:if test="urn:value/urn:period/@unit">
												<xsl:text> x </xsl:text>
												<xsl:value-of select="urn:value/urn:period/@unit"/>
											</xsl:if>
										</xsl:otherwise>
									</xsl:choose>
								</td>
								<td>
									<xsl:value-of select="urn:text"/>
								</td>
							</tr>
						</xsl:for-each>
					</table>
					<br/>
				</xsl:for-each>
				<xsl:if test="/urn:ClinicalDocument/urn:code/@code='63.4' and //urn:entry/urn:substanceAdministration/urn:code/@code='NEED'">
					<xsl:for-each select="//urn:component/urn:section[urn:code/@code='DRUGSCH']">
						<xsl:call-template name="ManustamistVajavadRavimid"/>
					</xsl:for-each>
				</xsl:if>
				<xsl:if test="urn:entry/urn:observation[urn:code/@code='440612004']/urn:performer/urn:assignedEntity">
					<span>
						<br/>
						<b>Õendusabi vajaduse hindaja: </b>
						<br/>
					</span>
				</xsl:if>
				<span>
					<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='440612004']/urn:performer/urn:assignedEntity">
						<table class="small-table">
							<xsl:for-each select="urn:assignedPerson/urn:name">
								<tr>
									<td>
										<b>Tervishoiutöötaja: </b>
										<span>
											<xsl:call-template name="Nimi">
												<xsl:with-param name="nimi" select="."/>
											</xsl:call-template>
											<xsl:for-each select="../../urn:id">
												<xsl:text> (</xsl:text>
												<xsl:value-of select="@extension"/>
												<xsl:text>)</xsl:text>
											</xsl:for-each>
										</span>
									</td>
								</tr>
							</xsl:for-each>
							<xsl:for-each select="ext:asLicencedEntity/ext:id">
								<tr>
									<td>
										<b>Eriala: </b>
										<span>
											<xsl:value-of select="@extension"/>
											<xsl:text> - </xsl:text>
											<xsl:value-of select="@assigningAuthorityName"/>
										</span>
									</td>
								</tr>
							</xsl:for-each>
							<xsl:for-each select="urn:telecom[starts-with(@value, 'tel:')]">
								<tr>
									<td>
										<b>Telefon: </b>
										<span>
											<xsl:value-of select="substring-after(@value, 'tel:')"/>
										</span>
									</td>
								</tr>
							</xsl:for-each>
							<xsl:for-each select="urn:telecom[starts-with(@value, 'mailto:')]">
								<tr>
									<td>
										<b>Email: </b>
										<a>
											<xsl:attribute name="href"><xsl:value-of select="@value"/></xsl:attribute>
											<xsl:value-of select="substring-after(@value, 'mailto:')"/>
										</a>
									</td>
								</tr>
							</xsl:for-each>
						</table>
					</xsl:for-each>
				</span>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="KliinilineDiagnoos">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DGN']">
			<div id="diagnosis-block" class="data-block">
				<hr/>
				<a id="part-diagnoos" class="bookmarklink"/>
				<h2 class="no-bottom-margin">Kliiniline diagnoos</h2>
				<table class="white-table no-bottom-margin">
					<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']">
						<tr class="sub-header blue-text">
							<td colspan="3">Põhihaigus</td>
						</tr>
						<tr>
							<th>Kliiniline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
							<th class="diagnosis-table-last-cell">Statistiline liik</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']/urn:value">
							<tr>
								<td>
									<xsl:if test="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']/urn:value/urn:originalText)=0)=true">
										<xsl:variable name="smallcase" select="'abcdefghijklmnopqrstuvwõäöüxyz'"/>
										<xsl:variable name="uppercase" select="'ABCDEFGHIJKLMNOPQRSTUVWÕÄÖÜXYZ'"/>
										<xsl:if test="translate(translate(urn:originalText, ' ', ''), $smallcase, $uppercase) != translate(translate(@displayName, ' ', ''), $smallcase, $uppercase)">
											<xsl:value-of select="urn:originalText"/>
										</xsl:if>
									</xsl:if>
								</td>
								<td>
									<b>
										<xsl:value-of select="@code"/> - </b>
									<span>
										<xsl:value-of select="@displayName"/>
									</span>
								</td>
								<td class="diagnosis-table-last-cell table-text-center">
									<b>
										<xsl:value-of select="urn:qualifier/urn:value/@displayName"/>
									</b>
								</td>
							</tr>
						</xsl:for-each>
					</xsl:if>
				</table>
				<xsl:call-template name="patomorphologyTable">
					<xsl:with-param name="patomorphologyData" select="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']"/>
				</xsl:call-template>
				<table class="white-table no-bottom-margin">
					<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN_COMPL']">
						<tr class="sub-header blue-text">
							<td colspan="2">Põhihaiguse tüsistused</td>
						</tr>
						<tr>
							<th>Kliiniline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN_COMPL']/urn:value">
							<tr>
								<td>
									<xsl:if test="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']/urn:value/urn:originalText)=0)=true">
										<xsl:variable name="smallcase" select="'abcdefghijklmnopqrstuvwõäöüxyz'"/>
										<xsl:variable name="uppercase" select="'ABCDEFGHIJKLMNOPQRSTUVWÕÄÖÜXYZ'"/>
										<xsl:if test="translate(translate(urn:originalText, ' ', ''), $smallcase, $uppercase) != translate(translate(@displayName, ' ', ''), $smallcase, $uppercase)">
											<xsl:value-of select="urn:originalText"/>
										</xsl:if>
									</xsl:if>
								</td>
								<td>
									<b>
										<xsl:value-of select="@code"/> - </b>
									<span>
										<xsl:value-of select="@displayName"/>
									</span>
								</td>
							</tr>
						</xsl:for-each>
					</xsl:if>
				</table>
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='BY_ILLNESS']">
					<xsl:choose>
						<xsl:when test="count(urn:entry/urn:observation[urn:interpretationCode/@code='BY_ILLNESS']/urn:entryRelationship) = 0">
							<table class="white-table no-bottom-margin">
								<tr class="sub-header blue-text">
									<td colspan="3">Kaasuvad haigused</td>
								</tr>
								<tr>
									<th>Kliiniline diagnoos</th>
									<th>RHK-10 kood ja nimetus</th>
									<th class="diagnosis-table-last-cell">Statistiline liik</th>
								</tr>
								<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='BY_ILLNESS']/urn:value">
									<tr>
										<td>
											<xsl:if test="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']/urn:value/urn:originalText)=0)=true">
												<xsl:variable name="smallcase" select="'abcdefghijklmnopqrstuvwõäöüxyz'"/>
												<xsl:variable name="uppercase" select="'ABCDEFGHIJKLMNOPQRSTUVWÕÄÖÜXYZ'"/>
												<xsl:if test="translate(translate(urn:originalText, ' ', ''), $smallcase, $uppercase) != translate(translate(@displayName, ' ', ''), $smallcase, $uppercase)">
													<xsl:value-of select="urn:originalText"/>
												</xsl:if>
											</xsl:if>
										</td>
										<td>
											<b>
												<xsl:value-of select="@code"/> -
											</b>
											<span>
												<xsl:value-of select="@displayName"/>
											</span>
										</td>
										<td class="diagnosis-table-last-cell table-text-center">
											<b>
												<xsl:value-of select="urn:qualifier/urn:value/@displayName"/>
											</b>
										</td>
									</tr>
								</xsl:for-each>
							</table>
						</xsl:when>
						<xsl:otherwise>
							<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='BY_ILLNESS']/urn:value">
								<table class="white-table no-bottom-margin">
									<tr class="sub-header blue-text">
										<td colspan="3">Kaasuv haigus</td>
									</tr>
									<tr>
										<th>Kliiniline diagnoos</th>
										<th>RHK-10 kood ja nimetus</th>
										<th class="diagnosis-table-last-cell">Statistiline liik</th>
									</tr>
									<tr>
										<td>
											<xsl:if test="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']/urn:value/urn:originalText)=0)=true">
												<xsl:variable name="smallcase" select="'abcdefghijklmnopqrstuvwõäöüxyz'"/>
												<xsl:variable name="uppercase" select="'ABCDEFGHIJKLMNOPQRSTUVWÕÄÖÜXYZ'"/>
												<xsl:if test="translate(translate(urn:originalText, ' ', ''), $smallcase, $uppercase) != translate(translate(@displayName, ' ', ''), $smallcase, $uppercase)">
													<xsl:value-of select="urn:originalText"/>
												</xsl:if>
											</xsl:if>
										</td>
										<td>
											<b>
												<xsl:value-of select="@code"/> -
											</b>
											<span>
												<xsl:value-of select="@displayName"/>
											</span>
										</td>
										<td class="diagnosis-table-last-cell table-text-center">
											<b>
												<xsl:value-of select="urn:qualifier/urn:value/@displayName"/>
											</b>
										</td>
									</tr>
								</table>
								<xsl:call-template name="patomorphologyTable">
									<xsl:with-param name="patomorphologyData" select="../../urn:observation[urn:interpretationCode/@code='BY_ILLNESS']"/>
								</xsl:call-template>
							</xsl:for-each>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:if>
				<table class="white-table no-bottom-margin">
					<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='OUTER']">
						<tr class="sub-header blue-text">
							<td>Välispõhjus</td>
						</tr>
						<tr>
							<th>RHK-10 kood ja nimetus</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='OUTER']/urn:value">
							<tr id="row_valispohjused">
								<td>
									<b>
										<xsl:value-of select="@code"/> - </b>
									<span>
										<xsl:value-of select="@displayName"/>
									</span>
								</td>
							</tr>
						</xsl:for-each>
					</xsl:if>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="patomorphologyTable">
		<xsl:param name="patomorphologyData"/>
		<xsl:for-each select="$patomorphologyData">
			<xsl:variable name="totalMainDiferentseerumiseAste" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.42.')])"/>
			<xsl:variable name="totalMainPahaloomuliseKasvajaLevik" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[urn:qualifier])"/>
			<xsl:variable name="totalMainLümfovaskulaarneInvasioon1" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:entryRelationship/urn:observation[@negationInd = 'true'])"/>
			<xsl:variable name="totalMainLümfovaskulaarneInvasioon2" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:entryRelationship/urn:observation)"/>
			<xsl:variable name="totalMainLümfovaskulaarneInvasioon" select="$totalMainLümfovaskulaarneInvasioon2 - $totalMainLümfovaskulaarneInvasioon1"/>
			<xsl:variable name="totalMainStaadium" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.296.')])"/>
			<xsl:variable name="totalMainPatoDiagnoos" select="count(urn:entryRelationship[urn:observation/urn:interpretationCode/@code='PAT'])"/>
			<xsl:variable name="totalMainResiduaaltuumor" select="count(urn:entryRelationship[urn:observation/urn:interpretationCode/@code='PAT']/urn:observation/urn:entryRelationship/urn:observation[urn:code[starts-with(@codeSystem, '2.16.840.1.113883.6.')]])"/>
			<xsl:variable name="totalCells" select="$totalMainDiferentseerumiseAste + $totalMainPahaloomuliseKasvajaLevik + $totalMainResiduaaltuumor + $totalMainLümfovaskulaarneInvasioon + $totalMainStaadium"/>
			<xsl:if test="$totalCells != 0">
				<table class="white-table no-bottom-margin">
					<tr class="sub-header">
						<td colspan="5">Kasvaja andmed</td>
					</tr>
					<tr>
						<xsl:if test="$totalMainPahaloomuliseKasvajaLevik != 0">
							<th>Pahaloomulise kasvaja levik</th>
						</xsl:if>
						<xsl:if test="$totalMainStaadium != 0">
							<th>Staadium </th>
						</xsl:if>
						<xsl:if test="$totalMainDiferentseerumiseAste != 0">
							<th>Diferentseerumise aste</th>
						</xsl:if>
						<xsl:if test="$totalMainLümfovaskulaarneInvasioon != 0">
							<th>Lümfovaskulaarne invasioon</th>
						</xsl:if>
					</tr>
					<tr>
						<xsl:if test="$totalMainPahaloomuliseKasvajaLevik != 0">
							<td>
								<xsl:for-each select="urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[urn:qualifier/urn:value]">
									<xsl:value-of select="urn:qualifier/urn:value/@displayName"/>
									<xsl:value-of select="@displayName"/>
									<xsl:text> </xsl:text>
								</xsl:for-each>
							</td>
						</xsl:if>
						<xsl:if test="$totalMainStaadium != 0">
							<td>
								<xsl:value-of select="urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.296.')]/@displayName"/>
							</td>
						</xsl:if>
						<xsl:if test="$totalMainDiferentseerumiseAste != 0">
							<td>
								<xsl:value-of select="urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.42.')]/@displayName"/>
							</td>
						</xsl:if>
						<xsl:if test="$totalMainLümfovaskulaarneInvasioon != 0">
							<xsl:choose>
								<xsl:when test="urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:entryRelationship/urn:observation[urn:code[starts-with(@codeSystem, '2.16.840.1.113883.6.')]]/@negationInd = 'false'">
									<td>
										esineb lümfovaskulaarne invasioon
									</td>
								</xsl:when>
								<xsl:when test="urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:entryRelationship/urn:observation[not(@negationInd)]">
									<td>
										esineb lümfovaskulaarne invasioon
									</td>
								</xsl:when>
								<xsl:otherwise>
									<td>
									</td>
								</xsl:otherwise>
							</xsl:choose>
						</xsl:if>
					</tr>
				</table>
			</xsl:if>
			<xsl:if test="$totalMainPatoDiagnoos != 0">
				<table class="white-table no-bottom-margin">
					<tr class="sub-header">
						<td colspan="2">Patomorfoloogiline diagnoos</td>
					</tr>
					<tr>
						<th>Patomorfoloogiline diagnoos</th>
						<xsl:if test="$totalMainResiduaaltuumor != 0">
							<th>Residuaaltuumor</th>
						</xsl:if>
					</tr>
					<xsl:for-each select="$patomorphologyData/urn:entryRelationship[urn:observation/urn:interpretationCode/@code='PAT']">
						<tr>
							<td>
								<xsl:value-of select="urn:observation/urn:value/@displayName"/>
							</td>
							<xsl:if test="$totalMainResiduaaltuumor != 0">
								<td>
									<xsl:value-of select="urn:observation/urn:entryRelationship/urn:observation[urn:code[starts-with(@codeSystem, '2.16.840.1.113883.6.')]]/urn:value/@displayName"/>
								</td>
							</xsl:if>
						</tr>
					</xsl:for-each>
				</table>
			</xsl:if>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Anamnees">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANAM']">
			<div id="anamnees-block" class="data-block">
				<a id="part-anamnees" class="bookmarklink"/>
				<hr/>
				<h2 class="no-bottom-margin">Anamnees</h2>
				<xsl:for-each select="urn:text">
					<xsl:for-each select="urn:paragraph/urn:content">
						<p class="text-content">
							<xsl:copy-of select="node()"/>
						</p>
					</xsl:for-each>
					<xsl:for-each select="urn:list/urn:item[@ID='ANA']/urn:content">
						<p class="text-content">
							<xsl:copy-of select="node()"/>
						</p>
					</xsl:for-each>
					<xsl:if test="number($documentVersion) &lt; 3">
						<xsl:for-each select="urn:list/urn:item[@ID='STAT']/urn:content">
							<h2>Staatus</h2>
							<p class="text-content">
								<xsl:copy-of select="node()"/>
							</p>
						</xsl:for-each>
					</xsl:if>
					<xsl:for-each select="urn:list/urn:item[@ID='ALL']/urn:content">
						<h3>Teadaolevad allergiad</h3>
						<p class="text-content">
							<xsl:copy-of select="node()"/>
						</p>
					</xsl:for-each>
				</xsl:for-each>
				<xsl:call-template name="Ravimiskeem"/>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="UuringudJaProtseduurid">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PROC']">
			<xsl:variable name="translation" select="urn:entry/urn:procedure/urn:code/urn:translation"/>
			<div id="procedures-block" class="data-block">
				<hr/>
				<a id="part-uuringud" class="bookmarklink"/>
				<h2>Uuringud ja protseduurid</h2>
				<table class="white-table table-with-list-link">
					<thead>
						<tr>
							<th>Kuupäev</th>
							<th>Uuring / protseduur</th>
							<xsl:if test="$translation">
								<th class="show-cell-in-print">Alternatiivkood</th>
							</xsl:if>
							<xsl:if test="$documentVersion >= 3">
								<th>Tulemus</th>
							</xsl:if>
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="uuring" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
							</th>
						</tr>
					</thead>
					<xsl:for-each select="urn:entry/urn:procedure">
						<tr class="info-row">
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>
								<xsl:for-each select="urn:code">
									<span class="show-text-in-print">
										<xsl:value-of select="@code"/>
										<xsl:text> - </xsl:text>
									</span>
									<xsl:value-of select="@displayName"/>
								</xsl:for-each>
							</td>
							<xsl:if test="$translation">
								<td class="show-cell-in-print">
									<p>
										<xsl:for-each select="urn:code/urn:translation">
											<xsl:value-of select="@code"/>
											<xsl:text> - </xsl:text>
											<xsl:value-of select="@displayName"/>
											<br/>
										</xsl:for-each>
									</p>
								</td>
							</xsl:if>
							<xsl:if test="$documentVersion >= 3">
								<td>
									<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='PROC']/urn:value">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<td class="hide-in-print table-text-center">
								<input id="check-uuring-{position()}" type="checkbox" class="uuring-checkbox regular-checkbox opening-checkbox"/>
								<label for="check-uuring-{position()}" class="nonselectable"/>
							</td>
						</tr>
						<tr class="tr-open">
							<td colspan="5">
								<div id="div-uuring-{position()}" class="show-in-print uuring-openable openable">
									<p class="description-text">
										<xsl:value-of select="urn:text"/>
									</p>
									<xsl:for-each select="urn:entryRelationship/urn:observationMedia/urn:value/urn:reference/@value">
										<p>
											<b>Manus: </b>
											<span>
												<xsl:value-of select="."/>
											</span>
											<br/>
										</p>
									</xsl:for-each>
								</div>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Operatsioonid">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='SUR']">
			<div id="operations-block" class="data-block">
				<a id="part-operatsioonid" class="bookmarklink"/>
				<hr/>
				<h2>Operatsioonid</h2>
				<table class="white-table table-with-list-link">
					<thead>
						<tr>
							<th>Kuupäev</th>
							<th>Operatsiooni nimetus NCSP</th>
							<th>Alternatiivkood</th>
							<th>Anesteesia liik</th>
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="operatsioon" status_text="Vaata lisavahendeid ja kirjeldusi;Peida lisavahendid ja kirjeldused">Vaata lisavahendeid ja kirjeldusi</a>
							</th>
						</tr>
					</thead>
					<xsl:for-each select="urn:entry/urn:procedure">
						<tr class="info-row">
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>
								<p>
									<xsl:value-of select="urn:code/@displayName"/>
								</p>
								<xsl:for-each select="urn:code/urn:qualifier/urn:value">
									<p>
										<xsl:value-of select="@displayName"/>
									</p>
								</xsl:for-each>
							</td>
							<td>
								<xsl:for-each select="urn:code/urn:translation">
									<xsl:value-of select="@code"/>
									<xsl:text> - </xsl:text>
									<xsl:value-of select="@displayName"/>
								</xsl:for-each>
							</td>
							<td>
								<xsl:value-of select="urn:methodCode/@displayName"/>
							</td>
							<td class="hide-in-print table-text-center">
								<input id="check-operatsioon-{position()}" type="checkbox" class="operatsioon-checkbox regular-checkbox opening-checkbox"/>
								<label for="check-operatsioon-{position()}" class="nonselectable"/>
							</td>
						</tr>
						<tr class="tr-open">
							<td colspan="5">
								<div id="div-operatsioon-{position()}" class="show-in-print operatsioon-openable openable">
									<xsl:for-each select="urn:entryRelationship/urn:supply/urn:code">
										<p class="description-text">
											<xsl:value-of select="@displayName"/>
										</p>
									</xsl:for-each>
									<xsl:for-each select="urn:text">
										<p class="wordwrap description-text">
											<xsl:value-of select="."/>
										</p>
									</xsl:for-each>
								</div>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Koloskoopia">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section/urn:component/urn:section[urn:code/@code='KOLO']">
			<div id="colposcopia-block" class="data-block">
				<a id="part-koloskoopiauuringud" class="bookmarklink"/>
				<hr/>
				<h2>Koloskoopia uuringud</h2>
				<xsl:for-each select="urn:entry">
					<xsl:variable name="proc_position" select="position()"/>
					<table class="white-table">
						<thead>
							<tr>
								<th>Uuringu kuupäev</th>
								<th>Uuring EHK järgi</th>
								<xsl:choose>
									<xsl:when test="urn:procedure/urn:entryRelationship/urn:observation/urn:code/@code = '416237000'">
										<th>Uuringu ärajäämise või katkestamise põhjus</th>
									</xsl:when>
									<xsl:when test="urn:procedure/urn:entryRelationship/urn:observation/urn:code/@code = '394908001'">
										<th>Uuringu ärajäämise või katkestamise põhjus</th>
									</xsl:when>
									<xsl:otherwise>
										<th>Soole ettevalmistuse kvaliteet</th>
										<th>Umbsoolde jõudmine</th>
										<th>Koloskoobi väljatoomise aeg minutites</th>
									</xsl:otherwise>
								</xsl:choose>
							</tr>
						</thead>
						<tr>
							<td>
								<xsl:for-each select="urn:procedure/urn:effectiveTime">
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="@value"/>
									</xsl:call-template>
								</xsl:for-each>
							</td>
							<td>
								<xsl:value-of select="urn:procedure/urn:code/@code"/>
								<xsl:text> - </xsl:text>
								<xsl:value-of select="urn:procedure/urn:code/@displayName"/>
							</td>
							<xsl:choose>
								<xsl:when test="urn:procedure/urn:entryRelationship/urn:observation/urn:code/@code = '416237000'">
									<td>
										<xsl:value-of select="urn:procedure/urn:entryRelationship/urn:observation/urn:value/@displayName"/>
									</td>
								</xsl:when>
								<xsl:when test="urn:procedure/urn:entryRelationship/urn:observation/urn:code/@code = '394908001'">
									<td>
										<xsl:value-of select="urn:procedure/urn:entryRelationship/urn:observation/urn:value/@displayName"/>
									</td>
								</xsl:when>
								<xsl:otherwise>
									<td>
										<xsl:if test="urn:procedure/urn:entryRelationship/urn:observation[urn:code/@code = 'PROC_QUAL_INDIC']">
											<xsl:value-of select="urn:procedure/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '473205007']/urn:observation/urn:value/@displayName"/>
										</xsl:if>
									</td>
									<td>
										<xsl:if test="urn:procedure/urn:entryRelationship/urn:observation[urn:code/@code = 'PROC_QUAL_INDIC']">
											<xsl:choose>
												<xsl:when test="urn:procedure/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = 'REACH_CECUM']/urn:observation/@negationInd= 'true'">
													<xsl:text>ei</xsl:text>
												</xsl:when>
												<xsl:otherwise>
													<xsl:text>jah</xsl:text>
												</xsl:otherwise>
											</xsl:choose>
										</xsl:if>
									</td>
									<td>
										<xsl:if test="urn:procedure/urn:entryRelationship/urn:observation[urn:code/@code = 'PROC_QUAL_INDIC']">
											<xsl:value-of select="urn:procedure/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = 'REM_OF_COLO']/urn:observation/urn:value/@value"/>
										</xsl:if>
									</td>
								</xsl:otherwise>
							</xsl:choose>
						</tr>
					</table>
					<xsl:choose>
						<xsl:when test="urn:procedure/urn:entryRelationship/urn:observation/urn:code/@code = '416237000'">
						</xsl:when>
						<xsl:when test="urn:procedure/urn:entryRelationship/urn:observation/urn:code/@code = '394908001'">
						</xsl:when>
						<xsl:otherwise>
							<table class="white-table table-with-list-link">
								<thead>
									<tr>
										<th>Uuringu leid</th>
										<xsl:variable name="totalPlacement_1" select="count(urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:targetSiteCode)"/>
										<xsl:if test="$totalPlacement_1 != 0">
											<th>Leiu paige</th>
										</xsl:if>
										<xsl:variable name="totalDescription_1" select="count(urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:targetSiteCode/urn:originalText)"/>
										<xsl:if test="$totalDescription_1 != 0">
											<th>Leiu paikme kirjeldus</th>
										</xsl:if>
										<xsl:variable name="totalSize_1" select="count(urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '372258008'])"/>
										<xsl:if test="$totalSize_1 != 0">
											<th>Polüübi suurus mm</th>
										</xsl:if>
										<xsl:variable name="totalShapeDescription_1" select="count(urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '300842002'])"/>
										<xsl:if test="$totalShapeDescription_1 != 0">
											<th>Polüübi kuju kirjeldus</th>
										</xsl:if>
										<xsl:variable name="totalEndoDescription_1" select="count(urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '41329004'])"/>
										<xsl:if test="$totalEndoDescription_1 != 0">
											<th>Polüübi koe endoskoopiline kirjeldus</th>
										</xsl:if>
										<xsl:variable name="totalRemoval_1" select="count(urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:procedure/urn:code/@code = '82035006'])"/>
										<xsl:if test="$totalRemoval_1 != 0">
											<th>Polüübi eemaldamise täielikkus</th>
										</xsl:if>
										<xsl:variable name="totalHisto" select="count(urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:act)"/>
										<xsl:if test="$totalHisto != 0">
											<th>Histoloogia tellimus</th>
										</xsl:if>
										<xsl:variable name="totalExactDescription_1" select="count(urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:text)"/>
										<xsl:if test="$totalExactDescription_1 != 0">
											<th class="hide-in-print table-text-center w-12">
												<a class="list-link toggle-link" block_name="koloskoopiauuring{$proc_position}" status_text="Vaata täpsustust;Peida täpsustus">Vaata täpsustust</a>
											</th>
										</xsl:if>
									</tr>
								</thead>
								<xsl:for-each select="urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']">
									<xsl:variable name="position" select="position()"/>
									<xsl:variable name="koloRows">
										<xsl:call-template name="KoloRowSpan">
											<xsl:with-param name="number" select="count(urn:observation/urn:entryRelationship[@typeCode = 'COMP'])"/>
										</xsl:call-template>
									</xsl:variable>
									<tr class="info-row">
										<td rowspan="{$koloRows}">
											<b>
												<xsl:value-of select="urn:observation/urn:value/@displayName"/>
											</b>
										</td>
										<xsl:variable name="totalPlacement_2" select="count(../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:targetSiteCode)"/>
										<xsl:if test="$totalPlacement_2 != 0">
											<td rowspan="{$koloRows}">
												<xsl:value-of select="urn:observation/urn:targetSiteCode/@displayName"/>
											</td>
										</xsl:if>
										<xsl:variable name="totalDescription_2" select="count(../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:targetSiteCode/urn:originalText)"/>
										<xsl:if test="$totalDescription_2 != 0">
											<td rowspan="{$koloRows}">
												<xsl:value-of select="urn:observation/urn:targetSiteCode/urn:originalText"/>
											</td>
										</xsl:if>
										<xsl:choose>
											<xsl:when test="urn:observation/urn:entryRelationship[@typeCode = 'COMP']">
												<xsl:for-each select="urn:observation/urn:entryRelationship[@typeCode = 'COMP']">
													<xsl:if test="position() = 1">
														<xsl:variable name="totalSize_2" select="count(../../../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '372258008'])"/>
														<xsl:if test="$totalSize_2 != 0">
															<xsl:choose>
																<xsl:when test="urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '372258008']">
																	<td>
																		<xsl:value-of select="urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '372258008']/urn:observation/urn:value/@value"/>
																	</td>
																</xsl:when>
																<xsl:otherwise>
																	<td/>
																</xsl:otherwise>
															</xsl:choose>
														</xsl:if>
														<xsl:variable name="totalShapeDescription_2" select="count(../../../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '300842002'])"/>
														<xsl:if test="$totalShapeDescription_2 != 0">
															<xsl:choose>
																<xsl:when test="urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '300842002']">
																	<td>
																		<xsl:value-of select="urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '300842002']/urn:observation/urn:value/@displayName"/>
																	</td>
																</xsl:when>
																<xsl:otherwise>
																	<td/>
																</xsl:otherwise>
															</xsl:choose>
														</xsl:if>
														<xsl:variable name="totalEndoDescription_2" select="count(../../../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '41329004'])"/>
														<xsl:if test="$totalEndoDescription_2 != 0">
															<xsl:choose>
																<xsl:when test="urn:observation/urn:code/@code = '41329004'">
																	<td>
																		<xsl:value-of select="urn:observation/urn:value/@displayName"/>
																	</td>
																</xsl:when>
																<xsl:otherwise>
																	<td/>
																</xsl:otherwise>
															</xsl:choose>
														</xsl:if>
														<xsl:variable name="totalRemoval_2" select="count(../../../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:procedure/urn:code/@code = '82035006'])"/>
														<xsl:if test="$totalRemoval_2 != 0">
															<xsl:choose>
																<xsl:when test="urn:observation/urn:entryRelationship[urn:procedure/urn:code/@code = '82035006']">
																	<td>
																		<xsl:value-of select="urn:observation/urn:entryRelationship[urn:procedure/urn:code/@code = '82035006']/urn:procedure/urn:methodCode/@displayName"/>
																	</td>
																</xsl:when>
																<xsl:otherwise>
																	<td/>
																</xsl:otherwise>
															</xsl:choose>
														</xsl:if>
													</xsl:if>
												</xsl:for-each>
											</xsl:when>
											<xsl:otherwise>
												<xsl:variable name="totalSize_3" select="count(../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '372258008'])"/>
												<xsl:if test="$totalSize_3 != 0">
													<td/>
												</xsl:if>
												<xsl:variable name="totalShapeDescription_3" select="count(../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '300842002'])"/>
												<xsl:if test="$totalShapeDescription_3 != 0">
													<td/>
												</xsl:if>
												<xsl:variable name="totalEndoDescription_3" select="count(../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '41329004'])"/>
												<xsl:if test="$totalEndoDescription_3 != 0">
													<td/>
												</xsl:if>
												<xsl:variable name="totalRemoval_3" select="count(../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:procedure/urn:code/@code = '82035006'])"/>
												<xsl:if test="$totalRemoval_3 != 0">
													<td/>
												</xsl:if>
											</xsl:otherwise>
										</xsl:choose>
										<xsl:variable name="totalHisto_2" select="count(../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:act)"/>
										<xsl:if test="$totalHisto_2 != 0">
											<td rowspan="{$koloRows}">
												<xsl:if test="urn:observation/urn:entryRelationship/urn:act">
													<xsl:choose>
														<xsl:when test="urn:observation/urn:entryRelationship/urn:act/@negationInd = 'true'">
															<xsl:text>ei</xsl:text>
														</xsl:when>
														<xsl:otherwise>
															<xsl:text>jah</xsl:text>
														</xsl:otherwise>
													</xsl:choose>
												</xsl:if>
											</td>
										</xsl:if>
										<xsl:variable name="totalExactDescription_2" select="count(../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:text)"/>
										<xsl:if test="$totalExactDescription_2 != 0">
											<td rowspan="{$koloRows}" class="hide-in-print table-text-center">
												<xsl:if test="urn:observation/urn:text">
													<input id="check-koloskoopiauuring-{$position}{$proc_position}" type="checkbox" class="koloskoopiauuring{$proc_position}-checkbox regular-checkbox opening-checkbox"/>
													<label for="check-koloskoopiauuring-{$position}{$proc_position}" class="nonselectable"/>
												</xsl:if>
											</td>
										</xsl:if>
									</tr>
									<xsl:for-each select="urn:observation/urn:entryRelationship[@typeCode = 'COMP']">
										<xsl:if test="position() > 1">
											<tr>
												<td>
													<xsl:value-of select="urn:observation/urn:entryRelationship[2]/urn:observation/urn:value/@value"/>
												</td>
												<td>
													<xsl:value-of select="urn:observation/urn:entryRelationship[1]/urn:observation/urn:value/@displayName"/>
												</td>
												<td>
													<xsl:value-of select="urn:observation/urn:value/@displayName"/>
												</td>
												<td>
													<xsl:value-of select="urn:observation/urn:entryRelationship[3]/urn:procedure/urn:methodCode/@displayName"/>
												</td>
											</tr>
										</xsl:if>
									</xsl:for-each>
									<xsl:for-each select="urn:observation/urn:text">
										<tr class="tr-open">
											<td colspan="9">
												<div id="div-koloskoopiauuring-{$position}{$proc_position}" class="show-in-print koloskoopiauuring{$proc_position}-openable openable">
													<b>
														<xsl:text>Uuringu leiu täpsustus: </xsl:text>
													</b>
													<xsl:value-of select="."/>
												</div>
											</td>
										</tr>
									</xsl:for-each>
								</xsl:for-each>
							</table>
							<xsl:for-each select="urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = '116224001']">
								<table class="white-table">
									<tr class="info-row">
										<th>
											Uuringu tüsistused
										</th>
										<xsl:if test="urn:observation/urn:text">
											<th class="hide-in-print table-text-center w-12">
												<a class="list-link toggle-link" block_name="koloskoopiauuringtysistused{$proc_position}" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
											</th>
										</xsl:if>
									</tr>
									<xsl:variable name="Tysistused" select="count(urn:observation/urn:value)"/>
									<xsl:for-each select="urn:observation/urn:value">
										<tr class="info-row">
											<td>
												<xsl:value-of select="@displayName"/>
											</td>
											<xsl:if test="position() = 1">
												<xsl:if test="../urn:text">
													<td rowspan="{$Tysistused}" class="hide-in-print table-text-center">
														<input id="check-koloskoopiauuringtysistused-{$proc_position}" type="checkbox" class="koloskoopiauuringtysistused{$proc_position}-checkbox regular-checkbox opening-checkbox"/>
														<label for="check-koloskoopiauuringtysistused-{$proc_position}" class="nonselectable"/>
													</td>
												</xsl:if>
											</xsl:if>
										</tr>
									</xsl:for-each>
									<xsl:if test="urn:observation/urn:text">
										<tr class="tr-open">
											<td colspan="2">
												<div id="div-koloskoopiauuringtysistused-{$proc_position}" class="show-in-print koloskoopiauuringtysistused{$proc_position}-openable openable">
													<b>
														<xsl:text>Uuringu tüsistuste kirjeldus: </xsl:text>
													</b>
													<xsl:value-of select="urn:observation/urn:text"/>
												</div>
											</td>
										</tr>
									</xsl:if>
								</table>
							</xsl:for-each>
							<xsl:for-each select="urn:procedure/urn:code">
								<table class="white-table">
									<xsl:variable name="Ravimenetlused" select="count(urn:qualifier)"/>
									<tr class="info-row">
										<th>
											Ravimenetlused, seotud teenused<br/>
											Uuring EHK järgi
										</th>
										<xsl:if test="urn:originalText">
											<th class="hide-in-print table-text-center w-12">
												<a class="list-link toggle-link" block_name="koloskoopiauuringravimenetlus{$proc_position}" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
											</th>
										</xsl:if>
									</tr>
									<xsl:if test="$Ravimenetlused = 0">
										<tr class="info-row">
											<td>
												-
											</td>
											<xsl:if test="urn:originalText">
												<td class="hide-in-print table-text-center">
													<input id="check-koloskoopiauuringravimenetlus-{$proc_position}" type="checkbox" class="koloskoopiauuringravimenetlus{$proc_position}-checkbox regular-checkbox opening-checkbox"/>
													<label for="check-koloskoopiauuringravimenetlus-{$proc_position}" class="nonselectable"/>
												</td>
											</xsl:if>
										</tr>
									</xsl:if>
									<xsl:for-each select="urn:qualifier">
										<xsl:choose>
											<xsl:when test="position() = 1">
												<tr class="info-row">
													<td>
														<xsl:value-of select="urn:value/@code"/>
														<xsl:text> - </xsl:text>
														<xsl:value-of select="urn:value/@displayName"/>
													</td>
													<xsl:if test="../urn:originalText">
														<td rowspan="{$Ravimenetlused}" class="hide-in-print table-text-center">
															<input id="check-koloskoopiauuringravimenetlus-{$proc_position}" type="checkbox" class="koloskoopiauuringravimenetlus{$proc_position}-checkbox regular-checkbox opening-checkbox"/>
															<label for="check-koloskoopiauuringravimenetlus-{$proc_position}" class="nonselectable"/>
														</td>
													</xsl:if>
												</tr>
											</xsl:when>
											<xsl:otherwise>
												<tr class="info-row">
													<td>
														<xsl:value-of select="urn:value/@code"/>
														<xsl:text> - </xsl:text>
														<xsl:value-of select="urn:value/@displayName"/>
													</td>
												</tr>
											</xsl:otherwise>
										</xsl:choose>
									</xsl:for-each>
									<xsl:if test="urn:originalText">
										<tr class="tr-open">
											<td colspan="2">
												<div id="div-koloskoopiauuringravimenetlus-{$proc_position}" class="show-in-print koloskoopiauuringravimenetlus{$proc_position}-openable openable">
													<b>
														<xsl:text>Ravimenetluse kirjeldus: </xsl:text>
													</b>
													<xsl:value-of select="."/>
												</div>
											</td>
										</tr>
									</xsl:if>
								</table>
							</xsl:for-each>
							<xsl:for-each select="urn:procedure/urn:performer">
								<table class="white-table">
									<tr class="tr-open">
										<td colspan="2">
											<div class="openable show-block">
												<p>
													<xsl:for-each select="urn:assignedEntity/urn:assignedPerson/urn:name">
														<b>Teostaja: </b>
														<span>
															<xsl:call-template name="Nimi">
																<xsl:with-param name="nimi" select="."/>
															</xsl:call-template>
															<xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
																<xsl:text> (</xsl:text>
																<xsl:value-of select="@extension"/>
																<xsl:text>)</xsl:text>
															</xsl:for-each>
														</span>
													</xsl:for-each>
													<br/>
													<xsl:for-each select="urn:assignedEntity/ext:asLicencedEntity/ext:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.1.4.')]">
														<b>Eriala: </b>
														<span>
															<xsl:value-of select="@extension"/>
															<xsl:text> - </xsl:text>
															<xsl:value-of select="@assigningAuthorityName"/>
														</span>
													</xsl:for-each>
													<br/>
													<xsl:for-each select="urn:assignedEntity/urn:representedOrganization/urn:name">
														<b>Tervishoiuasutus: </b>
														<span>
															<xsl:value-of select="."/>
															<xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
																<xsl:text> (</xsl:text>
																<xsl:value-of select="@extension"/>
																<xsl:text>)</xsl:text>
															</xsl:for-each>
														</span>
													</xsl:for-each>
												</p>
											</div>
										</td>
									</tr>
								</table>
							</xsl:for-each>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:for-each>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="KoloRowSpan">
		<xsl:param name="number"/>
		<xsl:choose>
			<xsl:when test="$number = 0">
				<xsl:value-of select="1"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:value-of select="$number"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="RadioloogiaUuringud">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RG_PROC']">
			<div id="radiology-block" class="data-block">
				<a id="part-radioloogiauuringud" class="bookmarklink"/>
				<hr/>
				<h2>Radioloogilised uuringud</h2>
				<table class="white-table table-with-list-link">
					<thead>
						<tr>
							<th>Kuupäev</th>
							<th>Uuring EHK järgi</th>
							<th class="show-cell-in-print">Radioloogiline uuring</th>
							<xsl:if test="number($documentVersion) >= 3">
								<th>Uuringu liik</th>
							</xsl:if>
							<xsl:choose>
								<xsl:when test="number($documentVersion) >= 3">
									<th>Kehapiirkond</th>
								</xsl:when>
								<xsl:otherwise>
									<th>Uuringu paige</th>
								</xsl:otherwise>
							</xsl:choose>
							<th>Tulemus</th>
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="radioloogiaulesvote" status_text="Vaata ülesvõtte andmeid;Peida ülesvõtte andmed">Vaata ülesvõtte andmeid</a>
							</th>
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="radioloogiauuring" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
							</th>
						</tr>
					</thead>
					<xsl:for-each select="urn:entry">
						<xsl:variable name="index" select="position()"/>
						<xsl:for-each select="urn:observation">
							<tr class="info-row">
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
								<td class="ehk-table-container">
									<table class="radiology-ehk-table">
										<xsl:for-each select="urn:code[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.')]">
											<tr>
												<td>
													<xsl:value-of select="@code"/>
													<xsl:text> - </xsl:text>
													<xsl:value-of select="@displayName"/>
													<xsl:if test="count(urn:qualifier/urn:value[@code=../../@code])>0">
														<xsl:text> ( x </xsl:text>
														<xsl:value-of select="count(urn:qualifier/urn:value[@code=../../@code]) + count(@code)"/>
														<xsl:text> ) </xsl:text>
													</xsl:if>
												</td>
											</tr>
										</xsl:for-each>
										<xsl:for-each select="urn:code[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.')]/urn:qualifier[not(urn:value/@code = preceding-sibling::urn:qualifier/urn:value/@code)]">
											<xsl:variable name="qualifierCode" select="urn:value/@code"/>
											<xsl:if test="urn:value[@code !=../../@code]">
												<tr>
													<td>
														<xsl:value-of select="urn:value/@code"/>
														<xsl:text> - </xsl:text>
														<xsl:value-of select="urn:value/@displayName"/>
														<xsl:if test="count(../urn:qualifier/urn:value[@code = $qualifierCode])>1">
															<xsl:text> ( x </xsl:text>
															<xsl:value-of select="count(../urn:qualifier/urn:value[@code = $qualifierCode])"/>
															<xsl:text> ) </xsl:text>
														</xsl:if>
													</td>
												</tr>
											</xsl:if>
										</xsl:for-each>
									</table>
								</td>
								<td class="show-cell-in-print">
									<xsl:for-each select="urn:code[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.')]/urn:translation">
										<span class="show-text-in-print">
											<xsl:value-of select="@code"/>
											<xsl:text> - </xsl:text>
										</span>
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
								<xsl:if test="number($documentVersion) >= 3">
									<td>
										<xsl:for-each select="urn:methodCode">
											<xsl:value-of select="@displayName"/>
										</xsl:for-each>
									</td>
								</xsl:if>
								<td>
									<xsl:for-each select="urn:targetSiteCode">
										<xsl:choose>
											<xsl:when test="count(urn:qualifier) >= 1">
												<xsl:value-of select="@displayName"/>
												<xsl:text> - </xsl:text>
												<xsl:for-each select="urn:qualifier">
													<xsl:value-of select="urn:value/@displayName"/>
													<xsl:if test="position() != last()">
														<xsl:text>, </xsl:text>
													</xsl:if>
												</xsl:for-each>
											</xsl:when>
											<xsl:otherwise>
												<xsl:value-of select="@displayName"/>
											</xsl:otherwise>
										</xsl:choose>
										<xsl:if test="position() != last()">
											<xsl:text>, </xsl:text>
										</xsl:if>
									</xsl:for-each>
								</td>
								<td>
									<xsl:for-each select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.262.')]">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
								<td class="hide-in-print table-text-center">
									<input id="check-radioloogiaulesvote-{$index}" type="checkbox" class="radioloogiaulesvote-checkbox regular-checkbox opening-checkbox"/>
									<label for="check-radioloogiaulesvote-{$index}" class="nonselectable"/>
								</td>
								<td class="hide-in-print table-text-center">
									<input id="check-radioloogiauuring-{$index}" type="checkbox" class="radioloogiauuring-checkbox regular-checkbox opening-checkbox"/>
									<label for="check-radioloogiauuring-{$index}" class="nonselectable"/>
								</td>
							</tr>
							<tr class="tr-open">
								<td colspan="8">
									<div id="div-radioloogiauuring-{$index}" class="show-in-print radioloogiauuring-openable openable">
										<xsl:for-each select="urn:entryRelationship[urn:observation/urn:code/@code='PROC']">
											<xsl:for-each select="urn:observation">
												<xsl:for-each select="urn:text">
													<p class="description-text">
														<xsl:value-of select="."/>
													</p>
												</xsl:for-each>
												<xsl:for-each select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.262.')]">
													<p>
														<b>Tulemus: </b>
														<xsl:value-of select="@displayName"/>
														<br/>
													</p>
												</xsl:for-each>
												<xsl:for-each select="urn:performer">
													<p>
														<xsl:for-each select="urn:assignedEntity/urn:assignedPerson/urn:name">
															<b>Hindaja: </b>
															<span>
																<xsl:call-template name="Nimi">
																	<xsl:with-param name="nimi" select="."/>
																</xsl:call-template>
																<xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
																	<xsl:text> (</xsl:text>
																	<xsl:value-of select="@extension"/>
																	<xsl:text>)</xsl:text>
																</xsl:for-each>
															</span>
															<br/>
														</xsl:for-each>
														<xsl:for-each select="urn:assignedEntity/ext:asLicencedEntity/ext:id[@root='1.3.6.1.4.1.28284.6.2.1.4.1']">
															<b>Eriala: </b>
															<span>
																<xsl:value-of select="@extension"/>
																<xsl:text> - </xsl:text>
																<xsl:value-of select="@assigningAuthorityName"/>
															</span>
															<br/>
														</xsl:for-each>
														<xsl:for-each select="urn:assignedEntity/urn:representedOrganization/urn:name">
															<b>Tervishoiuasutus: </b>
															<span>
																<xsl:value-of select="."/>
																<xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
																	<xsl:text> (</xsl:text>
																	<xsl:value-of select="@extension"/>
																	<xsl:text>)</xsl:text>
																</xsl:for-each>
															</span>
															<br/>
														</xsl:for-each>
														<xsl:for-each select="urn:time">
															<b>Hindamise aeg: </b>
															<span>
																<xsl:call-template name="Kuupäev">
																	<xsl:with-param name="kuupäev" select="@value"/>
																</xsl:call-template>
															</span>
															<br/>
														</xsl:for-each>
													</p>
												</xsl:for-each>
											</xsl:for-each>
										</xsl:for-each>
									</div>
								</td>
							</tr>
							<tr class="tr-open">
								<td colspan="8">
									<div id="div-radioloogiaulesvote-{$index}" class="show-in-print radioloogiaulesvote-openable openable">
										<p>
											<xsl:for-each select="urn:id[@root='1.3.6.1.4.1.28284.6.2.4.90']">
												<b>Accession number: </b>
												<xsl:value-of select="@extension"/>
												<br/>
											</xsl:for-each>
											<xsl:for-each select="urn:id[@root='1.3.6.1.4.1.28284.6.2.4.38']">
												<b>SUID: </b>
												<xsl:value-of select="@extension"/>
												<br/>
											</xsl:for-each>
										</p>
										<p>
											<xsl:choose>
												<xsl:when test="urn:entryRelationship/urn:observation[urn:code/@code='RAD']/urn:text">
													<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='RAD']/urn:text">
														<b>Kiirgusdoos: </b>
														<xsl:value-of select="text()"/>
														<br/>
													</xsl:for-each>
												</xsl:when>
												<xsl:otherwise>
													<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='RAD']/urn:value">
														<b>Kiirgusdoos: </b>
														<xsl:value-of select="@value"/>
														<xsl:text> </xsl:text>
														<xsl:value-of select="@unit"/>
														<br/>
													</xsl:for-each>
												</xsl:otherwise>
											</xsl:choose>
											<xsl:for-each select="urn:author/urn:assignedAuthor/urn:id[@root='1.3.6.1.4.1.3516.13.3.1.1.2.7.17']">
												<b>Seadme number: </b>
												<xsl:value-of select="@extension"/>
												<br/>
											</xsl:for-each>
											<xsl:for-each select="urn:author/urn:assignedAuthor/urn:assignedAuthoringDevice/urn:manufacturerModelName">
												<b>Seadme tüüp: </b>
												<xsl:value-of select="."/>
												<br/>
											</xsl:for-each>
										</p>
										<xsl:for-each select="urn:performer/urn:assignedEntity">
											<p>
												<xsl:for-each select="urn:assignedPerson/urn:name">
													<b>Teostaja: </b>
													<span>
														<xsl:call-template name="Nimi">
															<xsl:with-param name="nimi" select="."/>
														</xsl:call-template>
														<xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.2.')]">
															<xsl:text> (</xsl:text>
															<xsl:value-of select="@extension"/>
															<xsl:text>)</xsl:text>
														</xsl:for-each>
													</span>
													<br/>
												</xsl:for-each>
												<xsl:for-each select="urn:representedOrganization/urn:name">
													<b>Tervishoiuasutus: </b>
													<span>
														<xsl:value-of select="."/>
														<xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
															<xsl:text> (</xsl:text>
															<xsl:value-of select="@extension"/>
															<xsl:text>)</xsl:text>
														</xsl:for-each>
													</span>
												</xsl:for-each>
											</p>
										</xsl:for-each>
									</div>
								</td>
							</tr>
						</xsl:for-each>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="PatoloogiaUuringud">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PAT_PROC']">
			<div id="patology-block" class="data-block">
				<a id="part-patoloogiauuringud" class="bookmarklink"/>
				<hr/>
				<h2>Patoloogia uuringud</h2>
				<table class="white-table table-with-list-link">
					<thead>
						<tr>
							<th>Proovivõtmise kuupäev</th>
							<xsl:if test="number($documentVersion) &lt; 3">
								<th>
									Uuring
									<span class="show-text-in-print"> LOINC järgi</span>
								</th>
							</xsl:if>
							<th class="show-cell-in-print">Uuring EHK järgi</th>
							<th>Uuringu paige</th>
							<th>Proovimaterjal</th>
							<!--<th>Proovimaterjali adekvaatsus</th>-->
							<xsl:if test="number($documentVersion) &lt; 3">
								<th>Tulemus</th>
							</xsl:if>
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="patoloogiauuring" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
							</th>
						</tr>
					</thead>
					<xsl:for-each select="urn:entry">
						<xsl:variable name="index" select="position()"/>
						<xsl:variable name="rows">
							<xsl:choose>
								<xsl:when test="count(urn:observation/urn:value) &gt; count(urn:observation/urn:code/urn:translation)">
									<xsl:value-of select="count(urn:observation/urn:value)"/>
								</xsl:when>
								<xsl:when test="count(urn:observation/urn:code/urn:translation) &gt; 0">
									<xsl:value-of select="count(urn:observation/urn:code/urn:translation)"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:value-of select="1"/>
								</xsl:otherwise>
							</xsl:choose>
						</xsl:variable>
						<xsl:for-each select="urn:observation">
							<tr class="info-row">
								<td rowspan="{$rows}">
									<xsl:for-each select="ext:specimen/ext:productOf/ext:process">
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="ext:effectiveTime/@value"/>
										</xsl:call-template>
									</xsl:for-each>
								</td>
								<xsl:if test="number($documentVersion) &lt; 3">
									<td rowspan="{$rows}">
										<xsl:for-each select="urn:code">
											<span class="show-text-in-print">
												<xsl:value-of select="@code"/>
												<xsl:text> - </xsl:text>
											</span>
											<xsl:value-of select="@displayName"/>
										</xsl:for-each>
									</td>
								</xsl:if>
								<xsl:for-each select="urn:code/urn:translation[1]">
									<xsl:choose>
										<xsl:when test="position() = count(../urn:translation)">
											<td rowspan="{$rows}" class="show-cell-in-print">
												<xsl:value-of select="@code"/>
												<xsl:text> - </xsl:text>
												<xsl:value-of select="@displayName"/>
											</td>
										</xsl:when>
										<xsl:otherwise>
											<td class="show-cell-in-print">
												<xsl:value-of select="@code"/>
												<xsl:text> - </xsl:text>
												<xsl:value-of select="@displayName"/>
											</td>
										</xsl:otherwise>
									</xsl:choose>
								</xsl:for-each>
								<xsl:if test="not(urn:code/urn:translation)">
									<td rowspan="{$rows}" class="show-cell-in-print">
										&#160;
									</td>
								</xsl:if>
								<td rowspan="{$rows}">
									<xsl:for-each select="ext:specimen/ext:productOf/ext:process/ext:targetSiteCode">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
								<td rowspan="{$rows}">
									<xsl:for-each select="ext:specimen">
										<xsl:value-of select="ext:specimenNatural/ext:code/@displayName"/>
									</xsl:for-each>
								</td>
								<!--
								<td rowspan="{$rows}">
									<xsl:for-each select="ext:specimen/ext:subjectOf1/ext:specimenObservationEvent[ext:code/@code='SPECVALUE']/ext:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.271.')]">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
								-->
								<xsl:if test="number($documentVersion) &lt; 3">
									<xsl:for-each select="urn:value[1]">
										<xsl:choose>
											<xsl:when test="position() = count(../urn:value)">
												<td rowspan="{$rows}">
													<xsl:value-of select="@displayName"/>
												</td>
											</xsl:when>
											<xsl:otherwise>
												<td>
													<xsl:value-of select="@displayName"/>
												</td>
											</xsl:otherwise>
										</xsl:choose>
									</xsl:for-each>
								</xsl:if>
								<td rowspan="{$rows}" class="hide-in-print table-text-center">
									<input id="check-patoloogiauuring-{$index}" type="checkbox" class="patoloogiauuring-checkbox regular-checkbox opening-checkbox"/>
									<label for="check-patoloogiauuring-{$index}" class="nonselectable"/>
								</td>
							</tr>
							<xsl:choose>
								<xsl:when test="count(urn:value) &gt; count(urn:code/urn:translation)">
									<xsl:for-each select="urn:value">
										<xsl:variable name="position" select="position()"/>
										<xsl:if test="position() > 1">
											<tr class="info-row">
												<xsl:choose>
													<xsl:when test="position() &lt; count(../urn:code/urn:translation)">
														<td class="show-cell-in-print">
															<xsl:value-of select="../urn:code/urn:translation[$position]/@code"/>
															<xsl:text> - </xsl:text>
															<xsl:value-of select="../urn:code/urn:translation[$position]/@displayName"/>
														</td>
													</xsl:when>
													<xsl:when test="position() = count(../urn:code/urn:translation)">
														<xsl:variable name="lastCell">
															<xsl:value-of select="$rows - position() + 1"/>
														</xsl:variable>
														<td rowspan="{$lastCell}" class="show-cell-in-print">
															<xsl:value-of select="../urn:code/urn:translation[$position]/@code"/>
															<xsl:text> - </xsl:text>
															<xsl:value-of select="../urn:code/urn:translation[$position]/@displayName"/>
														</td>
													</xsl:when>
													<xsl:otherwise>
													</xsl:otherwise>
												</xsl:choose>
												<xsl:if test="number($documentVersion) &lt; 3">
													<td>
														<xsl:value-of select="@displayName"/>
													</td>
												</xsl:if>
											</tr>
										</xsl:if>
									</xsl:for-each>
								</xsl:when>
								<xsl:otherwise>
									<xsl:for-each select="urn:code/urn:translation">
										<xsl:variable name="position" select="position()"/>
										<xsl:if test="position() > 1">
											<tr class="info-row">
												<td class="show-cell-in-print">
													<xsl:value-of select="@code"/>
													<xsl:text> - </xsl:text>
													<xsl:value-of select="@displayName"/>
												</td>
												<xsl:if test="number($documentVersion) &lt; 3">
													<xsl:choose>
														<xsl:when test="position() &lt; count(../../urn:value)">
															<td>
																<xsl:value-of select="../../urn:value[$position]/@displayName"/>
															</td>
														</xsl:when>
														<xsl:when test="position() = count(../../urn:value)">
															<xsl:variable name="lastCell">
																<xsl:value-of select="$rows - position() + 1"/>
															</xsl:variable>
															<td rowspan="{$lastCell}">
																<xsl:value-of select="../../urn:value[$position]/@displayName"/>
															</td>
														</xsl:when>
														<xsl:otherwise>
														</xsl:otherwise>
													</xsl:choose>
												</xsl:if>
											</tr>
										</xsl:if>
									</xsl:for-each>
								</xsl:otherwise>
							</xsl:choose>
							<tr class="tr-open">
								<td colspan="8">
									<div id="div-patoloogiauuring-{$index}" class="show-in-print patoloogiauuring-openable openable">
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='PROC']">
											<xsl:for-each select="urn:text">
												<p class="description-text">
													<xsl:value-of select="."/>
												</p>
											</xsl:for-each>
											<xsl:for-each select="urn:performer">
												<p>
													<xsl:for-each select="urn:assignedEntity/urn:assignedPerson/urn:name">
														<b>Hindaja: </b>
														<span>
															<xsl:call-template name="Nimi">
																<xsl:with-param name="nimi" select="."/>
															</xsl:call-template>
															<xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
																<xsl:text> (</xsl:text>
																<xsl:value-of select="@extension"/>
																<xsl:text>)</xsl:text>
															</xsl:for-each>
														</span>
														<br/>
													</xsl:for-each>
													<xsl:for-each select="urn:assignedEntity/ext:asLicencedEntity/ext:id[@root='1.3.6.1.4.1.28284.6.2.1.4.1']">
														<b>Eriala: </b>
														<span>
															<xsl:value-of select="@extension"/>
															<xsl:text> - </xsl:text>
															<xsl:value-of select="@assigningAuthorityName"/>
														</span>
														<br/>
													</xsl:for-each>
													<xsl:for-each select="urn:assignedEntity/urn:representedOrganization/urn:name">
														<b>Tervishoiuasutus: </b>
														<span>
															<xsl:value-of select="."/>
															<xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
																<xsl:text> (</xsl:text>
																<xsl:value-of select="@extension"/>
																<xsl:text>)</xsl:text>
															</xsl:for-each>
														</span>
														<br/>
													</xsl:for-each>
													<xsl:for-each select="urn:time">
														<b>Hindamise aeg: </b>
														<span>
															<xsl:call-template name="Kuupäev">
																<xsl:with-param name="kuupäev" select="@value"/>
															</xsl:call-template>
														</span>
														<br/>
													</xsl:for-each>
												</p>
											</xsl:for-each>
										</xsl:for-each>
									</div>
								</td>
							</tr>
						</xsl:for-each>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Märkused">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='INFO']/urn:text/urn:paragraph[@ID='INFO']/urn:content">
			<div id="markused" class="data-block print-toggle">
				<hr/>
				<a id="part-markused" class="bookmarklink"/>
				<h2 class="mainheader">Märkused</h2>
				<p class="text-content">
					<xsl:value-of select="."/>
				</p>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Raviarst">
		<xsl:for-each select="urn:author">
			<div class="data-block print-together">
				<hr/>
				<xsl:for-each select="urn:assignedAuthor/urn:assignedPerson/urn:name">
					<div class="w-50 left">
						<h2 class="sub-header">Raviarst/koostaja</h2>
						<h2 class="no-top-padding">
							<span class="blue-text">
								<xsl:call-template name="Nimi">
									<xsl:with-param name="nimi" select="."/>
								</xsl:call-template>
							</span>
							<xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
								<xsl:text> (</xsl:text>
								<xsl:value-of select="@extension"/>
								<xsl:text>)</xsl:text>
							</xsl:for-each>
						</h2>
					</div>
				</xsl:for-each>
				<table class="small-table left top-margin">
					<xsl:for-each select="urn:assignedAuthor/urn:telecom[starts-with(@value, 'tel:')]">
						<tr class="bigger-text">
							<td>
								<b>Telefon: </b>
								<span>
									<xsl:value-of select="substring-after(@value, 'tel:')"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:assignedAuthor/urn:telecom[starts-with(@value, 'mailto:')]">
						<tr class="bigger-text">
							<td>
								<b>Email: </b>
								<a>
									<xsl:attribute name="href"><xsl:value-of select="@value"/></xsl:attribute>
									<xsl:value-of select="substring-after(@value, 'mailto:')"/>
								</a>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:assignedAuthor/ext:asLicencedEntity/ext:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.1.4.')]">
						<tr>
							<td>
								<b>Eriala: </b>
								<span>
									<xsl:value-of select="@extension"/>
									<xsl:text> - </xsl:text>
									<xsl:value-of select="@assigningAuthorityName"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:assignedAuthor/urn:representedOrganization">
						<xsl:for-each select="urn:name">
							<tr>
								<td>
									<b>Tervishoiuasutus: </b>
									<span>
										<xsl:value-of select="."/>
										<xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
											<xsl:text> (</xsl:text>
											<xsl:value-of select="@extension"/>
											<xsl:text>)</xsl:text>
										</xsl:for-each>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:addr">
							<tr>
								<td class="show-cell-in-print">
									<b>Aadress: </b>
									<span>
										<xsl:call-template name="Aadress">
											<xsl:with-param name="addr" select="."/>
										</xsl:call-template>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:telecom[starts-with(@value, 'tel:')]">
							<tr>
								<td class="show-cell-in-print">
									<b>Telefon: </b>
									<span>
										<xsl:value-of select="substring-after(@value, 'tel:')"/>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:telecom[starts-with(@value, 'mailto:')]">
							<tr>
								<td class="show-cell-in-print">
									<b>Email: </b>
									<span>
										<a>
											<xsl:attribute name="href"><xsl:value-of select="@value"/></xsl:attribute>
											<xsl:value-of select="substring-after(@value, 'mailto:')"/>
										</a>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:telecom[starts-with(@value, 'fax:')]">
							<tr>
								<td class="show-cell-in-print">
									<b>Faks: </b>
									<span>
										<xsl:value-of select="substring-after(@value, 'fax:')"/>
									</span>
								</td>
							</tr>
						</xsl:for-each>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Suunaja">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'REF']/urn:entry/urn:act/urn:performer">
			<div class="data-block print-together">
				<hr/>
				<div class="w-50 left">
					<h2 class="sub-header">Suunaja</h2>
					<xsl:for-each select="urn:assignedEntity/urn:assignedPerson/urn:name">
						<h2 class="no-top-padding">
							<span class="blue-text">
								<xsl:call-template name="Nimi">
									<xsl:with-param name="nimi" select="."/>
								</xsl:call-template>
							</span>
							<xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
								<xsl:text> (</xsl:text>
								<xsl:value-of select="@extension"/>
								<xsl:text>)</xsl:text>
							</xsl:for-each>
						</h2>
					</xsl:for-each>
				</div>
				<table class="small-table left top-margin">
					<xsl:for-each select="urn:assignedEntity/urn:telecom[starts-with(@value, 'tel:')]">
						<tr class="bigger-text">
							<td>
								<b>Telefon: </b>
								<span>
									<xsl:value-of select="substring-after(@value, 'tel:')"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:assignedEntity/urn:telecom[starts-with(@value, 'mailto:')]">
						<tr class="bigger-text">
							<td>
								<b>Email: </b>
								<a>
									<xsl:attribute name="href"><xsl:value-of select="@value"/></xsl:attribute>
									<xsl:value-of select="substring-after(@value, 'mailto:')"/>
								</a>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:assignedEntity/ext:asLicencedEntity/ext:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.1.4.')]">
						<tr>
							<td>
								<b>Eriala: </b>
								<span>
									<xsl:value-of select="@extension"/>
									<xsl:text> - </xsl:text>
									<xsl:value-of select="@assigningAuthorityName"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:assignedEntity/urn:representedOrganization">
						<xsl:for-each select="urn:name">
							<tr>
								<td>
									<b>Tervishoiuasutus: </b>
									<span>
										<xsl:value-of select="."/>
										<xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
											<xsl:text> (</xsl:text>
											<xsl:value-of select="@extension"/>
											<xsl:text>)</xsl:text>
										</xsl:for-each>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:addr">
							<tr>
								<td class="show-cell-in-print">
									<b>Aadress: </b>
									<span>
										<xsl:call-template name="Aadress">
											<xsl:with-param name="addr" select="."/>
										</xsl:call-template>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:telecom[starts-with(@value, 'tel:')]">
							<tr>
								<td class="show-cell-in-print">
									<b>Telefon: </b>
									<span>
										<xsl:value-of select="substring-after(@value, 'tel:')"/>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:telecom[starts-with(@value, 'mailto:')]">
							<tr>
								<td class="show-cell-in-print">
									<b>Email: </b>
									<span>
										<a>
											<xsl:attribute name="href"><xsl:value-of select="@value"/></xsl:attribute>
											<xsl:value-of select="substring-after(@value, 'mailto:')"/>
										</a>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:telecom[starts-with(@value, 'fax:')]">
							<tr>
								<td class="show-cell-in-print">
									<b>Faks: </b>
									<span>
										<xsl:value-of select="substring-after(@value, 'fax:')"/>
									</span>
								</td>
							</tr>
						</xsl:for-each>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Patsient">
		<xsl:for-each select="urn:recordTarget/urn:patientRole/urn:patient">
			<div class="data-block print-together">
				<hr/>
				<div class="w-50 left">
					<h2 class="sub-header">Patsient</h2>
					<h2 class="no-top-padding">
						<span class="blue-text">
							<xsl:call-template name="Nimi">
								<xsl:with-param name="nimi" select="urn:name"/>
							</xsl:call-template>
						</span>
						<xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.2.')]">
							<xsl:text> (</xsl:text>
							<xsl:value-of select="@extension"/>
							<xsl:text>)</xsl:text>
						</xsl:for-each>
					</h2>
				</div>
				<table class="small-table left top-margin">
					<xsl:for-each select="urn:administrativeGenderCode">
						<tr>
							<td class="show-cell-in-print">
								<b>Sugu: </b>
								<span>
									<xsl:value-of select="@displayName"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:birthTime">
						<tr>
							<td>
								<b>Sünniaeg: </b>
								<span>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="@value"/>
									</xsl:call-template>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="../urn:telecom[starts-with(@value, 'tel:')]">
						<tr>
							<td>
								<b>Telefon: </b>
								<span>
									<xsl:value-of select="substring-after(@value, 'tel:')"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="../urn:telecom[starts-with(@value, 'mailto:')]">
						<tr>
							<td>
								<b>Email: </b>
								<a>
									<xsl:attribute name="href"><xsl:value-of select="@value"/></xsl:attribute>
									<xsl:value-of select="substring-after(@value, 'mailto:')"/>
								</a>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:birthplace/urn:place/urn:addr">
						<tr>
							<td class="show-cell-in-print">
								<b>Sünnikoht: </b>
								<span>
									<xsl:call-template name="Aadress">
										<xsl:with-param name="addr" select="."/>
									</xsl:call-template>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="../urn:addr">
						<tr>
							<td>
								<b>Elukoht: </b>
								<span>
									<xsl:call-template name="Aadress">
										<xsl:with-param name="addr" select="."/>
									</xsl:call-template>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:languageCommunication/urn:languageCode">
						<tr>
							<td>
								<b>Suhtluskeel: </b> 
								<span>
									<xsl:value-of select="@code"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="ext:patientPerson/ext:asEmployment/ext:employerOrganization/ext:name">
						<tr>
							<td>
								<b>Töökoht: </b>
								<span>
									<xsl:value-of select="."/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="ext:patientPerson/ext:asEmployment/ext:jobCode">
						<tr>
							<td>
								<b>Amet: </b>
								<span>
									<xsl:value-of select="@displayName"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
				</table>
				<xsl:if test="../../../urn:participant/urn:associatedEntity">
					<div class="shrinked-size">
						<h2>Kontaktisik:</h2>
						<xsl:for-each select="../../../urn:participant/urn:associatedEntity">
							<h2 class="textMediumSize">
								<span class="blue-text">
									<xsl:call-template name="Nimi">
										<xsl:with-param name="nimi" select="urn:associatedPerson/urn:name"/>
									</xsl:call-template>
								</span>
								<xsl:for-each select="urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.2.')]">
									<span class="gray-color">
										<xsl:text> (</xsl:text>
										<xsl:value-of select="@extension"/>
										<xsl:text>)</xsl:text>
									</span>
								</xsl:for-each>
							</h2>
							<xsl:for-each select="urn:code">
								<h2>Seos patsiendiga: <span>
										<xsl:value-of select="@displayName"/>
									</span>
								</h2>
							</xsl:for-each>
							<xsl:for-each select="urn:telecom[starts-with(@value, 'tel:')]">
								<h2>Telefon: <span>
										<xsl:value-of select="substring-after(@value, 'tel:')"/>
									</span>
								</h2>
							</xsl:for-each>
							<xsl:for-each select="urn:telecom[starts-with(@value, 'mailto:')]">
								<h2>Email: <span>
										<xsl:value-of select="substring-after(@value, 'mailto:')"/>
									</span>
								</h2>
							</xsl:for-each>
						</xsl:for-each>
					</div>
				</xsl:if>
				<xsl:if test="urn:guardian">
					<div class="shrinked-size">
						<h2>Eestkostja:</h2>
						<xsl:for-each select="urn:guardian">
							<h2 class="textMediumSize">
								<span class="blue-text">
									<xsl:call-template name="Nimi">
										<xsl:with-param name="nimi" select="urn:guardianPerson/urn:name"/>
									</xsl:call-template>
								</span>
								<xsl:for-each select="urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.2.')]">
									<span class="gray-color">
										<xsl:text> (</xsl:text>
										<xsl:value-of select="@extension"/>
										<xsl:text>)</xsl:text>
									</span>
								</xsl:for-each>
							</h2>
							<xsl:for-each select="urn:code">
								<h2>Seos patsiendiga: <xsl:value-of select="@displayName"/>
								</h2>
							</xsl:for-each>
						</xsl:for-each>
					</div>
				</xsl:if>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="DokumendiAndmed">
		<div class="data-block show-in-print print-together">
			<hr/>
			<xsl:for-each select="urn:effectiveTime">
				<p>
					<b>Dokument koostatud </b>
					<xsl:call-template name="Kuupäev">
						<xsl:with-param name="kuupäev" select="@value"/>
					</xsl:call-template>
				</p>
			</xsl:for-each>
			<xsl:for-each select="urn:languageCode">
				<p>Dokumendi keel: <xsl:value-of select="@code"/>
				</p>
			</xsl:for-each>
			<xsl:for-each select="urn:confidentialityCode">
				<p>Konfidentsiaalsus:</p>
				<table class="small-table">
					<tr>
						<td>
							<b>Patsiendile: </b>
							<xsl:value-of select="@displayName"/>
						</td>
					</tr>
					<xsl:for-each select="urn:translation[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.37.')]">
						<tr>
							<td>
								<b>Eestkostjale/usaldusisikule: </b>
								<xsl:value-of select="@displayName"/>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:translation[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.39.')]">
						<tr>
							<td>
								<b>Tervishoiutöötajale: </b>
								<xsl:value-of select="@displayName"/>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</xsl:for-each>
			<!--gerli-->
			<xsl:for-each select="urn:confidentialityCode/urn:translation[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.73')]">
				<p>Saatekirja vastuse konfidentsiaalsus:</p>
				<table class="small-table">
					<tr>
						<td>
							<b>Patsiendile: </b>
							<xsl:value-of select="@displayName"/>
						</td>
					</tr>
				</table>
			</xsl:for-each>
			<hr/>
			<xsl:for-each select="urn:custodian/urn:assignedCustodian/urn:representedCustodianOrganization/urn:name">
				<div class="print-toggle">
					<h2>Vastutaja</h2>
					<h2 class="no-top-padding">
						<span class="blue-text">
							<xsl:value-of select="."/>
						</span>
						<xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
							<span>
								<xsl:text> (</xsl:text>
								<xsl:value-of select="@extension"/>
								<xsl:text>)</xsl:text>
							</span>
						</xsl:for-each>
					</h2>
				</div>
			</xsl:for-each>
			<!--gerli-->
			<div class="shrinked-size">
				<xsl:for-each select="urn:custodian/urn:assignedCustodian/urn:representedCustodianOrganization/urn:addr">
					<h2>Aadress: <span>
							<xsl:call-template name="Aadress">
								<xsl:with-param name="addr" select="."/>
							</xsl:call-template>
						</span>
					</h2>
				</xsl:for-each>
				<!--gerli-->
				<xsl:for-each select="urn:custodian/urn:assignedCustodian/urn:representedCustodianOrganization/urn:telecom[starts-with(@value, 'tel:')]">
					<h2>Telefon: <span class="lighter_text">
							<xsl:value-of select="substring-after(@value, 'tel:')"/>
						</span>
					</h2>
				</xsl:for-each>
			</div>
		</div>
	</xsl:template>
	<!-- tpl: START-->
	<xsl:template name="Annustamine">
		<p>
			<xsl:for-each select="urn:entryRelationship/urn:encounter/urn:code">
				<b>Ravikuuri tüüp: </b>
				<xsl:value-of select="@displayName"/>
				<br/>
			</xsl:for-each>
			<xsl:for-each select="urn:entryRelationship/urn:encounter/urn:effectiveTime/urn:width">
				<b>Ravikuuri pikkus: </b>
				<xsl:value-of select="@value"/>
				<xsl:choose>
					<xsl:when test="@value='1'">
						<xsl:text> päev</xsl:text>
					</xsl:when>
					<xsl:otherwise>
						<xsl:text> päeva</xsl:text>
					</xsl:otherwise>
				</xsl:choose>
				<br/>
			</xsl:for-each>
			<br/>
			<xsl:for-each select="urn:entryRelationship/urn:encounter/urn:entryRelationship/urn:substanceAdministration">
				<xsl:for-each select="urn:effectiveTime/urn:period">
					<b>Periood: </b>
					<xsl:value-of select="@value"/>
					<xsl:choose>
						<xsl:when test="@value='1'">
							<xsl:text> päev</xsl:text>
						</xsl:when>
						<xsl:otherwise>
							<xsl:text> päeva</xsl:text>
						</xsl:otherwise>
					</xsl:choose>
					<br/>
				</xsl:for-each>
				<xsl:for-each select="urn:entryRelationship/urn:act[urn:code/urn:qualifier/urn:value/@code='103335007']">
					<b>Perioodi kirjeldus: </b>
					<xsl:value-of select="urn:text"/>
					<br/>
				</xsl:for-each>
				<xsl:for-each select="urn:doseQuantity">
					<b>Ühekordne annus: </b>
					<xsl:value-of select="@value"/>
					<xsl:text> </xsl:text>
					<xsl:value-of select="@unit"/>
					<br/>
				</xsl:for-each>
				<xsl:for-each select="urn:rateQuantity">
					<b>Manustamiskordi: </b>
					<xsl:value-of select="@value"/>
					<xsl:text> x </xsl:text>
					<xsl:value-of select="@unit"/>
				</xsl:for-each>
				<xsl:for-each select="urn:entryRelationship[urn:act/urn:code/urn:qualifier/urn:value/@code='73775008' or urn:act/urn:code/urn:qualifier/urn:value/@code='71997007'
											or urn:act/urn:code/urn:qualifier/urn:value/@code='3157002' or urn:act/urn:code/urn:qualifier/urn:value/@code='2546009']">
					<br/>
					<xsl:for-each select="urn:act[urn:code/urn:qualifier/urn:value/@code='73775008']">
						<b>Hommikul: </b>
						<xsl:choose>
							<xsl:when test="@negationInd='true'">
								<xsl:text>ei </xsl:text>
							</xsl:when>
							<xsl:otherwise>jah </xsl:otherwise>
						</xsl:choose>
					</xsl:for-each>
					<xsl:for-each select="urn:act[urn:code/urn:qualifier/urn:value/@code='71997007']">
						<b>Lõunal: </b>
						<xsl:choose>
							<xsl:when test="@negationInd='true'">
								<xsl:text>ei </xsl:text>
							</xsl:when>
							<xsl:otherwise>jah </xsl:otherwise>
						</xsl:choose>
					</xsl:for-each>
					<xsl:for-each select="urn:act[urn:code/urn:qualifier/urn:value/@code='3157002']">
						<b>Õhtul: </b>
						<xsl:choose>
							<xsl:when test="@negationInd='true'">
								<xsl:text>ei </xsl:text>
							</xsl:when>
							<xsl:otherwise>jah </xsl:otherwise>
						</xsl:choose>
					</xsl:for-each>
					<xsl:for-each select="urn:act[urn:code/urn:qualifier/urn:value/@code='2546009']">
						<b>Öösel: </b>
						<xsl:choose>
							<xsl:when test="@negationInd='true'">
								<xsl:text>ei </xsl:text>
							</xsl:when>
							<xsl:otherwise>jah </xsl:otherwise>
						</xsl:choose>
					</xsl:for-each>
				</xsl:for-each>
				<br/>
				<br/>
			</xsl:for-each>
			<xsl:for-each select="urn:doseQuantity">
				<b>Ühekordne annus: </b>
				<xsl:value-of select="@value"/>
				<xsl:text> </xsl:text>
				<xsl:value-of select="@unit"/>
				<br/>
			</xsl:for-each>
			<xsl:for-each select="urn:rateQuantity">
				<b>Manustamiskordi: </b>
				<xsl:value-of select="@value"/>
				<xsl:text> x </xsl:text>
				<xsl:value-of select="@unit"/>
				<br/>
			</xsl:for-each>
			<xsl:for-each select="urn:routeCode">
				<b>Manustamisviis: </b>
				<xsl:value-of select="@displayName"/>
				<xsl:if test="urn:originalText">
					<xsl:text>, </xsl:text>
					<xsl:value-of select="urn:originalText"/>
				</xsl:if>
			</xsl:for-each>
			<br/>
			<xsl:for-each select="urn:text">
				<xsl:value-of select="."/>
			</xsl:for-each>
			<xsl:for-each select="urn:entryRelationship/urn:act[urn:code/@code='PINSTRUCT']">
				<xsl:value-of select="urn:text"/>
			</xsl:for-each>
		</p>
	</xsl:template>
	<!--tpl: START-->
	<xsl:template name="ManustamistVajavadRavimid">
		<xsl:variable name="atc_need" select="urn:entry/urn:substanceAdministration[urn:code/@code='NEED']/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code"/>
		<xsl:variable name="toimeaine_need" select="urn:entry/urn:substanceAdministration[urn:code/@code='NEED']/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient"/>
		<xsl:variable name="ravimpreparaat_need" select="urn:entry/urn:substanceAdministration[urn:code/@code='NEED']/urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedLabeledDrug/urn:name"/>
		<xsl:variable name="manustamiseAeg_need" select="urn:entry/urn:substanceAdministration[urn:code/@code='NEED']/urn:effectiveTime[@value or urn:low or urn:high]"/>
		<xsl:variable name="ravimvorm_need" select="urn:entry/urn:substanceAdministration[urn:code/@code='NEED']/urn:administrationUnitCode"/>
		<xsl:variable name="valjastamiseAeg_need" select="urn:entry/urn:substanceAdministration[urn:code/@code='NEED']/urn:participant/urn:time/@value"/>
		<xsl:variable name="annustamine_need" select="urn:entry/urn:substanceAdministration[urn:code/@code='NEED' and (urn:entryRelationship/urn:encounter or urn:doseQuantity or urn:rateQuantity or urn:routeCode or urn:entryRelationship/urn:act[urn:code/@code='PINSTRUCT'])]"/>
		<xsl:if test="urn:entry/urn:substanceAdministration/urn:code/@code='NEED'">
			<table class="white-table  no-bottom-margin">
				<tr class="sub-header">
					<td colspan="6">Manustamist vajavad ravimid</td>
				</tr>
				<tr>
					<xsl:if test="$atc_need">
						<th>ATC</th>
					</xsl:if>
					<xsl:if test="$toimeaine_need">
						<th>Toimeaine</th>
					</xsl:if>
					<xsl:if test="$ravimpreparaat_need">
						<th>Ravimpreparaat</th>
					</xsl:if>
					<xsl:if test="$manustamiseAeg_need">
						<th>Manustamise aeg</th>
					</xsl:if>
					<xsl:if test="$ravimvorm_need">
						<th>Ravimvorm</th>
					</xsl:if>
					<xsl:if test="$valjastamiseAeg_need">
						<th>Väljastamise kuupäev</th>
					</xsl:if>
					<xsl:if test="$annustamine_need">
						<th class="hide-in-print table-text-center w-12">
							<a class="list-link toggle-link" block_name="ravim4" status_text="Vaata annustamist;Peida annustamine">Vaata annustamist</a>
						</th>
					</xsl:if>
				</tr>
				<xsl:for-each select="urn:entry/urn:substanceAdministration[urn:code/@code='NEED']">
					<tr class="info-row">
						<xsl:if test="$atc_need">
							<td>
								<xsl:for-each select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code">
									<xsl:value-of select="@displayName"/>
								</xsl:for-each>
							</td>
						</xsl:if>
						<xsl:if test="$toimeaine_need">
							<td>
								<xsl:for-each select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/epsos:ingredient ">
									<xsl:value-of select="epsos:ingredient/epsos:code/@displayName"/>
									<xsl:text> </xsl:text>
									<xsl:value-of select="epsos:quantity/epsos:numerator/@value"/>
									<xsl:value-of select="epsos:quantity/epsos:numerator/@unit"/>
									<xsl:if test="epsos:quantity/epsos:denominator/@unit!='1'">
										<xsl:text> </xsl:text>
										<xsl:value-of select="epsos:quantity/epsos:denominator/@value"/>
										<xsl:value-of select="epsos:quantity/epsos:denominator/@unit"/>
									</xsl:if>
									<xsl:if test="position() != last()">
										<xsl:text> + </xsl:text>
									</xsl:if>
								</xsl:for-each>
							</td>
						</xsl:if>
						<xsl:if test="$ravimpreparaat_need">
							<td>
								<xsl:for-each select="urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedLabeledDrug/urn:name">
									<xsl:value-of select="."/>
								</xsl:for-each>
							</td>
						</xsl:if>
						<xsl:if test="$manustamiseAeg_need">
							<td>
								<xsl:for-each select="urn:effectiveTime[@value or urn:low or urn:high]">
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="@value"/>
									</xsl:call-template>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:low/@value"/>
									</xsl:call-template>
									<xsl:if test="urn:high">
										<xsl:text> - </xsl:text>
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="urn:high/@value"/>
										</xsl:call-template>
									</xsl:if>
									<br/>
								</xsl:for-each>
								<xsl:for-each select="urn:entryRelationship/urn:act[urn:code/@code='18629005']/urn:text">
									<xsl:value-of select="."/>
								</xsl:for-each>
							</td>
						</xsl:if>
						<xsl:if test="$ravimvorm_need">
							<td>
								<xsl:for-each select="urn:administrationUnitCode">
									<xsl:value-of select="@displayName"/>
								</xsl:for-each>
							</td>
						</xsl:if>
						<xsl:if test="$valjastamiseAeg_need">
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:participant/urn:time/@value"/>
								</xsl:call-template>
							</td>
						</xsl:if>
						<xsl:if test="$annustamine_need">
							<td class="hide-in-print table-text-center">
								<input id="check-ravim4-{position()}" type="checkbox" class="ravim4-checkbox regular-checkbox opening-checkbox"/>
								<label for="check-ravim4-{position()}" class="nonselectable"/>
							</td>
						</xsl:if>
					</tr>
					<xsl:if test="$annustamine_need">
						<tr class="tr-open">
							<td colspan="6">
								<div id="div-ravim4-{position()}" class="show-in-print ravim4-openable openable">
									<xsl:call-template name="Annustamine"/>
								</div>
							</td>
						</tr>
					</xsl:if>
				</xsl:for-each>
			</table>
		</xsl:if>
	</xsl:template>
	<!--tpl: START-->
	<xsl:template name="InvasiivsedVahendid">
		<xsl:variable name="materjal" select="//urn:entry/urn:observation[urn:code/@code='63653004']/urn:entryRelationship/urn:observation[urn:code/@code='260769002']/urn:value/@displayName"/>
		<xsl:variable name="suurus" select="//urn:entry/urn:observation[urn:code/@code='63653004']/urn:entryRelationship/urn:observation[urn:code/@code='255506008']/urn:value"/>
		<xsl:variable name="korrastamiseAeg" select="//urn:entry/urn:observation[urn:code/@code='63653004']/urn:entryRelationship/urn:act[urn:code/@code='370771002']/urn:effectiveTime/@value"/>
		<xsl:variable name="eemaldamiseAeg" select="//urn:entry/urn:observation[urn:code/@code='63653004']/urn:entryRelationship/urn:act[urn:code/@code='128538000']/urn:effectiveTime/@value"/>
		<table class="white-table  no-bottom-margin">
			<tr class="sub-header blue-text">
				<td colspan="7">Invasiivsed vahendid</td>
			</tr>
			<tr>
				<th>Tüüp</th>
				<xsl:if test="$materjal">
					<th>Materjal</th>
				</xsl:if>
				<xsl:if test="$suurus">
					<th>Suurus</th>
				</xsl:if>
				<th>Paigaldamise kuupäev</th>
				<xsl:if test="$korrastamiseAeg">
					<th>Korrastamise aeg</th>
				</xsl:if>
				<xsl:if test="$eemaldamiseAeg">
					<th>Eemaldamise kuupäev</th>
				</xsl:if>
				<th class="hide-in-print table-text-center w-12">
					<a class="list-link toggle-link" block_name="vahend" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
				</th>
			</tr>
			<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='63653004']">
				<tr>
					<td>
						<xsl:value-of select="urn:value/@displayName"/>
					</td>
					<xsl:if test="$materjal">
						<td>
							<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='260769002']/urn:value">
								<xsl:value-of select="@displayName"/>
								<xsl:if test="position() != last()">
									<xsl:text>, </xsl:text>
								</xsl:if>
							</xsl:for-each>
						</td>
					</xsl:if>
					<xsl:if test="$suurus">
						<td>
							<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='255506008']">
								<xsl:value-of select="urn:value/@value"/>
								<xsl:value-of select="urn:value/@unit"/>
							</xsl:for-each>
						</td>
					</xsl:if>
					<td>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
						</xsl:call-template>
					</td>
					<xsl:if test="$korrastamiseAeg">
						<td>
							<xsl:for-each select="urn:entryRelationship/urn:act[urn:code/@code='370771002']">
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</xsl:for-each>
						</td>
					</xsl:if>
					<xsl:if test="$eemaldamiseAeg">
						<td>
							<xsl:for-each select="urn:entryRelationship/urn:act[urn:code/@code='128538000']">
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</xsl:for-each>
						</td>
					</xsl:if>
					<td class="hide-in-print table-text-center">
						<input id="check-vahend-{position()}" type="checkbox" class="vahend-checkbox regular-checkbox opening-checkbox"/>
						<label for="check-vahend-{position()}" class="nonselectable"/>
					</td>
				</tr>
				<tr class="tr-open">
					<td colspan="7">
						<div id="div-vahend-{position()}" class="show-in-print vahend-openable openable">
							<p class="description-text">
								<xsl:for-each select="urn:entryRelationship/urn:act[urn:code/@code='128538000']">
									<b>Eemaldamise põhjus: </b>
									<xsl:value-of select="urn:reasonCode/@displayName"/>
									<br/>
								</xsl:for-each>
								<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='225545000']">
									<xsl:value-of select="urn:text"/>
									<br/>
								</xsl:for-each>
								<xsl:value-of select="urn:text"/>
							</p>
						</div>
					</td>
				</tr>
			</xsl:for-each>
		</table>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Kandlus">
		<xsl:choose>
			<xsl:when test="@negationInd = 'true'">
				<xsl:text>ei</xsl:text>
			</xsl:when>
			<xsl:when test="@negationInd = 'false'">
				<xsl:text>jah</xsl:text>
			</xsl:when>
			<xsl:otherwise>
				<xsl:text>ei ole teada</xsl:text>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
</xsl:stylesheet>
