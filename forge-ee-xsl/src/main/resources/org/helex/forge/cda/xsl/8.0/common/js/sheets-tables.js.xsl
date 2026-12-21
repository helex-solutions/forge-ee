<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" >

	<xsl:include href="sheets.js.xsl"/>
	<xsl:include href="sheets-const.js.xsl"/>
	<xsl:include href="sheets-utils.js.xsl"/>

	<xsl:template name="sheets-tables.js">
		<xsl:call-template name="sheets.js"/>
		<xsl:call-template name="sheets-const.js"/>
		<xsl:call-template name="sheets-utils.js"/>
        <xsl:text disable-output-escaping="yes"><![CDATA[

(function($){
    Sheets.Tables = function()	{

        const table_container_name_format = '{0}-table-container';
        const print_table_name_format = '{0}_table_print';
        const invisible_table_name_format = '{0}_table_invisible';

        let $case_name = null;
        let $new_table_name = null;
        let $print_table = null;

        let $sessionInitialJson = [];
        let $sessionJson = [];
        let $visibleJson = [];

        let $sort_headers = [];
        let $group_headers = [];
        let $filters = [];

        let initCase = function (case_name) {
            $case_name = case_name;
            $new_table_name = case_name + '';
            $print_table = null;
            $sessionInitialJson = [];
            $sessionJson = [];
            $visibleJson = [];
            $sort_headers = [];
            $group_headers = [];
            $filters = [];
        };

        let checkTable = function (){

            if ($print_table === null){
                $print_table = document.createElement('table');
                let print_table_name = print_table_name_format.format($case_name);
                $print_table.setAttribute("id", print_table_name);
                $print_table.setAttribute("class", "white-table");

                //add header
                let new_table_header = document.createElement("thead");
                let row = document.createElement("tr");
                let headers = getVisibleHeaders();
                for (let key in Object.keys(headers)) {
                    addTableHeaderCell(row, headers[key]);
                }
                new_table_header.appendChild(row);
                $print_table.appendChild(new_table_header);

                let new_table_container_name = table_container_name_format.format($case_name);
                let new_table_container = document.getElementById(new_table_container_name);
                new_table_container.appendChild($print_table);
            }
        };

        let initJson = function(){

            let invisible_html_table_name = invisible_table_name_format.format($case_name);
            let invisible_html_table = document.getElementById(invisible_html_table_name);

            let from_table_header = invisible_html_table.children[0];
            let from_table_body = invisible_html_table.children[1];
            let from_table_header_rows = from_table_header.children;
            let from_table_body_rows = from_table_body.children;

            for (let i = 0; i < from_table_body_rows.length; i++){
                let row = from_table_body_rows[i];
                $sessionInitialJson[i] = {};
                for (let j = 0; j < row.children.length; j++){
                    //do your stuff, get current cell
                    let cell = row.children[j];
                    $sessionInitialJson[i][from_table_header_rows[0].children[j].textContent] = cell.textContent;
                }
            }

        };

        let getVisibleHeaders = function(){
            let result = [];
            for (let key in Sheets.Constants.Headers[$case_name]){
                if (Sheets.Constants.Headers[$case_name].hasOwnProperty(key) && Sheets.Constants.Headers[$case_name][key].visible === true){
                    result.push(Sheets.Constants.Headers[$case_name][key]);
                }
            }
            return result;
        };

        //use previous sorting headers if exist
        let sortJson = function(sort_headers) {

            if (typeof sort_headers !== "undefined"){
                if ($sort_headers.length === 0) {
                    $sort_headers = sort_headers;
                } else {
                    let $temp_sorted_headers = $sort_headers;
                    $sort_headers = sort_headers;
                    for (let $i in Object.keys($temp_sorted_headers)){
                        let $header = $temp_sorted_headers[$i];
                        let needToAddThisHeader = true;
                        for (let i in Object.keys(sort_headers)){
                            let header = sort_headers[i];
                            if (header.id === $header.id){
                               needsToAddHeader = false;
                               break;
                            }
                        }
                        if (needToAddThisHeader){
                            $sort_headers.push($header);
                        }
                    }
                }
            }

            $sessionJson = $sessionInitialJson.sort(function(a, b) {

                let sort_result;

                for (let $i in Object.keys($sort_headers)) {

                    let sorted_header = $sort_headers[$i];
                    let ordering_key = (typeof sorted_header.sorting !== "undefined") ? sorted_header.sorting : Sheets.Constants.Sorting.ascending;
                    let aValue;
                    let bValue;

                        if (sorted_header.id === Sheets.Constants.Headers.analysis.vastus_value.id) {
                            aValue = parseInt(a[sorted_header.id]);
                            bValue = parseInt(b[sorted_header.id]);
                        } else {
                            aValue = a[sorted_header.id].toLowerCase();
                            bValue = b[sorted_header.id].toLowerCase();
                        }

                    sort_result = (aValue === bValue ? 0 : (ordering_key === Sheets.Constants.Sorting.ascending ? (aValue > bValue ? 1 : -1) : (aValue < bValue ? 1 : -1)));
                    if (sort_result !== 0) {
                        break;
                    }

                }

                return sort_result;

            });

        };

        let filterResults = function () {

            // console.log($filters);
            $visibleJson = [];

            for (let j = 0, lenj = $sessionJson.length; j < lenj; j++) {
                let result = true;
                let n = $sessionJson[j];
                for (let i = 0, len = $filters.length; i < len; i++) {
                    let filter = $filters[i];
                    if (n[filter.id] === filter.filter){
                        result = false;
                        break;
                    }
                }
                if (result) {
                    $visibleJson.push(n);
                }
            }

            // $visibleJson = $.grep($sessionJson, function (n){
            //     let result = true;
            //     for (let i in Object.keys($filters)){
            //         let filter = $filters[i];
            //         if (n[filter.id] === filter.filter){
            //             result = false;
            //             break;
            //         }
            //     }
            //
            //     return result;
            // });
        };

        let addFilters = function (filters) {
            if (!Array.isArray(filters)){
                filters = new [].push(filters);
            }
            // $.extend($filters, filters);
            $filters = $filters.concat(filters);

        };

        let removeFilters = function (filters) {

            if (!Array.isArray(filters)){
                filters = new [].push(filters);
            }

            $filters = $.grep($filters, function (n){
                let result = true;
                for (let i in Object.keys(filters)){
                    let filter = filters[i];
                    if (n.id === filter.id && n.filter === filter.filter){
                        result = false;
                        break;
                    }
                }

                return result;
            });

        };

        let resetFilters = function () {
            $filters = [];
        };

        let showResults = function(group_headers){

            if (typeof group_headers !== "undefined"){
                $group_headers = group_headers;
            }

            checkTable();

            //remove body
            if ($print_table.children.length === 2) {
                $print_table.removeChild($print_table.children[1]);
            }

            let new_table_header = $print_table.children[0];
            // console.log(new_table_header);
            //add body
            let html_table_body = document.createElement("tbody");

            for (let json_row_number = 0; json_row_number < $visibleJson.length; json_row_number++) {
                let html_row = document.createElement("tr");
                for (let i = 0; i < new_table_header.children[0].cells.length; i++) {
                    let headerName = new_table_header.children[0].cells[i].textContent;
                    let header = null;
                    for (let key in Sheets.Constants.Headers[$case_name]) {
                        if (Sheets.Constants.Headers[$case_name].hasOwnProperty(key) && headerName === Sheets.Constants.Headers[$case_name][key].title){
                            header = Sheets.Constants.Headers[$case_name][key];
                            break;
                        }
                    }
                    // console.log(headerId);
                    addBodyCell(html_row, json_row_number, header, $group_headers);
                }
                html_table_body.appendChild(html_row);
            }
            $print_table.appendChild(html_table_body);

            //highlight
            $($print_table).find('tbody tr').click(function () {
                let $currentTable = $(this).closest('table');
                let index = $(this).index();
                //$(this).toggleClass('highlight');
                $currentTable.find('tbody tr').eq(index).toggleClass('highlight');
            });

            //highlight
            // $('#analysis_table_invisible').find('tbody tr').click(function () {
            //     let $currentTable = $(this).closest('table');
            //     let index = $(this).index();
            //     //$(this).toggleClass('highlight');
            //     let test = $currentTable.find('tbody tr').eq(index)[0].cells[0].innerHTML;
            //
            //     console.log(test);
            //     let tableRow = $("#analysis_table_print tr td").filter(function() {
            //         return $(this).text() == test;
            //     });
            //     // tableRow.hide();
            //     console.log(tableRow);
            //     // $('#analysis_table_print').find('tbody tr td').eq(test).toggleClass('highlight');
            // });

            $($print_table).on('click', function (e) {
                // let x = $(e.target);
                // console.log(x);
                // let tr = x.parents('tr');
                // console.log(tr);
                // let td = tr.find('td,th');
                // let index = td.index(x);
                // console.log(index);
                // td.hide();
                // alert($(x.parents('table').find('tr').first().find('td,th')[index]).text());
            });

            return $print_table;
        };

        let addBodyCell = function(html_row, json_row_number, header, group_headers){

            let json_prev_row = $visibleJson[json_row_number - 1];
            // if (json_row['Analüüs']==='CRP'){
            //     console.log(json_prev_row);
            // }
            let json_next_row = $visibleJson[json_row_number + 1];

            let html_cell = document.createElement("td");
            let json_row = $visibleJson[json_row_number];

            html_cell.setAttribute('data-time', json_row["VastusValue"]);
            html_cell.setAttribute('data-code', json_row["AnalyysiKood"]);

            let cell_value = json_row[header.id];
            let cellText = document.createTextNode(cell_value);
            html_cell.appendChild(cellText);

            if (applyGroupingRuleToCell(json_row_number, html_cell, cell_value, header, group_headers, json_prev_row, json_next_row)){
                html_row.appendChild(html_cell);
            }
        };

        let applyGroupingRuleToCell = function(json_row_number, html_cell, cell_value, header, group_headers, json_prev_row, json_next_row) {

            let shouldWeAddThisCell = true;

            // if (cell_value==='Automatiseeritud aeroobne külv'){
            //     console.log('test!');
            // }

            //cell should be definitely added
            if (group_headers.indexOf(header.id) === -1){
                return true;
            }

            //if prev cell_value is not same and next cell_value is same, let's find rowSpanCount
            if ((typeof json_prev_row === "undefined" || json_prev_row[header.id] !== cell_value)
                && typeof json_next_row !== "undefined" && json_next_row[header.id] === cell_value){

                let row_span_count = findRowSpanCount(json_row_number, header, cell_value);
                html_cell.setAttribute("rowspan", row_span_count);

            }
            //if prev cell_value is same, do
            else if (typeof json_prev_row !== "undefined" && json_prev_row[header.id] === cell_value){
                shouldWeAddThisCell = false;
            }

            return shouldWeAddThisCell;

        };

        let findRowSpanCount = function(json_row_number, header, value) {

            let count = 0;
            for (let json_row_number2 = json_row_number; json_row_number2 < $visibleJson.length; json_row_number2++) {
                let json_row = $visibleJson[json_row_number2];
                if (json_row[header.id] === value){
                    count++;
                } else {
                    break;
                }
            }
            return count;
        };

        let addTableHeaderCell = function(row, header_json_key){
            let cell = document.createElement("th");
            cell.setAttribute(Sheets.Constants.Attributes.data_header_id, header_json_key.id);
            let cellText = document.createTextNode(header_json_key.title);
            cell.appendChild(cellText);
            row.appendChild(cell);
        };

        return {
            initCase: function(case_name) {
                return initCase(case_name);
            },
            initJson: function() {
                return initJson();
            },
            sortJson: function(sort_headers) {
                return sortJson(sort_headers);
            },
            filterResults: function () {
                return filterResults();
            },
            showResults: function(group_headers) {
                return showResults(group_headers);
            },
            addFilters: function(filters) {
                return addFilters(filters);
            },
            removeFilters: function(filters) {
                return removeFilters(filters);
            },
            resetFilters: function(filters) {
                return resetFilters(filters);
            },
        };

    }();
})(jQuery);

	                ]]></xsl:text>

	</xsl:template>
</xsl:stylesheet>