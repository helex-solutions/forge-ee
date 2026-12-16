<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" >

	<xsl:template name="style_analysis.css">
		<xsl:text disable-output-escaping="yes"><![CDATA[

/*Analüüsi tabeli stiil:ALGUS*/

#analysis_show_ref_link{
	text-decoration: underline;
}

.sub-container {
	position:relative;
}

.table-container {
	overflow: auto;
}

#analysis-table,
#analysis-table-print {
	margin: 0;
}

#analysis_table_print {
	display: none;
}

#analysis-table td span,
#analysis-table td section {
	display: inline-block;
	padding: 5px 10px;
}

#analysis-table td hr:last-child{
	display: none;
}

#analysis-table > thead td,
#analysis-table > thead th {
	text-align: center;
}

#analysis-table > tbody td {
	text-align: center;
	vertical-align: middle;
}

#analysis-table > tbody > tr > td {
	padding: 0;
}

#analysis-table td:nth-child(2) {
	/*min-width: 300px;*/
}

#analysis-table > tbody > tr > td {
	/*white-space: nowrap;*/
}

.analysis-cell-divider {
	border-top: 0;
	border-left: 0;
	border-right: 0;
	border-bottom: 1px solid #d5d9dc;
	height: 1px;
}

/*checkbox row*/
#analysis-table > thead > tr > th:nth-child(1),
#analysis-table > tbody > tr > td:nth-child(1) {
	width: 41px;
}

#analysis-table > thead > tr:nth-child(1),
#analysis-table > thead > tr > th:nth-child(1),
#analysis-table > tbody > tr > td:nth-child(1) {
	background-color: #f7f7f7;
}

#analysis-table > thead > tr > th:nth-child(2),
#analysis-table > thead > tr > th:nth-child(3),
#analysis-table > tbody > tr > td:nth-child(2),
#analysis-table > tbody > tr > td:nth-child(3) {
	text-align: left;
	padding: 0 10px;
}

#analysis-table th:nth-child(4),
#analysis-table td:nth-child(4) {
	display: none;
}

/*for IE*/
#analysis-table > thead > tr > th  {
	font-family: Arial, sans-serif;
	font-weight: bold;
}

/*Analüüsi tabeli stiil:LÕPP*/

.inline-table {
	margin: 0!important;
	width: 100%;
	height: 100%;
}

.inline-table td {
	//border: 1px solid grey!important;
}

.inline-table tr:first-child td {
	border-top: 0!important;
}

.inline-table tr td:first-child {
	border-left: 0!important;
}

.inline-table tr:last-child td {
	border-bottom: 0!important;
}

.inline-table tr td:last-child {
	border-right: 0!important;
}

.analyse-date {
	width: 102px;
}

.analyse-specimen {
	width: 153px;
}

.analyse-name {
	width: 256px;
}

.analyse-result-1 {
	width: 102px;
}

.analyse-result-2 {
	width: 204px;
}

.analyse-result-3 {
	white-space:pre-line;
	//width: 50%;
}

.analyse-unit {
	width: 102px;
	word-break: break-all;
}

.analyse-reference {
	//width: 30%;
}

.analyse-remark {
	font-style: italic;
	white-space:pre-line;
	//width: 50%;
}

.analyse-result-date {
	width: 102px;
}

.analyse-not-normal {
	font-weight: bold;
	color: red;
}

.analyse-bold {
	font-weight: bold;
}
		]]></xsl:text>

	</xsl:template>
</xsl:stylesheet>
