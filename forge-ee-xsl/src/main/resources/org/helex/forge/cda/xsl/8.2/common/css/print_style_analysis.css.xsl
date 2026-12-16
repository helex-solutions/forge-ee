<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" >

	<xsl:template name="print_style_analysis.css">
		<xsl:text disable-output-escaping="yes"><![CDATA[

/*Analüüsi tabeli prindi stiil:ALGUS*/

.table-container {
	overflow: hidden !important;
}

#floating-scrollbar {
	display: none;
}

#analysis-table {
	/*display: none;*/
}

#analysis_table_print {
	display: none;
	/*display: table;*/
}

/*FF specific - no border collapse*/
@-moz-document url-prefix()  {
	.white-table {
		border-collapse: separate;
		border: solid 2px;
	}
	.white-table th, .white-table td {
		border: solid 2px;
	}
	#analysis_table_print tr td {
		padding: 0 2px;
	}
}

/*IE specific*/
@media print and (min-width:0\0)  {
	#main-container {
		width: 1024px;
	}
}

#analysis-table td:nth-child(3),#analysis-table th:nth-child(3){
	display: table-cell;
	position: static;
}

#analysis-table td:nth-child(2),#analysis-table th:nth-child(2),#analysis-table td:nth-child(3),#analysis-table th:nth-child(3){
    position: static;
}

#analysis-table thead tr td{
	display:none !important;
}

.show-col-in-print{
	display:table-cell !important;
}

.show-row-in-print{
	display:table-row !important;
}

.hide-col-in-print{
    display: none !important;
}

.hide-row-in-print{
    display: none !important;
}
/*Analüüsi tabeli prindi stiil:LÕPP*/

		]]></xsl:text>

	</xsl:template>
</xsl:stylesheet>