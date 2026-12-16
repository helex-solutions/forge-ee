<?xml version="1.0" encoding="UTF-8"?>
<iso:schema xmlns="http://purl.oclc.org/dsdl/schematron"
    xmlns:iso="http://purl.oclc.org/dsdl/schematron" queryBinding="xslt2" schemaVersion="ISO19757-3">
	<ns uri="urn:hl7-org:v3/mif" prefix="mif"/>
	<ns uri="http://www.w3.org/2001/XMLSchema-instance" prefix="xsi"/>
	<ns uri="urn:hl7-EE-DL-Ext:v1" prefix="ext"/>
	<ns uri="http://www.w3.org/2001/XMLSchema" prefix="xs"/>


<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:code" role="K" id="STE.EY.01">
			<iso:let name="FIELD1_VALUE" value="./@code"/>
			<iso:let name="FIELD1_VALUE_OID" value="./@codeSystem"/>
			<iso:let name="FIELD2_VALUE" value="//*:ClinicalDocument/*:templateId/@extension"/>
			
			<iso:assert test="$FIELD1_VALUE" id="STE.EY.01-1"> STE.EY.01-1 - Dokumendi tüübi olemasolu kontroll. Välja ei eksisteeri! 
			</iso:assert>
			
			<iso:report test="substring($FIELD1_VALUE_OID, 1, 26) != '1.3.6.1.4.1.28284.6.2.1.3.'" id="STE.EY.01-2"> STE.EY.01-2 - Dokumendi tüübi OID-i olemasolu kontroll. Dokumenditüübi OID on vale (peab olema klassifikaatori OID algusega "1.3.6.1.4.1.28284.6.2.1.3")!  Vigase välja väärtus: <iso:value-of select="$FIELD1_VALUE"/>. Vigase välja OID: <iso:value-of select="$FIELD1_VALUE_OID"/>
			</iso:report>
			
			<iso:report test="substring($FIELD2_VALUE, 1, 26) = '1.3.6.1.4.1.28284.6.1.1.1.' and $FIELD1_VALUE != '1'" id="STE.EY.01-3"> STE.EY.01-3 - Statsionaarse epikriisi dokumendi tüübi kood peab olema 1. Vale dokumenditüübi kood! Vigase välja väärtus: <iso:value-of select="$FIELD1_VALUE"/>. Vigase välja OID: <iso:value-of select="$FIELD1_VALUE_OID"/>
			</iso:report>
			
		</iso:rule>
	</iso:pattern>

<iso:pattern>
    <iso:rule context="/*:ClinicalDocument/*:author/*:assignedAuthor" role="K" id="STE.EY.02-K">
        <iso:let name="FIELD1_VALUE" value="./*:representedOrganization/*:id[@root = '1.3.6.1.4.1.28284.4']/@extension"/>
        <iso:let name="FIELD1_VALUE_OID" value="./*:representedOrganization/*:id[@root = '1.3.6.1.4.1.28284.4']/@root"/>

        <iso:assert test="$FIELD1_VALUE" id="STE.EY.02-1"> STE.EY.02-1 - TTO äriregistri koodi olemasolu. Väli ei eksisteeri!
        </iso:assert>

        <iso:report test="$FIELD1_VALUE = normalize-space('')" id="STE.EY.02-2"> STE.EY.02-2 - TTO äriregistri koodi olemasolu. Väli ei tohi olla tühi!
        </iso:report>

    </iso:rule>
</iso:pattern>
<iso:pattern>
    <iso:rule context="/*:ClinicalDocument/*:author/*:assignedAuthor" role="O" id="STE.EY.02-O">
        <iso:let name="FIELD1_VALUE" value="./*:representedOrganization/*:id[@root = '1.3.6.1.4.1.28284.4']/@extension"/>
        <iso:let name="FIELD2_VALUE" value="./*:representedOrganization/*:name"/>

        <iso:assert test="string-length($FIELD1_VALUE) = 8 and translate($FIELD1_VALUE, '0123456789', '') = ''" id="STE.EY.02-3"> STE.EY.02-3 - TTO äriregistri kood peab vastama registrikoodi standardile (8-kohaline number).
        </iso:assert>

        <iso:assert test="$FIELD2_VALUE" id="STE.EY.02-4"> STE.EY.02-4 - TTO nime olemasolu. Väli ei eksisteeri!
        </iso:assert>

        <iso:report test="normalize-space($FIELD2_VALUE) = ''" id="STE.EY.02-5"> STE.EY.02-5 - TTO nimi ei tohi olla tühi!
        </iso:report>

    </iso:rule>
</iso:pattern>
    
    <iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:id" role="O" id="STE.EY.03">
        <iso:let name="FIELD1_VALUE" value="./@root"/>

        <iso:assert test="
            not($FIELD1_VALUE)
            or normalize-space($FIELD1_VALUE) = ''
            or matches(normalize-space($FIELD1_VALUE), '^[0-9]+(\.[0-9]+)*$')" id="STE.EY.03-1"> STE.EY.03-1 - Dokumendi numbri OID tohib sisaldada ainult numbreid ja punkte! Vigase välja väärtus: <iso:value-of select="$FIELD1_VALUE"/>
        </iso:assert>

		</iso:rule>
	</iso:pattern>
	
	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:author/*:assignedAuthor" role="O" id="STE.EY.04">
        <iso:let name="FIELD1_VALUE" value="./*:id/@root"/>
        
        <iso:assert test="$FIELD1_VALUE" id="STE.EY.04-1"> STE.EY.04-1 - Arsti koodi OID olemasolu kontroll. Väli ei eksisteeri!
        </iso:assert>

        <iso:report test="normalize-space($FIELD1_VALUE) = ''" id="STE.EY.04-2"> STE.EY.04-2 - Arsti koodi OID olemasolu kontroll. Väli ei tohi olla tühi!
        </iso:report>

        <iso:assert test="not($FIELD1_VALUE)
                or normalize-space($FIELD1_VALUE) = ''
                or matches(
                    normalize-space($FIELD1_VALUE),
                    '^[0-9]+(\.[0-9]+)*$')" id="STE.EY.04-3"> STE.EY.04-3 - Arsti koodi OID tohib sisaldada ainult numbreid ja punkte! Vigase välja väärtus: <iso:value-of select="$FIELD1_VALUE"/>
        </iso:assert>

		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:recordTarget" role="K" id="STE.EY.05-K">
        <iso:let name="FIELD1_VALUE" value="./*:patientRole/*:id/@extension"/>
        <iso:let name="FIELD1_VALUE_OID" value="./*:patientRole/*:id/@root"/>
        <iso:let name="FIELD2_VALUE" value="./*:patientRole/*:patient/*:administrativeGenderCode/@code"/>
        
        <iso:assert test="$FIELD1_VALUE" id="STE.EY.05-1"> STE.EY.05-1 - Patsienti identifitseeriva koodi olemasolu. Väli ei eksisteeri!
        </iso:assert>

        <iso:report test="normalize-space($FIELD1_VALUE) = ''" id="STE.EY.05-2"> STE.EY.05-2 - Patsienti identifitseeriva koodi olemasolu. Väli ei tohi olla tühi!
        </iso:report>

        <iso:assert test="not($FIELD2_VALUE = 'O' and $FIELD1_VALUE_OID = '1.3.6.1.4.1.28284.6.2.2.1')" id="STE.EY.05-3"> STE.EY.05-3 - Eesti isikukoodi korral ei tohi patsiendi sugu olla märgitud 'Muu'.
        </iso:assert>

    </iso:rule>
</iso:pattern>

<iso:pattern>
    <iso:rule context="/*:ClinicalDocument/*:recordTarget" role="O" id="STE.EY.05-O">
        <iso:let name="FIELD1_VALUE" value="./*:patientRole/*:id/@extension"/>
        <iso:let name="FIELD1_VALUE_OID" value="./*:patientRole/*:id/@root"/>
        <iso:let name="FIELD2_VALUE" value="./*:patientRole/*:patient/*:administrativeGenderCode/@code"/>
        <iso:let name="FIELD3_VALUE" value="./*:patientRole/*:patient/*:birthTime/@value"/>
        <iso:let name="FIELD4_VALUE" value="../*:componentOf/*:encompassingEncounter/*:effectiveTime/*:low/@value"/>

        <iso:assert test="not($FIELD3_VALUE)
            or normalize-space($FIELD3_VALUE) = '' or xs:date(
            concat(
            substring($FIELD3_VALUE, 1, 4), '-',
            substring($FIELD3_VALUE, 5, 2), '-',
            substring($FIELD3_VALUE, 7, 2))) &lt;= current-date()" id="STE.EY.05-4"> STE.EY.05-4 - Patsiendi sünniaeg ei tohi olla tulevikus!
        </iso:assert>

        <iso:assert
            test="
                not($FIELD3_VALUE)
                or normalize-space($FIELD3_VALUE) = ''
                or not($FIELD4_VALUE)
                or normalize-space($FIELD4_VALUE) = ''
                or
                xs:date(
                    concat(
                        substring($FIELD3_VALUE, 1, 4), '-',
                        substring($FIELD3_VALUE, 5, 2), '-',
                        substring($FIELD3_VALUE, 7, 2))) &lt;=
                xs:date(
                    concat(
                        substring($FIELD4_VALUE, 1, 4), '-',
                        substring($FIELD4_VALUE, 5, 2), '-',
                        substring($FIELD4_VALUE, 7, 2)))" id="STE.EY.05-5"> STE.EY.05-5 - Patsiendi sünniaeg ei tohi olla hilisem kui haigusjuhtumi algusaeg! Patsiendi sünniaeg: <iso:value-of select="$FIELD3_VALUE"/>. Haigusjuhtumi algusaeg: <iso:value-of select="$FIELD4_VALUE"/>
        </iso:assert>

        <iso:assert test="not($FIELD1_VALUE_OID)
                or normalize-space($FIELD1_VALUE_OID) = ''
                or matches(
                normalize-space($FIELD1_VALUE_OID),
                '^[0-9]+(\.[0-9]+)*$')" id="STE.EY.05-6"> STE.EY.05-6 - Patsiendi isikukoodi OID tohib sisaldada ainult numbreid ja punkte! Vigase välja väärtus: <iso:value-of select="$FIELD1_VALUE_OID"/>
        </iso:assert>

        <iso:assert test="$FIELD1_VALUE_OID != '1.3.6.1.4.1.28284.6.2.2.1'
                or (substring($FIELD1_VALUE, 1, 1) = '1' and $FIELD2_VALUE = 'M')
                or (substring($FIELD1_VALUE, 1, 1) = '2' and $FIELD2_VALUE = 'N')
                or (substring($FIELD1_VALUE, 1, 1) = '3' and $FIELD2_VALUE = 'M')
                or (substring($FIELD1_VALUE, 1, 1) = '4' and $FIELD2_VALUE = 'N')
                or (substring($FIELD1_VALUE, 1, 1) = '5' and $FIELD2_VALUE = 'M')
                or (substring($FIELD1_VALUE, 1, 1) = '6' and $FIELD2_VALUE = 'N')
                or $FIELD1_VALUE = 'O'
                or not($FIELD3_VALUE)" id="STE.EY.05-7"> STE.EY.05-7 - Patsiendi soo tunnus ei vasta Eesti isikukoodi formaadireeglitele.
        </iso:assert>

    </iso:rule>
</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument" role="O" id="STE.EY.06">
			<iso:let name="FIELD1_VALUE" value="./*:effectiveTime/@value"/>
			<iso:let name="FIELD1_VALUE_OID" value="''"/>
			
			<iso:assert test="$FIELD1_VALUE" id="STE.EY.06-1"> STE.EY.06-1 - Koostamise aja olemasolu. Välja ei eksisteeri!
			</iso:assert>
	
			<iso:report test="$FIELD1_VALUE = normalize-space('')" id="STE.EY.06-2"> STE.EY.06-2 - Koostamise aja olemasolu. Väli ei tohi olla tühi!
			</iso:report>
	
			<iso:report test="$FIELD1_VALUE != '' and string-length($FIELD1_VALUE) != 14" id="STE.EY.06-3"> STE.EY.06-3 - Koostamise aeg peab olema esitatud kellaaja täpsusega (YYYYMMDDHHMMSS). Vigase välja väärtus: <iso:value-of select="$FIELD1_VALUE"/>
			</iso:report>
	
			<iso:report test="$FIELD1_VALUE != ''
			 and string-length(normalize-space($FIELD1_VALUE)) = 14
			and normalize-space($FIELD1_VALUE)
			&gt; format-dateTime(
            current-dateTime(),
            '[Y0001][M01][D01][H01][m01][s01]')" id="STE.EY.06-4"> STE.EY.06-4 - Koostamise aeg ei tohi olla tulevikus.
			</iso:report>
	
		</iso:rule>
	</iso:pattern>
	
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument" role="K" id="STE.EY.11">
            <iso:let name="FIELD1_VALUE" value="./*:setId/@extension"/>
            <iso:let name="FIELD1_VALUE_OID" value="./*:setId/@root"/>

            <iso:assert test="$FIELD1_VALUE" id="STE.EY.11-1"> STE.EY.11-1 - Haigusjuhtumi ID olemasolu. Välja ei eksisteeri!
            </iso:assert>

            <iso:report test="$FIELD1_VALUE = normalize-space('')" id="STE.EY.11-2"> STE.EY.11-2 - Haigusjuhtumi ID olemasolu. Väli ei tohi olla tühi!
            </iso:report>
        </iso:rule>
    </iso:pattern>

    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:componentOf" role="K" id="STE.EY.12">
            <iso:let name="FIELD1_VALUE" value="./*:encompassingEncounter/*:code/@code"/>
            <iso:let name="FIELD1_VALUE_OID" value="./*:encompassingEncounter/*:code/@codeSystem"/>

            <iso:assert test="$FIELD1_VALUE" id="STE.EY.12-1"> STE.EY.12-1 - Haigusjuhtumi tüübi olemasolu. Välja ei eksisteeri!
            </iso:assert>

            <iso:report test="$FIELD1_VALUE = normalize-space('')" id="STE.EY.12-2"> STE.EY.12-2 - Haigusjuhtumi tüübi koodi olemasolu. Väli ei tohi olla tühi!
            </iso:report>
        </iso:rule>
    </iso:pattern>

				<iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody" role="K" id="STE.EY.13">
            <iso:let name="FIELD1_VALUE" value="./*:component[*:section/*:code/@code='ANAM']"/>
            
            <iso:assert test="$FIELD1_VALUE" id="STE.EY.13-1"> STE.EY.13-1 - Epikriis peab sisaldama anamneesi. Sektsioon (koodiga 'ANAM') puudub!
            </iso:assert> 
        </iso:rule>
		</iso:pattern>

	  <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='DGN']" role="K" id="STE.ED.01">
            <iso:let name="FIELD1_VALUE" value="./*:entry[*:observation/*:interpretationCode/@code='MAIN']"/>
            
            <iso:assert test="$FIELD1_VALUE" id="STE.ED.01-1"> STE.ED.01-1 - Epikriis peab sisaldama põhihaiguse diagnoosi. Puudub sektsioon diagnoosi liigiga 'MAIN'!
            </iso:assert>
            
        </iso:rule>
        </iso:pattern>

<iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='DGN']/*:entry/*:observation[*:interpretationCode/@code='MAIN']" role="K" id="STE.ED.02">
            <iso:let name="FIELD1_VALUE" value="./*:value/substring(@codeSystem,1,27)='1.3.6.1.4.1.28284.6.2.1.13.'"/>
            <iso:let name="FIELD2_VALUE" value="./*:value/@code"/>
            <iso:let name="FIELD3_VALUE" value="./*:value/@displayName"/>
            <iso:let name="FIELD4_VALUE" value="./*:value/*:originalText"/>
            <iso:let name="FIELD5_VALUE" value="./*:value/*:qualifier/*:value/substring(@codeSystem,1,26)='1.3.6.1.4.1.28284.6.2.1.1.'"/>
            <iso:let name="FIELD6_VALUE" value="./*:value/*:qualifier/*:value/@code"/>
            <iso:let name="FIELD7_VALUE" value="./*:value/*:qualifier/*:value/@displayName"/>
            
            <iso:assert test="$FIELD1_VALUE" id="STE.ED.02-1"> STE.ED.02-1 - Põhihaiguse diagnoosi sektsioonis on kohustuslik määrata põhihaiguse diagnoos loendi 'RHK-10' (OID: 1.3.6.1.4.1.28284.6.2.1.13) alusel. Põhihaiguse diagnoosi andmed või korrektne OID puuduvad!
            </iso:assert>
             
            <iso:report test="$FIELD1_VALUE and not(normalize-space($FIELD2_VALUE))" id="STE.ED.02-2"> STE.ED.02-2 - Kohustuslik on määrata põhihaiguse diagnoosi kood. Kood puudub!
            </iso:report>    
            
             <iso:report test="$FIELD1_VALUE and not(normalize-space($FIELD3_VALUE))" id="STE.ED.02-3"> STE.ED.02-3 - Kohustuslik on määrata põhihaiguse diagnoosi nimetus. Nimetus puudub!
            </iso:report>    
            
             <iso:report test="$FIELD1_VALUE and not(normalize-space($FIELD4_VALUE))" id="STE.ED.02-4"> STE.ED.02-4 - Põhihaiguse diagnoosi puhul peab olema antud ka arsti sõnaline (kliiniline) diagnoos. Arsti sõnaline diagnoos puudub!
            </iso:report>
            
             <iso:report test="$FIELD1_VALUE and not($FIELD5_VALUE)" id="STE.ED.02-5"> STE.ED.02-5 - Põhihaiguse diagnoosi sektsioonis on kohustuslik määrata diagnoosi statistiline liik loendi 'Diagnoosi statistiline liik' (OID: 1.3.6.1.4.1.28284.6.2.1.1) alusel. Statistilise liigi andmed või korrektne OID puuduvad!
            </iso:report>
            
            <iso:report test="$FIELD5_VALUE and not(normalize-space($FIELD6_VALUE))" id="STE.ED.02-6"> STE.ED.02-6 - Põhihaiguse diagnoosi sektsioonis on kohustuslik määrata diagnoosi statistilise liigi kood. Kood puudub!
            </iso:report>

			<iso:report test="$FIELD5_VALUE and not(normalize-space($FIELD7_VALUE))" id="STE.ED.02-7"> STE.ED.02-7 - Põhihaiguse diagnoosi sektsioonis on kohustuslik määrata diagnoosi statistilise liigi nimetus. Nimetus puudub!
            </iso:report>

        </iso:rule>
		</iso:pattern>

 <iso:pattern>
    <iso:rule context="/*:ClinicalDocument/*:componentOf" role="K" id="STE.HR.01-K">
        <iso:let name="FIELD1_VALUE" value="./*:encompassingEncounter/*:effectiveTime/*:low/@value"/>

        <iso:assert test="$FIELD1_VALUE" id="STE.HR.01-1"> STE.HR.01-1 - Haigusjuhtumi alguskuupäeva olemasolu. Väli ei eksisteeri!
        </iso:assert>

        <iso:report test="$FIELD1_VALUE = normalize-space('')" id="STE.HR.01-2"> STE.HR.01-2 - Haigusjuhtumi alguskuupäeva olemasolu. Väli ei tohi olla tühi!
        </iso:report>

    </iso:rule>
</iso:pattern>

<iso:pattern>
    <iso:rule context="/*:ClinicalDocument/*:componentOf" role="O" id="STE.HR.01-O">
        <iso:let name="FIELD1_VALUE" value="./*:encompassingEncounter/*:effectiveTime/*:low/@value"/>
        <iso:let name="FIELD2_VALUE" value="./*:encompassingEncounter/*:effectiveTime/*:high/@value"/>
        <iso:let name="FIELD3_VALUE" value="./*:encompassingEncounter/ext:encounter/ext:statusCode/@code"/>
        <iso:let name="FIELD4_VALUE" value="./*:encompassingEncounter/*:id/@root"/>
        <iso:let name="FIELD5_VALUE" value="./*:encompassingEncounter/*:code/@code"/>

        <iso:assert test="not($FIELD1_VALUE)
            or normalize-space($FIELD1_VALUE) = ''
            or string-length(normalize-space($FIELD1_VALUE)) != 14
            or not(matches(normalize-space($FIELD1_VALUE), '^[0-9]{14}$'))
            or normalize-space($FIELD1_VALUE) &lt;= format-dateTime(current-dateTime(),
            '[Y0001][M01][D01][H01][m01][s01]')" id="STE.HR.01-3"> STE.HR.01-3 - Haigusjuhtumi algusaeg ei tohi olla tulevikus!
        </iso:assert>

        <iso:assert test=" $FIELD3_VALUE != 'completed' or ($FIELD2_VALUE and normalize-space($FIELD2_VALUE) != '')" id="STE.HR.01-4"> STE.HR.01-4 - Lõpetatud staatusega haigusjuhul peab olema märgitud haigusjuhtumi lõppaeg.
        </iso:assert>

        <iso:assert test="not($FIELD2_VALUE)
            or normalize-space($FIELD2_VALUE) = ''
            or string-length(normalize-space($FIELD2_VALUE)) != 14
            or not(matches(normalize-space($FIELD2_VALUE), '^[0-9]{14}$'))
            or normalize-space($FIELD2_VALUE)
            &lt;= format-dateTime(current-dateTime(),'[Y0001][M01][D01][H01][m01][s01]')" id="STE.HR.01-5"> STE.HR.01-5 - Haigusjuhtumi lõpuaeg ei tohi olla tulevikus!
        </iso:assert>

        <iso:assert test="not($FIELD1_VALUE)
                or normalize-space($FIELD1_VALUE) = ''
                or not($FIELD2_VALUE)
                or normalize-space($FIELD2_VALUE) = ''
                or string-length(normalize-space($FIELD1_VALUE)) != 14
                or string-length(normalize-space($FIELD2_VALUE)) != 14
                or not(matches(normalize-space($FIELD1_VALUE), '^[0-9]{14}$'))
                or not(matches(normalize-space($FIELD2_VALUE), '^[0-9]{14}$'))
                or normalize-space($FIELD1_VALUE) &lt; normalize-space($FIELD2_VALUE)" id="STE.HR.01-6"> STE.HR.01-6 - Haigusjuhtumi algusaeg peab olema varasem kui lõpuaeg! Haigusjuhtumi algusaeg: <iso:value-of select="$FIELD1_VALUE"/>. Haigusjuhtumi lõppaeg: <iso:value-of select="$FIELD2_VALUE"/>
        </iso:assert>

        <iso:assert test="not($FIELD4_VALUE) or normalize-space($FIELD4_VALUE) = ''or matches(normalize-space($FIELD4_VALUE),'^[0-9.]+$')" id="STE.HR.01-7"> STE.HR.01-7 - Haigusjuhtumi OID tohib sisaldada ainult numbreid ja punkte! Vigase välja väärtus: <iso:value-of select="$FIELD4_VALUE"/>
        </iso:assert>

    </iso:rule>
</iso:pattern>

  <iso:pattern>
    <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='HOSP']/*:entry/*:encounter[*:code/@code='STAT']" role="K" id="STE.HO.01-K">
        <iso:let name="FIELD1_VALUE" value="./*:effectiveTime/*:low/@value"/>
        <iso:let name="FIELD2_VALUE" value="./*:effectiveTime/*:high/@value"/>

        <iso:assert test="$FIELD1_VALUE" id="STE.HO.01-1"> STE.HO.01-1 - Osakonda saabumise aja olemasolu. Väli ei eksisteeri!
        </iso:assert>

        <iso:report test="normalize-space($FIELD1_VALUE) = ''" id="STE.HO.01-2"> STE.HO.01-2 - Osakonda saabumise aja olemasolu. Väli ei tohi olla tühi!
        </iso:report>
    </iso:rule>
</iso:pattern>
<iso:pattern>
    <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='HOSP']/*:entry/*:encounter[*:code/@code='STAT']" role="O" id="STE.HO.01-O">
        <iso:let name="FIELD1_VALUE" value="./*:effectiveTime/*:low/@value"/>
        <iso:let name="FIELD2_VALUE" value="./*:effectiveTime/*:high/@value"/>
        <iso:let name="FIELD3_VALUE" value="/*:ClinicalDocument/*:componentOf/*:encompassingEncounter/*:effectiveTime/*:low/@value"/>
        <iso:let name="FIELD4_VALUE" value="/*:ClinicalDocument/*:componentOf/*:encompassingEncounter/*:effectiveTime/*:high/@value"/>

        <iso:assert test="not($FIELD1_VALUE) or normalize-space($FIELD1_VALUE) = '' or matches(normalize-space($FIELD1_VALUE), '^[0-9]{14}$')" id="STE.HO.01-3"> STE.HO.01-3 - Osakonda saabumise aeg peab olema kellaaja täpsusega (YYYYMMDDHHMMSS)! Vigase välja väärtus: <iso:value-of select="$FIELD1_VALUE"/>
        </iso:assert>

        <iso:assert test="not($FIELD1_VALUE)
            or normalize-space($FIELD1_VALUE) = ''
            or not(matches(normalize-space($FIELD1_VALUE), '^[0-9]{14}$'))
            or normalize-space($FIELD1_VALUE)
            &lt;= format-dateTime(
            current-dateTime(),
            '[Y0001][M01][D01][H01][m01][s01]')" id="STE.HO.01-4"> STE.HO.01-4 - Osakonda saabumise aeg ei tohi olla tulevikus!
        </iso:assert>

        <iso:assert test="$FIELD2_VALUE" id="STE.HO.01-5"> STE.HO.01-5 - Osakonnast lahkumise aja olemasolu. Väli ei eksisteeri!
        </iso:assert>

        <iso:report test="normalize-space($FIELD2_VALUE) = ''" id="STE.HO.01-6"> STE.HO.01-6 - Osakonnast lahkumise aja olemasolu. Väli ei tohi olla tühi!
        </iso:report>

        <iso:assert test="not($FIELD2_VALUE)
            or normalize-space($FIELD2_VALUE) = ''
            or matches(normalize-space($FIELD2_VALUE), '^[0-9]{14}$')" id="STE.HO.01-7"> STE.HO.01-7 - Osakonnast lahkumise aeg peab olema kellaaja täpsusega (YYYYMMDDHHMMSS)! Vigase välja väärtus: <iso:value-of select="$FIELD2_VALUE"/>
        </iso:assert>

        <iso:assert test="
            not($FIELD2_VALUE)
            or normalize-space($FIELD2_VALUE) = ''
            or not(matches(normalize-space($FIELD2_VALUE), '^[0-9]{14}$'))
            or normalize-space($FIELD2_VALUE)
            &lt;= format-dateTime(
            current-dateTime(),
            '[Y0001][M01][D01][H01][m01][s01]')" id="STE.HO.01-8"> STE.HO.01-8 - Osakonnast lahkumise aeg ei tohi olla tulevikus!
        </iso:assert>

        <iso:assert test="
            not($FIELD1_VALUE)
            or normalize-space($FIELD1_VALUE) = ''
            or not(matches(normalize-space($FIELD1_VALUE), '^[0-9]{14}$'))
            or not($FIELD3_VALUE)
            or normalize-space($FIELD3_VALUE) = ''
            or not(matches(normalize-space($FIELD3_VALUE), '^[0-9]{14}$'))
            or number(normalize-space($FIELD1_VALUE))
            &gt;= number(normalize-space($FIELD3_VALUE))" id="STE.HO.01-9"> STE.HO.01-9 - Osakonda saabumise algusaeg ei tohi olla varasem kui haigusjuhtumi algusaeg! Osakonda saabumise algusaeg: <iso:value-of select="$FIELD1_VALUE"/>. Haigusjuhtumi algusaeg: <iso:value-of select="$FIELD3_VALUE"/>.
        </iso:assert>

        <iso:assert test="not($FIELD2_VALUE)
            or normalize-space($FIELD2_VALUE) = ''
            or not(matches(normalize-space($FIELD2_VALUE), '^[0-9]{14}$'))
            or not($FIELD4_VALUE)
            or normalize-space($FIELD4_VALUE) = ''
            or not(matches(normalize-space($FIELD4_VALUE), '^[0-9]{14}$'))
            or number(normalize-space($FIELD2_VALUE))
            &lt;= number(normalize-space($FIELD4_VALUE))" id="STE.HO.01-10"> STE.HO.01-10 - Osakonnast lahkumise aeg ei tohi olla hilisem kui haigusjuhtumi lõppaeg! Osakonnast lahkumise aeg: <iso:value-of select="$FIELD2_VALUE"/>. Haigusjuhtumi lõppaeg: <iso:value-of select="$FIELD4_VALUE"/>.
        </iso:assert>

        <iso:assert test="not($FIELD1_VALUE)
            or normalize-space($FIELD1_VALUE) = ''
            or not($FIELD2_VALUE)
            or normalize-space($FIELD2_VALUE) = ''
            or not(matches(normalize-space($FIELD1_VALUE), '^[0-9]{14}$'))
            or not(matches(normalize-space($FIELD2_VALUE), '^[0-9]{14}$'))
            or number(normalize-space($FIELD1_VALUE))
            &lt; number(normalize-space($FIELD2_VALUE))" id="STE.HO.01-11"> STE.HO.01-11 - Osakonda saabumise algusaeg peab olema varasem kui osakonnast lahkumise aeg! Osakonda saabumise aeg: <iso:value-of select="$FIELD1_VALUE"/>. Osakonnast lahkumise aeg: <iso:value-of select="$FIELD2_VALUE"/>
        </iso:assert>
	
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody" role="K" id="STE.IMM.01">
			<iso:let name="FIELD1_VALUE" value="./*:component[*:section/*:code/@code='IMM']"/>
			<iso:let name="FIELD2_VALUE" value="./*:component[*:section/*:code/@code='IMM']/*:section/*:entry[*:procedure/*:code/@code='IMM']"/>

			<iso:report test="$FIELD1_VALUE and not($FIELD2_VALUE)" id="STE.IMM.01-1"> STE.IMM.01-1 - Immuniseerimise sektsioon peab sisaldama vähemalt üht immuniseerimise andmeplokki koodiga 'IMM' (OID algusega: 1.3.6.1.4.1.28284.6.2.2.10). Andmed puuduvad!
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']" role="K" id="STE.IMM.02">
			<iso:let name="FIELD1_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']"/>
			<iso:let name="FIELD2_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']/*:procedure/*:effectiveTime"/>

			<iso:report test="count($FIELD1_VALUE) != count($FIELD2_VALUE)" id="STE.IMM.02-1"> STE.IMM.02-1 - Immuniseerimise kuupäev on kohustuslik. Kuupäev puudub!
			</iso:report>

			<iso:report
                test="$FIELD2_VALUE/string-length(@value) != 8
                or $FIELD2_VALUE/number(substring(normalize-space(@value), 1, 4)) &lt; 1
                or $FIELD2_VALUE/number(substring(normalize-space(@value), 5, 2)) &lt; 1
                or $FIELD2_VALUE/number(substring(normalize-space(@value), 5, 2)) > 12
                or $FIELD2_VALUE/number(substring(normalize-space(@value), 7, 2)) &lt; 1
                or $FIELD2_VALUE/number(substring(normalize-space(@value), 7, 2)) > 31
                or $FIELD2_VALUE/translate(@value, '012345678901', '') != ''"
                id="STE.IMM.02-2"> STE.IMM.02-2 - Immuniseerimise kuupäeva kontroll. Aja formaat (peab olema 'aaaakkpp') on vigane või on kuupäev täitmata! Vigase välja väärtus: <iso:value-of select="$FIELD2_VALUE/@value"/>
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']" role="K" id="STE.IMM.03">
			<iso:let name="FIELD1_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']"/>
			<iso:let name="FIELD2_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']/*:procedure/*:methodCode"/>

			<iso:report test="count($FIELD1_VALUE) != count($FIELD1_VALUE[child::*:procedure/*:methodCode])" id="STE.IMM.03-1"> STE.IMM.03-1 - Igas immuniseerimise andmeplokis peab olema antud vähemalt üks haigus, mille vastu immuniseeriti!
			</iso:report>

			<iso:report test="$FIELD2_VALUE/substring(@codeSystem, 1, 28) != '1.3.6.1.4.1.28284.6.2.1.278.'" id="STE.IMM.03-2"> STE.IMM.03-2 - Vale vaktsiinvälditava haiguse koodi OID (õige väärtus algab '1.3.6.1.4.1.28284.6.2.1.278')! Vigase välja OID: <iso:value-of select="$FIELD2_VALUE/substring(@codeSystem, 1, 28)"/>
			</iso:report>

			<iso:report test="count($FIELD2_VALUE) != count($FIELD2_VALUE[normalize-space(@code)])" id="STE.IMM.03-3"> STE.IMM.03-3 - Kohustulik on määrata vaktsiinvälditava haiguse kood. Kood puudub või on tühi!
			</iso:report>

			<iso:report test="count($FIELD2_VALUE) != count($FIELD2_VALUE[normalize-space(@displayName)])" id="STE.IMM.03-4"> STE.IMM.03-4 - Kohustulik on määrata vaktsiinvälditava haiguse nimetus. Nimetus puudub või on tühi!
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']" role="K" id="STE.IMM.04">
			<iso:let name="FIELD1_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']"/>
			<iso:let name="FIELD2_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']/*:procedure/*:entryRelationship/*:substanceAdministration/*:consumable/*:manufacturedProduct/*:manufacturedMaterial/*:name"/>

			<iso:report test="count($FIELD1_VALUE) != count($FIELD2_VALUE[normalize-space(text()) != ''])" id="STE.IMM.04-1"> STE.IMM.04-1 - Immuunpreparaadi nimetus on kohustuslik. Preparaadi nimetus puudub või on täitmata!
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']" role="K" id="STE.IMM.05">
			<iso:let name="FIELD1_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']"/>
			<iso:let name="FIELD2_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']/*:procedure/*:entryRelationship/*:substanceAdministration/*:consumable/*:manufacturedProduct/*:manufacturedMaterial/*:code"/>

			<iso:report test="count($FIELD1_VALUE) != count($FIELD2_VALUE)" id="STE.IMM.05-1"> STE.IMM.05-1 - Igas immuniseerimise andmeplokis peab olema antud üks toimaine. Toimeaine puudub!
			</iso:report>

			<iso:report test="$FIELD2_VALUE/@codeSystem != '2.16.840.1.113883.6.73'" id="STE.IMM.05-2"> STE.IMM.05-2 - Vale toimeaine koodi OID (õige väärtus algab '2.16.840.1.113883.6.73')! Vigase välja OID: <iso:value-of select="$FIELD2_VALUE/@codeSystem"/>
			</iso:report>

			<iso:report test="count($FIELD2_VALUE) != count($FIELD2_VALUE[normalize-space(@code) != ''])" id="STE.IMM.05-3"> STE.IMM.05-3 - Kohustuslik on määrata toimeaine ATC kood. Kood puudub või on tühi!
			</iso:report>

			<iso:report test="count($FIELD2_VALUE) != count($FIELD2_VALUE[normalize-space(@displayName) != ''])" id="STE.IMM.05-4"> STE.IMM.05-4 - Kohustuslik on määrata toimeaine nimetus. Nimetus puudub või on tühi!
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']" role="K" id="STE.IMM.06">
			<iso:let name="FIELD1_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']"/>
			<iso:let name="FIELD2_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']/*:procedure/*:entryRelationship/*:substanceAdministration/*:consumable/*:manufacturedProduct/*:manufacturedMaterial/*:lotNumberText"/>

			<iso:report test="count($FIELD1_VALUE) != count($FIELD2_VALUE[normalize-space(text()) != ''])" id="STE.IMM.06-1"> STE.IMM.06-1 - Immuunpreparaadi partii number on kohustuslik. Partii number puudub või on täitmata!
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']" role="K" id="STE.IMM.07">
			<iso:let name="FIELD1_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']"/>
			<iso:let name="FIELD2_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']/*:procedure/*:entryRelationship/*:substanceAdministration/*:doseQuantity/@value"/>
			<iso:let name="FIELD3_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']/*:procedure/*:entryRelationship/*:substanceAdministration/*:doseQuantity/@unit"/>

			<iso:report test="count($FIELD1_VALUE) != count($FIELD2_VALUE[normalize-space() != ''])" id="STE.IMM.07-1"> STE.IMM.07-1 - Manustatud annus on kohustuslik. Annus puudub või on täitmata!
			</iso:report>

			<iso:report test="count($FIELD1_VALUE) != count($FIELD3_VALUE[normalize-space() != ''])" id ="STE.IMM.07-2"> STE.IMM.07-2 - Määratud peab olema manustatud annuse ühik. Ühik puudub või on täitmata! 
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']" role="K" id="STE.IMM.08">
			<iso:let name="FIELD1_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']"/>
			<iso:let name="FIELD2_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']/*:procedure/*:entryRelationship/*:sequenceNumber/@value"/>

			<iso:report test="count($FIELD1_VALUE) != count($FIELD2_VALUE[normalize-space() != ''])" id="STE.IMM.08-1"> STE.IMM.08-1 - Immuunpreparaadi manustamise kordsus on kohustuslik. Kordsus puudub või on täitmata!
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']" role="K" id="STE.IMM.09">
			<iso:let name="FIELD1_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']"/>
			<iso:let name="FIELD2_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']/*:procedure/*:entryRelationship/*:procedure/*:code"/>

			<iso:report test="count($FIELD1_VALUE) != count($FIELD2_VALUE/@code)" id="STE.IMM.09-1"> STE.IMM.09-1 - Immuniseerimise staatuse mõistekood (SNOMED CT) on kohustuslik. Staatuse mõistekood puudub!
			</iso:report>

			<iso:report test="$FIELD2_VALUE[@code != '171279008' and @code != '171258008']" id="STE.IMM.09-2"> STE.IMM.09-2 - Immuniseerimise staatuse mõistekoodidena (SNOMED CT) on lubatud: 171279008 (järgmine kuupäev), 171258008 (lõpetatud). Kood vale või täitmata! Vigase välja väärtus: <iso:value-of select="$FIELD2_VALUE/@code"/>
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']/*:entry[*:procedure/*:code/@code='IMM']/*:procedure/*:entryRelationship/*:procedure" role="K" id="STE.IMM.10">
			<iso:let name="FIELD1_VALUE" value="./*:code/@code = '171279008'"/>
			<iso:let name="FIELD2_VALUE" value="./*:effectiveTime/normalize-space(@value)"/>
			<iso:let name="FIELD3_VALUE" value="./*:code/@code = '171258008'"/>
			<iso:let name="FIELD4_VALUE" value="./*:text[normalize-space(text()) != '']"/>

			<iso:report test="$FIELD1_VALUE and not($FIELD2_VALUE)" id="STE.IMM.10-1"> STE.IMM.10-1 - Kui immuniseerimise staatuse mõistekood (SNOMED CT) on '171279008 - järgmise immuniseerimise kuupäev', siis peab olema määratud järgmise immuniseerimise kuupäev. Kuupäev puudub või on täitmata!
			</iso:report>

			<iso:report
                test="$FIELD2_VALUE and (string-length($FIELD2_VALUE) &lt; 8
                or number(substring($FIELD2_VALUE, 1, 4)) &lt; 1
                or number(substring($FIELD2_VALUE, 5, 2)) &lt; 1
                or number(substring($FIELD2_VALUE, 5, 2)) > 12
                or number(substring($FIELD2_VALUE, 7, 2)) &lt; 1
                or number(substring($FIELD2_VALUE, 7, 2)) > 31
                or translate($FIELD2_VALUE, '012345678901', '') != '')"
                id="STE.IMM.10-2"> STE.IMM.10-2 - Järgmise immuniseerimise kuupäeva kontroll. Aja formaat on vigane või on kuupäev täitmata! Vigase välja väärtus: <iso:value-of select="$FIELD2_VALUE"/>
			</iso:report>

			<iso:report test="$FIELD3_VALUE and not($FIELD4_VALUE)" id="STE.IMM.10-3"> STE.IMM.10-3 - Kui immuniseerimise staatuse mõistekood (SNOMED CT) kood on '171258008 - immuniseerimine lõpetatud', siis peab olema sisestatud tekst immuniseerimise lõpetamise kohta. Vabatekstiväli puudub või on täitmata!
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']" role="K" id="STE.IMM.11">
			<iso:let name="FIELD1_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']"/>
			<iso:let name="FIELD2_VALUE" value="./*:entry[*:procedure/*:code/@code='IMM']/*:procedure/*:performer[*:modeCode/@code = 'IMM']"/>

			<iso:report test="count($FIELD1_VALUE) != count($FIELD2_VALUE)" id="STE.IMM.11-1"> STE.IMM.11-1 - Iga immuniseerimise andmeplokk peab sisaldama ühe immuniseerija andmeid (tervishoiutöötaja roll = 'IMM')!
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']/*:entry[*:procedure/*:code/@code='IMM']" role="K" id="STE.IMM.12">
			<iso:let name="FIELD1_VALUE" value="./*:procedure/*:performer[*:modeCode/@code = 'IMM']"/>
			<iso:let name="FIELD2_VALUE" value="./*:procedure/*:performer[*:modeCode/@code = 'IMM']/*:assignedEntity/*:assignedPerson/*:name"/>

			<iso:report test="count($FIELD1_VALUE) != count($FIELD2_VALUE[normalize-space(*:given/text()) != '' and normalize-space(*:family/text()) !='' ])" id="STE.IMM.12-1"> STE.IMM.12-1 - Immuniseerija andmetes on immuniseerija ees- ja perekonnanimi kohustuslikud!
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']/*:entry[*:procedure/*:code/@code='IMM']/*:procedure/*:performer[*:modeCode/@code='IMM']/*:assignedEntity/*:id" role="K" id="STE.IMM.13">
			<iso:let name="FIELD1_VALUE" value="./@extension"/>
			<iso:let name="FIELD1_VALUE_OID" value="./@root"/>

			<iso:report test="not(matches(substring($FIELD1_VALUE,1,1), '^[a-zA-Z]$'))
                or not(matches(substring($FIELD1_VALUE,2,6), '^[0-9]+$'))
                or string-length($FIELD1_VALUE) != 6"
                id="STE.IMM.13-1"> STE.IMM.13-1 - Immuniseerija tervishoiutöötaja kood puudub või on formaat vale (peab olema täht + 5 numbrit)! Vigase välja väärtus: <iso:value-of select="$FIELD1_VALUE"/>. 
			</iso:report>

			<iso:report
                test="$FIELD1_VALUE_OID != '1.3.6.1.4.1.28284.6.2.4.9' or not($FIELD1_VALUE_OID)" id="STE.IMM.13-2"> STE.IMM.13-2 - Immuniseerija tervishoiutöötaja koodi OID puudub või on väärtus vale. OID peab olema "1.3.6.1.4.1.28284.6.2.4.9"! Vigase välja OID: <iso:value-of select="$FIELD1_VALUE_OID"/>
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']/*:entry[*:procedure/*:code/@code='IMM']/*:procedure/*:performer[*:modeCode/@code='IMM']/*:assignedEntity" role="K" id="STE.IMM.14">
			<iso:let name="FIELD1_VALUE" value="./*:asLicencedEntity/*:id"/>
			<iso:let name="FIELD2_VALUE" value="./*:asLicencedEntity/*:id/@extension"/>
			<iso:let name="FIELD2_VALUE_OID" value="./*:asLicencedEntity/*:id/@root"/>

			<iso:assert test="$FIELD1_VALUE" id="STE.IMM.14-1"> STE.IMM.14-1 - Immuniseerija eriala on nõutav. Väli puudub! 
			</iso:assert>

			<iso:report test="$FIELD1_VALUE
                and (not(matches(substring($FIELD2_VALUE,1,1), '^[a-zA-Z]$'))
                or not(matches(substring($FIELD2_VALUE,2,4), '^[0-9]+$'))
                or string-length($FIELD2_VALUE) != 4)"
                id="STE.IMM.14-2"> STE.IMM.14-2 - Immuniseerija eriala kood on vigane (peab olema täht + 3 numbrit)! Vigase välja väärtus: <iso:value-of select="$FIELD2_VALUE"/>. 
			</iso:report>

			<iso:report test="$FIELD1_VALUE and substring($FIELD2_VALUE_OID, 1, 26) != '1.3.6.1.4.1.28284.6.2.1.4.'" id="STE.IMM.14-3"> STE.IMM.14-3 - Immuniseerija eriala koodi OID-i väärtus on vigane (õige väärtus algab '1.3.6.1.4.1.28284.6.2.1.4')! Vigase välja OID: <iso:value-of select="$FIELD2_VALUE_OID"/>
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']/*:entry[*:procedure/*:code/@code='IMM']/*:procedure" role="K" id="STE.IMM.15">
			<iso:let name="FIELD1_VALUE" value="./*:entryRelationship/*:observation[*:interpretationCode/@code='IMMEFF']"/>
			<iso:let name="FIELD2_VALUE" value="./*:entryRelationship/*:observation[*:interpretationCode/@code='IMMEFF']/*:effectiveTime"/>

			<iso:report test="count($FIELD1_VALUE) != count($FIELD2_VALUE)" id="STE.IMM.15-1"> STE.IMM.15-1 - Kõrvalnähtude andmeplokk peab sisaldama ühte kõrvalnähu ilmnemise kuupäeva!
			</iso:report>

			<iso:report
                test="$FIELD2_VALUE/string-length(@value) &lt; 8
                or $FIELD2_VALUE/number(substring(normalize-space(@value), 1, 4)) &lt; 1
                or $FIELD2_VALUE/number(substring(normalize-space(@value), 5, 2)) &lt; 1
                or $FIELD2_VALUE/number(substring(normalize-space(@value), 5, 2)) > 12
                or $FIELD2_VALUE/number(substring(normalize-space(@value), 7, 2)) &lt; 1
                or $FIELD2_VALUE/number(substring(normalize-space(@value), 7, 2)) > 31
                or $FIELD2_VALUE/translate(@value, '012345678901', '') != ''"
                id="STE.IMM.15-2">  STE.IMM.15-2 - Kõrvalnähu ilmnemise kuupäeva kontroll. Aja formaat on vigane või kuupäev täitmata! Vigase välja väärtus: <iso:value-of select="$FIELD2_VALUE/@value"/>
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']/*:entry[*:procedure/*:code/@code='IMM']/*:procedure" role="K" id="STE.IMM.16">
			<iso:let name="FIELD1_VALUE" value="./*:entryRelationship/*:observation[*:interpretationCode/@code='IMMEFF']"/>
			<iso:let name="FIELD2_VALUE" value="./*:entryRelationship/*:observation[*:interpretationCode/@code='IMMEFF']/*:value"/>

			<iso:report test="count($FIELD1_VALUE) != count($FIELD1_VALUE[child::*:value])" id="STE.IMM.16-1"> STE.IMM.16-1 - Igas kõrvalnähtude andmeplokis peab olema antud vähemalt üks kõrvalnäht!
			</iso:report>

			<iso:report test="$FIELD2_VALUE/substring(@codeSystem, 1, 27) != '1.3.6.1.4.1.28284.6.2.1.13.'" id="STE.IMM.16-2"> STE.IMM.16-2 - Kõrvalnähu koodi OID-i kontroll. Vale või tühi OID (õige väärtus algab '1.3.6.1.4.1.28284.6.2.1.13')! Vigase välja OID:<iso:value-of select="$FIELD2_VALUE/@codeSystem"/>
			</iso:report>

			<iso:report test="count($FIELD2_VALUE) != count($FIELD2_VALUE[normalize-space(@code)])" id="STE.IMM.16-3"> STE.IMM.16-3 - Kohustuslik on määrata immuniseerimise kõrvalnähu kood. Kood puudub või on tühi!
			</iso:report>

			<iso:report test="count($FIELD2_VALUE) != count($FIELD2_VALUE[normalize-space(@displayName)])" id="STE.IMM.16-4"> STE.IMM.16-4 - Kohustuslik on määrata immuniseerimise kõrvalnähu nimetus. Nimetus puudub või on tühi!
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']/*:entry[*:procedure/*:code/@code='IMM']/*:procedure" role="K" id="STE.IMM.17">
			<iso:let name="FIELD1_VALUE" value="./*:entryRelationship/*:observation[*:interpretationCode/@code='IMMEFF']"/>
			<iso:let name="FIELD2_VALUE" value="./*:entryRelationship/*:observation[*:interpretationCode/@code='IMMEFF']/*:performer[*:modeCode/@code='EFF']"/>

			<iso:report test="count($FIELD1_VALUE) != count($FIELD2_VALUE)" id="STE.IMM.17-1"> STE.IMM.17-1 - Iga kõrvalnähtude andmeplokk peab sisaldama ühe kõrvalnähu diagnoosija andmeid (tervishoiutöötaja roll = 'EFF')!
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']/*:entry[*:procedure/*:code/@code='IMM']/*:procedure" role="K" id="STE.IMM.18">
			<iso:let name="FIELD1_VALUE" value="./*:entryRelationship/*:observation[*:interpretationCode/@code='IMMEFF']/*:performer[*:modeCode/@code = 'EFF']"/>
			<iso:let name="FIELD2_VALUE" value="./*:entryRelationship/*:observation[*:interpretationCode/@code='IMMEFF']/*:performer[*:modeCode/@code = 'EFF']/*:assignedEntity/*:assignedPerson/*:name"/>

			<iso:report test="count($FIELD1_VALUE) != count($FIELD2_VALUE[normalize-space(*:given/text()) != '' and normalize-space(*:family/text()) !='' ])" id="STE.IMM.18-1"> STE.IMM.18-1 - Immuniseerimise kõrvalnähu diagnoosija andmetes on diagnoosija ees- ja perekonnanimi kohustuslikud!
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']/*:entry[*:procedure/*:code/@code='IMM']/*:procedure/*:entryRelationship/*:observation[*:interpretationCode/@code='IMMEFF']/*:performer[*:modeCode/@code='EFF']/*:assignedEntity/*:id" role="K" id="STE.IMM.19">
			<iso:let name="FIELD1_VALUE" value="./@extension"/>
			<iso:let name="FIELD1_VALUE_OID" value="./@root"/>

			<iso:report test="not(matches(substring($FIELD1_VALUE,1,1), '^[a-zA-Z]$'))
                or not(matches(substring($FIELD1_VALUE,2,6), '^[0-9]+$'))
                or string-length($FIELD1_VALUE) != 6"
                id="STE.IMM.19-1"> STE.IMM.19-1 - Kõrvalnähu diagnoosija tervishoiutöötaja kood puudub või on formaat vale (peab olema täht + 5 numbrit)! Vigase välja väärtus: <iso:value-of select="$FIELD1_VALUE"/>. 
			</iso:report>

			<iso:report
                test="$FIELD1_VALUE_OID != '1.3.6.1.4.1.28284.6.2.4.9' or not($FIELD1_VALUE_OID)" id="STE.IMM.19-2"> STE.IMM.19-2 - Kõrvalnähu diagnoosija tervishoiutöötaja koodi OID puudub või on väärtus vale. OID peab olema "1.3.6.1.4.1.28284.6.2.4.9"! Vigase välja väärtus: <iso:value-of select="$FIELD1_VALUE"/>. Vigase välja OID: <iso:value-of select="$FIELD1_VALUE_OID"/>
			</iso:report>
		</iso:rule>
	</iso:pattern>

	<iso:pattern>
		<iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='IMM']/*:entry[*:procedure/*:code/@code='IMM']/*:procedure/*:entryRelationship/*:observation[*:interpretationCode/@code='IMMEFF']/*:performer[*:modeCode/@code='EFF']/*:assignedEntity" role="K" id="STE.IMM.20">
			<iso:let name="FIELD1_VALUE" value="./*:asLicencedEntity/*:id"/>
			<iso:let name="FIELD2_VALUE" value="./*:asLicencedEntity/*:id/@extension"/>
			<iso:let name="FIELD2_VALUE_OID" value="./*:asLicencedEntity/*:id/@root"/>

			<iso:assert test="$FIELD1_VALUE" id="STE.IMM.20-1"> STE.IMM.20-1 - Kõrvalnähu diagnoosija eriala on nõutav. Väli puudub! 
			</iso:assert>

			<iso:report test="$FIELD1_VALUE 
                and (not(matches(substring($FIELD2_VALUE,1,1), '^[a-zA-Z]$'))
                or not(matches(substring($FIELD2_VALUE,2,4), '^[0-9]+$'))
                or string-length($FIELD2_VALUE) != 4)" id="STE.IMM.20-2"> STE.IMM.20-2 - Kõrvalnähu diagnoosija eriala kood on vigane (peab olema täht + 3 numbrit)! Vigase välja väärtus: <iso:value-of select="$FIELD2_VALUE"/>. Vigase välja OID: <iso:value-of select="$FIELD2_VALUE_OID"/>
			</iso:report>

			<iso:report test="$FIELD1_VALUE and substring($FIELD2_VALUE_OID, 1, 26) != '1.3.6.1.4.1.28284.6.2.1.4.'" id="STE.IMM.20-3"> STE.IMM.20-3 - Kõrvalnähu diagnoosija eriala koodi OID-i väärtus on vigane (õige väärtus algab '1.3.6.1.4.1.28284.6.2.1.4')! Vigase välja OID: <iso:value-of select="$FIELD2_VALUE_OID"/>
			</iso:report>
		</iso:rule>
	</iso:pattern>
	
	    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code = 'KOLO']/*:entry/*:procedure" role="K" id="KOL.01">
            <iso:let name="FIELD1_VALUE_OID" value="./*:code/substring(@codeSystem,1,26)='1.3.6.1.4.1.28284.6.2.1.6.'"/>
            <iso:let name="FIELD2_VALUE" value="./*:code/@code"/>
            <iso:let name="FIELD3_VALUE" value="./*:code/@displayName"/>

            <iso:assert test="$FIELD1_VALUE_OID" id="KOL.01-1"> KOL.01-1 - Koloskoopia uuringu puhul on kohustuslik määrata uuringu kood ja nimetus Tervisekassa tervishoiuteenuste hinnakirja (OID: 1.3.6.1.4.1.28284.6.2.1.6) alusel. Uuringu andmed või korrektne OID puuduvad!
            </iso:assert>
            
            <iso:report test="$FIELD1_VALUE_OID and not (normalize-space($FIELD2_VALUE))" id="KOL.01-2"> KOL.01-2 - Koloskoopia uuringu puhul on kohustuslik määrata uuringu kood Tervisekassa tervishoiuteenuste hinnakirja alusel. Kood puudub!
            </iso:report>
            
            <iso:report test="$FIELD1_VALUE_OID and not(normalize-space($FIELD3_VALUE))" id="KOL.01-3"> KOL.01-3 - Koloskoopia uuringu puhul on kohustuslik määrata uuringu nimetus Tervisekassa tervishoiuteenuste hinnakirja alusel. Nimetus puudub!
            </iso:report>

        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure" role="K" id="KOL.02">
            <iso:let name="FIELD1_VALUE" value="./*:effectiveTime/@value"/>
            
            <iso:assert test="$FIELD1_VALUE" id="KOL.02-1"> KOL.02-1 - Koloskoopia uuringu sektsioonis peab olema määratud koloskoopia uuringu teostamise aeg. Kuupäev puudub!
            </iso:assert>
            
            <iso:report test="$FIELD1_VALUE and (
                string-length($FIELD1_VALUE) &lt; 12
                or number(substring(normalize-space($FIELD1_VALUE), 1, 4)) &lt; 1
                or number(substring(normalize-space($FIELD1_VALUE), 5, 2)) &lt; 1
                or number(substring(normalize-space($FIELD1_VALUE), 5, 2)) > 12
                or number(substring(normalize-space($FIELD1_VALUE), 7, 2)) &lt; 1
                or number(substring(normalize-space($FIELD1_VALUE), 7, 2)) > 31
                or number(substring(normalize-space($FIELD1_VALUE), 9, 2)) &lt; 0
                or number(substring(normalize-space($FIELD1_VALUE), 9, 2)) > 23
                or number(substring(normalize-space($FIELD1_VALUE), 11, 2)) &lt; 0
                or number(substring(normalize-space($FIELD1_VALUE), 11, 2)) > 59
                or (string-length($FIELD1_VALUE) > 12 and (
                    number(substring(normalize-space($FIELD1_VALUE), 13, 2)) &lt; 0
                    or number(substring(normalize-space($FIELD1_VALUE), 13, 2)) > 59))
                or translate($FIELD1_VALUE, '012345678901', '') != '')" id="KOL.02-2"> KOL.02-2 - Koloskoopia uuringu teostamise aeg peab olema määratud vähemalt minuti täpsusega ja vastama formaadile 'aaaakkppttmmss'. Vigase välja väärtus: <iso:value-of select="$FIELD1_VALUE"/>
            </iso:report>
        
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='416237000' or *:code/@code='394908001']" role="K" id="KOL.03">
            <iso:let name="FIELD1_VALUE_OID" value="./*:value/substring(@codeSystem,1,28)='1.3.6.1.4.1.28284.6.2.1.284.'"/>
            <iso:let name="FIELD2_VALUE" value="./*:value/@code"/>
            <iso:let name="FIELD3_VALUE" value="./*:value/@displayName"/>
            
            <iso:assert test="$FIELD1_VALUE_OID" id="KOL.03-1"> KOL.03-1 - Teostamata koloskoopia puhul on kohustuslik määrata uuringu ära jäämise või katkemise põhjus loendi 'Teostamata koloskoopia põhjus' (OID: 1.3.6.1.4.1.28284.6.2.1.284) alusel. OID puudub või on vigane.
            </iso:assert>
            
            <iso:report test="$FIELD1_VALUE_OID and not(normalize-space($FIELD2_VALUE))" id="KOL.03-2"> KOL.03-2 - Teostamata koloskoopia puhul on kohustuslik määrata uuringu ära jäämise või katkemise põhjus. Kood puudub!
            </iso:report>
                        
            <iso:report test="$FIELD1_VALUE_OID and not(normalize-space($FIELD3_VALUE))" id="KOL.03-3"> KOL.03-3 - Teostamata koloskoopia puhul on kohustuslik määrata uuringu ära jäämise või katkemise põhjus. Nimetus puudub!
            </iso:report>
            
        </iso:rule>
    </iso:pattern>
    
   <iso:pattern>
       <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation" role="K" id="KOL.04">
           <iso:let name="FIELD1_VALUE" value="./*:code/@code='116224001'"/>
           <iso:let name="FIELD2_VALUE" value="./*:code[@code='116224001']/*:qualifier[*:name/@code='276218009' and *:value/@code='73761001']"/>
           
           <iso:report test="$FIELD1_VALUE and not($FIELD2_VALUE)" id="KOL.04-1"> KOL.04-1 - Kui on antud tüsistuse andmeplokk SNOMED koodiga 116224001 - 'Protseduuri tüsistus', siis peavad olema lisatud ka kaks täpsustavat SNOMED koodi (276218009 - 'Protseduuri tüüp', 73761001 - 'Koloskoopia') qualifier elementides.
           </iso:report>
           
       </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='116224001']" role="K" id="KOL.05-01">
            <iso:let name="FIELD1_VALUE_OID" value="./*:value/substring(@codeSystem,1,28)"/>
            <iso:let name="FIELD1_VALUE" value="./*:value/@codeSystem"/>
            
            <iso:report test="not($FIELD1_VALUE) or $FIELD1_VALUE_OID != '1.3.6.1.4.1.28284.6.2.1.290.'" id="KOL.05-01-1"> KOL.05-01-1 - Koloskoopia uuringu tüsistuse andmeplokis on kohustuslik määrata tüsistuse kood ja nimetus loendi 'Koloskoopia uuringu tüsistused' (OID: 1.3.6.1.4.1.28284.6.2.1.290) alusel. Tüsistuse andmed või korrektne OID puuduvad!
            </iso:report>
            
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='116224001']/*:value[substring(@codeSystem,1,28)='1.3.6.1.4.1.28284.6.2.1.290.']" role="K" id="KOL.05-02">
            <iso:let name="FIELD1_VALUE" value="./@code"/>
            <iso:let name="FIELD2_VALUE" value="./@displayName"/>
            
            <iso:assert test="normalize-space($FIELD1_VALUE)" id="KOL.05-02-1"> KOL.05-02-1 - Koloskoopia uuringu tüsistuse puhul on kohustuslik määrata tüsistuse kood. Kood puudub!
            </iso:assert>
           
            <iso:assert test="normalize-space($FIELD2_VALUE)" id="KOL.05-02-2"> KOL.05-02-2 - Koloskoopia uuringu tüsistuse puhul on kohustuslik määrata tüsistuse nimetus. Nimetus puudub!
            </iso:assert>
            
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC_QUAL_INDIC']" role="K" id="KOL.06">
            <iso:let name="FIELD1_VALUE" value="./*:entryRelationship[*:observation/*:code/@code='REACH_CECUM']"/>
            
            <iso:assert test="$FIELD1_VALUE" id="KOL.06-1"> KOL.06-1 - Kui on olemas koloskoopia teostamise sektsioon koodiga 'PROC_QUAL_INDIC', siis peab olema ka umbsoolde jõudmise alamsektsioon koodiga 'REACH_CECUM'. Sektsioon puudub või on kood vale!
            </iso:assert>
            
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC_QUAL_INDIC']/*:entryRelationship/*:observation[*:code/@code='REACH_CECUM']" role="K" id="KOL.07">
            <iso:let name="FIELD1_VALUE" value="./@negationInd"/>
            
            <iso:assert test="normalize-space($FIELD1_VALUE)" id="KOL.07-1"> KOL.07-1 - Kui on olemas umbsoolde jõudmise andmeplokk koodiga 'REACH_CECUM', siis peab olema esitatud ka umbsoolde jõudmise tõeväärtus. Tõeväärtus puudub!
            </iso:assert>
            
        </iso:rule>        
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC_QUAL_INDIC']" role="K" id="KOL.08">
            <iso:let name="FIELD1_VALUE" value="./*:entryRelationship[*:observation/*:code/@code='473205007']"/>
            
            <iso:assert test="$FIELD1_VALUE" id="KOL.08-1"> KOL.08-1 - Kui on olemas koloskoopia teostamise sektsioon koodiga 'PROC_QUAL_INDIC', siis peab olema ka soole ettevalmistuse kvaliteedi alamsektsioon SNOMED CT mõistekoodiga '473205007'. Sektsioon puudub või on kood vale!
            </iso:assert>
            
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC_QUAL_INDIC']/*:entryRelationship/*:observation[*:code/@code='473205007']" role="K" id="KOL.09">
            <iso:let name="FIELD1_VALUE_OID" value="./*:value/substring(@codeSystem,1,28)='1.3.6.1.4.1.28284.6.2.1.285.'"/>
            <iso:let name="FIELD2_VALUE" value="./*:value/@code"/>
            <iso:let name="FIELD3_VALUE" value="./*:value/@displayName"/>
            
            <iso:assert test="$FIELD1_VALUE_OID" id="KOL.09-1"> KOL.09-1 - Soole ettevalmistuse kvaliteedi andmeplokis on kohustuslik määrata soole ettevalmistus loendi 'Soole ettevalmistus' (OID: 1.3.6.1.4.1.28284.6.2.1.285) alusel. OID puudub või on vigane.
            </iso:assert>
            
            <iso:report test="$FIELD1_VALUE_OID and not(normalize-space($FIELD2_VALUE))" id="KOL.09-2"> KOL.09-2 - Soole ettevalmistuse kvaliteedi andmeplokis on kohustuslik määrata soole ettevalmistuse kood. Kood puudub!
            </iso:report>
            
            <iso:report test="$FIELD1_VALUE_OID and not(normalize-space($FIELD3_VALUE))" id="KOL.09-3"> KOL.09-3 - Soole ettevalmistuse kvaliteedi andmeplokis on kohustuslik määrata soole ettevalmistuse nimetus. Nimetus puudub!
            </iso:report>
            
        </iso:rule>        
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC_QUAL_INDIC']" role="K" id="KOL.10">
            <iso:let name="FIELD1_VALUE" value="./*:entryRelationship[*:observation/*:code/@code='REM_OF_COLO']"/>
            
            <iso:assert test="$FIELD1_VALUE" id="KOL.10-1"> KOL.10-1 - Kui on olemas koloskoopia teostamise sektsioon koodiga 'PROC_QUAL_INDIC', siis peab olema ka koloskoobi välja toomise aja alamsektsioon koodiga 'REM_OF_COLO'. Sektsioon puudub või on kood vale!
            </iso:assert>
            
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC_QUAL_INDIC']/*:entryRelationship/*:observation[*:code/@code='REM_OF_COLO']" role="K" id="KOL.11">
            <iso:let name="FIELD1_VALUE" value="./*:value/@value"/>
            <iso:let name="FIELD2_VALUE" value="./*:value/@unit"/>
            
            <iso:assert test="normalize-space($FIELD1_VALUE)" id="KOL.11-1"> KOL.11-1 - Kui on olemas koloskoobi välja toomise andmeplokk koodiga 'REM_OF_COLO', siis peab olema antud ka koloskoobi väljatoomise aeg minutites. Aeg puudub!
            </iso:assert>
            
            <iso:report test="$FIELD1_VALUE and lower-case($FIELD2_VALUE) != 'min'" id="KOL.11-2"> KOL.11-2 - Koloskoobi välja toomise aja ühik peab olema minut ('min'). Ühik puudub või on ebakorrektne! Vigase välja väärtus: <iso:value-of select="$FIELD2_VALUE"/>
            </iso:report>
            
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC']" role="K" id="KOL.12">
            <iso:let name="FIELD1_VALUE_OID" value="./*:value/substring(@codeSystem,1,28)='1.3.6.1.4.1.28284.6.2.1.286.'"/>
            <iso:let name="FIELD2_VALUE" value="./*:value/@code"/>
            <iso:let name="FIELD3_VALUE" value="./*:value/@displayName"/>
            
            <iso:assert test="$FIELD1_VALUE_OID" id="KOL.12-1"> KOL.12-1 - Koloskoopia uuringu tulemuse puhul on kohustuslik määrata uuringu leid loendi 'Koloskoopia uuringu leid' (OID: 1.3.6.1.4.1.28284.6.2.1.286) alusel. OID puudub või on vigane!
            </iso:assert>
            
            <iso:report test="$FIELD1_VALUE_OID and not(normalize-space($FIELD2_VALUE))" id="KOL.12-2"> KOL.12-2 - Koloskoopia uuringu tulemuse puhul on kohustuslik määrata uuringu leid. Kood puudub! 
            </iso:report>
            
            <iso:report test="$FIELD1_VALUE_OID and not(normalize-space($FIELD3_VALUE))" id="KOL.12-3"> KOL.12-3 - Koloskoopia uuringu tulemuse puhul on kohustuslik määrata uuringu leid. Nimetus puudub!
            </iso:report>
            
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC']" role="K" id="KOL.13">
            <iso:let name="FIELD1_VALUE_OID" value="./*:targetSiteCode[@*]"/>
            <iso:let name="FIELD2_VALUE" value="./*:targetSiteCode/@code"/>
            <iso:let name="FIELD3_VALUE" value="./*:targetSiteCode/@displayName"/>
            
            <iso:report test="$FIELD1_VALUE_OID and substring($FIELD1_VALUE_OID/@codeSystem,1,28) != '1.3.6.1.4.1.28284.6.2.1.274.'" id="KOL.13-1"> KOL.13-1 - Kui koloskoopia uuringu juures on määratud mitte-vabatekstiline leiu paige, siis peab paige olema määratud loendi 'Proovimaterjali uuringu paige' (OID: 1.3.6.1.4.1.28284.6.2.1.274) alusel. Puudub leiu paikme korrektne OID! Vigase välja OID: <iso:value-of select="substring($FIELD1_VALUE_OID/@codeSystem,1,28)"/>
            </iso:report>
            
            <iso:report test="substring($FIELD1_VALUE_OID/@codeSystem,1,28) = '1.3.6.1.4.1.28284.6.2.1.274.' and not(normalize-space($FIELD2_VALUE))" id="KOL.13-2"> KOL.13-2 - Koloskoopia uuringu leiu paikme puhul on kohustuslik määrata paikme kood. Kood puudub!
            </iso:report>
            
            <iso:report test="substring($FIELD1_VALUE_OID/@codeSystem,1,28) = '1.3.6.1.4.1.28284.6.2.1.274.' and not(normalize-space($FIELD3_VALUE))" id="KOL.13-3"> KOL.13-3 - Koloskoopia uuringu leiu paikme puhul on kohustuslik määrata paikme nimetus. Nimetus puudub!
            </iso:report>
            
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC']/*:entryRelationship/*:act[*:code/@code='168395004']" role="K" id="KOL.14">
            <iso:let name="FIELD1_VALUE" value="./@negationInd"/>
            
            <iso:assert test="normalize-space($FIELD1_VALUE)" id="KOL.14-1"> KOL.14-1 - Kui on olemas histoloogia tellimuse andmeplokk SNOMED CT mõistekoodiga '168395004', siis peab olema esitatud ka histoloogia tellimuse tõeväärtus. Tõeväärtus puudub!
            </iso:assert>
            
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC']" role="K" id="KOL.15">
            <iso:let name="FIELD1_VALUE" value="./*:value/@code"/>
            <iso:let name="FIELD2_VALUE" value="./*:entryRelationship[*:observation/*:code/@code='41329004']"/>
            
            <iso:report test="$FIELD1_VALUE = 'D' and not($FIELD2_VALUE)" id="KOL.15-1"> KOL.15-1 - Kui uuringu leiuks oli polüüp (kood: 'D'), siis on kohustuslik anda polüübi andmed. Sektsioon puudub!
            </iso:report>
            
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC']/*:entryRelationship/*:observation[*:code/@code='41329004']" role="K" id="KOL.16">
            <iso:let name="FIELD1_VALUE_OID" value="./*:value/substring(@codeSystem,1,28)='1.3.6.1.4.1.28284.6.2.1.288.'"/>
            <iso:let name="FIELD2_VALUE" value="./*:value/@code"/>
            <iso:let name="FIELD3_VALUE" value="./*:value/@displayName"/>
            
            <iso:assert test="$FIELD1_VALUE_OID" id="KOL.16-1"> KOL.16-1 - Sektsioonis polüüp on kohustuslik määrata polüübi koe endoskoopiline hinnang loendi 'Polüübi koe hinnang' (OID: 1.3.6.1.4.1.28284.6.2.1.288)  alusel. Polüübi koe endoskoopilise hinnangu andmed või korrektne OID puuduvad!
            </iso:assert>
            
            <iso:report test="$FIELD1_VALUE_OID and not (normalize-space($FIELD2_VALUE))" id="KOL.16-2"> KOL.16-2 - Polüübi koe endoskoopilise hinnangu puhul on kohustuslik määrata polüübi koe hinnangu kood. Kood puudub!
            </iso:report>
            
            <iso:report test="$FIELD1_VALUE_OID and not(normalize-space($FIELD3_VALUE))" id="KOL.16-3"> KOL.16-3 - Polüübi koe endoskoopilise hinnangu puhul on kohustuslik määrata polüübi koe hinnangu nimetus. Nimetus puudub!
            </iso:report>
            
        </iso:rule>        
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC']/*:entryRelationship/*:observation[*:code/@code='41329004']" role="K" id="KOL.17">
            <iso:let name="FIELD1_VALUE" value="./*:entryRelationship[*:observation/*:code/@code='300842002']"/>
            
            <iso:assert test="$FIELD1_VALUE" id="KOL.17-1"> KOL.17-1 - Kui on olemas sektsioon polüüp SNOMED CT mõistekoodiga '41329004', siis peab olema antud ka polüübi kuju alamsektsioon koodiga '300842002'. Sektsioon puudub või on kood vale!
            </iso:assert>
            
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC']/*:entryRelationship/*:observation[*:code/@code='41329004']/*:entryRelationship/*:observation[*:code/@code='300842002']" role="K" id="KOL.18">
            <iso:let name="FIELD1_VALUE_OID" value="./*:value/substring(@codeSystem,1,28)='1.3.6.1.4.1.28284.6.2.1.287.'"/>
            <iso:let name="FIELD2_VALUE" value="./*:value/@code"/>
            <iso:let name="FIELD3_VALUE" value="./*:value/@displayName"/>
            
            <iso:assert test="$FIELD1_VALUE_OID" id="KOL.18-1"> KOL.18-1 - Polüübi kuju andmeplokis on kohustuslik määrata kuju loendi 'Polüübi kuju' (OID: 1.3.6.1.4.1.28284.6.2.1.287) alusel. OID puudub või on vigane!
            </iso:assert>
            
            <iso:report test="$FIELD1_VALUE_OID and not (normalize-space($FIELD2_VALUE))" id="KOL.18-2"> KOL.18-2 - Polüübi kuju andmeplokis on kohustuslik määrata polüübi kuju kood. Kood puudub!
            </iso:report>
            
            <iso:report test="$FIELD1_VALUE_OID and not(normalize-space($FIELD3_VALUE))" id="KOL.18-3"> KOL.18-3 - Polüübi kuju andmeplokis on kohustuslik määrata polüübi kuju nimetus. Nimetus puudub!
            </iso:report>
            
        </iso:rule>        
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC']/*:entryRelationship/*:observation[*:code/@code='41329004']" role="K" id="KOL.19">
            <iso:let name="FIELD1_VALUE" value="./*:entryRelationship[*:observation/*:code/@code='372258008']"/>
            
            <iso:assert test="$FIELD1_VALUE" id="KOL.19-1"> KOL.19-1 - Kui on olemas sektsioon polüüp SNOMED CT mõistekoodiga '41329004', siis peab olema antud ka polüübi suuruse alamsektsioon koodiga '372258008'. Sektsioon puudub või kood vale!
            </iso:assert>
            
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC']/*:entryRelationship/*:observation[*:code/@code='41329004']/*:entryRelationship/*:observation[*:code/@code='372258008']" role="K" id="KOL.20">
            <iso:let name="FIELD1_VALUE" value="./*:value/@value"/>
            <iso:let name="FIELD2_VALUE" value="./*:value/@unit"/>
            
            <iso:assert test="normalize-space($FIELD1_VALUE)" id="KOL.20-1"> KOL.20-1 - Kui on olemas polüübi suuruse andmeplokk SNOMED CT mõistekoodiga '372258008', siis peab olema antud ka polüübi suurus millimeetrites. Polüübi suurus puudub!
            </iso:assert>
            
            <iso:report test="$FIELD1_VALUE and lower-case($FIELD2_VALUE) != 'mm'" id="KOL.20-2"> KOL.20-2 - Polüübi suuruse ühik peab olema millimeeter ('mm'). Ühik puudub või on ebakorrektne! Vigase välja väärtus: <iso:value-of select="$FIELD2_VALUE"/>
            </iso:report>
 
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC']/*:entryRelationship/*:observation[*:code/@code='41329004']" role="K" id="KOL.21">
            <iso:let name="FIELD1_VALUE" value="./*:entryRelationship[*:procedure/*:code/@code='82035006']"/>
            
            <iso:assert test="$FIELD1_VALUE" id="KOL.21-1"> KOL.21-1 - Kui on olemas sektsioon polüüp SNOMED CT mõistekoodiga '41329004', siis peab olema antud ka polüübi eemaldamise alamsektsioon koodiga '82035006'. Sektsioon puudub või on kood vale!
            </iso:assert>
            
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:entryRelationship/*:observation[*:code/@code='PROC']/*:entryRelationship/*:observation[*:code/@code='41329004']/*:entryRelationship/*:procedure[*:code/@code='82035006']" role="K" id="KOL.22">
            <iso:let name="FIELD1_VALUE_OID" value="./*:methodCode/substring(@codeSystem,1,28)='1.3.6.1.4.1.28284.6.2.1.289.'"/>
            <iso:let name="FIELD2_VALUE" value="./*:methodCode/@code"/>
            <iso:let name="FIELD3_VALUE" value="./*:methodCode/@displayName"/>
            
            <iso:assert test="$FIELD1_VALUE_OID" id="KOL.22-1"> KOL.22-1 - Polüübi eemaldamise andmeplokis on kohustuslik määrata polüübi eemaldamise täielikkus loendi 'Polüübi eemaldamise täielikkus'(OID: 1.3.6.1.4.1.28284.6.2.1.289) alusel. OID puudub või on vigane!
            </iso:assert>
            
            <iso:report test="$FIELD1_VALUE_OID and not(normalize-space($FIELD2_VALUE))" id="KOL.22-2"> KOL.22-2 - Polüübi eemaldamise andmeplokis on kohustuslik määrata polüübi eemaldamise täielikkuse kood. Kood puudub!
            </iso:report>
            
            <iso:report test="$FIELD1_VALUE_OID and not(normalize-space($FIELD3_VALUE))" id="KOL.22-3"> KOL.22-3 - Polüübi eemaldamise andmeplokis on kohustuslik määrata polüübi eemaldamise täielikkuse nimetus. Nimetus puudub!
            </iso:report>
            
        </iso:rule>        
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:performer[*:modeCode/@code='PROC']" role="K" id="KOL.23">
            <iso:let name="FIELD1_VALUE" value="./*:assignedEntity/*:id[@root='1.3.6.1.4.1.28284.6.2.4.9']/@extension"/>
            
            <iso:assert test="$FIELD1_VALUE" id="KOL.23-1"> KOL.23-1 - Koloskoopia teostaja andmeplokis on kohustuslik määrata toimingu teostaja tervishoiutöötaja kood (OID: 1.3.6.1.4.1.28284.6.2.4.9). Kood või korrektne OID puuduvad! 
            </iso:assert>
            
            <iso:report test="$FIELD1_VALUE and (not(matches(substring($FIELD1_VALUE,1,1), '^[a-zA-Z]$'))
                or not(matches(substring($FIELD1_VALUE,2,6), '^[0-9]+$'))
                or string-length($FIELD1_VALUE) != 6)"
                id="KOL.23-2"> KOL.23-2 - Koloskoopia teostaja tervishoiutöötaja koodi formaat on vale (peab olema täht + 5 numbrit)! Vigase välja väärtus: <iso:value-of select="$FIELD1_VALUE"/>.
            </iso:report>
            
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:performer[*:modeCode/@code='PROC']" role="K" id="KOL.24">
            <iso:let name="FIELD1_VALUE" value="./*:assignedEntity/*:assignedPerson/*:name"/>
            
            <iso:assert test="$FIELD1_VALUE[normalize-space(*:given/text()) != '' and normalize-space(*:family/text()) !='' ]" id="KOL.24-1"> KOL.24-1 - Koloskoopia teostaja ees- ja perekonnanimi on kohustuslikud!
            </iso:assert>
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:performer[*:modeCode/@code='PROC']" role="K" id="KOL.25">
            <iso:let name="FIELD1_VALUE" value="./*:assignedEntity/*:representedOrganization/*:id/@extension"/>
            <iso:let name="FIELD1_VALUE_OID" value="./*:assignedEntity/*:representedOrganization/*:id/@root"/>
    
            <iso:assert test="normalize-space($FIELD1_VALUE)" id="KOL.25-1"> KOL.25-1 - Koloskoopia teostaja andmeplokis on kohustuslik määrata toimingu teostaja tervishoiuasutuse kood. Kood puudub!
            </iso:assert>
            
            <iso:assert test="normalize-space($FIELD1_VALUE_OID)" id="KOL.25-2"> KOL.25-2 - Koloskoopia teostaja andmeplokis on kohustuslik määrata toimingu teostaja tervishoiuasutuse OID. OID puudub!
            </iso:assert>
    
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:performer[*:modeCode/@code='PROC']" role="K" id="KOL.26">
            <iso:let name="FIELD1_VALUE" value="./*:assignedEntity/*:representedOrganization/*:name"/>
            
            <iso:assert test="normalize-space($FIELD1_VALUE)" id="KOL.26-1"> KOL.26-1 - Koloskoopia teostaja tervishoiuasutuse nimi on kohustuslik!
            </iso:assert>
        </iso:rule>
    </iso:pattern>
    
    <iso:pattern>
        <iso:rule context="/*:ClinicalDocument/*:component/*:structuredBody/*:component/*:section[*:code/@code='ENDO']/*:component/*:section[*:code/@code='KOLO']/*:entry/*:procedure/*:performer[*:modeCode/@code='PROC']" role="K" id="KOL.27">
            <iso:let name="FIELD1_VALUE_OID" value="./*:assignedEntity/*:asLicencedEntity/*:id/substring(@root,1,26)='1.3.6.1.4.1.28284.6.2.1.4.'"/>
            <iso:let name="FIELD2_VALUE" value="./*:assignedEntity/*:asLicencedEntity/*:id/@extension"/>
            <iso:let name="FIELD3_VALUE" value="./*:assignedEntity/*:asLicencedEntity/*:id/@assigningAuthorityName"/>
            
            <iso:assert test="$FIELD1_VALUE_OID" id="KOL.27-1"> KOL.27-1 - Koloskoopia teostaja eriala on kohustuslik määrata loendi 'Eriala' (OID: 1.3.6.1.4.1.28284.6.2.1.4) alusel. Eriala või korrektne OID puuduvad!
            </iso:assert>
            
            <iso:report test="$FIELD1_VALUE_OID and not(normalize-space($FIELD2_VALUE))" id="KOL.27-2"> KOL.27-2 - Koloskoopia teostaja andmeplokis on kohustuslik määrata teostaja eriala kood. Kood puudub!
            </iso:report>
            
            <iso:report test="normalize-space($FIELD2_VALUE)
                and (not(matches(substring($FIELD2_VALUE,1,1), '^[a-zA-Z]$'))
                or not(matches(substring($FIELD2_VALUE,2,4), '^[0-9]+$'))
                or string-length($FIELD2_VALUE) != 4)"
                id="KOL.27-3"> KOL.27-3 - Koloskoopia teostaja eriala kood on vigane (peab olema täht + 3 numbrit)! Vigase välja väärtus: <iso:value-of select="$FIELD2_VALUE"/>.
            </iso:report>
            
            <iso:report test="$FIELD1_VALUE_OID and not(normalize-space($FIELD3_VALUE))" id="KOL.27-4"> KOL.27-4 - Koloskoopia teostaja andmeplokis on kohustuslik määrata teostaja eriala nimetus. Nimetus puudub!
            </iso:report>
       
        </iso:rule>
    </iso:pattern>

</iso:schema>
