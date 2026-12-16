<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">

  <xsl:include href="jquery-3.3.1.min.js.xsl"/>
  <xsl:include href="jquery.ba-floatingscrollbar.min.js.xsl"/>

  <xsl:template name="common.js">
    <xsl:call-template name="jquery-3.3.1.min.js"/>
    <xsl:call-template name="jquery.ba-floatingscrollbar.min.js"/>
    <xsl:text disable-output-escaping="yes"><![CDATA[

/*checkboxi skript:ALGUS*/
$(document).ready(function() {

    let $element = $('.regular-checkbox');
    $element.prop('checked', false);

    $element.change(function() {
        let parts = this.id.split("-");
		if ($(this).is(':checked')) {
			$("#div-"+parts[1]+"-"+parts[2]).show();
		}
		else{
			$("#div-"+parts[1]+"-"+parts[2]).hide()
		}
	} );
});
/*checkboxi skript:LÕPP*/

/*Esimese tabeli lingi skript:ALGUS*/
$(document).ready(function() {

    let $element = $('#header-table');
    $element.css('display', 'none');

	$('#header-table-link').on( "click", function() {
		if($element.css('display') === 'block'){
			$('#header-table').css('display', 'none');
			$text = $(this).attr('status_text').split(';');
			$('#header-table-link').text($text[0]);
		} else {
			$('#header-table').css('display', 'block');
			$text = $(this).attr('status_text').split(';');
			$('#header-table-link').text($text[1]);
		}

	});
});
/*Esimese tabeli lingi skript:LÕPP*/

/*Listi lingi skript:ALGUS*/
$(document).ready(function() {
	$('.list-link').on( "click", function(){

			$text = $(this).attr('status_text').split(';');
			$block_name = $(this).attr('block_name');

			if($(this).text() === $text[0]){
				$(this).text($text[1]);
				$('.'+$block_name+'-checkbox').prop('checked', true);
				$('.'+$block_name+'-openable').css('display', 'block');

			}else{
				$(this).text($text[0]);
				$('.'+$block_name+'-checkbox').prop('checked', false);
				$('.'+$block_name+'-openable').css('display', 'none');
			}
	});
});
/*Listi lingi skript:LÕPP*/

/*prindi skript:ALGUS*/
$(document).keyup(function(e) {
  if (e.keyCode === 27) {
	$('#print-select').hide();
  }   // esc
});

/*printimise valikud*/
function checkOptions(opt) {
    var allChecked;
    var printCheckboxesExceptPrintAll = $('input[type="checkbox"].print-checkbox[id^="print-"]:not(#print-all)')
    var cb = $('#print-' + opt);

	if (opt === 'all') {
	    // 1. Compute allChecked.
	    allChecked = cb.is(':checked')

		printCheckboxesExceptPrintAll.each(function() {
		    // 2. Check/uncheck print checkbox based on print-all checkbox value.
		    $(this).prop('checked', allChecked);
		    // 3. Toggle visibility of corresponding data block.
		    var blockEl = $('#' + $(this).attr('id').substring(6) + "-block");
		    blockEl.toggleClass('hide-block-in-print', !allChecked);
		});
	} else {
	    // 1. Compute allChecked
		allChecked = printCheckboxesExceptPrintAll.toArray().every (function(el, index, array) {
		  return $(el).prop('checked');
		});

        // 2. Guaratnee that print-all checkbox is checked if and only if all other print checkboxes are checked.
		$('#print-all').prop('checked', allChecked);

        // 3. Toggle visibility of corresponding data block.
        $('#' + opt + '-block').toggleClass('hide-block-in-print', !cb.is(':checked'));
	}

    // 4. Toggle document print header.
    $('#print-version-part').toggleClass('show-version', !allChecked)
    $('#print-version-all').toggleClass('show-version', allChecked)
    $('#print-version-all').toggleClass('hide-block-in-print', !allChecked)
}

/*kuva prindi menüü*/
function showPrintOptions(){
	$('#print-select').toggle();
}

/*alusta printimist*/
function printpage(){
	$('#print-select').toggle();
	window.print();
}
$(document).ready(function() {
	$('.print-checkbox').prop('checked', true);
});

/*prindi skript:LÕPP*/

		]]></xsl:text>

  </xsl:template>
</xsl:stylesheet>
