<?xml version="1.0" encoding="UTF-8"?>
<!--
  How the modules with a decision of their own read the status of an entry: in any case of letters, and without the spaces and the
  invisible characters in it, a no-break space too. An entry can have several; each counts, so what one of them withdraws does not hold.

  StrictDenied and labs.xsl read it so for the other pages, where white space counts only at the ends.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:fs="urn:forge-strict:status"
    exclude-result-prefixes="#all">

  <xsl:function name="fs:status" as="xs:string*">
    <xsl:param name="entry" as="element()"/>
    <xsl:sequence select="$entry/Q{urn:hl7-org:v3}statusCode/@code/lower-case(replace(., '[\s\p{Z}\p{Cf}]', ''))"/>
  </xsl:function>

</xsl:stylesheet>
