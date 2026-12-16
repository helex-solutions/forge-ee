<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" >

	<xsl:template name="obj_leid.js">
		<xsl:text disable-output-escaping="yes"><![CDATA[

/*objektiivse leiu tabeli skript:ALGUS*/
function show_find(){
	$('.leid-checkbox').prop('checked' , true);
	$(".finding-openable").removeClass( "obj-finding" );
	$(".table-cell-cover").css('display' , 'none');
}

function hide_find(){
	$('.leid-checkbox').prop('checked' , false);
	$(".finding-openable").addClass( "obj-finding" );
	$(".table-cell-cover").css('display' , 'block');
}

$(document).ready(function() {
	$('.leid-checkbox').prop('checked', false);

	$('.leid-checkbox').change(function() {
		var parts = this.id.split("-");
		if ($(this).is(':checked')) {
			$("#cell-"+parts[1]+"-"+parts[2]).removeClass( "obj-finding" );
			$("#cell-cover-"+parts[2]).toggle();
		}
		else{
			$("#cell-"+parts[1]+"-"+parts[2]).addClass( "obj-finding" );
			$("#cell-cover-"+parts[2]).toggle();
		}
	} );
	$('.leid-list-link').on( "click", function(){
			$text = $(this).attr('status_text').split(';');
			$block_name = $(this).attr('block_name');

			if($(this).text() == $text[0]){
				$(this).text($text[1]);
				show_find();

			}else{
				$(this).text($text[0]);
				hide_find();
			}
	});
});
/*objektiivse leiu tabeli skript:LÕPP*/

		]]></xsl:text>

	</xsl:template>
</xsl:stylesheet>