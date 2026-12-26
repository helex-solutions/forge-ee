<?xml version="1.0" encoding="UTF-8"?>
<!--
  The countries of a declaration to share data across the border, and which of them a refusal is for (product owner, 2026-12-26).

  The list: a row for each country with its codes of ISO 3166-1, of two letters, three letters and digits, and its names. The names in
  Estonian, English and Russian, the long and the short form, are those of Unicode CLDR 48 (NOTICE), which gives Kosovo the
  user-assigned codes XK, XKK and 983. A row with + has other usual, older or longer names of a country; these are our own
  additions, and so are the codes behind the +, which are usual but not of ISO 3166-1. A name that more than one country has, such as
  Congo, is not here, nor are the names that CLDR gives MF: Saint Martin is also the island, of which SX is a part. And neither are the codes for users, for an unknown
  country and for international waters. A copy, so that a page needs no other place.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:fc="urn:forge-strict:countries"
    xmlns:map="http://www.w3.org/2005/xpath-functions/map"
    exclude-result-prefixes="#all">

  <!-- Each code ("code fr") and each name ("name prantsusmaa") with its country ("land FR"). -->
  <xsl:variable name="fc:LIST" as="map(xs:string, xs:string*)" select="map:merge(
      for $row in tokenize($fc:ROWS, '\n')[contains(., '|')],
          $codes in tokenize(substring-before($row, '|')),
          $sign in ($codes[. != '+'] ! ('code ' || fc:plain(.)), tokenize(substring-after($row, '|'), '\|') ! ('name ' || fc:plain(.)))
      return map{$sign: 'land ' || tokenize($row, '[\s|]+')[. != ''][1]}, map{'duplicates': 'combine'})"/>

  <!-- A code or a name as a reader sees it: capitals, kinds of space and marks that do not show make no other one; nor do the kinds
       of an apostrophe, the Russian yo written as ye, and the sign for "and". -->
  <xsl:function name="fc:plain" as="xs:string">
    <xsl:param name="text" as="xs:string"/>
    <xsl:sequence select="translate(lower-case(normalize-space(replace(replace(normalize-unicode($text, 'NFKC'), '\p{Cf}', ''), '&amp;', ' and '))),
        '&#x2018;&#x2019;&#x2BC;&#x2032;&#x451;', '''''''''&#x435;')"/>
  </xsl:function>

  <!--
    What an entry says of its country: its code, its name, and the country that the list has for them. A code that is given as
    unknown (nullFlavor) says no country, and neither does the name beside it; nor do a code and a name of two countries.
    Letters alone make no country: a code of another code system says none, and is not the same as one of the list. But when
    its letters are those of another country than the name, nobody can tell which is meant.
  -->
  <xsl:function name="fc:signs" as="xs:string*" cache="yes">
    <xsl:param name="code" as="element()"/>
    <xsl:variable name="signs" select="fc:words($code)"/>
    <xsl:sequence select="$signs, if (fc:in-doubt($code) or fc:disagrees($code)) then () else distinct-values($signs ! $fc:LIST(.))"/>
  </xsl:function>
  <xsl:function name="fc:words" as="xs:string*">
    <xsl:param name="code" as="element()"/>
    <xsl:sequence select="
        $code/@code/fc:plain(.)[. != ''] ! ('code ' || . || (if (fc:is-listed($code)) then '' else ' of ' || fc:plain($code/@codeSystem))),
        $code/@displayName/fc:plain(.)[. != ''] ! ('name ' || .)"/>
  </xsl:function>
  <!-- Whether the code is of the list: ISO 3166-1, the national classifier of countries, or no code system, as in the published samples. -->
  <xsl:function name="fc:is-listed" as="xs:boolean">
    <xsl:param name="code" as="element()"/>
    <xsl:variable name="system" select="replace(fc:plain(string($code/@codeSystem)), '^urn:oid:', '')"/>
    <xsl:sequence select="$system = '' or matches($system, '^(1\.0\.3166\.1(\..*)?|urn:iso:std:iso:3166(-1)?)$')
        or fc:plain(string($code/@codeSystemName)) = 'riikide ja territooriumide klassifikaator'"/>
  </xsl:function>
  <xsl:function name="fc:in-doubt" as="xs:boolean">
    <xsl:param name="code" as="element()"/>
    <xsl:sequence select="exists($code[@nullFlavor]/@code[fc:plain(.) != ''])"/>
  </xsl:function>
  <xsl:function name="fc:disagrees" as="xs:boolean">
    <xsl:param name="code" as="element()"/>
    <xsl:sequence select="count(distinct-values((fc:words($code), $code/@code/('code ' || fc:plain(.))) ! $fc:LIST(.))) gt 1"/>
  </xsl:function>

  <!-- All that the entries of a document, whatever their status, say of one country: what one of them links is one, and so on. -->
  <xsl:function name="fc:country" as="xs:string*" cache="yes">
    <xsl:param name="signs" as="xs:string*"/>
    <xsl:param name="all" as="element()*"/>
    <xsl:variable name="more" select="distinct-values(($signs, $all[fc:signs(.) = $signs]/fc:signs(.)))"/>
    <xsl:sequence select="if (count($more) = count(distinct-values($signs))) then $more else fc:country($more, $all)"/>
  </xsl:function>
  <xsl:function name="fc:is-known" as="xs:boolean" cache="yes">
    <xsl:param name="code" as="element()"/>
    <xsl:param name="all" as="element()*"/>
    <xsl:sequence select="not(fc:disagrees($code)) and (fc:country(fc:signs($code), $all) ! starts-with(., 'land ')) = true()"/>
  </xsl:function>

  <!-- The codes with a country that neither the list nor another entry of the document knows. -->
  <xsl:function name="fc:unknown" as="element()*">
    <xsl:param name="codes" as="element()*"/>
    <xsl:param name="all" as="element()*"/>
    <xsl:sequence select="$codes[exists(fc:signs(.)) and not(fc:is-known(., $all))]"/>
  </xsl:function>

  <!-- The codes of a refusal that do not say its country: nor does one that is given as unknown, though another entry has the same code. -->
  <xsl:function name="fc:unsaid" as="element()*">
    <xsl:param name="codes" as="element()*"/>
    <xsl:param name="all" as="element()*"/>
    <xsl:sequence select="$codes[fc:in-doubt(.)] | fc:unknown($codes, $all)"/>
  </xsl:function>

  <!-- Whether two entries are for two countries that are known: AT without a name, and France without a code. -->
  <xsl:function name="fc:apart" as="xs:boolean">
    <xsl:param name="one" as="element()*"/>
    <xsl:param name="other" as="element()*"/>
    <xsl:param name="all" as="element()*"/>
    <xsl:sequence select="exists($one) and exists($other) and (every $a in $one, $b in $other satisfies
        fc:is-known($a, $all) and fc:is-known($b, $all) and not(fc:country(fc:signs($a), $all) = fc:country(fc:signs($b), $all)))"/>
  </xsl:function>

  <!--
    Whether a consent may be for a country that is refused. It is, when both are one country, by the list or by the entries of the
    document. A consent for a country that nobody knows may be for each refused one. A refusal for such a country, or one whose code
    is given as unknown, may be for each consent, also when one of them has the same name: a country can have several.
  -->
  <xsl:function name="fc:may-be-refused" as="xs:boolean">
    <xsl:param name="consent" as="element()*"/>
    <xsl:param name="refusal" as="element()*"/>
    <xsl:param name="all" as="element()*"/>
    <xsl:sequence select="some $refused in $refusal[exists(fc:signs(.))] satisfies (
        let $country := fc:country(fc:signs($refused), $all) return
          fc:in-doubt($refused) or not(fc:is-known($refused, $all))
          or (some $given in $consent[exists(fc:signs(.))] satisfies (
            fc:country(fc:signs($given), $all) = $country or not(fc:is-known($given, $all)))))"/>
  </xsl:function>

  <!-- Whether one of the participants has neither a code nor a name: then nobody can tell for which countries the refusal is. -->
  <xsl:function name="fc:names-none" as="xs:boolean">
    <xsl:param name="roles" as="element()*"/>
    <xsl:sequence select="some $role in $roles satisfies empty($role/*:code/fc:signs(.))"/>
  </xsl:function>

  <!-- The dates of a withheld consent: a dash between two, and before one alone the word that says whether it is the beginning or the
       end. A dash after it would read as if the other end were what cannot be processed. -->
  <xsl:function name="fc:period" as="xs:string?">
    <xsl:param name="low" as="xs:string?"/>
    <xsl:param name="high" as="xs:string?"/>
    <xsl:param name="from" as="xs:string"/>
    <xsl:param name="until" as="xs:string"/>
    <xsl:sequence select="if (exists($low) and exists($high)) then $low || ' &#x2013; ' || $high else ($low ! ($from || ' ' || .), $high ! ($until || ' ' || .))"/>
  </xsl:function>

  <!-- A country with all that the document says of it: Gallia (XF). -->
  <xsl:function name="fc:place" as="xs:string">
    <xsl:param name="code" as="element()"/>
    <xsl:variable name="name" select="normalize-space($code/@displayName)"/>
    <xsl:variable name="own" select="normalize-space($code/@code)"/>
    <xsl:sequence select="if ($name and $own) then $name || ' (' || $own || ')' else $name || $own"/>
  </xsl:function>

  <xsl:variable name="fc:ROWS" as="xs:string">
    AD AND 020|Andorra|Андорра
    AE ARE 784|Araabia Ühendemiraadid|United Arab Emirates|ОАЭ
    AF AFG 004|Afganistan|Afghanistan|Афганистан
    AG ATG 028|Antigua ja Barbuda|Antigua &amp; Barbuda|Антигуа и Барбуда
    AI AIA 660|Anguilla|Ангилья
    AL ALB 008|Albaania|Albania|Албания
    AM ARM 051|Armeenia|Armenia|Армения
    AO AGO 024|Angola|Ангола
    AQ ATA 010|Antarktika|Antarctica|Антарктида
    AR ARG 032|Argentina|Аргентина
    AS ASM 016|Ameerika Samoa|American Samoa|Американское Самоа
    AT AUT 040|Austria|Австрия
    AU AUS 036|Austraalia|Australia|Австралия
    AW ABW 533|Aruba|Аруба
    AX ALA 248|Ahvenamaa|Åland Islands|Аландские о-ва
    AZ AZE 031|Aserbaidžaan|Azerbaijan|Азербайджан
    BA BIH 070|Bosnia ja Hertsegoviina|Bosnia &amp; Herzegovina|Bosnia|Босния и Герцеговина
    BB BRB 052|Barbados|Барбадос
    BD BGD 050|Bangladesh|Бангладеш
    BE BEL 056|Belgia|Belgium|Бельгия
    BF BFA 854|Burkina Faso|Буркина-Фасо
    BG BGR 100|Bulgaaria|Bulgaria|Болгария
    BH BHR 048|Bahrein|Bahrain|Бахрейн
    BI BDI 108|Burundi|Бурунди
    BJ BEN 204|Benin|Бенин
    BL BLM 652|Saint-Barthélemy|St. Barthélemy|Сен-Бартелеми
    BM BMU 060|Bermuda|Бермудские о-ва
    BN BRN 096|Brunei|Бруней
    BO BOL 068|Boliivia|Bolivia|Боливия
    BQ BES 535|Kariibi Madalmaad|Caribbean Netherlands|Бонэйр, Синт-Эстатиус и Саба
    BR BRA 076|Brasiilia|Brazil|Бразилия
    BS BHS 044|Bahama|Bahamas|Багамы
    BT BTN 064|Bhutan|Бутан
    BV BVT 074|Bouvet’ saar|Bouvet Island|о-в Буве
    BW BWA 072|Botswana|Ботсвана
    BY BLR 112|Valgevene|Belarus|Беларусь
    BZ BLZ 084|Belize|Белиз
    CA CAN 124|Kanada|Canada|Канада
    CC CCK 166|Kookossaared|Cocos (Keeling) Islands|Cocos Islands|Кокосовые о-ва
    CD COD 180|Kongo DV|Congo - Kinshasa|Конго - Киншаса
    CF CAF 140|Kesk-Aafrika Vabariik|Central African Republic|Центрально-Африканская Республика
    CG COG 178|Kongo Vabariik|Congo - Brazzaville|Конго - Браззавиль
    CH CHE 756|Šveits|Switzerland|Швейцария
    CI CIV 384|Elevandiluurannik|Côte d’Ivoire|Кот-д’Ивуар
    CK COK 184|Cooki saared|Cook Islands|о-ва Кука
    CL CHL 152|Tšiili|Chile|Чили
    CM CMR 120|Kamerun|Cameroon|Камерун
    CN CHN 156|Hiina|China|Китай
    CO COL 170|Colombia|Колумбия
    CR CRI 188|Costa Rica|Коста-Рика
    CU CUB 192|Kuuba|Cuba|Куба
    CV CPV 132|Roheneemesaared|Cape Verde|Кабо-Верде
    CW CUW 531|Curaçao|Кюрасао
    CX CXR 162|Jõulusaar|Christmas Island|о-в Рождества
    CY CYP 196|Küpros|Cyprus|Кипр
    CZ CZE 203|Tšehhi|Czechia|Чехия
    DE DEU 276|Saksamaa|Germany|Германия
    DJ DJI 262|Djibouti|Джибути
    DK DNK 208|Taani|Denmark|Дания
    DM DMA 212|Dominica|Доминика
    DO DOM 214|Dominikaani Vabariik|Dominican Republic|Доминиканская Республика
    DZ DZA 012|Alžeeria|Algeria|Алжир
    EC ECU 218|Ecuador|Эквадор
    EE EST 233|Eesti|Estonia|Эстония
    EG EGY 818|Egiptus|Egypt|Египет
    EH ESH 732|Lääne-Sahara|Western Sahara|Западная Сахара
    ER ERI 232|Eritrea|Эритрея
    ES ESP 724|Hispaania|Spain|Испания
    ET ETH 231|Etioopia|Ethiopia|Эфиопия
    FI FIN 246|Soome|Finland|Финляндия
    FJ FJI 242|Fidži|Fiji|Фиджи
    FK FLK 238|Falklandi saared|Falkland Islands|Фолклендские о-ва
    FM FSM 583|Mikroneesia|Micronesia|Федеративные Штаты Микронезии
    FO FRO 234|Fääri saared|Faroe Islands|Фарерские о-ва
    FR FRA 250|Prantsusmaa|France|Франция
    GA GAB 266|Gabon|Габон
    GB GBR 826|Ühendkuningriik|ÜK|United Kingdom|UK|Великобритания|Британия
    GD GRD 308|Grenada|Гренада
    GE GEO 268|Gruusia|Georgia|Грузия
    GF GUF 254|Prantsuse Guajaana|French Guiana|Французская Гвиана
    GG GGY 831|Guernsey|Гернси
    GH GHA 288|Ghana|Гана
    GI GIB 292|Gibraltar|Гибралтар
    GL GRL 304|Gröönimaa|Greenland|Гренландия
    GM GMB 270|Gambia|Гамбия
    GN GIN 324|Guinea|Гвинея
    GP GLP 312|Guadeloupe|Гваделупа
    GQ GNQ 226|Ekvatoriaal-Guinea|Equatorial Guinea|Экваториальная Гвинея
    GR GRC 300|Kreeka|Greece|Греция
    GS SGS 239|Lõuna-Georgia ja Lõuna-Sandwichi saared|South Georgia &amp; South Sandwich Islands|Южная Георгия и Южные Сандвичевы о-ва
    GT GTM 320|Guatemala|Гватемала
    GU GUM 316|Guam|Гуам
    GW GNB 624|Guinea-Bissau|Гвинея-Бисау
    GY GUY 328|Guyana|Гайана
    HK HKG 344|Hongkongi erihalduspiirkond|Hongkong|Hong Kong SAR China|Hong Kong|Гонконг (САР)|Гонконг
    HM HMD 334|Heardi ja McDonaldi saared|Heard &amp; McDonald Islands|о-ва Херд и Макдональд
    HN HND 340|Honduras|Гондурас
    HR HRV 191|Horvaatia|Croatia|Хорватия
    HT HTI 332|Haiti|Гаити
    HU HUN 348|Ungari|Hungary|Венгрия
    ID IDN 360|Indoneesia|Indonesia|Индонезия
    IE IRL 372|Iirimaa|Ireland|Ирландия
    IL ISR 376|Iisrael|Israel|Израиль
    IM IMN 833|Mani saar|Isle of Man|о-в Мэн
    IN IND 356|India|Индия
    IO IOT 086|Briti India ookeani ala|British Indian Ocean Territory|Британская территория в Индийском океане
    IQ IRQ 368|Iraak|Iraq|Ирак
    IR IRN 364|Iraan|Iran|Иран
    IS ISL 352|Island|Iceland|Исландия
    IT ITA 380|Itaalia|Italy|Италия
    JE JEY 832|Jersey|Джерси
    JM JAM 388|Jamaica|Ямайка
    JO JOR 400|Jordaania|Jordan|Иордания
    JP JPN 392|Jaapan|Japan|Япония
    KE KEN 404|Keenia|Kenya|Кения
    KG KGZ 417|Kõrgõzstan|Kyrgyzstan|Киргизия
    KH KHM 116|Kambodža|Cambodia|Камбоджа
    KI KIR 296|Kiribati|Кирибати
    KM COM 174|Komoorid|Comoros|Коморы
    KN KNA 659|Saint Kitts ja Nevis|St. Kitts &amp; Nevis|Сент-Китс и Невис
    KP PRK 408|Põhja-Korea|North Korea|КНДР
    KR KOR 410|Lõuna-Korea|South Korea|Республика Корея
    KW KWT 414|Kuveit|Kuwait|Кувейт
    KY CYM 136|Kaimanisaared|Cayman Islands|о-ва Кайман
    KZ KAZ 398|Kasahstan|Kazakhstan|Казахстан
    LA LAO 418|Laos|Лаос
    LB LBN 422|Liibanon|Lebanon|Ливан
    LC LCA 662|Saint Lucia|St. Lucia|Сент-Люсия
    LI LIE 438|Liechtenstein|Лихтенштейн
    LK LKA 144|Sri Lanka|Шри-Ланка
    LR LBR 430|Libeeria|Liberia|Либерия
    LS LSO 426|Lesotho|Лесото
    LT LTU 440|Leedu|Lithuania|Литва
    LU LUX 442|Luksemburg|Luxembourg|Люксембург
    LV LVA 428|Läti|Latvia|Латвия
    LY LBY 434|Liibüa|Libya|Ливия
    MA MAR 504|Maroko|Morocco|Марокко
    MC MCO 492|Monaco|Монако
    MD MDA 498|Moldova|Молдова
    ME MNE 499|Montenegro|Черногория
    MF MAF 663|
    MG MDG 450|Madagaskar|Madagascar|Мадагаскар
    MH MHL 584|Marshalli Saared|Marshall Islands|Маршалловы о-ва
    MK MKD 807|Põhja-Makedoonia|North Macedonia|Северная Македония
    ML MLI 466|Mali|Мали
    MM MMR 104|Myanmar (Birma)|Myanmar (Burma)|Myanmar|Мьянма (Бирма)
    MN MNG 496|Mongoolia|Mongolia|Монголия
    MO MAC 446|Macau erihalduspiirkond|Macau|Macao SAR China|Macao|Макао (САР)|Макао
    MP MNP 580|Põhja-Mariaanid|Northern Mariana Islands|Северные Марианские о-ва
    MQ MTQ 474|Martinique|Мартиника
    MR MRT 478|Mauritaania|Mauritania|Мавритания
    MS MSR 500|Montserrat|Монтсеррат
    MT MLT 470|Malta|Мальта
    MU MUS 480|Mauritius|Маврикий
    MV MDV 462|Maldiivid|Maldives|Мальдивы
    MW MWI 454|Malawi|Малави
    MX MEX 484|Mehhiko|Mexico|Мексика
    MY MYS 458|Malaisia|Malaysia|Малайзия
    MZ MOZ 508|Mosambiik|Mozambique|Мозамбик
    NA NAM 516|Namiibia|Namibia|Намибия
    NC NCL 540|Uus-Kaledoonia|New Caledonia|Новая Каледония
    NE NER 562|Niger|Нигер
    NF NFK 574|Norfolk|Norfolk Island|о-в Норфолк
    NG NGA 566|Nigeeria|Nigeria|Нигерия
    NI NIC 558|Nicaragua|Никарагуа
    NL NLD 528|Holland|Netherlands|Нидерланды
    NO NOR 578|Norra|Norway|Норвегия
    NP NPL 524|Nepal|Непал
    NR NRU 520|Nauru|Науру
    NU NIU 570|Niue|Ниуэ
    NZ NZL 554|Uus-Meremaa|New Zealand|Новая Зеландия
    OM OMN 512|Omaan|Oman|Оман
    PA PAN 591|Panama|Панама
    PE PER 604|Peruu|Peru|Перу
    PF PYF 258|Prantsuse Polüneesia|French Polynesia|Французская Полинезия
    PG PNG 598|Paapua Uus-Guinea|Papua New Guinea|Папуа — Новая Гвинея
    PH PHL 608|Filipiinid|Philippines|Филиппины
    PK PAK 586|Pakistan|Пакистан
    PL POL 616|Poola|Poland|Польша
    PM SPM 666|Saint-Pierre ja Miquelon|St. Pierre &amp; Miquelon|Сен-Пьер и Микелон
    PN PCN 612|Pitcairni saared|Pitcairn Islands|Pitcairn|о-ва Питкэрн
    PR PRI 630|Puerto Rico|Пуэрто-Рико
    PS PSE 275|Palestiina alad|Palestiina|Palestinian Territories|Palestine|Палестинские территории|Палестина
    PT PRT 620|Portugal|Португалия
    PW PLW 585|Belau|Palau|Палау
    PY PRY 600|Paraguay|Парагвай
    QA QAT 634|Katar|Qatar|Катар
    RE REU 638|Réunion|Реюньон
    RO ROU 642|Rumeenia|Romania|Румыния
    RS SRB 688|Serbia|Сербия
    RU RUS 643|Venemaa|Russia|Россия
    RW RWA 646|Rwanda|Руанда
    SA SAU 682|Saudi Araabia|Saudi Arabia|Саудовская Аравия
    SB SLB 090|Saalomoni Saared|Solomon Islands|Соломоновы о-ва
    SC SYC 690|Seišellid|Seychelles|Сейшельские о-ва
    SD SDN 729|Sudaan|Sudan|Судан
    SE SWE 752|Rootsi|Sweden|Швеция
    SG SGP 702|Singapur|Singapore|Сингапур
    SH SHN 654|Saint Helena|St. Helena|о-в Св. Елены
    SI SVN 705|Sloveenia|Slovenia|Словения
    SJ SJM 744|Svalbard ja Jan Mayen|Svalbard &amp; Jan Mayen|Шпицберген и Ян-Майен
    SK SVK 703|Slovakkia|Slovakia|Словакия
    SL SLE 694|Sierra Leone|Сьерра-Леоне
    SM SMR 674|San Marino|Сан-Марино
    SN SEN 686|Senegal|Сенегал
    SO SOM 706|Somaalia|Somalia|Сомали
    SR SUR 740|Suriname|Суринам
    SS SSD 728|Lõuna-Sudaan|South Sudan|Южный Судан
    ST STP 678|São Tomé ja Príncipe|São Tomé &amp; Príncipe|Сан-Томе и Принсипи
    SV SLV 222|El Salvador|Сальвадор
    SX SXM 534|Sint Maarten|Синт-Мартен
    SY SYR 760|Süüria|Syria|Сирия
    SZ SWZ 748|Svaasimaa|Eswatini|Эсватини
    TC TCA 796|Turks ja Caicos|Turks &amp; Caicos Islands|Тёркс и Кайкос
    TD TCD 148|Tšaad|Chad|Чад
    TF ATF 260|Prantsuse Lõunaalad|French Southern Territories|Французские Южные территории
    TG TGO 768|Togo|Того
    TH THA 764|Tai|Thailand|Таиланд
    TJ TJK 762|Tadžikistan|Tajikistan|Таджикистан
    TK TKL 772|Tokelau|Токелау
    TL TLS 626|Ida-Timor|Timor-Leste|Восточный Тимор
    TM TKM 795|Türkmenistan|Turkmenistan|Туркменистан
    TN TUN 788|Tuneesia|Tunisia|Тунис
    TO TON 776|Tonga|Тонга
    TR TUR 792|Türgi|Türkiye|Турция
    TT TTO 780|Trinidad ja Tobago|Trinidad &amp; Tobago|Тринидад и Тобаго
    TV TUV 798|Tuvalu|Тувалу
    TW TWN 158|Taiwan|Тайвань
    TZ TZA 834|Tansaania|Tanzania|Танзания
    UA UKR 804|Ukraina|Ukraine|Украина
    UG UGA 800|Uganda|Уганда
    UM UMI 581|Ühendriikide hajasaared|U.S. Outlying Islands|Внешние малые о-ва (США)
    US USA 840|Ameerika Ühendriigid|USA|United States|US|Соединенные Штаты|США
    UY URY 858|Uruguay|Уругвай
    UZ UZB 860|Usbekistan|Uzbekistan|Узбекистан
    VA VAT 336|Vatikan|Vatican City|Ватикан
    VC VCT 670|Saint Vincent ja Grenadiinid|St. Vincent &amp; Grenadines|Сент-Винсент и Гренадины
    VE VEN 862|Venezuela|Венесуэла
    VG VGB 092|Briti Neitsisaared|British Virgin Islands|Виргинские о-ва (Великобритания)
    VI VIR 850|USA Neitsisaared|U.S. Virgin Islands|Виргинские о-ва (США)
    VN VNM 704|Vietnam|Вьетнам
    VU VUT 548|Vanuatu|Вануату
    WF WLF 876|Wallis ja Futuna|Wallis &amp; Futuna|Уоллис и Футуна
    WS WSM 882|Samoa|Самоа
    XK XKK 983|Kosovo|Косово
    YE YEM 887|Jeemen|Yemen|Йемен
    YT MYT 175|Mayotte|Майотта
    ZA ZAF 710|Lõuna-Aafrika Vabariik|South Africa|Южно-Африканская Республика
    ZM ZMB 894|Sambia|Zambia|Замбия
    ZW ZWE 716|Zimbabwe|Зимбабве
    AE +|AÜE|UAE|Объединенные Арабские Эмираты
    AX +|Аландские острова
    BL +|Saint Barthélemy
    BM +|Бермудские острова
    BN +|Brunei Darussalam
    BV +|остров Буве
    BY +|Белоруссия
    CC +|Кокосовые острова
    CD +|Kongo Demokraatlik Vabariik|Democratic Republic of the Congo|Демократическая Республика Конго
    CG +|Republic of the Congo|Республика Конго
    CI +|Ivory Coast|Берег Слоновой Кости
    CK +|острова Кука
    CN +|Hiina Rahvavabariik|People's Republic of China|Китайская Народная Республика
    CV +|Cabo Verde
    CX +|остров Рождества
    CZ +|Tšehhi Vabariik|Czech Republic|Чешская Республика
    DE +|Saksamaa Liitvabariik|Federal Republic of Germany|ФРГ
    EE +|Eesti Vabariik|Republic of Estonia|Эстонская Республика
    FI +|Soome Vabariik|Republic of Finland
    FK +|Фолклендские острова
    FM +|Federated States of Micronesia
    FO +|Фарерские острова
    FR +|Prantsuse Vabariik|French Republic
    GB + UK|Suurbritannia|Suurbritannia ja Põhja-Iiri Ühendkuningriik|Great Britain|United Kingdom of Great Britain and Northern Ireland|Соединенное Королевство
    GS +|Южная Георгия и Южные Сандвичевы острова
    HM +|острова Херд и Макдональд
    GR + EL|
    IE +|Iiri Vabariik|Republic of Ireland
    IM +|остров Мэн
    IR +|Islamic Republic of Iran
    KG +|Kirgiisia|Kyrgyz Republic|Кыргызстан
    KN +|Saint Kitts &amp; Nevis
    KP +|Korea Rahvademokraatlik Vabariik|Democratic People's Republic of Korea|Северная Корея
    KR +|Korea Vabariik|Republic of Korea|Южная Корея
    KY +|острова Кайман
    LA +|Lao People's Democratic Republic
    LT +|Leedu Vabariik|Republic of Lithuania
    LV +|Läti Vabariik|Republic of Latvia
    MD +|Moldova Vabariik|Republic of Moldova|Молдавия
    MF +|Saint Martin (French part)
    MH +|Маршалловы острова
    MK +|Makedoonia|Macedonia|Republic of North Macedonia|Македония
    MM +|Birma|Burma|Мьянма|Бирма
    MP +|Северные Марианские острова
    NF +|остров Норфолк
    NL +|Madalmaad|The Netherlands|Голландия
    PM +|Saint Pierre &amp; Miquelon
    PN +|острова Питкэрн
    PS +|State of Palestine
    RU +|Vene Föderatsioon|Russian Federation|Российская Федерация
    SB +|Соломоновы острова
    SC +|Сейшельские острова
    SH +|остров Св. Елены
    SK +|Slovaki Vabariik|Slovak Republic|Словацкая Республика
    SY +|Syrian Arab Republic
    SZ +|Swaziland|Свазиленд
    TL +|East Timor
    TM +|Туркмения
    TR +|Turkey|Türgi Vabariik|Republic of Türkiye
    TZ +|United Republic of Tanzania
    UM +|Внешние малые острова (США)
    US +|United States of America|Соединенные Штаты Америки
    VA +|Püha Tool|Holy See
    VC +|Saint Vincent &amp; Grenadines
    VG +|Виргинские острова (Великобритания)
    VI +|Виргинские острова (США)
    VN +|Viet Nam
    XK + XKX|Kosovo Vabariik|Republic of Kosovo|Республика Косово
    ZA +|ЮАР
  </xsl:variable>

</xsl:stylesheet>
