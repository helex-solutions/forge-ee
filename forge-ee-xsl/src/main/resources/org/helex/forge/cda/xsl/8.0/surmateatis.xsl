<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:urn="urn:hl7-org:v3" xmlns:ext="urn:hl7-EE-DL-Ext:v1" xmlns:exsl="http://exslt.org/common" extension-element-prefixes="exsl">
	<xsl:output method="html" version="4.0" encoding="UTF-8" omit-xml-declaration="yes" indent="yes" media-type="text/html"/>
	<xsl:variable name="documentVersion" select="substring(/urn:ClinicalDocument/urn:templateId/@extension,string-length(/urn:ClinicalDocument/urn:templateId/@extension),1)"/>
	<xsl:variable name="documentType">
		<xsl:call-template name="substringBeforeLast">
			<xsl:with-param name="pText" select="/urn:ClinicalDocument/urn:templateId/@extension"/>
			<xsl:with-param name="pDelim" select="'.'"/>
		</xsl:call-template>
	</xsl:variable>
	<xsl:variable name="documentName">
		<xsl:choose>
			<xsl:when test="$documentType='1.3.6.1.4.1.28284.6.1.1.301'">Surmateatis</xsl:when>
			<xsl:when test="$documentType='1.3.6.1.4.1.28284.6.1.1.302'">Perinataalsurma põhjuse teatis</xsl:when>
			<xsl:when test="$documentType='1.3.6.1.4.1.28284.6.1.1.303'">Surma põhjuse teatis</xsl:when>
		</xsl:choose>
	</xsl:variable>
	<xsl:template name="root" match="/urn:ClinicalDocument">
		<xsl:call-template name="Surmateatis"/>
	</xsl:template>
	<xsl:template name="Surmateatis">
		<xsl:if test="system-property('xsl:vendor') = 'Microsoft'">
			<xsl:text disable-output-escaping="yes"><![CDATA[
	          <!DOCTYPE html>
	        ]]></xsl:text>
		</xsl:if>
		<html>
			<head>
				<title>
					<xsl:value-of select="$documentName"/>
				</title>
				<meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
				<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
				<style type="text/css">

					/*Taavi 20.03.2015 : MANTIS 2971 - lisada rida .text-content {white-spaceace:pre-line;}					*/
					.text-content {
					white-space:pre-line;
					}

					*{
					box-sizing:border-box;
					margin: 0;
					padding: 0;
					}

					html {
					width: 100%;
					}

					body {
					background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADYAAAA2CAIAAAADJ/2KAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpDRTA2OUQzNTYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpDRTA2OUQzNDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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');
					color: #444e52;
					font-family: Helvetica, Arial, sans-serif;
					line-height: 1;
					}

					h1 {
					color: #0094bb;
					font-size: 48px;
					font-weight: bold;
					text-transform: uppercase;
					}

					h2 {
					font-size: 24px;
					font-weight: bold;
					padding:20px 0 10px 0 ;
					}

					.code {
					color: #cdcdcd;
					font-size: 34px;
					font-weight: bold;
					padding: 0;
					}

					.gray-color {
					color: #cdcdcd;
					}

					.red-color {
					color:#FF4B4B;
					}

					h3 {
					font-size: 16px;
					padding: 10px 0;
					}


					ul, li {
					list-style: none;
					}

					table {
					border-collapse: collapse;
					border-spacing: 0;
					margin: 0 0 10px 0;

					}

					th {
					text-align: left;
					}

					td {
					background-clip: padding-box;
					text-align: left;
					}

					p {
					padding: 10px 0;
					}

					hr {
					clear: both;
					}

					a, a:visited {
					color: #0094bb;
					cursor: pointer;
					-webkit-touch-callout: none;
					-webkit-user-select: none;
					-moz-user-select: none;
					-ms-user-select: none;
					user-select: none;
					}

					a:hover {
					color: #994343;
					}

					#show-all-hidden-link {
					clear: both;
					margin-bottom: 20px;
					text-decoration: underline;
					}

					.list-link {
					text-decoration: underline;
					}

					/*ALGUS : Vaaria*/

					.right {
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
					-moz-user-select: none;
					-ms-user-select: none;
					user-select: none;
					}
					/*lõpp : Vaaria*/

					#whole-Page-Wrapper{
					width:100%;
					}

					/*ALGUS : Menüü stiil*/

					#side-bar {
					background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAG4AAAAeCAIAAABCG7xtAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpERURCMDgyQzYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpERURCMDgyQjYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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');
					top: 0;
					bottom: 0;
					overflow: hidden;
					position: fixed;
					width: 110px;
					}

					#menu-list-container{
					bottom: 170px;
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
					/*background-repeat: no-repeat;*/
					/*background-position: center center;*/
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
					height: 170px;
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
					}

					input[type="checkbox"] + label{
					background-color: #fafafa;
					border: 1px solid #cacece;
					box-shadow: 0 1px 2px rgba(0,0,0,0.05), inset 0 0 10px 0 rgba(0,0,0,0.05);
					padding: 9px;
					border-radius: 3px;
					display: inline-block;
					position: relative;
					}

					input[type="checkbox"] + label:active,  input[type="checkbox"]:checked + label:active{
					box-shadow: 0 1px 2px rgba(0,0,0,0.05), inset 0 1px 3px rgba(0,0,0,0.1);
					}

					input[type="checkbox"]:checked + label{
					background-color: #e9ecee;
					border: 1px solid #adb8c0;
					box-shadow: 0 1px 2px rgba(0,0,0,0.05), inset 0 15px 10px 12px rgba(0,0,0,0.05), inset 15px 10px 12px rgba(255,255,255,0.1);
					color: #99a1a7;
					}

					input[type="checkbox"]:checked + label:after{
					content: '\2714';
					font-size: 14px;
					position: absolute;
					top: 0;
					left: 3px;
					color: #0094bb;
					}
					/*LÕPP : CHECKBOX STIIL*/

					/*ALGUS : andbmeplokk*/

					.data-block {
					padding: 10px 30px;
					/*position: relative;*/
					margin: 0 auto;
					overflow: hidden;
					width: 1024px;
					line-height: 1;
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
					font-size: 14px;
					line-height: 17px;
					}

					.sub-header{
					font-size: 18px;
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

					.white-table tr th {
					border: 1px solid #d5d9dc;
					height: 43px;
					padding: 10px 10px;
					}

					.white-table tr td {
					border: 1px solid #d5d9dc;
					height: 43px;
					padding: 0 10px;
					font-size: 18px;
					}

					.white-table tr:not(.tr-open):not(.sub-header) td {
					padding: 10px 10px;
					}

					.white-table tr.sub-header td{
					border: none;
					background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADYAAAA2CAIAAAADJ/2KAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpDRTA2OUQzNTYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpDRTA2OUQzNDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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');
					padding: 0;
					}

					.white-table tr th{
					font-size: 16px;
					}

					.white-table .highlight {
					background-color: #ffff99;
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

					.show-block {
					display: block;
					}

					.top-bottom-margin{
					margin: 20px 0;
					}

					.top-margin {
					margin-top: 20px;
					}

					.bottom-margin {
					margin-bottom: 10px;
					}

					.no-bottom-margin {
					margin-bottom: 0;
					}

					.no-top-padding {
					padding-top: 0;
					}

					.no-bottom-padding {
					padding-bottom: 0;
					}

					.table-list-padding table tr td {
					padding: 5px 20px 5px 0;
					}

					.show-cell-only-in-print {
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
					border: none;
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
					/*Üldine epikriisi stiil:LÕPP*/

					/*Surma tabeli stiil:ALGUS*/
					#table-death {
					background-color: #0094bb;
					border-radius: 20px;
					color: #ffffff;
					margin: 5px 0;
					width: 100%;
					}
					#table-death td {
					border: 4px solid #f2f2f2;
					font-size: 16px;
					height: 44px;
					padding-left: 15px;
					padding-right: 30px;
					vertical-align: middle;
					}
					/*Surma tabeli stiil:LÕPP*/

					/*Diagnoosi tabelis viimane lahter:ALGUS*/

					.diagnosis-table-last-cell{
					width: 106px;
					}

					/*Diagnoosi tabelis viimane lahter:LÕPP*/

					/*Objektiivse leiu tabeli stiil:ALGUS	*/

					.leid-list-link{
					text-decoration: underline;
					}
					.red-left-border{
					box-shadow:inset 8px 0 0 -3px #bc1b21;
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
					/*Objektiivse leiu tabeli stiil:LÕPP*/

				</style>
				<style type="text/css" media="print">

					/*Üldine prindi stiil:ALGUS*/

					@page{
					size: auto;
					}

					*{
					background-color: transparent;
					}

					body {
					background-image: none;
					/*-webkit-print-color-adjust: exact;*/
					/*color-adjust: exact;*/
					}

					table {
					page-break-before:avoid;
					page-break-inside:auto;
					}

					td {
					page-break-inside: avoid;
					}

					hr {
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
					-ms-overflow-style: none;
					}

					.data-block{
					width: 100%;
					padding: 10px 0;
					}

					.text-content {
					white-space: normal;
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

					/*Üldine prindi stiil:LÕPP*/

					/*Objektiivse leiu tabeli prindi stiil:ALGUS	*/
					.finding-openable{
					height: auto;
					position: static;
					overflow: hidden;
					}
					/*Objektiivse leiu tabeli prindi stiil:LÕPP*/

				</style>
			</head>
			<body>
				<div id="whole-Page-Wrapper">
					<xsl:call-template name="Print"/>
					<!-- content -->
					<div id="main-container">
						<xsl:call-template name="PrintPäis"/>
						<xsl:call-template name="Päis"/>
						<xsl:call-template name="Surm"/>
						<xsl:call-template name="SurmaPohjuseAndmed"/>
						<xsl:call-template name="Koostaja"/>
						<xsl:call-template name="Kinnitatud"/>
					</div>
				</div>
			</body>
		</html>
	</xsl:template>
	<xsl:template name="Päis">
		<xsl:variable name="patientRole" select="urn:recordTarget/urn:patientRole"/>
		<xsl:variable name="patient" select="urn:recordTarget/urn:patientRole/urn:patient"/>
		<!-- Patsient -->
		<div class="data-block">
			<table id="top-small-table" class="right small-table" style="width: 35%">
				<xsl:for-each select="$patient/urn:administrativeGenderCode">
					<tr>
						<td>
							<b>Sugu: </b>
							<span>
								<xsl:value-of select="@displayName"/>
							</span>
						</td>
					</tr>
				</xsl:for-each>
				<xsl:for-each select="$patient/urn:birthTime">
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
				<!--eSurm: lisatud isikut tõendav dokument-->
				<xsl:for-each select="//urn:ClinicalDocument/urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ID']/urn:entry/urn:observation/urn:reference/urn:externalDocument/urn:id/@extension">
					<tr>
						<td>
							<b>Isikut tõendava dokumendi number: </b>
							<span>
								<xsl:value-of select="."/>
							</span>
						</td>
					</tr>
				</xsl:for-each>
				<!--eSurm: lisatud isikut tõendava dokumendi liik-->
				<xsl:for-each select="//urn:ClinicalDocument/urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ID']/urn:entry/urn:observation/urn:reference/urn:externalDocument/urn:code/@displayName">
					<tr>
						<td>
							<b>Isikut tõendava dokumendi liik: </b>
							<span>
								<xsl:value-of select="."/>
							</span>
						</td>
					</tr>
				</xsl:for-each>
				<xsl:for-each select="$patient/../urn:addr">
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
				<xsl:for-each select="$patient/urn:guardian[urn:code/@code='MOTHER']/urn:guardianPerson/urn:name">
					<tr class="bigger-text">
						<td>
							<b>Ema: </b>
							<span>
								<xsl:call-template name="Nimi">
									<xsl:with-param name="nimi" select="."/>
								</xsl:call-template>
								(<xsl:value-of select="../../urn:id/@extension"/>)
							</span>
						</td>
					</tr>
				</xsl:for-each>
			</table>
			<h1>
				<xsl:call-template name="Nimi">
					<xsl:with-param name="nimi" select="$patient/urn:name"/>
				</xsl:call-template>
			</h1>
			<h2 class="code">
				<xsl:value-of select="$patientRole/urn:id/@extension"/>
				<xsl:if test="not($patientRole/urn:id/@root = '1.3.6.1.4.1.28284.6.2.2.1' or $patientRole/urn:id/@root = '1.3.6.1.4.1.28284.6.2.2.75')">
					<br/>
					<span style="font-size: 16px;">
						OID:
						<xsl:value-of select="$patientRole/urn:id/@root"/>
					</span>
				</xsl:if>
			</h2>
		</div>
	</xsl:template>
	<xsl:template name="Surm">
		<div class="data-block">
			<!--eSurma muudatus DEATH sektsioonis-->
			<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DEATH' or urn:code/@code='P_DEATH']">
				<table id="table-death">
					<tr>
						<td>
							<b>SURM</b>
						</td>
						<!--uus versioon-->
						<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='398299004' or urn:code/@code='399753006']/urn:effectiveTime">
							<td>
								<b>Surma aeg: </b>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="@value"/>
								</xsl:call-template>
							</td>
						</xsl:for-each>
						<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='15355001']/urn:effectiveTime">
							<td>
								<b>Surnu leidmise aeg: </b>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="@value"/>
								</xsl:call-template>
							</td>
						</xsl:for-each>
						<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='313384009']/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.306.1']">
							<td>
								<b>Suremispaik: </b>
								<xsl:value-of select="@displayName"/>
							</td>
						</xsl:for-each>
						<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='10588007']/urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.310.1']">
							<td>
								<b>Perinataalsurma saabumise aeg: </b>
								<xsl:value-of select="@displayName"/>
							</td>
						</xsl:for-each>
					</tr>
				</table>
				<table style="font-size:18px;">
					<tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='313384009']/urn:value[@xsi:type='AD']">
							<td colspan="2">
								<br/>
								<b>Surmakoht: </b>
								<span>
									<xsl:call-template name="deathaddr">
										<xsl:with-param name="addr" select="."/>
									</xsl:call-template>
								</span>
							</td>
						</xsl:for-each>
					</tr>
					<tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='313384009']/urn:participant/urn:participantRole/urn:playingEntity/urn:name">
							<td>
								<br/>
								<b>Asutus: </b>
								<span>
									<xsl:value-of select="."/>
									<xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
										<xsl:text> (</xsl:text>
										<xsl:value-of select="@extension"/>
										<xsl:text>)</xsl:text>
									</xsl:for-each>
									&#160;&#160;&#160;&#160;&#160;
								</span>
							</td>
							<xsl:for-each select="../../urn:addr/urn:additionalLocator">
							<td>
								<br/>
								<b>Allüksus </b>
								<span>
										<xsl:value-of select="."/>
								</span>
							</td>
							</xsl:for-each>
						</xsl:for-each>
					</tr>
					<tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='313384009']/urn:text">
							<td colspan="2">
								<br/>
								<b>Suremispaiga täpsustus: </b>
								<xsl:value-of select="."/>
							</td>
						</xsl:for-each>
					</tr>
					<!--SP teatis ja perinataal SP teatis: Imiku surma täpsustavad andmed-->
					<xsl:if test="$documentType='1.3.6.1.4.1.28284.6.1.1.302' or $documentType='1.3.6.1.4.1.28284.6.1.1.303'">
						<xsl:if test="urn:entry/urn:observation[urn:code/@code='27113001' or urn:code/@code='57891003' or urn:code/@code='366323009' or urn:code/@code='246435002'  or urn:code/@code='198901003']">
							<br/>
							<hr/>
							<xsl:variable name="Mass" select="count(urn:entry/urn:observation[urn:code/@code='27113001']/urn:value)"/>
							<xsl:variable name="LasteArv" select="count(urn:entry/urn:observation[urn:code/@code='246435002']/urn:value)"/>
							<xsl:variable name="Kestus" select="count(urn:entry/urn:observation[urn:code/@code='366323009']/urn:value)"/>
							<xsl:variable name="Ajalisus" select="count(urn:entry/urn:observation[urn:code/@code='57891003']/urn:value)"/>
							<xsl:variable name="Matsereerunud" select="count(urn:entry/urn:observation[urn:code/@code='198901003'])"/>
							<xsl:variable name="totalCells" select="$Mass + $LasteArv + $Kestus + $Ajalisus + $Matsereerunud"/>
							<table class="white-table no-bottom-margin">
								<tr class="sub-header blue-text">
									<td>Imiku surma täpsustavad andmed</td>
								</tr>
							</table>
							<table class="white-table no-bottom-margin" style="width: {$Mass*30+$LasteArv*15+$Kestus*20 + $Ajalisus*15 + $Matsereerunud*20}%">
								<tr>
									<xsl:if test="$Mass != 0">
										<th>Mass surma põhjuse tuvastamisel</th>
									</xsl:if>
									<xsl:if test="$Matsereerunud!= 0">
										<th>Sündis matsereerunult</th>
									</xsl:if>
									<xsl:if test="$Ajalisus != 0">
										<th>Vastsündinu ajalisus</th>
									</xsl:if>
									<xsl:if test="$LasteArv != 0">
										<th>Sündinud laste arv</th>
									</xsl:if>
									<xsl:if test="$Kestus != 0">
										<th>Raseduskestus sünnihetkel</th>
									</xsl:if>
								</tr>
								<tr>
									<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='27113001']/urn:value">
										<td style="width='30%'">
											<xsl:value-of select="./@value"/>
											<xsl:text> </xsl:text>
											<xsl:value-of select="./@unit"/>
										</td>
									</xsl:for-each>
									<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='198901003']">
										<td style="width='15%'">
											<xsl:choose>
												<xsl:when test="@negationInd='true'">
													<xsl:text>ei</xsl:text>
												</xsl:when>
												<xsl:when test="@negationInd='false'">
													<xsl:text>jah</xsl:text>
												</xsl:when>
											</xsl:choose>
										</td>
									</xsl:for-each>
									<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='57891003']/urn:value">
										<td style="width='20%'">
											<xsl:value-of select="./@displayName"/>
										</td>
									</xsl:for-each>
									<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='246435002']/urn:value">
										<td style="width='15%'">
											<xsl:value-of select="./@value"/>
										</td>
									</xsl:for-each>
									<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='366323009']/urn:value">
										<td style="width='20%'">
											<xsl:variable name="kestus">
												<xsl:choose>
													<xsl:when test="./@unit='wk' and ./@value = '1'">
														<xsl:text>nädal</xsl:text>
													</xsl:when>
													<xsl:when test="./@unit='wk' and ./@value &gt; '1'">
														<xsl:text>nädalat</xsl:text>
													</xsl:when>
												</xsl:choose>
											</xsl:variable>
											<xsl:value-of select="./@value"/>
											<xsl:text> </xsl:text>
											<xsl:value-of select="$kestus"/>
										</td>
									</xsl:for-each>
								</tr>
							</table>
						</xsl:if>
					</xsl:if>
				</table>
			</xsl:for-each>
		</div>
	</xsl:template>
	<xsl:template name="SurmaPohjuseAndmed">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section/urn:component/urn:section[urn:code/@code='DEATH_CAUSE' or urn:code/@code='P_DEATH_CAUSE']">
			<div class="data-block">
				<hr/>
				<h2>Surma põhjuse andmed</h2>
				<xsl:if test="urn:entry/urn:observation[urn:code/@code='184305005']">
					<table class="white-table no-bottom-margin">
						<tr>
							<th>Surma põhjuse määraja</th>
							<th>Surma põhjuse määramise alus</th>
							<th>Surma tingis</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:code/@code='184305005']">
							<tr>
								<td>
									<xsl:value-of select="urn:author/urn:functionCode/@displayName"/>
								</td>
								<td>
									<xsl:value-of select="urn:methodCode/@displayName"/>
								</td>
								<td>
									<xsl:value-of select="urn:value/@displayName"/>
								</td>
							</tr>
							<xsl:if test="urn:text/text()">
								<tr class="tr-open">
									<td colspan="3">
										<p style="font-size: 18px">
											<b>Surma tinginud asjaolu täpsustus:</b>
										</p>
										<p>
											<span>
												<xsl:value-of select="urn:text/text()"/>
											</span>
										</p>
									</td>
								</tr>
							</xsl:if>
						</xsl:for-each>
					</table>
					<br/>
				</xsl:if>
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='DEATH_DIR_CAUSE']">
					<table class="white-table no-bottom-margin">
						<tr class="sub-header blue-text">
							<td colspan="3">Vahetu surmapõhjus</td>
						</tr>
						<tr>
							<th>Sõnaline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
							<th>Haiguse eeldatav kestus</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='DEATH_DIR_CAUSE']">
							<tr>
								<td>
									<xsl:value-of select="urn:value/urn:originalText"/>
								</td>
								<td>
									<xsl:call-template name="getCodeAndDisplayName">
										<xsl:with-param name="value" select="urn:value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:call-template name="getLowAndHighTime">
										<xsl:with-param name="low" select="urn:effectiveTime/urn:low"/>
										<xsl:with-param name="high" select="urn:effectiveTime/urn:high"/>
									</xsl:call-template>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:if>
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='PRN_DEATH_MAIN_CAUSE']">
					<table class="white-table no-bottom-margin">
						<tr class="sub-header blue-text">
							<td colspan="3">Peamine lapse (loote) haigus või seisund, mis põhjustas surma</td>
						</tr>
						<tr>
							<th>Sõnaline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
							<th>Haiguse eeldatav kestus</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='PRN_DEATH_MAIN_CAUSE']">
							<tr>
								<td>
									<xsl:value-of select="urn:value/urn:originalText"/>
								</td>
								<td>
									<xsl:call-template name="getCodeAndDisplayName">
										<xsl:with-param name="value" select="urn:value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:call-template name="getLowAndHighTime">
										<xsl:with-param name="low" select="urn:effectiveTime/urn:low"/>
										<xsl:with-param name="high" select="urn:effectiveTime/urn:high"/>
									</xsl:call-template>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:if>
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='DEATH_PREV_CAUSE']">
					<table class="white-table no-bottom-margin">
						<tr class="sub-header blue-text">
							<td colspan="3">Varasem surmapõhjus</td>
						</tr>
						<tr>
							<th>Sõnaline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
							<th>Haiguse eeldatav kestus</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='DEATH_PREV_CAUSE']">
							<tr>
								<td>
									<xsl:value-of select="urn:value/urn:originalText"/>
								</td>
								<td>
									<xsl:call-template name="getCodeAndDisplayName">
										<xsl:with-param name="value" select="urn:value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:call-template name="getLowAndHighTime">
										<xsl:with-param name="low" select="urn:effectiveTime/urn:low"/>
										<xsl:with-param name="high" select="urn:effectiveTime/urn:high"/>
									</xsl:call-template>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:if>
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='DEATH_UNDERL_CAUSE']">
					<table class="white-table no-bottom-margin">
						<tr class="sub-header blue-text">
							<td colspan="3">Surma algpõhjus</td>
						</tr>
						<tr>
							<th>Sõnaline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
							<th>Haiguse eeldatav kestus</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='DEATH_UNDERL_CAUSE']">
							<tr>
								<td>
									<xsl:value-of select="urn:value/urn:originalText"/>
								</td>
								<td>
									<xsl:call-template name="getCodeAndDisplayName">
										<xsl:with-param name="value" select="urn:value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:call-template name="getLowAndHighTime">
										<xsl:with-param name="low" select="urn:effectiveTime/urn:low"/>
										<xsl:with-param name="high" select="urn:effectiveTime/urn:high"/>
									</xsl:call-template>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:if>
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='OUTER']">
					<table class="white-table no-bottom-margin">
						<tr class="sub-header blue-text">
							<td colspan="3">Välispõhjus</td>
						</tr>
						<tr>
							<th>Sõnaline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
							<th>Haiguse eeldatav kestus</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='OUTER']">
							<tr>
								<td>
									<xsl:value-of select="urn:value/urn:originalText"/>
								</td>
								<td>
									<xsl:call-template name="getCodeAndDisplayName">
										<xsl:with-param name="value" select="urn:value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:call-template name="getLowAndHighTime">
										<xsl:with-param name="low" select="urn:effectiveTime/urn:low"/>
										<xsl:with-param name="high" select="urn:effectiveTime/urn:high"/>
									</xsl:call-template>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:if>
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='PRN_DEATH_OTHER_CAUSE']">
					<table class="white-table no-bottom-margin">
						<tr class="sub-header blue-text">
							<td colspan="3">Teised lapse (loote) haigused või seisundid, mis põhjustasid surma</td>
						</tr>
						<tr>
							<th>Sõnaline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
							<th>Haiguse eeldatav kestus</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='PRN_DEATH_OTHER_CAUSE']">
							<tr>
								<td>
									<xsl:value-of select="urn:value/urn:originalText"/>
								</td>
								<td>
									<xsl:call-template name="getCodeAndDisplayName">
										<xsl:with-param name="value" select="urn:value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:call-template name="getLowAndHighTime">
										<xsl:with-param name="low" select="urn:effectiveTime/urn:low"/>
										<xsl:with-param name="high" select="urn:effectiveTime/urn:high"/>
									</xsl:call-template>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:if>
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='PRN_DEATH_MAIN_CAUSE_MOTHER']">
					<table class="white-table no-bottom-margin">
						<tr class="sub-header blue-text">
							<td colspan="3">Peamine emapoolne haigus või seisund, mis põhjustas lapse (loote) surma</td>
						</tr>
						<tr>
							<th>Sõnaline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
							<th>Haiguse eeldatav kestus</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='PRN_DEATH_MAIN_CAUSE_MOTHER']">
							<tr>
								<td>
									<xsl:value-of select="urn:value/urn:originalText"/>
								</td>
								<td>
									<xsl:call-template name="getCodeAndDisplayName">
										<xsl:with-param name="value" select="urn:value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:call-template name="getLowAndHighTime">
										<xsl:with-param name="low" select="urn:effectiveTime/urn:low"/>
										<xsl:with-param name="high" select="urn:effectiveTime/urn:high"/>
									</xsl:call-template>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:if>
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='PRN_DEATH_OTHER_CAUSE_MOTHER']">
					<table class="white-table no-bottom-margin">
						<tr class="sub-header blue-text">
							<td colspan="3">Teised emapoolsed haigused või seisundid, mis põhjustasid lapse (loote) surma</td>
						</tr>
						<tr>
							<th>Sõnaline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
							<th>Haiguse eeldatav kestus</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='PRN_DEATH_OTHER_CAUSE_MOTHER']">
							<tr>
								<td>
									<xsl:value-of select="urn:value/urn:originalText"/>
								</td>
								<td>
									<xsl:call-template name="getCodeAndDisplayName">
										<xsl:with-param name="value" select="urn:value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:call-template name="getLowAndHighTime">
										<xsl:with-param name="low" select="urn:effectiveTime/urn:low"/>
										<xsl:with-param name="high" select="urn:effectiveTime/urn:high"/>
									</xsl:call-template>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:if>
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='PRN_DEATH_ACCOMP_COND']">
					<table class="white-table no-bottom-margin">
						<tr class="sub-header blue-text">
							<td colspan="3">Muud kaasnevad seisundid</td>
						</tr>
						<tr>
							<th>Sõnaline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
							<th>Haiguse eeldatav kestus</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='PRN_DEATH_ACCOMP_COND']">
							<tr>
								<td>
									<xsl:value-of select="urn:value/urn:originalText"/>
								</td>
								<td>
									<xsl:call-template name="getCodeAndDisplayName">
										<xsl:with-param name="value" select="urn:value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:call-template name="getLowAndHighTime">
										<xsl:with-param name="low" select="urn:effectiveTime/urn:low"/>
										<xsl:with-param name="high" select="urn:effectiveTime/urn:high"/>
									</xsl:call-template>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:if>
				<xsl:if test="urn:entry/urn:act[urn:code/@code='419620001']">
					<br/>
					<table>
						<tr class="sub-header blue-text">
							<td colspan="3">Välispõhjusest tingitud surma täpsustavad asjaolud</td>
						</tr>
						<xsl:for-each select="urn:entry/urn:act[urn:code/@code='419620001']">
							<tr>
								<td style="font-size: 18px">
									<br/>
									<b>Aeg: </b>
									<span>
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
										</xsl:call-template>
									</span>
									<xsl:if test="urn:participant/urn:participantRole/urn:playingEntity/urn:desc/text()">
										<xsl:text>&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;&#160;</xsl:text>
										<b>Koht: </b>
										<span>
											<xsl:value-of select="urn:participant/urn:participantRole/urn:playingEntity/urn:desc/text()"/>
										</span>
									</xsl:if>
								</td>
							</tr>
							<xsl:if test="urn:text/text()">
								<tr>
									<td style="font-size: 18px">
										<br/>
										<b>Asjaolud: </b>
										<span>
											<xsl:value-of select="urn:text/text()"/>
										</span>
									</td>
								</tr>
							</xsl:if>
						</xsl:for-each>
					</table>
				</xsl:if>
				<xsl:if test="urn:entry/urn:organizer/urn:component/urn:observation[urn:interpretationCode/@code='DEATH_OTHER_COND']">
					<table class="white-table no-bottom-margin">
						<tr class="sub-header blue-text">
							<td colspan="3">Muud surma soodustanud olulised seisundid</td>
						</tr>
						<tr>
							<th>Sõnaline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
							<th>Haiguse eeldatav kestus</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:organizer/urn:component/urn:observation[urn:interpretationCode/@code='DEATH_OTHER_COND']">
							<xsl:sort select="../urn:sequenceNumber/@value" data-type="number"/>
							<tr>
								<td>
									<xsl:value-of select="urn:value/urn:originalText"/>
								</td>
								<td>
									<xsl:call-template name="getCodeAndDisplayName">
										<xsl:with-param name="value" select="urn:value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:call-template name="getLowAndHighTime">
										<xsl:with-param name="low" select="urn:effectiveTime/urn:low"/>
										<xsl:with-param name="high" select="urn:effectiveTime/urn:high"/>
									</xsl:call-template>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:if>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="Kuupäev">
		<xsl:param name="kuupäev"/>
		<xsl:if test="substring($kuupäev, 7, 2) != ''">
			<xsl:value-of select="substring($kuupäev, 7, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 5, 2) != ''">
			<xsl:if test="string-length($kuupäev) &gt; 6">
				<xsl:text>.</xsl:text>
			</xsl:if>
			<xsl:value-of select="substring($kuupäev, 5, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 1, 4) != ''">
			<xsl:if test="string-length($kuupäev) &gt; 4">
				<xsl:text>.</xsl:text>
			</xsl:if>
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
	<!-- sama mis raviarst template-->
	<xsl:template name="Koostaja">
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
	<!-- sama mis raviarst template-->
	<xsl:template name="Kinnitatud">
		<div class="data-block print-together">
			<hr/>
			<br/>
			<b>Dokument kinnitatud: </b>
			<xsl:call-template name="Kuupäev">
				<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
			</xsl:call-template>
		</div>
	</xsl:template>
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
	<xsl:template name="Print">
		<div id="side-bar" class="hide-in-print">
			<div id="side-bar-footer" class="hide_in_print">
				<img class="menu-image pointer-image" onclick="window.print();" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo4RjZBMkNEMURDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo4RjZBMkNEMERDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6NDYzQkM0QjUzRTIwNjgxMTgwODNBNjg4RTQ3RDA1ODAiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3JpcHRpb24+IDwvcmRmOlJERj4gPC94OnhtcG1ldGE+IDw/eHBhY2tldCBlbmQ9InIiPz7tajjzAAAJ40lEQVR42sSZf2wT1x3Av8/3w3dnx3ZwDCRhjRNIYEAJKwiYylTaP1qQoC1QUCkbY6DRdmvL6ChsbegqlWrqxCCDVa1QoRrSqioqG9Ooyti0jm0aRWKjTE1bGiBdO0ICIcSOY5/tu3v7vndnJxDbcZzQPeWbO9+9e9/Pfe/7vu973yOweRf8Pxtt/uGIrxFHp5LgH6nDzd24swD3p+FB/E08uPWjRIDSftxexO05RDwJFN7D/Yu4X7JWsUTQAMp3UNaBS5gNLhdwIUyI04eZkYFTP0JWAbUWgmVtRAGwzA/w2CGUN7BX78gJinYPDutFuB8TQXiSEqEMRLxngYlgb0kG3gFn1qQoDJSimAaKaW8NAwg1+6hp7sPzP6V7tsTGGJowmJVEFPdRQawEUcJnJIO9lWzoIcBZr70JHKGNtCMpviWmcZkaxpN09w8OjwE0t66CUK+AIG0AGUElBfiWw6J1XYINmnWNzKXEhs2yUxua30DG2gieQvC0bm/N9H68qc1odb0QtKuwdUmASNIfQVY2gIpzSy0D0HCraAiO8JLbcQ9xwMoZyYBnhJ3P9GXXsevZOJozLhtfVjahvj+Rp/eUlwDNlQRdknyCyspCPqDmxYEdWOYaWQuTEc6izE0I9jhsPDYuH98DqO9Oppc83RwcATQHVkTZfcySlVm2hT2jhy0K3taFem9n+hFcLSLkcZcAQZZ+YUjyXFAcV5AGwWJ7cLwbHprgBpk9ccgfcVlv9F5ImBR+eyUFR64k88MTaSBs4pUYW+ZKBF7FH+sLW5pdLEgrTdG9icPmAGZtAtVhmkcAxTKgP5GApK7nFHZOxT4zvCJsC6uwAm+0oOWZHqaP61YhLUjfJs/88qEClmbAgk9WlP0pGZ+KW80JzJqJYUs3THjl7H/gxOUoSHlmhoGR4r5J5bD+q9Xwj47rsLW+kits6UoOD84iDYZJtPZ+snXvcbrrqehN0PbsVhW1KSHI4ziwmBs405+5RELzgV4VBJ3md5CkYnAXaW67Dt2JJGxtrOXqWjqHA3dz6LRplqsKbcIz2250D+4WYsAUxSfsUCY7KxwpEBAJSNlFRcgjLuyDgltaUQkHO5Kw5/R5eKzaDY9UKsW5CvIwLnSTwCBL21b2e7XHIwT9Qh4e2MhYlg6f9FDsU6FIsL3OA301YTATcTDQvTbfpkDEsOCdq6n84IwDeVJGWvV76aN49GXb0s5dCRJOvsxKl9ctgEeMCQjhKjLideoG/Ls7Cg2yBXM0CnPKVeiKp/B6AosDLvAKpLC1GQ9yCZL82ICl7ZO1PWkrDB4HuEBbheFu6SQFLyNFJZenoyb86+8XcF6Z/DdOL5jiU+HgPdNhQVCFTWjofZ/rkM43mAPe06+HyfZX6+jLj1/k0LWh8hXtbF4MziVyBXU8vMhPQEU/TZlWcUk+rnQmWzQGjWkKBsJTHsfne13wK7T2NYPmtzbjQnDkXI5Hf+5iB92yfG/WLQo006KY16QzuRukrRGsfoPHGbSvp9OQxjS1YHOszTm5e+Ak1Ck02Oll7uVZRQdeGpKhsUyE+jL7vITH1tb44G7DxZ9AsQ0XR/C7KCiCbaBJXgWa6iVo7bfg9zgpe262RIYJ+ycssyELHUlbFUCcJD5H2zTJDd+qujENYBNpbrky6ndEvyzCPUEmADM9LnimLZ7jSdnLe9QwQk70QEub1D2QwA9t870EvozW6BUKRBKHMxM9EhaVCsVltmxn/JhSekuA2ZNLGWbBeYGcYnZx0WTRiHP/yJ+/Wgh7qPULONnRA7LgGjNYFoUaQ37YOKsGxILBn3OajqUBw7NkxC0nZue8SYLQAB/qBP4pBYtaCYtumBFByoZ3EVIw+qiimLahUX9Ik2NXY6bCYQq4iezGiWdgBNEECKtCNmcu9RYu6SZ81G9iFmoUfqdwjIScccc9KFR5lCsfxWIVRSwV/P/yoACrqz2jNvKxrjg0tZvAH2MRuhmnY2kKdX7tE+jsm16sMiOpox4N3m3vgnM9sWF88aZrEXCiR4HVU6vBSiUHmWLYzAvqy70fO9AWLKoZf3z/x5dX5HMP4riVYQ0oZnKsMw4no9YIfZxAZW8cHqy3+ORmv3XH0nnv3ambfOMrFcdtaLxgzYyaoy+83xb7tN/w5nrXjaQMEJB6fa0fFiYJNDrrjFrmG3bpz9U02eLmnRcqg5+o+NglDTRRhM54nnIHGrYhoMXWzgwftaMZZl/k+TcuLa4JtdoFlaFW+017NyRxdk/3ueF+XM5rvHJ2sJJexPE6ljCNVyVYhuPNCbhxebfg8Pmu3FZGWRIOfYi//utY2q72bGoMv3bgk445/TmKksejBCJ/aYWF1eV8jJkVPpg6zjuK+q795tMeifO4z57imSsR+HMcn1rAN6Q7vkMb350Vfm0gn2YUCD0j5H97Tf3E514/1zVlSHpaFoBTOOCptl7ug+sw+W0oLx3acqbOme4+2H0+Yt8FK1cEAjl82YQ1Uyd+hnyHBxY7Do0usuNg7Nn5DXsDkiv3+49WhoGyGqUKZNV26nRp3gGZRFRk74A4Hh+3LJCzL+P50fz6vbgbu9HSzEWMFNQGPAd2LpjyzSf+9um8Qi8DbKq6RRc8OjkAy9JkRKkps7JPoLi6CUCGCXGMa+edDWcnB7wHb6p7OGVYVi/ecSBOX9y47a8dvW+2XOyuygfdlzZ5OaDSLcAkhZTgHhSu6ym4njTy1/Wxz/La0OXvf62OlQ76c5R6naomqzXgq1H39oe33/X2+8+2RpK+nOC9VwF6rpYcPbL5hG8cQEVlTuAZASV6YuX8nwVV+aU8FSbH2iarF+uAHZuP3j936r2/O72qLZr0DgEPhGy5JV+OcOXzuWNHl805jBy7hqma2hMS0ikgTa8nw35ty3sr5h2ZHfRE4Bbl0LmAmT6ml+nHI8nhS708kjBrJ1k0iVR7le+dWDnv1w+Eg523HBzHXzU51MH0Mb38y1hx9WlqT2/2WSGZYBOzzyeLW44svaN5/6JprUFZSI05PI7HxmXjtyyZvZvpY3O9hG8uzsRkX69Ybc+tAt2x9q5rempL08m22YfOdVXHDVMcVWEdYTVRMNZNnXBp59frPwgq8h48emKUH4rsAjsIUrYQSF9Yp+GJR7riydX7zn5e23LhysS23rh3RPBsomHys3ry+M6nGmvax2tyCx59EyU+Rp/kBmoOHN75ukWfX4vLIyxGua/1WmzmO59dDZzqivouRBPapZiuxA1LiJuWqAkuQxNdJvqoXudT4gsm+KNLaip6b68oY8nPH1DeHbzS3YrviE55SrzhGyJ97mEWaO9AYS8Rt6Gw32yd1xzrJVAuo3yB0opyhrz0VkfmWyJ9cUMJWeKXFc7GsP1PgAEAR7e1JkBGtusAAAAASUVORK5CYII=" alt="prindi"/>
				<span class="menu-text">Print</span>
				<img class="menu-image" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADEAAAAwCAYAAAC4wJK5AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5NDE0ODVDNTYzMDUxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5NDE0ODVDNDYzMDUxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" alt="logo"/>
				<span class="menu-text">E-TERVIS</span>
			</div>
		</div>
		<div id="print-select">
			<a href="javascript:window.print();" class="print-close-btn">X</a>
		</div>
	</xsl:template>
	<xsl:template name="PrintPäis">
		<div id="print-version-all" class="data-block show-version">
			<p>
				<b>
					<xsl:value-of select="$documentName"/> nr <xsl:value-of select="urn:id/@extension"/>
				</b> versioon <xsl:value-of select="urn:versionNumber/@value"/>
			</p>
			<hr/>
		</div>
	</xsl:template>
	<xsl:template name="substringBeforeLast">
		<xsl:param name="pText"/>
		<xsl:param name="pDelim" select="'_'"/>
		<xsl:if test="contains($pText, $pDelim)">
			<xsl:value-of select="substring-before($pText, $pDelim)"/>
			<xsl:if test="contains(substring-after($pText, $pDelim), $pDelim)">
				<xsl:value-of select="$pDelim"/>
			</xsl:if>
			<xsl:call-template name="substringBeforeLast">
				<xsl:with-param name="pText" select="substring-after($pText, $pDelim)"/>
				<xsl:with-param name="pDelim" select="$pDelim"/>
			</xsl:call-template>
		</xsl:if>
	</xsl:template>
	<xsl:template name="getCodeAndDisplayName">
		<xsl:param name="value"/>
		<xsl:if test="$value/@code">
			<b>
				<xsl:value-of select="$value/@code"/>
			</b>
			<xsl:text> - </xsl:text>
			<xsl:value-of select="$value/@displayName"/>
		</xsl:if>
	</xsl:template>
	<xsl:template name="getLowAndHighTime">
		<xsl:param name="low"/>
		<xsl:param name="high"/>
		<xsl:call-template name="Kuupäev">
			<xsl:with-param name="kuupäev" select="$low/@value"/>
		</xsl:call-template>
		<xsl:if test="$low or $high">
			<xsl:text> - </xsl:text>
		</xsl:if>
		<xsl:call-template name="Kuupäev">
			<xsl:with-param name="kuupäev" select="$high/@value"/>
		</xsl:call-template>
	</xsl:template>
	<!--surmakoha aadress-->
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
