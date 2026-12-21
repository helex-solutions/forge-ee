<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" >

	<xsl:template name="sheets-utils.js">
        <xsl:text disable-output-escaping="yes"><![CDATA[

(function($){
    Sheets.Utils = function()	{

        // override global string format function
        String.prototype.format = function() {
            let formatted = this;
            for (let i = 0; i < arguments.length; i++) {
                let regexp = new RegExp('\\{'+i+'\\}', 'gi');
                formatted = formatted.replace(regexp, arguments[i]);
            }
            return formatted;
        };

        $.fn.extend({
            closestByTagName: function(tagname) {
                let tag = tagname.toUpperCase(), i = this.length, node, found = [], trParents;
                while(i--) {
                    node = this[i];
                    while((node=node.parentNode) && node.nodeName !== tag){}
                    if(node) {
                        found[found.length] = node;
                    }
                }
                return $(found);
            }

        });

    }();
})(jQuery);


		]]></xsl:text>

	</xsl:template>
</xsl:stylesheet>