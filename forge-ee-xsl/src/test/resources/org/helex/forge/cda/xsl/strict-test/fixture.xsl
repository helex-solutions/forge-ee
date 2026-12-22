<?xml version="1.0" encoding="UTF-8"?>
<!-- A synthetic entry for the strict renderer's tests: one site per catalogue action. Not a published stylesheet. -->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3"
                exclude-result-prefixes="urn">
	<xsl:output method="html" encoding="UTF-8"/>
	<xsl:template match="/">
		<!-- As some published stylesheets write their doctype; each other case is one that must be refused. -->
		<xsl:for-each select="//urn:doctype"><xsl:text disable-output-escaping="yes">
			<![CDATA[
				<!DOCTYPE html>
			]]>
		</xsl:text></xsl:for-each>
		<xsl:for-each select="//urn:own-doctype">
			<xsl:value-of select="." disable-output-escaping="yes"/>
		</xsl:for-each>
		<xsl:if test="//urn:other-doctype">
			<xsl:text disable-output-escaping="yes">&lt;!DOCTYPE html SYSTEM "about:legacy-compat"&gt;</xsl:text>
		</xsl:if>
		<xsl:if test="//urn:more-than-doctype">
			<xsl:text disable-output-escaping="yes">&lt;!DOCTYPE html&gt;&lt;b&gt;raw&lt;/b&gt;</xsl:text>
		</xsl:if>
		<xsl:if test="//urn:lower-case-doctype">
			<xsl:text disable-output-escaping="yes">&lt;!doctype html&gt;</xsl:text>
		</xsl:if>
		<xsl:if test="//urn:spaced-doctype">
			<xsl:text disable-output-escaping="yes">&lt;!DOCTYPE  html&gt;</xsl:text>
		</xsl:if>
		<xsl:if test="//urn:two-doctypes">
			<xsl:text disable-output-escaping="yes">&lt;!DOCTYPE html&gt;&lt;!DOCTYPE html&gt;</xsl:text>
		</xsl:if>
		<xsl:if test="//urn:raw-before-root">
			<xsl:text disable-output-escaping="yes">&lt;b&gt;raw&lt;/b&gt;</xsl:text>
		</xsl:if>
		<html>
			<head>
				<title>Fixture</title>
				<style>.ui { display: none; }</style>
			</head>
			<body>
				<div id="menu">Menu text</div>
				<div class="ui">Shown on click: <xsl:value-of select="//urn:title"/></div>
				<p class="pre"><xsl:value-of select="//urn:note"/></p>
				<input type="checkbox">
					<xsl:if test="//urn:answer/@value = 'true'"><xsl:attribute name="checked">checked</xsl:attribute></xsl:if>
				</input>
				<span> Answer</span>
				<img alt="tooth" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg=="/>
				<xsl:element name="div">Dynamic element</xsl:element>
				<xsl:if test="//urn:lab">
					<div class="lab">Filled in by a script</div>
				</xsl:if>
				<div class="narrative"><xsl:copy-of select="//urn:text/node()"/></div>
				<xsl:if test="//urn:raw">
					<xsl:text disable-output-escaping="yes">&lt;b&gt;raw&lt;/b&gt;</xsl:text>
				</xsl:if>
				<xsl:if test="//urn:doctype-in-body"><xsl:text disable-output-escaping="yes">
			<![CDATA[
				<!DOCTYPE html>
			]]>
		</xsl:text></xsl:if>
				<xsl:if test="//urn:fetch">
					<xsl:value-of select="document('lookup.xml')/*"/>
				</xsl:if>
			</body>
		</html>
		<xsl:if test="//urn:doctype-at-end"><xsl:text disable-output-escaping="yes">
			<![CDATA[
				<!DOCTYPE html>
			]]>
		</xsl:text></xsl:if>
	</xsl:template>
</xsl:stylesheet>
