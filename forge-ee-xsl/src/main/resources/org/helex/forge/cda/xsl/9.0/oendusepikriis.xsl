<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3" xmlns:mif="urn:hl7-org:v3/mif" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:epsos="urn:epsos-org:ep:medication" xmlns:ext="urn:hl7-EE-DL-Ext:v1" xmlns:msxsl="urn:schemas-microsoft-com:xslt" xmlns:exsl="http://exslt.org/common" extension-element-prefixes="exsl">
	<xsl:output method="html" version="4.0" encoding="UTF-8" omit-xml-declaration="yes" indent="yes" media-type="text/html"/>
        <xsl:include href="common/js/common.js.xsl"/>

	<xsl:key name="AnalysisKey" match="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']/urn:entry/urn:procedure/urn:code" use="@code"/>
	<xsl:key name="ParamKey" match="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']/urn:entry/urn:procedure/urn:entryRelationship/urn:observation[not(urn:code/@code = 'ANA')]/urn:code" use="@code"/>
	<xsl:key name="TimeKey" match="//urn:entry/urn:observation[urn:code/@code='386053000' and urn:entryRelationship/urn:observation/urn:code/@code='118228005']/urn:effectiveTime" use="@value"/>
	<xsl:decimal-format name="kmi" decimal-separator="." grouping-separator=" "/>
	<xsl:variable name="documentVersion" select="substring(/urn:ClinicalDocument/urn:templateId/@extension,string-length(/urn:ClinicalDocument/urn:templateId/@extension),1)"/>
	<xsl:template name="root" match="/urn:ClinicalDocument">
		<xsl:call-template name="Oendusepikriis"/>
	</xsl:template>
	<xsl:template name="Oendusepikriis">
		<xsl:if test="system-property('xsl:vendor') = 'Microsoft'">
			<xsl:text disable-output-escaping="yes"><![CDATA[
          <!DOCTYPE html>
        ]]></xsl:text>
		</xsl:if>
		<html>
			<head>
				<title>Kodu- ja iseseisva statsionaarse õenduse epikriis</title>
				<meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
				<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
				<script type="text/javascript">
                                        <xsl:call-template name="common.js"/>
					<xsl:text disable-output-escaping="yes"><![CDATA[
					
					/*epikriisi näita kõik lingi script:ALGUS*/
					$(document).ready(function() {
						$('#show-all-hidden-link').on( "click", function(){
								$text = $('#show-all-hidden-link b').attr('status_text').split(';');
								if($('#show-all-hidden-link b').text() == $text[0]){
									$('#show-all-hidden-link b').text($text[1]);
									$( "#print-version-all" ).removeClass( "hide-in-browser");
									$( ".show-in-print" ).css( "display", "block" );
									
									$( ".show-cell-in-print" ).css( "display", "table-cell" );
									$('.regular-checkbox').attr('checked' , true);
									$( ".toggle-link" ).each(function( index ) {
									  $text = $(this).attr('status_text').split(';');
									  $(this).text($text[1]);
									});
									$('#analysis-table td:nth-child(4),#analysis-table th:nth-child(4)').css('display', 'table-cell');
									$('#analysis-table-container').css('width', '525px');
									$('#analysis-table-container').css('margin-left', '500px');	
									ajust_table_cells();
									show_find();
								
								}else{
								$('#show-all-hidden-link b').text($text[0]);
									$( "#print-version-all" ).addClass( "hide-in-browser");
									$( ".show-in-print" ).css( "display", "none" );
									$( ".show-cell-in-print" ).css( "display", "none" );
									$('.regular-checkbox').attr('checked' , false);
									
									$( ".toggle-link" ).each(function( index ) {
									  $text = $(this).attr('status_text').split(';');
									  $(this).text($text[0]);
									});
									$('#analysis-table td:nth-child(4),#analysis-table th:nth-child(4)').css('display', 'none');
									$('#analysis-table-container').css('width', '698px');
									$('#analysis-table-container').css('margin-left', '327px');
									ajust_table_cells();
									hide_find();
								}
								
						});							
					});					
					/*epikriisi näita kõik lingi script:LÕPP*/
					
					/*Analüüsi tabeli skript:ALGUS*/
					/*Analüüsi tabeli skript:ALGUS*/
					function ajust_table_cells(){
					//td height
					$('#analysis-table tr').each(function(){
							var row_height = $( this ).height();
							var section_height = 0;
							for (i = 2; i < 5; i++) { 
								if(section_height < $( this ).children('td:nth-child('+i+')').children('section').height()){
									section_height = $( this ).children('td:nth-child('+i+')').children('section').height();
								}			
							}
							if(section_height+9 > row_height){
								$(this).children('td').height(section_height+10);
								$(this).children('td:nth-child(1)').height(section_height);
							}else{

								$( this).children('td:nth-child(n+5)').height(row_height-1);			
								$( this).children('td:nth-child(1)').height(row_height-11);			
								$( this).children('td:nth-child(2)').height(row_height-6);			
								$( this).children('td:nth-child(3)').height(row_height-6);			
								$( this).children('td:nth-child(4)').height(row_height-6);					
							}
						});	
					}

					function toggle_ref(){
						$text = $('#show-ref-link b').attr('status_text').split(';');
						if($('#show-ref-link b').text() == $text[0]){
							$('#show-ref-link b').text($text[1]);
							$('#analysis-table td:nth-child(4),#analysis-table th:nth-child(4)').css('display', 'table-cell');
							$('#analysis-table-container').css('width', '525px');
							$('#analysis-table-container').css('margin-left', '500px');	
							ajust_table_cells();
								
						}else{
							$('#show-ref-link b').text($text[0]);
							$('#analysis-table td:nth-child(4),#analysis-table th:nth-child(4)').css('display', 'none');
							$('#analysis-table-container').css('width', '698px');
							$('#analysis-table-container').css('margin-left', '327px');
							ajust_table_cells();
						}

					}

					function generate_table_ids(){
						var count=1;
						
						$('#analysis-table tbody tr').each(function(){
							$('#analysis-table tbody tr:nth-child('+count+') td input').attr('id', 'check-analysis-row-'+count);
							$('#analysis-table tbody tr:nth-child('+count+') td label').attr('for', 'check-analysis-row-'+count);
							count++;
						});
						var count=1;
						
						$('#analysis-table tbody tr:first-child td').each(function(){
							if(count > 4){
								$('#analysis-table  tr td:nth-child('+count+') input').attr('id', 'check-analysis-col-'+count);
								$('#analysis-table  tr td:nth-child('+count+') label').attr('for', 'check-analysis-col-'+count);		
							}
						count++;
						});	
					}

					$(document).ready(function() {
						generate_table_ids();
						$('.analysis-checkbox').attr('checked', true);
						$('.sample').floatingScrollbar();
						$('#analysis-table tbody td:nth-child(n + 2)').addClass( "show-col-in-print" );
						$('#analysis-table thead th:nth-child(n + 2)').addClass( "show-col-in-print" );
						$('#analysis-table tbody tr').addClass( "show-row-in-print" );

						
						ajust_table_cells();
						//referents väärtus ja ühik
						$('#show-ref-link').on( "click", function(){
							toggle_ref();
						});	
						
						$('#check-analysis-all-col').change(function(){	
							if(this.checked){
								$('#analysis-table thead tr:nth-child(1) td:nth-child(n+5) input').attr('checked', true);
								$('#analysis-table tbody td:nth-child(n+5),#analysis-table th:nth-child(n+5)').addClass( "show-col-in-print" );
								$('#analysis-table tbody td:nth-child(n+5),#analysis-table th:nth-child(n+5)').removeClass( "hide-col-in-print" );
							}
							if(!this.checked){
								$('#analysis-table thead tr:nth-child(1) td:nth-child(n+5) input').attr('checked', false);
								$('#analysis-table tbody  td:nth-child(n+5),#analysis-table th:nth-child(n+5)').removeClass( "show-col-in-print" );
								$('#analysis-table tbody  td:nth-child(n+5),#analysis-table th:nth-child(n+5)').addClass( "hide-col-in-print" );
							}		
						});
						$('#check-analysis-all-row').change(function(){
							if(this.checked){
								$('#analysis-table tbody tr:nth-child(n) td input').attr('checked', true);
								$('#analysis-table tbody tr').addClass( "show-row-in-print" );
								$('#analysis-table tbody tr').removeClass( "hide-row-in-print" );
							}
							if(!this.checked){
								$('#analysis-table tbody tr:nth-child(n) td input').attr('checked', false);
								$('#analysis-table tbody tr').removeClass( "show-row-in-print" );
								$('#analysis-table tbody tr').addClass( "hide-row-in-print" );
							}	
						});
						
						$('.analysis-row-checkbox').change(function(){
							var parts = this.id.split("-");
							var numb = parseInt(parts[3]);
							if(this.checked){			
								$('#analysis-table tbody tr:nth-child('+numb+')').addClass( "show-row-in-print" );
								$('#analysis-table tbody tr:nth-child('+numb+')').removeClass( "hide-row-in-print" );
							}
							if(!this.checked){	
								$('#analysis-table tbody tr:nth-child('+numb+')').removeClass( "show-row-in-print" );	
								$('#analysis-table tbody tr:nth-child('+numb+')').addClass( "hide-row-in-print" );	
							}	
						});	
						$('.analysis-col-checkbox').change(function(){
							var parts = this.id.split("-");
							var numb = parseInt(parts[3]);
							if(this.checked){
								$('#analysis-table td:nth-child('+numb+')').addClass( "show-col-in-print" );	
								$('#analysis-table th:nth-child('+numb+')').addClass( "show-col-in-print" );	
								$('#analysis-table td:nth-child('+numb+')').removeClass( "hide-col-in-print" );	
								$('#analysis-table th:nth-child('+numb+')').removeClass( "hide-col-in-print" );	
							}
							if(!this.checked){
								$('#analysis-table td:nth-child('+numb+')').removeClass( "show-col-in-print" );
								$('#analysis-table th:nth-child('+numb+')').removeClass( "show-col-in-print" );
								$('#analysis-table td:nth-child('+numb+')').addClass( "hide-col-in-print" );
								$('#analysis-table th:nth-child('+numb+')').addClass( "hide-col-in-print" );
							}	
						});	
					});
					/*Analüüsi tabeli skript:LÕPP*/
					
								
					/*objektiivse leiu tabeli skript:ALGNUS*/
					function show_find(){
						$('.leid-checkbox').attr('checked' , true);
						$(".finding-openable").removeClass( "obj-finding" );
						$(".table-cell-cover").css('display' , 'none');
					}

					function hide_find(){
						$('.leid-checkbox').attr('checked' , false);
						$(".finding-openable").addClass( "obj-finding" );
						$(".table-cell-cover").css('display' , 'block');	
					}

					$(document).ready(function() {
						$('.leid-checkbox').attr('checked', false);
						
						$('.leid-checkbox').change(function() {
							var parts = this.id.split("-");
							if ($(this).is(':checked')) {
								$("#cell-"+parts[1]+"-"+parts[2]).removeClass( "obj-finding" );
								$("#cell-cover-"+parts[2]).toggle();
							}
							else{
								$("#cell-"+parts[1]+"-"+parts[2]).addClass( "obj-finding" );
								$("#cell-cover-"+parts[2]).toggle();
							}
						} );
						$('.leid-list-link').on( "click", function(){
								$text = $(this).attr('status_text').split(';');
								$block_name = $(this).attr('block_name');
								
								if($(this).text() == $text[0]){
									$(this).text($text[1]);
									show_find();
									
								}else{
									$(this).text($text[0]);
									hide_find();
								}
						});		
					});					
					/*objektiivse leiu tabeli skript:LÕPP*/
					]]></xsl:text>
				</script>
				<style type="text/css">			
					.text-content {white-space:pre-line;}
					<!-- Üldine epikriisi stiil:ALGUS -->
					*{
						box-sizing:border-box;
						margin: 0;
						padding: 0;
					}

					html{
						width: 100%;
					}

					body{
						background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADYAAAA2CAIAAAADJ/2KAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpDRTA2OUQzNTYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpDRTA2OUQzNDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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');
						color: #444e52;
						font-family: helvetica, arial;
						line-height: 1;
					}

					h1{
						color: #0094bb;
						font-size: 48px;
						font-weight: bold;
						text-transform: uppercase;
					}

					h2{
						font-size: 24px;
						font-weight: bold;
						padding:20px 0 10px 0 ;
					}

					.code{
						color: #cdcdcd;
						font-size: 34px;
						font-weight: bold;
						padding: 0;
					}			

					.gray-color {
						color: #cdcdcd;
					}

					h3{
						font-size: 16px;
						padding: 10px 0;
					}
					h4{
						font-size: 18px;
						padding: 10px 0;
					}

					ul, li{
						list-style: none;
					}

					table {
						border-collapse: collapse;
						border-spacing: 0;
						margin: 0 0 10px 0;
					}

					th{
						text-align: left;
					}

					td{
						background-clip: padding-box;
						text-align: left;
					}

					p{
						padding: 10px 0;
					}

					hr{
						clear: both;
					}

					a, a:visited {
						color: #0094bb;
						cursor: pointer;
						-webkit-touch-callout: none;
						-webkit-user-select: none;
						-khtml-user-select: none;
						-moz-user-select: none;
						-ms-user-select: none;
						user-select: none;						
					}

					a:hover {
						color: #994343;
					}

					#show-all-hidden-link{
						clear: both;
						margin-bottom: 20px;
						text-decoration: underline;						
					}

					.list-link{
						text-decoration: underline;	
					}

					/*ALGUS : Vaaria*/

					.right{
						float: right;
					}

					.left{
						float: left;
					}

					.blue-text{
						color: #0094bb;
					}

					.bigger-text{
						font-size: 16px;
					}

					.no-padding{
						padding: 0;
					}

					.w-10{
						width: 10%;
					}

					.w-12{
						width: 12%;
					}

					.w-20{
						width: 20%;
					}

					.w-40{
						width: 40%;
					}

					.w-45{
						width: 45%;
					}

					.w-50{
						width: 50%;
					}

					.table-text-center{
						text-align: center;
						padding: 0;
					}

					.pointer-image{
						cursor: pointer;
					}

					.nonselectable {
						-webkit-touch-callout: none;
						-webkit-user-select: none;
						-khtml-user-select: none;
						-moz-user-select: none;
						-ms-user-select: none;
						user-select: none;
					}
					/*lõpp : Vaaria*/
					#whole-Page-Wrapper{
						width:100%;
					}
					/*ALGUS : Menüü stiil*/
					#side-bar{
						background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAG4AAAAeCAIAAABCG7xtAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpERURCMDgyQzYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpERURCMDgyQjYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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');
						top: 0;
						bottom: 0;
						overflow: hidden;
						position: fixed;
						width: 110px;
					}

					#menu-list-container{
						bottom: 85px;
						overflow-y: auto;
						position: absolute;
						top: 0;
						width:127px;
					}

					#menu-list{
						padding: 15px 0 0 0;
						overflow: hidden;
						text-align: center;
						width:110px;
					}

					#menu-list li{
						margin: 10px 0;
					}

					.icon-container{
						background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5MUI0MzU4NDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5MUI0MzU4MzYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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');
						background-repeat: no-repeat;
						background-position: center center;
						height: 45px;
						margin: 0 auto;
						width: 45px;
					}

					#menu-list li a:hover .icon-container { 
						background-image: url('data:image/png;base64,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');

					}

					#menu-list li a{
						text-decoration: none;
					}

					.menu-text{
						clear: both;
						color: #444e52;
						display: block;
						font-size: 12px;
						font-weight: bold;
						margin: 10px 0;
						padding: 0;
					}

					.menu-image{
						height: 45px;
						width: 45px;
					}


					#side-bar-footer{
						background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAG4AAAAeCAIAAABCG7xtAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpERURCMDgyQzYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpERURCMDgyQjYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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');
						bottom:0;
						height: 100px;
						position:fixed;
						text-align: center;
						width:110px;
						padding: 10px 0 0 0;
					}

					/*LÕPP : menüü stiil*/	

					/*ALUGS : terve leht*/
					#main-container{
						left: 110px;
						overflow-y: auto;
						padding: 10px 0 50px 0;
						position: absolute;
						right: 0;
					}	
					/*LÕPP : terve leht*/

					/*ALUGS : print*/

					#print-select{
						background-color: #0094bb;
						bottom: 10px;
						display: none;
						left: 120px;
						position: fixed;
						z-index: 6;
						width: 300px;
					}


					.print-close-btn,.print-close-btn:visited{
						color: #FFF;
						float: right;
						padding: 10px;
						text-decoration: none;
					}

					.print-close-btn:hover {
						color: #994343;
					}

					#print-table{
						margin: 0 auto;
						width: 290px;
						
					}

					#print-table tr th{
						color: #FFF;
						font-weight: normal;
						padding: 10px;
						
					}

					#print-table tr td{
						background-color: #f2f2f2;
						border: 5px solid #0094bb;
						color: #000;
						font-size: 13px;
						font-weight: normal;
						padding: 10px;
					}
					/*LÕPP : print*/


					/*ALGUS: peitmine*/

					.show-in-print{
						display: none;
					}

					.show-text-in-print{
						display:none;
					}

					.show-cell-in-print{
						display: none;
					}

					/*LÕPP: peitmine*/
						

					/*ALGUS : CHECKBOX STIIL*/
					 label {
						display: inline;
					}


					 input[type="checkbox"] {
						margin-top: 10px;
						display: none;
						margin-top: 10px;
					}
					 
					input[type="checkbox"] + label{
						background-color: #fafafa;
						border: 1px solid #cacece;
						box-shadow: 0 1px 2px rgba(0,0,0,0.05), inset 0px 0px 10px 0px rgba(0,0,0,0.05);
						padding: 9px;
						border-radius: 3px;
						display: inline-block;
						position: relative;
					}
					 
					input[type="checkbox"] + label:active,  input[type="checkbox"]:checked + label:active{
						box-shadow: 0 1px 2px rgba(0,0,0,0.05), inset 0px 1px 3px rgba(0,0,0,0.1);
					}
					 
					input[type="checkbox"]:checked + label{
						background-color: #e9ecee;
						border: 1px solid #adb8c0;
						box-shadow: 0 1px 2px rgba(0,0,0,0.05), inset 0px 15px 10px 12px rgba(0,0,0,0.05), inset 15px 10px 12px rgba(255,255,255,0.1);
						color: #99a1a7;
					}
					 
					 input[type="checkbox"]:checked + label:after{
						content: '\2714';
						font-size: 14px;
						position: absolute;
						top: 0px;
						left: 3px;
						color: #0094bb;
					}
					/*LÕPP : CHECKBOX STIIL*/

					/*ALGUS : andbmeplokk*/

					.data-block{
						padding: 10px 30px;
						position: relative;
						margin: 0 auto;
						overflow: hidden;
						width: 1085px;
					}

					/*LÕPP : andbmeplokk*/	

					/*ALGUS: Versioon*/

					.hide-in-browser{
						display: none;
					}

					#print-version-part{
						display: none;
					}

					/*LÕPP: Versioon*/

					/*ALGUS : tabelid*/
					
					#top-small-table{
						width: 250px;
					}
					
					#header-table{
						clear: both;
					}

					.small-table{
						font-size: 12px;
						line-height: 17px;
					}

					.sub-header{
						font-size: 16px;
						font-weight: bold;
					}

					.white-table{
						background-color: #FFF;
						width: 100%;
					}

					.table-with-list-link{
						/*mozilla fix*/
						border: 1px solid #d5d9dc;
					}

					.white-table tr td, .white-table tr  th{
						
						border: 1px solid #d5d9dc;
						height: 44px;
						padding: 0 10px;
					}

					.white-table:not(#analysis-table) tr:not(.tr-open):not(.sub-header) td{
						padding: 10px 10px;
					}
					
					.white-table tr.sub-header td{
						border: none;
						background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADYAAAA2CAIAAAADJ/2KAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpDRTA2OUQzNTYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpDRTA2OUQzNDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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');
						padding: 0;
					}

					.white-table tr th{
						font-size: 12px;
					}

					tr.tr-open td{
						background-color: #f2f2f2;
						height: 0;
					}

					.openable {
						display: none;
						font-size: 12px;
						line-height:16px;
						overflow: hidden;
						padding: 10px;
					}

					.top-bottom-margin{
						margin: 20px 0;
					}

					.top-margin{
						margin-top: 20px;
					}

					.bottom-margin{
						margin-bottom: 10px;
					}

					.no-bottom-margin{
						margin-bottom: 0;
					}

					.no-top-padding{
						padding-top: 0;
					}

					.no-bottom-padding{
						padding-bottom: 0;
					}

					.show-cell-only-in-print{
						display: none;
					}

					.shrinked-size {
						clear: both;
						float: none;
						margin-bottom: 20px;
					}
					.shrinked-size h2 {
						font-size: 12px;
						padding: 5px 0;
					}

					.shrinked-size h2.textMediumSize {
						font-size: 16px;
						padding: 5px 0;
					}
					.shrinked-size h2.textBiggerSize {
						font-size: 24px;
						padding: 5px 0;
					}

					.description-text{
						font-size: 16px;
					}
					/*LÕPP : tabelid*/	

					#tele-med-block{
						display: table;

					}
					.ehk-table-container{
						padding: 0 !important;
					}	
					.radiology-ehk-table{
						margin: 0;
					}
					.radiology-ehk-table tr td{
						border-left: none;
						border-right: none;
					}
					.radiology-ehk-table tr:first-child td{
						border-top: none;
					}
					.radiology-ehk-table tr:last-child td{
						border-bottom: none;
					}						
					<!-- Üldine epikriisi stiil:LÕPP -->
					<!-- Surma tabeli stiil:ALGUS -->
					#table-death {				
						background-color: #0094bb;
						border-radius: 20px;
						color: #ffffff;
						margin: 5px 0;
						width: 50%;
					}
					#table-death td {
						border: 4px solid #f2f2f2;
						font-size: 16px;
						height: 44px;
						padding-left: 15px;
						padding-right: 30px;
						vertical-align: middle;
					}					
					<!-- Surma tabeli stiil:LÕPP -->
					<!--Diagnoosi tabelis viimane lahter:ALGUS-->
					.diagnosis-table-last-cell{
						width: 106px;
					}
					
					<!--Diagnoosi tabelis viimane lahter:LÕPP-->
					<!-- Analüüsi tabeli stiil:ALGUS -->

					#show-ref-link{
						text-decoration: underline;
					}

					#analysis-container {
						position:relative;
					}
					#analysis-table-container {
						width:698px;
						overflow:auto!important;                
						margin-left:327px;
					}
					
					#analysis-table thead tr:nth-child(2) th:nth-child(n + 5) {
						height: 55px!important;						
					}
					
					#analysis-table{	
						margin: 0;					
					}

					#analysis-table td,#analysis-table th:nth-child(n + 5) {
						text-align: center;					
					}

					#analysis-table td:nth-child(n + 5) {
						padding: 0;
					}
					#analysis-table td span{
						display: inline-block;
						padding: 15px 0;
					}				
					#analysis-table td hr:last-child{
						display: none;
					}					
					.analysis-cell-divider{
						border-top: 0px;
						border-left: 0px;
						border-right: 0px;
						border-bottom: 1px solid #d5d9dc;
						height: 1px;
					}
					
					#analysis-table td:nth-child(1) {
						position:absolute;
						width:43px;
						left:0;
						height:45px;
						padding-top:10px;
						background-color:#f7f7f7;
						
					}
					#analysis-table thead tr:nth-child(1) td {
						background-color:#f7f7f7;
					}


					#analysis-table th:nth-child(1) {
						position:absolute;
						display: table-cell;
						width:43px;
						left:0;
						height: 56px;
						top:auto;
						padding-top:10px;
						background-color:#f7f7f7;
						
					}

					#analysis-table td:nth-child(2) {
						background-color:#FFF;
						height:45px;
						left:42px;
						top:auto;
						padding-top:5px;
						position:absolute;
						width:174px;
						text-align: left;	
					}

					#analysis-table th:nth-child(2) {
						background-color:#FFF;
						height:56px;
						left:42px;
						top:auto;
						margin-top: 0;
						padding-top:10px;
						position:absolute;
						width:174px;
						text-align: left;	
					}

					#analysis-table td:nth-child(3) {
						background-color:#FFF;
						height:45px;
						left:215px;
						padding-top:5px;
						position:absolute;
						top:auto;
						width:114px;
						text-align: left;	

					}

					#analysis-table th:nth-child(3) {
						background-color:#FFF;
						height:56px;
						left:215px;
						padding-top:10px;
						position:absolute;
						top:auto;
						width:114px;
						text-align: left;	
					}

					#analysis-table td:nth-child(4) {
						background-color:#FFF;
						height:45px;
						display:none;
						left:328px;
						padding-top:5px;
						position:absolute;
						width:173px;
						text-align: left;	
					}

					#analysis-table th:nth-child(4) {
						background-color:#FFF;
						display:none;
						height:56px;
						left:328px;
						padding-top:10px;
						position:absolute;
						width:173px;
						text-align: left;	
					}								
					<!-- Analüüsi tabeli stiil:LÕPP -->
					<!-- Objektiivse leiu tabeli stiil:ALGUS -->	

					.leid-list-link{
						text-decoration: underline;
					}
					.red-left-border{
						box-shadow:inset 8px 0px 0px -3px #bc1b21;
					}

					.table-cell-cover{
						background: -moz-linear-gradient(top, rgba(255,255,255,0) 0%, rgba(255,255,255,0) 30%, rgba(255,255,255,1) 85%, rgba(255,255,255,1) 99%); /* FF3.6+ */
						background: -webkit-gradient(linear, left top, left bottom, color-stop(0%,rgba(255,255,255,0)), color-stop(30%,rgba(255,255,255,0)), color-stop(85%,rgba(255,255,255,1)), color-stop(99%,rgba(255,255,255,1))); /* Chrome,Safari4+ */
						background: -webkit-linear-gradient(top, rgba(255,255,255,0) 0%,rgba(255,255,255,0) 30%,rgba(255,255,255,1) 85%,rgba(255,255,255,1) 99%); /* Chrome10+,Safari5.1+ */
						background: -o-linear-gradient(top, rgba(255,255,255,0) 0%,rgba(255,255,255,0) 30%,rgba(255,255,255,1) 85%,rgba(255,255,255,1) 99%); /* Opera 11.10+ */
						background: -ms-linear-gradient(top, rgba(255,255,255,0) 0%,rgba(255,255,255,0) 30%,rgba(255,255,255,1) 85%,rgba(255,255,255,1) 99%); /* IE10+ */
						background: linear-gradient(to bottom, rgba(255,255,255,0) 0%,rgba(255,255,255,0) 30%,rgba(255,255,255,1) 85%,rgba(255,255,255,1) 99%); /* W3C */
						filter: progid:DXImageTransform.Microsoft.gradient( startColorstr='#00ffffff', endColorstr='#ffffff',GradientType=0 ); /* IE6-9 */
						height: 32px;
						width: 100%;
						position: absolute;
						top: 0;
						left: 0;

					}

					.finding-openable{
						display:inline-block;
						position: relative;
						overflow:hidden;
					}

					.obj-finding{
						height: 31px;
						padding: 10px 0 0 0;
						margin: 0 0 10px 0;
					}					
					<!-- Objektiivse leiu tabeli stiil:LÕPP -->		
					.show-block{
						display: block;
					}
				</style>
				<style type="text/css" media="print">
					<!-- Üldine prindi stiil:ALGUS -->
						@page{
							size: auto; 
						}
						*{
							background-color:transparent;
						}
						body{
							background-image: none;
						}

						thead {
							display: table-header-group;
							page-break-before: avoid !important;
							page-break-inside: avoid !important;
							page-break-after: avoid !important;
						}

						hr, h1, h2 , td.subheader{
							page-break-after: avoid !important;
						}

						.info-row:nth-child(2){
							page-break-before: avoid !important;
						}

						.info-row{
							page-break-after: avoid !important;
						}

						.tr-open{
							page-break-before: avoid !important;
						}

						td, tr, th{
							page-break-inside: avoid !important;
							position: static;
						}
						th{
							page-break-after: avoid !important;
						}

						hr{
							width: 100%;
							margin-top:20px;
							margin-bottom:20px;
							margin-left: auto;
							margin-right: auto;
						}

						#main-container {
							position: static;
							display: block !important;
							width: 1024px;
						}

						.data-block{
							width: 1024px;
							padding: 10px 0;
							
						}

						.print-together{
							page-break-inside: avoid!important;
						}


						#side-bar,.hide-in-print{
							display:none !important;
						}

						#print-select{
							display: none !important;
						}

						.show-in-print{
							display:block !important;
						}

						.show-version{
							display:block !important;
						}

						.hide-block-in-print{
							display: none !important;
						}
						.show-cell-in-print{
							display:table-cell !important;
						}
						.show-text-in-print{
							display:inline;
						}									
					<!-- Üldine prindi stiil:LÕPP -->
					<!-- Analüüsi tabeli prindi stiil:ALGUS -->
					#analysis-table-container{
						padding: 1px;
						overflow: hidden;
						margin-left: 0!important; 
						width: 100%!important;
					}

					#analysis-table{
					position: static;
						width: 100%!important;
					}


					#analysis-table td:nth-child(1),#analysis-table th:nth-child(1){
						 display:none;
						 position:static;

					}
					 
					#analysis-table td:nth-child(4),#analysis-table th:nth-child(4){
						display:table-cell;
						position:static;
					}

					#analysis-table td:nth-child(3),#analysis-table th:nth-child(3){
						display:table-cell;
						position:static;
					}

					#analysis-table td:nth-child(2),#analysis-table th:nth-child(2),#analysis-table td:nth-child(3),#analysis-table th:nth-child(3){
						position:static;
					}

					#analysis-table thead tr td{
						 display:none!important;
					}

					.show-col-in-print{
						display:table-cell !important;
					}

					.show-row-in-print{
						display:table-row !important;
					}

					.hide-col-in-print{
						display:none !important;
					}

					.hide-row-in-print{
						display:none !important;
					}					
					
					<!-- Analüüsi tabeli prindi stiil:LÕPP -->
					<!-- Objektiivse leiu tabeli prindi stiil:ALGUS -->	
					.finding-openable{	
						height: auto;
						position: static;
						overflow:hidden;
					}					
					<!-- Objektiivse leiu tabeli prindi stiil:LÕPP -->
				</style>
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
						<xsl:call-template name="KliinilineDiagnoos"/>
						<xsl:call-template name="Ohutegurid"/>
						<xsl:call-template name="AntropomeetrilisedNaitajad"/>
						<xsl:call-template name="Tervisekaitumine"/>
						<xsl:call-template name="TerviseseisundiYlevaade"/>
						<xsl:call-template name="Ravimiskeem"/>
						<xsl:call-template name="InvasiivsedVahendid"/>
						<xsl:call-template name="Kukkumine"/>
						<xsl:call-template name="Ohutusmeetmed"/>
						<xsl:call-template name="Lamatised"/>
						<xsl:call-template name="Visiidid"/>
						<xsl:call-template name="Tegevused"/>
						<xsl:call-template name="SeisundJuhuLopetamisel"/>
						<xsl:call-template name="Soovitused"/>
						<xsl:call-template name="Raviarst"/>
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
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DGN']">
						<li>
							<a href="#part-diagnoos">
								<div class="icon-container"/>
								<span class="menu-text">Diagnoos</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RISK_FACTOR']">
						<li>
							<a href="#part-riskfactors">
								<div class="icon-container"/>
								<span class="menu-text">Ohutegurid</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='METRICS']">
						<li>
							<a href="#part-metrics">
								<div class="icon-container"/>
								<span class="menu-text">Antropomeetria</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='228272008']/urn:entry/urn:observation/urn:code/@code='228272008'">
						<li>
							<a href="#part-healthbehavior">
								<div class="icon-container"/>
								<span class="menu-text">Tervisekäitumine</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='386053000']">
						<li>
							<a href="#part-healthstate">
								<div class="icon-container"/>
								<span class="menu-text">Terviseseisund</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='DRUGSCH']">
						<li>
							<a href="#part-drug">
								<div class="icon-container"/>
								<span class="menu-text">Ravimiskeem</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='63653004']">
						<li>
							<a href="#part-invasivetool">
								<div class="icon-container"/>
								<span class="menu-text">Invasiivsed vahendid</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='INJ_FALL']">
						<li>
							<a href="#part-fall">
								<div class="icon-container"/>
								<span class="menu-text">Kukkumine</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='370775006']">
						<li>
							<a href="#part-safety">
								<div class="icon-container"/>
								<span class="menu-text">Ohutusmeetmed</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='446262006']">
						<li>
							<a href="#part-ulcer">
								<div class="icon-container"/>
								<span class="menu-text">Lamatised</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='NURSING_CONSULT']">
						<li>
							<a href="#part-visits">
								<div class="icon-container"/>
								<span class="menu-text">Visiidid</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='NURSE_SUM']">
						<li>
							<a href="#part-acts">
								<div class="icon-container"/>
								<span class="menu-text">Osutatud tegevused</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='STATE']">
						<li>
							<a href="#part-acts">
								<div class="icon-container"/>
								<span class="menu-text">Seisund juhu lõpetamisel</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='REGIME']">
						<li>
							<a href="#part-regime">
								<div class="icon-container"/>
								<span class="menu-text">Soovitused</span>
							</a>
						</li>
					</xsl:if>
				</ul>
			</div>
			<div id="side-bar-footer">
				<img class="menu-image pointer-image" onclick="showPrintOptions()" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo4RjZBMkNEMURDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo4RjZBMkNEMERDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6NDYzQkM0QjUzRTIwNjgxMTgwODNBNjg4RTQ3RDA1ODAiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" alt="prindi"/>
				<p class="menu-text">Print</p>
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
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RISK_FACTOR']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-riskfactors" onChange="checkOptions('riskfactors')" checked="checked" value="riskfactors"/>
							<label for="print-riskfactors" class="nonselectable"/> Ohutegurid</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='METRICS']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-metrics" onChange="checkOptions('metrics')" checked="checked" value="metrics"/>
							<label for="print-metrics" class="nonselectable"/> Antropomeetrilised näitajad</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='228272008']/urn:entry/urn:observation/urn:code/@code='228272008'">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-healthbehavior" onChange="checkOptions('healthbehavior')" checked="checked" value="healthbehavior"/>
							<label for="print-healthbehavior" class="nonselectable"/> Tervisenäitajad</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='386053000']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-healthstate" onChange="checkOptions('healthstate')" checked="checked" value="healthstate"/>
							<label for="print-healthstate" class="nonselectable"/> Terviseseisundi ülevaade</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='DRUGSCH']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-drug" onChange="checkOptions('drug')" checked="checked" value="drug"/>
							<label for="print-drug" class="nonselectable"/> Ravimiskeem</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='63653004']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-invasivetool" onChange="checkOptions('invasivetool')" checked="checked" value="invasivetool"/>
							<label for="print-invasivetool" class="nonselectable"/> Invasiivsed vahendid</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='63653004']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-fall" onChange="checkOptions('fall')" checked="checked" value="fall"/>
							<label for="print-fall" class="nonselectable"/> Kahjustusega lõppenud kukkumine</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='370775006']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-safety" onChange="checkOptions('safety')" checked="checked" value="safety"/>
							<label for="print-safety" class="nonselectable"/> Kasutatud ohutusmeetmed</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='446262006']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-ulcer" onChange="checkOptions('ulcer')" checked="checked" value="ulcer"/>
							<label for="print-ulcer" class="nonselectable"/> Teenuse käigus tekkinud lamatised</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='NURSING_CONSULT']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-visits" onChange="checkOptions('visits')" checked="checked" value="visits"/>
							<label for="print-visits" class="nonselectable"/> Osutatud konsultatsioonid ja koduvisiidid</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='NURSE_SUM']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-acts" onChange="checkOptions('acts')" checked="checked" value="acts"/>
							<label for="print-acts" class="nonselectable"/> Teostatud õendusabiteenuse tegevused</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody//urn:component/urn:section[urn:code/@code='REGIME']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-regime" onChange="checkOptions('regime')" checked="checked" value="regime"/>
							<label for="print-regime" class="nonselectable"/> Tähelepanekud ja soovitused edaspidiseks</td>
					</tr>
				</xsl:if>
				<tr>
					<td class="table-text-center">
						<img class="pointer-image" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo4RjZBMkNEMURDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo4RjZBMkNEMERDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6NDYzQkM0QjUzRTIwNjgxMTgwODNBNjg4RTQ3RDA1ODAiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" alt="prindi" onclick="printpage()"/>
					</td>
				</tr>
			</table>
		</div>
	</xsl:template>
	<!-- /tpl:Print -->
	<!-- /tpl:PrintPäis -->
	<xsl:template name="PrintPäis">
		<xsl:if test="translate(ext:statusCode/@ext:code, 'active', 'ACTIVE')='ACTIVE'">
			<div class="data-block">
				<p style="color:brown">
					<b>KINNITAMATA EPIKRIIS - TEENUS JÄTKUB!</b>
				</p>
			</div>
		</xsl:if>
		<div id="print-version-part" class="data-block show-only-in-print">
			<p>
				<b>Haigusjuhtumi nr <xsl:value-of select="urn:setId/@extension"/>.</b> Väljavõte kodu- ja iseseisva statsionaarse õenduse epikriisit nr <xsl:value-of select="urn:id/@extension"/> versioon <xsl:value-of select="urn:versionNumber/@value"/>.
			</p>
			<xsl:if test="urn:inFulfillmentOf/urn:order/urn:id/@extension">
				<p>
					<b>Saatekiri: </b>
					<xsl:value-of select="urn:inFulfillmentOf/urn:order/urn:code/@displayName"/> nr <xsl:value-of select="urn:inFulfillmentOf/urn:order/urn:id/@extension"/>.
			</p>
			</xsl:if>
			<hr/>
		</div>
		<div id="print-version-all" class="data-block show-version hide-in-browser">
			<p>
				<b>Haigusjuhtumi nr <xsl:value-of select="urn:setId/@extension"/>.</b> Kodu- ja iseseisva statsionaarse õenduse epikriis nr <xsl:value-of select="urn:id/@extension"/> versioon <xsl:value-of select="urn:versionNumber/@value"/>.
			</p>
			<xsl:if test="urn:inFulfillmentOf/urn:order/urn:id/@extension">
				<p>
					<b>Saatekiri: </b>
					<xsl:value-of select="urn:inFulfillmentOf/urn:order/urn:code/@displayName"/> nr <xsl:value-of select="urn:inFulfillmentOf/urn:order/urn:id/@extension"/>.
			</p>
			</xsl:if>
			<hr/>
		</div>
	</xsl:template>
	<!-- /tpl:PrintPäis -->
	<!-- tpl:Päis -->
	<xsl:template name="Päis">
		<xsl:variable name="encompassing" select="urn:componentOf/urn:encompassingEncounter"/>
		<xsl:variable name="entity" select="$encompassing/urn:encounterParticipant/urn:assignedEntity"/>
		<xsl:variable name="encounter" select="$encompassing/ext:encounter"/>
		<xsl:variable name="patientRole" select="urn:recordTarget/urn:patientRole"/>
		<!-- Patsient -->
		<div class="data-block">
			<h1>
				<xsl:call-template name="Nimi">
					<xsl:with-param name="nimi" select="$patientRole/urn:patient/urn:name"/>
				</xsl:call-template>
			</h1>
			<h2 class="code">
				<xsl:value-of select="$patientRole/urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.2.')]/@extension"/>
			</h2>
			<h2>Teenus: 
			<span class="blue-text">
					<xsl:value-of select="$encompassing/urn:code/@displayName"/>
				</span>
			</h2>
			<h2 style="padding-top: 0px">
		Algus: 
			<span class="blue-text">
					<xsl:call-template name="Kuupäev">
						<xsl:with-param name="kuupäev" select="$encompassing/urn:effectiveTime/urn:low/@value"/>
					</xsl:call-template>
				</span>
				<xsl:if test="$encompassing/urn:effectiveTime/urn:high/@value">
			ja lõpp: 
			<span class="blue-text">
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$encompassing/urn:effectiveTime/urn:high/@value"/>
						</xsl:call-template>
					</span>
				</xsl:if>
			</h2>
			<a id="show-all-hidden-link" class="right hide-in-print">
				<b class="toggle-link" status_text="Näita kõiki andmeid;Tagasi lühivaatesse">Näita kõiki andmeid</b>
			</a>
            <!-- Surm -->
            <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section/urn:entry[urn:observation/urn:code/@code='399753006']">
                <hr class="hide-in-print"/>
				<table id="table-death">
					<tr>
						<td>
							<b>SURM</b>
						</td>
						<xsl:for-each select="urn:observation[urn:code/@code='399753006']/urn:effectiveTime">
							<td>
								<b>Surma aeg: </b>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="@value"/>
								</xsl:call-template>
							</td>
						</xsl:for-each>
					</tr>
				</table>
			</xsl:for-each>
			<!-- /Patient data -->
		</div>
	</xsl:template>
	<!-- /xsl:template:Päis -->
	<!-- tpl:START -->
	<xsl:template name="KliinilineDiagnoos">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DGN']">
			<div id="diagnosis-block" class="data-block">
				<hr/>
				<a id="part-diagnoos" class="bookmarklink"/>
				<h2>Kliiniline diagnoos</h2>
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
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']">
					<xsl:variable name="showKliinilineTNM" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/@code"/>
					<xsl:variable name="showKliinilineStaadium" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.75.')]/@displayName"/>
					<xsl:variable name="showPatoloogilineTNM" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/@code"/>
					<xsl:variable name="showPatoloogilineStaadium" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.76.')]/@displayName"/>
					<table class="white-table">
						<thead>
							<tr class="sub-header blue-text">
								<td colspan="6">Pahaloomulise kasvaja levik</td>
							</tr>
							<tr>
								<th>Paikmed</th>
								<xsl:if test="$showKliinilineTNM">
									<th>Kliinilne TNM</th>
								</xsl:if>
								<xsl:if test="$showKliinilineStaadium">
									<th>Kliiniline staadium</th>
								</xsl:if>
								<xsl:if test="$showPatoloogilineTNM">
									<th>Patoloogiline TNM</th>
								</xsl:if>
								<xsl:if test="$showPatoloogilineStaadium">
									<th>Patoloogiline staadium</th>
								</xsl:if>
								<th>Diferentseerumisaste</th>
							</tr>
						</thead>
						<tbody>
							<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']">
								<tr>
									<td>
										<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.44.')]/@displayName"/>
									</td>
									<xsl:if test="$showKliinilineTNM">
										<td>
											<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/@code"/>
										</td>
									</xsl:if>
									<xsl:if test="$showKliinilineStaadium">
										<td>
											<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.75.')]/@displayName"/>
										</td>
									</xsl:if>
									<xsl:if test="$showPatoloogilineTNM">
										<td>
											<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/@code"/>
										</td>
									</xsl:if>
									<xsl:if test="$showPatoloogilineStaadium">
										<td>
											<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.76.')]/@displayName"/>
										</td>
									</xsl:if>
									<td class="table-text-center">
										<xsl:value-of select="urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.42.1']/@code"/>
									</td>
								</tr>
							</xsl:for-each>
						</tbody>
					</table>
				</xsl:if>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="patomorphologyTable">
		<xsl:param name="patomorphologyData"/>
		<xsl:for-each select="$patomorphologyData">
			<xsl:variable name="totalMainDiferentseerumiseAste" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.42.')])"/>
			<xsl:variable name="totalMainPahaloomuliseKasvajaLevik" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[urn:qualifier])"/>
			<xsl:variable name="totalMainResiduaaltuumor" select="count(urn:entryRelationship/urn:observation/urn:entryRelationship/urn:observation[urn:code[starts-with(@codeSystem, '2.16.840.1.113883.6.')]])"/>
			<xsl:variable name="totalMainLümfovaskulaarneInvasioon1" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:entryRelationship/urn:observation[@negationInd = 'true'])"/>
			<xsl:variable name="totalMainLümfovaskulaarneInvasioon2" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:entryRelationship/urn:observation)"/>
			<xsl:variable name="totalMainLümfovaskulaarneInvasioon" select="$totalMainLümfovaskulaarneInvasioon2 - $totalMainLümfovaskulaarneInvasioon1"/>
			<xsl:variable name="totalMainStaadium" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.296.')])"/>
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
						<xsl:if test="$totalMainResiduaaltuumor != 0">
							<th>Residuaaltuumor</th>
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
						<xsl:if test="$totalMainResiduaaltuumor != 0">
							<td>
								<xsl:value-of select="urn:entryRelationship/urn:observation/urn:entryRelationship/urn:observation[urn:code[starts-with(@codeSystem, '2.16.840.1.113883.6.')]]/urn:value/@displayName"/>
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
			<xsl:if test="urn:entryRelationship/urn:observation[urn:interpretationCode/@code = 'PAT']">
				<table class="white-table no-bottom-margin">
					<tr class="sub-header">
						<td>Patomorfoloogiline diagnoos</td>
					</tr>
					<xsl:for-each select="$patomorphologyData/urn:entryRelationship[urn:observation/urn:interpretationCode/@code='PAT']">
						<tr>
							<td>
								<xsl:value-of select="urn:observation/urn:value/@displayName"/>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</xsl:if>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Ohutegurid">
		<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RISK_FACTOR' or urn:code/@code='ANAM']">
			<div id="riskfactors-block" class="data-block">
				<a id="part-riskfactors" class="bookmarklink"/>
				<hr/>
				<h2>Teadaolevad ohutegurid</h2>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANAM']/urn:text/urn:list/urn:item[@ID='ALL']/urn:content">
					<h3 class="sub-header blue-text">Teadaolevad allergiad</h3>
					<p class="text-content" style="padding-top: 0px">
						<xsl:copy-of select="node()"/>
					</p>
				</xsl:for-each>
				<br/>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RISK_FACTOR']">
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
				</xsl:for-each>
			</div>
		</xsl:if>
	</xsl:template>
	<!-- tpl: START-->
	<xsl:template name="AntropomeetrilisedNaitajad">
		<!-- section Antropomeetrilised näitajad -->
		<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='METRICS']">
			<div id="metrics-block" class="data-block">
				<a id="part-metrics" class="bookmarklink"/>
				<hr/>
				<h2>Antropomeetrilised näitajad</h2>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='METRICS']">
					<table class="white-table no-bottom-margin">
						<thead>
							<tr>
								<th>Kuupäev</th>
								<th>Antropomeetrilised näitajad</th>
								<th>Tulemus</th>
							</tr>
						</thead>
						<xsl:for-each select="urn:entry/urn:observation[urn:code/@code!='424144002']">
							<xsl:sort select="urn:effectiveTime/@value"/>
							<tr>
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:value-of select="urn:code/@displayName"/>
								</td>
								<td>
									<xsl:if test="urn:code/@code!='60621009'">
										<xsl:value-of select="urn:value/@value"/> &#160; <xsl:value-of select="urn:value/@unit"/>
									</xsl:if>
									<!-- calling KMI calculation template -->
									<xsl:if test="urn:code/@code='60621009'">
										<xsl:call-template name="arvutaKMI">
											<xsl:with-param name="mass" select="urn:value/urn:numerator/@value"/>
											<xsl:with-param name="jagaja" select="urn:value/urn:denominator/@value"/>
										</xsl:call-template> &#160; <xsl:value-of select="urn:value/urn:numerator/@unit"/>/m<sup>2</sup>
									</xsl:if>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:for-each>
			</div>
		</xsl:if>
	</xsl:template>
	<!--tpl: START-->
	<xsl:template name="Tervisekaitumine">
		<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='228272008']/urn:entry/urn:observation[urn:code/@code='228272008']">
			<div id="healthbehavior-block" class="data-block">
				<a id="part-healthbehavior" class="bookmarklink"/>
				<hr/>
				<h2>Tervisekäitumine</h2>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='228272008']/urn:entry/urn:observation[urn:code/@code='228272008']">
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='229819007']">
						<span style="line-height: 1.6">
							<b>Tubakatoodete tarvitamine: </b>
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
			</div>
		</xsl:if>
	</xsl:template>
	<!--tpl: START-->
	<xsl:template name="TerviseseisundiYlevaade">
		<div id="healthstate-block" class="data-block">
			<a id="part-healthstate" class="bookmarklink"/>
			<hr/>
			<h2>Terviseseisundi ülevaade</h2>
			<xsl:variable name="suhtlemine" select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118228005']"/>
			<xsl:variable name="sydametegevus" select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']"/>
			<xsl:variable name="veresoonkond" select="//urn:entryRelationship/urn:observation[urn:code/@code='364075005' or urn:code/@code='386725007' or urn:code/@code='392570002' or urn:code/@code='267038008']"/>
			<xsl:variable name="hingamine" select="//urn:entryRelationship/urn:observation[urn:code/@code='86290005' or urn:code/@code='431314004' or urn:code/@code='371825009']"/>
			<xsl:variable name="valu" select="//urn:entryRelationship/urn:observation[urn:code/@code='406189006']"/>
			<xsl:variable name="igapaevatoimingud" select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']"/>
			<xsl:variable name="toimingud" select="//urn:entryRelationship/urn:observation[urn:code/@code='284785009' or urn:code/@code='284779002' or urn:code/@code='700460004' or urn:code/@code='700459009' or urn:code/@code='282097004' or urn:code/@code='301438001' or urn:code/@code='301680009' or urn:code/@code='129839007']"/>
			<xsl:variable name="eritamine" select="//urn:entryRelationship/urn:observation[urn:code/@code='63911002']"/>
			<xsl:variable name="soomine" select="//urn:entryRelationship/urn:observation[urn:code/@code='364645004']"/>
			<xsl:variable name="vaimne" select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']"/>
			<xsl:variable name="magamine" select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='363817001']"/>
			<xsl:variable name="nahk" select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='422000003']"/>
			<xsl:variable name="haav" select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='422000003']/urn:entryRelationship/urn:observation[urn:code/@code='416462003']"/>
			<xsl:variable name="lamatis" select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='422000003']/urn:entryRelationship/urn:observation[urn:code/@code='399912005']"/>
			<xsl:variable name="lamatisetekkerisk" select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='422000003']/urn:entryRelationship/urn:observation[urn:code/@code='443428004']"/>
			<xsl:variable name="abivahend" select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship//urn:entryRelationship/urn:observation[urn:code/@code='272181003']"/>
			<xsl:if test="$suhtlemine">
				<h4 class="blue-text">Suhtlemine, kuulmine, nägemine</h4>
				<table class="white-table no-bottom-margin">
					<tr>
						<th/>
						<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000' and urn:entryRelationship/urn:observation/urn:code/@code='118228005']/urn:effectiveTime">
							<xsl:sort select="@value"/>
							<th>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="@value"/>
								</xsl:call-template>
							</th>
						</xsl:for-each>
					</tr>
					<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118228005']/urn:entryRelationship/urn:observation[urn:code/@code='365075001']">
						<tr>
							<td>Eneseväljendus</td>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118228005']">
								<xsl:sort select="../../urn:effectiveTime/@value"/>
								<td>
									<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='365075001']/urn:value/@displayName"/>
								&#160;</td>
							</xsl:for-each>
						</tr>
					</xsl:if>
					<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118228005']/urn:entryRelationship/urn:observation[urn:code/@code='385337002']">
						<tr>
							<td>Võime teistest aru saada</td>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118228005']">
								<xsl:sort select="../../urn:effectiveTime/@value"/>
								<td>
									<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='385337002']/urn:value/@displayName"/>
								&#160;</td>
							</xsl:for-each>
						</tr>
					</xsl:if>
					<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118228005']/urn:entryRelationship/urn:observation[urn:code/@code='118230007']">
						<tr>
							<td>Kuulmine</td>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118228005']">
								<xsl:sort select="../../urn:effectiveTime/@value"/>
								<td>
									<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='118230007']/urn:value/@displayName"/>
								&#160;</td>
							</xsl:for-each>
						</tr>
					</xsl:if>
					<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118228005']/urn:entryRelationship/urn:observation[urn:code/@code='301978000']">
						<tr>
							<td>Nägemine</td>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118228005']">
								<xsl:sort select="../../urn:effectiveTime/@value"/>
								<td>
									<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='301978000']/urn:value/@displayName"/>
								&#160;</td>
							</xsl:for-each>
						</tr>
					</xsl:if>
				</table>
				<br/>
				<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118228005']/urn:text">
					<xsl:sort select="../../../urn:effectiveTime/@value"/>
					<span style="line-height: 1.6">
						<b>Märkused (<xsl:call-template name="Kuupäev">
								<xsl:with-param name="kuupäev" select="../../../urn:effectiveTime/@value"/>
							</xsl:call-template>): </b>
						<xsl:value-of select="."/>
					</span>
					<br/>
				</xsl:for-each>
				<br/>
			</xsl:if>
			<xsl:if test="$sydametegevus">
				<h4 class="blue-text">Südametegevus, kehatemperatuur, hingamine, valu</h4>
				<xsl:if test="$veresoonkond">
					<h3 class="sub-header">Südame ja veresoonkonna seisund</h3>
					<table class="white-table no-bottom-margin">
						<tr>
							<th/>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000' and urn:entryRelationship/urn:observation/urn:code/@code='118227000']/urn:effectiveTime">
								<xsl:sort select="@value"/>
								<th>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="@value"/>
									</xsl:call-template>
								</th>
							</xsl:for-each>
						</tr>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']/urn:entryRelationship/urn:observation[urn:code/@code='364075005']">
							<tr>
								<td>Pulss</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='364075005']/urn:value">
											<xsl:value-of select="@value"/>
											<xsl:text> l/min</xsl:text>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']/urn:entryRelationship/urn:observation[urn:code/@code='386725007']">
							<tr>
								<td>Kehatemperatuur</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='386725007']/urn:value">
											<xsl:value-of select="@value"/>
											<xsl:text> </xsl:text>
											<xsl:value-of select="@unit"/>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']/urn:entryRelationship/urn:observation[urn:code/@code='392570002']">
							<tr>
								<td>Vererõhk</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='392570002']">
											<xsl:for-each select="urn:entryRelationship/urn:observation">
												<xsl:value-of select="urn:code/@displayName"/>, <xsl:value-of select="urn:targetSiteCode/@displayName"/>: <xsl:value-of select="urn:value/@value"/>
												<xsl:text> </xsl:text>
												<xsl:value-of select="urn:value/@unit"/>
												<br/>
											</xsl:for-each>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']/urn:entryRelationship/urn:observation[urn:code/@code='267038008']">
							<tr>
								<td>Tursed</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='267038008']">
								Esineb turseid: : <xsl:call-template name="negationIndMap"/>
											<xsl:if test="urn:targetSiteCode/urn:originalText">
												<br/>
									Asukoha kirjeldus: <xsl:value-of select="urn:targetSiteCode/urn:originalText"/>
											</xsl:if>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
					</table>
					<br/>
				</xsl:if>
				<xsl:if test="$hingamine">
					<h3 class="sub-header">Hingamiselundkonna seisund</h3>
					<table class="white-table no-bottom-margin">
						<tr>
							<th/>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000' and urn:entryRelationship/urn:observation/urn:code/@code='118227000']/urn:effectiveTime">
								<xsl:sort select="@value"/>
								<th>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="@value"/>
									</xsl:call-template>
								</th>
							</xsl:for-each>
						</tr>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']/urn:entryRelationship/urn:observation[urn:code/@code='86290005']">
							<tr>
								<td>Hingamissagedus</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='86290005']/urn:value">
											<xsl:value-of select="@value"/>
											<xsl:text> korda/min</xsl:text>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']/urn:entryRelationship/urn:observation[urn:code/@code='431314004']">
							<tr>
								<td>SpO2</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='431314004']/urn:value">
											<xsl:value-of select="@value"/>
											<xsl:text> </xsl:text>
											<xsl:value-of select="@unit"/>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']/urn:entryRelationship/urn:observation[urn:code/@code='371825009']">
							<tr>
								<td>Hapnikravi</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='371825009']">
										Patsient kasutab lisahapnikku : <xsl:call-template name="negationIndMap"/>
											<xsl:for-each select="urn:value">
												<br/>
												<xsl:choose>
													<xsl:when test="urn:low/@value and urn:high/@value">
														<xsl:value-of select="urn:low/@value"/>
														<xsl:text> - </xsl:text>
														<xsl:value-of select="urn:high/@value"/>
													</xsl:when>
													<xsl:otherwise>
														<xsl:value-of select="@value"/>
													</xsl:otherwise>
												</xsl:choose>
												<xsl:text> l/min</xsl:text>
											</xsl:for-each>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
					</table>
					<br/>
				</xsl:if>
				<xsl:if test="$valu">
					<h3 class="sub-header">Valu</h3>
					<table class="white-table no-bottom-margin">
						<tr>
							<th/>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000' and urn:entryRelationship/urn:observation/urn:code/@code='118227000']/urn:effectiveTime">
								<xsl:sort select="@value"/>
								<th>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="@value"/>
									</xsl:call-template>
								</th>
							</xsl:for-each>
						</tr>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']/urn:entryRelationship/urn:observation[urn:code/@code='406189006']/urn:value">
							<tr>
								<td>Hinnang valuskaalal</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='406189006']/urn:value/@value"/>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']/urn:entryRelationship/urn:observation[urn:code/@code='406189006']/urn:entryRelationship/urn:observation[urn:code/@code='700469003']">
							<tr>
								<td>Esinemise sagedus</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='406189006']/urn:entryRelationship/urn:observation[urn:code/@code='700469003']">
											<xsl:value-of select="urn:value/@displayName"/>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']/urn:entryRelationship/urn:observation[urn:code/@code='406189006']/urn:entryRelationship/urn:observation[urn:code/@code='301369003']">
							<tr>
								<td>Liik</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='406189006']/urn:entryRelationship/urn:observation[urn:code/@code='301369003']/urn:value">
											<xsl:value-of select="@displayName"/>
											<xsl:if test="position() != last()">
												<xsl:text>, </xsl:text>
											</xsl:if>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']/urn:entryRelationship/urn:observation[urn:code/@code='406189006']/urn:text">
							<tr>
								<td>Täpsustav kirjeldus</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='406189006']/urn:text"/>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']/urn:entryRelationship/urn:observation[urn:code/@code='406189006']/urn:reasonCode">
							<tr>
								<td>Esile kutsuv tegur</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='406189006']/urn:reasonCode">
											<xsl:value-of select="@displayName"/>
											<xsl:text> </xsl:text>
											<xsl:if test="urn:originalText">
												<xsl:text> - </xsl:text>
												<xsl:value-of select="urn:originalText"/>
											</xsl:if>
											<xsl:if test="position() != last()">
												<xsl:text>, </xsl:text>
											</xsl:if>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']/urn:entryRelationship/urn:observation[urn:code/@code='406189006']/urn:entryRelationship/urn:observation[urn:code/@code='425831002']">
							<tr>
								<td>Leevendusvõtted</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='406189006']/urn:entryRelationship/urn:observation[urn:code/@code='425831002']/urn:value">
											<xsl:value-of select="@displayName"/>
											<xsl:if test="urn:originalText">
												<xsl:text> - </xsl:text>
												<xsl:value-of select="urn:originalText"/>
											</xsl:if>
											<xsl:if test="position() != last()">
												<xsl:text>, </xsl:text>
											</xsl:if>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
					</table>
					<br/>
				</xsl:if>
				<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='118227000']/urn:text">
					<xsl:sort select="../../../urn:effectiveTime/@value"/>
					<span style="line-height: 1.6">
						<b>Märkused (<xsl:call-template name="Kuupäev">
								<xsl:with-param name="kuupäev" select="../../../urn:effectiveTime/@value"/>
							</xsl:call-template>): </b>
						<xsl:value-of select="."/>
					</span>
					<br/>
				</xsl:for-each>
				<br/>
			</xsl:if>
			<xsl:if test="$igapaevatoimingud">
				<h4 class="blue-text">Igapäevatoimingud</h4>
				<xsl:if test="$toimingud">
					<table class="white-table no-bottom-margin">
						<tr>
							<th/>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000' and urn:entryRelationship/urn:observation/urn:code/@code='284545001']/urn:effectiveTime">
								<xsl:sort select="@value"/>
								<th>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="@value"/>
									</xsl:call-template>
								</th>
							</xsl:for-each>
						</tr>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='284785009']">
							<tr>
								<td>Üle keha pesemine</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='284785009']/urn:value/@displayName"/>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='284779002']">
							<tr>
								<td>Isiklik hügieen</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='284779002']/urn:value/@displayName"/>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='700460004']">
							<tr>
								<td>Ülakeha riietamine</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='700460004']/urn:value/@displayName"/>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='700459009']">
							<tr>
								<td>Alakeha riietamine</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='700459009']/urn:value/@displayName"/>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='282097004']">
							<tr>
								<td>Kõndimine</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='282097004']/urn:value/@displayName"/>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='301438001']">
							<tr>
								<td>Liikumine</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='301438001']/urn:value/@displayName"/>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='301680009']">
							<tr>
								<td>Liikuvus voodis</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='301680009']/urn:value/@displayName"/>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='129839007']">
							<tr>
								<td>Kukkumise risk</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='129839007']/urn:value/@displayName"/>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
					</table>
					<br/>
				</xsl:if>
				<xsl:if test="$eritamine">
					<h3 class="sub-header">Eritamine</h3>
					<table class="white-table no-bottom-margin">
						<tr>
							<th/>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000' and urn:entryRelationship/urn:observation/urn:entryRelationship/urn:observation/urn:code/@code='63911002']/urn:effectiveTime">
								<xsl:sort select="@value"/>
								<th>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="@value"/>
									</xsl:call-template>
								</th>
							</xsl:for-each>
						</tr>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='63911002']/urn:entryRelationship/urn:observation[urn:code/@code='714892009']">
							<tr>
								<td>Siirdumine tualetti</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='63911002']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='714892009']/urn:value/@displayName"/>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='63911002']/urn:entryRelationship/urn:observation[urn:code/@code='284899001']">
							<tr>
								<td>Tualeti kasutamine</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='63911002']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='284899001']/urn:value/@displayName"/>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='63911002']/urn:entryRelationship/urn:observation[urn:code/@code='249273002']">
							<tr>
								<td>Urotrakti leid</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='63911002']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='249273002']/urn:value/@displayName">
											<xsl:value-of select="."/>
											<xsl:text> </xsl:text>
											<xsl:if test="position() != last()">
												<xsl:text>, </xsl:text>
											</xsl:if>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='63911002']/urn:entryRelationship/urn:observation[urn:code/@code='386617003']">
							<tr>
								<td>Sooletrakti leid</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='63911002']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='386617003']/urn:value/@displayName">
											<xsl:value-of select="."/>
											<xsl:text> </xsl:text>
											<xsl:if test="position() != last()">
												<xsl:text>, </xsl:text>
											</xsl:if>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='63911002']/urn:entryRelationship/urn:observation[urn:code/@code='249521002']">
							<tr>
								<td>Iste sagedus</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='63911002']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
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
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
					</table>
					<br/>
				</xsl:if>
				<xsl:if test="$soomine">
					<h3 class="sub-header">Söömine ja joomine</h3>
					<table class="white-table no-bottom-margin">
						<tr>
							<th/>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000' and urn:entryRelationship/urn:observation/urn:entryRelationship/urn:observation/urn:code/@code='364645004']/urn:effectiveTime">
								<xsl:sort select="@value"/>
								<th>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="@value"/>
									</xsl:call-template>
								</th>
							</xsl:for-each>
						</tr>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='364645004']/urn:entryRelationship/urn:observation[urn:code/@code='288843005']">
							<tr>
								<td>Söömine</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='364645004']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='288843005']/urn:value/@displayName"/>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='364645004']/urn:entryRelationship/urn:observation[urn:code/@code='364646003']">
							<tr>
								<td>Toitumine</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='364645004']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='364646003']">
											<xsl:for-each select="urn:value">
												<xsl:value-of select="@displayName"/>
												<xsl:text> </xsl:text>
												<xsl:if test="position() != last()">
													<xsl:text>, </xsl:text>
												</xsl:if>
											</xsl:for-each>
											<xsl:if test="urn:text">
												<br/>
												<xsl:value-of select="urn:text"/>
											</xsl:if>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='364645004']/urn:entryRelationship/urn:observation[urn:code/@code='300255008']">
							<tr>
								<td>Suuõõne probleemid</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='364645004']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='300255008']">
								Esineb suuõõne probleeme: <xsl:call-template name="negationIndMap"/>
											<xsl:if test="urn:text">
												<br/>
												<xsl:value-of select="urn:text"/>
											</xsl:if>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
					</table>
					<br/>
				</xsl:if>
				<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:text">
					<xsl:sort select="../../../urn:effectiveTime/@value"/>
					<span style="line-height: 1.6">
						<b>Märkused (<xsl:call-template name="Kuupäev">
								<xsl:with-param name="kuupäev" select="../../../urn:effectiveTime/@value"/>
							</xsl:call-template>): </b>
						<xsl:value-of select="."/>
					</span>
					<br/>
				</xsl:for-each>
				<br/>
			</xsl:if>
			<xsl:if test="$vaimne">
				<h4 class="blue-text">Kognitiivne ja vaimse tervise seisund</h4>
					<table class="white-table no-bottom-margin">
						<tr>
							<th/>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000' and urn:entryRelationship/urn:observation/urn:code/@code='285231000']/urn:effectiveTime">
								<xsl:sort select="@value"/>
								<th>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="@value"/>
									</xsl:call-template>
								</th>
							</xsl:for-each>
						</tr>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']/urn:entryRelationship/urn:observation[urn:code/@code='363887009']">
							<tr>
								<td>Mälu</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='363887009']/urn:value/@displayName">
											<xsl:value-of select="."/>
											<xsl:if test="position() != last()">
												<xsl:text>, </xsl:text>
											</xsl:if>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']/urn:entryRelationship/urn:observation[urn:code/@code='35489007']">
							<tr>
								<td>Depressiivsuse hindamise skoor</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='35489007']">
											<xsl:value-of select="urn:value/@value"/>
											<xsl:if test="urn:text">
												<xsl:text> - </xsl:text>
												<xsl:value-of select="urn:text"/>
											</xsl:if>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']/urn:entryRelationship/urn:observation[urn:code/@code='197480006']">
							<tr>
								<td>Üldise ärevuse hindamise skoor</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='197480006']">
											<xsl:value-of select="urn:value/@value"/>
											<xsl:if test="urn:text">
												<xsl:text> - </xsl:text>
												<xsl:value-of select="urn:text"/>
											</xsl:if>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']/urn:entryRelationship/urn:observation[urn:code/@code='191722009']">
							<tr>
								<td>Agorafoobia-paanika hindamise skoor</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='191722009']">
											<xsl:value-of select="urn:value/@value"/>
											<xsl:if test="urn:text">
												<xsl:text> - </xsl:text>
												<xsl:value-of select="urn:text"/>
											</xsl:if>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']/urn:entryRelationship/urn:observation[urn:code/@code='25501002']">
							<tr>
								<td>Sotsiaalärevuse hindamise skoor</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='25501002']">
											<xsl:value-of select="urn:value/@value"/>
											<xsl:if test="urn:text">
												<xsl:text> - </xsl:text>
												<xsl:value-of select="urn:text"/>
											</xsl:if>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']/urn:entryRelationship/urn:observation[urn:code/@code='13791008']">
							<tr>
								<td>Asteenia hindamise skoor</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='13791008']">
											<xsl:value-of select="urn:value/@value"/>
											<xsl:if test="urn:text">
												<xsl:text> - </xsl:text>
												<xsl:value-of select="urn:text"/>
											</xsl:if>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']/urn:entryRelationship/urn:observation[urn:code/@code='193462001']">
							<tr>
								<td>Insomnia hindamise skoor</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='193462001']">
											<xsl:value-of select="urn:value/@value"/>
											<xsl:if test="urn:text">
												<xsl:text> - </xsl:text>
												<xsl:value-of select="urn:text"/>
											</xsl:if>
										</xsl:for-each>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
						<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']/urn:entryRelationship/urn:observation[urn:code/@code='363896009']">
							<tr>
								<td>Käitumine</td>
								<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']">
									<xsl:sort select="../../urn:effectiveTime/@value"/>
									<td>
										<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='363896009']/urn:value/@displayName"/>
								&#160;</td>
								</xsl:for-each>
							</tr>
						</xsl:if>
					</table>
					<br/>
				<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='285231000']/urn:text">
					<xsl:sort select="../../../urn:effectiveTime/@value"/>
					<span style="line-height: 1.6">
						<b>Märkused (<xsl:call-template name="Kuupäev">
								<xsl:with-param name="kuupäev" select="../../../urn:effectiveTime/@value"/>
							</xsl:call-template>): </b>
						<xsl:value-of select="."/>
					</span>
					<br/>
				</xsl:for-each>
				<br/>
			</xsl:if>
			<xsl:if test="$magamine">
				<h4 class="blue-text">Magamine</h4>
				<table class="white-table no-bottom-margin">
					<tr>
						<th/>
						<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000' and urn:entryRelationship/urn:observation/urn:code/@code='363817001']/urn:effectiveTime">
							<xsl:sort select="@value"/>
							<th>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="@value"/>
								</xsl:call-template>
							</th>
						</xsl:for-each>
					</tr>
					<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='363817001']">
						<tr>
							<td>Uni</td>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='363817001']">
								<xsl:sort select="../../urn:effectiveTime/@value"/>
								<td>
									<xsl:value-of select="urn:value/@displayName"/>
								&#160;</td>
							</xsl:for-each>
						</tr>
					</xsl:if>
					<xsl:if test="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='363817001']/urn:entryRelationship/urn:observation[urn:code/@code='248263006']">
						<tr>
							<td>Une kestus ööpäevas</td>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='363817001']">
								<xsl:sort select="../../urn:effectiveTime/@value"/>
								<td>
									<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='248263006']/urn:value/@value"/>
									<xsl:text> tundi</xsl:text>
								&#160;</td>
							</xsl:for-each>
						</tr>
					</xsl:if>
				</table>
				<br/>
				<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='363817001']/urn:text">
					<xsl:sort select="../../../urn:effectiveTime/@value"/>
					<span style="line-height: 1.6">
						<b>Märkused (<xsl:call-template name="Kuupäev">
								<xsl:with-param name="kuupäev" select="../../../urn:effectiveTime/@value"/>
							</xsl:call-template>): </b>
						<xsl:value-of select="."/>
					</span>
					<br/>
				</xsl:for-each>
				<br/>
			</xsl:if>
			<xsl:if test="$nahk">
				<h4 class="blue-text">Naha seisund</h4>
				<xsl:if test="$haav">
					<h3 class="sub-header">Haav/haavand</h3>
					<table class="white-table no-bottom-margin">
						<tr>
							<th>Hindamise kuupäev</th>
							<th>Mõõtmed</th>
							<th>Põhi</th>
							<th>Asukoht</th>
							<th>Viimane hooldus</th>
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="haav" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
							</th>
						</tr>
						<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='422000003']/urn:entryRelationship/urn:observation[urn:code/@code='416462003']">
							<xsl:sort select="../../../../urn:effectiveTime/@value"/>
							<tr>
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='410668003']">
								Pikkus: <xsl:value-of select="urn:value/@value"/>
										<xsl:text> </xsl:text>
										<xsl:value-of select="urn:value/@unit"/>
										<br/>
									</xsl:for-each>
									<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='103355008']">
								Laius: <xsl:value-of select="urn:value/@value"/>
										<xsl:text> </xsl:text>
										<xsl:value-of select="urn:value/@unit"/>
										<br/>
									</xsl:for-each>
									<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='131197000']">
								Sügavus: <xsl:value-of select="urn:value/@value"/>
										<xsl:text> </xsl:text>
										<xsl:value-of select="urn:value/@unit"/>
										<br/>
									</xsl:for-each>
								</td>
								<td>
									<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='1191000124107']/urn:value">
										<xsl:value-of select="@displayName"/>
										<xsl:if test="position() != last()">
											<xsl:text>, </xsl:text>
										</xsl:if>
									</xsl:for-each>
								</td>
								<td>
									<xsl:value-of select="urn:targetSiteCode/urn:originalText"/>
								</td>
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:entryRelationship/urn:act[urn:code/@code='225365006']/urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
								<td class="hide-in-print table-text-center">
									<input id="check-haav-{position()}" type="checkbox" class="haav-checkbox regular-checkbox opening-checkbox"/>
									<label for="check-haav-{position()}" class="nonselectable"/>
								</td>
							</tr>
							<tr class="tr-open">
								<td colspan="7" class="description-text">
									<div id="div-haav-{position()}" class="show-in-print haav-openable openable">
										<p class="description-text">
											<xsl:for-each select="urn:methodCode/urn:originalText">
												<span style="line-height: 1.6">
													<b>Hooldusel kasutatud vahendid: </b>
													<xsl:value-of select="."/>
													<br/>
												</span>
											</xsl:for-each>
											<xsl:for-each select="urn:text">
												<span style="line-height: 1.6">
													<xsl:value-of select="."/>
													<br/>
												</span>
											</xsl:for-each>
										</p>
									</div>
								</td>
							</tr>
						</xsl:for-each>
					</table>
					<br/>
				</xsl:if>
				<xsl:if test="$lamatisetekkerisk">
					<h3 class="sub-header">Lamatis</h3>
					<table class="white-table no-bottom-margin">
						<tr>
							<th/>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000' and urn:entryRelationship/urn:observation/urn:code/@code='422000003']/urn:effectiveTime">
								<xsl:sort select="@value"/>
								<th>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="@value"/>
									</xsl:call-template>
								</th>
							</xsl:for-each>
						</tr>
						<tr>
							<td>Lamatise tekkeriski hindamise skoor</td>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='422000003']">
								<xsl:sort select="../../urn:effectiveTime/@value"/>
								<td>
									<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='443428004']">
										<xsl:value-of select="urn:value/@value"/>
										<xsl:if test="urn:text">
											<xsl:text> - </xsl:text>
											<xsl:value-of select="urn:text"/>
										</xsl:if>
									</xsl:for-each>
								&#160;</td>
							</xsl:for-each>
						</tr>
					</table>
					<br/>
					<xsl:if test="$lamatis">
					<table class="white-table no-bottom-margin">
						<tr>
							<th>Lamatis teenusele saabumisel</th>
							<th>Tekkimise aeg</th>
							<th>Hindamise kuupäev</th>
							<th>Mõõtmed</th>
							<th>Aste</th>
							<th>Asukoht</th>
							<th>Viimane hooldus</th>
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="lamatis" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
							</th>
						</tr>
						<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='422000003']/urn:entryRelationship/urn:observation[urn:code/@code='399912005']">
							<xsl:sort select="../../../../urn:effectiveTime/@value"/>
							<tr>
								<td>
										<xsl:call-template name="negationIndMap"/>
								</td>
								<td>
									<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='410668003']">
								Pikkus: <xsl:value-of select="urn:value/@value"/>
										<xsl:text> </xsl:text>
										<xsl:value-of select="urn:value/@unit"/>
										<br/>
									</xsl:for-each>
									<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='103355008']">
								Laius: <xsl:value-of select="urn:value/@value"/>
										<xsl:text> </xsl:text>
										<xsl:value-of select="urn:value/@unit"/>
										<br/>
									</xsl:for-each>
								</td>
								<td>
									<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='420592002']/urn:value/@displayName"/>
								</td>
								<td>
									<xsl:value-of select="urn:targetSiteCode/urn:originalText"/>
								</td>
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:entryRelationship/urn:act[urn:code/@code='225365006']/urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
								<td class="hide-in-print table-text-center">
									<input id="check-lamatis-{position()}" type="checkbox" class="lamatis-checkbox regular-checkbox opening-checkbox"/>
									<label for="check-lamatis-{position()}" class="nonselectable"/>
								</td>
							</tr>
							<tr class="tr-open">
								<td colspan="9" class="description-text">
									<div id="div-lamatis-{position()}" class="show-in-print lamatis-openable openable">
										<p class="description-text">
											<xsl:for-each select="urn:methodCode/urn:originalText">
												<span style="line-height: 1.6">
													<b>Hooldusel kasutatud vahendid: </b>
													<xsl:value-of select="."/>
													<br/>
												</span>
											</xsl:for-each>
											<xsl:for-each select="urn:text">
												<span style="line-height: 1.6">
													<xsl:value-of select="."/>
													<br/>
												</span>
											</xsl:for-each>
										</p>
									</div>
								</td>
							</tr>
						</xsl:for-each>
					</table>
					</xsl:if>
					<br/>
				</xsl:if>
				<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000']/urn:entryRelationship/urn:observation[urn:code/@code='422000003']/urn:text">
					<xsl:sort select="../../../urn:effectiveTime/@value"/>
					<span style="line-height: 1.6">
						<b>Märkused (<xsl:call-template name="Kuupäev">
								<xsl:with-param name="kuupäev" select="../../../urn:effectiveTime/@value"/>
							</xsl:call-template>): </b>
						<xsl:value-of select="."/>
					</span>
					<br/>
				</xsl:for-each>
				<br/>
			</xsl:if>
			<!-- 27.01.26 Täiendatud xpath'e nii, et abivahendite puudumisel ei tekiks tühja kuupäeva veergu -->
			<xsl:if test="$abivahend">
				<h4 class="blue-text">Kasutatavad abivahendid ja meditsiiniseadmed</h4>
				<table class="white-table no-bottom-margin">
					<tr>
						<th/>
						<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000' and .//urn:entryRelationship/urn:observation/urn:code/@code='272181003']">
							<xsl:sort select="urn:effectiveTime/@value"/>
							<th>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</th>
						</xsl:for-each>
					</tr>
					<xsl:if test="$suhtlemine/urn:entryRelationship/urn:observation/urn:code/@code='272181003'">
						<tr>
							<td>Suhtlemine, kuulmine, nägemine</td>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000' and .//urn:entryRelationship/urn:observation/urn:code/@code='272181003']">
								<xsl:sort select="urn:effectiveTime/@value"/>
								<td>
									<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='118228005']/urn:entryRelationship/urn:observation[urn:code/@code='272181003']/urn:value">
										<xsl:value-of select="@displayName"/>
										<xsl:if test="position() != last()">
											<xsl:text>, </xsl:text>
										</xsl:if>
									</xsl:for-each>
								&#160;</td>
							</xsl:for-each>
						</tr>
					</xsl:if>
					<xsl:if test="$sydametegevus/urn:entryRelationship/urn:observation/urn:code/@code='272181003'">
						<tr>
							<td>Südametegevus, kehatemperatuur, hingamine, valu</td>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000' and .//urn:entryRelationship/urn:observation/urn:code/@code='272181003']">
								<xsl:sort select="urn:effectiveTime/@value"/>
								<td>
									<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='118227000']/urn:entryRelationship/urn:observation[urn:code/@code='272181003']/urn:value">
										<xsl:value-of select="@displayName"/>
										<xsl:if test="position() != last()">
											<xsl:text>, </xsl:text>
										</xsl:if>
									</xsl:for-each>
								&#160;</td>
							</xsl:for-each>
						</tr>
					</xsl:if>
					<xsl:if test="$igapaevatoimingud/urn:entryRelationship/urn:observation/urn:code/@code='272181003'">
						<tr>
							<td>Igapäevatoimingud</td>
							<xsl:for-each select="//urn:entry/urn:observation[urn:code/@code='386053000' and .//urn:entryRelationship/urn:observation/urn:code/@code='272181003']">
								<xsl:sort select="urn:effectiveTime/@value"/>
								<td>
									<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='284545001']/urn:entryRelationship/urn:observation[urn:code/@code='272181003']/urn:value">
										<xsl:value-of select="@displayName"/>
										<xsl:if test="position() != last()">
											<xsl:text>, </xsl:text>
										</xsl:if>
									</xsl:for-each>
								&#160;</td>
							</xsl:for-each>
						</tr>
					</xsl:if>
				</table>
				<br/>
			</xsl:if>
		</div>
	</xsl:template>
	<!--tpl: START-->
	<xsl:template name="Ravimiskeem">
		<xsl:if test="//urn:component/urn:section[urn:code/@code='DRUGSCH']">
			<div id="drug-block" class="data-block">
				<a id="part-drug" class="bookmarklink"/>
				<hr/>
				<h2>Ravimiskeem</h2>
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
			</div>
		</xsl:if>
	</xsl:template>
	<!--tpl: START-->
	<xsl:template name="InvasiivsedVahendid">
		<xsl:if test="//urn:component/urn:section[urn:code/@code='63653004']">
			<xsl:variable name="materjal" select="//urn:entry/urn:observation[urn:code/@code='63653004']/urn:entryRelationship/urn:observation[urn:code/@code='260769002']/urn:value/@displayName"/>
			<xsl:variable name="suurus" select="//urn:entry/urn:observation[urn:code/@code='63653004']/urn:entryRelationship/urn:observation[urn:code/@code='255506008']/urn:value"/>
			<xsl:variable name="korrastamiseAeg" select="//urn:entry/urn:observation[urn:code/@code='63653004']/urn:entryRelationship/urn:act[urn:code/@code='370771002']/urn:effectiveTime/@value"/>
			<xsl:variable name="eemaldamiseAeg" select="//urn:entry/urn:observation[urn:code/@code='63653004']/urn:entryRelationship/urn:act[urn:code/@code='128538000']/urn:effectiveTime/@value"/>
			<div id="invasivetool-block" class="data-block">
				<a id="part-invasivetool" class="bookmarklink"/>
				<hr/>
				<h2>Invasiivsed vahendid</h2>
				<br/>
				<xsl:for-each select="//urn:component/urn:section[urn:code/@code='63653004']">
					<table class="white-table no-bottom-margin">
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
								<td colspan="7" class="description-text">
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
				</xsl:for-each>
			</div>
		</xsl:if>
	</xsl:template>
	<!-- tpl: START-->
	<xsl:template name="Kukkumine">
		<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='INJ_FALL']">
			<xsl:variable name="kukkumisePohjus" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='INJ_FALL']/urn:entry/urn:observation/urn:reasonCode/@displayName"/>
			<xsl:variable name="kukkumiseTapsustus" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='INJ_FALL']/urn:entry/urn:observation/urn:value/@displayName"/>
			<div id="fall-block" class="data-block">
				<a id="part-fall" class="bookmarklink"/>
				<hr/>
				<h2>Kahjustusega lõppenud kukkumine</h2>
				<br/>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='INJ_FALL']">
					<table class="white-table no-bottom-margin">
						<thead>
							<tr>
								<th>Kukkumise kuupäev</th>
								<th>Kahjustuse raskusaste</th>
								<xsl:if test="$kukkumisePohjus">
									<th>Kukkumise põhjus</th>
								</xsl:if>
								<xsl:if test="$kukkumiseTapsustus">
									<th>Täpsustus</th>
								</xsl:if>
							</tr>
						</thead>
						<xsl:for-each select="urn:entry/urn:observation">
							<tr>
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='405146003']">
										<xsl:value-of select="urn:value/@displayName"/>
										<br/>
										<xsl:for-each select="urn:text">
											<span style="line-height: 1.6">
												<b>Märkused: </b>
												<xsl:value-of select="."/>
											</span>
											<br/>
										</xsl:for-each>
									</xsl:for-each>
									<!--xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='405146003']/urn:value/@displayName"/>
									<br/>
									<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='405146003']/urn:text">
										<span style="line-height: 1.6">
											<b>Märkused: </b>
											<xsl:value-of select="."/>
										</span>
										<br/>
									</xsl:for-each-->
								</td>
								<xsl:if test="$kukkumisePohjus">
									<td>
										<xsl:for-each select="urn:reasonCode">
											<xsl:value-of select="@displayName"/>
											<xsl:if test="position() != last()">, </xsl:if>
										</xsl:for-each>
									</td>
								</xsl:if>
								<xsl:if test="$kukkumiseTapsustus">
									<td>
										<xsl:value-of select="urn:value/@displayName"/>
									</td>
								</xsl:if>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:for-each>
			</div>
		</xsl:if>
	</xsl:template>
	<!--tpl: START-->
	<xsl:template name="Ohutusmeetmed">
		<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='370775006']/urn:entry/urn:observation[urn:code/@code='370775006']">
			<div id="safety-block" class="data-block">
				<a id="part-safety" class="bookmarklink"/>
				<hr/>
				<h2>Kasutatud ohutusmeetmed</h2>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='370775006']/urn:entry/urn:observation[urn:code/@code='370775006']">
					<xsl:variable name="kestvus" select="urn:effectiveTime/urn:width/@value"/>
					<span style="line-height: 1.6">
						<b>Ohutusmeetme tüüp: </b>
						<xsl:for-each select="urn:value/@displayName">
							<xsl:value-of select="."/>
							<xsl:for-each select="../urn:originalText"> - <xsl:value-of select="."/>
							</xsl:for-each>
							<xsl:if test="position() != last()">, </xsl:if>
						</xsl:for-each>
					</span>
					<br/>
					<span style="line-height: 1.6">
						<b>Kasutamise kordade arv: </b>
						<xsl:value-of select="urn:value/@value"/>
					</span>
					<br/>
					<span style="line-height: 1.6">
						<b>Kasutamise ajaline kestvus: </b>
						<xsl:if test="substring($kestvus, 9, 2) != ''">
							<xsl:value-of select="substring($kestvus, 9, 2)"/>
						</xsl:if>
						<xsl:if test="substring($kestvus, 11, 2) != ''">
							<xsl:text>.</xsl:text>
							<xsl:value-of select="substring($kestvus, 11, 2)"/>
						</xsl:if>
						<xsl:if test="substring($kestvus, 13, 2) != ''">
							<xsl:text>.</xsl:text>
							<xsl:value-of select="substring($kestvus, 13, 2)"/>
						</xsl:if>
					</span>
					<br/>
				</xsl:for-each>
			</div>
		</xsl:if>
	</xsl:template>
	<!--tpl: START-->
	<xsl:template name="Lamatised">
		<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='446262006']/urn:entry/urn:observation/@negationInd!='true'">
			<div id="ulcer-block" class="data-block">
				<a id="part-ulcer" class="bookmarklink"/>
				<hr/>
				<h2>Teenuse käigus tekkinud lamatised</h2>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='446262006']/urn:entry/urn:observation/urn:entryRelationship/urn:observation">
					<span style="line-height: 1.6">
						<b>Tekke kuupäev ja kellaaeg: </b>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
						</xsl:call-template>
					</span>
					<br/>
					<span style="line-height: 1.6">
						<b>Aste: </b>
						<xsl:value-of select="urn:entryRelationship/urn:observation[urn:code/@code='420592002']/urn:value/@displayName"/>
					</span>
					<br/>
				</xsl:for-each>
			</div>
		</xsl:if>
	</xsl:template>
	<!--tpl: START-->
	<xsl:template name="Visiidid">
		<xsl:if test="//urn:component/urn:section[urn:code/@code='NURSING_CONSULT']">
			<div id="visits-block" class="data-block">
				<a id="part-visits" class="bookmarklink"/>
				<hr/>
				<h2>Osutatud konsultatsioonid ja koduvisiidid</h2>
				<xsl:for-each select="//urn:component/urn:section[urn:code/@code='NURSING_CONSULT']/urn:entry/urn:observation[urn:code/@code='439708006' and urn:code/urn:qualifier/urn:value/@code='252109000']">
					<span style="line-height: 1.6">
						<b>Teostatud koduvisiitide arv: </b>
						<xsl:value-of select="urn:value/@value"/>
					</span>
					<br/>
					<br/>
				</xsl:for-each>
				<xsl:if test="//urn:component/urn:section[urn:code/@code='NURSING_CONSULT']/urn:entry/urn:observation[urn:code/@code='11429006']">
					<table class="white-table no-bottom-margin">
						<tr>
							<th>Konsultatsiooni kuupäev</th>
							<th>Konsultatsiooni teostaja</th>
							<th>Amet</th>
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="visiit" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
							</th>
						</tr>
						<xsl:for-each select="//urn:component/urn:section[urn:code/@code='NURSING_CONSULT']/urn:entry/urn:observation[urn:code/@code='11429006']">
							<tr>
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:call-template name="Nimi">
										<xsl:with-param name="nimi" select="urn:performer/urn:assignedEntity/urn:assignedPerson/urn:name"/>
									</xsl:call-template>
									<xsl:for-each select="urn:performer/urn:assignedEntity/urn:id">
										<span>
											<xsl:text> (</xsl:text>
											<xsl:value-of select="@extension"/>
											<xsl:text>)</xsl:text>
										</span>
									</xsl:for-each>
								</td>
								<td>
									<xsl:value-of select="urn:performer/urn:assignedEntity/urn:code/@displayName"/>
								</td>
								<td class="hide-in-print table-text-center">
									<input id="check-visiit-{position()}" type="checkbox" class="visiit-checkbox regular-checkbox opening-checkbox"/>
									<label for="check-visiit-{position()}" class="nonselectable"/>
								</td>
							</tr>
							<tr class="tr-open">
								<td colspan="7" class="description-text">
									<div id="div-visiit-{position()}" class="show-in-print visiit-openable openable">
										<p class="description-text">
											<xsl:for-each select="urn:reasonCode/urn:originalText">
												<span style="line-height: 1.6">
													<b>Eesmärk: </b>
													<xsl:value-of select="."/>
													<br/>
												</span>
											</xsl:for-each>
											<xsl:for-each select="urn:value">
												<span style="line-height: 1.6">
													<b>Tulemus: </b>
													<xsl:value-of select="."/>
													<br/>
												</span>
											</xsl:for-each>
										</p>
									</div>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:if>
			</div>
		</xsl:if>
	</xsl:template>
	<!-- tpl: START-->
	<xsl:template name="Tegevused">
		<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='NURSE_SUM']">
			<xsl:variable name="sagedus" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='NURSE_SUM']/urn:entry/urn:observation/urn:value/urn:period/@value"/>
			<xsl:variable name="tegevuseKirjeldus" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='NURSE_SUM']/urn:entry/urn:observation/urn:text"/>
			<div id="acts-block" class="data-block">
				<a id="part-acts" class="bookmarklink"/>
				<hr/>
				<h2>Teostatud õendusabiteenuse tegevused</h2>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='NURSE_SUM']">
					<table class="white-table no-bottom-margin">
						<thead>
							<tr>
								<th>Tegevus</th>
								<xsl:if test="$sagedus">
									<th>Sagedus</th>
								</xsl:if>
								<xsl:if test="$tegevuseKirjeldus">
									<th>Kirjeldus</th>
								</xsl:if>
							</tr>
						</thead>
						<xsl:for-each select="urn:entry/urn:observation">
							<tr>
								<td>
									<xsl:value-of select="urn:code/@displayName"/>
								</td>
								<xsl:if test="$sagedus">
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
								</xsl:if>
								<xsl:if test="$tegevuseKirjeldus">
									<td>
										<xsl:value-of select="urn:text"/>
									</td>
								</xsl:if>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:for-each>
			</div>
		</xsl:if>
	</xsl:template>
	<xsl:template name="SeisundJuhuLopetamisel">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='STATE']">
			<div class="data-block print-together">
				<hr/>
				<h2>Patsiendi seisund juhu lõpetamisel</h2>
				<span style="line-height: 1.6">
					<b>Patsiendi seisund: </b>
					<xsl:value-of select="urn:entry/urn:observation/urn:code/@displayName"/>
				</span>
				<br/>
				<span style="line-height: 1.6">
					<b>Seisundi kirjeldus: </b>
					<xsl:value-of select="urn:text"/>
				</span>
				<br/>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!--tpl: START-->
	<xsl:template name="Soovitused">
		<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='REGIME']">
			<div id="regime-block" class="data-block">
				<a id="part-regime" class="bookmarklink"/>
				<hr/>
				<h2>Tähelepanekud ja soovitused edaspidiseks</h2>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='REGIME']/urn:entry/urn:observation[urn:code/@code='224891009']">
					<span style="line-height: 1.6">
						<b>Patsient vajab järgnevat tervishoiuteenust: </b>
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
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='REGIME']/urn:entry/urn:observation[urn:code/@code='310134006']">
					<span style="line-height: 1.6">
						<b>Patsient vajab järgnevat sotsiaalteenust: </b>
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
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='REGIME']/urn:entry/urn:observation[urn:code/@code='427272008']">
					<span style="line-height: 1.6">
						<b>Soovitused perearstile: </b>
						<xsl:value-of select="urn:text"/>
					</span>
					<br/>
				</xsl:for-each>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='REGIME']/urn:entry/urn:observation[urn:code/@code='183049006']">
					<span style="line-height: 1.6">
						<b>Soovitused patsiendile, lähedasele: </b>
						<xsl:value-of select="urn:text"/>
					</span>
					<br/>
				</xsl:for-each>
			</div>
		</xsl:if>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Raviarst">
		<xsl:for-each select="urn:author">
			<div class="data-block print-together">
				<hr/>
				<xsl:for-each select="urn:assignedAuthor/urn:assignedPerson/urn:name">
					<div class="w-50 left">
						<h2 class="sub-header">Koostaja</h2>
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
						<tr>
							<td>
								<b>Telefon: </b>
								<span>
									<xsl:value-of select="substring-after(@value, 'tel:')"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:assignedAuthor/urn:telecom[starts-with(@value, 'mailto:')]">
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
					<xsl:for-each select="urn:languageCommunication/urn:languageCode">
						<tr>
							<td>
								<b>Suhtluskeel: </b>
								<span>
									<xsl:call-template name="Keel"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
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
					<xsl:for-each select="../../..//urn:observation[urn:code/@code='424144002']/urn:value">
						<tr>
							<td>
								<b>Vanus: </b>
								<span>
									<xsl:value-of select="@value"/>
									<xsl:text> </xsl:text>
									<xsl:value-of select="@unit"/>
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
					<xsl:for-each select="../urn:addr[@use!='H']">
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
					<xsl:for-each select="../urn:addr[@use='H']">
						<tr>
							<td>
								<b>Koduõendusteenuse osutamise koht: </b>
								<br/>
								<span>
									<xsl:call-template name="Aadress">
										<xsl:with-param name="addr" select="."/>
									</xsl:call-template>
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
				<p>Dokumendi keel: <xsl:call-template name="Keel"/>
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
					<table class="small-table">
						<xsl:for-each select="../urn:addr">
							<tr>
								<td>
									<b>Aadress: </b>
									<xsl:call-template name="Aadress">
										<xsl:with-param name="addr" select="."/>
									</xsl:call-template>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="../urn:telecom[starts-with(@value, 'tel:')]">
							<tr>
								<td>
									<b>Telefon: </b>
									<xsl:value-of select="substring-after(@value, 'tel:')"/>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</div>
			</xsl:for-each>
		</div>
	</xsl:template>
	<!-- helper templates -->
	<!-- tpl:START -->
	<xsl:template name="Nimi">
		<xsl:param name="nimi"/>
		<xsl:for-each select="$nimi">
			<xsl:choose>
				<xsl:when test="urn:given">
					<xsl:value-of select="urn:given"/>
					<xsl:text> </xsl:text>
					<xsl:value-of select="urn:family"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="."/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Aadress">
		<xsl:param name="addr"/>
		<xsl:if test="urn:streetAddressLine/text()">
			<xsl:value-of select="urn:streetAddressLine"/>
			<xsl:if test="urn:city or urn:county or urn:postalCode or urn:direction or urn:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:streetName/text() or urn:streetNameBase/text() or urn:censusTract/text()">
			<xsl:value-of select="urn:censusTract"/>
			<xsl:value-of select="urn:streetNameBase"/>
			<xsl:if test="urn:streetName/text() and urn:censusTract/text()">
				<xsl:text>,</xsl:text>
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
					<xsl:text>,</xsl:text>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
		<xsl:if test="urn:additionalLocator/text()">
			<xsl:value-of select="urn:additionalLocator"/>
			<xsl:if test="urn:city or urn:county or urn:postalCode or urn:direction or urn:country or urn:censusTract">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:precinct/text()">
			<xsl:value-of select="urn:precinct"/>
			<xsl:if test="urn:city or urn:county or urn:postalCode or urn:direction or urn:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:city/text()">
			<xsl:value-of select="urn:city"/>
			<xsl:if test="urn:county or urn:postalCode or urn:direction or urn:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:postalCode/text()">
			<xsl:value-of select="urn:postalCode"/>
			<xsl:choose>
				<xsl:when test="urn:county">
					<xsl:text> </xsl:text>
				</xsl:when>
				<xsl:otherwise>
					<xsl:text>,</xsl:text>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
		<xsl:if test="urn:county">
			<xsl:value-of select="urn:county"/>
			<xsl:if test="urn:direction or urn:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:direction/text()">
			<xsl:text/>
			<span class="rowTitle">GPS koordinaadid:</span>
			<xsl:text/>
			<xsl:value-of select="urn:direction/text()"/>
			<xsl:if test="urn:country">
				<xsl:text>,</xsl:text>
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
	<!-- tpl:START -->
	<xsl:template name="KuupäevKellata">
		<xsl:param name="kuupäev"/>
		<xsl:if test="substring($kuupäev, 7, 2) != ''">
			<xsl:value-of select="substring($kuupäev, 7, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 5, 2) != ''">
			<xsl:text>.</xsl:text>
			<xsl:value-of select="substring($kuupäev, 5, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 1, 4) != ''">
			<xsl:text>.</xsl:text>
			<xsl:value-of select="substring($kuupäev, 1, 4)"/>
		</xsl:if>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Kuupäev">
		<xsl:param name="kuupäev"/>
		<xsl:if test="substring($kuupäev, 7, 2) != ''">
			<xsl:value-of select="substring($kuupäev, 7, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 5, 2) != ''">
			<xsl:text>.</xsl:text>
			<xsl:value-of select="substring($kuupäev, 5, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 1, 4) != ''">
			<xsl:text>.</xsl:text>
			<xsl:value-of select="substring($kuupäev, 1, 4)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 9, 2) != ''">
			<xsl:text> </xsl:text>
			<xsl:value-of select="substring($kuupäev, 9, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 11, 2) != ''">
			<xsl:text>:</xsl:text>
			<xsl:value-of select="substring($kuupäev, 11, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 13, 2) != ''">
			<xsl:text>:</xsl:text>
			<xsl:value-of select="substring($kuupäev, 13, 2)"/>
		</xsl:if>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="arvutaKMI">
		<xsl:param name="mass"/>
		<xsl:param name="jagaja"/>
		<xsl:value-of select="format-number(($mass div $jagaja), '#.00')"/>
	</xsl:template>
	<!-- tpl:START -->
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
	<!-- tpl:START -->
	<xsl:template name="Keel">
		<xsl:choose>
			<xsl:when test="@code='EST'">
				<xsl:text>eesti</xsl:text>
			</xsl:when>
			<xsl:when test="@code='RUS'">
				<xsl:text>vene</xsl:text>
			</xsl:when>
			<xsl:when test="@code='FIN'">
				<xsl:text>soome</xsl:text>
			</xsl:when>
			<xsl:when test="@code='ENG'">
				<xsl:text>inglise</xsl:text>
			</xsl:when>
			<xsl:when test="@code='LAV'">
				<xsl:text>läti</xsl:text>
			</xsl:when>
			<xsl:when test="@code='SWE'">
				<xsl:text>rootsi</xsl:text>
			</xsl:when>
			<xsl:otherwise>
				<xsl:value-of select="@code"/>
			</xsl:otherwise>
		</xsl:choose>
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
