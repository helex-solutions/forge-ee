<?xml version="1.0" encoding="UTF-8"?>
<!--

Stylesheet for epicrisis templates
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3">
	<xsl:include href="formatting.xsl"/>
	<xsl:include href="commonBlocks.xsl"/>
	<xsl:include href="narrativeBlocks.xsl"/>
	<!--aegkriitilised-->
	<xsl:include href="timecriticalData.xsl"/>
	<!--epikriisid-->
	<xsl:include href="epicrisis.xsl"/>
	<xsl:include href="ambEpicrisis.xsl"/>
	<xsl:include href="daycareEpicrisis.xsl"/>
	<xsl:include href="birthEpicrisis.xsl"/>
	<xsl:include href="nursingEpicrisis.xsl"/>
	<!--koondstatistika-->
	<xsl:include href="stat.xsl"/>
	<!--tervisekontrolli teatised ja kaart-->
	<xsl:include href="immunization.xsl"/>
	<xsl:include href="growth.xsl"/>
	<xsl:include href="physical.xsl"/>
	<xsl:include href="progress.xsl"/>
	<xsl:include href="guidance.xsl"/>
	<xsl:include href="immunizationSideEffects.xsl"/>
	<xsl:include href="healthcard.xsl"/>
	<xsl:include href="healthcardAge.xsl"/>
	<!--saatekirjad-->
	<xsl:include href="referral.xsl"/>
	<xsl:include href="referralAnswer.xsl"/>
	<!--pildiviit-->
	<xsl:include href="imageReference.xsl"/>
	<!--patsiendi tahteavaldused-->
	<xsl:include href="will.xsl"/>
	<xsl:include href="trust.xsl"/>
	<!--retsept-->
	<xsl:include href="prescription.xsl"/>
	<!--rasedus-->
	<xsl:include href="pregnancy.xsl"/>
	<xsl:include href="pregnancyGeneral.xsl"/>
	<xsl:include href="pregnancyVisit.xsl"/>
	<!--ortodontia-->
	<xsl:include href="periodontalGeneral.xsl"/>
	<xsl:include href="periodontalPlan.xsl"/>
	<xsl:include href="periodontalVisit.xsl"/>
	<xsl:include href="periodontalObservation.xsl"/>
	<xsl:include href="periodontalStatus.xsl"/>
	<xsl:include href="periodontalCase.xsl"/>
	<!--hamba staatuste kaart-->
	<xsl:include href="teethStatus.xsl"/>
	<!--hambaravi-->
	<xsl:include href="dentalGeneral.xsl"/>
	<xsl:include href="dentalVisit.xsl"/>
	<xsl:include href="dentalObservation.xsl"/>
	<xsl:include href="dentalStatus.xsl"/>
	<xsl:include href="dentalCase.xsl"/>
	<xsl:include href="dentalAnalysis.xsl"/>
	<xsl:include href="dentalPlan.xsl"/>
	<!--nakis-->
	<xsl:include href="hivmessage.xsl"/>
	<xsl:include href="infectionMessage.xsl"/>
	<xsl:include href="infectionSuspicionMessage.xsl"/>
	<!--Õendusepikriis
	<xsl:include href="nursingEpicrisis2.xsl"/>-->
	<!--Tervisetõendi teatis-->
	<xsl:include href="healthcertificateNotice.xsl"/>
	<!--Ohtliku terviseseisundi teatis-->
	<xsl:include href="healthstateNotice.xsl"/>
	<!--Retsept versioon 2-->
	<xsl:include href="prescription_v2.xsl"/>
	<!--epSOS tahteavaldus-->
	<xsl:include href="willhealthcare_epSOS.xsl"/>
	<!--Terviseseisundi kokkuvõte (Patient Summary) 	-->
	<xsl:include href="patientSummary.xsl"/>
	<!--Kiirabikaart-->
	<xsl:include href="ambulanceCard.xsl"/>
	<!--

	Select document type and apply according to template
	-->
	<xsl:template name="chooseDocument">
		<xsl:choose>
			<!--aegkriitilised-->
			<xsl:when test="urn:code/@code='5'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="timeCritical"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='10'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="nursingEpicrisis"/>
			</xsl:when>
			<xsl:when test="urn:templateId[substring(@extension,1,25)='1.3.6.1.4.1.28284.6.1.1.5']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="ambEpicrisis"/>
			</xsl:when>
			<!--nakis-->
			<xsl:when test="urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.179']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="hivmessage"/>
			</xsl:when>
				<xsl:when test="urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.180']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="infectionMessage"/>
			</xsl:when>
				<xsl:when test="urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.181']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="infectionSuspicionMessage"/>
			</xsl:when>
			<xsl:when test="urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.178']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="ambulanceCard"/>
			</xsl:when>
			<!--saatekirjad-->
			<xsl:when test="urn:templateId[substring(@extension,1,26)='1.3.6.1.4.1.28284.6.1.1.64']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="referralAnswer"/>
			</xsl:when>
			<!--pildiviit-->
			<xsl:when test="urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.123']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="imageReference"/>
			</xsl:when>
			<!-- Retsept versioon 2 -->
			<xsl:when test="urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.145']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="prescription_v2"/>
			</xsl:when>
			<!-- epSOS nõusoleku tahteavaldus -->
			<xsl:when test="urn:templateId[substring(@extension,1,27)='1.3.6.1.4.1.28284.6.1.1.270']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="willhealthcare_epSOS"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='4'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="birthEpicrisis"/>
			</xsl:when>
			<!--koondstatistika-->
			<xsl:when test="urn:code/@code='6'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="stat"/>
			</xsl:when>
			<!--tervisekontrolli teatised ja kaart-->
			<xsl:when test="urn:code/@code='11'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="immunization"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='12'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="growth"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='13'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="physical"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='14'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="progress"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='15'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="guidance"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='16'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="immunizationSideEffects"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='17_1'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="healthcard"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='17_2'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="healthcardAge"/>
			</xsl:when>
			<!--saatekirjad-->
			<xsl:when test="urn:code/urn:translation/@code='34140-4' or urn:code/@code='63.8'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="referral"/>
			</xsl:when>
			<!--patsiendi tahteavaldused-->
			<xsl:when test="urn:code/@code='9'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="trust"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='18'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="will"/>
			</xsl:when>
			<!--retsept
			<xsl:when test="urn:code/@code='29305-0'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="prescription"/>
			</xsl:when>-->
			<!--rasedus-->
			<xsl:when test="urn:code/@code='21'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="pregnancy"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='19'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="pregnancyGeneral"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='20'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="pregnancyVisit"/>
			</xsl:when>
			<!--ortodontia-->
			<xsl:when test="urn:code/@code='22'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="periodontalGeneral"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='23'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="periodontalPlan"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='24'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="periodontalVisit"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='25'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="periodontalObservation"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='26'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="periodontalStatus"/>
			</xsl:when>			
			<xsl:when test="urn:code/@code='27'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="periodontalCase"/>
			</xsl:when>
			<!--hamba staatuste kaart-->
			<xsl:when test="urn:code/@code='28'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="teethStatus"/>
			</xsl:when>
			<!--hambaravi-->
			<xsl:when test="urn:code/@code='29'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="dentalGeneral"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='30'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="dentalVisit"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='31'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="dentalObservation"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='32'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="dentalStatus"/>
			</xsl:when>			
			<xsl:when test="urn:code/@code='33'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="dentalAnalysis"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='34'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="dentalCase"/>
			</xsl:when>
			<xsl:when test="urn:code/@code='35'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="dentalPlan"/>
			</xsl:when>
			<!--Tervisetõendi teatis-->
			<xsl:when test="urn:code/@code='82'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="healthcertificateNotice"/>
			</xsl:when>
			<!--Ohtliku terviseseisundi teatis-->
			<xsl:when test="urn:code/@code='83'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="healthstateNotice"/>
			</xsl:when>
			<!--epSOS PS 			-->
			<xsl:when test="urn:code/@code='60591-5'">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="patientSummary"/>
			</xsl:when>
			<!--epikriisid-->
			<xsl:when test="urn:templateId[substring(@extension,1,25)='1.3.6.1.4.1.28284.6.1.1.1']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="statEpicrisis"/>
			</xsl:when>
			<xsl:when test="urn:templateId[substring(@extension,1,25)='1.3.6.1.4.1.28284.6.1.1.5']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="ambEpicrisis"/>
			</xsl:when>
			<xsl:when test="urn:templateId[substring(@extension,1,25)='1.3.6.1.4.1.28284.6.1.1.6']">
				<xsl:apply-templates select="urn:component/urn:structuredBody" mode="daycareEpicrisis"/>
			</xsl:when>
		</xsl:choose>
	</xsl:template>
</xsl:stylesheet>
