<?xml version="1.0" encoding="UTF-8"?>
<!--

Stylesheet for healthcare data templates
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3" xmlns:ext="urn:hl7-EE-DL-Ext:v1">
	<!--

	Main healthcard data template which includes content rows
	-->
	<xsl:template name="structuredBody.healthcardAge" match="urn:structuredBody" mode="healthcardAge">
		<!-- patsient-->
		<xsl:if test="../../urn:recordTarget">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="../../urn:recordTarget" mode="epicrises"/>
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='AGE']" mode="age"/>
				</td>
			</tr>
		</xsl:if>
		<xsl:if test="urn:component/urn:section[urn:code/@code='CIND']">
			<tr>
				<td class="tableBlock">
					<xsl:apply-templates select="urn:component/urn:section[urn:code/@code='CIND']" mode="contraindication"/>
				</td>
			</tr>
		</xsl:if>
		<!-- 12 TUNDI algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'t','T')='12T'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'t','T')='12T'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'t','T')='12T']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 12 tundi</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'12T'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 12 TUNDI lõpp-->
		<!-- 1 päeva algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'p','P')='1P'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'p','P')='1P'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'p','P')='1P']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 1 elupäev </xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'1P'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 1 päeva lõpp-->
		<!-- 1-5 päeva algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'p','P')='1-5P'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'p','P')='1-5P'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'p','P')='1-5P']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 1-5 elupäeva </xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'1-5P'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 1-5 päeva lõpp-->
		<!-- 1 nädal algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'n','N')='1N'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'n','N')='1N'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'n','N')='1N']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 1 elunädal </xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'1N'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 1 nädal lõpp-->
		<!-- 2 nädal algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'n','N')='2N'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'n','N')='2N'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'n','N')='2N']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 2 elunädal </xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'2N'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 2 nädal lõpp-->
		<!-- 1 KUUNE algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='1K'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='1K'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='1K']">
		<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 1 kuune</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'1K'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 1 KUUNE lõpp-->
		<!-- 2 KUUNE algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='2K'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='2K'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='2K']">
		<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 2 kuune</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'2K'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 2 KUUNE lõpp-->
		<!-- 3 KUUNE algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='3K'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='3K'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='3K']">
		<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 3 kuune</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'3K'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 3 KUUNE lõpp-->
	<!-- 4,5 KUUNE algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='4,5K'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='4,5K'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='4,5K']">
		<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 4,5 kuune</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'4,5K'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 4,5 KUUNE lõpp-->
	<!-- 6 KUUNE algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='6K'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='6K'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='6K']">
		<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 6 kuune</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'6K'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 6 KUUNE lõpp-->
		<!-- 7 KUUNE algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='7K'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='7K'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='7K']">
		<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 7 kuune</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'7K'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 7 KUUNE lõpp-->
		<!-- 9 KUUNE algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='9K'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='9K'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='9K']">
		<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 9 kuune</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'9K'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 9 KUUNE lõpp-->
		<!-- 12 KUUNE (1 aastane) algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='12K'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='12K'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='12K'] or 
		urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='1A'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='1A'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='1A']">
		<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 12 kuune</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'12K'"/>
			</xsl:apply-templates>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'1A'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 12 KUUNE lõpp-->
		<!-- 18 KUUNE algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='18K'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='18K'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'k','K')='18K']">
		<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 18 kuune</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'18K'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 18 KUUNE lõpp-->
		<!-- 2 AASTANE algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='2A'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='2A'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='2A']">
		<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 2 aastane</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'2A'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 2 AASTANE lõpp-->
		<!-- 2-3 aastane algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='2-3A'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='2-3A'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='2-3A']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 2- 3 aastane</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'2-3A'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 2-3 aastane lõpp-->
		<!-- 3 aastane algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='3A'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='3A'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='3A']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 3 aastane</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'3A'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 3 aastane lõpp-->
		<!-- 5 aastane algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='5A'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='5A'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='5A']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 5 aastane</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'5A'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 5 aastane lõpp-->
		<!-- 7 aastane algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='7A'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='7A'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='7A']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 7 aastane</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'7A'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 7 aastane lõpp-->
		<!-- 8 aastane algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='8A1KL'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='8A1KL'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='8A1KL']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 8 aastane (1 klass)</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'8A1KL'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 8 aastane lõpp-->
		<!-- 9 aastane algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='9A2KL'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='9A2KL'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='9A2KL']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 9 aastane (2 klass)</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'9A2KL'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 9 aastane lõpp-->
		<!-- 10 aastane algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='10A3KL'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='10A3KL'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='10A3KL']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 10 aastane (3 klass)</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'10A3KL'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 10 aastane lõpp-->
		<!-- 12 aastane (5 klass) algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='12A'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='12A'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='12A'] or 
		urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='12A5KL'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='12A5KL'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='12A5KL']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 12 aastane (5 klass)</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'12A'"/>
			</xsl:apply-templates>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'12A5KL'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 12 aastane (5 klass) a lõpp-->
		<!-- 13 aastane algus-->
		<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='13A'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='13A'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='13A']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 13 aastane (6 klass)</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'13A'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 13 aastane lõpp-->
		<!-- 14 aastane (7 klass) algus-->
			<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='14A7KL'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='14A7KL'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='14A7KL']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 14 aastane (7 klass)</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'14A7KL'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 14 aastane  (7 klass)  lõpp-->
		<!-- 15-16 aastane algus-->
			<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='15-16A'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='15-16A'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='15-16A']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 15-16 aastane (8-9 klass)</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'15-16A'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 15-16 aastane lõpp-->
		<!-- 16 aastane  (9 klass)  algus-->
			<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='16A9KL'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='16A9KL'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='16A9KL']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 16 aastane (9 klass)</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'16A9KL'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 16 aastane (9 klass) lõpp-->
		<!-- 17 aastane algus-->
			<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='17A'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='17A'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'a','A')='17A']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 17 aastane (10 klass)</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'17A'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 17 aastane lõpp-->
		<!-- 18 aastane algus-->
			<xsl:if test="urn:component/urn:section/urn:entry/urn:encounter/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='18A11KL'] or 
		urn:component/urn:section/urn:entry/urn:procedure/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='18A11KL'] or 
		urn:component/urn:section/urn:entry/urn:observation/urn:code/urn:qualifier/urn:value[translate(@code,'akl','AKL')='18A11KL']">
			<tr>
				<td class="mainTitle">
					<xsl:text>Vanusegrupp: 18 aastane (11 klass)</xsl:text>
				</td>
			</tr>
			<xsl:apply-templates select="urn:component" mode="AgeSection">
				<xsl:with-param name="age" select="'18A11KL'"/>
			</xsl:apply-templates>
		</xsl:if>
		<!-- 18 aastane lõpp-->
	</xsl:template>
</xsl:stylesheet>
