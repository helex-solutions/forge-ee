<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" >

	<xsl:template name="style_obj_leid.css">
		<xsl:text disable-output-escaping="yes"><![CDATA[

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

		]]></xsl:text>

	</xsl:template>
</xsl:stylesheet>