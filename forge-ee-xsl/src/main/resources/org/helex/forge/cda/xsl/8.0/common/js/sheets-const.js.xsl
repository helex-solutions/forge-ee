<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" >

    <xsl:template name="sheets-const.js">
        <xsl:text disable-output-escaping="yes"><![CDATA[

Sheets.Constants = {

    Sorting: {
        ascending: "asc",
        descending: "desc",
    },

    Attributes: {
        data_header_id: "data-header-id",
    },

    Headers: {

        analysis: {
            analyys: {
                id: "analyys",
                title: "Analüüs",
                visible: true,
            },
            analyysi_kood: {
                id: "analyysi_kood",
                title: "Analüüsi kood",
                visible: false,
            },
            vastus: {
                id: "vastus",
                title: "Vastus",
                visible: true,
            },
            vastus_value: {
                id: "vastus_value",
                title: "VastusValue",
                visible: false,
            },
            parameeter: {
                id: "parameeter",
                title: "Parameeter",
                visible: true,
            },
            parameetri_kood: {
                id: "parameetri_kood",
                title: "Parameetri kood",
                visible: false,
            },
            tulemus: {
                id: "tulemus",
                title: "Tulemus",
                visible: true,
            },
            ref: {
                id: "ref",
                title: "Referentsväärtus ja ühik",
                visible: true,
            },
        }
    }

};

        ]]></xsl:text>

    </xsl:template>
</xsl:stylesheet>