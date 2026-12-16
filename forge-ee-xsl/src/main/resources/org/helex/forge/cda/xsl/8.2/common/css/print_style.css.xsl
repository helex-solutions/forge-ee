<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" >

	<xsl:template name="print_style.css">
		<xsl:text disable-output-escaping="yes"><![CDATA[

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
	white-space: pre-line;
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

		]]></xsl:text>

	</xsl:template>
</xsl:stylesheet>