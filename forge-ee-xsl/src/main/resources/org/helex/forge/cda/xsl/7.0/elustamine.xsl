<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet
  version="1.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:ns="urn:hl7-org:v3"
  xmlns:mif="urn:hl7-org:v3/mif"
  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
  xmlns:ext="urn:hl7-EE-DL-Ext:v1"
  xmlns:msxsl="urn:schemas-microsoft-com:xslt"
  xmlns:exsl="http://exslt.org/common"
  extension-element-prefixes="exsl">

  <xsl:output method="html" version="4.0" encoding="UTF-8" omit-xml-declaration="yes" indent="yes" media-type="text/html"/>

  <xsl:template name="root" match="/ns:ClinicalDocument">
    <xsl:call-template name="Kiirabikaart"></xsl:call-template>
  </xsl:template>

  <xsl:template name="Kiirabikaart">
    <xsl:text disable-output-escaping="yes">
      <![CDATA[
        <!DOCTYPE html>
      ]]>
    </xsl:text>
    <html>
      <head>
        <meta http-equiv="content-type" content="text/html; charset=utf-8"/>
        <script type="text/javascript">function printPage() { focus(); print(); close(); }</script>
        <style type="text/css">
          .print_main table{border-collapse:collapse}.print_main td,.print_main span{height:15px;vertical-align:top;padding-top:0;padding-left:0;padding-bottom:0}.print_spanConsult{height:15px;vertical-align:top;padding-top:0;padding-left:0;padding-bottom:0}.print_div{position:relative;display:inline-block;float:left;border-collapse:collapse}.print_main *{box-sizing:border-box}.print_main tr{height:10px}.print_dateTable{width:50px}.print_main{width:595px;border:1px solid #000;border-top:none;font-size:10px;font-family:"times new roman"}.print_middleText{text-align:center}.print_vMiddleText{vertical-align:middle}.print_right{float:right}.print_medTitle{background-color:#F2DCDB}.print_borderTop{border-top:1px solid #000}.print_borderLeft{border-left:1px solid #000}.print_borderBottom{border-bottom:1px solid #000}.print_borderRight{border-right:1px solid #000}.print_width100{width:100px}.print_width40{width:40px}.print_width120px{width:120px}.print_width60{width:60px}.print_width50{width:50px}.print_width90{width:90px}.print_width80{width:80px}.print_width445{width:445px}.print_width140{width:140px}.print_height20{height:20px}.print_width20{width:20px}.print_fullSize{width:100%}.print_halfSize{width:50%}.print_patientInfo{width:595px}.print_pealkiri{background-color:#DCE6F1}.print_medicalAtt table{width:595px}.print_rotate{-webkit-transform:rotate(-90deg);-moz-transform:rotate(-90deg);-ms-transform:rotate(-90deg);-o-transform:rotate(-90deg);transform:rotate(-90deg);text-align:center}.print_rotateOrigin{transform-origin:4% 50%;-ms-transform-origin:4% 50%;-webkit-transform-origin:4% 50%}.print_objektiveStatus{width:100%}.print_objektiveStatus table{width:272.3px}.print_finalInfo table{width:595px}.print_finalInfoTD{width:70px}.print_width70{width:70%}.print_width30{width:30px}.print_width30per{width:30%}.print_width95{width:95px}.print_perWidth42{width:42%}.print_perWidth46{width:45.5%}.print_perWidth15{width:15%}.print_perWidth275{width:27.7%}.print_fullWidth{width:595px}.print_kiirabiWidth{width:39px}.print_kiirabiKaart{text-align:center;border-left:1px solid #000;font-size:12px}.print_brigadeName{width:84px}.print_ambulanceBrigade{width:128px}.print_heightFullSize{height:100%}.print_composer{width:160px}.print_width10{width:10px}.print_dataForTable{position:relative;left:13px;border:none}.print_tableWidth{width:297.5px}.print_backTD1{background-color:#e6b8b7}.print_backTD2{background-color:#da9694}.print_categoryPadding{padding:0}.print_noBorder{border-top:none;border-left:none;border-bottom:none;border-right:none}.print_fontSize12{font-size:12px}.print_placeOfOrigin{width:200.5px;border-bottom:1px solid #000}.print_noBotBor{border-bottom:none}.print_noLeftBor{border-left:none}.print_height60{height:60px}.print_height15{height:15px}.print_bold{font-weight:700}.print_obj{width:100px;position:relative;top:42%;font-weight:700;left:1px}.print_width85{width:85px}.print_categoryGKS{width:100px;height:100px;position:inherit;left:1.25cm;top:32%}.print_categoryPupillid{width:100px;height:100px;position:inherit;left:1.22cm;top:28%}.print_categoryNahk{width:100px;height:100px;position:inherit;left:1.25cm;top:28%}.print_categoryDate{position:relative;top:.55cm;right:44px}.print_categoryApgar{width:100px;height:100px;position:inherit;left:1.2cm;top:32%}.print_objStatDate{position:absolute;height:100%;width:14px;top:0;bottom:0;display:table-row;vertical-align:middle}.print_objStat{position:absolute;height:100%;width:14px;top:0;bottom:0;display:table-row}.print_objStatus{position:absolute;height:100%;width:14px;top:0;bottom:0;display:table-row}.print_obj{width:100px;height:100px;position:inherit;left:1.2cm;font-weight:700}.print_width86px{width:86px}.print_width73px{width:73.5px}.print_width249px{width:249px}.print_width270px{width:270px}.print_width89px{width:89px}.print_width164px{width:164px}.print_width41px{width:41px}.print_width101px{width:101px}.print_width110px{width:110px}.print_width21px{width:21px}.print_width315px{width:315px}.print_width95px{width:95px}.print_width18px{width:18px}.print_width249px{width:249px}.print_width59px{width:59px}.print_width166px{width:166px}.print_width45px{width:45px}.print_width107px{width:107px}.print_width20px{width:20px}.print_width100px{width:100px}.print_width105px{width:105px}.print_hingamine,.print_hemodynaamika,.print_motoorne,.print_palpatsioon,.print_teisednaitajad{width:86px}.print_perWidth7{width:7%}.print_perWidth3{width:3%}.print_perWidth12{width:12%}.print_perWidth42{width:42%}.print_perWidth17{width:17%}.print_perWidth10{width:10%}.print_perWidth28{width:28%}.print_perWidth225{width:22.5%}.print_perWidth18{width:18%}.print_perWidth16{width:16%}.print_perWidth27{width:27%}.print_perWidth25{width:25%}.print_perWidth26{width:26%}.print_perWidth30{width:30%}.print_perWidth35{width:35%}.print_perWidth33{width:33%}.print_perWidth305{width:30.4%}.print_perWidth20{width:20%}
          .print_title { background-color: #EBF1DE; height: 12px !important; display: inline-block; padding: 0; font-weight: bold }
          .print_field { background-color: #EBF1DE; height: 12px !important; display: inline-block; padding: 0 }
          .print_field_blue { background-color: #DCE6F1; }
          .print_value { height: 12px !important; display: inline-block; padding: 0; }
          .print_elustamine_info td { height: 12px !important; }
          .print_categoryRavimid {
            width: 100px;
            height: 100px;
            position: inherit;
            left: 1.22cm;
            top: 20%;
          }
        </style>
		    <style type="text/css" media="print">
          .print_printTop{border-top:1px solid #000}.print_printBot{border-bottom:1px solid #000}.print_printRight{border-right:1px solid #000}.print_printLeft{border-left:1px solid #000}.print_printBotRight{border-bottom:1px solid #000;border-right:1px solid #000}.print_printCover{border-bottom:1px solid #000;border-right:1px solid #000;border-left:1px solid #000}.print_printNoBot{border-bottom:none}
        </style>
        <title>Kiirabi kaardi vorm</title>
      </head>
      <body>
        <div class="print_main print_div kmt-print-content">
          <div class="print_patientInfo print_div">
            <table class="print_patientTable">
              <tr class="print_borderTop">
                <td class="print_pealkiri print_borderBottom print_printRight">Kiirabi</td>
                <td class="print_width60"><xsl:value-of select="ns:participant[@typeCode='PPRF']/ns:associatedEntity/ns:id/@extension"/></td>
                <td class="print_pealkiri print_borderBottom print_borderLeft print_width40">
                  <div class="print_fontSize12"><b>Kiirabikaart</b></div>
                  <xsl:if test="//ns:section[ns:code/@code='CPR']"><div style="font-size:8px">Elustamiskaart</div></xsl:if>
                </td>
                <td colspan="2" class="print_borderBottom print_fontSize12 print_vMiddleText" style="vertical-align:middle"><b><xsl:value-of select="ns:id/@extension"/></b></td>
                <td class="print_width10"></td>
                <td rowspan="5" class="print_width95">
                  <xsl:call-template name="Ajad"/>
                </td>
              </tr>
              <tr>
                <td colspan="2" class="print_pealkiri print_noBotBor print_borderRight print_perWidth16 print_printBot">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="ns:participant[@typeCode='PPRF']/ns:functionCode/@displayName"/>
                  </xsl:call-template>
                </td>
                <td colspan="2" rowspan="3" class="print_borderRight print_perWidth10"><span class="print_pealkiri print_printBotRight">Koostaja</span><xsl:text> </xsl:text><xsl:call-template name="Koostaja"/></td>
                <td colspan="2" rowspan="2" class="print_borderBottom"><span class="print_pealkiri print_printBotRight">Sündmuskoht</span><xsl:text> </xsl:text><xsl:call-template name="Sündmuskoht"/></td>
              </tr>
              <tr>
                <td colspan="2" class="print_noBotBor">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="ns:participant[@typeCode='PRF']/ns:associatedEntity[@classCode='PRS'][1]//ns:name"/>
                  </xsl:call-template>
                </td>
              </tr>
              <tr>
                <td colspan="2" class="print_noBotBor">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="ns:participant[@typeCode='PRF']/ns:associatedEntity[@classCode='PRS'][2]//ns:name"/>
                  </xsl:call-template>
                </td>
                <td colspan="2" rowspan="2"><span class="print_pealkiri print_printBotRight">Teataja</span><xsl:text> </xsl:text><xsl:call-template name="Teataja"/></td>
              </tr>
              <tr>
                <td colspan="2" class="print_noBotBor print_borderRight">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="ns:participant[@typeCode='PRF']/ns:associatedEntity[@classCode='PRS'][3]//ns:name"/>
                  </xsl:call-template>
                </td>
                <td class="print_pealkiri print_borderTop print_printRight">Prioriteet</td>
                <td><xsl:call-template name="Prioriteet"/></td>
              </tr>
            </table>
          </div>
          <div class="print_fullSize print_borderTop print_div print_additional">
            <span class="print_pealkiri print_printBotRight" style="padding-right:5px;">Tüüpjuhtum</span><xsl:text> </xsl:text><xsl:call-template name="Tüüpjuhtum"/>
          </div>
          <div class="print_fullSize print_borderTop print_div print_additional">
            <xsl:call-template name="TäiendavAbiJaNakkusOht"></xsl:call-template>
            <xsl:call-template name="Patsient"></xsl:call-template>
          </div>
          <div class="print_patientMedInfo">
            <xsl:call-template name="Anamnees"/>
            <xsl:if test="//ns:section[ns:code/@code='FIRSTAID'] or //ns:section[ns:code/@code='OUTSOURCE']//ns:organizer[ns:code/@code='18.1']">
              <div class="print_medicalAtt print_fullSize print_div">
                <xsl:call-template name="RaviEnne"/>
                <xsl:call-template name="Konsultatsioon"/>
              </div>
            </xsl:if>
            <xsl:call-template name="Diagnoos"/>
            <xsl:call-template name="Trauma"/>
            <xsl:call-template name="Mürgistus"/>
            <xsl:if test="//ns:section[ns:code/@code='PATOBJ']">
              <div class="print_borderTop print_div" style="width:100%">
                <div class="print_medTitle print_objStatus print_div">
                  <p class="print_obj print_rotate print_rotateOrigin">Objektiivne staatus</p>
                </div>
                <div class="print_objektiveStatus print_div" style="min-height:120px;">
                  <xsl:call-template name="NeuroloogilineLeid"/>
                  <xsl:call-template name="Hemodünaamika"/>
                  <xsl:call-template name="Hingamine"/>
                  <xsl:call-template name="TeisedElutähtsadNäitajad"/>
                  <xsl:call-template name="Nahk"/>
                  <xsl:call-template name="KõhuPalpatsioon"/>
                  <xsl:call-template name="MuuObjektiivneLeid"/>
                </div>
              </div>
            </xsl:if>
          </div>
          <div class="print_finalInfo print_div">
            <xsl:call-template name="Ravimid"/>
            <xsl:if test="not(//ns:observation[ns:interpretationCode/@code='12.1' and not(ns:value/@code = 'B')])">
              <xsl:call-template name="Protseduurid"/>
            </xsl:if>
            <xsl:call-template name="Elustamine"/>
            <xsl:call-template name="Transpordiviis"/>
            <div class="print_borderTop print_div">
              <xsl:call-template name="VisiidiTulemus"/>
              <xsl:call-template name="Väljaprint"/>
            </div>
          </div>
        </div>
      </body>
    </html>
  </xsl:template>
  
  <xsl:template name="Ajad">
    <xsl:variable name="andmed1" select="//ns:section[ns:code/@code='EMDUTY_ENTER']/ns:entry/ns:organizer"/>
    <xsl:variable name="andmed11" select="//ns:section[ns:code/@code='EMCALL_ENTER']"/>
    <xsl:variable name="andmed2" select="//ns:section[ns:code/@code='EMDUTY']/ns:entry/ns:organizer"/>
    <div class="print_heightFullSize print_categoryPadding print_div print-ajad">
      <div class="print_objStatDate print_bold print_borderLeft print_div">
        <p class="print_rotate print_categoryDate print_width100">
          <xsl:choose>
            <xsl:when test="//ns:encompassingEncounter[ns:code/@code='112']/ns:effectiveTime/@value">
              <xsl:call-template name="Päev">
                <xsl:with-param name="kuupäev" select="//ns:encompassingEncounter[ns:code/@code='112']/ns:effectiveTime/@value"/>
              </xsl:call-template>
            </xsl:when>
            <xsl:otherwise>
              <xsl:choose>
                <xsl:when test="$andmed11//ns:act[ns:code/@code='EMCALL']/ns:effectiveTime/@value">
                  <xsl:call-template name="Päev">
                    <xsl:with-param name="kuupäev" select="$andmed11//ns:act[ns:code/@code='EMCALL']/ns:effectiveTime/@value"/>
                  </xsl:call-template>
                </xsl:when>
                <xsl:otherwise>
                  <xsl:for-each select="$andmed1//ns:act/ns:effectiveTime">
                    <xsl:sort select="@value"/>
                    <xsl:variable name="position" select="position()"/>
                    <xsl:if test="$position = 1">
                      <xsl:call-template name="Päev">
                        <xsl:with-param name="kuupäev" select="@value"/>
                      </xsl:call-template>
                    </xsl:if>
                  </xsl:for-each>
                </xsl:otherwise>
              </xsl:choose>
            </xsl:otherwise>
          </xsl:choose>
        </p>
      </div>
      <div class="print_categoryPadding print_div">
        <table class="print_noLeftBor print_noBotBor print_dataForTable">
          <tr>
            <td class="print_pealkiri print_noBotBor print_borderLeft print_printBotRight">Teatatud</td>
            <td>
              <xsl:call-template name="Aeg">
                <xsl:with-param name="kuupäev" select="//ns:encompassingEncounter[ns:code/@code='112']/ns:effectiveTime/@value"/>
              </xsl:call-template>
            </td>
          </tr>
          <tr>
            <td class="print_pealkiri print_noBotBor print_borderLeft print_printBotRight">Korraldus</td>
            <td>
              <xsl:choose>
                <xsl:when test="$andmed11//ns:act[ns:code/@code='EMCALL']/ns:effectiveTime/@value">
                  <xsl:call-template name="Aeg">
                    <xsl:with-param name="kuupäev" select="$andmed11//ns:act[ns:code/@code='EMCALL']/ns:effectiveTime/@value"/>
                  </xsl:call-template>
                </xsl:when>
                <xsl:otherwise>
                  <xsl:call-template name="Aeg">
                    <xsl:with-param name="kuupäev" select="$andmed2//ns:act[ns:code/@code='EMTASK']/ns:effectiveTime/@value"/>
                  </xsl:call-template>
                </xsl:otherwise>
              </xsl:choose>
            </td>
          </tr>
          <tr>
            <td class="print_pealkiri print_noBotBor print_borderLeft print_printBotRight">Väljasõit</td>
            <td>
              <xsl:choose>
                <xsl:when test="$andmed1//ns:act[ns:code/@code='EMDEPART']/ns:effectiveTime/@value">
                  <xsl:call-template name="Aeg">
                    <xsl:with-param name="kuupäev" select="$andmed1//ns:act[ns:code/@code='EMDEPART']/ns:effectiveTime/@value"/>
                  </xsl:call-template>
                </xsl:when>
                <xsl:otherwise>
                  <xsl:call-template name="Aeg">
                    <xsl:with-param name="kuupäev" select="$andmed2//ns:act[ns:code/@code='EMDEPART']/ns:effectiveTime/@value"/>
                  </xsl:call-template>
                </xsl:otherwise>
              </xsl:choose>
            </td>
          </tr>
          <tr>
            <td class="print_pealkiri print_noBotBor print_borderLeft print_printBotRight">Kohal</td>
            <td>
              <xsl:choose>
                <xsl:when test="$andmed1//ns:act[ns:code/@code='EMARRIVAL']/ns:effectiveTime/@value">
                  <xsl:call-template name="Aeg">
                    <xsl:with-param name="kuupäev" select="$andmed1//ns:act[ns:code/@code='EMARRIVAL']/ns:effectiveTime/@value"/>
                  </xsl:call-template>
                </xsl:when>
                <xsl:otherwise>
                  <xsl:call-template name="Aeg">
                    <xsl:with-param name="kuupäev" select="$andmed2//ns:act[ns:code/@code='EMARRIVAL']/ns:effectiveTime/@value"/>
                  </xsl:call-template>
                </xsl:otherwise>
              </xsl:choose>
            </td>
          </tr>
          <tr>
            <td class="print_pealkiri print_noBotBor print_borderLeft print_printRight">Haiglasse</td>
            <td>
              <xsl:choose>
                <xsl:when test="$andmed1//ns:act[ns:code/@code='EMHOSPDEP']/ns:effectiveTime/@value">
                  <xsl:call-template name="Aeg">
                    <xsl:with-param name="kuupäev" select="$andmed1//ns:act[ns:code/@code='EMHOSPDEP']/ns:effectiveTime/@value"/>
                  </xsl:call-template>
                </xsl:when>
                <xsl:otherwise>
                  <xsl:call-template name="Aeg">
                    <xsl:with-param name="kuupäev" select="$andmed1//ns:act[ns:code/@code='EMHOSPDEP']/ns:effectiveTime/@value"/>
                  </xsl:call-template>
                </xsl:otherwise>
              </xsl:choose>
            </td>
          </tr>
          <tr>
            <td class="print_pealkiri print_noBotBor print_borderLeft print_printRight">Vaba</td>
            <td>
              <xsl:choose>
                <xsl:when test="$andmed1//ns:act[ns:code/@code='EMFREE']/ns:effectiveTime/@value">
                  <xsl:call-template name="Aeg">
                    <xsl:with-param name="kuupäev" select="$andmed1//ns:act[ns:code/@code='EMFREE']/ns:effectiveTime/@value"/>
                  </xsl:call-template>
                </xsl:when>
                <xsl:otherwise>
                  <xsl:call-template name="Aeg">
                    <xsl:with-param name="kuupäev" select="$andmed1//ns:act[ns:code/@code='EMFREE']/ns:effectiveTime/@value"/>
                  </xsl:call-template>
                </xsl:otherwise>
              </xsl:choose>
            </td>
          </tr>
        </table>
      </div>
    </div>
  </xsl:template>
  
  <xsl:template name="Koostaja">
    <xsl:variable name="andmed" select="ns:author"/>
    <!-- asutus -->
    <xsl:for-each select="$andmed/ns:assignedAuthor/ns:representedOrganization">
      <xsl:value-of select="ns:name"/>
      <xsl:text>, tel </xsl:text>
      <xsl:for-each select="ns:telecom[starts-with(@value, 'tel:')]">
        <xsl:value-of select="substring-after(@value, 'tel:')"/>
      </xsl:for-each>
    </xsl:for-each>
    <!-- nimi -->
    <xsl:text>, </xsl:text>
    <xsl:call-template name="Nimi">
      <xsl:with-param name="nimi" select="$andmed/ns:assignedAuthor/ns:assignedPerson/ns:name"/>
    </xsl:call-template>
    <xsl:text> (</xsl:text><xsl:value-of select="$andmed/ns:assignedAuthor/ns:id/@extension"/><xsl:text>)</xsl:text>
  </xsl:template>
  
  <xsl:template name="Sündmuskoht">
    <xsl:variable name="andmed1" select="//ns:section[ns:code/@code='EMCALL_ENTER']/ns:entry/ns:act"/>
    <xsl:variable name="andmed2" select="//ns:section[ns:code/@code='EMCALL']/ns:entry/ns:act"/>
    <xsl:choose>
      <xsl:when test="$andmed1/ns:participant/ns:participantRole/ns:addr">
        <xsl:call-template name="Väärtus">
          <xsl:with-param name="väärtus" select="$andmed1/ns:participant/ns:participantRole/ns:addr"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="Väärtus">
          <xsl:with-param name="väärtus" select="$andmed2/ns:participant/ns:participantRole/ns:addr"/>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  <xsl:template name="Teataja">
    <xsl:variable name="andmed1" select="//ns:section[ns:code/@code='EMCALL_ENTER']/ns:entry/ns:act"/>
    <xsl:variable name="andmed2" select="//ns:section[ns:code/@code='EMCALL']/ns:entry/ns:act"/>
    <xsl:choose>
      <xsl:when test="$andmed1/ns:informant">
        <xsl:call-template name="Väärtus">
          <xsl:with-param name="väärtus" select="$andmed1/ns:informant//ns:name"/>
        </xsl:call-template>
        <xsl:call-template name="Väärtus">
          <xsl:with-param name="prefix"> (tel </xsl:with-param>
          <xsl:with-param name="suffix">)</xsl:with-param>
          <xsl:with-param name="väärtus" select="$andmed1/ns:informant//ns:telecom"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="Väärtus">
          <xsl:with-param name="väärtus" select="$andmed2/ns:informant//ns:name"/>
        </xsl:call-template>
        <xsl:call-template name="Väärtus">
          <xsl:with-param name="prefix"> (tel: </xsl:with-param>
          <xsl:with-param name="suffix">)</xsl:with-param>
          <xsl:with-param name="väärtus" select="$andmed2/ns:informant//ns:telecom"/>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  <xsl:template name="Tüüpjuhtum">
    <xsl:variable name="andmed1" select="//ns:section[ns:code/@code='EMCALL_ENTER']/ns:entry/ns:act"/>
    <xsl:variable name="andmed2" select="//ns:section[ns:code/@code='EMCALL']/ns:entry/ns:act"/>
    <xsl:choose>
      <xsl:when test="$andmed1/ns:entryRelationship/ns:observation[ns:code/@code='EVAL']/ns:value">
        <xsl:for-each select="$andmed1/ns:entryRelationship/ns:observation[ns:code/@code='EVAL']/ns:value">
          <xsl:value-of select="@displayName"/>
          <xsl:for-each select="ns:originalText">
            <xsl:text>; </xsl:text>
            <xsl:value-of select="."/>
          </xsl:for-each>
        </xsl:for-each>
      </xsl:when>
      <xsl:otherwise>
        <xsl:for-each select="$andmed2/ns:entryRelationship/ns:observation[ns:code/@code='EVAL']/ns:value">
          <xsl:value-of select="@displayName"/>
          <xsl:for-each select="ns:originalText">
            <xsl:text>; </xsl:text>
            <xsl:value-of select="."/>
          </xsl:for-each>
        </xsl:for-each>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  <xsl:template name="Prioriteet">
    <xsl:variable name="andmed1" select="//ns:section[ns:code/@code='EMCALL_ENTER']/ns:entry/ns:act"/>
    <xsl:variable name="andmed2" select="//ns:section[ns:code/@code='EMCALL']/ns:entry/ns:act"/>
    <xsl:choose>
      <xsl:when test="$andmed1/ns:priorityCode/@displayName">
        <xsl:value-of select="$andmed1/ns:priorityCode/@displayName"/>
        <xsl:for-each select="$andmed1//ns:observation[ns:code/@code='PRIORITY']">
          <xsl:call-template name="Väärtus">
            <xsl:with-param name="prefix">/</xsl:with-param>
            <xsl:with-param name="väärtus" select="ns:value"/>
          </xsl:call-template>
        </xsl:for-each>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$andmed2/ns:priorityCode/@displayName"/>
        <xsl:for-each select="$andmed2//ns:observation[ns:code/@code='PRIORITY']">
          <xsl:call-template name="Väärtus">
            <xsl:with-param name="prefix">/</xsl:with-param>
            <xsl:with-param name="väärtus" select="ns:value"/>
          </xsl:call-template>
        </xsl:for-each>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  <xsl:template name="TäiendavAbiJaNakkusOht">
    <xsl:variable name="abi" select="//ns:section[ns:code/@code='OUTSOURCE']//ns:act[ns:code/@code='OUTSOURCE']"/>
    <xsl:variable name="nakkus" select="//ns:section[ns:code/@code='HAZARD']"/>
    <xsl:if test="$abi or $nakkus">
      <table class="print_fullSize" style="border-bottom:1px solid #000">
        <tr>
          <td class="print_pealkiri print_printBotRight print_width50 print-täiendav-abi" style="width:55px">Täiendav abi</td>
          <td class="print_width249px print-täiendav-abi">
              <xsl:call-template name="Aeg">
                <xsl:with-param name="kuupäev" select="$abi//ns:effectiveTime/@value"/>
              </xsl:call-template>
              <xsl:for-each select="$abi//ns:participantRole">
                <xsl:if test="position() = 1">; </xsl:if>
                <xsl:if test="position() > 1">, </xsl:if>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="ns:code"/>
                </xsl:call-template>
                <xsl:for-each select="ns:id">
                  <xsl:text> (</xsl:text>
                  <xsl:value-of select="@extension"/>
                  <xsl:text>)</xsl:text>
                </xsl:for-each>
              </xsl:for-each>
          </td>
          <td class="print_pealkiri print_printCover print_borderLeft print_width50 print-nakkus">Nakkusoht</td>
          <td class="print-nakkus">
            <xsl:for-each select="$nakkus//ns:observation[ns:interpretationCode/@code='11.1']/ns:value">
              <xsl:if test="position() > 1">; </xsl:if>
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="."/>
              </xsl:call-template>
            </xsl:for-each>
            <xsl:call-template name="Väärtus">
              <xsl:with-param name="väärtus" select="$nakkus//ns:observation[ns:interpretationCode/@code='11.5']/ns:value"/>
              <xsl:with-param name="prefix">; </xsl:with-param>
            </xsl:call-template>
          </td>
        </tr>
      </table>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="Patsient">
    <xsl:variable name="pat" select="ns:recordTarget[ns:realmCode/@code='PAT']/ns:patientRole"/>
    <xsl:variable name="patobs" select="ns:component/ns:structuredBody/ns:component/ns:section[ns:code/@code='PATOBS']"/>
    <xsl:variable name="dec" select="$patobs/ns:entry/ns:observation[ns:code/@code='DEC']"/>
    <xsl:variable name="age" select="$patobs/ns:entry/ns:observation[ns:code/@code='AGE']"/>
    <xsl:variable name="eval" select="$patobs/ns:entry/ns:observation[ns:code/@code='EVAL']"/>
    <xsl:variable name="part" select="ns:participant[@typeCode='NOT']/ns:associatedEntity"/>
    <xsl:variable name="perearst" select="//ext:asPatientOfOtherProvider"/>
    <table class="print_patientInfo print_elustamine_info print_noBotBor print_fullWidth">
      <tr>
        <td class="print_printBotRight" style="width:300px">
          <span class="print_field print_field_blue print_printBotRight" style="width:35px;height:14px !important;">Patsient</span>
          <span class="print_fontSize12">
            <b>
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$pat/ns:patient/ns:name"></xsl:with-param>
              </xsl:call-template>
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="prefix"> (</xsl:with-param>
                <xsl:with-param name="väärtus" select="$pat/ns:id"/>
                <xsl:with-param name="suffix">)</xsl:with-param>
              </xsl:call-template>
            </b>
          </span>
        </td>
        <td class="print_printBotRight">
          <span class="print_field print_field_blue print_printBotRight" style="width:25px;height:14px !important;">Sugu</span>
          <xsl:call-template name="Väärtus">
            <xsl:with-param name="väärtus" select="$pat/ns:patient/ns:administrativeGenderCode"/>
          </xsl:call-template>
        </td>
      </tr>
      <tr>
        <td class="print_printBotRight" style="width:300px">
          <span class="print_field print_field_blue print_printBotRight" style="width:35px">Elukoht</span>
          <xsl:call-template name="Väärtus">
            <xsl:with-param name="väärtus" select="$pat/ns:addr"/>
          </xsl:call-template>
        </td>
        <td class="print_printBotRight">
          <span class="print_field print_field_blue print_printBotRight" style="width:75px">Sünniaeg (vanus)</span>
          <xsl:call-template name="Kuupäev">
            <xsl:with-param name="kuupäev" select="$pat/ns:patient/ns:birthTime/@value"></xsl:with-param>
          </xsl:call-template>
          <xsl:if test="$age">
            <xsl:text> (</xsl:text>
            <xsl:for-each select="$age/ns:value[@unit='y']"><xsl:value-of select="@value"/> a </xsl:for-each>
            <xsl:for-each select="$age/ns:value[@unit='mo']"><xsl:value-of select="@value"/> k </xsl:for-each>
            <xsl:for-each select="$age/ns:value[@unit='d']"><xsl:value-of select="@value"/> p</xsl:for-each>
            <xsl:text>)</xsl:text>
            <xsl:call-template name="Väärtus">
              <xsl:with-param name="prefix">, </xsl:with-param>
              <xsl:with-param name="väärtus" select="$age/ns:interpretationCode/@displayName"/>
            </xsl:call-template>
          </xsl:if>
        </td>
      </tr>
      <tr>
        <td class="print_printBotRight" style="width:300px">
          <span class="print_field print_field_blue print_printBotRight" style="width:60px">Kontaktisikud</span>
          <xsl:for-each select="$part">
            <xsl:if test="position() > 1">, </xsl:if>
            <xsl:call-template name="Nimi">
              <xsl:with-param name="nimi" select="ns:associatedPerson/ns:name"></xsl:with-param>
            </xsl:call-template>
            <xsl:text>(</xsl:text>
            <xsl:for-each select="ns:telecom[starts-with(@value, 'tel:')]">
              <xsl:text>tel </xsl:text>
              <xsl:value-of select="substring-after(@value, 'tel:')"/>
            </xsl:for-each>
            <xsl:call-template name="Väärtus">
              <xsl:with-param name="prefix">, </xsl:with-param>
              <xsl:with-param name="väärtus" select="ns:code/@displayName"/>
            </xsl:call-template>
            <xsl:text>)</xsl:text>
          </xsl:for-each>
        </td>
        <td class="print_printBotRight">
          <span class="print_field print_field_blue print_printBotRight" style="width:55px">Väärtesemed</span>
          <xsl:call-template name="Väärtus">
            <xsl:with-param name="väärtus" select="$eval/ns:value"/>
          </xsl:call-template>
        </td>
      </tr>
    </table>
  </xsl:template>
  
  <xsl:template name="Diagnoos">
    <xsl:variable name="diagnoosid" select="//ns:section[ns:code/@code='DGN']"/>
    <xsl:if test="$diagnoosid">
      <div class="print_borderTop print_div print-diagnoos">
        <table class="print_patientInfo">
            <tr>
              <td>
                <span class="print_medTitle print_printBotRight" style="padding-right:3px;"><b>Diagnoos</b></span>
                <xsl:for-each select="$diagnoosid//ns:observation[ns:interpretationCode/@code='MAIN' or ns:interpretationCode/@code='BY_ILLNESS' or ns:interpretationCode/@code='OUTER']">
                  <xsl:if test="position() > 1"><xsl:text> </xsl:text></xsl:if>
                  <xsl:value-of select="ns:interpretationCode/@displayName"/><xsl:text>: </xsl:text>
                  <xsl:for-each select="ns:value">
                    <b><xsl:value-of select="@displayName"/></b>
                    <xsl:for-each select="ns:originalText">
                      <xsl:text> (</xsl:text>
                      <xsl:value-of select="."/>
                      <xsl:text>)</xsl:text>
                    </xsl:for-each>
                  </xsl:for-each>
                </xsl:for-each>
              </td>
            </tr>
        </table>
      </div>
    </xsl:if>
  </xsl:template>

  <xsl:template name="Anamnees">
    <xsl:variable name="anamec" select="ns:component/ns:structuredBody/ns:component/ns:section[ns:code/@code='ANAMEC']/ns:text/ns:list"/>
    <xsl:variable name="rescuration" select="ns:component/ns:structuredBody/ns:component/ns:section[ns:code/@code='CPR']//ns:observation[ns:interpretationCode/@code='12.26']/ns:value"/>
    <xsl:if test="$anamec or $rescuration">
      <div class="print_borderTop print_div print-anamnees">
        <table class="print_patientInfo">
            <tr>
              <td>
                <span class="print_medTitle print_printBotRight" style="padding-right:3px;"><b>Anamnees ja brigaadi tegevuse kokkuvõte</b></span>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="prefix"><b>Kaebused: </b></xsl:with-param>
                    <xsl:with-param name="väärtus" select="$anamec/ns:item[@ID='COMPL']/ns:content"/>
                  </xsl:call-template>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="prefix"><b> Haiguse kulg: </b></xsl:with-param>
                    <xsl:with-param name="väärtus" select="$anamec/ns:item[@ID='CASE']/ns:content"/>
                  </xsl:call-template>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="prefix"><b> Igapäevased ravimid: </b></xsl:with-param>
                    <xsl:with-param name="väärtus" select="$anamec/ns:item[@ID='DRUG']/ns:content"/>
                  </xsl:call-template>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="prefix"><b> Allergiad: </b></xsl:with-param>
                    <xsl:with-param name="väärtus" select="$anamec/ns:item[@ID='ALL']/ns:content"/>
                  </xsl:call-template>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="prefix"><b> Elustamise kokkuvõte: </b></xsl:with-param>
                    <xsl:with-param name="väärtus" select="//ns:observation[ns:interpretationCode/@code='12.26']/ns:value"/>
                  </xsl:call-template>
              </td>
            </tr>
        </table>
      </div>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="Trauma">
    <xsl:variable name="injury" select="//ns:section[ns:code/@code='INJURY']/ns:entry/ns:act"/>
    <xsl:variable name="traffacc" select="$injury//ns:observation[ns:interpretationCode/@code='14.3']/ns:entryRelationship/ns:act[ns:code/@code='TRAFFACC']"/>
    <xsl:if test="$injury or $traffacc">
      <div class="print_borderTop print_div print-trauma">
        <table class="print_patientInfo print_noBotBor print_fullWidth">
          <tr>
            <td class="print_medTitle print_printBotRight print_width41px"><b>Trauma</b></td>
            <td class="print_width101px">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$injury/ns:effectiveTime"/>
              </xsl:call-template>
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$injury//ns:observation[ns:interpretationCode/@code='14.1.1.2']/ns:value"/>
                <xsl:with-param name="prefix"><xsl:text> </xsl:text></xsl:with-param>
              </xsl:call-template>
            </td>
            <td class="print_medTitle print_printCover" style="width:23px">Koht</td>
            <td class="print_width315px">
              <xsl:value-of select="$injury/ns:participant/ns:participantRole/ns:code/@displayName"/>
              <xsl:for-each select="$injury/ns:participant/ns:participantRole/ns:code/ns:originalText">
                <xsl:text>; </xsl:text>
                <xsl:value-of select="."/>
              </xsl:for-each>
            </td>
            <td class="print_medTitle print_printCover" style="width:70px">Kannatanute arv</td>
            <td>
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$injury/ns:entryRelationship/ns:observation[ns:interpretationCode/@code='14.4']/ns:value"/>
              </xsl:call-template>
            </td>
          </tr>
        </table>
        <table class="print_patientInfo print_noBotBor print_fullWidth">
          <tr>
            <td class="print_medTitle print_printRight" style="width:20px">Liik</td>
            <td class="print_width249px">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$injury/ns:entryRelationship/ns:observation[ns:interpretationCode/@code='14.6']/ns:value"/>
              </xsl:call-template>
            </td>
            <td class="print_medTitle print_printCover print_printTop print_width59px">Mehhanism</td>
            <td>
              <xsl:for-each select="$injury/ns:entryRelationship/ns:observation[ns:interpretationCode/@code='14.3']/ns:value">
                <xsl:if test="position() > 1"><xsl:text>; </xsl:text></xsl:if>
                <xsl:value-of select="@displayName"/>
                <xsl:for-each select="ns:originalText">
                  <xsl:text>: </xsl:text>
                  <xsl:value-of select="."/>
                </xsl:for-each>
              </xsl:for-each>
            </td>
          </tr>
        </table>
        <table class="print_patientInfo print_noBotBor print_fullWidth">
          <tr>
            <td class="print_medTitle print_printBotRight print_printTop print_width101px">Piirkond ja iseloom</td>
            <td>
              <xsl:for-each select="$injury//ns:organizer[ns:code/@code='14.7']//ns:observation">
                <xsl:if test="position() > 1">; </xsl:if>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="ns:targetSiteCode"/>
                  <xsl:with-param name="prefix">(</xsl:with-param>
                  <xsl:with-param name="suffix">) </xsl:with-param>
                  <xsl:with-param name="separator">, </xsl:with-param>
                </xsl:call-template>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="ns:value"/>
                  <xsl:with-param name="separator">, </xsl:with-param>
                </xsl:call-template>
                <xsl:for-each select="ns:text">
                  <xsl:text>; </xsl:text><xsl:value-of select="."/>
                </xsl:for-each>
              </xsl:for-each>
            </td>
          </tr>
        </table>
        <table class="print_patientInfo print_noBotBor print_fullWidth">
          <tr>
            <td class="print_medTitle print_printBotRight print_width101px">Vigastatu liiklusvahend</td>
            <td class="print_width166px">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$traffacc/ns:entryRelationship/ns:observation[ns:interpretationCode/@code='14.3.1.2']/ns:value"/>
              </xsl:call-template>
            </td>
            <td class="print_medTitle print_printCover print_printTop print_width59px">Vigastatu roll</td>
            <td>
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$traffacc/ns:entryRelationship/ns:observation[ns:interpretationCode/@code='14.3.1.3']/ns:value"/>
              </xsl:call-template>
            </td>
          </tr>
        </table>
        <table class="print_patientInfo print_noBotBor print_fullWidth">
          <tr>
            <td class="print_medTitle print_printBotRight print_width101px">Teine liiklusvahend</td>
            <td class="print_width166px">
              <xsl:for-each select="$traffacc/ns:participant/ns:participantRole/ns:code">
                <xsl:if test="position() > 1">, </xsl:if>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="."/>
                </xsl:call-template>
              </xsl:for-each>
            </td>
            <td class="print_medTitle print_printCover print_printTop print_width101px">Vigastatu turvaseadmed</td>
            <td>
              <xsl:for-each select="$traffacc/ns:entryRelationship/ns:observation[ns:interpretationCode/@code='14.3.1.4']/ns:value">
                <xsl:if test="position() > 1">, </xsl:if>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="."/>
                </xsl:call-template>
              </xsl:for-each>
            </td>
          </tr>
        </table>
        <table class="print_patientInfo print_noBotBor print_fullWidth">
          <tr>
            <td class="print_medTitle print_printRight print_width101px">Anamnees ja kaebused</td>
            <td>
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$injury/ns:text"/>
              </xsl:call-template>
            </td>
          </tr>
        </table>
      </div>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="Mürgistus">
    <xsl:variable name="poison" select="//ns:section[ns:code/@code='POISON']/ns:entry/ns:act"/>
    <xsl:if test="$poison">
      <div class="print_borderTop print_div print-mürgistus">
        <table class="print_patientInfo print_noBotBor">
          <tr>
            <td class="print_medTitle print_printBotRight" style="width:50px"><b>Mürgistus</b></td>
            <td class="print_width95px">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$poison/ns:effectiveTime"/>
              </xsl:call-template>
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$poison//ns:observation[ns:interpretationCode/@code='15.1.1.2']/ns:value"/>
                <xsl:with-param name="prefix"><xsl:text> </xsl:text></xsl:with-param>
              </xsl:call-template>
            </td>
            <td class="print_medTitle print_printCover" style="width:23px">Koht</td>
            <td>
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$poison/ns:participant/ns:participantRole/ns:code"/>
              </xsl:call-template>
            </td>
          </tr>
        </table>
        <table class="print_patientInfo print_noBotBor">
          <tr>
            <td class="print_medTitle print_printRight" style="width:25px">Laad</td>
            <td>
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$poison//ns:observation[ns:interpretationCode/@code='15.5']/ns:value"/>
              </xsl:call-template>
            </td>
          </tr>
        </table>
        <table class="print_patientInfo print_noBotBor">
          <tr>
            <td class="print_medTitle print_printBotRight print_printTop print_width107px">Mürgistust põhjustav aine</td>
            <td>
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$poison//ns:observation[ns:interpretationCode/@code='15.6']/ns:value"/>
              </xsl:call-template>
            </td>
          </tr>
        </table>
        <table class="print_patientInfo">
          <tr>
            <td class="print_medTitle print_printRight print_width95px">Anamnees ja kaebused</td>
            <td>
              <xsl:value-of select="$poison/ns:text"/>
            </td>
          </tr>
        </table>
      </div>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="RaviEnne">
    <xsl:variable name="andmed" select="//ns:section[ns:code/@code='FIRSTAID']"/>
    <xsl:if test="$andmed">
      <table class="print_noBotBor print_borderTop print-ravi-enne">
        <tr>
          <td class="print_width100">
            <span class="print_medTitle print_printBotRight"><b>Ravi enne kiirabi</b></span>
            <xsl:call-template name="Väärtus">
              <xsl:with-param name="väärtus" select="$andmed//ns:observation[ns:interpretationCode/@code='8.3']/ns:value"/>
            </xsl:call-template>
          </td>
        </tr>
      </table>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="Konsultatsioon">
    <xsl:variable name="andmed" select="//ns:section[ns:code/@code='OUTSOURCE']//ns:organizer[ns:code/@code='18.1']"/>
    <xsl:if test="$andmed">
      <table class="print_noBotBor print_borderTop print-konsultatsioon">
        <tr>
          <td class="print_width100">
            <span class="print_medTitle print_printBotRight" style="padding-right:3px;"><b>Konsultatsioon</b></span>
            <xsl:for-each select="$andmed/ns:component/ns:encounter">
              <xsl:if test="position() > 1">; </xsl:if>
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select=".//ns:participantRole/ns:code"/>
              </xsl:call-template>
              <xsl:text>: </xsl:text>
              <xsl:value-of select=".//ns:playingEntity/ns:desc"/>
            </xsl:for-each>
          </td>
        </tr>
      </table>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="NeuroloogilineLeid">
    <xsl:variable name="patobj" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.1']"/>
    <xsl:variable name="patobj1">
      <xsl:choose>
        <xsl:when test="$patobj[not(ns:observation/ns:effectiveTime)]">
          <xsl:copy-of select="$patobj[last()]/ns:observation"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:for-each select="$patobj/ns:observation/ns:effectiveTime">
            <xsl:sort select="@value" data-type="number" order="ascending"/>
            <xsl:if test="position() = 1">
              <xsl:variable name="c" select="."/>
              <xsl:copy-of select="$patobj/ns:observation[ns:effectiveTime/@value = $c/@value][1]"/>
            </xsl:if>
          </xsl:for-each>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="patobj2">
      <xsl:if test="count($patobj/ns:observation) > 1">
        <xsl:choose>
          <xsl:when test="$patobj[not(ns:observation/ns:effectiveTime)]">
            <xsl:copy-of select="$patobj[1]/ns:observation"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:for-each select="$patobj/ns:observation/ns:effectiveTime">
              <xsl:sort select="@value" data-type="number" order="descending"/>
              <xsl:if test="position() = 1">
                <xsl:variable name="c" select="."/>
                <xsl:copy-of select="$patobj/ns:observation[ns:effectiveTime/@value = $c/@value][1]"/>
              </xsl:if>
            </xsl:for-each>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:if>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="system-property('xsl:vendor') = 'Microsoft'">
        <xsl:call-template name="NeuroloogilineLeid2">
          <xsl:with-param name="patobj1" select="msxsl:node-set($patobj1)/node()"/>
          <xsl:with-param name="patobj2" select="msxsl:node-set($patobj2)/node()"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="NeuroloogilineLeid2">
          <xsl:with-param name="patobj1" select="exsl:node-set($patobj1)/node()"/>
          <xsl:with-param name="patobj2" select="exsl:node-set($patobj2)/node()"/>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  <xsl:template name="NeuroloogilineLeid2">
    <xsl:param name="patobj1"></xsl:param>
    <xsl:param name="patobj2"></xsl:param>
    <!--
    <xsl:variable name="patobj1" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.1'][last()]/ns:observation"/>
    <xsl:variable name="patobj2" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.1'][position() = 1 and last() > 1]/ns:observation"/>
    -->
    <xsl:if test="$patobj1 or $patobj2">
      <div class="print_dataForTable print_tabelWidth print_div print-neuroloogiline-leid">
        <table class="print_noLeftBor print_noBotBor" style="width: 291px;">
          <tr class="print_medTitle print_bold">
            <td class="print_printCover" style="width:86px">Neuroloogiline leid</td>
            <td class="print-column-1 print_width100px">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$patobj1/ns:effectiveTime"/>
              </xsl:call-template>
            </td>
            <td class="print-column-2">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$patobj2/ns:effectiveTime"/>
              </xsl:call-template>
            </td>
          </tr>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.2']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.2']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Teadvus</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.2']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.2']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.3']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.3']/ns:value">
            <tr>
              <td class="print_medTitle print_printRight print_printLeft print_width86px">Välisfaktorid</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.3']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.3']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='12.12.2' or ns:interpretationCode/@code='13.1.6.2' or ns:interpretationCode/@code='13.1.6.3']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='12.12.2' or ns:interpretationCode/@code='13.1.6.2' or ns:interpretationCode/@code='13.1.6.3']/ns:value">
            <tr>
              <td colspan="3">
                <div class="print_div">
                  <div class="print_objStat print_backTD1 print_div print_printCover print_printTop">
                    <p class="print_rotate print_rotateOrigin print_categoryPupillid">Pupillid</p>
                  </div>
                  <div class="print_div">
                    <table class="print_noLeftBor print_noBotBor print_dataForTable">
                      <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='12.12.2']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='12.12.2']/ns:value">
                        <tr>
                          <td class="print_medTitle print_printCover print_printTop print_width73px">Suurus</td>
                          <td class="print-column-1 print_width100px">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='12.12.2']/ns:value"/>
                            </xsl:call-template>
                          </td>
                          <td class="print-column-2">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='12.12.2']/ns:value"/>
                            </xsl:call-template>
                          </td>
                        </tr>
                      </xsl:if>
                      <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.6.3' and ns:targetSiteCode/@code='368575009']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.6.3' and ns:targetSiteCode/@code='368575009']/ns:value">
                        <tr>
                          <td class="print_medTitle print_printCover print_width73px">valgus(p)</td>
                          <td class="print-column-1 print_width100px">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.6.3' and ns:targetSiteCode/@code='368575009']/ns:value"/>
                            </xsl:call-template>
                          </td>
                          <td class="print-column-2">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.6.3' and ns:targetSiteCode/@code='368575009']/ns:value"/>
                            </xsl:call-template>
                          </td>
                        </tr>
                      </xsl:if>
                      <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.6.3' and ns:targetSiteCode/@code='368597006']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.6.3' and ns:targetSiteCode/@code='368597006']/ns:value">
                        <tr>
                          <td class="print_medTitle print_printCover print_width73px">valgus(v)</td>
                          <td class="print-column-1 print_width100px">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.6.3' and ns:targetSiteCode/@code='368597006']/ns:value"/>
                            </xsl:call-template>
                          </td>
                          <td class="print-column-2">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.6.3' and ns:targetSiteCode/@code='368597006']/ns:value"/>
                            </xsl:call-template>
                          </td>
                        </tr>
                      </xsl:if>
                      <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.6.2']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.6.2']/ns:value">
                        <tr>
                          <td class="print_medTitle print_printCover print_width73px">diferents</td>
                          <td class="print-column-1 print_width100px">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.6.2']/ns:value"/>
                            </xsl:call-template>
                          </td>
                          <td class="print-column-2">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.6.2']/ns:value"/>
                            </xsl:call-template>
                          </td>
                        </tr>
                      </xsl:if>
                    </table>
                  </div>
                </div>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5.1' or ns:interpretationCode/@code='13.1.5.2' or ns:interpretationCode/@code='13.1.5.3' or ns:interpretationCode/@code='13.1.5.5']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.5.1' or ns:interpretationCode/@code='13.1.5.2' or ns:interpretationCode/@code='13.1.5.3' or ns:interpretationCode/@code='13.1.5.5']/ns:value">
            <tr>
              <td colspan="3">
                <div class="print_categoryPadding print_div">
                  <div class="print_objStat print_backTD2 print_div print_printCover print_printTop">
                    <p class="print_rotate print_rotateOrigin print_categoryGKS">GKS</p>
                  </div>
                  <div class="print_div">
                    <table class="print_noLeftBor print_noBotBor print_dataForTable">
                      <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5.1']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.5.1']/ns:value">
                        <tr>
                          <td class="print_medTitle print_printCover print_width73px">silmade avam</td>
                          <td class="print-column-1 print_width100px">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5.1']/ns:value"/>
                            </xsl:call-template>
                          </td>
                          <td class="print-column-2">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.5.1']/ns:value"/>
                            </xsl:call-template>
                          </td>
                        </tr>
                      </xsl:if>
                      <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5.2']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.5.2']/ns:value">
                        <tr>
                          <td class="print_medTitle print_printCover print_width73px">sõnal.kontakt</td>
                          <td class="print-column-1 print_width100px">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5.2']/ns:value"/>
                            </xsl:call-template>
                          </td>
                          <td class="print-column-2">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.5.2']/ns:value"/>
                            </xsl:call-template>
                          </td>
                        </tr>
                      </xsl:if>
                      <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5.3']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.5.3']/ns:value">
                        <tr>
                          <td class="print_medTitle print_printCover print_width73px">motoorika</td>
                          <td class="print-column-1 print_width100px">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5.3']/ns:value"/>
                            </xsl:call-template>
                          </td>
                          <td class="print-column-2">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.5.3']/ns:value"/>
                            </xsl:call-template>
                          </td>
                        </tr>
                      </xsl:if>
                      <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.5']/ns:value">
                        <tr>
                          <td class="print_medTitle print_printCover print_width73px">kokku</td>
                          <td class="print-column-1 print_width100px">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5']/ns:value"/>
                            </xsl:call-template>
                          </td>
                          <td class="print-column-2">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.5']/ns:value"/>
                            </xsl:call-template>
                          </td>
                        </tr>
                      </xsl:if>
                    </table>
                  </div>
                </div>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.7' and ns:targetSiteCode/@code='362626009']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.7' and ns:targetSiteCode/@code='362626009']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">kraniaalnärvid(p)</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.7' and ns:targetSiteCode/@code='362626009']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.7' and ns:targetSiteCode/@code='362626009']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.7' and ns:targetSiteCode/@code='362627000']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.7' and ns:targetSiteCode/@code='362627000']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">kraniaalnärvid(v)</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.7' and ns:targetSiteCode/@code='362627000']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.7' and ns:targetSiteCode/@code='362627000']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.23' and ns:value/@code='A'] or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.23' and ns:value/@code='A']">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Neuroloogiline koldeleid</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.23']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.23']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
        </table>
        <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.9' or ns:interpretationCode/@code='13.1.13' or ns:interpretationCode/@code='13.1.14' or ns:interpretationCode/@code='13.1.15' or ns:interpretationCode/@code='13.1.16' or ns:interpretationCode/@code='13.1.17' or ns:interpretationCode/@code='13.1.18' or ns:interpretationCode/@code='13.1.19' or ns:interpretationCode/@code='13.1.20' or ns:interpretationCode/@code='13.1.21' or ns:interpretationCode/@code='13.1.22'] or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.9' or ns:interpretationCode/@code='13.1.13' or ns:interpretationCode/@code='13.1.14' or ns:interpretationCode/@code='13.1.15' or ns:interpretationCode/@code='13.1.16' or ns:interpretationCode/@code='13.1.17' or ns:interpretationCode/@code='13.1.18' or ns:interpretationCode/@code='13.1.19' or ns:interpretationCode/@code='13.1.20' or ns:interpretationCode/@code='13.1.21' or ns:interpretationCode/@code='13.1.22']">
          <table class="print_noLeftBor print_noBotBor" style="width: 291px;">
            <tr class="print_medTitle print_printCover print_printTop">
              <td class="print_motoorne print_width86px">Motoorne defitsiit</td>
              <td class="print_width100px"></td>
              <td></td>
            </tr>
            <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.9' and ns:targetSiteCode/@code='362728000']/ns:value[not(@code='A')] or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.9' and ns:targetSiteCode/@code='362728000']/ns:value[not(@code='A')]">
              <tr>
                <td class="print_medTitle print_printCover print_width86px">parem käsi</td>
                <td class="print-column-1 print_width100px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.9' and ns:targetSiteCode/@code='362728000']/ns:value[not(@code='A')]"/>
                  </xsl:call-template>
                </td>
                <td class="print-column-2">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.9' and ns:targetSiteCode/@code='362728000']/ns:value[not(@code='A')]"/>
                  </xsl:call-template>
                </td>
              </tr>
            </xsl:if>
            <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.9' and ns:targetSiteCode/@code='362784000']/ns:value[not(@code='A')] or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.9' and ns:targetSiteCode/@code='362784000']/ns:value[not(@code='A')]">
              <tr>
                <td class="print_medTitle print_printCover print_width86px">parem jalg</td>
                <td class="print-column-1 print_width100px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.9' and ns:targetSiteCode/@code='362784000']/ns:value[not(@code='A')]"/>
                  </xsl:call-template>
                </td>
                <td class="print-column-2">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.9' and ns:targetSiteCode/@code='362784000']/ns:value[not(@code='A')]"/>
                  </xsl:call-template>
                </td>
              </tr>
            </xsl:if>
            <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.9' and ns:targetSiteCode/@code='362729008']/ns:value[not(@code='A')] or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.9' and ns:targetSiteCode/@code='362729008']/ns:value[not(@code='A')]">
              <tr>
                <td class="print_medTitle print_printCover print_width86px">vasak käsi</td>
                <td class="print-column-1 print_width100px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.9' and ns:targetSiteCode/@code='362729008']/ns:value[not(@code='A')]"/>
                  </xsl:call-template>
                </td>
                <td class="print-column-2">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.9' and ns:targetSiteCode/@code='362729008']/ns:value[not(@code='A')]"/>
                  </xsl:call-template>
                </td>
              </tr>
            </xsl:if>
            <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.9' and ns:targetSiteCode/@code='362785004']/ns:value[not(@code='A')] or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.9' and ns:targetSiteCode/@code='362785004']/ns:value[not(@code='A')]">
              <tr>
                <td class="print_medTitle print_printCover print_width86px">vasak jalg</td>
                <td class="print-column-1 print_width100px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.9' and ns:targetSiteCode/@code='362785004']/ns:value[not(@code='A')]"/>
                  </xsl:call-template>
                </td>
                <td class="print-column-2">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.9' and ns:targetSiteCode/@code='362785004']/ns:value[not(@code='A')]"/>
                  </xsl:call-template>
                </td>
              </tr>
            </xsl:if>
            <xsl:if test="count($patobj1//ns:observation[ns:interpretationCode/@code='13.1.9']/ns:value[@code='A']) = 4 and (not($patobj2) or count($patobj2//ns:observation[ns:interpretationCode/@code='13.1.9']/ns:value[@code='A']) = 4)">
              <tr>
                <td class="print_medTitle print_printCover print_width86px">Motoorne defitsiit</td>
                <td class="print-column-1 print_width100px">Puudub</td>
                <td class="print-column-2">
                  <xsl:if test="count($patobj2//ns:observation[ns:interpretationCode/@code='13.1.9']/ns:value[@code='A']) = 4">
                    <xsl:text>Puudub</xsl:text>
                  </xsl:if>
                </td>
              </tr>
            </xsl:if>
            <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.13']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.13']/ns:value">
              <tr>
                <td class="print_medTitle print_printCover print_width86px">afaasia</td>
                <td class="print-column-1 print_width100px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.13']/ns:value"/>
                  </xsl:call-template>
                </td>
                <td class="print-column-2">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.13']/ns:value"/>
                  </xsl:call-template>
                </td>
              </tr>
            </xsl:if>
            <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.14']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.14']/ns:value">
              <tr>
                <td class="print_medTitle print_printCover print_width86px">Babinski refleks</td>
                <td class="print-column-1 print_width100px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.14']/ns:value"/>
                  </xsl:call-template>
                </td>
                <td class="print-column-2">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.14']/ns:value"/>
                  </xsl:call-template>
                </td>
              </tr>
            </xsl:if>
            <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.15']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.15']/ns:value">
              <tr>
                <td class="print_medTitle print_printCover print_width86px">m. ärritusnähud</td>
                <td class="print-column-1 print_width100px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.15']/ns:value"/>
                  </xsl:call-template>
                </td>
                <td class="print-column-2">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.15']/ns:value"/>
                  </xsl:call-template>
                </td>
              </tr>
            </xsl:if>
            <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.16']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.16']/ns:value">
              <tr>
                <td class="print_medTitle print_printCover print_width86px">nüstagmid</td>
                <td class="print-column-1 print_width100px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.16']/ns:value"/>
                  </xsl:call-template>
                </td>
                <td class="print-column-2">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.16']/ns:value"/>
                  </xsl:call-template>
                </td>
              </tr>
            </xsl:if>
            <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.17']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.17']/ns:value">
              <tr>
                <td class="print_medTitle print_printCover print_width86px">tasakaaluhäired</td>
                <td class="print-column-1 print_width100px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.17']/ns:value"/>
                  </xsl:call-template>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.17']/ns:text"/>
                    <xsl:with-param name="prefix"><xsl:text> </xsl:text></xsl:with-param>
                  </xsl:call-template>
                </td>
                <td class="print-column-2">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.17']/ns:value"/>
                  </xsl:call-template>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.17']/ns:text"/>
                    <xsl:with-param name="prefix"><xsl:text> </xsl:text></xsl:with-param>
                  </xsl:call-template>
                </td>
              </tr>
            </xsl:if>
            <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.18']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.18']/ns:value">
              <tr>
                <td class="print_medTitle print_printCover print_width86px">prillhematoom</td>
                <td class="print-column-1 print_width100px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.18']/ns:value"/>
                  </xsl:call-template>
                </td>
                <td class="print-column-2">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.18']/ns:value"/>
                  </xsl:call-template>
                </td>
              </tr>
            </xsl:if>
            <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.19']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.19']/ns:value">
              <tr>
                <td class="print_medTitle print_printCover print_width86px">parasteesiad</td>
                <td class="print-column-1 print_width100px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.19']/ns:value"/>
                  </xsl:call-template>
                </td>
                <td class="print-column-2">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.19']/ns:value"/>
                  </xsl:call-template>
                </td>
              </tr>
            </xsl:if>
            <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.20']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.20']/ns:value">
              <tr>
                <td class="print_medTitle print_printCover print_width86px">tundlikkush.piir</td>
                <td class="print-column-1 print_width100px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.20']/ns:value"/>
                  </xsl:call-template>
                </td>
                <td class="print-column-2">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.20']/ns:value"/>
                  </xsl:call-template>
                </td>
              </tr>
            </xsl:if>
            <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.21']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.21']/ns:value">
              <tr>
                <td class="print_medTitle print_printCover print_width86px">kestev krabmihoog</td>
                <td class="print-column-1 print_width100px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.21']/ns:value"/>
                  </xsl:call-template>
                </td>
                <td class="print-column-2">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.21']/ns:value"/>
                  </xsl:call-template>
                </td>
              </tr>
            </xsl:if>
            <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.22']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.22']/ns:value">
              <tr>
                <td class="print_medTitle print_printRight print_printLeft print_width86px">muu neur leid</td>
                <td class="print-column-1 print_width100px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.22']/ns:value"/>
                  </xsl:call-template>
                </td>
                <td class="print-column-2">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.22']/ns:value"/>
                  </xsl:call-template>
                </td>
              </tr>
            </xsl:if>
          </table>
        </xsl:if>
    </div>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="Hemodünaamika">
    <xsl:variable name="patobj" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.3']"/>
    <xsl:variable name="patobj1">
      <xsl:choose>
        <xsl:when test="$patobj[not(ns:observation/ns:effectiveTime)]">
          <xsl:copy-of select="$patobj[last()]/ns:observation"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:for-each select="$patobj/ns:observation/ns:effectiveTime">
            <xsl:sort select="@value" data-type="number" order="ascending"/>
            <xsl:if test="position() = 1">
              <xsl:variable name="c" select="."/>
              <xsl:copy-of select="$patobj/ns:observation[ns:effectiveTime/@value = $c/@value][1]"/>
            </xsl:if>
          </xsl:for-each>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="patobj2">
      <xsl:if test="count($patobj/ns:observation) > 1">
        <xsl:choose>
          <xsl:when test="$patobj[not(ns:observation/ns:effectiveTime)]">
            <xsl:copy-of select="$patobj[1]/ns:observation"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:for-each select="$patobj/ns:observation/ns:effectiveTime">
              <xsl:sort select="@value" data-type="number" order="descending"/>
              <xsl:if test="position() = 1">
                <xsl:variable name="c" select="."/>
                <xsl:copy-of select="$patobj/ns:observation[ns:effectiveTime/@value = $c/@value][1]"/>
              </xsl:if>
            </xsl:for-each>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:if>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="system-property('xsl:vendor') = 'Microsoft'">
        <xsl:call-template name="Hemodünaamika2">
          <xsl:with-param name="patobj1" select="msxsl:node-set($patobj1)/node()"/>
          <xsl:with-param name="patobj2" select="msxsl:node-set($patobj2)/node()"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="Hemodünaamika2">
          <xsl:with-param name="patobj1" select="exsl:node-set($patobj1)/node()"/>
          <xsl:with-param name="patobj2" select="exsl:node-set($patobj2)/node()"/>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  <xsl:template name="Hemodünaamika2">
    <xsl:param name="patobj1"></xsl:param>
    <xsl:param name="patobj2"></xsl:param>
    <!--
    <xsl:variable name="patobj1" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.3'][last()]/ns:observation"/>
    <xsl:variable name="patobj2" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.3'][position() = 1 and last() > 1]/ns:observation"/>
    -->
    <xsl:if test="$patobj1 or $patobj2">
      <div class="print_dataForTable print_div print-hemodünaamika"> 
        <table class="print_noLeftBor print_noBotBor" style="width: 291px;">
          <tr class="print_medTitle print_printCover print_printTop print_bold">
            <td class="print_hemodynaamika print_width86px">Hemodünaamika</td>
            <td class="print-column-1 print_width100px">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$patobj1/ns:effectiveTime"/>
              </xsl:call-template>
            </td>
            <td class="print-column-2">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$patobj2/ns:effectiveTime"/>
              </xsl:call-template>
            </td>
          </tr>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='12.24.8.1']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='12.24.8.1']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Vererõhk</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='12.24.8.1']/ns:value/@value"/>
                </xsl:call-template>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="prefix">/</xsl:with-param>
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='12.24.8.2']/ns:value/@value"/>
                </xsl:call-template>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="prefix"> keskm </xsl:with-param>
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.3.2.3']/ns:value/@value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='12.24.8.1']/ns:value/@value"/>
                </xsl:call-template>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="prefix">/</xsl:with-param>
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='12.24.8.2']/ns:value/@value"/>
                </xsl:call-template>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="prefix"> keskm </xsl:with-param>
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.3.2.3']/ns:value/@value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.3.3.1']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.3.3.1']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Pulsi sagedus</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.3.3.1']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.3.3.1']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.3.3.2']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.3.3.2']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Pulsi regulaarsus</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.3.3.2']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.3.3.2']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.3.3.3']/ns:value or patobj2//ns:observation[ns:interpretationCode/@code='13.3.3.3']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">pulsi defitsiit</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.3.3.3']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.3.3.3']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.3.4']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.3.4']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Kardiomonit leid</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.3.4']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.3.4']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.3.5']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.3.5']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">EKG leid</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.3.5']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.3.5']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
        </table>
    </div>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="Hingamine">
    <xsl:variable name="patobj" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.2']"/>
    <xsl:variable name="patobj1">
      <xsl:choose>
        <xsl:when test="$patobj[not(ns:observation/ns:effectiveTime)]">
          <xsl:copy-of select="$patobj[last()]/ns:observation"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:for-each select="$patobj/ns:observation/ns:effectiveTime">
            <xsl:sort select="@value" data-type="number" order="ascending"/>
            <xsl:if test="position() = 1">
              <xsl:variable name="c" select="."/>
              <xsl:copy-of select="$patobj/ns:observation[ns:effectiveTime/@value = $c/@value][1]"/>
            </xsl:if>
          </xsl:for-each>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="patobj2">
      <xsl:if test="count($patobj/ns:observation) > 1">
        <xsl:choose>
          <xsl:when test="$patobj[not(ns:observation/ns:effectiveTime)]">
            <xsl:copy-of select="$patobj[1]/ns:observation"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:for-each select="$patobj/ns:observation/ns:effectiveTime">
              <xsl:sort select="@value" data-type="number" order="descending"/>
              <xsl:if test="position() = 1">
                <xsl:variable name="c" select="."/>
                <xsl:copy-of select="$patobj/ns:observation[ns:effectiveTime/@value = $c/@value][1]"/>
              </xsl:if>
            </xsl:for-each>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:if>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="system-property('xsl:vendor') = 'Microsoft'">
        <xsl:call-template name="Hingamine2">
          <xsl:with-param name="patobj1" select="msxsl:node-set($patobj1)/node()"/>
          <xsl:with-param name="patobj2" select="msxsl:node-set($patobj2)/node()"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="Hingamine2">
          <xsl:with-param name="patobj1" select="exsl:node-set($patobj1)/node()"/>
          <xsl:with-param name="patobj2" select="exsl:node-set($patobj2)/node()"/>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  <xsl:template name="Hingamine2">
    <xsl:param name="patobj1"></xsl:param>
    <xsl:param name="patobj2"></xsl:param>
    <!--
    <xsl:variable name="patobj1" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.2'][last()]/ns:observation"/>
    <xsl:variable name="patobj2" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.2'][position() = 1 and last() > 1]/ns:observation"/>
    -->
    <xsl:if test="$patobj1 or $patobj2">
      <div class="print_dataForTable print_div print-hingamine">
        <table class="print_noLeftBor print_noBotBor" style="width: 291px;">
          <tr class="print_medTitle print_printCover print_printTop print_bold">
            <td class="print_hingamine">Hingamine</td>
            <td class="print-column-1 print_width100px">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$patobj1/ns:effectiveTime"/>
              </xsl:call-template>
            </td>
            <td class="print-column-2">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$patobj2/ns:effectiveTime"/>
              </xsl:call-template>
            </td>
          </tr>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.2.2']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.2.2']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Sageduse tase</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.2.2']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.2.2']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.2.3']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.2.3']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Sagedus(korda/min)</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.2.3']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.2.3']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.2.4']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.2.4']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Hingamisteed lahti</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.2.4']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.2.4']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.2.5']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.2.5']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Kunst ventilatsioonil</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.2.5']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.2.5']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.2.8']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.2.8']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">EtCO2(mmHg)</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.2.8']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.2.8']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.2.6.2']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.2.6.2']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">SpO2(%)</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.2.6.2']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.2.6.2']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='12.18.2.1']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='12.18.2.1']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">O2(l/min)</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='12.18.2.1']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='12.18.2.1']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.2.7' and ns:targetSiteCode/@code='361967000']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.2.7' and ns:targetSiteCode/@code='361967000']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Kopsuleid(parem)</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.2.7' and ns:targetSiteCode/@code='361967000']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.2.7' and ns:targetSiteCode/@code='361967000']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.2.7' and ns:targetSiteCode/@code='361982005']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.2.7' and ns:targetSiteCode/@code='361982005']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Kopsuleid(vasak)</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.2.7' and ns:targetSiteCode/@code='361982005']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.2.7' and ns:targetSiteCode/@code='361982005']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
        </table>
    </div>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="TeisedElutähtsadNäitajad">
    <xsl:variable name="patobj" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.4']"/>
    <xsl:variable name="patobj1">
      <xsl:choose>
        <xsl:when test="$patobj[not(ns:observation/ns:effectiveTime)]">
          <xsl:copy-of select="$patobj[last()]/ns:observation"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:for-each select="$patobj/ns:observation/ns:effectiveTime">
            <xsl:sort select="@value" data-type="number" order="ascending"/>
            <xsl:if test="position() = 1">
              <xsl:variable name="c" select="."/>
              <xsl:copy-of select="$patobj/ns:observation[ns:effectiveTime/@value = $c/@value][1]"/>
            </xsl:if>
          </xsl:for-each>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="patobj2">
      <xsl:if test="count($patobj/ns:observation) > 1">
        <xsl:choose>
          <xsl:when test="$patobj[not(ns:observation/ns:effectiveTime)]">
            <xsl:copy-of select="$patobj[1]/ns:observation"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:for-each select="$patobj/ns:observation/ns:effectiveTime">
              <xsl:sort select="@value" data-type="number" order="descending"/>
              <xsl:if test="position() = 1">
                <xsl:variable name="c" select="."/>
                <xsl:copy-of select="$patobj/ns:observation[ns:effectiveTime/@value = $c/@value][1]"/>
              </xsl:if>
            </xsl:for-each>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:if>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="system-property('xsl:vendor') = 'Microsoft'">
        <xsl:call-template name="TeisedElutähtsadNäitajad2">
          <xsl:with-param name="patobj1" select="msxsl:node-set($patobj1)/node()"/>
          <xsl:with-param name="patobj2" select="msxsl:node-set($patobj2)/node()"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="TeisedElutähtsadNäitajad2">
          <xsl:with-param name="patobj1" select="exsl:node-set($patobj1)/node()"/>
          <xsl:with-param name="patobj2" select="exsl:node-set($patobj2)/node()"/>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  <xsl:template name="TeisedElutähtsadNäitajad2">
    <xsl:param name="patobj1"></xsl:param>
    <xsl:param name="patobj2"></xsl:param>
    <!--
    <xsl:variable name="patobj1" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.4'][last()]/ns:observation"/>
    <xsl:variable name="patobj2" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.4'][position() = 1 and last() > 1]/ns:observation"/>
    -->
    <xsl:if test="$patobj1 or $patobj2">
      <div class="print_dataForTable print_div print-teised-elutähtsad-näitajad">
        <table class="print_noLeftBor print_noBotBor" style="width: 291px;">
          <tr class="print_medTitle bold print_printCover print_printTop print_bold">
            <td class="print_teisednaitajad">Teised näitajad</td>
            <td class="print-column-1 print_width100px">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$patobj1/ns:effectiveTime"/>
              </xsl:call-template>
            </td>
            <td class="print-column-2">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$patobj2/ns:effectiveTime"/>
              </xsl:call-template>
            </td>
          </tr>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.4.2']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.4.2']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Veresuhkur(mmol/l)</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.4.2']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.4.2']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.4.3']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.4.3']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Temperatuur(cel)</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.4.3']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.4.3']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.4.3']/ns:methodCode or $patobj2//ns:observation[ns:interpretationCode/@code='13.4.3']/ns:methodCode">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Mõõtmise koht</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.4.3']/ns:methodCode"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.4.3']/ns:methodCode"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.4.5']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.4.5']/ns:value">
            <tr>
              <td class="print_medTitle print_printRight print_printLeft print_width86px">VAS</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.4.5']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.4.5']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.4.6.1' or ns:interpretationCode/@code='13.1.5.2' or ns:interpretationCode/@code='13.1.5.3' or ns:interpretationCode/@code='13.1.5.4' or ns:interpretationCode/@code='13.1.5.5' or ns:interpretationCode/@code='13.4.6']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.4.6.1' or ns:interpretationCode/@code='13.1.5.2' or ns:interpretationCode/@code='13.1.5.3' or ns:interpretationCode/@code='13.1.5.4' or ns:interpretationCode/@code='13.1.5.5' or ns:interpretationCode/@code='13.4.6']/ns:value">
            <tr>
              <td colspan="3">
                <div class="print_div">
                  <div class="print_objStat print_backTD1 print_div print_printCover print_printTop">
                    <p class="print_rotate print_rotateOrigin print_categoryApgar">Apgar</p>
                  </div>
                  <div class="print_div">
                    <table class="print_noLeftBor print_noBotBor print_dataForTable">
                      <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.4.6.1']/ns:value">
                        <tr>
                          <td class="print_medTitle print_printCover print_printTop print_width73px">süd.löögisagedus</td>
                          <td class="print-column-1 print_width100px">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.4.6.1']/ns:value"/>
                            </xsl:call-template>
                          </td>
                          <td class="print-column-2">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.4.6.1']/ns:value"/>
                            </xsl:call-template>
                          </td>
                        </tr>
                      </xsl:if>
                      <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5.2']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.5.2']/ns:value">
                        <tr>
                          <td class="print_medTitle print_printCover print_width73px">hingamine</td>
                          <td class="print-column-1 print_width100px">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5.2']/ns:value"/>
                            </xsl:call-template>
                          </td>
                          <td class="print-column-2">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.5.2']/ns:value"/>
                            </xsl:call-template>
                          </td>
                        </tr>
                      </xsl:if>
                      <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5.3']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.5.3']/ns:value">
                        <tr>
                          <td class="print_medTitle print_printCover print_width73px">lihastoonus</td>
                          <td class="print-column-1 print_width100px">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5.3']/ns:value"/>
                            </xsl:call-template>
                          </td>
                          <td class="print-column-2">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.5.3']/ns:value"/>
                            </xsl:call-template>
                          </td>
                        </tr>
                      </xsl:if>
                      <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5.4']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.5.4']/ns:value">
                        <tr>
                          <td class="print_medTitle print_printCover print_width73px">reflektoorne</td>
                          <td class="print-column-1 print_width100px">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5.4']/ns:value"/>
                            </xsl:call-template>
                          </td>
                          <td class="print-column-2">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.5.4']/ns:value"/>
                            </xsl:call-template>
                          </td>
                        </tr>
                      </xsl:if>
                      <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5.5']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.1.5.5']/ns:value">
                        <tr>
                          <td class="print_medTitle print_printCover print_width73px">nahavärvus</td>
                          <td class="print-column-1 print_width100px">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.1.5.5']/ns:value"/>
                            </xsl:call-template>
                          </td>
                          <td class="print-column-2">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.1.5.5']/ns:value"/>
                            </xsl:call-template>
                          </td>
                        </tr>
                      </xsl:if>
                      <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.4.6']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.4.6']/ns:value">
                        <tr>
                          <td class="print_medTitle print_printCover print_width73px">kokku</td>
                          <td class="print-column-1 print_width100px">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.4.6']/ns:value"/>
                            </xsl:call-template>
                          </td>
                          <td class="print-column-2">
                            <xsl:call-template name="Väärtus">
                              <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.4.6']/ns:value"/>
                            </xsl:call-template>
                          </td>
                        </tr>
                      </xsl:if>
                    </table>
                  </div>
                </div>
              </td>
            </tr>
          </xsl:if>
        </table>
    </div>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="Nahk">
    <xsl:variable name="patobj" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.5']"/>
    <xsl:variable name="patobj1">
      <xsl:choose>
        <xsl:when test="$patobj[not(ns:observation/ns:effectiveTime)]">
          <xsl:copy-of select="$patobj[last()]/ns:observation"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:for-each select="$patobj/ns:observation/ns:effectiveTime">
            <xsl:sort select="@value" data-type="number" order="ascending"/>
            <xsl:if test="position() = 1">
              <xsl:variable name="c" select="."/>
              <xsl:copy-of select="$patobj/ns:observation[ns:effectiveTime/@value = $c/@value][1]"/>
            </xsl:if>
          </xsl:for-each>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="patobj2">
      <xsl:if test="count($patobj/ns:observation) > 1">
        <xsl:choose>
          <xsl:when test="$patobj[not(ns:observation/ns:effectiveTime)]">
            <xsl:copy-of select="$patobj[1]/ns:observation"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:for-each select="$patobj/ns:observation/ns:effectiveTime">
              <xsl:sort select="@value" data-type="number" order="descending"/>
              <xsl:if test="position() = 1">
                <xsl:variable name="c" select="."/>
                <xsl:copy-of select="$patobj/ns:observation[ns:effectiveTime/@value = $c/@value][1]"/>
              </xsl:if>
            </xsl:for-each>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:if>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="system-property('xsl:vendor') = 'Microsoft'">
        <xsl:call-template name="Nahk2">
          <xsl:with-param name="patobj1" select="msxsl:node-set($patobj1)/node()"/>
          <xsl:with-param name="patobj2" select="msxsl:node-set($patobj2)/node()"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="Nahk2">
          <xsl:with-param name="patobj1" select="exsl:node-set($patobj1)/node()"/>
          <xsl:with-param name="patobj2" select="exsl:node-set($patobj2)/node()"/>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  <xsl:template name="Nahk2">
    <xsl:param name="patobj1"></xsl:param>
    <xsl:param name="patobj2"></xsl:param>
    <!--
    <xsl:variable name="patobj1" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.5'][last()]/ns:observation"/>
    <xsl:variable name="patobj2" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.5'][position() = 1 and last() > 1]/ns:observation"/>
    -->
    <xsl:if test="$patobj1 or $patobj2">
      <div class="print_dataForTable print_div print-nahk">
        <table class="print_noBotBor print_noLeftBor" style="width: 291px;">
          <tr class="print_medTitle print_printCover print_printTop print_bold">
            <td style="width:86px">Nahk</td>
            <td class="print-column-1 print_width100px">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$patobj1/ns:effectiveTime"/>
              </xsl:call-template>
            </td>
            <td class="print-column-2">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$patobj2/ns:effectiveTime"/>
              </xsl:call-template>
            </td>
          </tr>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.5.2.1']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.5.2.1']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">värvus</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.5.2.1']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.5.2.1']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.5.2.2']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.5.2.2']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">niiskus</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.5.2.2']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.5.2.2']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.5.2.3']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.5.2.3']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">temperatuur</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.5.2.3']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.5.2.3']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.5.2.4']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.5.2.4']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">muu</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.5.2.4']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.5.2.4']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
        </table>
      </div>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="KõhuPalpatsioon">
    <xsl:variable name="patobj" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.6']"/>
    <xsl:variable name="patobj1">
      <xsl:choose>
        <xsl:when test="$patobj[not(ns:observation/ns:effectiveTime)]">
          <xsl:copy-of select="$patobj[last()]/ns:observation"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:for-each select="$patobj/ns:observation/ns:effectiveTime">
            <xsl:sort select="@value" data-type="number" order="ascending"/>
            <xsl:if test="position() = 1">
              <xsl:variable name="c" select="."/>
              <xsl:copy-of select="$patobj/ns:observation[ns:effectiveTime/@value = $c/@value][1]"/>
            </xsl:if>
          </xsl:for-each>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="patobj2">
      <xsl:if test="count($patobj/ns:observation) > 1">
        <xsl:choose>
          <xsl:when test="$patobj[not(ns:observation/ns:effectiveTime)]">
            <xsl:copy-of select="$patobj[1]/ns:observation"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:for-each select="$patobj/ns:observation/ns:effectiveTime">
              <xsl:sort select="@value" data-type="number" order="descending"/>
              <xsl:if test="position() = 1">
                <xsl:variable name="c" select="."/>
                <xsl:copy-of select="$patobj/ns:observation[ns:effectiveTime/@value = $c/@value][1]"/>
              </xsl:if>
            </xsl:for-each>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:if>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="system-property('xsl:vendor') = 'Microsoft'">
        <xsl:call-template name="KõhuPalpatsioon2">
          <xsl:with-param name="patobj1" select="msxsl:node-set($patobj1)/node()"/>
          <xsl:with-param name="patobj2" select="msxsl:node-set($patobj2)/node()"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="KõhuPalpatsioon2">
          <xsl:with-param name="patobj1" select="exsl:node-set($patobj1)/node()"/>
          <xsl:with-param name="patobj2" select="exsl:node-set($patobj2)/node()"/>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  <xsl:template name="KõhuPalpatsioon2">
    <xsl:param name="patobj1"></xsl:param>
    <xsl:param name="patobj2"></xsl:param>
    <!--
    <xsl:variable name="patobj1" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.6'][last()]/ns:observation"/>
    <xsl:variable name="patobj2" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.6'][position() = 1 and last() > 1]/ns:observation"/>
    -->
    <xsl:if test="$patobj1 or $patobj2">
      <div class="print_dataForTable print_div print-kõhu-palpatsioon">
        <table class="print_noBotBor print_noLeftBor" style="width: 291px;">
          <tr class="print_medTitle print_printCover print_printTop print_bold">
            <td class="print_bold print_palpatsioon">Kõhu palpatsioon</td>
            <td class="print-column-1 print_width100px">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$patobj1/ns:effectiveTime"/>
              </xsl:call-template>
            </td>
            <td class="print-column-2">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$patobj2/ns:effectiveTime"/>
              </xsl:call-template>
            </td>
          </tr>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.6.2.1'] or $patobj2//ns:observation[ns:interpretationCode/@code='13.6.2.1']">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Kõhu leid</td>
              <td class="print-column-1 print_width100px">
                <xsl:for-each select="$patobj1//ns:observation[ns:interpretationCode/@code='13.6.2.1']">
                  <xsl:if test="position() > 1">; </xsl:if>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="ns:targetSiteCode"/>
                    <xsl:with-param name="prefix">(</xsl:with-param>
                    <xsl:with-param name="suffix">) </xsl:with-param>
                    <xsl:with-param name="separator">, </xsl:with-param>
                  </xsl:call-template>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="ns:value"/>
                    <xsl:with-param name="separator">, </xsl:with-param>
                  </xsl:call-template>
                </xsl:for-each>
              </td>
              <td class="print-column-2">
                <xsl:for-each select="$patobj2//ns:observation[ns:interpretationCode/@code='13.6.2.1']">
                  <xsl:if test="position() > 1">; </xsl:if>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="ns:targetSiteCode"/>
                    <xsl:with-param name="prefix">(</xsl:with-param>
                    <xsl:with-param name="suffix">) </xsl:with-param>
                    <xsl:with-param name="separator">, </xsl:with-param>
                  </xsl:call-template>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="ns:value"/>
                    <xsl:with-param name="separator">, </xsl:with-param>
                  </xsl:call-template>
                </xsl:for-each>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.6.3']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.6.3']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Per. ärritusnähud</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.6.3']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.6.3']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.6.4']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.6.4']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Veriroe</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.6.4']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.6.4']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.6.7']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.6.7']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Veriokse</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.6.7']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.6.7']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.6.5']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.6.5']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Peristaltika</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.6.5']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.6.5']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
          <xsl:if test="$patobj1//ns:observation[ns:interpretationCode/@code='13.6.6']/ns:value or $patobj2//ns:observation[ns:interpretationCode/@code='13.6.6']/ns:value">
            <tr>
              <td class="print_medTitle print_printCover print_width86px">Kõht esilevõlvunud</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1//ns:observation[ns:interpretationCode/@code='13.6.6']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2//ns:observation[ns:interpretationCode/@code='13.6.6']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
        </table>
      </div>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="MuuObjektiivneLeid">
    <xsl:variable name="patobj" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.7']"/>
    <xsl:variable name="patobj1">
      <xsl:choose>
        <xsl:when test="$patobj[not(ns:observation/ns:effectiveTime)]">
          <xsl:copy-of select="$patobj[last()]/ns:observation"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:for-each select="$patobj/ns:observation/ns:effectiveTime">
            <xsl:sort select="@value" data-type="number" order="ascending"/>
            <xsl:if test="position() = 1">
              <xsl:variable name="c" select="."/>
              <xsl:copy-of select="$patobj/ns:observation[ns:effectiveTime/@value = $c/@value][1]"/>
            </xsl:if>
          </xsl:for-each>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="patobj2">
      <xsl:if test="count($patobj/ns:observation) > 1">
        <xsl:choose>
          <xsl:when test="$patobj[not(ns:observation/ns:effectiveTime)]">
            <xsl:copy-of select="$patobj[1]/ns:observation"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:for-each select="$patobj/ns:observation/ns:effectiveTime">
              <xsl:sort select="@value" data-type="number" order="descending"/>
              <xsl:if test="position() = 1">
                <xsl:variable name="c" select="."/>
                <xsl:copy-of select="$patobj/ns:observation[ns:effectiveTime/@value = $c/@value][1]"/>
              </xsl:if>
            </xsl:for-each>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:if>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="system-property('xsl:vendor') = 'Microsoft'">
        <xsl:call-template name="MuuObjektiivneLeid2">
          <xsl:with-param name="patobj1" select="msxsl:node-set($patobj1)/node()"/>
          <xsl:with-param name="patobj2" select="msxsl:node-set($patobj2)/node()"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="MuuObjektiivneLeid2">
          <xsl:with-param name="patobj1" select="exsl:node-set($patobj1)/node()"/>
          <xsl:with-param name="patobj2" select="exsl:node-set($patobj2)/node()"/>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  <xsl:template name="MuuObjektiivneLeid2">
    <xsl:param name="patobj1"></xsl:param>
    <xsl:param name="patobj2"></xsl:param>
    <!--
    <xsl:variable name="patobj1" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.7'][last()]/ns:observation"/>
    <xsl:variable name="patobj2" select="//ns:section[ns:code/@code='PATOBJ']/ns:entry[ns:observation/ns:interpretationCode/@code='13.7'][position() = 1 and last() > 1]/ns:observation"/>
    -->
    <xsl:if test="$patobj1 or $patobj2">
      <div class="print_dataForTable print_div print-muu-objektiivne-leid">
        <table class="print_noBotBor print_noLeftBor" style="width: 292px">
          <tr class="print_medTitle print_bold">
            <td style="width:86px">Muu objektiivne leid</td>
            <td class="print-column-1 print_width100px">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$patobj1/ns:effectiveTime"/>
              </xsl:call-template>
            </td>
            <td class="print-column-2">
              <xsl:call-template name="Väärtus">
                <xsl:with-param name="väärtus" select="$patobj2/ns:effectiveTime"/>
              </xsl:call-template>
            </td>
          </tr>
          <xsl:if test="$patobj1/ns:value or $patobj2/ns:value">
            <tr>
              <td class="print_medTitle print_width86px">Kirjeldus</td>
              <td class="print-column-1 print_width100px">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj1/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print-column-2">
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$patobj2/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </xsl:if>
        </table>
      </div>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="Protseduurid">
    <xsl:variable name="protseduurid">
      <xsl:for-each select="//ns:section[ns:code/@code='AMBULANCEPROC']/ns:entry/ns:procedure">
        <xsl:sort select="ns:code/@code" order="ascending"/>
        <xsl:copy-of select="."/>
      </xsl:for-each>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="system-property('xsl:vendor') = 'Microsoft'">
        <xsl:call-template name="Protseduurid2">
          <xsl:with-param name="protseduurid" select="msxsl:node-set($protseduurid)/node()"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="Protseduurid2">
          <xsl:with-param name="protseduurid" select="exsl:node-set($protseduurid)/node()"/>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  <xsl:template name="Protseduurid2">
    <xsl:param name="protseduurid"/>
    <xsl:if test="$protseduurid">
      <div class="print_borderTop print_div print-protseduurid">
        <table class="print_noLeftBor">
          <tr>
            <td>
              <span class="print_medTitle print_finalInfoTD print_bold print_printBotRight" style="padding-right:5px;">Protseduurid</span>
              <xsl:for-each select="$protseduurid">
                <xsl:variable name="protseduur" select="."/>
                <xsl:variable name="position" select="position()"/>
                <xsl:choose>
                  <!-- Defibrilleerimine -->
                  <xsl:when test="ns:code/@code='12.14'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:text> (Kordade arv: </xsl:text><xsl:value-of select="sum(.//ns:observation[ns:interpretationCode/@code='16.45']/ns:value/@value)"/><xsl:text>)</xsl:text>
                  </xsl:when>
                  <!-- Kardioversioon -->
                  <xsl:when test="ns:code/@code='16.8'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:text> (Kordade arv: </xsl:text><xsl:value-of select="sum(.//ns:observation[ns:interpretationCode/@code='16.45']/ns:value/@value)"/><xsl:text>)</xsl:text>
                  </xsl:when>
                  <!-- Veresuhkru määramine -->
                  <xsl:when test="ns:code/@code='16.15'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:if test=".//ns:observation[ns:interpretationCode/@code='16.45']/ns:value/@value > '1'">
                      <xsl:text> (Kordade arv: </xsl:text><xsl:value-of select=".//ns:observation[ns:interpretationCode/@code='16.45']/ns:value/@value"/><xsl:text>)</xsl:text>
                    </xsl:if>
                  </xsl:when>
                  <!-- Temperatuuri mõõtmine -->
                  <xsl:when test="ns:code/@code='16.16'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:if test=".//ns:observation[ns:interpretationCode/@code='16.45']/ns:value/@value > '1'">
                      <xsl:text> (Kordade arv: </xsl:text><xsl:value-of select=".//ns:observation[ns:interpretationCode/@code='16.45']/ns:value/@value"/><xsl:text>)</xsl:text>
                    </xsl:if>
                  </xsl:when>
                  <!-- Hapnikravi -->
                  <xsl:when test="ns:code/@code='16.17'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:for-each select=".//ns:observation[ns:interpretationCode/@code='12.18.2.1']/ns:value">
                      <xsl:text> (Manustamise kogus: </xsl:text><xsl:value-of select="@value"/><xsl:text> </xsl:text><xsl:value-of select="@unit"/><xsl:text>)</xsl:text>
                    </xsl:for-each>
                  </xsl:when>
                  <!-- Aspireerimine -->
                  <xsl:when test="ns:code/@code='16.25'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:if test=".//ns:targetSiteCode">
                      <xsl:text> (Koht: </xsl:text><xsl:call-template name="VäärtusList"><xsl:with-param name="väärtus" select=".//ns:targetSiteCode"/></xsl:call-template><xsl:text>)</xsl:text>
                    </xsl:if>
                  </xsl:when>
                  <!-- PEEP klapi kasutamine -->
                  <xsl:when test="ns:code/@code='16.27'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:if test=".//ns:observation[ns:interpretationCode/@code='16.27']/ns:value">
                      <xsl:text> (</xsl:text><xsl:call-template name="Väärtus"><xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='16.27']/ns:value"/></xsl:call-template><xsl:text>)</xsl:text>
                    </xsl:if>
                  </xsl:when>
                  <!-- Kopsude kunstlik ventilatsioon -->
                  <xsl:when test="ns:code/@code='16.28'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:text> (</xsl:text>
                    <xsl:call-template name="VäärtusList">
                      <xsl:with-param name="prefix">Meetod: </xsl:with-param>
                      <xsl:with-param name="väärtus" select=".//ns:methodCode"/>
                    </xsl:call-template>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="prefix">; Hingamisaparaadi töörežiim: </xsl:with-param>
                      <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='16.28.2.1']/ns:value"/>
                    </xsl:call-template>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="prefix">; Hingamismaht: </xsl:with-param>
                      <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='16.28.2.2']/ns:value"/>
                    </xsl:call-template>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="prefix">; Hingamissagedus: </xsl:with-param>
                      <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='13.2.3']/ns:value"/>
                    </xsl:call-template>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="prefix">; FiO2: </xsl:with-param>
                      <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='16.28.2.4']/ns:value"/>
                    </xsl:call-template>
                    <xsl:text>)</xsl:text>
                  </xsl:when>
                  <!-- Sünnituse vastuvõtmine -->
                  <xsl:when test="ns:code/@code='16.37'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:text> (</xsl:text>
                      <xsl:call-template name="Väärtus">
                        <xsl:with-param name="prefix">Aeg: </xsl:with-param>
                        <xsl:with-param name="väärtus" select="ns:effectiveTime"/>
                      </xsl:call-template>
                      <xsl:call-template name="Väärtus">
                        <xsl:with-param name="prefix">; </xsl:with-param>
                        <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='16.37']/ns:value"/>
                      </xsl:call-template>
                    <xsl:text>)</xsl:text>
                  </xsl:when>
                  <!-- Verejooksu peatamine -->
                  <xsl:when test="ns:code/@code='16.40'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:text> (</xsl:text>
                      <xsl:call-template name="VäärtusList">
                        <xsl:with-param name="prefix">Meetod: </xsl:with-param>
                        <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='16.40.1']/ns:methodCode"/>
                      </xsl:call-template>
                      <xsl:call-template name="VäärtusList">
                        <xsl:with-param name="prefix">; Piirkond: </xsl:with-param>
                        <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='16.40.1']/ns:targetSiteCode"/>
                      </xsl:call-template>
                    <xsl:text>)</xsl:text>
                  </xsl:when>
                  <!-- Suurte põletus- ja vigastuspindade katmine -->
                  <xsl:when test="ns:code/@code='16.41'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:text> (</xsl:text>
                      <xsl:call-template name="VäärtusList">
                        <xsl:with-param name="prefix">Põletuspinna suurus: </xsl:with-param>
                        <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='16.41.2']/ns:value"/>
                      </xsl:call-template>
                    <xsl:text>)</xsl:text>
                  </xsl:when>
                  <xsl:otherwise>
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                  </xsl:otherwise>
                </xsl:choose>
              </xsl:for-each> 
            </td>
          </tr>
        </table>
      </div>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="Ravimid">
    <xsl:variable name="ravimid" select="//ns:section[ns:code/@code='AMBULANCEDRUG']/ns:entry/ns:substanceAdministration[ns:code/@code='ADM']"/>
    <xsl:if test="$ravimid">
      <div class="print_borderTop print_div print-ravimid">
        <table class="print_noLeftBor" style="min-height:45px;">
          <tr>
            <td style="width:15px">
              <div class="print_objStat print_medTitle print_div print_printCover print_printTop">
                <p class="print_rotate print_rotateOrigin print_categoryRavimid"><b>Ravimid</b></p>
              </div>
            </td>
            <td>
              <xsl:for-each select="$ravimid">
                <xsl:if test="position() > 1">
                  <br/>
                </xsl:if>
                <xsl:if test="ns:consumable/ns:manufacturedProduct/ns:manufacturedMaterial/ns:code">
                  <b>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="väärtus" select="ns:consumable/ns:manufacturedProduct/ns:manufacturedMaterial/ns:code"/>
                    </xsl:call-template>
                  </b>
                </xsl:if>
                <xsl:if test="not(ns:routeCode)">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="prefix">, </xsl:with-param>
                    <xsl:with-param name="väärtus" select="ns:administrationUnitCode/@displayName"/>
                  </xsl:call-template>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="prefix">, </xsl:with-param>
                    <xsl:with-param name="väärtus" select="ns:administrationUnitCode/ns:originalText"/>
                  </xsl:call-template>
                </xsl:if>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="prefix">, </xsl:with-param>
                  <xsl:with-param name="väärtus" select="ns:doseQuantity"/>
                </xsl:call-template>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="prefix">, </xsl:with-param>
                  <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='17.5.1']/ns:value"/>
                </xsl:call-template>
                <xsl:for-each select="ns:routeCode">
                  <xsl:text>, </xsl:text>
                  <xsl:choose>
                    <xsl:when test="@code='A'">PO</xsl:when>
                    <xsl:when test="@code='B'">SL</xsl:when>
                    <xsl:when test="starts-with(@code, 'C') or starts-with(@code, 'D')">IV</xsl:when>
                    <xsl:when test="starts-with(@code, 'E')">IO</xsl:when>
                    <xsl:when test="@code='F'">IM</xsl:when>
                    <xsl:when test="@code='G'">PR</xsl:when>
                    <xsl:when test="@code='H'">SC</xsl:when>
                    <xsl:when test="@code='I'">IC</xsl:when>
                    <xsl:when test="@code='J'">IT</xsl:when>
                    <xsl:when test="@code='K'">INH</xsl:when>
                    <xsl:when test="@code='L'">lok</xsl:when>
                    <xsl:when test="@code='M'">IA</xsl:when>
                    <xsl:when test="@code='N'"></xsl:when>
                  </xsl:choose>
                </xsl:for-each>
                <!-- mitte perfuusoriga manustade -->
                <xsl:call-template name="Aeg">
                  <xsl:with-param name="prefix">, </xsl:with-param>
                  <xsl:with-param name="kuupäev" select="ns:effectiveTime/@value"/>
                </xsl:call-template>
                <!-- perfuusoriga manustades -->
                <xsl:call-template name="Aeg">
                  <xsl:with-param name="prefix">, </xsl:with-param>
                  <xsl:with-param name="kuupäev" select="ns:effectiveTime/ns:low/@value"/>
                </xsl:call-template>
                <!-- Perfuusoriga manustamine -->
                <xsl:for-each select=".//ns:observation[ns:interpretationCode/@code='17.5.2']">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="prefix">, </xsl:with-param>
                    <xsl:with-param name="väärtus" select="ns:value"/>
                  </xsl:call-template>
                  <xsl:call-template name="Aeg">
                    <xsl:with-param name="prefix"> (lõpp: </xsl:with-param>
                    <xsl:with-param name="suffix">)</xsl:with-param>
                    <xsl:with-param name="kuupäev" select="ns:effectiveTime/ns:high/@value"/>
                  </xsl:call-template>
                </xsl:for-each>
                <!--  -->
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="prefix">, allergia: </xsl:with-param>
                  <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='17.7']/ns:value"/>
                </xsl:call-template>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="prefix">, lisainfo: </xsl:with-param>
                  <xsl:with-param name="väärtus" select="ns:text"/>
                </xsl:call-template>
                <xsl:if test=".//ns:observation[ns:interpretationCode/@code='17.8']/ns:value/@value = 'true'">
                  , oma ravim
                </xsl:if>
              </xsl:for-each>
            </td>
          </tr>
        </table>
      </div>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="Transpordiviis">
    <xsl:variable name="transport" select="//ns:section[ns:code/@code='TRANSP']"/>
    <xsl:if test="$transport">
      <div class="print_borderTop print_div print-transpordiviis">
        <table class="print_noLeftBor">
          <tr>
            <td>
              <span class="print_medTitle print_finalInfoTD print_bold print_printBotRight" style="padding-right:3px;">Transpordi viis</span>
              <xsl:for-each select="$transport//ns:observation[ns:interpretationCode/@code='19.1' or ns:interpretationCode/@code='19.2' or ns:interpretationCode/@code='19.3']">
                <xsl:if test="position() > 1"><xsl:text>; </xsl:text></xsl:if>
                <b><xsl:value-of select="ns:interpretationCode/@displayName"/><xsl:text>: </xsl:text></b>
                <xsl:for-each select="ns:value">
                  <xsl:if test="position() > 1"><xsl:text>, </xsl:text></xsl:if>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="."/>
                  </xsl:call-template>
                </xsl:for-each>
              </xsl:for-each>
            </td>
          </tr>
        </table>
      </div>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="Elustamine">
    <xsl:variable name="elustamine" select="//ns:section[ns:code/@code='CPR']"/>
    <xsl:if test="$elustamine">
      <div class="print_borderTop print_div print-elustamine">
        <table class="print_patientInfo print_elustamine_info print_noBotBor print_fullWidth">
          <tr>
            <td class="print_printBotRight">
              <span class="print_title print_printBotRight" style="width:100%">Elustamine</span>
            </td>
          </tr>
        </table>
      </div>
      <div class="print_borderTop print_div print-elustamine">
        <xsl:if test="$elustamine//ns:observation[ns:interpretationCode[@code='12.9' or @code='12.1' or @code='12.4']]/ns:value or $elustamine/ns:entry/ns:act[ns:code/@code='CLINDEATH']/ns:effectiveTime or $elustamine//ns:participant[@typeCode='LOC'] or $elustamine//ns:participant[@typeCode='PRF']/ns:participantRole[@classCode='ROL']/ns:code or $elustamine//ns:organizer[ns:code/@code='12.5']/ns:component/ns:procedure/ns:code">
          <table class="print_patientInfo print_elustamine_info print_noBotBor print_fullWidth">
            <tr>
              <td class="print_printBotRight">
                <span class="print_field print_printBotRight" style="width:115px">Kl. surma eeldatav põhjus</span>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.9']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
            <tr>
              <td class="print_printBotRight">
                <span style="width:286px;display:inline-block;height:12px">
                  <span class="print_field print_printBotRight" style="width:115px">Kl. surma tunnistamine</span>
                  <span>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.1']/ns:value"/>
                    </xsl:call-template>
                  </span>
                </span>
                <span class="print_field print_printBotRight" style="width:80px">Kl.surma tekke aeg</span>
                <span>
                  <xsl:call-template name="Aeg">
                    <xsl:with-param name="kuupäev" select="$elustamine/ns:entry/ns:act[ns:code/@code='CLINDEATH']/ns:effectiveTime/@value"/>
                  </xsl:call-template>
                </span>
              </td>
            </tr>
            <tr>
              <td class="print_printBotRight">
                <span style="width:286px;display:inline-block;height:12px">
                  <span class="print_field print_printBotRight" style="width:115px">KNS seisund enne kl.surma</span>
                  <span>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.4']/ns:value"/>
                    </xsl:call-template>
                  </span>
                </span>
                <span class="print_field print_printBotRight" style="width:80px">Patsiendi asukoht</span>
                <span>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$elustamine//ns:participant[@typeCode='LOC']/ns:participantRole/ns:code"/>
                  </xsl:call-template>
                </span>
              </td>
            </tr>
            <tr>
              <td class="print_printBotRight">
                <span style="width:286px;display:inline-table;height:12px">
                  <span class="print_field print_printBotRight">Elustamisel osalejad</span>
                  <span>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="väärtus" select="$elustamine//ns:participant[@typeCode='PRF']/ns:participantRole[@classCode='ROL']/ns:code"/>
                    </xsl:call-template>
                  </span>
                </span>
                <span style="width:300px;display:inline-table">
                  <span class="print_field print_printBotRight" style="width:80px">Elustamisel tehti</span>
                  <span>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="väärtus" select="$elustamine//ns:organizer[ns:code/@code='12.5']/ns:component/ns:procedure/ns:code"/>
                    </xsl:call-template>
                  </span>
                </span>
              </td>
            </tr>
          </table>
        </xsl:if>
        <xsl:if test="$elustamine//ns:observation[ns:interpretationCode/@code='12.8']/ns:value">
          <table class="print_patientInfo print_elustamine_info print_noBotBor print_fullWidth" style="border-top:1px solid #000">
            <tr>
              <td class="print_printBotRight">
                <span class="print_field print_printBotRight" style="padding-right:3px">Hinnang kiirabieelsete ABC võtete rakendamisele</span>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.8']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </table>
        </xsl:if>
        <xsl:if test="$elustamine//ns:observation[ns:interpretationCode/@code='12.6']/ns:value or $elustamine//ns:act[ns:code/@code='QUALIFIEDCPR']/ns:effectiveTime/@value or $elustamine//ns:observation[ns:interpretationCode/@code='12.11']/ns:value">
          <table class="print_patientInfo print_elustamine_info print_noBotBor print_fullWidth" style="border-top:1px solid #000">
            <tr>
              <td class="print_printBotRight">
                <span class="print_field print_printBotRight" style="width:85px">Kl. surmast ABC-ni</span>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.6']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print_printBotRight">
                <span class="print_field print_printBotRight" style="padding-right:3px">Kvalif. elustamisvõtetega alustati</span>
                <xsl:call-template name="Aeg">
                  <xsl:with-param name="kuupäev" select="$elustamine//ns:act[ns:code/@code='QUALIFIEDCPR']/ns:effectiveTime/@value"/>
                </xsl:call-template>
              </td>
              <td class="print_printBotRight">
                <span class="print_field print_printBotRight" style="padding-right:3px">Kl. surmast kvalif. eluastamiseni</span>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.11']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </table>
        </xsl:if>
        <xsl:variable name="seisundEnne" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.12']"/>
        <xsl:if test="$seisundEnne or $elustamine//ns:procedure[ns:code/@code='12.14'] or $elustamine//ns:observation[ns:interpretationCode/@code='12.13'] or $elustamine//ns:procedure[ns:code/@code='12.16']">
          <table class="print_patientInfo print_elustamine_info print_noBotBor print_fullWidth" style="border-top:1px solid #000">
            <tr>
              <td class="print_printBotRight" style="width:330px">
                <span class="print_title print_printBotRight" style="width:240px;height:13px !important">Seisund enne kvalifitseeritud elustamisvõtteid</span>
                <xsl:call-template name="Aeg">
                  <xsl:with-param name="kuupäev" select="$seisundEnne/ns:effectiveTime/@value"/>
                </xsl:call-template>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Naha värvus</span>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$seisundEnne//ns:observation[ns:interpretationCode/@code='12.12.1']/ns:value"/>
                </xsl:call-template>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Pupillide suurus</span>
                <span class="print_value" style="width:85px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisundEnne//ns:observation[ns:interpretationCode/@code='12.12.2']/ns:value"/>
                  </xsl:call-template>
                </span>
                <span class="print_field print_printBotRight" style="width:75px">Valgusreaktsioon</span>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$seisundEnne//ns:observation[ns:interpretationCode/@code='12.12.3']/ns:value"/>
                </xsl:call-template>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Teadvus</span>
                <span class="print_value" style="width:85px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisundEnne//ns:observation[ns:interpretationCode/@code='12.12.4']/ns:value"/>
                  </xsl:call-template>
                </span>
                <span class="print_field print_printBotRight" style="width:75px">Omahingamine</span>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$seisundEnne//ns:observation[ns:interpretationCode/@code='12.12.5']/ns:value"/>
                </xsl:call-template>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Hingamist. refl</span>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$seisundEnne//ns:observation[ns:interpretationCode/@code='12.12.6']/ns:value"/>
                </xsl:call-template>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Palpeeritav pulss</span>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$seisundEnne//ns:observation[ns:interpretationCode/@code='12.12.7']/ns:value"/>
                </xsl:call-template>
              </td>
              <td class="print_printBotRight" style="border-left:1px solid #000">
                <table style="width:270px">
                  <tr>
                    <td class="print_printBotRight" colspan="2">
                      <span class="print_field print_printBotRight">Esmane diagnoositud vereringeseiskuse vorm</span>
                      <xsl:call-template name="Väärtus">
                        <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.13']/ns:value"/>
                      </xsl:call-template>
                    </td>
                  </tr>
                  <tr style="border-top:1px solid #000">
                    <td>
                      <span class="print_title print_printBotRight" style="width:80px">Defibrilleerimine</span>
                      <span class="print_value" style="width:60px">
                        <xsl:call-template name="Aeg">
                          <xsl:with-param name="kuupäev" select="$elustamine//ns:procedure[ns:code/@code='12.14']/ns:effectiveTime/@value"/>
                        </xsl:call-template>
                      </span>
                      <br/>
                      <span class="print_field print_printBotRight" style="width:55px">Faasilisus</span>
                      <span class="print_value">
                        <xsl:call-template name="Väärtus">
                          <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.14.1']/ns:value"/>
                        </xsl:call-template>
                      </span>
                      <br/>
                      <span class="print_field print_printBotRight" style="width:55px">Energia</span>
                      <span class="print_value">
                        <span class="print_value" style="width:35px">
                          <xsl:call-template name="Väärtus">
                            <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.14.3']/ns:value"/>
                          </xsl:call-template>
                        </span>
                        <xsl:for-each select="$elustamine//ns:observation[ns:interpretationCode/@code='12.14.4']/ns:value">
                          <span class="print_field print_printBotRight" style="width:25px">Max</span>
                          <xsl:call-template name="Väärtus">
                            <xsl:with-param name="väärtus" select="."/>
                          </xsl:call-template>
                        </xsl:for-each>
                      </span>
                      <br/>
                      <span class="print_field print_printBotRight" style="width:55px">Kordade arv</span>
                      <span class="print_value">
                        <xsl:call-template name="Väärtus">
                          <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='16.45']/ns:value"/>
                        </xsl:call-template>
                      </span>
                      <br/>
                      <span class="print_field print_printBotRight">Esimese defibrileerimiseni</span>
                      <xsl:call-template name="Väärtus">
                        <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.15']/ns:value"/>
                      </xsl:call-template>
                    </td>
                    <td  style="border-left:1px solid #000">
                      <span class="print_title print_printBotRight" style="padding-right:5px">Elektrokardiostimulatsioon</span>
                      <br/>
                      <xsl:call-template name="Aeg">
                        <xsl:with-param name="kuupäev" select="$elustamine//ns:procedure[ns:code/@code='12.16']/ns:effectiveTime/ns:low/@value"/>
                      </xsl:call-template>
                      <xsl:if test="$elustamine//ns:procedure[ns:code/@code='12.16']/ns:effectiveTime">
                        <xsl:text> - </xsl:text>
                      </xsl:if>
                      <xsl:call-template name="Aeg">
                        <xsl:with-param name="kuupäev" select="$elustamine//ns:procedure[ns:code/@code='12.16']/ns:effectiveTime/ns:high/@value"/>
                      </xsl:call-template>
                      <xsl:text> </xsl:text>
                      <xsl:call-template name="Väärtus">
                        <xsl:with-param name="väärtus" select="$elustamine//ns:procedure[ns:code/@code='12.16']/ns:methodCode"/>
                      </xsl:call-template>
                      <br/>
                      <span class="print_field print_printBotRight" style="width:60px">Sagedus</span>
                      <xsl:call-template name="Väärtus">
                        <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.16.2']/ns:value"/>
                      </xsl:call-template>
                      <br/>
                      <span class="print_field print_printBotRight" style="width:60px">Voolutugevus</span>
                      <xsl:call-template name="Väärtus">
                        <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.16.3']/ns:value"/>
                      </xsl:call-template>
                      <br/>
                      <span class="print_field print_printBotRight" style="width:60px">Režiim</span>
                      <xsl:call-template name="Väärtus">
                        <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.16.4']/ns:value"/>
                      </xsl:call-template>
                    </td>
                  </tr>
                </table>
              </td>
            </tr>
          </table>
        </xsl:if>
        <xsl:if test="$elustamine//ns:organizer[ns:code/@code='12.17']">
          <table class="print_patientInfo print_elustamine_info print_noBotBor print_fullWidth" style="border-top:1px solid #000">
            <tr>
              <td class="print_printBotRight">
                <span class="print_field print_printBotRight" style="width:75px">Südamemassaaž</span>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$elustamine//ns:organizer[ns:code/@code='12.17']/ns:component/ns:procedure/ns:code"/>
                </xsl:call-template>
              </td>
            </tr>
          </table>
        </xsl:if>
        <xsl:if test="$elustamine//ns:organizer[ns:code/@code='12.18']">
          <table class="print_patientInfo print_elustamine_info print_noBotBor print_fullWidth" style="border-top:1px solid #000">
            <tr>
              <td class="print_printBotRight">
                <span class="print_field print_printBotRight" style="width:80px">Hingamismeetmed</span>
                <xsl:for-each select="$elustamine//ns:organizer[ns:code/@code='12.18']/ns:component/ns:procedure">
                  <xsl:if test="position() > 1">; </xsl:if>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="ns:code"/>
                  </xsl:call-template>
                  <xsl:if test=".//ns:observation or ns:methodCode">
                    <xsl:text> (</xsl:text>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="väärtus" select="ns:methodCode"/>
                    </xsl:call-template>
                    <xsl:if test="ns:methodCode and .//ns:observation"><xsl:text>; </xsl:text></xsl:if>
                    <xsl:for-each select=".//ns:observation">
                      <xsl:if test="position() > 1">; </xsl:if>
                      <xsl:value-of select="translate(ns:interpretationCode/@displayName, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'abcdefghijklmnopqrstuvwxyz')"/>
                      <xsl:text>: </xsl:text>
                      <xsl:call-template name="Väärtus">
                        <xsl:with-param name="väärtus" select="ns:value"/>
                      </xsl:call-template>
                    </xsl:for-each>
                    <xsl:text>)</xsl:text>
                  </xsl:if>
                </xsl:for-each>
              </td>
            </tr>
          </table>
        </xsl:if>
        <xsl:call-template name="ElustamiseRavimid"/>
        <xsl:if test="//ns:observation[ns:interpretationCode/@code='12.1' and not(ns:value/@code = 'B')]">
          <xsl:call-template name="ElustamiseProtseduurid"/>
        </xsl:if>
        <xsl:if test="$elustamine//ns:observation[ns:interpretationCode/@code='12.20.3']">
          <table class="print_patientInfo print_elustamine_info print_noBotBor print_fullWidth" style="border-top:1px solid #000">
            <tr>
              <td class="print_printBotRight">
                <span class="print_title print_printBotRight" style="width:170px">Hüpotermia taaselustamisel</span>
                <span class="print_field print_printBotRight" style="width:100px">Temp mõõtmise meetod</span>
                <span class="print_value" style="width:80px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.20.3']/ns:methodCode"/>
                  </xsl:call-template>
                </span>
                <span class="print_field print_printBotRight" style="width:40px">Meetod</span>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$elustamine//ns:procedure[ns:code/@code='12.20']/ns:methodCode"/>
                </xsl:call-template>
              </td>
            </tr>
            <tr>
              <td class="print_printBotRight">
                <span class="print_field print_printBotRight" style="width:95px">Jahutamise eelne temp</span>
                <span class="print_value" style="width:80px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.20.2.1']/ns:value"/>
                  </xsl:call-template>
                  <xsl:call-template name="Aeg">
                    <xsl:with-param name="prefix"> (</xsl:with-param>
                    <xsl:with-param name="suffix">)</xsl:with-param>
                    <xsl:with-param name="kuupäev" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.20.2.1']/ns:effectiveTime/@value"/>
                  </xsl:call-template>
                </span>
                <span class="print_field print_printBotRight" style="width:70px">Patsiendi temp</span>
                <span class="print_value" style="width:190px">
                  <xsl:for-each select="$elustamine//ns:observation[ns:interpretationCode/@code='12.20.2']">
                    <xsl:if test="position() > 1">; </xsl:if>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="väärtus" select="ns:value"/>
                    </xsl:call-template>
                    <xsl:call-template name="Aeg">
                      <xsl:with-param name="prefix"> (</xsl:with-param>
                      <xsl:with-param name="suffix">)</xsl:with-param>
                      <xsl:with-param name="kuupäev" select="ns:effectiveTime/@value"/>
                    </xsl:call-template>
                  </xsl:for-each>
                </span>
                <span class="print_field print_printBotRight" style="width:80px">Vedeliku temp</span>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.20.1.2.1']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </table>
        </xsl:if>
        <xsl:if test="$elustamine//ns:observation[ns:interpretationCode/@code='12.21']">
          <table class="print_patientInfo print_elustamine_info print_noBotBor print_fullWidth" style="border-top:1px solid #000">
            <tr>
              <td class="print_printBotRight">
                <span class="print_title print_printBotRight" style="width:90px">Elustamise tulemus</span>
                <span class="print_value" style="width:40px">
                  <xsl:call-template name="Aeg">
                    <xsl:with-param name="kuupäev" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.21']/ns:effectiveTime/@value"/>
                  </xsl:call-template>
                </span>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.21']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
            <tr>
              <td class="print_printBotRight">
                <span class="print_field print_printBotRight" style="width:70px">Elustamise aeg</span>
                <span class="print_value" style="width:40px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.22']/ns:value"/>
                  </xsl:call-template>
                </span>
                <span class="print_field print_printBotRight" style="width:105px">Kliinilise surma kestvus</span>
                <span class="print_value" style="width:40px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.22.1']/ns:value"/>
                  </xsl:call-template>
                </span>
                <span class="print_field print_printBotRight" style="width:110px">Südametegevuse käivitaja</span>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.23']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </table>
        </xsl:if>
        <xsl:if test="$elustamine//ns:observation[ns:interpretationCode[@code='12.27' or @code='12.28' or @code='12.29']]">
          <table class="print_patientInfo print_elustamine_info print_noBotBor print_fullWidth" style="border-top:1px solid #000">
            <tr>
              <td class="print_printBotRight">
                <span class="print_field print_printBotRight" style="width:70px">Tüsistus</span>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.27']/ns:value"/>
                </xsl:call-template>
                <span style="float:right;height:12px">
                  <span class="print_field print_printBotRight" style="padding-right:3px">Kutsutud abi?</span>
                  <span class="print_value" style="width:20px">
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.29']/ns:value"/>
                    </xsl:call-template>
                  </span>
                </span>
              </td>
            </tr>
            <tr>
              <td class="print_printBotRight">
                <span class="print_field print_printBotRight" style="width:70px">Puudused</span>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="väärtus" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.28']/ns:value"/>
                </xsl:call-template>
              </td>
            </tr>
          </table>
        </xsl:if>
        <!-- -->
        <xsl:variable name="seisund1" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.24']"/>
        <xsl:variable name="seisund2" select="$elustamine//ns:observation[ns:interpretationCode/@code='12.25']"/>
        <xsl:if test="$seisund1 or $seisund2">
          <table class="print_patientInfo print_elustamine_info print_noBotBor print_fullWidth" style="border-top:1px solid #000">
            <tr>
              <td class="print_printBotRight">
                <span class="print_title print_printBotRight" style="width:200px">Seisund vereringe taastumise järgselt</span>
                <xsl:call-template name="Aeg">
                  <xsl:with-param name="kuupäev" select="$seisund1/ns:effectiveTime/@value"/>
                </xsl:call-template>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Pupillide suurus</span>
                <span class="print_value" style="width:70px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisund1//ns:observation[ns:interpretationCode/@code='12.12.2']/ns:value"/>
                  </xsl:call-template>
                </span>
                <span class="print_field print_printBotRight" style="width:75px">Valgusreaktsioon</span>
                <span class="print_value">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisund1//ns:observation[ns:interpretationCode/@code='12.12.3']/ns:value"/>
                  </xsl:call-template>
                </span>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Teadvus</span>
                <span class="print_value" style="width:70px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisund1//ns:observation[ns:interpretationCode/@code='12.12.4']/ns:value"/>
                  </xsl:call-template>
                </span>
                <span class="print_field print_printBotRight" style="width:75px">Omahingamine</span>
                <span>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisund1//ns:observation[ns:interpretationCode/@code='12.12.5']/ns:value"/>
                  </xsl:call-template>
                </span>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Motoorne vastus</span>
                <span>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisund1//ns:observation[ns:interpretationCode/@code='12.24.6']/ns:value"/>
                  </xsl:call-template>
                </span>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Kõharefleks</span>
                <span>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisund1//ns:observation[ns:interpretationCode/@code='12.24.7']/ns:value"/>
                  </xsl:call-template>
                </span>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Vererõhk</span>
                <span class="print_value" style="width:70px">
                  <xsl:if test="$seisund1//ns:observation[ns:interpretationCode[@code='12.24.8.1' or @code='12.24.8.2']]/ns:value/@value">
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="väärtus" select="$seisund1//ns:observation[ns:interpretationCode/@code='12.24.8.1']/ns:value/@value"/>
                    </xsl:call-template>
                    <xsl:text>/</xsl:text>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="väärtus" select="$seisund1//ns:observation[ns:interpretationCode/@code='12.24.8.2']/ns:value/@value"/>
                    </xsl:call-template>
                  </xsl:if>
                </span>
                <span class="print_field print_printBotRight" style="width:75px">Südamesagedus</span>
                <span>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisund1//ns:observation[ns:interpretationCode/@code='12.24.9']/ns:value"/>
                  </xsl:call-template>
                </span>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Südame rütm</span>
                <span>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisund1//ns:observation[ns:interpretationCode/@code='12.24.10']/ns:value"/>
                  </xsl:call-template>
                </span>
              </td>
              <td class="print_printBotRight" style="border-left:1px solid #000">
                <span class="print_title print_printBotRight" style="width:190px">Seisund haiglasse saabumisel</span>
                <xsl:call-template name="Aeg">
                  <xsl:with-param name="kuupäev" select="$seisund2/ns:effectiveTime/@value"/>
                </xsl:call-template>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Pupillide suurus</span>
                <span class="print_value" style="width:70px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisund2//ns:observation[ns:interpretationCode/@code='12.12.2']/ns:value"/>
                  </xsl:call-template>
                </span>
                <span class="print_field print_printBotRight" style="width:75px">Valgusreaktsioon</span>
                <span>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisund2//ns:observation[ns:interpretationCode/@code='12.12.3']/ns:value"/>
                  </xsl:call-template>
                </span>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Teadvus</span>
                <span class="print_value" style="width:70px">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisund2//ns:observation[ns:interpretationCode/@code='12.12.4']/ns:value"/>
                  </xsl:call-template>
                </span>
                <span class="print_field print_printBotRight" style="width:75px">Omahingamine</span>
                <span>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisund2//ns:observation[ns:interpretationCode/@code='12.12.5']/ns:value"/>
                  </xsl:call-template>
                </span>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Motoorne vastus</span>
                <span>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisund2//ns:observation[ns:interpretationCode/@code='12.24.6']/ns:value"/>
                  </xsl:call-template>
                </span>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Kõharefleks</span>
                <span>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisund2//ns:observation[ns:interpretationCode/@code='12.24.7']/ns:value"/>
                  </xsl:call-template>
                </span>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Vererõhk</span>
                <span class="print_value" style="width:70px">
                  <xsl:if test="$seisund2//ns:observation[ns:interpretationCode[@code='12.24.8.1' or @code='12.24.8.2']]/ns:value/@value">
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="väärtus" select="$seisund2//ns:observation[ns:interpretationCode/@code='12.24.8.1']/ns:value/@value"/>
                    </xsl:call-template>
                    <xsl:text>/</xsl:text>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="väärtus" select="$seisund2//ns:observation[ns:interpretationCode/@code='12.24.8.2']/ns:value/@value"/>
                    </xsl:call-template>
                  </xsl:if>
                </span>
                <span class="print_field print_printBotRight" style="width:75px">Südamesagedus</span>
                <span>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisund2//ns:observation[ns:interpretationCode/@code='12.24.9']/ns:value"/>
                  </xsl:call-template>
                </span>
                <br/>
                <span class="print_field print_printBotRight" style="width:75px">Südame rütm</span>
                <span>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="väärtus" select="$seisund2//ns:observation[ns:interpretationCode/@code='12.24.10']/ns:value"/>
                  </xsl:call-template>
                </span>
              </td>
            </tr>
          </table>
        </xsl:if>
      </div>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="ElustamiseRavimid">
    <xsl:variable name="ravimid" select="//ns:section[ns:code/@code='CPR']/ns:entry/ns:organizer[ns:code/@code='12.19']/ns:component/ns:substanceAdministration"/>
    <xsl:if test="$ravimid">
      <div class="print_borderTop print_div print-elustamise-ravimid">
        <table class="print_noLeftBor" style="min-height:45px;">
          <tr>
            <td style="width:15px">
              <div class="print_objStat print_backTD1 print_div print_printCover print_printTop" style="background-color:#EBF1DE">
                <p class="print_rotate print_rotateOrigin print_categoryRavimid"><b>Ravimid</b></p>
              </div>
            </td>
            <td>
              <xsl:for-each select="$ravimid">
                <xsl:if test="position() > 1">
                  <br/>
                </xsl:if>
                <xsl:if test="ns:consumable/ns:manufacturedProduct/ns:manufacturedMaterial/ns:code">
                  <b>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="väärtus" select="ns:consumable/ns:manufacturedProduct/ns:manufacturedMaterial/ns:code"/>
                    </xsl:call-template>
                  </b>
                </xsl:if>
                <xsl:if test="not(ns:routeCode)">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="prefix">, </xsl:with-param>
                    <xsl:with-param name="väärtus" select="ns:administrationUnitCode/@displayName"/>
                  </xsl:call-template>
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="prefix">, </xsl:with-param>
                    <xsl:with-param name="väärtus" select="ns:administrationUnitCode/ns:originalText"/>
                  </xsl:call-template>
                </xsl:if>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="prefix">, </xsl:with-param>
                  <xsl:with-param name="väärtus" select="ns:doseQuantity"/>
                </xsl:call-template>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="prefix">, </xsl:with-param>
                  <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='17.5.1']/ns:value"/>
                </xsl:call-template>
                <xsl:for-each select="ns:routeCode">
                  <xsl:text>, </xsl:text>
                  <xsl:choose>
                    <xsl:when test="@code='A'">PO</xsl:when>
                    <xsl:when test="@code='B'">SL</xsl:when>
                    <xsl:when test="starts-with(@code, 'C') or starts-with(@code, 'D')">IV</xsl:when>
                    <xsl:when test="starts-with(@code, 'E')">IO</xsl:when>
                    <xsl:when test="@code='F'">IM</xsl:when>
                    <xsl:when test="@code='G'">PR</xsl:when>
                    <xsl:when test="@code='H'">SC</xsl:when>
                    <xsl:when test="@code='I'">IC</xsl:when>
                    <xsl:when test="@code='J'">IT</xsl:when>
                    <xsl:when test="@code='K'">INH</xsl:when>
                    <xsl:when test="@code='L'">lok</xsl:when>
                    <xsl:when test="@code='M'">IA</xsl:when>
                    <xsl:when test="@code='N'"></xsl:when>
                  </xsl:choose>
                </xsl:for-each>
                <!-- mitte perfuusoriga manustade -->
                <xsl:call-template name="Aeg">
                  <xsl:with-param name="prefix">, </xsl:with-param>
                  <xsl:with-param name="kuupäev" select="ns:effectiveTime/@value"/>
                </xsl:call-template>
                <!-- perfuusoriga manustades -->
                <xsl:call-template name="Aeg">
                  <xsl:with-param name="prefix">, </xsl:with-param>
                  <xsl:with-param name="kuupäev" select="ns:effectiveTime/ns:low/@value"/>
                </xsl:call-template>
                <!-- Perfuusoriga manustamine -->
                <xsl:for-each select=".//ns:observation[ns:interpretationCode/@code='17.5.2']">
                  <xsl:call-template name="Väärtus">
                    <xsl:with-param name="prefix">, </xsl:with-param>
                    <xsl:with-param name="väärtus" select="ns:value"/>
                  </xsl:call-template>
                  <xsl:call-template name="Aeg">
                    <xsl:with-param name="prefix"> (lõpp: </xsl:with-param>
                    <xsl:with-param name="suffix">)</xsl:with-param>
                    <xsl:with-param name="kuupäev" select="ns:effectiveTime/ns:high/@value"/>
                  </xsl:call-template>
                </xsl:for-each>
                <!--  -->
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="prefix">, allergia: </xsl:with-param>
                  <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='17.7']/ns:value"/>
                </xsl:call-template>
                <xsl:call-template name="Väärtus">
                  <xsl:with-param name="prefix">, lisainfo: </xsl:with-param>
                  <xsl:with-param name="väärtus" select="ns:text"/>
                </xsl:call-template>
                <xsl:if test=".//ns:observation[ns:interpretationCode/@code='17.8']/ns:value/@value = 'true'">
                  , oma ravim
                </xsl:if>
              </xsl:for-each>
            </td>
          </tr>
        </table>
      </div>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="ElustamiseProtseduurid">
    <xsl:variable name="protseduurid">
      <xsl:for-each select="//ns:section[ns:code/@code='AMBULANCEPROC']/ns:entry/ns:procedure">
        <xsl:sort select="ns:code/@code" order="ascending"/>
        <xsl:copy-of select="."/>
      </xsl:for-each>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="system-property('xsl:vendor') = 'Microsoft'">
        <xsl:call-template name="ElustamiseProtseduurid2">
          <xsl:with-param name="protseduurid" select="msxsl:node-set($protseduurid)/node()"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="ElustamiseProtseduurid2">
          <xsl:with-param name="protseduurid" select="exsl:node-set($protseduurid)/node()"/>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  <xsl:template name="ElustamiseProtseduurid2">
    <xsl:param name="protseduurid"/>
    <xsl:if test="$protseduurid">
      <table class="print_patientInfo print_elustamine_info print_noBotBor print_fullWidth" style="border-top:1px solid #000">
        <tr>
          <td class="print_printBotRight">
            <span class="print_field print_printBotRight" style="width:80px">Protseduurid</span>
              <xsl:for-each select="$protseduurid">
                <xsl:variable name="protseduur" select="."/>
                <xsl:variable name="position" select="position()"/>
                <xsl:choose>
                  <!-- Defibrilleerimine -->
                  <xsl:when test="ns:code/@code='12.14'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:text> (Kordade arv: </xsl:text><xsl:value-of select="sum(.//ns:observation[ns:interpretationCode/@code='16.45']/ns:value/@value)"/><xsl:text>)</xsl:text>
                  </xsl:when>
                  <!-- Kardioversioon -->
                  <xsl:when test="ns:code/@code='16.8'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:text> (Kordade arv: </xsl:text><xsl:value-of select="sum(.//ns:observation[ns:interpretationCode/@code='16.45']/ns:value/@value)"/><xsl:text>)</xsl:text>
                  </xsl:when>
                  <!-- Veresuhkru määramine -->
                  <xsl:when test="ns:code/@code='16.15'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:if test=".//ns:observation[ns:interpretationCode/@code='16.45']/ns:value/@value > '1'">
                      <xsl:text> (Kordade arv: </xsl:text><xsl:value-of select=".//ns:observation[ns:interpretationCode/@code='16.45']/ns:value/@value"/><xsl:text>)</xsl:text>
                    </xsl:if>
                  </xsl:when>
                  <!-- Temperatuuri mõõtmine -->
                  <xsl:when test="ns:code/@code='16.16'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:if test=".//ns:observation[ns:interpretationCode/@code='16.45']/ns:value/@value > '1'">
                      <xsl:text> (Kordade arv: </xsl:text><xsl:value-of select=".//ns:observation[ns:interpretationCode/@code='16.45']/ns:value/@value"/><xsl:text>)</xsl:text>
                    </xsl:if>
                  </xsl:when>
                  <!-- Hapnikravi -->
                  <xsl:when test="ns:code/@code='16.17'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:for-each select=".//ns:observation[ns:interpretationCode/@code='12.18.2.1']/ns:value">
                      <xsl:text> (Manustamise kogus: </xsl:text><xsl:value-of select="@value"/><xsl:text> </xsl:text><xsl:value-of select="@unit"/><xsl:text>)</xsl:text>
                    </xsl:for-each>
                  </xsl:when>
                  <!-- Aspireerimine -->
                  <xsl:when test="ns:code/@code='16.25'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:if test=".//ns:targetSiteCode">
                      <xsl:text> (Koht: </xsl:text><xsl:call-template name="VäärtusList"><xsl:with-param name="väärtus" select=".//ns:targetSiteCode"/></xsl:call-template><xsl:text>)</xsl:text>
                    </xsl:if>
                  </xsl:when>
                  <!-- PEEP klapi kasutamine -->
                  <xsl:when test="ns:code/@code='16.27'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:if test=".//ns:observation[ns:interpretationCode/@code='16.27']/ns:value">
                      <xsl:text> (</xsl:text><xsl:call-template name="Väärtus"><xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='16.27']/ns:value"/></xsl:call-template><xsl:text>)</xsl:text>
                    </xsl:if>
                  </xsl:when>
                  <!-- Kopsude kunstlik ventilatsioon -->
                  <xsl:when test="ns:code/@code='16.28'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:text> (</xsl:text>
                    <xsl:call-template name="VäärtusList">
                      <xsl:with-param name="prefix">Meetod: </xsl:with-param>
                      <xsl:with-param name="väärtus" select=".//ns:methodCode"/>
                    </xsl:call-template>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="prefix">; Hingamisaparaadi töörežiim: </xsl:with-param>
                      <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='16.28.2.1']/ns:value"/>
                    </xsl:call-template>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="prefix">; Hingamismaht: </xsl:with-param>
                      <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='16.28.2.2']/ns:value"/>
                    </xsl:call-template>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="prefix">; Hingamissagedus: </xsl:with-param>
                      <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='13.2.3']/ns:value"/>
                    </xsl:call-template>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="prefix">; FiO2: </xsl:with-param>
                      <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='16.28.2.4']/ns:value"/>
                    </xsl:call-template>
                    <xsl:text>)</xsl:text>
                  </xsl:when>
                  <!-- Sünnituse vastuvõtmine -->
                  <xsl:when test="ns:code/@code='16.37'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:text> (</xsl:text>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="prefix">Aeg: </xsl:with-param>
                      <xsl:with-param name="väärtus" select="ns:effectiveTime"/>
                    </xsl:call-template>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="prefix">; </xsl:with-param>
                      <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='16.37']/ns:value"/>
                    </xsl:call-template>
                    <xsl:text>)</xsl:text>
                  </xsl:when>
                  <!-- Verejooksu peatamine -->
                  <xsl:when test="ns:code/@code='16.40'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:text> (</xsl:text>
                    <xsl:call-template name="VäärtusList">
                      <xsl:with-param name="prefix">Meetod: </xsl:with-param>
                      <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='16.40.1']/ns:methodCode"/>
                    </xsl:call-template>
                    <xsl:call-template name="VäärtusList">
                      <xsl:with-param name="prefix">; Piirkond: </xsl:with-param>
                      <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='16.40.1']/ns:targetSiteCode"/>
                    </xsl:call-template>
                    <xsl:text>)</xsl:text>
                  </xsl:when>
                  <!-- Suurte põletus- ja vigastuspindade katmine -->
                  <xsl:when test="ns:code/@code='16.41'">
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                    <xsl:text> (</xsl:text>
                    <xsl:call-template name="VäärtusList">
                      <xsl:with-param name="prefix">Põletuspinna suurus: </xsl:with-param>
                      <xsl:with-param name="väärtus" select=".//ns:observation[ns:interpretationCode/@code='16.41.2']/ns:value"/>
                    </xsl:call-template>
                    <xsl:text>)</xsl:text>
                  </xsl:when>
                  <xsl:otherwise>
                    <xsl:if test="$position > 1"><xsl:text>; </xsl:text></xsl:if>
                    <b><xsl:value-of select="ns:code/@displayName"/></b>
                  </xsl:otherwise>
                </xsl:choose>
              </xsl:for-each> 
            </td>
          </tr>
        </table>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="VisiidiTulemus">
    <xsl:variable name="tulemus" select="//ns:section[ns:code/@code='AMBVISITSUMMARY']"/>
    <div class="print_div print-visiidi-tulemus">
      <table class="print_noLeftBor print_noBotBor" style="width: 455px;">
        <tr class="print_noBotBor">
          <td class="print_noLeftBor">
            <span class="print_medTitle print_finalInfoTD print_bold print_printBotRight" style="padding-right:3px;">Visiidi tulemus</span>
            <xsl:for-each select="$tulemus/ns:entry/ns:observation">
              <xsl:choose>
                <xsl:when test="starts-with(ns:value/@code, 'A') or starts-with(ns:value/@code, 'D') or starts-with(ns:value/@code, 'E')">
                  <b>
                    <xsl:call-template name="Kuupäev">
                      <xsl:with-param name="kuupäev" select="ns:entryRelationship/ns:act/ns:effectiveTime/@value"/>
                    </xsl:call-template>
                    <xsl:text> </xsl:text>
                    <xsl:call-template name="Väärtus">
                      <xsl:with-param name="väärtus" select="ns:value"/>
                    </xsl:call-template>
                  </b>
                  <xsl:for-each select=".//ns:observation[ns:interpretationCode/@code='21.1']/ns:value">
                    <xsl:text>; Soovitused: </xsl:text><xsl:value-of select="."/>
                  </xsl:for-each>
                </xsl:when>
                <xsl:when test="ns:value/@code='B'">
                  <xsl:call-template name="VisiidiTulemusHospitaliseerimine"/>
                </xsl:when>
                <xsl:when test="ns:value/@code='C1'">
                  <xsl:call-template name="VisiidiTulemusAntiÜleBrigaadile"/>
                </xsl:when>
                <xsl:when test="ns:value/@code='C2'">
                  <xsl:call-template name="VisiidiTulemusAntiÜlePolitseile"/>
                </xsl:when>
                <xsl:when test="ns:value/@code='C3'">
                  <xsl:call-template name="VisiidiTulemusAntiÜleIsikule"/>
                </xsl:when>
              </xsl:choose>
            </xsl:for-each>
            <xsl:for-each select="//ns:section[ns:code/@code='REJECT']">
              <b>
                <xsl:call-template name="Kuupäev">
                  <xsl:with-param name="kuupäev" select="ns:entry/ns:act/ns:effectiveTime/@value"/>
                </xsl:call-template>
                <xsl:text> </xsl:text>
                <xsl:text>Patsient keeldub edasisest abist</xsl:text>
                <xsl:for-each select="ns:entry/ns:act/ns:text">
                  <xsl:text>, </xsl:text><xsl:value-of select="."/>
                </xsl:for-each>
              </b>
            </xsl:for-each>
            <xsl:for-each select="$tulemus/ns:entry/ns:observation[starts-with(ns:value/@code, 'F')]">
              <xsl:for-each select=".//ns:observation[ns:interpretationCode/@code='21.1']/ns:value">
                <xsl:text>; Soovitused: </xsl:text><xsl:value-of select="."/>
              </xsl:for-each>
            </xsl:for-each>
          </td>
        </tr>
      </table>
    </div>
  </xsl:template>
  
  <xsl:template name="VisiidiTulemusHospitaliseerimine">
    <b><xsl:value-of select="ns:value/@displayName"/>. </b>
    <xsl:if test="ns:entryRelationship/ns:act/ns:code/@code='HANDOVERHOSP_ENTER'">
      <xsl:call-template name="VisiidiTulemusHospitaliseerimineSisu">
        <xsl:with-param name="andmed" select="ns:entryRelationship/ns:act[ns:code/@code='HANDOVERHOSP_ENTER']"/>
      </xsl:call-template>
    </xsl:if>
    <xsl:if test="not(ns:entryRelationship/ns:act/ns:code/@code='HANDOVERHOSP_ENTER') and ns:entryRelationship/ns:act/ns:code/@code='HANDOVERHOSP'">
      <xsl:call-template name="VisiidiTulemusHospitaliseerimineSisu">
        <xsl:with-param name="andmed" select="ns:entryRelationship/ns:act[ns:code/@code='HANDOVERHOSP']"/>
      </xsl:call-template>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="VisiidiTulemusHospitaliseerimineSisu">
    <xsl:param name="andmed"/>
    <xsl:for-each select="$andmed">
      <xsl:sort select="position()" data-type="number" order="descending"/>
      <xsl:if test="position() > 1">; </xsl:if>
      <xsl:for-each select="ns:performer/ns:assignedEntity/ns:representedOrganization/ns:asOrganizationPartOf/ns:wholeOrganization/ns:name">
        <xsl:text>haigla: </xsl:text><xsl:value-of select="."/>
      </xsl:for-each>
      <!--xsl:for-each select="ns:effectiveTime">
        <xsl:text>; patsiendi üleandmine haiglale: </xsl:text>
        <xsl:call-template name="Kuupäev">
          <xsl:with-param name="kuupäev" select="@value"/>
        </xsl:call-template>
      </xsl:for-each-->
      <xsl:for-each select="ns:reasonCode/ns:originalText">
        <xsl:text>; edasi suunamise põhjus: </xsl:text><xsl:value-of select="."/>
      </xsl:for-each>
      <xsl:for-each select=".//ns:asOrganizationPartOf">
        <xsl:call-template name="Väärtus">
          <xsl:with-param name="prefix">; osakond: </xsl:with-param>
          <xsl:with-param name="väärtus" select="ns:code"/>
        </xsl:call-template>
      </xsl:for-each>
    </xsl:for-each>
  </xsl:template>
  
  <xsl:template name="VisiidiTulemusAntiÜleBrigaadile">
    <b>
      <xsl:call-template name="Kuupäev">
        <xsl:with-param name="kuupäev" select="//ns:effectiveTime/@value"/>
      </xsl:call-template>
      <xsl:text> </xsl:text>
      <xsl:value-of select="ns:value/@displayName"/>
      <xsl:text>: </xsl:text>
    </b>
    <xsl:value-of select=".//ns:performer/ns:assignedEntity/ns:id/@extension"/>
    <xsl:for-each select=".//ns:observation[ns:interpretationCode/@code='21.1']/ns:value">
      <xsl:text>; Soovitused: </xsl:text><xsl:value-of select="."/>
    </xsl:for-each>
  </xsl:template>
  
  <xsl:template name="VisiidiTulemusAntiÜlePolitseile">
    <b>
      <xsl:value-of select="ns:value/@displayName"/>
    </b>
    <xsl:for-each select=".//ns:observation[ns:interpretationCode/@code='21.1']/ns:value">
      <xsl:text>; Soovitused: </xsl:text><xsl:value-of select="."/>
    </xsl:for-each>
  </xsl:template>
  
  <xsl:template name="VisiidiTulemusAntiÜleIsikule">
    <b>
      <xsl:call-template name="Kuupäev">
        <xsl:with-param name="kuupäev" select="//ns:effectiveTime/@value"/>
      </xsl:call-template>
      <xsl:text> </xsl:text>
      <xsl:value-of select="ns:value/@displayName"/>
      <xsl:text>: </xsl:text>
    </b>
    <xsl:for-each select="ns:entryRelationship/ns:act/ns:code/ns:originalText">
      <xsl:value-of select="."/><xsl:text> </xsl:text>
    </xsl:for-each>
    <xsl:for-each select=".//ns:observation[ns:interpretationCode/@code='21.1']/ns:value">
      <xsl:text>; Soovitused: </xsl:text><xsl:value-of select="."/>
    </xsl:for-each>
  </xsl:template>
  
  <xsl:template name="Väljaprint">
    <div class="print_div">
      <table class="print_noBotBor" style="width: 140px;">
        <tr class="print_borderBottom">
          <td class="print_pealkiri print_width50 print_borderLeft print_printRight">Väljaprint</td>
          <td><span id="print-valjaprindi-aeg"></span></td>
        </tr>
        <tr class="print_height20">
          <td colspan="2" class="print_borderLeft"><xsl:text> </xsl:text></td>
        </tr>
      </table>
    </div>
  </xsl:template>
  
  <xsl:template name="Nimi">
    <xsl:param name="nimi"/>
    <xsl:for-each select="$nimi">
      <xsl:choose>
        <xsl:when test="ns:given">
          <xsl:value-of select="ns:given"/><xsl:text> </xsl:text><xsl:value-of select="ns:family"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="."/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>
  
  <xsl:template name="NimiEx">
    <xsl:param name="nimi"/>
    <xsl:for-each select="$nimi">
      <xsl:choose>
        <xsl:when test="ext:given">
          <xsl:value-of select="ext:given"/><xsl:text> </xsl:text><xsl:value-of select="ext:family"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="."/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>
  
  <xsl:template name="Aadress">
    <xsl:param name="addr"/>
    <!-- Narva mnt 7, Tartu, Tartumaa, Eesti, 51009 -->
    <xsl:choose>
      <xsl:when test="$addr/ns:streetAddressLine">
        <xsl:value-of select="$addr/ns:streetAddressLine"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="aadress">
          <xsl:for-each select="$addr/ns:streetName">
            <item><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/ns:houseNumber">
            <item separator=" "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/ns:additionalLocator">
            <item separator="-"><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/ns:censusTract">
            <item separator=", "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/ns:precinct">
            <item separator=", "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/ns:city">
            <item separator=", "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/ns:county">
            <item separator=", "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/ns:postalCode">
            <item separator=", "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/ns:country">
            <xsl:choose>
              <xsl:when test="text() = 'EST'">
                <item separator=", ">Eesti</item>
              </xsl:when>
              <xsl:otherwise>
                <item separator=", "><xsl:value-of select="."/></item>
              </xsl:otherwise>
            </xsl:choose>
          </xsl:for-each>
        </xsl:variable>
        <xsl:choose>
            <xsl:when test="system-property('xsl:vendor') = 'Microsoft'">
              <xsl:for-each select="msxsl:node-set($aadress)/node()">
                <xsl:if test="position() > 1">
                  <xsl:value-of select="@separator"/>
                </xsl:if>
                <xsl:value-of select="."/>
              </xsl:for-each>
            </xsl:when>
            <xsl:otherwise>
              <xsl:for-each select="exsl:node-set($aadress)/node()">
                <xsl:if test="position() > 1">
                  <xsl:value-of select="@separator"/>
                </xsl:if>
                <xsl:value-of select="."/>
              </xsl:for-each>
            </xsl:otherwise>
          </xsl:choose>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  <xsl:template name="Kuupäev">
    <xsl:param name="kuupäev"/>
    <xsl:param name="prefix"/>
    <xsl:param name="suffix"/>
    <xsl:if test="$kuupäev">
      <xsl:copy-of select="$prefix"/>
    </xsl:if>
    <xsl:if test="substring($kuupäev, 7, 2) != ''">
      <xsl:value-of select="substring($kuupäev, 7, 2)"/>
    </xsl:if>
    <xsl:if test="substring($kuupäev, 5, 2) != ''">
      <xsl:text>.</xsl:text><xsl:value-of select="substring($kuupäev, 5, 2)"/>
    </xsl:if>
    <xsl:if test="substring($kuupäev, 1, 4) != ''">
      <xsl:text>.</xsl:text><xsl:value-of select="substring($kuupäev, 1, 4)"/>
    </xsl:if>
    <xsl:if test="substring($kuupäev, 9, 2) != ''">
      <xsl:text> </xsl:text><xsl:value-of select="substring($kuupäev, 9, 2)"/>
    </xsl:if>
    <xsl:if test="substring($kuupäev, 11, 2) != ''">
      <xsl:text>:</xsl:text><xsl:value-of select="substring($kuupäev, 11, 2)"/>
    </xsl:if>
    <xsl:if test="substring($kuupäev, 13, 2) != ''">
      <xsl:text>:</xsl:text><xsl:value-of select="substring($kuupäev, 13, 2)"/>
    </xsl:if>
    <xsl:if test="$kuupäev">
      <xsl:copy-of select="$suffix"/>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="Päev">
    <xsl:param name="kuupäev"/>
    <xsl:if test="substring($kuupäev, 7, 2) != ''">
      <xsl:value-of select="substring($kuupäev, 7, 2)"/>
    </xsl:if>
    <xsl:if test="substring($kuupäev, 5, 2) != ''">
      <xsl:text>.</xsl:text><xsl:value-of select="substring($kuupäev, 5, 2)"/>
    </xsl:if>
    <xsl:if test="substring($kuupäev, 1, 4) != ''">
      <xsl:text>.</xsl:text><xsl:value-of select="substring($kuupäev, 1, 4)"/>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="Aeg">
    <xsl:param name="kuupäev"/>
    <xsl:param name="prefix"/>
    <xsl:param name="suffix"/>
    <xsl:if test="$kuupäev">
      <xsl:copy-of select="$prefix"/>
    </xsl:if>
    <xsl:if test="substring($kuupäev, 9, 2) != ''">
      <xsl:value-of select="substring($kuupäev, 9, 2)"/>
    </xsl:if>
    <xsl:if test="substring($kuupäev, 11, 2) != ''">
      <xsl:text>:</xsl:text><xsl:value-of select="substring($kuupäev, 11, 2)"/>
    </xsl:if>
    <xsl:if test="$kuupäev">
      <xsl:copy-of select="$suffix"/>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="VäärtusList">
    <xsl:param name="väärtus"/>
    <xsl:param name="separator"/>
    <xsl:param name="prefix"/>
    <xsl:param name="suffix"/>
    <xsl:param name="withName"/>
    <xsl:if test="$väärtus">
      <xsl:value-of select="$prefix"/>
    </xsl:if>
    <xsl:for-each select="$väärtus">
      <xsl:sort select="name()"/>
      <xsl:if test="position() > 1">
        <xsl:choose>
          <xsl:when test="$separator"><xsl:value-of select="$separator"/></xsl:when>
          <xsl:otherwise>; </xsl:otherwise>
        </xsl:choose>
      </xsl:if>
      <xsl:if test="position() = 1 and $withName and not(name($väärtus) = 'effectiveTime')">
        <xsl:value-of select="@codeSystemName"/>
        <xsl:text>: </xsl:text>
      </xsl:if>
      <xsl:variable name="position" select="position()"/>
      <xsl:if test="position() > 1 and $withName and not(name($väärtus[number($position)-1]) = name($väärtus[$position]))">
        <xsl:value-of select="@codeSystemName"/>
        <xsl:text>: </xsl:text>
      </xsl:if>
      <xsl:call-template name="Väärtus2">
        <xsl:with-param name="väärtus" select="."/>
        <xsl:with-param name="withName" select="$withName"/>
      </xsl:call-template>
    </xsl:for-each>
    <xsl:if test="$väärtus">
      <xsl:value-of select="$suffix"/>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="Väärtus">
    <xsl:param name="väärtus"/>
    <xsl:param name="separator"/>
    <xsl:param name="prefix"/>
    <xsl:param name="suffix"/>
    <xsl:param name="withName"/>
    <xsl:if test="$väärtus">
      <xsl:copy-of select="$prefix"/>
    </xsl:if>
    <xsl:if test="position() > 1 and $withName">
      <xsl:value-of select="$väärtus/@codeSystemName"/>
      <xsl:text>: </xsl:text>
    </xsl:if>
    <xsl:for-each select="$väärtus">
      <xsl:if test="position() > 1">
        <xsl:choose>
          <xsl:when test="$separator"><xsl:value-of select="$separator"/></xsl:when>
          <xsl:otherwise>; </xsl:otherwise>
        </xsl:choose>
      </xsl:if>
      <xsl:call-template name="Väärtus2">
        <xsl:with-param name="väärtus" select="."/>
        <xsl:with-param name="withName" select="$withName"/>
      </xsl:call-template>
    </xsl:for-each>
    <xsl:if test="$väärtus">
      <xsl:value-of select="$suffix"/>
    </xsl:if>
  </xsl:template>
  
  <xsl:template name="Väärtus2">
    <xsl:param name="väärtus"/>
    <xsl:param name="withName"/>
    <xsl:choose>
      <xsl:when test="name($väärtus)='value' and $väärtus/@xsi:type='CD'">
        <xsl:value-of select="$väärtus/@displayName"/>
        <xsl:if test="$väärtus/ns:originalText">
          <xsl:text>: </xsl:text>
          <xsl:value-of select="$väärtus/ns:originalText"/>
        </xsl:if>
      </xsl:when>
      <xsl:when test="name($väärtus)='value' and $väärtus/@xsi:type='ED'">
        <xsl:value-of select="$väärtus"/>
      </xsl:when>
      <xsl:when test="name($väärtus)='value' and $väärtus/@xsi:type='PQ'">
        <xsl:value-of select="$väärtus/@value"/><xsl:text> </xsl:text><xsl:value-of select="$väärtus/@unit"/>
      </xsl:when>
      <xsl:when test="name($väärtus)='value' and $väärtus/@xsi:type='BL'">
        <xsl:if test="$väärtus/@value='true'">Jah</xsl:if>
        <xsl:if test="$väärtus/@value='false'">Ei</xsl:if>
      </xsl:when>
      <xsl:when test="name($väärtus)='doseQuantity'">
        <xsl:value-of select="$väärtus/@value"/><xsl:text> </xsl:text><xsl:value-of select="$väärtus/@unit"/>
      </xsl:when>
      <xsl:when test="name($väärtus)='code'">
        <xsl:choose>
          <xsl:when test="$väärtus/ns:originalText"><xsl:value-of select="$väärtus/ns:originalText"/></xsl:when>
          <xsl:otherwise><xsl:value-of select="$väärtus/@displayName"/></xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <xsl:when test="name($väärtus)='targetSiteCode'">
        <xsl:choose>
          <xsl:when test="$väärtus/ns:originalText"><xsl:value-of select="$väärtus/ns:originalText"/></xsl:when>
          <xsl:otherwise><xsl:value-of select="$väärtus/@displayName"/></xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <xsl:when test="name($väärtus)='functionCode'">
        <xsl:choose>
          <xsl:when test="$väärtus/ns:originalText"><xsl:value-of select="$väärtus/ns:originalText"/></xsl:when>
          <xsl:otherwise><xsl:value-of select="$väärtus/@displayName"/></xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <xsl:when test="name($väärtus)='approachSiteCode'">
        <xsl:value-of select="$väärtus/@displayName"/>
      </xsl:when>
      <xsl:when test="name($väärtus)='administrativeGenderCode'">
        <xsl:value-of select="$väärtus/@displayName"/>
      </xsl:when>
      <xsl:when test="name($väärtus)='birthTime'">
        <xsl:call-template name="Kuupäev">
          <xsl:with-param name="kuupäev" select="$väärtus/@value"></xsl:with-param>
        </xsl:call-template>
      </xsl:when>
      <xsl:when test="name($väärtus)='methodCode'">
        <xsl:choose>
          <xsl:when test="$väärtus/ns:originalText"><xsl:value-of select="$väärtus/ns:originalText"/></xsl:when>
          <xsl:otherwise><xsl:value-of select="$väärtus/@displayName"/></xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <xsl:when test="name($väärtus)='name'">
        <xsl:choose>
          <xsl:when test="$väärtus/ns:given"><xsl:value-of select="$väärtus/ns:given"/><xsl:text> </xsl:text><xsl:value-of select="$väärtus/ns:family"/></xsl:when>
          <xsl:otherwise><xsl:value-of select="$väärtus"/></xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <xsl:when test="name($väärtus)='text'">
        <xsl:value-of select="$väärtus"/>
      </xsl:when>
      <xsl:when test="name($väärtus)='content'">
        <xsl:value-of select="$väärtus"/>
      </xsl:when>
      <xsl:when test="name($väärtus)='telecom'">
        <xsl:value-of select="$väärtus/@value"/>
      </xsl:when>
      <xsl:when test="name($väärtus)='id'">
        <xsl:value-of select="$väärtus/@extension"/>
      </xsl:when>
      <xsl:when test="name($väärtus)='effectiveTime'">
        <xsl:if test="$väärtus/ns:low">
          <xsl:if test="$withName">
            <xsl:text>Alguse aeg: </xsl:text>
          </xsl:if>
          <xsl:call-template name="Kuupäev">
            <xsl:with-param name="kuupäev" select="$väärtus/ns:low/@value"></xsl:with-param>
          </xsl:call-template>
        </xsl:if>
        <xsl:if test="$väärtus/ns:high">
          <xsl:if test="$withName">
            <xsl:if test="$väärtus/ns:low">; </xsl:if>
            <xsl:text>Lõpu aeg: </xsl:text>
          </xsl:if>
          <xsl:call-template name="Kuupäev">
            <xsl:with-param name="kuupäev" select="$väärtus/ns:high/@value"></xsl:with-param>
          </xsl:call-template>
        </xsl:if>
        <xsl:if test="not($väärtus/ns:low) and not($väärtus/ns:high)">
          <xsl:if test="$withName">
            <xsl:if test="$väärtus/ns:low">; </xsl:if>
            <xsl:text>Aeg: </xsl:text>
          </xsl:if>
          <xsl:call-template name="Kuupäev">
            <xsl:with-param name="kuupäev" select="$väärtus/@value"></xsl:with-param>
          </xsl:call-template>
        </xsl:if>
      </xsl:when>
      <xsl:when test="name($väärtus)='addr'">
        <xsl:call-template name="Aadress">
          <xsl:with-param name="addr" select="$väärtus"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="."/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
</xsl:stylesheet>