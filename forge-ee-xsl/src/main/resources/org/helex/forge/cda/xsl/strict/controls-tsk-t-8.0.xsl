<?xml version="1.0" encoding="UTF-8"?>
<!--
  The strict renderer's page for the state of health description for a health professional of 8.0 (8.0/tsk_t.xsl, sha256
  75f04952…): that of controls-tsk-t.xsl, with the 8.0 heading of the first column of the medicines. The entry names
  labs-tsk.xsl and labs-tsk-8.0.xsl, which has the 8.0 labels of the laboratory table, before this module.

  Where the 8.0 page shows something wrong or not all, beside what controls-tsk-t.xsl and labs-tsk-8.0.xsl name:
  - it has no place for ambulance cards, bookings and referrals, and does not say when a document has them. Here they
    stand as in the later versions.
  - it draws nothing at all, not even the patient's name, when an attribute holds a "<". Here the page is drawn.
  Product owner, 2026-12-22.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:ft="urn:forge-strict:tsk-t"
    exclude-result-prefixes="xs ft">

  <xsl:import href="controls-tsk-t.xsl"/>

  <xsl:variable name="ft:drug-time" as="xs:string" select="'Retsepti väljakirjutamise kuupäev'"/>

</xsl:stylesheet>
